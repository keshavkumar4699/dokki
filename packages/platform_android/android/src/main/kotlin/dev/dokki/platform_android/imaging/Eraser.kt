package dev.dokki.platform_android.imaging

import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min

/**
 * The eraser (`EraseOp`): what a finger, a stain, a punch hole or a stray
 * stroke of the pen covered becomes clean paper again, on plain ARGB arrays.
 *
 * The paper is taken from around the brush, never from under it: every
 * place asks in sixteen directions what the paper is like where the brush
 * ends, and believes the answers that agree. Its shade then runs on through
 * the wiped place, and so does the edge of a shadow or of a coloured band,
 * where inpainting would drag the nearest letters in.
 *
 * A stroke that keeps the writing ([BrushStroke.keep]) takes the stain and
 * leaves the ink: what is under it is measured against its own ground,
 * stain and all, and put on the clean paper. Where there is no stain it
 * changes nothing, or the palest strokes of a pen would go with it. Coffee,
 * tea and rust are told from ink by their red ([asInk]).
 *
 * Integer arithmetic only, mirrored line for line by `eraser.dart` in
 * vault_imaging: a version evicted here can be made again there (§10.3).
 */
internal object Eraser {

    /** Its name in a recipe: a filter with strokes (`EraseOp` in vault_domain says why). */
    const val ID = "erase"

    /** [px] with [strokes] wiped clean, in place. */
    fun wipe(px: IntArray, w: Int, h: Int, strokes: List<BrushStroke>): IntArray {
        val all = cover(w, h, strokes.filter { !it.keep })
        val stains = cover(w, h, strokes.filter { it.keep })
        if (all == null && stains == null) return px
        val map = Paper(px, w, h, all, stains)
        if (stains != null) unstain(px, w, h, stains, map)
        if (all != null) {
            map.across(w, h, all) { i, c, r, g, b -> px[i] = blend(px[i], r, g, b, c) }
        }
        return px
    }

    // ── The brush ───────────────────────────────────────────────────────────

    /** How much of every pixel [strokes] cover, 0 to 255; null when they cover nothing. */
    private fun cover(w: Int, h: Int, strokes: List<BrushStroke>): ByteArray? {
        if (strokes.isEmpty()) return null
        val out = ByteArray(w * h)
        var met = false
        for (stroke in strokes) {
            val n = stroke.points.size / 2
            // Quarters of a pixel from here on: finer ones would not fit their squares into a Long.
            val firm = max(3L, Math.round(stroke.radius.toDouble() * max(w, h) * 4))
            val reach = max(firm + 4, firm * 6 / 5)
            for (k in 0 until max(1, n - 1)) {
                if (n == 0) break
                val to = min(k + 1, n - 1)
                val x0 = Math.round(stroke.points[2 * k].toDouble() * w * 4)
                val y0 = Math.round(stroke.points[2 * k + 1].toDouble() * h * 4)
                val x1 = Math.round(stroke.points[2 * to].toDouble() * w * 4)
                val y1 = Math.round(stroke.points[2 * to + 1].toDouble() * h * 4)
                if (line(out, w, h, x0, y0, x1, y1, firm * firm, reach)) met = true
            }
        }
        return if (met) out else null
    }

    /** One straight piece: whole up to its radius, gone at [reach]; both on squares, so no root is taken. */
    private fun line(out: ByteArray, w: Int, h: Int, x0: Long, y0: Long, x1: Long, y1: Long, firm2: Long, reach: Long): Boolean {
        val dx = x1 - x0
        val dy = y1 - y0
        val length2 = dx * dx + dy * dy
        val reach2 = reach * reach
        val left = max(0L, (min(x0, x1) - reach) shr 2).toInt()
        val right = min(w - 1L, (max(x0, x1) + reach) shr 2).toInt()
        val top = max(0L, (min(y0, y1) - reach) shr 2).toInt()
        val bottom = min(h - 1L, (max(y0, y1) + reach) shr 2).toInt()
        var met = false
        for (y in top..bottom) {
            val py = y * 4L + 2 - y0
            for (x in left..right) {
                val px = x * 4L + 2 - x0
                val along = px * dx + py * dy
                val far2 = when {
                    along <= 0 -> px * px + py * py
                    along >= length2 -> (px - dx) * (px - dx) + (py - dy) * (py - dy)
                    else -> {
                        val off = px * dy - py * dx
                        off * off / length2
                    }
                }
                if (far2 >= reach2) continue
                val c = if (far2 <= firm2) 255 else ((reach2 - far2) * 255 / (reach2 - firm2)).toInt()
                val i = y * w + x
                if (c > (out[i].toInt() and 0xFF)) out[i] = c.toByte()
                met = true
            }
        }
        return met
    }

