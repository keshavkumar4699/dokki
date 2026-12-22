package dev.dokki.platform_android

import kotlin.math.abs
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/** Corners found in a sensor-oriented analysis frame, turned upright. */
class ScannerGeometryTest {
    // One corner at (40, 30) of a 400 × 300 landscape frame: 10 % across,
    // 10 % down — the top-left of the sensor image.
    private val corner = floatArrayOf(40f, 30f, 360f, 30f, 360f, 270f, 40f, 270f)

    private fun first(rotation: Int) =
        ScannerChannel.upright(corner, 400, 300, rotation).take(2)

    private fun assertNear(expected: List<Double>, actual: List<Double>) {
        assertEquals(expected.size, actual.size)
        for (i in expected.indices) {
            assertTrue(abs(expected[i] - actual[i]) < 1e-9, "$expected != $actual")
        }
    }

    @Test
    fun `no rotation keeps normalised sensor coordinates`() {
        assertNear(listOf(0.1, 0.1), first(0))
    }

    @Test
    fun `a 90 degree sensor puts the sensor's top-left at the top-right`() {
        // Rotating the frame 90° clockwise: x' = 1 - y, y' = x.
        assertNear(listOf(0.9, 0.1), first(90))
    }

    @Test
    fun `180 and 270 degrees turn the same way`() {
        assertNear(listOf(0.9, 0.9), first(180))
        assertNear(listOf(0.1, 0.9), first(270))
        assertEquals(8, ScannerChannel.upright(corner, 400, 300, 90).size)
    }
}
