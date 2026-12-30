package dev.dokki.platform_android.imaging

import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min

/**
 * The looks a photographed page, a card, ink on paper or a photo can be
 * given (`FilterOp('page.…')`, `'card.…'`, `'ink.…'`, `'photo.…'`), on plain
 * ARGB arrays.
 *
 * Those for paper start from the page's own [Light]: how bright it is at
 * every place. A shadow, a lamp on one side or a yellow bulb is then a
 * matter of dividing by it. What is not paper (a portrait on a certificate,
 * a dark band, a stamp) has no say in it, so it keeps its own tones instead
 * of being bleached.
 *
 * Integer arithmetic only, mirrored line for line by `looks.dart` in
 * vault_imaging: a version evicted here can be made again there (§10.3).
 */
object Looks {
    /** The look [id] on [px], in place; null when there is no such look. */
    fun apply(px: IntArray, w: Int, h: Int, id: String): IntArray? {
        when (id) {
            "page.magic" -> magic(px, w, h, card = false)
            "card.magic" -> magic(px, w, h, card = true)
            "page.clear" -> clear(px, w, h)
            "page.grey" -> grey(px, w, h)
            "page.bw" -> print(px, w, h, cut = 140, soft = 24)
            "page.bold" -> print(px, w, h, cut = 190, soft = 24)
            "page.eco" -> eco(px, w, h)
            "ink.own" -> ink(px, w, h, null)
            "ink.black" -> ink(px, w, h, 0x101014)
            "ink.blue" -> ink(px, w, h, 0x12309A)
            "photo.auto" -> auto(px)
            else -> return null
        }
        return px
    }

    // ── The page's light ────────────────────────────────────────────────────

    /** The paper's colour over the page, a value for every [cell] × [cell] px. */
    class Light(val cell: Int, val gw: Int, val gh: Int, val r: IntArray, val g: IntArray, val b: IntArray) {
        /** Where there is a picture on the page, 0 to 255. */
        val picture = IntArray(gw * gh)

        /** The colour most of the paper has, and how bright that is. */
        var pageR = 255
        var pageG = 255
        var pageB = 255
        val page get() = lum(pageR, pageG, pageB)
    }

    fun light(px: IntArray, w: Int, h: Int): Light {
        val cell = max(1, (min(w, h) + CELLS / 2) / CELLS)
        val gw = (w + cell - 1) / cell
        val gh = (h + cell - 1) / cell
        val n = gw * gh
        val light = Light(cell, gw, gh, IntArray(n), IntArray(n), IntArray(n))
        val squares = brightest(px, w, h, light)
        // Paper closes over what is narrower than this: letters, lines.
        for (map in arrayOf(light.r, light.g, light.b)) {
            slide(map, gw, gh, REACH, up = true)
            slide(map, gw, gh, REACH, up = false)
        }
        val l = IntArray(n) { lum(light.r[it], light.g[it], light.b[it]) }
        val bright = percentile(l, 80)
        var sr = 0L
        var sg = 0L
        var sb = 0L
        var count = 0
        for (i in 0 until n) {
            if (l[i] * 8 >= bright * 7) {
                sr += light.r[i]
                sg += light.g[i]
                sb += light.b[i]
                count++
            }
        }
        count = max(1, count)
        light.pageR = max(1, (sr / count).toInt())
        light.pageG = max(1, (sg / count).toInt())
        light.pageB = max(1, (sb / count).toInt())
        val paper = paper(light, l)
        bridge(light, paper)
        for (map in arrayOf(light.r, light.g, light.b)) {
            smooth(map, gw, gh)
            smooth(map, gw, gh)
        }
        settle(light, squares)
        blur(light.picture, gw, gh)
        blur(light.picture, gw, gh)
        return light
    }

    /**
     * Brings the light down to what the paper shows on average. It was read
     * off the brightest spots, and noise makes some of them brighter than
     * the paper is: the less light there was, the more. Left like that, a
     * shadow would come out a little grey, with specks.
     */
    private fun settle(light: Light, squares: IntArray) {
        val gw = light.gw
        val gh = light.gh
        val each = squares.size / (gw * gh)
        val count = IntArray(gw * gh)
        val maps = arrayOf(light.r, light.g, light.b)
        val sums = Array(3) { IntArray(gw * gh) }
        for (i in count.indices) {
            if (light.picture[i] != 0) continue
            val least = max(1, lum(light.r[i], light.g[i], light.b[i]) * PLAIN / 100)
            for (k in i * each until (i + 1) * each) {
                val c = squares[k]
                if (lum(c) < least) continue
                sums[0][i] += c shr 16
                sums[1][i] += (c shr 8) and 0xFF
                sums[2][i] += c and 0xFF
                count[i]++
            }
        }
        for (m in 0 until 3) {
            val map = maps[m]
            val own = IntArray(gw * gh) { map[it] * count[it] }
            repeat(2) {
                gather(sums[m], gw, gh)
                gather(own, gw, gh)
            }
            for (i in map.indices) {
                if (own[i] == 0) continue
                val share = max(LOWEST, min(256, (sums[m][i].toLong() * 256 / own[i]).toInt()))
                map[i] = max(1, (map[i] * share + 128) shr 8)
            }
        }
    }

    /** The sum over every cell and the eight around it. */
    private fun gather(map: IntArray, gw: Int, gh: Int) {
        val pass = IntArray(map.size)
        for (y in 0 until gh) {
            for (x in 0 until gw) {
                val i = y * gw + x
                pass[i] = map[i] + (if (x > 0) map[i - 1] else 0) + (if (x < gw - 1) map[i + 1] else 0)
            }
        }
        for (y in 0 until gh) {
            for (x in 0 until gw) {
                val i = y * gw + x
                map[i] = pass[i] + (if (y > 0) pass[i - gw] else 0) + (if (y < gh - 1) pass[i + gw] else 0)
            }
        }
    }