    // ── The paper around it ─────────────────────────────────────────────────

    /** The clean paper's colour under the brush, a value for every cell; 16ths of a level. */
    private class Paper(px: IntArray, w: Int, h: Int, all: ByteArray?, stains: ByteArray?) {
        val cell = max(1, (max(w, h) + CELLS / 2) / CELLS)
        val gw = (w + cell - 1) / cell
        val gh = (h + cell - 1) / cell
        val r = IntArray(gw * gh)
        val g = IntArray(gw * gh)
        val b = IntArray(gw * gh)
        val place = Place(cell, gw, gh)

        /** How dark the writing around the brush is, of 255 for the paper itself. */
        var ink = INK
            private set

        init {
            val n = gw * gh
            val under = ByteArray(n)
            for (y in 0 until h) {
                val row = y / cell * gw
                for (x in 0 until w) {
                    if (isCovered(all, stains, y * w + x)) under[row + x / cell] = 1
                }
            }
            val near = grow(under, gw, gh, AROUND + 2)
            val known = ByteArray(n)
            // What the cells away from the brush are like.
            val cr = IntArray(n)
            val cg = IntArray(n)
            val cb = IntArray(n)
            val bright = IntArray(256)
            for (i in 0 until n) {
                if (near[i].toInt() == 0) continue
                val x0 = i % gw * cell
                val y0 = i / gw * cell
                val x1 = min(w, x0 + cell)
                val y1 = min(h, y0 + cell)
                bright.fill(0)
                var count = 0
                for (y in y0 until y1) for (x in x0 until x1) {
                    val at = y * w + x
                    if (isCovered(all, stains, at)) continue
                    bright[lum(px[at])]++
                    count++
                }
                if (count * 10 < cell * cell * 3 && count * 10 < (x1 - x0) * (y1 - y0) * 7) continue
                known[i] = 1
                val from = paperFrom(bright, count)
                var sr = 0
                var sg = 0
                var sb = 0
                var sum = 0
                for (y in y0 until y1) for (x in x0 until x1) {
                    val at = y * w + x
                    if (isCovered(all, stains, at) || lum(px[at]) < from) continue
                    val c = px[at]
                    sr += (c shr 16) and 0xFF
                    sg += (c shr 8) and 0xFF
                    sb += c and 0xFF
                    sum++
                }
                cr[i] = (sr * 16 + sum / 2) / sum
                cg[i] = (sg * 16 + sum / 2) / sum
                cb[i] = (sb * 16 + sum / 2) / sum
            }
            if (stains != null) ink = inkAround(px, w, h, all, stains, known, cr, cg, cb)
            fill(under, known, cr, cg, cb)
        }

