package dev.dokki.platform_android.imaging

import kotlin.math.hypot

/**
 * Turns the detector's frame-by-frame answers into an outline that holds
 * still (2026-10-20). A detector run on a moving phone answers a little
 * differently every frame, misses a frame now and then, and sometimes
 * prefers another rectangle for a single frame (a photo box inside a
 * card, a shadow). Drawn as-is, the outline shivers and jumps. Here:
 *
 * - a page is shown only once it has been seen in [confirmFrames]
 *   frames running, so a one-frame false find never flashes up;
 * - a shown page survives up to [holdFrames] missed frames;
 * - a *different* outline replaces the shown one only after it persists
 *   for [switchFrames] frames, so a single odd frame cannot steal it;
 * - the same page's corners are smoothed (exponential average,
 *   [smoothing] weight to the new frame), and movements below
 *   [deadband] are ignored, so detector noise does not wobble the line;
 * - [steady] turns on after [steadyFrames] frames in which the page
 *   moved less than [steadyMotion] — the moment to take the shot.
 *
 * Quads are 8 floats, corners TL, TR, BR, BL, normalised to 0..1 of the
 * upright frame; distances are mean corner distances in those units.
 */
internal class QuadTracker(
    private val confirmFrames: Int = 2,
    private val holdFrames: Int = 6,
    private val switchFrames: Int = 3,
    private val near: Float = 0.07f,
    private val deadband: Float = 0.003f,
    private val smoothing: Float = 0.4f,
    private val steadyFrames: Int = 4,
    private val steadyMotion: Float = 0.015f,
) {
    /** The outline to draw, or null. */
    var shown: FloatArray? = null
        private set

    /** The page has held still long enough to shoot. */
    var steady: Boolean = false
        private set

    private var candidate: FloatArray? = null
    private var candidateCount = 0
    private var misses = 0
    private var stillCount = 0

    fun reset() {
        shown = null
        steady = false
        candidate = null
        candidateCount = 0
        misses = 0
        stillCount = 0
    }

    /** One frame's detection (null: nothing found); returns [shown]. */
    fun update(detected: FloatArray?): FloatArray? {
        if (detected == null) {
            misses++
            stillCount = 0
            steady = false
            candidate = null
            candidateCount = 0
            if (misses > holdFrames) shown = null
            return shown
        }
        misses = 0
        val current = shown
        if (current == null) {
            if (consider(detected) >= confirmFrames) {
                shown = candidate
                candidate = null
                candidateCount = 0
            }
            return shown
        }
        val motion = distance(current, detected)
        if (motion < near) {
            candidate = null
            candidateCount = 0
            if (motion > deadband) {
                shown = FloatArray(8) { i -> current[i] + (detected[i] - current[i]) * smoothing }
            }
            stillCount = if (motion < steadyMotion) stillCount + 1 else 0
            steady = stillCount >= steadyFrames
        } else {
            stillCount = 0
            steady = false
            if (consider(detected) >= switchFrames) {
                shown = candidate
                candidate = null
                candidateCount = 0
            }
        }
        return shown
    }

    /** Counts [detected] towards the pending candidate; returns its count. */
    private fun consider(detected: FloatArray): Int {
        val pending = candidate
        if (pending != null && distance(pending, detected) < near) {
            candidateCount++
            // Follow it while it is being confirmed.
            candidate = FloatArray(8) { i -> (pending[i] + detected[i]) / 2 }
        } else {
            candidate = detected.copyOf()
            candidateCount = 1
        }
        return candidateCount
    }

    companion object {
        /** Mean distance between corresponding corners. */
        fun distance(a: FloatArray, b: FloatArray): Float {
            var sum = 0f
            for (i in 0 until 4) {
                sum += hypot(a[i * 2] - b[i * 2], a[i * 2 + 1] - b[i * 2 + 1])
            }
            return sum / 4
        }
    }
}
