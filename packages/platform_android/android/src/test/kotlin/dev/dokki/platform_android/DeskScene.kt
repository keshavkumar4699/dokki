package dev.dokki.platform_android

import kotlin.math.hypot
import kotlin.random.Random

/** A made-up desk with a page on it, as the Lab bytes the page finder reads. */
internal class DeskScene(val w: Int = 360, val h: Int = 480) {
    val lab = ByteArray(w * h * 3)

    fun fill(q: FloatArray?, l: Int, a: Int = 128, b: Int = 128, noise: Int = 0, seed: Int = 1): DeskScene {
        val r = Random(seed)
        for (y in 0 until h) for (x in 0 until w) {
            if (q != null && !inside(q, x + 0.5f, y + 0.5f)) continue
            set(x, y, l + if (noise == 0) 0 else r.nextInt(-noise, noise + 1), a, b)
        }
        return this
    }

    /** Planks: stripes of two browns, [size] px wide, lying across. */
    fun planks(size: Int): DeskScene {
        for (y in 0 until h) for (x in 0 until w) {
            val dark = (y / size) % 2 == 0
            set(x, y, if (dark) 90 else 130, 140, 150)
        }
        return this
    }

    /** A line [thick] px wide round [q], as a certificate's frame is printed. */
    fun frame(q: FloatArray, l: Int, thick: Float = 2f): DeskScene {
        for (y in 0 until h) for (x in 0 until w) {
            val d = (0 until 4).minOf { distance(q, it, x + 0.5f, y + 0.5f) }
            if (d <= thick / 2) set(x, y, l, 128, 128)
        }
        return this
    }

    private fun set(x: Int, y: Int, l: Int, a: Int, b: Int) {
        val p = (y * w + x) * 3
        lab[p] = l.coerceIn(0, 255).toByte()
        lab[p + 1] = a.toByte()
        lab[p + 2] = b.toByte()
    }

    private fun inside(q: FloatArray, x: Float, y: Float): Boolean = (0 until 4).all { i ->
        val j = (i + 1) % 4
        (q[j * 2] - q[i * 2]) * (y - q[i * 2 + 1]) - (q[j * 2 + 1] - q[i * 2 + 1]) * (x - q[i * 2]) >= 0
    }

    private fun distance(q: FloatArray, i: Int, x: Float, y: Float): Float {
        val j = (i + 1) % 4
        val dx = q[j * 2] - q[i * 2]
        val dy = q[j * 2 + 1] - q[i * 2 + 1]
        val t = (((x - q[i * 2]) * dx + (y - q[i * 2 + 1]) * dy) / (dx * dx + dy * dy)).coerceIn(0f, 1f)
        return hypot(x - q[i * 2] - dx * t, y - q[i * 2 + 1] - dy * t)
    }

    companion object {
        /** A page held a little askew. */
        val page = floatArrayOf(80f, 90f, 290f, 100f, 282f, 392f, 72f, 380f)

        fun grown(q: FloatArray, by: Float): FloatArray {
            val cx = (q[0] + q[2] + q[4] + q[6]) / 4
            val cy = (q[1] + q[3] + q[5] + q[7]) / 4
            return FloatArray(8) {
                val c = if (it % 2 == 0) cx else cy
                q[it] + if (q[it] > c) by else -by
            }
        }
    }
}