        /** Every cell under the brush, from the paper seen in sixteen directions. */
        private fun fill(under: ByteArray, known: ByteArray, cr: IntArray, cg: IntArray, cb: IntArray) {
            val n = gw * gh
            // 1: under the brush, to be filled; 2: at its edge, the paper as it is there.
            val kind = ByteArray(n)
            val edge = grow(under, gw, gh, 2)
            for (i in 0 until n) {
                if (edge[i].toInt() == 1) kind[i] = if (known[i].toInt() == 1) 2 else 1
            }
            val seen = ByteArray(n)
            val cells = IntArray((2 * AROUND + 1) * (2 * AROUND + 1))
            val sample = IntArray(cells.size)
            fun look(i: Int) {
                if (seen[i].toInt() == 1) return
                seen[i] = 1
                val count = alike(i, known, cr, cg, cb, cells)
                r[i] = middle(cr, cells, count, sample)
                g[i] = middle(cg, cells, count, sample)
                b[i] = middle(cb, cells, count, sample)
            }
            val fr = IntArray(n)
            val fg = IntArray(n)
            val fb = IntArray(n)
            val vr = IntArray(8)
            val vg = IntArray(8)
            val vb = IntArray(8)
            val weight = LongArray(8)
            var blind = false
            for (i in 0 until n) {
                if (kind[i].toInt() != 1) continue
                val x = i % gw
                val y = i / gw
                var count = 0
                for (d in 0 until 8) {
                    val step = STEP[d]
                    val a = first(known, x, y, DX[d], DY[d])
                    val z = first(known, x, y, -DX[d], -DY[d])
                    if (a == 0 && z == 0) continue
                    val from = i + a * (DY[d] * gw + DX[d])
                    val to = i - z * (DY[d] * gw + DX[d])
                    if (a != 0) look(from)
                    if (z != 0) look(to)
                    val away: Int
                    val apart: Int
                    if (a != 0 && z != 0) {
                        vr[count] = (r[from] * z + r[to] * a) / (a + z)
                        vg[count] = (g[from] * z + g[to] * a) / (a + z)
                        vb[count] = (b[from] * z + b[to] * a) / (a + z)
                        away = max(1, 2 * a * z * step / (a + z))
                        apart = max(abs(r[from] - r[to]), max(abs(g[from] - g[to]), abs(b[from] - b[to]))) / 16
                    } else {
                        val only = if (a != 0) from else to
                        vr[count] = r[only]
                        vg[count] = g[only]
                        vb[count] = b[only]
                        away = max(a, z) * step
                        apart = ONE_SIDE
                    }
                    weight[count] = (1L shl 40) / (away.toLong() * (apart * apart + 36))
                    count++
                }
                if (count == 0) {
                    kind[i] = 3
                    blind = true
                    continue
                }
                // The answer most of the others agree with, and the mean of those.
                var best = 0
                var most = -1L
                for (k in 0 until count) {
                    var sum = 0L
                    for (m in 0 until count) {
                        if (isNear(vr[k], vg[k], vb[k], vr[m], vg[m], vb[m])) sum += weight[m]
                    }
                    if (sum > most) {
                        most = sum
                        best = k
                    }
                }
                var sr = 0L
                var sg = 0L
                var sb = 0L
                for (m in 0 until count) {
                    if (!isNear(vr[best], vg[best], vb[best], vr[m], vg[m], vb[m])) continue
                    sr += vr[m] * weight[m]
                    sg += vg[m] * weight[m]
                    sb += vb[m] * weight[m]
                }
                fr[i] = (sr / most).toInt()
                fg[i] = (sg / most).toInt()
                fb[i] = (sb / most).toInt()
            }
            for (i in 0 until n) if (kind[i].toInt() == 2) look(i)
            if (blind) blank(kind, seen, fr, fg, fb)
            for (i in 0 until n) {
                if (kind[i].toInt() != 1) continue
                r[i] = fr[i]
                g[i] = fg[i]
                b[i] = fb[i]
            }
            smooth(kind, steps = true)
            smooth(kind, steps = false)
            smooth(kind, steps = false)
        }

        /** Nothing to be seen from here: the paper as it mostly is, or white when there is none at all. */
        private fun blank(kind: ByteArray, seen: ByteArray, fr: IntArray, fg: IntArray, fb: IntArray) {
            var sr = 0L
            var sg = 0L
            var sb = 0L
            var count = 0
            for (i in kind.indices) {
                if (seen[i].toInt() == 0) continue
                sr += r[i]
                sg += g[i]
                sb += b[i]
                count++
            }
            for (i in kind.indices) {
                if (kind[i].toInt() != 3) continue
                kind[i] = 1
                fr[i] = if (count > 0) (sr / count).toInt() else 255 * 16
                fg[i] = if (count > 0) (sg / count).toInt() else 255 * 16
                fb[i] = if (count > 0) (sb / count).toInt() else 255 * 16
            }
        }

        /** How many steps it is to the first [known] cell that way; 0 when the picture ends before. */
        private fun first(known: ByteArray, x: Int, y: Int, dx: Int, dy: Int): Int {
            var xx = x + dx
            var yy = y + dy
            var k = 1
            while (xx in 0 until gw && yy in 0 until gh) {
                if (known[yy * gw + xx].toInt() == 1) return k
                xx += dx
                yy += dy
                k++
            }
            return 0
        }

