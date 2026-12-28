package dev.dokki.platform_android.pdf

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.ServiceConnection
import android.os.IBinder
import android.os.Parcel
import android.os.ParcelFileDescriptor
import android.os.RemoteException
import java.io.Closeable
import java.io.File
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/**
 * One PDF, open in [PdfPagesService]. Every call waits for that process
 * and must not come from the main thread; one thread at a time.
 */
internal class PdfPages(private val context: Context) : Closeable {
    private val service = Connection()
    private var bound = false

    var count = 0
        private set

    /** Opens [paper]; without a [password] it says whether it needs one. [workIn] is made and gone again. */
    fun open(paper: File, workIn: File, password: String?): PdfAnswer {
        if (!bound) {
            bound = context.bindService(Intent(context, PdfPagesService::class.java), service, Context.BIND_AUTO_CREATE)
            if (!bound) return PdfAnswer.UNREADABLE
        }
        val room = ParcelFileDescriptor.open(
            workIn,
            ParcelFileDescriptor.MODE_CREATE or ParcelFileDescriptor.MODE_TRUNCATE or ParcelFileDescriptor.MODE_READ_WRITE,
        )
        // Open for the two processes, and already without a name on the disk:
        // the unlocked paper is gone the moment both let go of it.
        workIn.delete()
        return room.use {
            ParcelFileDescriptor.open(paper, ParcelFileDescriptor.MODE_READ_ONLY).use {
                ask(PdfDesk.OPEN) { data ->
                    data.writeFileDescriptor(it.fileDescriptor)
                    data.writeFileDescriptor(room.fileDescriptor)
                    data.writeString(password)
                }
            }
        }
    }

    /** Draws page [index] into [to], a JPEG; its longer side has [longest] pixels, or as many as are useful. */
    fun draw(index: Int, to: File, longest: Int = 0): PdfAnswer = ParcelFileDescriptor.open(
        to,
        ParcelFileDescriptor.MODE_CREATE or ParcelFileDescriptor.MODE_TRUNCATE or ParcelFileDescriptor.MODE_WRITE_ONLY,
    ).use {
        ask(PdfDesk.PAGE) { data ->
            data.writeInt(index)
            data.writeInt(longest)
            data.writeFileDescriptor(it.fileDescriptor)
        }
    }

    override fun close() {
        if (bound) context.unbindService(service)
        bound = false
    }

    private fun ask(what: Int, write: (Parcel) -> Unit): PdfAnswer {
        val desk = service.desk() ?: return PdfAnswer.UNREADABLE
        val data = Parcel.obtain()
        val reply = Parcel.obtain()
        try {
            data.writeInterfaceToken(PdfDesk.NAME)
            write(data)
            desk.transact(what, data, reply, 0)
            reply.readException()
            val answer = PdfAnswer.entries.getOrElse(reply.readInt()) { PdfAnswer.UNREADABLE }
            count = reply.readInt()
            return answer
        } catch (_: RemoteException) {
            // The process is gone: this PDF was too much for it.
            return PdfAnswer.UNREADABLE
        } finally {
            data.recycle()
            reply.recycle()
        }
    }

    private class Connection : ServiceConnection {
        private val there = CountDownLatch(1)

        @Volatile
        private var desk: IBinder? = null

        fun desk(): IBinder? {
            there.await(WAIT_S, TimeUnit.SECONDS)
            return desk
        }

        override fun onServiceConnected(name: ComponentName, service: IBinder) {
            desk = service
            there.countDown()
        }

        override fun onServiceDisconnected(name: ComponentName) {
            desk = null
        }

        override fun onNullBinding(name: ComponentName) = there.countDown()

        override fun onBindingDied(name: ComponentName) {
            desk = null
            there.countDown()
        }
    }

    private companion object {
        const val WAIT_S = 10L
    }
}
