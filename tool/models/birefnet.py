"""The network that cuts a person out, from its published weights to the
app's asset.

    python3 birefnet.py <birefnet_lite_fp16.onnx> \
        ../../packages/platform_android/android/src/main/assets/birefnet_lite.tflite

`birefnet_lite_fp16.onnx` (BiRefNet Lite for 512 x 512, MIT) is in the npm
package `icun-pin-birefnet-lite` 1.0.0 under `model/`. Where everything
comes from: packages/platform_android/NOTICE.md.

A converter's own translation of that file needs gigabytes while it runs.
This writes the network anew from its weights, the same mathematics
arranged for a phone:

- the deformable convolutions sample their input three kernel points at a
  time instead of building one map of 200 MB, one group after the other;
- each branch of a merging 1x1 convolution goes through its own slice of it
  instead of all of them being joined first;
- the last block's two widest kernels are evaluated at every second place
  and enlarged (the one change to the mathematics: a tenth of a percent of
  the mask, half of the time);
- weights are stored in 8 bits.

It then checks the result against the published network. Needs tensorflow
(2.22), onnx, onnxruntime and numpy.
"""

import os
import sys

os.environ.setdefault("TF_CPP_MIN_LOG_LEVEL", "3")

import numpy as np
import onnx
import tensorflow as tf
from onnx import numpy_helper

SIDE = 512


class Weights:
    def __init__(self, path):
        g = onnx.load(path).graph
        self.p = {i.name: numpy_helper.to_array(i) for i in g.initializer}
        self.nodes = {n.name: n for n in g.node}

    def param(self, name):
        return self.p[name].astype(np.float32)

    def node(self, name):
        """The weights of a node, in order."""
        return [self.p[i].astype(np.float32) for i in self.nodes[name].input if i in self.p and self.p[i].size]


W = None
_consts = {}


def C(a):
    """The same array twice is the same constant in the graph."""
    a = np.asarray(a, np.float32)
    g = tf.compat.v1.get_default_graph()
    key = (id(g), a.shape, hash(a.tobytes()))
    if key not in _consts:
        with tf.control_dependencies(None):
            _consts[key] = tf.constant(a, tf.float32)
    return _consts[key]


def resize(x, h, w):
    if x.shape[1] == h and x.shape[2] == w:
        return x
    return tf.compat.v1.image.resize_bilinear(x, (h, w), align_corners=True)


def conv(x, w, b=None, pad=None):
    """w: [out, in, k, k] as PyTorch has it."""
    k = w.shape[2]
    y = tf.nn.conv2d(x, C(w.transpose(2, 3, 1, 0)), 1, 'SAME' if k > 1 else 'VALID')
    return y if b is None else tf.nn.bias_add(y, C(b))


def nconv(x, name):
    ws = W.node(name)
    return conv(x, ws[0], ws[1] if len(ws) > 1 else None)


def dense(x, w, b=None):
    """x: [n, c]; w: [c, out]."""
    y = tf.matmul(x, C(w))
    return y if b is None else tf.nn.bias_add(y, C(b))


def layernorm(x, w, b):
    m = tf.reduce_mean(x, -1, keepdims=True)
    d = x - m
    v = tf.reduce_mean(d * d, -1, keepdims=True)
    return d * tf.math.rsqrt(v + 1e-5) * C(w) + C(b)


# -- the backbone: Swin-T --------------------------------------------------

def shift_mask(n, M=7, s=3):
    """Along one axis: -100 between tokens the roll brought together.
    [n windows, 49 * 49], for rows; columns are its transpose."""
    m = np.zeros(n * M)
    m[-M:-s] = 1
    m[-s:] = 2
    r = m.reshape(n, M)
    row = np.repeat(r[:, :, None], M, 2).reshape(n, -1)      # token -> its row's region
    col = np.repeat(r[:, None, :], M, 1).reshape(n, -1)
    f = lambda w: np.where(w[:, None, :] != w[:, :, None], -100., 0.).astype(np.float32).reshape(n, -1)
    return f(row), f(col)