        /**
         * The cells that tell what the paper is like at [i], the brush's
         * edge: those around it that are like it. When hardly any is, there
         * is a letter in it, and all of them have a say.
         */
        private fun alike(i: Int, known: ByteArray, cr: IntArray, cg: IntArray, cb: IntArray, cells: IntArray): Int {
            val x = i % gw
            val y = i / gw
            var around = 0
            var count = 0
            for (round in 0..1) {
                for (yy in max(0, y - AROUND)..min(gh - 1, y + AROUND)) {
                    for (xx in max(0, x - AROUND)..min(gw - 1, x + AROUND)) {
                        val j = yy * gw + xx
                        if (known[j].toInt() == 0) continue
                        if (round == 0) around++
                        if (round == 1 || isNear(cr[i], cg[i], cb[i], cr[j], cg[j], cb[j])) cells[count++] = j
                    }
                }
                if (round == 0) {
                    if (count * 100 >= around * SUPPORT) break
                    count = 0
                }
            }
            return count
        }

        /** The middle one of what [map] says in the first [count] of [cells]. */
        private fun middle(map: IntArray, cells: IntArray, count: Int, sample: IntArray): Int {
            for (k in 0 until count) sample[k] = map[cells[k]]
            sample.sort(0, count)
            return sample[count / 2]
        }

        /** The mean of the cells around: with [steps] only of those alike, so that an edge stays one. */
        private fun smooth(kind: ByteArray, steps: Boolean) {
            val or = r.copyOf()
            val og = g.copyOf()
            val ob = b.copyOf()
            for (i in kind.indices) {
                if (kind[i].toInt() != 1) continue
                val x = i % gw
                val y = i / gw
                var sr = 0
                var sg = 0
                var sb = 0
                var count = 0
                for (yy in max(0, y - 1)..min(gh - 1, y + 1)) {
                    for (xx in max(0, x - 1)..min(gw - 1, x + 1)) {
                        val j = yy * gw + xx
                        if (kind[j].toInt() == 0) continue
                        if (steps && !isNear(or[i], og[i], ob[i], or[j], og[j], ob[j])) continue
                        sr += or[j]
                        sg += og[j]
                        sb += ob[j]
                        count++
                    }
                }
                r[i] = sr / count
                g[i] = sg / count
                b[i] = sb / count
            }
        }

        /** How dark the ink beside the stains is against its paper, of 255. */
        private fun inkAround(
            px: IntArray,
            w: Int,
            h: Int,
            all: ByteArray?,
            stains: ByteArray,
            known: ByteArray,
            cr: IntArray,
            cg: IntArray,
            cb: IntArray,
        ): Int {
            val dark = IntArray(256)
            var written = 0
            var seen = 0
            for (i in known.indices) {
                if (known[i].toInt() == 0) continue
                for (y in i / gw * cell until min(h, (i / gw + 1) * cell)) {
                    for (x in i % gw * cell until min(w, (i % gw + 1) * cell)) {
                        val at = y * w + x
                        if (isCovered(all, stains, at)) continue
                        val s = share(px[at], cr[i], cg[i], cb[i])
                        seen++
                        if (s < WRITTEN) {
                            dark[s]++
                            written++
                        }
                    }
                }
            }
            if (written * 200L < seen) return INK
            var left = written / 4
            for (s in 0 until WRITTEN) {
                left -= dark[s]
                if (left < 0) return s.coerceIn(DARKEST, PALEST)
            }
            return INK
        }

        /** Runs [each] over every pixel that [cover] touches, with the paper's colour there. */
        inline fun across(w: Int, h: Int, cover: ByteArray, each: (i: Int, c: Int, r: Int, g: Int, b: Int) -> Unit) {
            for (y in 0 until h) {
                place.row(y)
                for (x in 0 until w) {
                    val i = y * w + x
                    val c = cover[i].toInt() and 0xFF
                    if (c == 0) continue
                    place.column(x)
                    each(i, c, place.read(r), place.read(g), place.read(b))
                }
            }
        }
    }

    /** A pixel's place among cells, whose [read] mixes the four around it. */
    private class Place(private val cell: Int, private val gw: Int, private val gh: Int) {
        private var y0 = 0
        private var y1 = 0
        private var ty = 0
        private var x0 = 0
        private var x1 = 0
        private var tx = 0

        fun row(y: Int) {
            val f = max(0, (y * 2 + 1 - cell) * 128 / cell)
            y0 = min(f shr 8, gh - 1) * gw
            y1 = min((f shr 8) + 1, gh - 1) * gw
            ty = f and 255
        }

