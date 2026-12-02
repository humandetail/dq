#!/usr/bin/env python3
"""Extract the client's listed files, preserving patch precedence and source hashes."""
import argparse
import bz2
import ctypes
import hashlib
import json
import shutil
import subprocess
import sys
import struct
import zlib
from collections import Counter
from pathlib import Path, PureWindowsPath

# MPQ hashing/table decryption follows the repository's audit-model-assets.py.
MASK = 0xffffffff
CRYPT = [0] * 1280
seed = 0x100001
for index in range(256):
    for group in range(5):
        seed = (seed * 125 + 3) % 0x2aaaab
        high = (seed & 0xffff) << 16
        seed = (seed * 125 + 3) % 0x2aaaab
        CRYPT[group * 256 + index] = high | (seed & 0xffff)


def hashed(name, kind):
    first, second = 0x7fed7fed, 0xeeeeeeee
    for char in name.upper().replace('/', '\\').encode():
        first = (CRYPT[(kind << 8) + char] ^ ((first + second) & MASK)) & MASK
        second = (char + first + second + (second << 5) + 3) & MASK
    return first


def decrypt(raw, key):
    seed = 0xeeeeeeee
    result = bytearray()
    for (word,) in struct.iter_unpack('<I', raw):
        seed = (seed + CRYPT[0x400 + (key & 255)]) & MASK
        plain = word ^ ((key + seed) & MASK)
        result.extend(struct.pack('<I', plain))
        key = (((~key << 21) + 0x11111111) | (key >> 11)) & MASK
        seed = (plain + seed + (seed << 5) + 3) & MASK
    return bytes(result)


def decompress(raw, expected):
    if len(raw) == expected:
        return raw
    compression, payload = raw[0], raw[1:]
    if compression == 2:
        payload = zlib.decompress(payload)
    elif compression == 16:
        payload = bz2.decompress(payload)
    else:
        raise ValueError(f'Unsupported MPQ compression {compression}')
    if len(payload) != expected:
        raise ValueError('MPQ sector length mismatch')
    return payload


class Archive:
    def __init__(self, path, storm=None):
        self.storm = storm
        if storm:
            self.handle = ctypes.c_void_p()
            if not storm.SFileOpenArchive(str(path).encode(), 0, 0x100, ctypes.byref(self.handle)):
                raise ValueError(f"Cannot open {path}")
        self.raw = path.read_bytes()
        self.base = self.raw.index(b'MPQ\x1a')
        _, _, _, version, self.shift, hash_pos, block_pos, nh, nb = struct.unpack_from('<4sIIHHIIII', self.raw, self.base)
        if version != 0:
            raise ValueError(f'Unsupported MPQ version {version}')
        self.hashes = list(struct.iter_unpack('<IIHHI', decrypt(self.raw[self.base + hash_pos:self.base + hash_pos + nh * 16], hashed('(hash table)', 3))))
        self.by_hash = {}
        for a, b, locale, platform, index in self.hashes:
            self.by_hash.setdefault((a, b), []).append((locale, index))
        self.blocks = list(struct.iter_unpack('<IIII', decrypt(self.raw[self.base + block_pos:self.base + block_pos + nb * 16], hashed('(block table)', 3))))

    def lookup(self, name):
        first, second = hashed(name, 1), hashed(name, 2)
        return [(locale, index) for locale, index in self.by_hash.get((first, second), [])
                if index < len(self.blocks) and self.blocks[index][3] & 0x80000000]

    def read(self, name, index):
        if self.storm:
            locale = next(locale for locale, block in self.by_hash[(hashed(name, 1), hashed(name, 2))] if block == index)
            self.storm.SFileSetLocale(locale)
            handle = ctypes.c_void_p()
            if not self.storm.SFileOpenFileEx(self.handle, name.encode(), 0, ctypes.byref(handle)):
                raise ValueError(f'StormLib cannot open {name}')
            try:
                size = self.storm.SFileGetFileSize(handle, None)
                buffer = ctypes.create_string_buffer(size)
                count = ctypes.c_uint32()
                if size and not self.storm.SFileReadFile(handle, buffer, size, ctypes.byref(count), None):
                    raise ValueError(f'StormLib cannot read {name}')
                if count.value != size:
                    raise ValueError(f'StormLib short read {name}')
                return buffer.raw
            finally:
                self.storm.SFileCloseFile(handle)
        position, compressed, size, flags = self.blocks[index]
        raw = self.raw[self.base + position:self.base + position + compressed]
        if not size:
            return b''
        if flags & 0x10000:
            raise ValueError('Encrypted MPQ file')
        if flags & 0x1000000:
            return decompress(raw, size) if flags & 0x200 else raw
        if not flags & 0x200:
            if len(raw) != size:
                raise ValueError('Unsupported imploded MPQ file')
            return raw
        sector = 512 << self.shift
        count = (size + sector - 1) // sector
        offsets = struct.unpack_from('<' + 'I' * (count + 1), raw)
        return b''.join(decompress(raw[offsets[i]:offsets[i + 1]], min(sector, size - i * sector)) for i in range(count))


