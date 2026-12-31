"""The page-corner network, from its published weights to the app's asset.

    python3 corners.py <doccornernet_lean.ort> <doc_corners.onnx>
    onnx2tf -i <doc_corners.onnx> -o out -kat input        # onnx2tf 2.6.9
    cp out/doc_corners_float32.tflite \
        ../../packages/platform_android/android/src/main/assets/doc_corners.tflite

`doccornernet_lean.ort` is in the npm package `scanic-ml` 0.2.0 (MIT). It is
published in ONNX Runtime's own file format, which no converter reads, so
this rebuilds the ONNX graph from it and checks that both answer the same.
Where everything comes from: packages/platform_android/NOTICE.md.

Needs onnx, onnxruntime and numpy.
"""

import os
import sys

import numpy as np
import onnx
import onnxruntime
from onnx import TensorProto, helper

sys.path.insert(
    0,
    os.path.join(
        os.path.dirname(onnxruntime.__file__), "tools", "ort_format_model"
    ),
)
from ort_flatbuffers_py.fbs.AttributeType import AttributeType  # noqa: E402
from ort_flatbuffers_py.fbs.InferenceSession import InferenceSession  # noqa: E402
from ort_flatbuffers_py.fbs.TensorTypeAndShape import TensorTypeAndShape  # noqa: E402


def text(x):
    return x.decode() if isinstance(x, bytes) else (x or "")


def tensor(t, name=None):
    raw = t.RawDataAsNumpy()
    p = TensorProto()
    p.name = name or text(t.Name())
    p.data_type = t.DataType()
    p.dims.extend(t.Dims(i) for i in range(t.DimsLength()))
    p.raw_data = b"" if isinstance(raw, int) else raw.tobytes()
    return p


def attribute(a):
    kind = a.Type()
    if kind == AttributeType.FLOAT:
        return float(a.F())
    if kind == AttributeType.INT:
        return int(a.I())
    if kind == AttributeType.STRING:
        return text(a.S())
    if kind == AttributeType.TENSOR:
        return tensor(a.T(), "t")
    if kind == AttributeType.FLOATS:
        return [float(a.Floats(i)) for i in range(a.FloatsLength())]
    if kind == AttributeType.INTS:
        return [int(a.Ints(i)) for i in range(a.IntsLength())]
    raise ValueError(f"attribute {text(a.Name())} of kind {kind}")


def node(n):
    return helper.make_node(
        text(n.OpType()),
        [text(n.Inputs(i)) for i in range(n.InputsLength())],
        [text(n.Outputs(i)) for i in range(n.OutputsLength())],
        name=text(n.Name()),
        domain=text(n.Domain()),
        **{
            text(n.Attributes(i).Name()): attribute(n.Attributes(i))
            for i in range(n.AttributesLength())
        },
    )


def in_order(nodes, known):
    """Each node after the ones whose results it reads."""
    order, todo = [], nodes
    while todo:
        rest = []
        for n in todo:
            if all(x in known for x in n.input):
                order.append(n)
                known.update(n.output)
            else:
                rest.append(n)
        if len(rest) == len(todo):
            raise ValueError("the graph has a cycle")
        todo = rest
    return order


def value(graph, name):
    for i in range(graph.NodeArgsLength()):
        arg = graph.NodeArgs(i)
        if text(arg.Name()) == name:
            kind = TensorTypeAndShape()
            table = arg.Type().Value()
            kind.Init(table.Bytes, table.Pos)
            shape = kind.Shape()
            dims = [
                shape.Dim(j).Value().DimValue() or None
                for j in range(shape.DimLength())
            ]
            return helper.make_tensor_value_info(name, kind.ElemType(), dims)
    raise ValueError(name)


def main(source, target):
    with open(source, "rb") as f:
        model = InferenceSession.GetRootAs(bytearray(f.read()), 0).Model()
    graph = model.Graph()
    weights = [
        tensor(graph.Initializers(i)) for i in range(graph.InitializersLength())
    ]
    inputs = [text(graph.Inputs(i)) for i in range(graph.InputsLength())]
    outputs = [text(graph.Outputs(i)) for i in range(graph.OutputsLength())]
    nodes = [
        node(n)
        for n in sorted(
            (graph.Nodes(i) for i in range(graph.NodesLength())),
            key=lambda n: n.Index(),
        )
    ]
    known = {w.name for w in weights} | set(inputs) | {""}
    opsets = [
        helper.make_opsetid(
            text(model.OpsetImport(i).Domain()), model.OpsetImport(i).Version()
        )
        for i in range(model.OpsetImportLength())
        if text(model.OpsetImport(i).Domain()) in ("", "com.microsoft")
    ]
    rebuilt = helper.make_model(
        helper.make_graph(
            in_order(nodes, known),
            "doccornernet",
            [value(graph, n) for n in inputs],
            [value(graph, n) for n in outputs],
            weights,
        ),
        opset_imports=opsets,
    )
    rebuilt.ir_version = 8
    onnx.save(rebuilt, target)

    picture = np.random.default_rng(1).random((1, 224, 224, 3), np.float32)
    answers = [
        onnxruntime.InferenceSession(
            path, providers=["CPUExecutionProvider"]
        ).run(None, {inputs[0]: picture})
        for path in (source, target)
    ]
    off = max(float(np.abs(a - b).max()) for a, b in zip(*answers))
    print(f"largest difference from the published file: {off:g}")


if __name__ == "__main__":
    main(*sys.argv[1:3])