        fun column(x: Int) {
            val f = max(0, (x * 2 + 1 - cell) * 128 / cell)
            x0 = min(f shr 8, gw - 1)
            x1 = min((f shr 8) + 1, gw - 1)
            tx = f and 255
        }

        fun read(map: IntArray): Int {
            val above = map[y0 + x0] * (256 - tx) + map[y0 + x1] * tx
            val below = map[y1 + x0] * (256 - tx) + map[y1 + x1] * tx
            return ((above * (256L - ty) + below * ty.toLong()) shr 16).toInt()
        }
    }

    // ── Stains ──────────────────────────────────────────────────────────────

    /** What is written under [stains] on the clean paper of [map], without the stain. */
    private fun unstain(px: IntArray, w: Int, h: Int, stains: ByteArray, map: Paper) {
        val ground = Ground(px, w, h, stains, map)
        // Darker than this is ink, lighter than that is stain; in between, some of each.
        val dark = map.ink + (255 - map.ink) * 30 / 100
        val light = map.ink + (255 - map.ink) * 65 / 100
        map.across(w, h, stains) { i, c, pr, pg, pb ->
            ground.at(i % w, i / w)
            if (ground.stained == 0) return@across
            val o = px[i]
            val r = min(255, ((o shr 16) and 0xFF) * 255 * 16 / max(16, ground.r))
            val g = min(255, ((o shr 8) and 0xFF) * 255 * 16 / max(16, ground.g))
            val b = min(255, (o and 0xFF) * 255 * 16 / max(16, ground.b))
            val s = asInk(r, g, b, ground.tinted)
            // As dark as the writing around here is writing, and stays as it is.
            val written = 256 - ((s - map.ink) * 256 / (dark - map.ink)).coerceIn(0, 256)
            if (written == 256) return@across
            // How much of it is paper after all, of 256.
            val t = ((s - dark) * 256 / (light - dark)).coerceIn(0, 256)
            val clean = t * t / 256 * (768 - 2 * t) / 256
            // A stain only darkens. Where the paper is said to be darker than what is
            // there, something else at the brush's edge said so: it is what is there.
            val own = ((against(ground.r, ground.g, ground.b, pr, pg, pb) - 256) * 10).coerceIn(0, 256)
            px[i] = blend(
                o,
                (pr * (256 - own) + ground.r * own) / 256 * (r + (255 - r) * clean / 256) / 255,
                (pg * (256 - own) + ground.g * own) / 256 * (g + (255 - g) * clean / 256) / 255,
                (pb * (256 - own) + ground.b * own) / 256 * (b + (255 - b) * clean / 256) / 255,
                c * ground.stained / 256 * (256 - written) / 256,
            )
        }
    }

    /** The paper as it is under [stains], stain and all: how bright small cells are, closed over the letters. */
    private class Ground(px: IntArray, private val w: Int, private val h: Int, stains: ByteArray, paper: Paper) {
        private val cell = max(1, (max(w, h) + FINE / 2) / FINE)
        private val gw = (w + cell - 1) / cell
        private val gh = (h + cell - 1) / cell
        private val maps = Array(3) { IntArray(gw * gh) }
        private val stain: IntArray
        private val tint: IntArray
        private val place = Place(cell, gw, gh)
        private var row = -1
        var r = 0
        var g = 0
        var b = 0

        /** Whether there is a stain, or one close by, of 256 … */
        var stained = 0

        /** … and whether it is brown right here. */
        var tinted = 0

