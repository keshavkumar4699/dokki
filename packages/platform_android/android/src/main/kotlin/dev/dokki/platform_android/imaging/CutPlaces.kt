package dev.dokki.platform_android.imaging

/**
 * Where in a recipe a backdrop's mask is taken (2026-12-28).
 *
 * The person is cut out of the picture as it was *before* its looks — a
 * filter, the sliders — and the colour is painted after them: the same
 * mask then serves every look the user tries, and a white backdrop stays
 * white however dark the photo is made. Only what moves pixels (a crop, a
 * turn, straightening) has to be done first.
 */
internal object CutPlaces {

    /** What this needs to know of an op; [detail] is a filter's name or a backdrop's method. */
    class Step(val op: String, val detail: String? = null)

    /** Looks change what a pixel shows, never where it is. */
    private val LOOKS = setOf("brightness", "contrast", "exposure", "sharpen", "denoise", "adjust")

    private fun Step.isLook() = op in LOOKS || (op == "filter" && detail != "thumb" && detail != Eraser.ID)

    /**
     * For every backdrop cut out by the networks: the index of the op its
     * mask is taken right before → the backdrop's own index.
     */
    fun of(steps: List<Step>): Map<Int, Int> {
        val places = HashMap<Int, Int>()
        for ((i, step) in steps.withIndex()) {
            if (step.op != "background" || step.detail != "segment") continue
            var at = i
            while (at > 0 && steps[at - 1].isLook()) at--
            places[at] = i
        }
        return places
    }
}