    /**
     * Which cells show the page's paper (1), in full light or in a shadow,
     * and which show something on it (2).
     *
     * Light changes gradually over a sheet, so cells are put together into
     * areas without a step in them. The areas as bright as the page are its
     * paper. Any other lies behind an edge: either the edge of a shadow, and
     * then it is all one tone, or that of a portrait, a logo or a printed
     * box, and then it is one part of several, or a neat rectangle.
     */
    private fun paper(light: Light, l: IntArray): IntArray {
        val gw = light.gw
        val gh = light.gh
        val n = gw * gh
        val page = light.page
        val area = IntArray(n) { -1 }
        val size = IntArray(n)
        val bright = IntArray(n)
        val edge = IntArray(n)
        val queue = IntArray(n)
        var areas = 0
        // Only through cells without a step on any side: where a photo's edge
        // is lost in one spot, its inside is not reached through that spot.
        val even = IntArray(n) { if (isPaper(light, l[it], it) && isEven(light, l, it)) 1 else 0 }
        for (start in 0 until n) {
            if (area[start] >= 0 || even[start] == 0) continue
            var head = 0
            var tail = 0
            queue[tail++] = start
            area[start] = areas
            while (head < tail) {
                val i = queue[head++]
                val x = i % gw
                val y = i / gw
                size[areas]++
                if (l[i] * 10 >= page * 9) bright[areas]++
                if (x == 0 || y == 0 || x == gw - 1 || y == gh - 1) edge[areas]++
                for (d in 0 until 4) {
                    val xx = x + DX[d]
                    val yy = y + DY[d]
                    if (xx < 0 || yy < 0 || xx >= gw || yy >= gh) continue
                    val j = yy * gw + xx
                    if (area[j] >= 0 || even[j] == 0) continue
                    area[j] = areas
                    queue[tail++] = j
                }
            }
            areas++
        }
        // As bright as the page, but skin or a beige wall: that is a photo.
        val lit = IntArray(areas)
        val sums = Array(3) { LongArray(areas) }
        var most = 0
        for (i in 0 until n) {
            val a = area[i]
            if (a < 0) continue
            sums[0][a] += light.r[i].toLong()
            sums[1][a] += l[i].toLong()
            sums[2][a] += light.b[i].toLong()
            if (size[a] > size[most] && bright[a] * 5 >= size[a]) most = a
        }
        for (a in 0 until areas) {
            if (bright[a] * 5 < size[a]) continue
            val whole = (sums[1][a] / size[a]).toInt()
            val paper = (sums[1][most] / size[most]).toInt()
            val red = alike((sums[0][a] / size[a]).toInt(), whole, (sums[0][most] / size[most]).toInt(), paper, TINT_LIT)
            val blue = alike((sums[2][a] / size[a]).toInt(), whole, (sums[2][most] / size[most]).toInt(), paper, TINT_LIT)
            if (red && blue) lit[a] = 1
        }
        // Large and without straight sides: no photo is like that, a shadow is.
        val cast = IntArray(areas)
        for (a in 0 until areas) {
            if (lit[a] == 1 || size[a] * 100L < n.toLong() * LARGE) continue
            var count = 0
            for (i in 0 until n) if (area[i] == a) queue[count++] = i
            if (sides(queue, count, gw, gh) < 2) cast[a] = 1
        }
        val kind = IntArray(n) {
            val a = area[it]
            if (a >= 0) max(lit[a], cast[a]) else 0
        }
        // Behind an edge there may be another: a portrait within a shadow.
        for (round in 1..ROUNDS) {
            val seen = IntArray(n)
            for (start in 0 until n) {
                if (kind[start] != 0 || seen[start] != 0) continue
                var head = 0
                var tail = 0
                queue[tail++] = start
                seen[start] = 1
                var x0 = gw
                var x1 = 0
                var y0 = gh
                var y1 = 0
                while (head < tail) {
                    val i = queue[head++]
                    val x = i % gw
                    val y = i / gw
                    x0 = min(x0, x)
                    x1 = max(x1, x)
                    y0 = min(y0, y)
                    y1 = max(y1, y)
                    for (d in 0 until 4) {
                        val xx = x + DX[d]
                        val yy = y + DY[d]
                        if (xx < 0 || yy < 0 || xx >= gw || yy >= gh) continue
                        val j = yy * gw + xx
                        if (kind[j] != 0 || seen[j] != 0) continue
                        seen[j] = 1
                        queue[tail++] = j
                    }
                }
                val box = sides(queue, tail, gw, gh) >= 2
                var found = false
                if (!box && round < ROUNDS) {
                    for (k in 0 until tail) {
                        val a = area[queue[k]]
                        if (a < 0 || size[a] < SMALLEST) continue
                        val share = if (edge[a] * 8 >= size[a] / max(1, min(x1 - x0, y1 - y0) + 1)) ONE_TONE_EDGE else ONE_TONE
                        if (size[a] * 100 >= tail * share) {
                            kind[queue[k]] = 1
                            found = true
                        }
                    }
                }
                if (found) continue
                for (k in 0 until tail) {
                    kind[queue[k]] = 2
                    if (tail >= SMALLEST) light.picture[queue[k]] = 255
                }
                // A light shirt at the edge of a photo is no paper either.
                if (box && tail >= SMALLEST && (x1 - x0) * (y1 - y0) * 3 < n) {
                    for (y in y0..y1) {
                        for (x in x0..x1) {
                            kind[y * gw + x] = 2
                            light.picture[y * gw + x] = 255
                        }
                    }
                }
            }
        }
        // What is left between the areas and only a few cells wide is the
        // edge of a shadow: paper, too. A picture has a middle.
        val solid = IntArray(n) { if (kind[it] == 2) 1 else 0 }
        slide(solid, gw, gh, THIN, up = false)
        slide(solid, gw, gh, THIN, up = true)
        for (i in 0 until n) {
            if (solid[i] == 1) continue
            light.picture[i] = 0
            if (isPaper(light, l[i], i)) kind[i] = 1
        }
        return kind
    }

