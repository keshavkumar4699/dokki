"""The two networks that read a paper, from their published weights to the
app's assets.

    python3 text.py <onnxocr/models/ppocrv6> \
        ../../packages/platform_android/android/src/main/assets

The weights are PP-OCRv6 "tiny" by the PaddleOCR authors (Apache-2.0), as the
PyPI package `onnxocr` 4.0.0 carries them in `onnxocr/models/ppocrv6`. Where
everything comes from: packages/platform_android/NOTICE.md.

- `text_lines.tflite` marks the middle of every line of writing,
- `text_signs.tflite` says what a line reads, 48 pixels high.

This writes both anew from their weights, the same mathematics arranged for
a phone:

- no operation knows a size, so the app may hand them pictures of any size
  (multiples of 32 for the first, any width for the second): enlarging is
  done by laying channels side by side, a transposed convolution as a 1x1
  one followed by the same;
- the reader's last layer keeps the signs a form in Latin script can have
  (`TextSigns.KNOWN`) and leaves out 6,800 others, two thirds of its size;
- weights are stored as 16 bit floats.

It then checks both against the published networks. Needs tensorflow (2.22),
onnx, onnxruntime and numpy.
"""

import os
import sys

os.environ.setdefault("TF_CPP_MIN_LOG_LEVEL", "3")

import numpy as np
import onnx
import onnxruntime
import tensorflow as tf
from onnx import numpy_helper

#: What the reader may answer, besides "no sign here"; the order is the
#: published dictionary's.
KEPT = "".join(map(chr, range(0x20, 0x7F))) + "₹°–—‘’“”•©®×÷½¼¾é"