def main():
    parser = argparse.ArgumentParser(__doc__)
    parser.add_argument('client', type=Path)
    parser.add_argument('--output', type=Path, default=Path('reference/warcraft-client'))
    parser.add_argument('--archive', action='append', help='Extract a specific archive inside the input directory')
    parser.add_argument('--stormlib', type=Path, help='StormLib shared library for legacy audio and encrypted files')
    args = parser.parse_args()
    storm = ctypes.CDLL(str(args.stormlib)) if args.stormlib else None
    if storm:
        for name in ['SFileOpenArchive', 'SFileOpenFileEx', 'SFileReadFile', 'SFileCloseFile', 'SFileCloseArchive']:
            getattr(storm, name).restype = ctypes.c_bool
        storm.SFileGetFileSize.restype = ctypes.c_uint32
    args.output.mkdir(parents=True, exist_ok=True)
    files, failures, sources = {}, [], []
    # Later archives replace earlier files; original map imports retain priority at integration.
    for name in args.archive or ['war3.mpq', 'War3x.mpq', 'War3xLocal.mpq', 'War3Patch.mpq']:
        archive = Archive(args.client / name, storm)
        listing = archive.read('(listfile)', archive.lookup('(listfile)')[0][1]).decode('utf-8-sig')
        names = sorted(set(listing.splitlines()) | {'(listfile)', '(attributes)'})
        listed_blocks = set()
        count = 0
        for path in names:
            parts = PureWindowsPath(path)
            if parts.is_absolute() or '..' in parts.parts:
                raise ValueError(f'Unsafe archive path: {path}')
            for locale, index in archive.lookup(path):
                listed_blocks.add(index)
                key = path.replace('\\', '/').lower()
                # Non-neutral locales remain available separately instead of silently overwriting.
                relative = key if locale == 0 else f'locales/{locale:04x}/{key}'
                try:
                    raw = archive.read(path, index)
                    destination = args.output / 'files' / relative
                    destination.parent.mkdir(parents=True, exist_ok=True)
                    previous = files.get(relative)
                    if previous:
                        backup = args.output / 'overrides' / previous['archive'] / relative
                        backup.parent.mkdir(parents=True, exist_ok=True)
                        shutil.copyfile(destination, backup)
                    destination.write_bytes(raw)
                    files[relative] = dict(path=path, archive=name, locale=locale, bytes=len(raw), sha256=hashlib.sha256(raw).hexdigest())
                    if previous:
                        files[relative]['supersedes'] = previous
                    count += 1
                except (ValueError, AssertionError, zlib.error, struct.error) as error:
                    position, compressed, size, flags = archive.blocks[index]
                    preserved = args.output / 'failed-blocks' / name / f'{index}.bin'
                    preserved.parent.mkdir(parents=True, exist_ok=True)
                    preserved.write_bytes(archive.raw[archive.base + position:archive.base + position + compressed])
                    failures.append(dict(path=path, archive=name, locale=locale, error=str(error), preserved=str(preserved.relative_to(args.output))))
        unlisted = []
        for index, (position, compressed, size, flags) in enumerate(archive.blocks):
            if flags & 0x80000000 and index not in listed_blocks:
                # Preserve unnamed blocks verbatim; their path/decryption key is unknown.
                dest = args.output / 'unlisted' / name / f'{index}.bin'
                dest.parent.mkdir(parents=True, exist_ok=True)
                dest.write_bytes(archive.raw[archive.base + position:archive.base + position + compressed])
                unlisted.append(dict(block=index, bytes=size, compressed=compressed, flags=flags))
        sources.append(dict(archive=name, sha256=hashlib.sha256(archive.raw).hexdigest(), extracted=count, unlisted=unlisted))
        if storm:
            storm.SFileCloseArchive(archive.handle)
        print(name, 'extracted', count, 'unlisted', len(unlisted), flush=True)
    report = dict(sources=sources, files=files, failures=failures,
                  counts=dict(Counter(PureWindowsPath(p).suffix for p in files)))
    if not args.archive:
        nested = []
        for path in sorted((args.output / 'files').glob('*.mpq')):
            output = args.output / 'nested' / path.stem
            command = [sys.executable, __file__, str(path.parent), '--archive', path.name, '--output', str(output)]
            if args.stormlib:
                command.extend(['--stormlib', str(args.stormlib)])
            subprocess.run(command, check=True)
            child = json.loads((output / 'index.json').read_text())
            nested.append(dict(archive=path.name, index=str((output / 'index.json').relative_to(args.output)),
                               files=len(child['files']), failures=len(child['failures'])))
        report['nestedArchives'] = nested
    (args.output / 'index.json').write_text(json.dumps(report, ensure_ascii=False, indent=2) + '\n')
    print('Files:', len(files), 'failures:', len(failures), 'types:', report['counts'], flush=True)


if __name__ == '__main__':
    main()
