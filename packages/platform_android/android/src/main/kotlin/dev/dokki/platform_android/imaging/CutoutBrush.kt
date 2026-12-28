package dev.dokki.platform_android.imaging

import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt
import kotlin.math.sqrt

/**
 * The user's own hand on the cut-out (2026-12-28): each stroke wipes the
 * mask away or brings it back along a line, whatever the networks thought.
 *
 * Everything is a share of the picture — places of its width and height,
 * the radius of its longer edge — so what was painted on the preview lies
 * exactly there in the full-size picture too.
 */
internal object CutoutBrush {

    /**
     * One pull of the finger. [keep]: what is under it belongs to the
     * person; otherwise it goes. [points]: `x0, y0, x1, y1, …`.
     */
    class Stroke(val keep: Boolean, val radius: Float, val points: FloatArray) {
        override fun equals(other: Any?): Boolean =
            other is Stroke && other.keep == keep && other.radius == radius && other.points.contentEquals(points)

        override fun hashCode(): Int = (31 * radius.hashCode() + points.contentHashCode()) * 2 + if (keep) 1 else 0
    }

    /** From here outwards a stroke fades, up to [SOFT] of its radius. */
    private const val FIRM = 0.8f
    private const val SOFT = 1.2f

    /** [mask] ([mw] × [mh], 255 = the person) with [stroke] painted into it. A new array. */
    fun paint(mask: ByteArray, mw: Int, mh: Int, stroke: Stroke): ByteArray {
        val out = mask.copyOf()
        val count = stroke.points.size / 2
        if (count == 0) return out
        val radius = max(0.75f, stroke.radius * max(mw, mh))
        val reach = radius * SOFT
        // How much of each pixel the stroke covers. Its parts overlap where
        // they meet, so the coverage is collected first and applied once.
        val cover = ByteArray(mw * mh)
        var x0 = stroke.points[0] * mw
        var y0 = stroke.points[1] * mh
        for (k in 0 until max(1, count - 1)) {
            val x1 = if (count == 1) x0 else stroke.points[2 * k + 2] * mw
            val y1 = if (count == 1) y0 else stroke.points[2 * k + 3] * mh
            line(cover, mw, mh, x0, y0, x1, y1, radius, reach)
            x0 = x1
            y0 = y1
        }
        for (i in out.indices) {
            val c = cover[i].toInt() and 0xFF
            if (c == 0) continue
            val m = out[i].toInt() and 0xFF
            out[i] = (if (stroke.keep) m + ((255 - m) * c + 127) / 255 else (m * (255 - c) + 127) / 255).toByte()
        }
        return out
    }

    private fun line(
        cover: ByteArray,
        mw: Int,
        mh: Int,
        x0: Float,
        y0: Float,
        x1: Float,
        y1: Float,
        radius: Float,
        reach: Float,
    ) {
        val dx = x1 - x0
        val dy = y1 - y0
        val length = dx * dx + dy * dy
        val left = max(0, (min(x0, x1) - reach).toInt())
        val right = min(mw - 1, (max(x0, x1) + reach).toInt() + 1)
        val top = max(0, (min(y0, y1) - reach).toInt())
        val bottom = min(mh - 1, (max(y0, y1) + reach).toInt() + 1)
        val firm = radius * FIRM
        for (y in top..bottom) for (x in left..right) {
            val px = x + 0.5f - x0
            val py = y + 0.5f - y0
            val t = if (length <= 0f) 0f else ((px * dx + py * dy) / length).coerceIn(0f, 1f)
            val ex = px - t * dx
            val ey = py - t * dy
            val far = sqrt(ex * ex + ey * ey)
            if (far >= reach) continue
            val s = if (far <= firm) 1f else (reach - far) / (reach - firm)
            val c = (s * s * (3 - 2 * s) * 255f).roundToInt()
            val i = y * mw + x
            if (c > (cover[i].toInt() and 0xFF)) cover[i] = c.toByte()
        }
    }
}