class Network:
    """A published network whose graph is walked once more in TensorFlow."""

    def __init__(self, path, signs=None):
        graph = onnx.load(path).graph
        self.path = path
        self.nodes = list(graph.node)
        self.input = graph.input[0].name
        self.output = graph.output[0].name
        self.weights = {
            i.name: numpy_helper.to_array(i) for i in graph.initializer
        }
        self.users = {}
        for node in self.nodes:
            for name in node.input:
                self.users.setdefault(name, []).append(node)
        # The rows and columns of the last layer that stay.
        self.kept = None
        if signs is not None:
            self.kept = [0] + [
                i for i, sign in enumerate(signs) if sign and sign in KEPT
            ]
            for name, w in self.weights.items():
                if w.shape and w.shape[-1] == len(signs):
                    self.weights[name] = w[..., self.kept]

    def only_user(self, name):
        users = self.users.get(name, [])
        return users[0] if len(users) == 1 else None

    def bias_after(self, name, channels):
        """The Add or the batch normalisation right after a convolution, as
        (factor, bias, name of the result)."""
        node = self.only_user(name)
        if node is None:
            return None
        if node.op_type == "BatchNormalization":
            scale, shift, mean, variance = (
                self.weights[i].astype(np.float32) for i in node.input[1:5]
            )
            factor = scale / np.sqrt(variance + attributes(node)["epsilon"])
            return factor, shift - mean * factor, node.output[0]
        if node.op_type == "Add":
            given = [self.weights[i] for i in node.input if i in self.weights]
            if given and given[0].size in (1, channels):
                bias = np.broadcast_to(given[0].ravel(), (channels,))
                return None, bias.astype(np.float32), node.output[0]
        return None

    def __call__(self, picture):
        """Pictures are [1, height, width, channels] here, unlike in ONNX."""
        values = {self.input: picture}
        for node in self.nodes:
            waiting = [i for i in node.input if i and i not in self.weights]
            if node.output[0] in values or any(i not in values for i in waiting):
                continue  # done as part of an earlier one
            name, result = self.step(node, values)
            values[name] = result
        return values[self.output]

    def step(self, node, values):
        kind = node.op_type
        name = node.output[0]
        x = values.get(node.input[0])
        a = attributes(node)
        if kind in ("Conv", "ConvTranspose"):
            return self.convolution(node, x, a)
        if kind == "Div":
            return self.gelu(node, x)
        if kind in ("Identity", "Squeeze", "Unsqueeze", "Transpose"):
            return name, x  # lines stay pictures one pixel high
        if kind in ("Add", "Mul"):
            one, other = (
                values[i]
                if i in values
                else self.weights[i].astype(np.float32).ravel()
                for i in node.input
            )
            return name, one * other if kind == "Mul" else one + other
        if kind == "MatMul":
            w = self.weights[node.input[1]].astype(np.float32)
            return name, tf.nn.conv2d(x, w[None, None], 1, "VALID")
        if kind == "Relu":
            return name, tf.nn.relu(x)
        if kind == "Sigmoid":
            return name, tf.nn.sigmoid(x)
        if kind == "HardSigmoid":
            return name, tf.nn.relu6(x * (6 * a["alpha"]) + 3.0) * (1 / 6)
        if kind == "Softmax":
            return name, tf.nn.softmax(x)
        if kind in ("GlobalAveragePool", "ReduceMean"):
            return name, tf.reduce_mean(x, [1, 2], keepdims=True)
        if kind == "MaxPool":
            return name, tf.nn.max_pool2d(x, a["kernel_shape"], 1, "SAME")
        if kind == "AveragePool":
            return name, tf.nn.avg_pool2d(
                x, a["kernel_shape"], a["strides"], "VALID"
            )
        if kind == "Concat":
            return name, tf.concat([values[i] for i in node.input], -1)
        if kind == "BatchNormalization":
            scale, shift, mean, variance = (
                self.weights[i].astype(np.float32) for i in node.input[1:5]
            )
            factor = scale / np.sqrt(variance + a["epsilon"])
            return name, x * factor + (shift - mean * factor)
        if kind == "Resize":
            times = int(self.weights[node.input[2]][-1])
            while times > 1:
                x = tf.nn.depth_to_space(tf.concat([x] * 4, -1), 2)
                times //= 2
            return name, x
        raise ValueError(f"no way to write {kind}")

    def convolution(self, node, x, a):
        w = self.weights[node.input[1]].astype(np.float32)
        spread = node.op_type == "ConvTranspose"
        channels = w.shape[1] if spread else w.shape[0]
        name = node.output[0]
        bias = None
        if len(node.input) > 2:
            bias = self.weights[node.input[2]].astype(np.float32)
        elif after := self.bias_after(name, channels):
            factor, bias, name = after
            if factor is not None:
                w = w * factor[:, None, None, None]
        if spread:
            # Every pixel becomes 2 x 2: four sets of channels, unfolded.
            sets = [w[:, :, y, x_] for y in (0, 1) for x_ in (0, 1)]
            y = tf.nn.conv2d(x, np.concatenate(sets, 1)[None, None], 1, "VALID")
            if bias is not None:
                y = tf.nn.bias_add(y, np.tile(bias, 4))
            return name, tf.nn.depth_to_space(y, 2)
        down, along = a.get("strides", [1, 1])
        padding, x = self.padded(x, w, a)
        steps = [1, down, along, 1]
        if a.get("group", 1) > 1 and down == along:
            y = tf.nn.depthwise_conv2d(x, w.transpose(2, 3, 0, 1), steps, padding)
        else:
            y = tf.nn.conv2d(x, w.transpose(2, 3, 1, 0), steps, padding)
        return name, y if bias is None else tf.nn.bias_add(y, bias)

    @staticmethod
    def padded(x, w, a):
        high, wide = w.shape[2:]
        top, left, bottom, right = a.get("pads", [0, 0, 0, 0])
        if a.get("auto_pad") == b"SAME_UPPER":
            return "SAME", x
        if not (top or left or bottom or right):
            return "VALID", x
        even = (top, left) == (bottom, right) == ((high - 1) // 2, (wide - 1) // 2)
        if even and a.get("strides", [1, 1]) == [1, 1]:
            return "SAME", x
        # A step of two starts one pixel earlier than TensorFlow would.
        return "VALID", tf.pad(x, [[0, 0], [top, bottom], [left, right], [0, 0]])

    def gelu(self, node, x):
        """x / sqrt(2), erf, + 1, times x, / 2: one operation on a phone."""
        erf = self.only_user(node.output[0])
        assert erf.op_type == "Erf"
        plus = self.only_user(erf.output[0])
        times = self.only_user(plus.output[0])
        half = self.only_user(times.output[0])
        assert (plus.op_type, times.op_type, half.op_type) == ("Add", "Mul", "Mul")
        return half.output[0], tf.nn.gelu(x, approximate=False)

    def write(self, shape, target):
        call = tf.function(
            self,
            input_signature=[tf.TensorSpec(shape, tf.float32)],
            autograph=False,
        )
        converter = tf.lite.TFLiteConverter.from_concrete_functions(
            [call.get_concrete_function()]
        )
        converter.optimizations = [tf.lite.Optimize.DEFAULT]
        converter.target_spec.supported_types = [tf.float16]
        with open(target, "wb") as f:
            f.write(converter.convert())

    def check(self, target, shape):
        """The largest and the mean difference for a picture of [shape]."""
        picture = np.random.default_rng(1).random(shape, np.float32) * 2 - 1
        session = onnxruntime.InferenceSession(
            self.path, providers=["CPUExecutionProvider"]
        )
        published = session.run(None, {self.input: picture.transpose(0, 3, 1, 2)})[0]
        if self.kept is None:
            published = published[0, 0]
        else:
            published = published[0][:, self.kept]
            published /= published.sum(1, keepdims=True)
        ours = tf.lite.Interpreter(target)
        ours.resize_tensor_input(0, shape)
        ours.allocate_tensors()
        ours.set_tensor(ours.get_input_details()[0]["index"], picture)
        ours.invoke()
        answer = ours.get_tensor(ours.get_output_details()[0]["index"])
        off = np.abs(answer.reshape(published.shape) - published)
        print(
            f"{os.path.basename(target)}: {os.path.getsize(target)} bytes, "
            f"{shape[1]} x {shape[2]}: off by {off.max():.4f} at most, "
            f"{off.mean():.6f} on average"
        )


def attributes(node):
    return {
        a.name: onnx.helper.get_attribute_value(a) for a in node.attribute
    }


def main(source, assets):
    lines = Network(os.path.join(source, "tiny/det/det.onnx"))
    target = os.path.join(assets, "text_lines.tflite")
    lines.write((1, 640, 640, 3), target)
    lines.check(target, (1, 320, 736, 3))

    with open(os.path.join(source, "ppocrv6_tiny_dict.txt"), encoding="utf-8") as f:
        signs = [""] + f.read().rstrip("\n").split("\n") + [" "]
    reader = Network(os.path.join(source, "tiny/rec/rec.onnx"), signs)
    target = os.path.join(assets, "text_signs.tflite")
    reader.write((1, 48, 320, 3), target)
    reader.check(target, (1, 48, 800, 3))
    print("signs:", "".join(signs[i] for i in reader.kept[1:]))


if __name__ == "__main__":
    main(*sys.argv[1:3])
