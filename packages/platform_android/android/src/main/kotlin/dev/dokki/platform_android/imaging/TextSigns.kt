package dev.dokki.platform_android.imaging

/** What one line says, sign by sign. */
internal class Signs(
    val text: String,
    /** How sure the network is of each sign, 0..1. */
    val sure: FloatArray,
    /** What each sign would be if it is not that one, and how sure of that: a 0 is often almost an O. */
    val rivals: String,
    val rivalSure: FloatArray,
    /** Where the middle of each sign lies along the line, 0..1. */
    val at: FloatArray,
)

/**
 * From the reading network's answer to a line of text (2026-12-28). The
 * network walks along the line in small steps and names one sign, or none,
 * at each; a sign that several steps in a row name is there once.
 */
internal object TextSigns {

    /**
     * What the network can name, in its own order; what a form would not
     * take as it is printed (curly quotes, long dashes) in plain signs.
     * Everything else the published network knows (some 18,000 Chinese and
     * Japanese signs) was left out when it was converted, see
     * `tool/models/text.py`.
     */
    const val KNOWN =
        "!\"#\$%&'()*+,-./:;<=>?@[\\]^_`{|}~0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz" +
            "©®°¼½¾×é÷--''\"\"•₹ "

    /**
     * [answer] has [KNOWN]`.length + 1` values a step, the first of them
     * for "no sign here". The line fills the first [filled] of the steps;
     * what comes after them is empty paper.
     */
    fun read(answer: FloatArray, filled: Float): Signs {
        val names = KNOWN.length + 1
        val steps = answer.size / names
        val text = StringBuilder()
        val rivals = StringBuilder()
        val sure = ArrayList<Float>()
        val rivalSure = ArrayList<Float>()
        val at = ArrayList<Float>()
        var last = 0
        var from = 0
        for (step in 0..steps) {
            var best = 0
            if (step < steps) {
                for (name in 1 until names) {
                    if (answer[step * names + name] > answer[step * names + best]) best = name
                }
            }
            if (best == last && step < steps) continue
            if (last != 0) {
                val surest = (from until step).maxBy { answer[it * names + last] } * names
                var rival = if (last == 1) 2 else 1
                for (name in 1 until names) {
                    if (name != last && answer[surest + name] > answer[surest + rival]) rival = name
                }
                text.append(KNOWN[last - 1])
                sure.add(answer[surest + last])
                rivals.append(KNOWN[rival - 1])
                rivalSure.add(answer[surest + rival])
                at.add(((from + step) / 2f / filled).coerceIn(0f, 1f))
            }
            last = best
            from = step
        }
        return Signs(
            text.toString(),
            sure.toFloatArray(),
            rivals.toString(),
            rivalSure.toFloatArray(),
            at.toFloatArray(),
        )
    }
}
