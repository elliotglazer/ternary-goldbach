#!/usr/bin/env python3
"""Reproduce and compare the seven generated Lean files for the binary prefix.

Run with CPython 3.14.7 for the original shuffle and floating-point summation
order. Uses only the standard library. By default, all comparisons are in
memory. With --output, also write to a fresh directory. The proof build never
executes this script. Lean checks all table and arithmetic certificates.
"""
import argparse
import hashlib
import math
import random
from functools import lru_cache
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
HALO = 1 << 18
SPAN = 315
STEP = 105
EXTRA = HALO - 1 + SPAN
WIDTH = 1 << 20
ROWS = 65
SHARDS = 4
LIMIT = 40500
NAME = "MiniRows"
OUTPUT = {}


@lru_cache(maxsize=1)
def small_primes():
    z = bytearray([1]) * 40501
    z[0] = z[1] = 0
    for p in range(2, math.isqrt(len(z)) + 1):
        if z[p]:
            z[p*p::p] = bytes(len(z[p*p::p]))
    return [p for p in range(3,len(z),2) if z[p]]

_pack = bytes.maketrans(bytes([0,1]), b'01')

def sieve(first, length):
    """Bitmap with bit i set exactly when first + 2*i is a prime."""
    assert first >= 3 and first % 2 == 1
    last = first + 2*(length-1)
    assert last <= 40500**2
    b = bytearray([1]) * length
    for p in small_primes():
        if p*p > last: break
        lo = (-first * ((p+1)//2)) % p
        if (first + 2*lo) < p*p:
            lo = (p*p-first)//2
        if lo < length:
            b[lo::p] = bytes((length-1-lo)//p+1)
    return int(b.translate(_pack)[::-1],2)


def setbits(x):
    i = 0
    for b in x.to_bytes((x.bit_length()+7)//8,'little'):
        while b:
            bit = b & -b
            yield i + bit.bit_length() - 1
            b -= bit
        i += 8


def pack(seq, width):
    assert all(0 <= i < (1 << width) for i in seq)
    return sum(v << (j * width) for j, v in enumerate(seq))


def first(S, W):
    missing = (1 << W) - 1
    shifts = []
    for i in setbits(S & ((1 << 65536)-1)):
        nxt = missing & ~(S << i)
        if nxt == missing:
            continue
        shifts.append(i)
        missing = nxt
        if not missing:
            return shifts
    raise RuntimeError('Unable to cover initial row')


def quartet_points(n):
    """b is allowed exactly when n-3-2*(b+u) is prime at all four u."""
    P = sieve(n - 3 - 2*EXTRA, HALO + SPAN)
    Q = P & (P >> STEP)
    return [HALO - 1 - i for i in setbits(Q & (Q >> (2*STEP)))]


def source_cluster(S):
    T = S | (S >> STEP)
    return T | (T >> (2*STEP))


@lru_cache(None)
def allowed(b):
    return tuple(r for r in range(105) if math.gcd(3+2*(r+b),105)==1)


def choose(T, W, n, raw):
    """Favor residues mod 105 while many bits are missing, then cover exact holes."""
    candidates = quartet_points(n)
    random.Random(n).shuffle(candidates)
    selected = []
    missing = (1 << W) - 1
    score = [1.0] * 105
    while missing.bit_count() > 900:
        b = max(candidates, key=lambda s: sum(score[r] for r in allowed(s % 105)))
        selected.append(b)
        candidates.remove(b)
        for r in allowed(b % 105):
            score[r] *= 0.255
        missing &= ~(T >> b)

    holes = list(setbits(missing))
    alive = int.from_bytes(b'\x01' * len(holes), 'little')
    shadow = {
        s: int.from_bytes(bytes((raw[(j+s) >> 3] >> ((j+s) & 7)) & 1 for j in holes), 'little')
        for s in candidates
    }
    while alive:
        s = max(candidates, key=lambda t: (shadow[t] & alive).bit_count())
        if not (alive & shadow[s]):
            raise RuntimeError(f'Uncovered row at {n}')
        alive &= ~shadow[s]
        missing &= ~(T >> s)
        selected.append(s)
        candidates.remove(s)
    assert missing == 0
    return selected


def basic_header(imports, namespace=''):
    return '\n'.join(['module', '', *['public import ' + i for i in imports], '',
        '@[expose] public section', '', 'namespace SmallGoldbach.Grid' + namespace,
        'set_option maxRecDepth 10000', 'set_option maxHeartbeats 0', ''])


def join_tree(names, method):
    if len(names) == 1:
        return names[0]
    h = len(names)//2
    return f'({method} {join_tree(names[:h],method)} {join_tree(names[h:], method)})'


def write_file(mod, lines, ns=''):
    tail = ['', 'end SmallGoldbach.Grid' + ns, '']
    data = '\n'.join(lines + tail)
    if mod in OUTPUT:
        raise ValueError(f'duplicate module {mod}')
    OUTPUT[mod] = data.encode('utf-8')


def basis(name,D,k):
    L = D // 2
    e = (D-1).bit_length()
    small = list(range(3,3+2*(1<<k),2))
    # Every omitted index is covered by an exact spoke of a small odd integer.
    big = [i for i in range(L) if all((3+2*i) % d for d in small)]
    print('big',len(big),flush=True)
    big.extend([0] * (-len(big)%64))
    M = math.prod(3+2*i for i in big) * (math.prod(small)**e)
    print('modulus bits',M.bit_length(),flush=True)
    cs = [pack(big[i:i+64],16) for i in range(0,len(big),64)]
    values = ',\n    '.join(f'gridHex% "{c:x}"' for c in cs)
    write_file(name+'Basis',[
        basic_header(['GridBlocks','GridModulus'],'.'+name),
        f'noncomputable def modulus : Nat := gridBlocks% "{M:x}"',
        f'private def codes : List Nat :=\n  [{values}]',
        '',
        f'theorem basis : TrialDivisors modulus {D} :=',
        f'  modulus_of_cover (L := {L}) (e := {e}) (k := {k}) codes',
        '    (by decide) (by decide) (by decide +kernel) (by decide +kernel)',
        '',
    ],'.'+name)


def sieve_tag(a,L):
    """Tag a composite with a smaller odd divisor, otherwise use a full progression."""
    d = 3 + 2*a
    for p in range(3,math.isqrt(d)+1,2):
        if d % p == 0:
            return 32 + (p-3)//2
    k = ((L-1)//d).bit_length()
    assert k < 32 and L <= d * (1 << k)
    return k


def generate_source(prefix, W, S, chunk):
    """Emit one checked sieve table and the binary starting interval."""
    L = W + EXTRA
    stop = (math.isqrt(3 + 2*L) + 1)//2
    imports = ['GridWheel', prefix+'Basis']
    lines = [basic_header(imports, '.'+prefix), f'noncomputable def bits : Nat := gridBlocks% "{S:x}"']
    pieces = []
    for lo in range(0, stop, chunk):
        hi = min(lo+chunk,stop)
        name = f's{lo}'
        # The Lean tag reader consumes the last index first.
        tag = pack([sieve_tag(a,L) for a in reversed(range(lo,hi))],8)
        lines += [f'private theorem {name} : CleanBelow bits {L} {lo} → CleanBelow bits {L} {hi} :=',
                  f'  tags_sound (a := {lo}) (k := {hi-lo}) (code := gridHex% "{tag:x}") (by decide +kernel)']
        pieces.append(name)
    lines += ['', f'theorem table : PrimeTable bits {L} :=',
              f"  table_of_tags {join_tree(list(reversed(pieces)), 'Function.comp')} (by decide)"]
    shifts = first(S,W)
    lines += ['', f'theorem beginning : Covered 4 {6+2*W} :=',
              f'  initial (w := {W}) (k := {len(shifts)}) (code := gridHex% "{pack(shifts,16):x}")',
              '    table (by decide) (by decide +kernel) (by decide +kernel)', '']
    write_file(prefix + 'Source', lines, '.'+prefix)


def generate_block(prefix, W, T, raw, index, width, chunk):
    D = LIMIT
    n0 = 6 + (1 + index*width)*2*W
    n1 = n0 + width * 2 * W
    assert n1 <= (D+1)**2
    lines = [basic_header([prefix + 'Source'], '.' + prefix)]
    pieces = []
    anchors = 0
    for start in range(0,width,chunk):
        count = min(chunk,width-start)
        lo = n0+start*2*W
        hi = lo+count*2*W
        name = f'p{index}_{start}'
        entries = []
        for n in range(lo,hi,2*W):
            shifts = choose(T, W, n, raw)
            anchors += 4 * len(shifts)
            entries.append(f'({len(shifts)}, gridHex% "{pack(shifts,18):x}")')
        rows = ',\n      '.join(entries)
        lines += [f'private theorem {name} : Covered {lo} {hi} :=',
                  f'  rows_sound (w := {W}) table basis',
                  '    [' + rows + ']',
                  '    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)', '']
        pieces.append(name)
    lines += [f'theorem shard{index} : Covered {n0} {n1} :=',
              '  ' + join_tree(pieces, 'Covered.join'), '']
    write_file(f'{prefix}Shard{index}',lines,'.'+prefix)
    print(f'shard {index} covers [{n0}, {n1}) with {anchors} anchor occurrences', flush=True)


def finish(prefix, W, count, width, name, module, target):
    imports = ['GridBridge'] + [f'{prefix}Shard{i}' for i in range(count)]
    lines = [basic_header(imports)]
    names = [prefix+'.beginning'] + [f'{prefix}.shard{i}' for i in range(count)]
    end = 6 + (1 + width*count)*2*W
    goal = target
    assert goal < end
    ready = module+'Ready'
    lines += [f'theorem {ready} : Covered 4 {end} :=',
              '  '+join_tree(names,'Covered.join'), '',
              f'theorem {name} : TernaryGoldbach.BinaryGoldbachUpTo {goal} :=',
              f'  {ready}.binary (by decide)', '']
    write_file(module, lines)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, help='optional new directory to receive reproduced sources')
    args = parser.parse_args()
    if args.output is not None:
        args.output.mkdir(exist_ok=False)
    S = sieve(3, WIDTH+EXTRA)
    T = source_cluster(S)
    raw = T.to_bytes((WIDTH+EXTRA+7)//8, 'little')
    basis(NAME, LIMIT, 7)
    generate_source(NAME, WIDTH, S, 64)
    for i in range(SHARDS):
        generate_block(NAME, WIDTH, T, raw, i, ROWS, 8)
    finish(NAME, WIDTH, SHARDS, ROWS, 'miniOne', 'MiniGoldbachOne', 540000000)
    if len(OUTPUT) != 7:
        raise ValueError('Unexpected number of generated modules')
    different = []
    for mod, content in sorted(OUTPUT.items()):
        name = mod+'.lean'
        if args.output is not None:
            with (args.output/name).open('xb') as dest:
                dest.write(content)
        if (ROOT/name).read_bytes() != content:
            different.append(name)
        print(hashlib.sha256(content).hexdigest(), name)
    if different:
        raise SystemExit('Different files: ' + ', '.join(different))
    print('All seven certificate files reproduced byte for byte.')


if __name__ == '__main__':
    main()