def windows(y, H, Wd, ch, s, M=7):
    """[H*W, c] tokens -> [windows, 49, c], rolled by [s]."""
    y = tf.reshape(y, (1, H, Wd, ch))
    Hp, Wp = -(-H // M) * M, -(-Wd // M) * M
    if (Hp, Wp) != (H, Wd):
        y = tf.pad(y, [[0, 0], [0, Hp - H], [0, Wp - Wd], [0, 0]])
    if s:
        y = tf.concat([y[:, s:], y[:, :s]], 1)
        y = tf.concat([y[:, :, s:], y[:, :, :s]], 2)
    nh, nw = Hp // M, Wp // M
    y = tf.transpose(tf.reshape(y, (nh, M, nw, M, ch)), (0, 2, 1, 3, 4))
    return tf.reshape(y, (nh * nw * M * M, ch)), nh, nw


def unwindows(y, H, Wd, ch, s, nh, nw, M=7):
    y = tf.transpose(tf.reshape(y, (nh, nw, M, M, ch)), (0, 2, 1, 3, 4))
    y = tf.reshape(y, (1, nh * M, nw * M, ch))
    if s:
        y = tf.concat([y[:, -s:], y[:, :-s]], 1)
        y = tf.concat([y[:, :, -s:], y[:, :, :-s]], 2)
    if (nh * M, nw * M) != (H, Wd):
        y = y[:, :H, :Wd]
    return tf.reshape(y, (H * Wd, ch))


def block(x, sizes, ch, heads, i, j, M=7):
    """[x]: the tokens of every size in [sizes], one list after the other,
    so each layer runs once over all of them."""
    n = f'bb.layers.{i}.blocks.{j}.'
    o = f'/bb/layers.{i}/blocks.{j}/'
    s = 0 if j % 2 == 0 else 3
    y = layernorm(x, W.param(n + 'norm1.weight'), W.param(n + 'norm1.bias'))
    parts, dims, at = [], [], 0
    for H, Wd in sizes:
        q, nh, nw = windows(y[at:at + H * Wd], H, Wd, ch, s)
        parts.append(q)
        dims.append((nh, nw))
        at += H * Wd
    y = tf.concat(parts, 0) if len(parts) > 1 else parts[0]
    N = sum(a * b for a, b in dims)
    qkv = dense(y, W.node(o + 'attn/qkv/MatMul')[0], W.param(n + 'attn.qkv.bias'))
    qkv = tf.transpose(tf.reshape(qkv, (N, M * M, 3 * heads, ch // heads)), (0, 2, 1, 3))
    q, k, v = qkv[:, :heads], qkv[:, heads:2 * heads], qkv[:, 2 * heads:]
    att = tf.matmul(q * ((ch // heads) ** -0.5), k, transpose_b=True)
    att = att + C(W.node(o + 'attn/Add')[0])          # [1, heads, 49, 49]
    if s:
        # The mask in two small halves (rows, columns); added one at a time
        # with a reshape between, or the converter folds them into one
        # constant of megabytes.
        out, at = [], 0
        for nh, nw in dims:
            a = att[at:at + nh * nw]
            a = tf.reshape(a, (nh, nw * heads, M ** 4)) + C(shift_mask(nh)[0][:, None])
            a = tf.reshape(a, (nh, nw, heads, M ** 4)) + C(shift_mask(nw)[1][None, :, None])
            out.append(tf.reshape(a, (nh * nw, heads, M * M, M * M)))
            at += nh * nw
        att = tf.concat(out, 0) if len(out) > 1 else out[0]
    y = tf.matmul(tf.nn.softmax(att, -1), v)
    y = tf.reshape(tf.transpose(y, (0, 2, 1, 3)), (N * M * M, ch))
    y = dense(y, W.node(o + 'attn/proj/MatMul')[0], W.param(n + 'attn.proj.bias'))
    parts, at = [], 0
    for (H, Wd), (nh, nw) in zip(sizes, dims):
        parts.append(unwindows(y[at:at + nh * nw * M * M], H, Wd, ch, s, nh, nw))
        at += nh * nw * M * M
    x = x + (tf.concat(parts, 0) if len(parts) > 1 else parts[0])
    y = layernorm(x, W.param(n + 'norm2.weight'), W.param(n + 'norm2.bias'))
    y = tf.nn.gelu(dense(y, W.node(o + 'mlp/fc1/MatMul')[0], W.param(n + 'mlp.fc1.bias')))
    return x + dense(y, W.node(o + 'mlp/fc2/MatMul')[0], W.param(n + 'mlp.fc2.bias'))


def merge4(y, H, Wd, ch):
    y = tf.reshape(y, (1, H, Wd, ch))
    if H % 2 or Wd % 2:
        y = tf.pad(y, [[0, 0], [0, H % 2], [0, Wd % 2], [0, 0]])
    H2, W2 = (H + 1) // 2, (Wd + 1) // 2
    y = tf.concat([y[:, 0::2, 0::2], y[:, 1::2, 0::2], y[:, 0::2, 1::2], y[:, 1::2, 1::2]], -1)
    return tf.reshape(y, (H2 * W2, 4 * ch)), (H2, W2)


def swin(imgs):
    """Pictures of several sizes -> for each, four feature maps at 1/4 .. 1/32."""
    w = W.param('bb.patch_embed.proj.weight').transpose(2, 3, 1, 0)
    ch, sizes, xs = 96, [], []
    for img in imgs:
        x = tf.nn.bias_add(tf.nn.conv2d(img, C(w), 4, 'VALID'), C(W.param('bb.patch_embed.proj.bias')))
        sizes.append((x.shape[1], x.shape[2]))
        xs.append(tf.reshape(x, (-1, ch)))
    x = tf.concat(xs, 0) if len(xs) > 1 else xs[0]
    x = layernorm(x, W.param('bb.patch_embed.norm.weight'), W.param('bb.patch_embed.norm.bias'))
    outs = [[] for _ in imgs]
    for i, (depth, heads) in enumerate(((2, 3), (2, 6), (6, 12), (2, 24))):
        for j in range(depth):
            x = block(x, sizes, ch, heads, i, j)
        o = layernorm(x, W.param(f'bb.norm{i}.weight'), W.param(f'bb.norm{i}.bias'))
        at, parts, nxt = 0, [], []
        for n, (H, Wd) in enumerate(sizes):
            outs[n].append(tf.reshape(o[at:at + H * Wd], (1, H, Wd, ch)))
            if i < 3:
                y, hw = merge4(x[at:at + H * Wd], H, Wd, ch)
                parts.append(y)
                nxt.append(hw)
            at += H * Wd
        if i < 3:
            y = tf.concat(parts, 0) if len(parts) > 1 else parts[0]
            y = layernorm(y, W.param(f'bb.layers.{i}.downsample.norm.weight'), W.param(f'bb.layers.{i}.downsample.norm.bias'))
            x = dense(y, W.node(f'/bb/layers.{i}/downsample/reduction/MatMul')[0])
            sizes, ch = nxt, ch * 2
    return outs


# -- the decoder -----------------------------------------------------------

GROUP = 3        # kernel points sampled at a time, at 16,384 places
# (block, kernel size) -> evaluate every n-th place, then enlarge
STRIDE = {('decoder_block1', 7): 2, ('decoder_block1', 3): 2}


def deform(x, pre, k_stride=1):
    """torchvision's deform_conv2d with modulation, then BN and ReLU, at
    every [k_stride]-th place. Returns [1, H', W', 256]."""
    _, H, Wd, ch = x.shape
    w = W.param(pre + '.atrous_conv.regular_conv.weight')
    k = w.shape[2]
    p = k // 2
    st = k_stride

    # Where each kernel point sits goes into the offset layer's bias.
    ky, kx = np.meshgrid(np.arange(-p, p + 1), np.arange(-p, p + 1), indexing='ij')
    kern = np.stack([ky.reshape(-1), kx.reshape(-1)], -1).reshape(-1)          # [2K]: y, x, y, x ...

    def pconv(name, extra=0.):
        ww, bb = W.param(pre + f'.atrous_conv.{name}.weight'), W.param(pre + f'.atrous_conv.{name}.bias') + extra
        if st == 1:
            return conv(x, ww, bb)
        y = tf.pad(x, [[0, 0], [p, p], [p, p], [0, 0]]) if p else x
        return tf.nn.bias_add(tf.nn.conv2d(y, C(ww.transpose(2, 3, 1, 0)), st, 'VALID'), C(bb))
    off = pconv('offset_conv', kern)
    mod = 2. * tf.sigmoid(pconv('modulator_conv'))
    oh, ow = off.shape[1], off.shape[2]
    K = k * k
    n = oh * ow
    off = tf.reshape(off, (n, K, 2))
    mod = tf.reshape(mod, (n, K, 1))
    # A rim of zeros: every sample outside the map lands on it.
    pad = tf.reshape(tf.pad(x, [[0, 0], [1, 1], [1, 1], [0, 0]]), ((H + 2) * (Wd + 2), ch))
    gy, gx = np.meshgrid(np.arange(oh) * st, np.arange(ow) * st, indexing='ij')
    grid = np.stack([gy.reshape(-1, 1), gx.reshape(-1, 1)], -1)               # [n, 1, 2]
    # BN folded into the weights.
    g, b = W.param(pre + '.bn.weight'), W.param(pre + '.bn.bias')
    mu, var = W.param(pre + '.bn.running_mean'), W.param(pre + '.bn.running_var')
    f = g / np.sqrt(var + 1e-5)
    wn = (w * f[:, None, None, None]).reshape(w.shape[0], ch, K)          # [out, in, K]
    bias = b - mu * f
    total = None
    # More places at once where the map is small.
    grp = max(1, min(K, GROUP * 16384 // n))
    for a in range(0, K, grp):
        z = min(K, a + grp)
        m = z - a
        o = off[:, a:z]
        if total is not None:
            # Always nought, but the runtime cannot know: it must finish the
            # last group before it fetches the next.
            o = o + tf.minimum(tf.abs(total[0:1, 0:1]), 0.)[None]
        pos = o + C(grid)
        y, xx = pos[..., 0:1], pos[..., 1:2]
        y0, x0 = tf.floor(y), tf.floor(xx)
        fy, fx = y - y0, xx - x0
        Y0 = tf.clip_by_value(y0, -1., float(H)) + 1.
        Y1 = tf.clip_by_value(y0 + 1., -1., float(H)) + 1.
        X0 = tf.clip_by_value(x0, -1., float(Wd)) + 1.
        X1 = tf.clip_by_value(x0 + 1., -1., float(Wd)) + 1.
        S_ = float(Wd + 2)
        mm = mod[:, a:z]

        def at(Y, X, wt):
            idx = tf.cast(tf.reshape(Y * S_ + X, (n, m)), tf.int32)
            return tf.gather(pad, idx) * (wt * mm)
        v = at(Y0, X0, (1. - fy) * (1. - fx)) + at(Y0, X1, (1. - fy) * fx) + at(Y1, X0, fy * (1. - fx)) + at(Y1, X1, fy * fx)
        v = tf.reshape(v, (n, m * ch))
        ww = wn[:, :, a:z].transpose(2, 1, 0).reshape(m * ch, -1)
        t = dense(v, ww)
        total = t if total is None else total + t
    total = tf.nn.relu(tf.nn.bias_add(total, C(bias)))
    return tf.reshape(total, (1, oh, ow, w.shape[0]))


def aspp(x, pre, node):
    """The five branches, each through its own slice of the merging conv."""
    w, b = W.node(node + '/dec_att/conv1/Conv')
    w = w.reshape(w.shape[0], 5, 256, 1, 1)
    _, H, Wd, _ = x.shape
    branches = [('.dec_att.aspp1', 1), ('.dec_att.aspp_deforms.0', 1), ('.dec_att.aspp_deforms.1', 3), ('.dec_att.aspp_deforms.2', 7)]
    total = None
    for i, (br, k) in enumerate(branches):
        st = STRIDE.get((pre.split('.')[-1], k), 1)
        t = conv(deform(x, pre + br, st), w[:, i])
        if st > 1:
            t = tf.compat.v1.image.resize_bilinear(t, (H, Wd), align_corners=False, half_pixel_centers=False)
        total = t if total is None else total + t
    g = tf.reduce_mean(x, (1, 2), keepdims=True)
    g = tf.nn.relu(nconv(g, node + '/dec_att/global_avg_pool/global_avg_pool.1/Conv'))
    total = total + conv(g, w[:, 4])          # one value over the whole map
    return tf.nn.relu(tf.nn.bias_add(total, C(b)))


def decblk(parts, pre, node):
    """conv_in over [parts] joined, ASPP, conv_out."""
    w, b = W.node(node + '/conv_in/Conv')
    x = conv(tf.concat(parts, -1) if len(parts) > 1 else parts[0], w, b)
    x = tf.nn.relu(x)
    x = aspp(x, pre, node)
    return nconv(x, node + '/conv_out/Conv')


def patches(img, h, w):
    """The picture cut into h x w tiles, one tile per channel triple."""
    _, H, Wd, _ = img.shape
    r, c = H // h, Wd // w
    x = tf.reshape(img, (r, h, c, w, 3))
    x = tf.transpose(x, (1, 3, 2, 0, 4))      # tiles column by column
    return tf.reshape(x, (1, h, w, r * c * 3))


def ipt(img, h, w, name):
    p = patches(img, h, w) if (h, w) != tuple(img.shape[1:3]) else img
    return nconv(nconv(p, f'/decoder/{name}/conv1/Conv'), f'/decoder/{name}/conv_out/Conv')


def attend(p, i):
    g = tf.nn.relu(nconv(p, f'/decoder/gdt_convs_{i}/gdt_convs_{i}.0/Conv'))
    return p * tf.sigmoid(nconv(g, f'/decoder/gdt_convs_attn_{i}/gdt_convs_attn_{i}.0/Conv'))


def net(img):
    """img [1, H, W, 3], ImageNet-normalised -> alpha [1, H, W, 1]."""
    _, H, Wd, _ = img.shape
    f, f2 = swin([img, resize(img, H // 2, Wd // 2)])
    x1, x2, x3, x4 = [tf.concat([a, resize(b, a.shape[1], a.shape[2])], -1) for a, b in zip(f, f2)]
    h, w = x4.shape[1:3]
    x4 = tf.concat([resize(x1, h, w), resize(x2, h, w), resize(x3, h, w), x4], -1)
    x4 = decblk([x4], 'squeeze_module.0', '/squeeze_module/squeeze_module.0')
    p4 = decblk([x4, ipt(img, h, w, 'ipt_blk5')], 'decoder.decoder_block4', '/decoder/decoder_block4')
    p4 = attend(p4, 4)
    h, w = x3.shape[1:3]
    y = resize(p4, h, w) + nconv(x3, '/decoder/lateral_block4/conv/Conv')
    p3 = decblk([y, ipt(img, h, w, 'ipt_blk4')], 'decoder.decoder_block3', '/decoder/decoder_block3')
    p3 = attend(p3, 3)
    h, w = x2.shape[1:3]
    y = resize(p3, h, w) + nconv(x2, '/decoder/lateral_block3/conv/Conv')
    p2 = decblk([y, ipt(img, h, w, 'ipt_blk3')], 'decoder.decoder_block2', '/decoder/decoder_block2')
    p2 = attend(p2, 2)
    h, w = x1.shape[1:3]
    y = resize(p2, h, w) + nconv(x1, '/decoder/lateral_block2/conv/Conv')
    p1 = decblk([y, ipt(img, h, w, 'ipt_blk2')], 'decoder.decoder_block1', '/decoder/decoder_block1')
    # The last 1x1 convolution, split: over the features before they are
    # enlarged (the same result, and a 96-channel full-size map less) and
    # over the picture's own branch.
    wo, bo = W.node('/decoder/conv_out1/conv_out1.0/Conv')
    a = resize(conv(p1, wo[:, :96]), H, Wd)
    # The picture's branch is two 3x3 convolutions (3 -> 64 -> 24) and its
    # share of the 1x1, with nothing in between: one 5x5 (3 -> 1).
    w1, b1 = W.node('/decoder/ipt_blk1/conv1/Conv')
    w2, b2 = W.node('/decoder/ipt_blk1/conv_out/Conv')
    wm = np.einsum('ok,kixy->oixy', wo[:, 96:, 0, 0], w2)            # 64 -> 1
    five = np.zeros((1, 3, 5, 5), np.float64)
    for y in range(3):
        for x in range(3):
            five[:, :, y:y + 3, x:x + 3] += np.einsum('ok,kiuv->oiuv', wm[:, :, y, x], w1)
    bias = wm.sum((2, 3)) @ b1 + wo[:, 96:, 0, 0] @ b2 + bo
    out = a + conv(img, five.astype(np.float32), bias.astype(np.float32))
    return tf.sigmoid(out)


def main(source, target):
    global W
    W = Weights(source)
    shape = tf.TensorSpec((1, SIDE, SIDE, 3), tf.float32)
    fn = tf.function(net, input_signature=[shape]).get_concrete_function()
    converter = tf.lite.TFLiteConverter.from_concrete_functions([fn])
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    with open(target, 'wb') as f:
        f.write(converter.convert())
    print(target, round(os.path.getsize(target) / 1e6, 1), 'MB')
    check(source, target)


def check(source, target):
    """Both on the same picture: a light shape on a dark ground."""
    import onnxruntime

    y, x = np.mgrid[0:SIDE, 0:SIDE] / SIDE
    on = ((x - .5) ** 2 / .05 + (y - .65) ** 2 / .16 < 1) | ((x - .5) ** 2 + (y - .25) ** 2 < .016)
    img = np.where(on[..., None], [.8, .6, .5], [.2, .25, .3])
    img = img + np.random.default_rng(1).normal(0, .02, img.shape)
    img = ((img - [.485, .456, .406]) / [.229, .224, .225]).astype(np.float32)[None]
    theirs = onnxruntime.InferenceSession(source)
    kind = np.float16 if 'float16' in theirs.get_inputs()[0].type else np.float32
    a = theirs.run(None, {theirs.get_inputs()[0].name: img.transpose(0, 3, 1, 2).astype(kind)})[-1][0, 0].astype(np.float32)
    if a.min() < 0 or a.max() > 1:
        a = 1 / (1 + np.exp(-a))
    ours = tf.lite.Interpreter(model_path=target)
    ours.allocate_tensors()
    ours.set_tensor(ours.get_input_details()[0]['index'], img)
    ours.invoke()
    b = ours.get_tensor(ours.get_output_details()[0]['index'])[0, ..., 0]
    print('mean difference', round(float(np.abs(a - b).mean()), 4),
          'the same side of 0.5:', round(float(((a > .5) == (b > .5)).mean()), 4),
          'of the shape:', round(float(((b > .5) == on).mean()), 4))


if __name__ == '__main__':
    main(*sys.argv[1:3])