        init {
            val under = ByteArray(gw * gh)
            for (y in 0 until h) for (x in 0 until w) {
                if (stains[y * w + x].toInt() != 0) under[y / cell * gw + x / cell] = 1
            }
            val near = grow(under, gw, gh, 2 * LETTERS + 1)
            val bright = IntArray(256)
            for (i in near.indices) {
                if (near[i].toInt() == 0) continue
                val x0 = i % gw * cell
                val y0 = i / gw * cell
                val x1 = min(w, x0 + cell)
                val y1 = min(h, y0 + cell)
                bright.fill(0)
                for (y in y0 until y1) for (x in x0 until x1) bright[lum(px[y * w + x])]++
                val from = paperFrom(bright, (x1 - x0) * (y1 - y0))
                var sr = 0
                var sg = 0
                var sb = 0
                var sum = 0
                for (y in y0 until y1) for (x in x0 until x1) {
                    val c = px[y * w + x]
                    if (lum(c) < from) continue
                    sr += (c shr 16) and 0xFF
                    sg += (c shr 8) and 0xFF
                    sb += c and 0xFF
                    sum++
                }
                maps[0][i] = (sr * 16 + sum / 2) / sum
                maps[1][i] = (sg * 16 + sum / 2) / sum
                maps[2][i] = (sb * 16 + sum / 2) / sum
            }
            // Whole colours, not channel by channel: paper has less blue in it than a blue stamp.
            val light = IntArray(near.size) { 299 * maps[0][it] + 587 * maps[1][it] + 114 * maps[2][it] }
            // The rim of a coffee stain and its drops are no wider than letters, and ground all the same.
            val from = closed(light, near, LETTERS)
            val brown = ByteArray(near.size)
            stain = stains(closed(light, near, STROKE), near, paper, from, brown)
            val beside = grow(brown, gw, gh, 1)
            tint = IntArray(near.size) { beside[it] * 256 }
            for (k in maps.indices) maps[k] = IntArray(near.size) { maps[k][from[it]] }
        }

        /**
         * Where there is a stain, or one close by, of 256 for every cell: it is
         * wider than a stroke of the pen ([narrow] is the ground without those),
         * lighter than ink, and not the soft rim of a letter.
         *
         * Marks the [brown] ones, whose colour is the ground there ([from]). A
         * brown line is one of them when it runs along a stain, as the rim of a
         * coffee stain does; the golden frame of a certificate has paper on
         * either side.
         *
         * What is as dark as ink and wider than letters is a coloured heading,
         * and keeps its colour even beside a stain.
         */
        private fun stains(narrow: IntArray, near: ByteArray, paper: Paper, from: IntArray, brown: ByteArray): IntArray {
            val found = IntArray(near.size)
            val ink = ByteArray(near.size)
            val line = ByteArray(near.size)
            val pale = ByteArray(near.size)
            val solid = ByteArray(near.size)
            val sheet = Array(3) { IntArray(near.size) }
            val light = IntArray(near.size)
            for (i in near.indices) {
                if (near[i].toInt() == 0) continue
                paper.place.row(min(h - 1, i / gw * cell + cell / 2))
                paper.place.column(min(w - 1, i % gw * cell + cell / 2))
                sheet[0][i] = max(1, paper.place.read(paper.r))
                sheet[1][i] = max(1, paper.place.read(paper.g))
                sheet[2][i] = max(1, paper.place.read(paper.b))
                light[i] = 299 * sheet[0][i] + 587 * sheet[1][i] + 114 * sheet[2][i]
            }
            // Where the brush ends on a coloured heading, the paper is said to be half of
            // its colour: what is ink shows against the lightest paper close by.
            val lit = IntArray(near.size) { it }
            slide(lit, light, near, FAR, up = true)
            fun share(j: Int, k: Int, i: Int) = maps[k][j] * 256 / sheet[k][i]
            fun isInk(j: Int, i: Int) = asInk(share(j, 0, i), share(j, 1, i), share(j, 2, i), 256) < INKY
            for (i in near.indices) {
                if (near[i].toInt() == 0) continue
                if (isInk(from[i], lit[i])) solid[i] = 1
                if (isInk(i, lit[i])) ink[i] = 1 else if (brown(share(i, 0, i), share(i, 1, i), share(i, 2, i)) >= 128) line[i] = 1
                val j = narrow[i]
                if (isInk(j, lit[i])) continue
                val r = share(j, 0, i)
                val g = share(j, 1, i)
                val b = share(j, 2, i)
                found[i] = ((STAINED - min(r, min(g, b))) * 32).coerceIn(0, 256)
                if (found[i] > 0) pale[i] = 1
                if (brown(r, g, b) < 128) continue
                brown[i] = 1
                from[i] = j
            }
            val along = grow(pale, gw, gh, 1)
            for (i in near.indices) {
                if (brown[i].toInt() == 1 || line[i].toInt() == 0 || along[i].toInt() == 0) continue
                brown[i] = 1
                from[i] = i
            }
            val rim = grow(ink, gw, gh, RIM)
            for (i in found.indices) if (rim[i].toInt() == 1) found[i] = 0
            val most = IntArray(near.size) { it }
            slide(most, found, near, BESIDE, up = true)
            val heading = grow(solid, gw, gh, 1)
            // The mean of the cells around, so that it ends softly.
            return IntArray(near.size) { i ->
                if (near[i].toInt() == 0) return@IntArray 0
                var sum = 0
                var count = 0
                for (y in max(0, i / gw - 1)..min(gh - 1, i / gw + 1)) {
                    for (x in max(0, i % gw - 1)..min(gw - 1, i % gw + 1)) {
                        if (heading[y * gw + x].toInt() == 0) sum += found[most[y * gw + x]]
                        count++
                    }
                }
                sum / count
            }
        }

