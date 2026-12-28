package dev.dokki.platform_android.imaging

import kotlin.math.exp
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min

/**
 * The outline drawn over the live picture (2026-12-27).
 *
 * Two clocks. The camera's: every frame says how the picture moved
 * ([FrameMotion]), and the outline moves exactly as much, so it sticks to
 * the page like paint. The page finder's: a few answers a second, each
 * about a frame already past. An answer is a *vote*, carried forward by
 * all the movement since its frame, and the last two seconds of votes
 * decide together where the page is. One odd answer — a shadow, a hand,
 * the next plank of the table — has no say against ten that agree.
 *
 * Quads are 8 floats in the working picture's pixels ([w] × [h]):
 * top-left, top-right, bottom-right, bottom-left. Times are seconds. Not
 * for more than one thread at a time.
 */
internal class PageTracker(private val w: Float, private val h: Float) {

    private class Vote(var quad: FloatArray, val weight: Float, val at: Double)

    private class Move(val frame: Long, val h: FloatArray?)

    private val diagonal = hypot(w, h)
    private val votes = ArrayList<Vote>()

    /** When the finder saw no page at all. */
    private val blanks = ArrayList<Double>()
    private val moves = ArrayDeque<Move>()
    private var now = 0.0

    /** Where the votes say the page is; [shown] follows it. */
    private var target: FloatArray? = null

    /** When [target] last had votes behind it. */
    private var backed = 0.0

    /** The movement could not be followed: what is shown may be stale. */
    private var adrift = false
    private var still = 0.0

    /** The outline to draw now, or null. */
    var shown: FloatArray? = null
        private set

    /** The page is found beyond doubt and held still: the shutter may go by itself. */
    var steady = false
        private set

    /** Share of the recent answers that agree with the outline, 0..1. */
    var trust = 0f
        private set

    fun reset() {
        votes.clear()
        blanks.clear()
        moves.clear()
        target = null
        shown = null
        steady = false
        adrift = false
        still = 0.0
        trust = 0f
    }

    /** A new camera frame, and how the picture [move]d into it (null: unknown). */
    fun frame(id: Long, time: Double, move: FloatArray?) {
        val dt = if (moves.isEmpty()) 0.0 else (time - now).coerceIn(0.0, 0.25)
        now = time
        moves.addLast(Move(id, move))
        while (moves.size > MOVES) moves.removeFirst()
        val before = shown
        if (move != null) {
            for (v in votes) v.quad = FrameMotion.carry(move, v.quad)
            target = target?.let { FrameMotion.carry(move, it) }
            shown = shown?.let { FrameMotion.carry(move, it) }
        } else if (votes.isNotEmpty()) {
            // The thread is cut: old answers no longer say where the page is.
            votes.clear()
            adrift = true
        }
        decide()
        follow(dt.toFloat())
        rest(before, dt)
    }

    /**
     * The page finder's answer about frame [id]: the outline in that
     * frame's pixels (null: no page there) and how sure it is, 0..1.
     */
    fun answer(id: Long, quad: FloatArray?, weight: Float) {
        if (quad == null) {
            blanks.add(now)
            decide()
            return
        }
        var here: FloatArray = quad
        for (m in moves) {
            if (m.frame <= id) continue
            here = FrameMotion.carry(m.h ?: return, here)
        }
        votes.add(Vote(here, weight.coerceIn(0.1f, 1f), now))
        decide()
    }

    private fun decide() {
        votes.removeAll { now - it.at > KEEP }
        blanks.removeAll { now - it > KEEP }
        val radius = diagonal * RADIUS
        var best: Vote? = null
        var bestSum = 0f
        var bestCount = 0
        for (c in votes) {
            var sum = 0f
            var count = 0
            for (v in votes) {
                if (PageEdges.worstMove(v.quad, c.quad) > radius) continue
                sum += v.weight * fade(v.at)
                count++
            }
            if (sum > bestSum) {
                best = c
                bestSum = sum
                bestCount = count
            }
        }
        var total = 0f
        for (v in votes) total += v.weight * fade(v.at)
        var none = 0f
        for (b in blanks) none += BLANK * fade(b)

        val at = target
        var own = 0f
        if (at != null) {
            for (v in votes) if (PageEdges.worstMove(v.quad, at) <= radius) own += v.weight * fade(v.at)
        }
        var centre: FloatArray? = null
        // The finder keeps seeing nothing: the page has been taken away.
        val gone = none > max(own, bestSum) * AWAY
        if (gone) {
            centre = null
        } else if (at != null && own > 0f && (own * SWITCH >= bestSum || bestCount < 3)) {
            centre = at
        } else if (best != null && none < bestSum) {
            // A new outline: two answers that agree, or one beyond doubt.
            val need = if (at == null || adrift || now - backed > PATIENCE) 2 else 3
            if (bestCount >= need || (need == 2 && best.weight > SURE)) centre = best.quad
        }
        if (centre != null) {
            target = middle(centre, radius)
            backed = now
            adrift = false
            trust = min(1f, max(own, bestSum) / (total + none + 1e-6f))
        } else {
            trust = 0f
            if (gone || now - backed > HOLD) {
                target = null
                shown = null
            }
        }
        val t = target
        if (t != null && shown == null) shown = t.copyOf()
    }

