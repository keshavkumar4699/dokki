package dev.dokki.platform_android.imaging

/**
 * One pull of the finger over a picture (`BrushStroke` in vault_domain).
 *
 * Everything is a share of the picture (places of its width and height, the
 * radius of its longer edge), so what was painted on the preview lies
 * exactly there in the full-size picture too.
 *
 * [keep]: what is under it stays (the person in a cut-out, the writing on
 * a paper); otherwise it goes. [points]: `x0, y0, x1, y1, …`.
 */
internal class BrushStroke(val keep: Boolean, val radius: Float, val points: FloatArray) {
    override fun equals(other: Any?): Boolean =
        other is BrushStroke && other.keep == keep && other.radius == radius && other.points.contentEquals(points)

    override fun hashCode(): Int = (31 * radius.hashCode() + points.contentHashCode()) * 2 + if (keep) 1 else 0
}