        /** Which cell each takes its colour from, once what is dark and no wider than [by] cells to either side is closed over. */
        private fun closed(light: IntArray, near: ByteArray, by: Int): IntArray {
            val from = IntArray(light.size) { it }
            slide(from, light, near, by, up = true)
            slide(from, light, near, by, up = false)
            return from
        }

        /** Which cell has the most ([up]) or the least [light] of those [near] within [by] cells, across and then down. */
        private fun slide(from: IntArray, light: IntArray, near: ByteArray, by: Int, up: Boolean) {
            val pass = from.copyOf()
            for (i in from.indices) {
                if (near[i].toInt() == 0) continue
                var v = from[i]
                for (j in i - min(by, i % gw)..i + min(by, gw - 1 - i % gw)) {
                    if (near[j].toInt() != 0 && (if (up) light[from[j]] > light[v] else light[from[j]] < light[v])) v = from[j]
                }
                pass[i] = v
            }
            for (i in from.indices) {
                if (near[i].toInt() == 0) continue
                var v = pass[i]
                for (k in -min(by, i / gw)..min(by, gh - 1 - i / gw)) {
                    val j = i + k * gw
                    if (near[j].toInt() != 0 && (if (up) light[pass[j]] > light[v] else light[pass[j]] < light[v])) v = pass[j]
                }
                from[i] = v
            }
        }

        /** Reads the ground at a pixel into [r], [g] and [b], 16ths of a level, [stained] and [tinted]. */
        fun at(x: Int, y: Int) {
            if (y != row) place.row(y)
            row = y
            place.column(x)
            stained = place.read(stain)
            if (stained == 0) return
            tinted = place.read(tint)
            r = place.read(maps[0])
            g = place.read(maps[1])
            b = place.read(maps[2])
        }
    }

    // ── Small things ────────────────────────────────────────────────────────

    private fun isCovered(all: ByteArray?, stains: ByteArray?, i: Int): Boolean =
        (all != null && all[i].toInt() != 0) || (stains != null && stains[i].toInt() != 0)

    /** [c] of 255 the colour ([r], [g], [b]; 16ths of a level), the rest [old]. */
    private fun blend(old: Int, r: Int, g: Int, b: Int, c: Int): Int {
        fun mix(was: Int, now: Int): Int = (was * 16 * (255 - c) + min(now, 255 * 16) * c + 2040) / 4080
        return (old and ALPHA) or
            (mix((old shr 16) and 0xFF, r) shl 16) or
            (mix((old shr 8) and 0xFF, g) shl 8) or
            mix(old and 0xFF, b)
    }

    /** The luminance from which a pixel is the paper of its cell: a step under the bright quarter. */
    private fun paperFrom(bright: IntArray, count: Int): Int {
        var left = count / 4
        var l = 255
        while (l > 0) {
            left -= bright[l]
            if (left < 0) break
            l--
        }
        return l - max(8, l / 10)
    }

    /** The channel of [c] that is furthest below the paper ([r], [g], [b]; 16ths of a level), of 255. */
    private fun share(c: Int, r: Int, g: Int, b: Int): Int = min(
        255,
        min(
            ((c shr 16) and 0xFF) * 255 * 16 / max(16, r),
            min(((c shr 8) and 0xFF) * 255 * 16 / max(16, g), (c and 0xFF) * 255 * 16 / max(16, b)),
        ),
    )

    /** How light a ground ([r], [g], [b]) is against the paper around the brush, of 256: its darkest channel. */
    private fun against(r: Int, g: Int, b: Int, pr: Int, pg: Int, pb: Int): Int =
        min(r * 256 / max(1, pr), min(g * 256 / max(1, pg), b * 256 / max(1, pb)))