    private fun fade(at: Double): Float = exp(-(now - at) / FADE).toFloat()

    /** The middle of the votes round [centre], corner by corner, odd ones left out. */
    private fun middle(centre: FloatArray, radius: Float): FloatArray {
        val group = votes.filter { PageEdges.worstMove(it.quad, centre) <= radius }
        if (group.isEmpty()) return centre
        val out = FloatArray(8)
        val weights = FloatArray(group.size) { group[it].weight * fade(group[it].at) }
        val total = weights.sum()
        for (k in 0 until 8) {
            val order = group.indices.sortedBy { group[it].quad[k] }
            var run = 0f
            var median = group[order.last()].quad[k]
            for (i in order) {
                run += weights[i]
                if (run >= total / 2) {
                    median = group[i].quad[k]
                    break
                }
            }
            // The mean of those near the median: as sure, and it does not
            // hop from one answer to the next.
            var sum = 0f
            var by = 0f
            for (i in group.indices) {
                val d = (group[i].quad[k] - median) / (diagonal * TIGHT)
                if (d > 1f || d < -1f) continue
                val g = weights[i] * (1 - d * d)
                sum += group[i].quad[k] * g
                by += g
            }
            out[k] = if (by > 0f) sum / by else median
        }
        return out
    }

    /** [shown] slides onto [target]: unhurried when it is nearly there. */
    private fun follow(dt: Float) {
        val to = target ?: return
        val from = shown ?: return
        val far = PageEdges.worstMove(from, to) / diagonal
        if (far < DEADBAND) return
        val pace = if (far > JUMP) GLIDE else SETTLE
        val k = 1f - exp(-dt / pace)
        shown = FloatArray(8) { from[it] + (to[it] - from[it]) * k }
    }

    private fun rest(before: FloatArray?, dt: Double) {
        val q = shown
        if (q == null || before == null || dt <= 0) {
            still = 0.0
            steady = false
            return
        }
        val speed = PageEdges.worstMove(before, q) / diagonal / dt
        still = if (speed < CALM) still + dt else max(0.0, still - 2 * dt)
        val to = target
        val inside = (0 until 4).all {
            q[it * 2] > w * RIM && q[it * 2] < w * (1 - RIM) && q[it * 2 + 1] > h * RIM && q[it * 2 + 1] < h * (1 - RIM)
        }
        steady = still > 0.4 && inside && trust > 0.6f && !adrift && to != null &&
            PageEdges.worstMove(q, to) < diagonal * 0.012f &&
            votes.count { PageEdges.worstMove(it.quad, to) < diagonal * RADIUS } >= 3
        still = min(still, 1.0)
    }

    companion object {
        private const val MOVES = 90

        /** How long an answer counts, and how fast it fades, seconds. */
        private const val KEEP = 2.2
        private const val FADE = 1.2

        /** Answers this close (of the diagonal) mean the same page. */
        private const val RADIUS = 0.025f

        /** Another outline must be this many times as well backed to take over. */
        private const val SWITCH = 1.5f
        private const val TIGHT = 0.012f

        /** Seconds the outline takes to slide home: nearly there, and from afar. */
        private const val SETTLE = 0.25f
        private const val GLIDE = 0.07f
        private const val JUMP = 0.035f
        private const val DEADBAND = 0.0012f

        /** What an answer "no page" weighs. */
        private const val BLANK = 0.5f

        /** This many times the votes for a page, and there is none. */
        private const val AWAY = 2.5f

        /** Without votes this long: easier to win over, then gone. Seconds. */
        private const val PATIENCE = 0.7
        private const val HOLD = 1.0
        private const val SURE = 0.75f

        /** Slower than this (diagonals a second) is held still. */
        private const val CALM = 0.07
        private const val RIM = 0.004f
    }
}
