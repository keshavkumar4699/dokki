package dev.dokki.platform_android

import dev.dokki.platform_android.keystore.WarmStamp
import dev.dokki.platform_android.keystore.KeySession
import kotlin.test.Test
import kotlin.test.assertContentEquals
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

/** The rule that decides whether a restarted process may reopen the vault. */
class WarmStampTest {
    private val stamp = WarmStamp(boot = 7, slept = 60_000, active = 2, epochs = listOf(1, 2))

    @Test
    fun `round-trips through its bytes`() {
        assertEquals(stamp, WarmStamp.decode(stamp.encode()))
    }

    @Test
    fun `same boot, unlocked, no sleep since - fresh`() {
        assertTrue(stamp.isFresh(bootNow = 7, sleptNow = 60_000, lockedNow = false))
        // Clock noise between the two reads is not sleep.
        assertTrue(stamp.isFresh(bootNow = 7, sleptNow = 61_500, lockedNow = false))
    }

    @Test
    fun `the phone is locked now - never`() {
        assertFalse(stamp.isFresh(bootNow = 7, sleptNow = 60_000, lockedNow = true))
    }

    @Test
    fun `the phone slept since - its screen was off and it may have locked`() {
        assertFalse(stamp.isFresh(bootNow = 7, sleptNow = 60_000 + 30_000, lockedNow = false))
    }

    @Test
    fun `another boot - never, and an unknown boot count - never`() {
        assertFalse(stamp.isFresh(bootNow = 8, sleptNow = 60_000, lockedNow = false))
        val unknown = stamp.copy(boot = -1)
        assertFalse(unknown.isFresh(bootNow = -1, sleptNow = 60_000, lockedNow = false))
    }

    @Test
    fun `a stamp whose active epoch it does not hold is refused`() {
        assertFailsWith<IllegalArgumentException> {
            WarmStamp.decode(WarmStamp(boot = 7, slept = 0, active = 3, epochs = listOf(1, 2)).encode())
        }
    }
}

/** What the process-wide session gives the warm session, and keeps from a gone engine. */
class KeySessionProcessTest {
    private fun key(b: Int) = ByteArray(32) { b.toByte() }

    @Test
    fun `a snapshot is a copy of every epoch, and nothing while locked`() {
        val session = KeySession()
        assertNull(session.snapshot())
        session.bindMasterKey(1, key(1), active = false)
        session.bindMasterKey(2, key(2), active = true)
        val snapshot = session.snapshot()!!
        assertEquals(2, snapshot.active)
        assertContentEquals(key(1), snapshot.keys.getValue(1))
        snapshot.wipe()
        // Wiping the copy leaves the session's own keys alone.
        assertContentEquals(key(2), session.masterKeyCopy(2))
        session.lock()
        assertNull(session.snapshot())
    }

    @Test
    fun `listeners hear who locked, and a removed one hears nothing`() {
        val session = KeySession()
        val heard = mutableListOf<Boolean>()
        val gone = mutableListOf<Boolean>()
        val listener = KeySession.LockListener { heard += it }
        val removed = KeySession.LockListener { gone += it }
        session.onLock(listener)
        session.onLock(removed)
        session.removeOnLock(removed)
        session.lock()
        session.lock(fromApp = true)
        assertEquals(listOf(false, true), heard)
        assertTrue(gone.isEmpty())
    }

    @Test
    fun `an engine going away drops its DEKs but the vault stays open`() {
        val session = KeySession()
        session.bindMasterKey(1, key(1), active = true)
        session.releaseAllDeks()
        assertTrue(session.isUnlocked)
    }
}