    /** Whether there is no step between cell [i] and any around it. */
    private fun isEven(light: Light, l: IntArray, i: Int): Boolean {
        val x = i % light.gw
        val y = i / light.gw
        for (d in 0 until 8) {
            val xx = x + DX[d]
            val yy = y + DY[d]
            if (xx < 0 || yy < 0 || xx >= light.gw || yy >= light.gh) continue
            if (!isNear(light, l, i, yy * light.gw + xx)) return false
        }
        return true
    }

    private fun isNear(light: Light, l: IntArray, i: Int, j: Int): Boolean =
        abs(l[i] - l[j]) * 100 <= STEP * max(l[i], l[j]) &&
            alike(light.r[i], l[i], light.r[j], l[j], TINT_STEP) &&
            alike(light.b[i], l[i], light.b[j], l[j], TINT_STEP)

    /** How many sides of their frame the first [count] cells of [cells] follow; the page's own border is none. */
    private fun sides(cells: IntArray, count: Int, gw: Int, gh: Int): Int {
        var x0 = gw
        var x1 = 0
        var y0 = gh
        var y1 = 0
        for (k in 0 until count) {
            x0 = min(x0, cells[k] % gw)
            x1 = max(x1, cells[k] % gw)
            y0 = min(y0, cells[k] / gw)
            y1 = max(y1, cells[k] / gw)
        }
        val top = IntArray(gw)
        val bottom = IntArray(gw)
        val left = IntArray(gh)
        val right = IntArray(gh)
        for (k in 0 until count) {
            val x = cells[k] % gw
            val y = cells[k] / gw
            if (y <= y0 + 2) top[x] = 1
            if (y >= y1 - 2) bottom[x] = 1
            if (x <= x0 + 2) left[y] = 1
            if (x >= x1 - 2) right[y] = 1
        }
        val wide = (x1 - x0 + 1) * STRAIGHT
        val high = (y1 - y0 + 1) * STRAIGHT
        return (if (y0 > 0 && top.sum() * 100 >= wide) 1 else 0) +
            (if (y1 < gh - 1 && bottom.sum() * 100 >= wide) 1 else 0) +
            (if (x0 > 0 && left.sum() * 100 >= high) 1 else 0) +
            (if (x1 < gw - 1 && right.sum() * 100 >= high) 1 else 0)
    }

    private fun isPaper(light: Light, l: Int, i: Int): Boolean =
        l * 100 >= light.page * DARKEST &&
            alike(light.r[i], l, light.pageR, light.page, TINT) &&
            alike(light.b[i], l, light.pageB, light.page, TINT)

    /** Whether channel [c] stands to its luminance [l] as [d] does to [m], [percent] more or less. */
    private fun alike(c: Int, l: Int, d: Int, m: Int, percent: Int): Boolean = abs(c * m - d * l) * 100L <= percent.toLong() * l * m

    /**
     * The brightest spot in every cell: means of small squares, so that
     * noise does not count. Returns those of all squares, cell by cell.
     */
    private fun brightest(px: IntArray, w: Int, h: Int, light: Light): IntArray {
        val cell = light.cell
        val s = max(1, (cell + 1) / 3)
        val each = (cell + s - 1) / s * ((cell + s - 1) / s)
        val squares = IntArray(light.gw * light.gh * each)
        for (gy in 0 until light.gh) {
            val y1 = min(h, (gy + 1) * cell)
            for (gx in 0 until light.gw) {
                val x1 = min(w, (gx + 1) * cell)
                var best = -1
                val i = gy * light.gw + gx
                var k = i * each
                var y = gy * cell
                while (y < y1) {
                    val ye = min(y1, y + s)
                    var x = gx * cell
                    while (x < x1) {
                        val xe = min(x1, x + s)
                        var r = 0
                        var g = 0
                        var b = 0
                        for (yy in y until ye) {
                            for (n in yy * w + x until yy * w + xe) {
                                val c = px[n]
                                r += (c shr 16) and 0xFF
                                g += (c shr 8) and 0xFF
                                b += c and 0xFF
                            }
                        }
                        val m = (ye - y) * (xe - x)
                        r /= m
                        g /= m
                        b /= m
                        squares[k++] = (r shl 16) or (g shl 8) or b
                        val l = lum(r, g, b)
                        if (l > best) {
                            best = l
                            light.r[i] = r
                            light.g[i] = g
                            light.b[i] = b
                        }
                        x = xe
                    }
                    y = ye
                }
            }
        }
        return squares
    }

