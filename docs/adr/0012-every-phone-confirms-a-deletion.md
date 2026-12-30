# ADR 0012: Every phone confirms a deletion before the file leaves Drive

- **Date:** 2026-12-27
- **Status:** Implemented. The wait was set to 30 days on 2026-12-30 (180 before)
- **Source:** the owner's request of 2026-12-27 and answer of 2026-12-30; docs/ARCHITECTURE.md §6.5, §9.8, §19 (M14); follows from ADR 0011

## Context

A deleted item left the phone after 180 days, but its encrypted files stayed in Google Drive until the user deleted the whole backup. Since ADR 0011 the Google account alone opens the backup, so whoever gets into the account could read documents that were deleted long ago.

A file in Drive must not go while another phone still needs it: that cannot be undone. The architecture's rule was to wait until every device's `sync_cursor` had passed the tombstone. No version ever published its cursor.

A cursor would also have been the wrong evidence. It says that a phone has *read* a deletion, not that it *carried it out*. A phone that went on editing the item keeps it (`TOMBSTONE_VS_EDIT`, §9.5). It has read the deletion all the same, and still needs the file.

## Decision

**A phone that carries out another phone's deletion says so in its own log** (`AckTombstonesOp`). A copy in Drive goes only when all of this holds (`SharedLogView.mayDelete`):

1. This phone has purged the item, so its 30 days are over.
2. Every other phone in the backup has the deletion too: it made it, or it has confirmed it.
3. This phone has read every log to its end. The cycle ran without a failure, Drive lists exactly the segments held here, all of them are replayed, and each phone's numbers run from 1 without a gap.
4. Its own deletion is in Drive already. Otherwise a phone restored from there would show the item without its files.

**The wait is 30 days,** on the phone and so in Drive, as in Google Drive's own trash ([source](https://support.google.com/drive/answer/2375102)). The 180 days before were meant for a phone that is offline for a long time. The confirmations now protect that phone whatever the wait is, and dokki has no trash to bring an item back from. So the long wait only left the file readable for whoever gets into the account. An item deleted before this change goes 30 days after the update at the latest.

**A phone that is gone for good has to be removed by the user.** Settings lists the other phones in the backup, each with the date of its last change. dokki never removes one by itself. A removed phone that writes again is back on the list.

**A new phone announces itself before it reads the log,** so that no file goes while it is restoring.

## Consequences

- Every unclear case keeps the file: a log that cannot be read, a gap, a listing that does not match, or a phone on an older dokki, which never confirms anything.
- A confirmation cannot turn out wrong later. The log has no undelete, so an item that is deleted on a phone never comes back there.
- A replaced phone holds back the deletions made on its successor until the user removes it.
- The unknown op is harmless to older versions: they keep and skip it (§9.6).
- The names, notes and tags of deleted items stay in Drive, sealed in the append-only log (ADR 0001). Only deleting the whole backup removes them. Compacting the log is future work.
- After a move to another Google account, the copies in the old account stay as they are.

## Alternatives rejected

- **Published cursors, as §9.8 had it:** they say what a phone has read, not what it kept.
- **Deleting only while one phone is known:** simpler, but a vault that was ever restored onto a new phone would keep its deleted files for good.
- **Forgetting a silent phone after some time:** a phone in a drawer is silent too, and its owner would lose the files it still shows.
- **Keeping 180 days and offering "Also delete from the backup now":** quicker for the one who taps it, but a question with every deletion where there is none today.
