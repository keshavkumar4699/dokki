package dev.dokki.platform_android.imaging

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RectF
import kotlin.math.ceil
import kotlin.math.floor

/**
 * Something laid on a picture as it leaves: a drawing stretched over the
 * area, or the area filled with one [color] when there is no [png]. Places
 * are shares of the picture, from its top-left corner.
 *
 * What the marks say is the app's business (Dart paints the words with the
 * phone's own letters); here they only become part of the pixels.
 */
class Patch(
    val left: Double,
    val top: Double,
    val right: Double,
    val bottom: Double,
    val png: ByteArray?,
    val color: Int,
) {
    companion object {
        /**
         * The whole pixels an area touches on a picture of [width] ×
         * [height], as left, top, right, bottom. A bar over a number
         * reaches out to them: nothing is left half covered at its edge.
         * `pixelsOf` in dart_raster_engine.dart is its twin.
         */
        fun pixelsOf(
            left: Double,
            top: Double,
            right: Double,
            bottom: Double,
            width: Int,
            height: Int,
        ): IntArray {
            val l = floor(left * width).toInt().coerceIn(0, width - 1)
            val t = floor(top * height).toInt().coerceIn(0, height - 1)
            return intArrayOf(
                l,
                t,
                ceil(right * width).toInt().coerceIn(l + 1, width),
                ceil(bottom * height).toInt().coerceIn(t + 1, height),
            )
        }

        /**
         * [patches] drawn into [bitmap], the first at the bottom. What lies
         * under them is the picture on [background]: a see-through one is
         * flattened first. Takes [bitmap] over.
         */
        fun lay(patches: List<Patch>, bitmap: Bitmap, background: Int): Bitmap {
            if (patches.isEmpty()) return bitmap
            val flat = ImageOps.flatten(bitmap, background)
            if (flat !== bitmap) bitmap.recycle()
            val out = if (flat.isMutable) {
                flat
            } else {
                flat.copy(Bitmap.Config.ARGB_8888, true).also { flat.recycle() }
            }
            val canvas = Canvas(out)
            for (patch in patches) patch.draw(canvas, out.width, out.height)
            return out
        }
    }

    private fun draw(canvas: Canvas, width: Int, height: Int) {
        if (png == null) {
            val p = pixelsOf(left, top, right, bottom, width, height)
            canvas.drawRect(
                p[0].toFloat(),
                p[1].toFloat(),
                p[2].toFloat(),
                p[3].toFloat(),
                Paint().also { it.color = color },
            )
            return
        }
        val drawn = BitmapFactory.decodeByteArray(png, 0, png.size) ?: throw UndecodableImageException()
        try {
            canvas.drawBitmap(
                drawn,
                null,
                RectF(
                    (left * width).toFloat(),
                    (top * height).toFloat(),
                    (right * width).toFloat(),
                    (bottom * height).toFloat(),
                ),
                Paint(Paint.FILTER_BITMAP_FLAG),
            )
        } finally {
            drawn.recycle()
        }
    }
}