    /** The highest ([up]) or lowest value within [radius] cells, across and then down. */
    private fun slide(map: IntArray, gw: Int, gh: Int, radius: Int, up: Boolean) {
        val pass = IntArray(map.size)
        for (y in 0 until gh) {
            for (x in 0 until gw) {
                var v = map[y * gw + x]
                for (xx in max(0, x - radius)..min(gw - 1, x + radius)) {
                    val o = map[y * gw + xx]
                    if (if (up) o > v else o < v) v = o
                }
                pass[y * gw + x] = v
            }
        }
        for (y in 0 until gh) {
            for (x in 0 until gw) {
                var v = pass[y * gw + x]
                for (yy in max(0, y - radius)..min(gh - 1, y + radius)) {
                    val o = pass[yy * gw + x]
                    if (if (up) o > v else o < v) v = o
                }
                map[y * gw + x] = v
            }
        }
    }

    /** Carries the light of the [paper] (1) across everything else, from the paper seen in eight directions. */
    private fun bridge(light: Light, paper: IntArray) {
        val gw = light.gw
        val gh = light.gh
        val n = gw * gh
        if (paper.all { it == 1 }) return
        val sr = IntArray(n)
        val sg = IntArray(n)
        val sb = IntArray(n)
        val sw = IntArray(n)
        val seen = IntArray(n)
        for (d in 0 until 8) {
            val dx = DX[d]
            val dy = DY[d]
            val step = if (dx != 0 && dy != 0) 14 else 10
            for (row in 0 until gh) {
                val y = if (dy > 0) row else gh - 1 - row
                for (col in 0 until gw) {
                    val x = if (dx > 0) col else gw - 1 - col
                    val i = y * gw + x
                    if (paper[i] == 1) {
                        seen[i] = i
                        continue
                    }
                    val px = x - dx
                    val py = y - dy
                    val from = if (px < 0 || py < 0 || px >= gw || py >= gh) -1 else seen[py * gw + px]
                    seen[i] = from
                    if (from < 0) continue
                    val away = max(abs(x - from % gw), abs(y - from / gw)) * step
                    val weight = 40960 / away
                    sr[i] += light.r[from] * weight
                    sg[i] += light.g[from] * weight
                    sb[i] += light.b[from] * weight
                    sw[i] += weight
                }
            }
        }
        for (i in 0 until n) {
            if (paper[i] == 1) continue
            val weight = sw[i]
            light.r[i] = if (weight > 0) sr[i] / weight else light.pageR
            light.g[i] = if (weight > 0) sg[i] / weight else light.pageG
            light.b[i] = if (weight > 0) sb[i] / weight else light.pageB
        }
    }

    /** The mean of the neighbours no further off than a step: grain goes, the edge of a shadow stays. */
    private fun smooth(map: IntArray, gw: Int, gh: Int) {
        val from = map.copyOf()
        for (y in 0 until gh) {
            for (x in 0 until gw) {
                val v = from[y * gw + x]
                var sum = 0
                var count = 0
                for (yy in max(0, y - 1)..min(gh - 1, y + 1)) {
                    for (xx in max(0, x - 1)..min(gw - 1, x + 1)) {
                        val o = from[yy * gw + xx]
                        if (abs(o - v) * 100 > STEP * max(o, v)) continue
                        sum += o
                        count++
                    }
                }
                map[y * gw + x] = (sum + count / 2) / count
            }
        }
    }

    /** 3 × 3 box mean, edges clamped. */
    private fun blur(map: IntArray, gw: Int, gh: Int) {
        val pass = IntArray(map.size)
        for (y in 0 until gh) {
            for (x in 0 until gw) {
                pass[y * gw + x] = map[y * gw + max(0, x - 1)] + map[y * gw + x] + map[y * gw + min(gw - 1, x + 1)]
            }
        }
        for (y in 0 until gh) {
            for (x in 0 until gw) {
                map[y * gw + x] = (pass[max(0, y - 1) * gw + x] + pass[y * gw + x] + pass[min(gh - 1, y + 1) * gw + x] + 4) / 9
            }
        }
    }

    /**
     * Runs [each] over every pixel with [maps] read at its place, between
     * the middles of the cells they have a value for; those are 256ths.
     */
    private inline fun across(
        w: Int,
        h: Int,
        light: Light,
        maps: Array<IntArray>,
        each: (i: Int, at: IntArray) -> Unit,
    ) = across(w, h, light.cell, light.gw, light.gh, maps, each)

    private inline fun across(
        w: Int,
        h: Int,
        cell: Int,
        gw: Int,
        gh: Int,
        maps: Array<IntArray>,
        each: (i: Int, at: IntArray) -> Unit,
    ) = over(w, h, cell, gw, gh, maps) { x, y, at -> each(y * w + x, at) }

    private inline fun over(
        w: Int,
        h: Int,
        cell: Int,
        gw: Int,
        gh: Int,
        maps: Array<IntArray>,
        each: (x: Int, y: Int, at: IntArray) -> Unit,
    ) {
        val rows = Array(maps.size) { IntArray(gw) }
        val at = IntArray(maps.size)
        for (y in 0 until h) {
            val fy = max(0, (y * 2 + 1 - cell) * 128 / cell)
            val y0 = min(fy shr 8, gh - 1)
            val y1 = min(y0 + 1, gh - 1)
            val ty = fy and 255
            for (m in maps.indices) {
                val map = maps[m]
                for (gx in 0 until gw) rows[m][gx] = map[y0 * gw + gx] * (256 - ty) + map[y1 * gw + gx] * ty
            }
            for (x in 0 until w) {
                val fx = max(0, (x * 2 + 1 - cell) * 128 / cell)
                val x0 = min(fx shr 8, gw - 1)
                val x1 = min(x0 + 1, gw - 1)
                val tx = fx and 255
                for (m in maps.indices) at[m] = (rows[m][x0] * (256 - tx) + rows[m][x1] * tx) shr 8
                each(x, y, at)
            }
        }
    }