    /**
     * How light a colour is if it is ink: its darkest channel. Where there may
     * be a brown stain ([tinted], of 256) it is the red of a brown one: coffee
     * takes as much blue from the paper as ink, and hardly any red. Elsewhere
     * brown is print, the golden frame of a certificate.
     */
    private fun asInk(r: Int, g: Int, b: Int, tinted: Int): Int {
        val s = min(r, min(g, b))
        return if (tinted == 0) s else s + (r - s) * brown(r, g, b) / 256 * tinted / 256
    }

    /**
     * How brown or yellow a colour is, of 256: more red than blue, too much
     * green in it for red ink, and a little red gone too, which orange print
     * leaves as it is, but not much of it, as in brown print.
     */
    private fun brown(r: Int, g: Int, b: Int): Int {
        val warm = ((r - b - WARM) * 10).coerceIn(0, 256)
        val red = ((4 * (r - g) - 3 * (r - b)) * 8).coerceIn(0, 256)
        val orange = ((r - g - ORANGE - 3 * (256 - r)) * 8).coerceIn(0, 256)
        val pale = ((r - DEEP) * 10).coerceIn(0, 256)
        return warm * (256 - red) / 256 * (256 - orange) / 256 * pale / 256
    }

    /** Whether two colours (16ths of a level) are the same paper, a little shade aside. */
    private fun isNear(r: Int, g: Int, b: Int, rr: Int, gg: Int, bb: Int): Boolean {
        val top = max(max(r, max(g, b)), max(rr, max(gg, bb)))
        return max(abs(r - rr), max(abs(g - gg), abs(b - bb))) <= max(6 * 16, top * 6 / 100)
    }

    /** [map] with every 1 in it grown by [by] cells to all sides. */
    private fun grow(map: ByteArray, gw: Int, gh: Int, by: Int): ByteArray {
        val pass = ByteArray(map.size)
        for (i in map.indices) {
            if (map[i].toInt() != 1) continue
            for (j in i - min(by, i % gw)..i + min(by, gw - 1 - i % gw)) pass[j] = 1
        }
        val out = ByteArray(map.size)
        for (i in map.indices) {
            if (pass[i].toInt() != 1) continue
            for (k in -min(by, i / gw)..min(by, gh - 1 - i / gw)) out[i + k * gw] = 1
        }
        return out
    }

    private fun lum(c: Int): Int = (299 * ((c shr 16) and 0xFF) + 587 * ((c shr 8) and 0xFF) + 114 * (c and 0xFF)) / 1000

    private const val ALPHA = 0xFF shl 24

    /** Along the longer edge: the paper's cells, and the finer ones a stain is read with. */
    private const val CELLS = 192
    private const val FINE = 384

    /** How many cells around the brush's edge tell what the paper is like there. */
    private const val AROUND = 5

    /** Percent of those cells that have to be like the one at the edge. */
    private const val SUPPORT = 10

    /** Fine cells a letter or a line can be wide on either side of its middle … */
    private const val LETTERS = 4

    /** … and a stroke of the pen. */
    private const val STROKE = 1

    /** Of 256: a ground lighter than this against the paper around the brush is no stain … */
    private const val STAINED = 243

    /** … one darker than this is ink, and so are this many cells beside it. */
    private const val INKY = 115
    private const val RIM = 2

    /** So much more red than blue is brown, not the shade of a lamp. */
    private const val WARM = 26

    /** So much more red than green is orange, unless red is missing as well. */
    private const val ORANGE = 46

    /** Coffee, tea and rust leave more than this of the paper's red. */
    private const val DEEP = 155

    /** Fine cells within which paper is looked for that no heading has tinted. */
    private const val FAR = 6

    /** Fine cells a stain reaches further than it shows. */
    private const val BESIDE = 5

    /** An answer from one side only counts as if two had been this far apart. */
    private const val ONE_SIDE = 12

    /** Of 255: writing is darker than this against its paper … */
    private const val WRITTEN = 209

    /** … as dark as this when there is none around … */
    private const val INK = 76

    /** … and believed within these. */
    private const val DARKEST = 38
    private const val PALEST = 191

    /** Eight lines through a cell, and how long a step on each is, in tenths. */
    private val DX = intArrayOf(1, 0, 1, 1, 2, 1, 2, 1)
    private val DY = intArrayOf(0, 1, 1, -1, 1, 2, -1, -2)
    private val STEP = intArrayOf(10, 10, 14, 14, 22, 22, 22, 22)
}
