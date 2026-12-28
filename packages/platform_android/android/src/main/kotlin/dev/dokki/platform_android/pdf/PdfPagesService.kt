package dev.dokki.platform_android.pdf

import android.app.Service
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Color
import android.graphics.pdf.PdfRenderer
import android.os.Binder
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.Parcel
import android.os.ParcelFileDescriptor
import android.os.Process
import android.system.ErrnoException
import android.system.Os
import android.system.OsConstants
import java.io.FileDescriptor
import java.io.FileInputStream
import java.io.FileOutputStream
import java.io.IOException
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/** What came of opening a PDF, or of drawing one of its pages. */
internal enum class PdfAnswer {
    DONE,

    /** It asks for a password. */
    LOCKED,
    WRONG_PASSWORD,

    /** No password opens it: a certificate would, or some maker's own program. */
    OTHER_LOCK,
    UNREADABLE,
}

/** How the app and [PdfPagesService] talk to each other. */
internal object PdfDesk {
    const val NAME = "dev.dokki.platform_android.pdf.PdfDesk"

    /** The PDF, a file to work in, the password (or none) → the answer, how many pages. */
    const val OPEN = IBinder.FIRST_CALL_TRANSACTION

    /** Which page, how large (0: as large as is useful), the file for it → the answer. */
    const val PAGE = IBinder.FIRST_CALL_TRANSACTION + 1

    /** Larger ones are not opened where the whole file has to be in memory. */
    const val MAX_LOCKED_BYTES = 80L * 1024 * 1024
}

/**
 * Turns a PDF's pages into pictures, in a process that Android cuts off
 * from everything (`android:isolatedProcess`): no files, no network, no
 * permission, and none of dokki's keys. A PDF comes from anywhere and is
 * read by a large native library; should one ever break that library, it
 * has broken into an empty room. The files it reads and writes are handed
 * in one by one, already open.
 *
 * One PDF at a time. A page that takes too long ends the process, and the
 * app is told that this PDF cannot be read.
 */
class PdfPagesService : Service() {
    private val main = Handler(Looper.getMainLooper())
    private val giveUp = Runnable { Process.killProcess(Process.myPid()) }
    private var pages: PdfRenderer? = null

    override fun onBind(intent: Intent): IBinder = desk

    override fun onDestroy() {
        close()
        super.onDestroy()
    }

    private val desk = object : Binder() {
        override fun onTransact(code: Int, data: Parcel, reply: Parcel?, flags: Int): Boolean {
            if (code != PdfDesk.OPEN && code != PdfDesk.PAGE) return super.onTransact(code, data, reply, flags)
            data.enforceInterface(PdfDesk.NAME)
            main.postDelayed(giveUp, LIMIT_MS)
            try {
                val answer = try {
                    if (code == PdfDesk.OPEN) {
                        open(data.readFileDescriptor(), data.readFileDescriptor(), data.readString())
                    } else {
                        draw(data.readInt(), data.readInt(), data.readFileDescriptor())
                    }
                } catch (_: PdfLockUnknown) {
                    PdfAnswer.OTHER_LOCK
                } catch (_: Exception) {
                    // Whatever is wrong with it, it cannot be read here.
                    PdfAnswer.UNREADABLE
                } catch (_: OutOfMemoryError) {
                    PdfAnswer.UNREADABLE
                }
                reply?.writeNoException()
                reply?.writeInt(answer.ordinal)
                reply?.writeInt(pages?.pageCount ?: 0)
            } finally {
                main.removeCallbacks(giveUp)
            }
            return true
        }
    }

    @Synchronized
    private fun close() {
        pages?.close()
        pages = null
    }

    @Synchronized
    private fun open(paper: ParcelFileDescriptor, room: ParcelFileDescriptor, password: String?): PdfAnswer {
        close()
        room.use {
            paper.use {
                try {
                    pages = renderer(paper.dup())
                    return PdfAnswer.DONE
                } catch (_: SecurityException) {
                    // Locked: opened by dokki itself, as Android can only from 15 on.
                }
                if (paper.statSize > PdfDesk.MAX_LOCKED_BYTES) return PdfAnswer.UNREADABLE
                paper.fileDescriptor.rewind()
                val locked = PdfUnlocker(FileInputStream(paper.fileDescriptor).readBytes())
                if (!locked.locked) return PdfAnswer.UNREADABLE
                val opened = locked.unlock(password.orEmpty())
                    ?: return if (password == null) PdfAnswer.LOCKED else PdfAnswer.WRONG_PASSWORD
                FileOutputStream(room.fileDescriptor).write(opened)
            }
            pages = renderer(room.dup())
            return PdfAnswer.DONE
        }
    }

    /** Closes [file] along with the renderer, and also when there is none. */
    private fun renderer(file: ParcelFileDescriptor): PdfRenderer {
        try {
            file.fileDescriptor.rewind()
            return PdfRenderer(file)
        } catch (e: Exception) {
            file.close()
            throw e
        }
    }

    private fun FileDescriptor.rewind() = try {
        Os.lseek(this, 0, OsConstants.SEEK_SET)
    } catch (e: ErrnoException) {
        throw IOException(e)
    }

    @Synchronized
    private fun draw(index: Int, longest: Int, to: ParcelFileDescriptor): PdfAnswer = to.use {
        val pages = pages ?: return PdfAnswer.UNREADABLE
        val page = pages.openPage(index)
        val picture = try {
            val (width, height) = PdfPageSize.of(page.width, page.height, longest)
            Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888).also {
                // A PDF says what is on the paper, not that the paper is white.
                it.eraseColor(Color.WHITE)
                // For a screen, letters would get edges of red and blue.
                page.render(it, null, null, PdfRenderer.Page.RENDER_MODE_FOR_PRINT)
            }
        } finally {
            page.close()
        }
        val written = picture.compress(Bitmap.CompressFormat.JPEG, QUALITY, FileOutputStream(to.fileDescriptor))
        picture.recycle()
        if (written) PdfAnswer.DONE else PdfAnswer.UNREADABLE
    }

    private companion object {
        /** A large page takes a slow phone about two seconds. */
        const val LIMIT_MS = 30_000L
        const val QUALITY = 90
    }
}

/** How many pixels a page becomes. */
internal object PdfPageSize {
    private const val POINTS_PER_INCH = 72.0
    private const val DPI = 300.0

    /** A4's height at [DPI]; also what dokki keeps of any picture at most. */
    private const val LONGEST = 3508

    /** A page the size of a card still becomes one that can be cut and printed. */
    private const val SHORTEST = 1800

    /**
     * A page of [width] by [height] points as a picture whose longer side
     * has [longest] pixels, or with 0 as many as are useful.
     */
    fun of(width: Int, height: Int, longest: Int = 0): Pair<Int, Int> {
        val edge = max(1, max(width, height))
        val pixels = if (longest > 0) longest.toDouble() else (edge * DPI / POINTS_PER_INCH).coerceIn(SHORTEST.toDouble(), LONGEST.toDouble())
        val scale = pixels / edge
        fun side(points: Int) = min(max(LONGEST, longest), max(1, (points * scale).roundToInt()))
        return side(width) to side(height)
    }
}
