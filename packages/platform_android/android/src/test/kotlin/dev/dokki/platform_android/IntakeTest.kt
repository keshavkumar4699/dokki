package dev.dokki.platform_android

import dev.dokki.platform_android.intake.SharedFiles
import dev.dokki.platform_android.pdf.PdfPageSize
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

/** What may come in from other apps, and how large a PDF's page becomes. */
class IntakeTest {
    private val dokki = "com.sweatik2.dokki"

    private fun foreign(scheme: String?, authority: String?) = SharedFiles.isForeign(scheme, authority, dokki)

    @Test
    fun `another app's files are taken`() {
        assertTrue(foreign("content", "com.whatsapp.provider.media"))
        assertTrue(foreign("content", "0@com.android.providers.downloads.documents"))
        // Another app, whose name only starts the same.
        assertTrue(foreign("content", "com.sweatik2.dokkiviewer.files"))
    }

    @Test
    fun `a path, or a file of dokki's own, is not`() {
        assertFalse(foreign("file", ""))
        assertFalse(foreign("file", "com.whatsapp"))
        assertFalse(foreign("https", "example.org"))
        assertFalse(foreign(null, null))
        assertFalse(foreign("content", null))
        assertFalse(foreign("content", dokki))
        assertFalse(foreign("content", "$dokki.dokki.share"))
        assertFalse(foreign("content", "0@$dokki.dokki.share"))
    }

    @Test
    fun `a page is drawn as it would be printed, and a small one large enough to cut`() {
        assertEquals(2479 to 3508, PdfPageSize.of(595, 842))
        assertEquals(3508 to 2479, PdfPageSize.of(842, 595))
        // A card, 85.6 by 54 mm.
        assertEquals(1800 to 1133, PdfPageSize.of(243, 153))
        // A poster gets no more than a page.
        assertEquals(2481 to 3508, PdfPageSize.of(1684, 2381))
    }

    @Test
    fun `a glance is as large as it is asked to be`() {
        assertEquals(452 to 640, PdfPageSize.of(595, 842, longest = 640))
        assertEquals(640 to 403, PdfPageSize.of(243, 153, longest = 640))
        // Nothing has no side at all.
        assertEquals(1 to 640, PdfPageSize.of(0, 842, longest = 640))
    }
}