    // ── The looks ───────────────────────────────────────────────────────────

    /**
     * White paper under even light, dark print, colours that stand out. A
     * [card] is often printed on a coloured ground: that stays, though only
     * half as strong, since a yellow lamp has its share in it.
     */
    private fun magic(px: IntArray, w: Int, h: Int, card: Boolean) {
        val light = light(px, w, h)
        whiten(px, w, h, light)
        val more = faint(px, w, h, light)
        val curve = curve(px, white = 238, darkest = 1, deepest = 96)
        val top = max(light.pageR, max(light.pageG, light.pageB))
        val groundR = if (card) (255 + 255 * light.pageR / top) / 2 else 255
        val groundG = if (card) (255 + 255 * light.pageG / top) / 2 else 255
        val groundB = if (card) (255 + 255 * light.pageB / top) / 2 else 255
        across(w, h, light, arrayOf(light.picture, more)) { i, at ->
            val c = px[i]
            val r0 = (c shr 16) and 0xFF
            val g0 = (c shr 8) and 0xFF
            val b0 = c and 0xFF
            val gain = at[1] shr 8
            var r = curve[max(0, 255 - ((255 - r0) * gain shr 6))]
            var g = curve[max(0, 255 - ((255 - g0) * gain shr 6))]
            var b = curve[max(0, 255 - ((255 - b0) * gain shr 6))]
            // More colour where there is some; none is made up on grey print.
            val l = lum(r, g, b)
            val high = max(r, max(g, b))
            val low = min(r, min(g, b))
            val k = 256 + min(110, max(0, high - low - 12) * 4)
            r = clamp(l + ((r - l) * k shr 8))
            g = clamp(l + ((g - l) * k shr 8))
            b = clamp(l + ((b - l) * k shr 8))
            // A face keeps its own colours.
            val face = at[0] shr 8
            r += (r0 - r) * face / 255
            g += (g0 - g) * face / 255
            b += (b0 - b) * face / 255
            px[i] = (c and ALPHA) or (r * groundR / 255 shl 16) or (g * groundG / 255 shl 8) or (b * groundB / 255)
        }
    }

    /** Shadows and uneven light gone, and half of the lamp's colour; everything else as it was. */
    private fun clear(px: IntArray, w: Int, h: Int) {
        val light = light(px, w, h)
        val to = max(light.page, 236)
        flatten(
            px, w, h, light,
            min(255, (light.pageR * to / light.page + to) / 2),
            min(255, (light.pageG * to / light.page + to) / 2),
            min(255, (light.pageB * to / light.page + to) / 2),
        )
    }

    /** Shades of grey on white paper. */
    private fun grey(px: IntArray, w: Int, h: Int) {
        val light = light(px, w, h)
        whiten(px, w, h, light)
        val more = faint(px, w, h, light)
        val curve = curve(px, white = 244, darkest = 1, deepest = 70)
        across(w, h, light, arrayOf(light.picture, more)) { i, at ->
            val c = px[i]
            val l = lum(c)
            val v = curve[max(0, 255 - ((255 - l) * (at[1] shr 8) shr 6))]
            px[i] = (c and ALPHA) or ((v + (l - v) * (at[0] shr 8) / 255) * 0x010101)
        }
    }

    /** How much darker print has to become to be read easily, in 64ths: more than 64 only where it is faint. */
    private fun faint(px: IntArray, w: Int, h: Int, light: Light): IntArray {
        val ink = darkest(px, w, h, light, none = 0)
        for (i in ink.indices) ink[i] = max(64, min(142, 64 * READABLE / max(1, 255 - ink[i])))
        repeat(3) { blur(ink, light.gw, light.gh) }
        return ink
    }

    /** Brings the paper to ([toR], [toG], [toB]) everywhere. */
    private fun flatten(px: IntArray, w: Int, h: Int, light: Light, toR: Int, toG: Int, toB: Int) {
        across(w, h, light, arrayOf(light.r, light.g, light.b)) { i, at ->
            val c = px[i]
            val r = min(255, ((c shr 16) and 0xFF) * toR * 256 / max(256, at[0]))
            val g = min(255, ((c shr 8) and 0xFF) * toG * 256 / max(256, at[1]))
            val b = min(255, (c and 0xFF) * toB * 256 / max(256, at[2]))
            px[i] = (c and ALPHA) or (r shl 16) or (g shl 8) or b
        }
    }

    /**
     * Makes the paper white everywhere, and takes the sensor's noise off it.
     *
     * Whether there is anything on the paper is asked of squares about as
     * large as a preview's pixels, whatever the size of the picture. A small
     * picture has little noise left and the full one has all of it, so this
     * is what makes a preview show what will be saved. Where there is print,
     * its pixels stay as they are.
     */
    private fun whiten(px: IntArray, w: Int, h: Int, light: Light) {
        val s = max(1, light.cell / SQUARES)
        val gw = (w + s - 1) / s
        val gh = (h + s - 1) / s
        val dark = IntArray(gw * gh)
        val column = IntArray(w) { it / s }
        over(w, h, light.cell, light.gw, light.gh, arrayOf(light.r, light.g, light.b)) { x, y, at ->
            val c = px[y * w + x]
            val r = ((c shr 16) and 0xFF) * 65280 / max(256, at[0])
            val g = ((c shr 8) and 0xFF) * 65280 / max(256, at[1])
            val b = (c and 0xFF) * 65280 / max(256, at[2])
            // Brighter than the paper counts, too, or noise would add up.
            dark[y / s * gw + column[x]] += 255 - lum(r, g, b)
            px[y * w + x] = (c and ALPHA) or (min(255, r) shl 16) or (min(255, g) shl 8) or min(255, b)
        }
        for (y in 0 until gh) {
            val rows = min(h, (y + 1) * s) - y * s
            for (x in 0 until gw) {
                dark[y * gw + x] = dark[y * gw + x] * 16 / (rows * (min(w, (x + 1) * s) - x * s))
            }
        }
        weigh(dark, gw, gh)
        val open = opened(dark, s, gw, gh, light)
        across(w, h, s, gw, gh, arrayOf(open)) { i, at ->
            val share = at[0] shr 8
            if (share < 255) {
                val c = px[i]
                val r = 255 - (255 - ((c shr 16) and 0xFF)) * share / 255
                val g = 255 - (255 - ((c shr 8) and 0xFF)) * share / 255
                val b = 255 - (255 - (c and 0xFF)) * share / 255
                px[i] = (c and ALPHA) or (r shl 16) or (g shl 8) or b
            }
        }
    }

