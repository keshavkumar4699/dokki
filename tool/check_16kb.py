"""16 KB page-size gate for an Android APK or AAB.

Google Play requires apps that target Android 15+ to run on devices with a
16 KB memory page size. For every 64-bit native library that means two
things, and this script checks both:

1. ELF: every PT_LOAD segment's p_align is at least 16384. A library linked
   for 4 KB pages cannot be mapped on a 16 KB device at all.
2. Zip: an uncompressed .so must start at a 16 KB-aligned offset in the
   archive, so the platform can map it straight out of the APK.

32-bit ABIs are listed but not judged (16 KB devices are 64-bit only).

Usage: python tool/check_16kb.py path/to/app.apk [more.apk|.aab ...]
Exit status is 1 if any 64-bit library fails.
"""

import struct
import sys
import zipfile

PAGE = 16384
PT_LOAD = 1


def load_aligns(data):
    """p_align of every PT_LOAD segment, or None if this is not ELF64."""
    if data[:4] != b'\x7fELF' or data[4] != 2:  # EI_CLASS 2 = 64-bit
        return None
    endian = '<' if data[5] == 1 else '>'
    e_phoff = struct.unpack_from(endian + 'Q', data, 0x20)[0]
    e_phentsize, e_phnum = struct.unpack_from(endian + 'HH', data, 0x36)
    aligns = []
    for i in range(e_phnum):
        off = e_phoff + i * e_phentsize
        p_type = struct.unpack_from(endian + 'I', data, off)[0]
        if p_type == PT_LOAD:
            aligns.append(struct.unpack_from(endian + 'Q', data, off + 0x30)[0])
    return aligns


def check(path):
    failed = False
    with zipfile.ZipFile(path) as z:
        libs = [i for i in z.infolist() if i.filename.endswith('.so')]
        if not libs:
            print(f'{path}: no native libraries')
            return False
        print(f'== {path}')
        for info in sorted(libs, key=lambda i: i.filename):
            data = z.read(info)
            abi = info.filename.split('/')[-2]
            name = info.filename.split('/')[-1]
            aligns = load_aligns(data)
            if aligns is None:
                print(f'   {abi:12} {name:34} 32-bit, not judged')
                continue
            elf_ok = all(a >= PAGE for a in aligns)
            # Header offset + local header size = where the bytes start.
            stored = info.compress_type == zipfile.ZIP_STORED
            if stored:
                with z.open(info) as handle:
                    data_offset = handle._fileobj.tell()  # noqa: SLF001
                zip_ok = data_offset % PAGE == 0
            else:
                zip_ok = True  # compressed libs are extracted, not mapped
            ok = elf_ok and zip_ok
            failed |= not ok
            elf = f'min p_align {min(aligns):>6}'
            where = 'stored' if stored else 'deflated'
            mark = 'ok  ' if ok else 'FAIL'
            print(f'{mark} {abi:12} {name:34} {elf}  {where}'
                  + ('' if zip_ok else '  (zip offset not 16 KB aligned)'))
    return failed


if __name__ == '__main__':
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(2)
    bad = False
    for arg in sys.argv[1:]:
        bad |= check(arg)
    if bad:
        print('\n16 KB GATE FAILED: a 64-bit library above will not load on '
              'a 16 KB-page device, and Play will block the upload.')
    sys.exit(1 if bad else 0)
