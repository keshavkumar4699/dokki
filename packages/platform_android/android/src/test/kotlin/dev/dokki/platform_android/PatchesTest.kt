package dev.dokki.platform_android

import dev.dokki.platform_android.imaging.Patch
import org.junit.Test
import kotlin.test.assertContentEquals

/** Where a mark's area falls on the pixels. The Dart twin has the same cases (dart_raster_engine_test.dart). */
class PatchesTest {
    private fun at(l: Double, t: Double, r: Double, b: Double, w: Int, h: Int) =
        Patch.pixelsOf(l, t, r, b, w, h).toList()

    @Test
    fun `a bar reaches out to whole pixels`() {
        // 10.4 .. 29.6 across, 5.2 .. 9.9 down.
        assertContentEquals(listOf(10, 5, 30, 10), at(0.104, 0.052, 0.296, 0.099, 100, 100))
    }

    @Test
    fun `a bar that ends on a pixel ends there`() {
        assertContentEquals(listOf(25, 50, 75, 100), at(0.25, 0.5, 0.75, 1.0, 100, 100))
    }

    @Test
    fun `the whole picture stays within it`() {
        assertContentEquals(listOf(0, 0, 331, 97), at(0.0, 0.0, 1.0, 1.0, 331, 97))
    }

    @Test
    fun `the thinnest bar is a pixel, at the far edge too`() {
        assertContentEquals(listOf(9, 9, 10, 10), at(0.9999, 0.9999, 1.0, 1.0, 10, 10))
        assertContentEquals(listOf(0, 0, 1, 1), at(0.0, 0.0, 0.00001, 0.00001, 10, 10))
    }
}