    /**
     * How much there is on the paper, 0 to 255, for squares of [s] px that
     * are [dark] (16ths of a level): 0 where it is no more than noise.
     */
    private fun opened(dark: IntArray, s: Int, gw: Int, gh: Int, light: Light): IntArray {
        // The light's cell at every square.
        val cell = IntArray(gw * gh) {
            min(light.gh - 1, it / gw * s / light.cell) * light.gw + min(light.gw - 1, it % gw * s / light.cell)
        }
        val bright = IntArray(gw * gh) { max(1, lum(light.r[cell[it]], light.g[cell[it]], light.b[cell[it]])) }
        // Noise makes neighbours differ, and everywhere. Print does so only
        // where it is, and a tinted field nowhere but at its edge.
        val t = TILE * SQUARES
        val tw = (gw + t - 1) / t
        val th = (gh + t - 1) / t
        val noise = IntArray(tw * th)
        val tone = IntArray(tw * th)
        for (ty in 0 until th) {
            for (tx in 0 until tw) {
                val spreads = IntArray(1024)
                val tones = IntArray(1024)
                var groups = 0
                var count = 0
                for (y in ty * t until min(gh, (ty + 1) * t) step SQUARES) {
                    for (x in tx * t until min(gw, (tx + 1) * t) step SQUARES) {
                        var least = dark[y * gw + x]
                        var most = least
                        for (yy in y until min(gh, y + SQUARES)) {
                            for (xx in x until min(gw, x + SQUARES)) {
                                val v = dark[yy * gw + xx]
                                least = min(least, v)
                                most = max(most, v)
                                tones[max(0, min(1023, v))]++
                                count++
                            }
                        }
                        // As the sensor gave it, before the light was divided out.
                        spreads[min(1023, (most - least) * bright[y * gw + x] / 255)]++
                        groups++
                    }
                }
                noise[ty * tw + tx] = level(spreads, groups, 25)
                tone[ty * tw + tx] = level(tones, count, 35)
            }
        }
        val limit = IntArray(gw * gh)
        over(gw, gh, t, tw, th, arrayOf(noise, tone)) { x, y, at ->
            val i = y * gw + x
            val n = at[0] / bright[i]
            // The more noise, the less exact is the light, too.
            limit[i] = max(16, min(at[1] shr 8, n * 3 / 2) + n * NOISE / 10)
        }
        val open = IntArray(gw * gh) { here(dark[it], limit[it]) }
        // Close to print, less is enough: letters stay in one piece.
        val near = open.copyOf()
        weigh(near, gw, gh)
        weigh(near, gw, gh)
        for (i in open.indices) {
            open[i] = max(light.picture[cell[i]], here(dark[i], limit[i] * (320 - near[i]) / 320))
        }
        return open
    }

    /** 0 up to [limit], 255 from 1.8 times as much. */
    private fun here(dark: Int, limit: Int): Int = clamp((dark - limit) * 255 / max(1, limit * 4 / 5))

    /** Weighs every value 2 against 1 for its neighbours, across and down. */
    private fun weigh(map: IntArray, gw: Int, gh: Int) {
        val pass = IntArray(map.size)
        for (y in 0 until gh) {
            for (x in 0 until gw) {
                pass[y * gw + x] = map[y * gw + max(0, x - 1)] + 2 * map[y * gw + x] + map[y * gw + min(gw - 1, x + 1)]
            }
        }
        for (y in 0 until gh) {
            for (x in 0 until gw) {
                map[y * gw + x] = (pass[max(0, y - 1) * gw + x] + 2 * pass[y * gw + x] + pass[min(gh - 1, y + 1) * gw + x] + 8) shr 4
            }
        }
    }

    /**
     * From the [darkest] hundredth of [px] (at most [deepest]) to [white]:
     * black to white, a little steeper in the middle.
     */
    private fun curve(px: IntArray, white: Int, darkest: Int, deepest: Int): IntArray {
        val hist = IntArray(256)
        for (c in px) hist[lum(c)]++
        val need = px.size / 100 * darkest
        var black = 0
        var seen = 0
        while (black < deepest && seen + hist[black] <= need) {
            seen += hist[black]
            black++
        }
        return IntArray(256) {
            val t = clamp((it - black) * 255 / (white - black))
            // Half of the way to 3t² − 2t³.
            val s = (3 * 255 - 2 * t) * t / 255 * t / 255
            (t + s) / 2
        }
    }

    /**
     * Black on white. How dark print is differs from place to place, so the
     * line is drawn at [cut] (of 255) between the ink around and the paper;
     * [soft] keeps edges from turning to stairs. A portrait stays in grey.
     */
    private fun print(px: IntArray, w: Int, h: Int, cut: Int, soft: Int) {
        val light = light(px, w, h)
        whiten(px, w, h, light)
        val ink = inkAround(px, w, h, light)
        across(w, h, light, arrayOf(ink, light.picture, grain(light))) { i, at ->
            val c = px[i]
            val dark = at[0] shr 8
            val l = lum(c)
            val line = min(cut, (255 - (at[2] shr 8) - dark) * 255 / (255 - dark))
            var v = clamp(((l - dark) * 255 / (255 - dark) - line + soft) * 255 / (2 * soft))
            // Of a face, black and white would leave a blot.
            v += (l - v) * (at[1] shr 8) / 255
            px[i] = (c and ALPHA) or (v * 0x010101)
        }
    }

    /** How dark the print around every cell is; where there is none, a level the paper's grain does not reach. */
    private fun inkAround(px: IntArray, w: Int, h: Int, light: Light): IntArray {
        val ink = darkest(px, w, h, light, none = 120)
        repeat(3) { blur(ink, light.gw, light.gh) }
        return ink
    }

    /** How dark the sensor's noise alone can make the paper: the less light there was, the darker. */
    private fun grain(light: Light): IntArray =
        IntArray(light.r.size) { max(16, min(96, GRAIN / max(1, lum(light.r[it], light.g[it], light.b[it])))) }

    /**
     * The darkest print at every cell, [none] where there is no print. What is
     * [CLOSE] counts first: a faint rule is to be seen beside bold print, too.
     * Where nothing is, the wider surroundings tell print from the paper's
     * grain. Four pixels at a time: a single dark one is grain.
     */
    private fun darkest(px: IntArray, w: Int, h: Int, light: Light, none: Int): IntArray {
        val gw = light.gw
        val ink = IntArray(gw * light.gh) { 255 }
        for (y in 0 until h) {
            val row = y / light.cell * gw
            val down = if (y + 1 < h) w else 0
            for (x in 0 until w) {
                val k = y * w + x
                val right = if (x + 1 < w) 1 else 0
                val l = (lum(px[k]) + lum(px[k + right]) + lum(px[k + down]) + lum(px[k + down + right])) shr 2
                val i = row + x / light.cell
                if (l < ink[i]) ink[i] = l
            }
        }
        slide(ink, gw, light.gh, CLOSE, up = false)
        val wide = ink.copyOf()
        slide(wide, gw, light.gh, AROUND - CLOSE, up = false)
        val grain = grain(light)
        for (i in ink.indices) {
            val least = max(FAINTEST, grain[i])
            if (255 - ink[i] < least) ink[i] = if (255 - wide[i] < least) none else wide[i]
        }
        return ink
    }

    /** Print in grey, and of large dark areas only the outline. */
    private fun eco(px: IntArray, w: Int, h: Int) {
        val light = light(px, w, h)
        whiten(px, w, h, light)
        val gw = light.gw
        val sum = IntArray(gw * light.gh)
        for (y in 0 until h) {
            for (x in 0 until w) {
                val c = px[y * w + x]
                sum[y / light.cell * gw + x / light.cell] += lum(c)
            }
        }
        for (gy in 0 until light.gh) {
            val rows = min(h, (gy + 1) * light.cell) - gy * light.cell
            for (gx in 0 until gw) {
                val cols = min(w, (gx + 1) * light.cell) - gx * light.cell
                sum[gy * gw + gx] = sum[gy * gw + gx] / (rows * cols)
            }
        }
        repeat(4) { blur(sum, gw, light.gh) }
        across(w, h, light, arrayOf(sum)) { i, at ->
            val c = px[i]
            val l = lum(c)
            val darker = max(0, (at[0] shr 8) - l - 10)
            px[i] = (c and ALPHA) or (max(112, 255 - darker * 2) * 0x010101)
        }
    }

    /**
     * Ink on pure white, in its own colour or in [color]: a signature, a
     * thumb impression. A pen that hardly wrote is brought to full strength.
     */
    private fun ink(px: IntArray, w: Int, h: Int, color: Int?) {
        val light = light(px, w, h)
        whiten(px, w, h, light)
        across(w, h, light, arrayOf(inkAround(px, w, h, light))) { i, at ->
            val c = px[i]
            val full = 255 - (at[0] shr 8)
            // 0 on the paper, 255 in the middle of a stroke.
            val here = clamp(((255 - lum(c)) * 255 / full - 56) * 255 / 114)
            px[i] = (c and ALPHA) or if (color == null) {
                val gain = max(256, 256 * 205 / full)
                (stroke((c shr 16) and 0xFF, gain, here) shl 16) or
                    (stroke((c shr 8) and 0xFF, gain, here) shl 8) or
                    stroke(c and 0xFF, gain, here)
            } else {
                (mix((color shr 16) and 0xFF, 255 - here) shl 16) or
                    (mix((color shr 8) and 0xFF, 255 - here) shl 8) or
                    mix(color and 0xFF, 255 - here)
            }
        }
    }

    /** One channel [c] of a stroke, its darkness times [gain] (of 256), as far as there is ink [here]. */
    private fun stroke(c: Int, gain: Int, here: Int): Int = 255 - min(255, (255 - c) * gain shr 8) * here / 255

    /** [ink] where [v] is 0, white where it is 255. */
    private fun mix(ink: Int, v: Int): Int = ink + (255 - ink) * v / 255

    /**
     * A photo's full range, and white that is white: a lamp's yellow goes,
     * grey haze goes, a dark picture is lifted. It looks at the picture as a
     * whole, never at the face: nobody's skin is to be made lighter.
     */
    private fun auto(px: IntArray) {
        val hist = Array(3) { IntArray(256) }
        for (c in px) {
            hist[0][(c shr 16) and 0xFF]++
            hist[1][(c shr 8) and 0xFF]++
            hist[2][c and 0xFF]++
        }
        val white = IntArray(3) { max(1, level(hist[it], px.size, 99)) }
        val top = max(white[0], max(white[1], white[2]))
        val low = min(white[0], min(white[1], white[2]))
        // Strongly coloured where it is brightest: a red curtain, not a lamp.
        // And blue is more often a wall than a light.
        val most = if (low * 100 < top * 62) 256 else if (white[2] == top) 268 else 400
        val gain = IntArray(3) { min(most, 256 + (top * 256 / white[it] - 256) * 7 / 8) }
        val lums = IntArray(256)
        for (c in px) lums[balanced(c, gain)]++
        val black = min(40, level(lums, px.size * 2, 1))
        val bright = max(150, level(lums, px.size, 99))
        var sum = 0L
        for (v in 0..255) sum += lums[v].toLong() * clamp((v - black) * 255 / (bright - black))
        val lift = max(0, min(80, 100 - (sum / max(1, px.size)).toInt()))
        val curve = IntArray(256) {
            val v = clamp((it - black) * 255 / (bright - black))
            v + lift * v / 255 * (255 - v) / 255
        }
        for (i in px.indices) {
            val c = px[i]
            val r = curve[min(255, ((c shr 16) and 0xFF) * gain[0] shr 8)]
            val g = curve[min(255, ((c shr 8) and 0xFF) * gain[1] shr 8)]
            val b = curve[min(255, (c and 0xFF) * gain[2] shr 8)]
            px[i] = (c and ALPHA) or (r shl 16) or (g shl 8) or b
        }
    }

    private fun balanced(c: Int, gain: IntArray): Int = lum(
        min(255, ((c shr 16) and 0xFF) * gain[0] shr 8),
        min(255, ((c shr 8) and 0xFF) * gain[1] shr 8),
        min(255, (c and 0xFF) * gain[2] shr 8),
    )

    // ── Small parts ─────────────────────────────────────────────────────────

    private fun lum(r: Int, g: Int, b: Int): Int = (299 * r + 587 * g + 114 * b) / 1000

    private fun lum(c: Int): Int = lum((c shr 16) and 0xFF, (c shr 8) and 0xFF, c and 0xFF)

    private fun clamp(v: Int): Int = if (v < 0) 0 else if (v > 255) 255 else v

    /** The value [percent] of [values] are at or below. */
    private fun percentile(values: IntArray, percent: Int): Int {
        val hist = IntArray(256)
        for (v in values) hist[v]++
        return level(hist, values.size, percent)
    }

    private fun level(hist: IntArray, count: Int, percent: Int): Int {
        val need = count.toLong() * percent / 100
        var seen = 0L
        for (v in hist.indices) {
            seen += hist[v]
            if (seen >= need) return v
        }
        return hist.size - 1
    }

    private const val ALPHA = 0xFF shl 24

    /** Cells along the shorter side: under a millimetre of an A4 page each. */
    private const val CELLS = 256

    /** Half the width, in cells, of what the paper closes over. */
    private const val REACH = 3

    /** Light changing by more than this (%) from one cell to the next is an edge. */
    private const val STEP = 7

    /** Behind an edge, this share (%) in one tone is a shadow … */
    private const val ONE_TONE = 64

    /** … and this much where it comes in from the page's border. */
    private const val ONE_TONE_EDGE = 30

    /** Following a side of its frame for this much (%) of it, two sides at least: a photo or a printed box. */
    private const val STRAIGHT = 75

    /** An area this large (% of the page) is judged by its own outline. */
    private const val LARGE = 5

    /** Half the width, in cells, of what is only an edge. */
    private const val THIN = 2

    /** The fewest cells a shadow or a picture has. */
    private const val SMALLEST = 60

    /** How often to look behind an edge for another one. */
    private const val ROUNDS = 5

    /** What has at least this share (%) of the light is the paper itself, and not print. */
    private const val PLAIN = 88

    /** Noise makes paper look brighter than it is by no more than this (of 256). */
    private const val LOWEST = 218

    /** Squares along a cell in which [whiten] looks for print. */
    private const val SQUARES = 3

    /** Cells along an area whose noise is measured by itself. */
    private const val TILE = 16

    /** Print is darker than paper by more than this many tenths of what noise makes neighbours differ. */
    private const val NOISE = 17

    /** How far, in cells, print looks for its darkest neighbour first … */
    private const val CLOSE = 3

    /** … and how far when there is no print that close. */
    private const val AROUND = 10

    /** Paper in a shadow keeps at least this share (%) of the page's light. */
    private const val DARKEST = 30

    /** How much (%) a channel may stray from the paper's colour in a shadow … */
    private const val TINT = 18

    /** … on paper in full light … */
    private const val TINT_LIT = 7

    /** … and from one cell to the next. */
    private const val TINT_STEP = 5

    /** What is not at least this much darker than the paper is no print. */
    private const val FAINTEST = 36

    /** Of paper photographed this bright, one level of 255 may be noise. */
    private const val GRAIN = 2100

    /** Print this much darker than the paper is easy to read. */
    private const val READABLE = 175

    private val DX = intArrayOf(1, -1, 0, 0, 1, -1, 1, -1)
    private val DY = intArrayOf(0, 0, 1, -1, 1, -1, -1, 1)
}
