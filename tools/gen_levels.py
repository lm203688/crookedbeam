"""Generate Compile Errors: The Crooked Beam campaign and daily plates.

A plate is an n x n lamp room. Mirrors ('/' or '\\') reflect a beam; walls stop it;
lamps are lit when any beam enters their cell. A solution is an assignment of every
mirror that lights every lamp. Every generated plate is verified by brute force over
all 2^m mirror assignments and accepted only when exactly one assignment works.
"""
import json, random, sys, time
from pathlib import Path

DIRS = [(-1, 0), (0, 1), (1, 0), (0, -1)]
N, E, S, W = 0, 1, 2, 3
TURN = {(N, E): '/', (N, W): '\\', (E, N): '/', (E, S): '\\',
        (S, E): '\\', (S, W): '/', (W, N): '\\', (W, S): '/'}
ROOT = Path(__file__).resolve().parent.parent

LENSES = [
    {"id": "quarter", "name": "THE QUARTER MIRROR", "tag": "MIRROR", "lab": "Lamp Room Bench",
     "note": "One brass face turns a beam a single quarter turn.",
     "body": "Every mirror in the lamp room is double-sided: one face sends the beam left, the other sends it right. Tapping a mirror turns it to its other face. There is no third position and no lock."},
    {"id": "beam", "name": "THE STEADY BEAM", "tag": "BEAM", "lab": "Lower Gallery",
     "note": "Open tiles carry light. Slate walls stop it.",
     "body": "A beam leaves its emitter and runs straight until a mirror turns it, a slate wall stops it, or it leaves the room. Lamps are glass and let the beam pass through, so one beam can light several lamps in a row."},
    {"id": "lamp", "name": "THE CROWN LAMP", "tag": "LAMP", "lab": "Signal Stair",
     "note": "A lamp glows only while a beam enters its cell.",
     "body": "Each lamp has a brass ring and a dark lens until light reaches it. When every lamp on the plate glows at once, the room is aligned and the plate closes."},
    {"id": "turn", "name": "THE EXTRA TURN", "tag": "TURN", "lab": "Keeper's Walk",
     "note": "Each tap counts as one turn. Par is the fewest turns from the opening plate.",
     "body": "A clean solve uses exactly par turns. Four spare turns sit in the counter beyond par. A turn spent on the wrong face can be lifted with UNDO before the counter runs out."},
    {"id": "gallery", "name": "THE LONG GALLERY", "tag": "GALLERY", "lab": "Storm Gallery",
     "note": "Long runs between mirrors leave room to read the path.",
     "body": "Later rooms place mirrors farther apart and add more slate. Read each straight run from the emitter outward before touching a face; the first wrong mirror usually shows at the next lamp that stays dark."},
    {"id": "return", "name": "THE RETURN PATH", "tag": "RETURN", "lab": "The Return Path",
     "note": "Every legal plate has exactly one working set of faces.",
     "body": "The lamp room is built by an independent checker that tries every possible face of every mirror. A plate enters the ledger only when exactly one face pattern lights all its lamps. There is no guessing and no second answer."},
    {"id": "evening", "name": "THE EVENING LIGHT", "tag": "DAILY", "lab": "Daily Lamp",
     "note": "One lamp plate is assigned to every calendar date.",
     "body": "The Daily Lamp uses the same room rules with its own plate for each day of the year. Finish it once and the date is stamped with the best rating earned that day; the plate can be replayed to improve the rating."},
    {"id": "crown", "name": "THE CROWN LIGHT", "tag": "CROWN", "lab": "Lantern Crown",
     "note": "Final plates combine the longest runs with the narrowest angles.",
     "body": "The last gallery raises mirror count, slate and par together. Nothing new is introduced: the same single emitter, the same two mirror faces, and the same rule that every lamp must glow."},
]

CHAPTERS = [
    {"id": 0, "name": "THE LAMP ROOM", "subtitle": "A single beam. A few brass faces.", "lens": "quarter", "count": 15},
    {"id": 1, "name": "THE LOWER GALLERY", "subtitle": "Longer turns behind slate.", "lens": "beam", "count": 15},
    {"id": 2, "name": "THE SIGNAL STAIR", "subtitle": "More mirrors in every run.", "lens": "lamp", "count": 15},
    {"id": 3, "name": "THE KEEPER'S WALK", "subtitle": "A narrow gallery, read from the start.", "lens": "turn", "count": 15},
    {"id": 4, "name": "THE STORM GALLERY", "subtitle": "Eight faces, six slate blocks, one path.", "lens": "gallery", "count": 15},
    {"id": 5, "name": "THE LANTERN CROWN", "subtitle": "The last rooms close the light.", "lens": "crown", "count": 15},
]

# (size, mirrors, walls, lamps, par_min, par_max)
BANDS = [
    [(5, 4, 2, 2, 1, 2)] * 15,
    [(5, 5, 3, 2, 2, 2), (5, 5, 3, 2, 2, 3), (6, 5, 3, 2, 2, 3), (6, 5, 4, 2, 2, 3), (6, 6, 4, 2, 2, 3)] * 3,
    [(6, 6, 4, 3, 2, 3), (6, 7, 4, 3, 2, 3), (6, 7, 5, 3, 3, 3), (6, 7, 5, 3, 3, 4)] * 3 + [(6, 7, 5, 3, 3, 4)] * 3,
    [(6, 7, 5, 3, 3, 4), (7, 7, 6, 3, 3, 4), (7, 8, 6, 3, 3, 4), (7, 8, 6, 3, 3, 4)] * 3 + [(7, 8, 6, 3, 3, 4)] * 3,
    [(7, 8, 6, 3, 3, 4), (7, 9, 6, 3, 3, 4), (7, 9, 7, 3, 3, 4), (7, 9, 7, 3, 3, 4)] * 3 + [(7, 9, 7, 3, 3, 4)] * 3,
    [(7, 9, 7, 3, 4, 5), (8, 9, 7, 3, 4, 5), (8, 10, 8, 3, 4, 5), (8, 10, 9, 3, 4, 5)] * 3 + [(8, 10, 9, 3, 4, 5)] * 3,
]


def reflect(d, ch):
    return d ^ 1 if ch == '/' else 3 - d


def trace(size, walls, mirrors, chars, sources):
    wallset = set(map(tuple, walls))
    mdict = {tuple(p): ch for p, ch in zip(mirrors, chars)}
    lit = set()
    for sr, sc, sd in sources:
        r, c, d = sr, sc, sd
        seen = set()
        while True:
            dr, dc = DIRS[d]
            r, c = r + dr, c + dc
            if r < 0 or r >= size or c < 0 or c >= size:
                break
            if (r, c) in wallset:
                break
            key = (r, c, d)
            if key in seen:
                break
            seen.add(key)
            ch = mdict.get((r, c))
            if ch is not None:
                d = reflect(d, ch)
            lit.add((r, c))
    return lit


def chars_for(mask, m):
    return ['/' if (mask >> i) & 1 else '\\' for i in range(m)]


def all_solutions(size, walls, mirrors, sources, lamps, limit=2):
    lamps = set(map(tuple, lamps))
    out = []
    for mask in range(1 << len(mirrors)):
        lit = trace(size, walls, mirrors, chars_for(mask, len(mirrors)), sources)
        if lamps <= lit:
            out.append(mask)
            if len(out) >= limit:
                break
    return out


def generate(rng, size, m, walls_n, lamps_n, par_min, par_max, seen):
    border = [(r, c) for r in range(size) for c in range(size) if r in (0, size - 1) or c in (0, size - 1)]
    for _ in range(120):
        sr, sc = rng.choice(border)
        opts = []
        if sr == 0: opts.append(S)
        if sr == size - 1: opts.append(N)
        if sc == 0: opts.append(E)
        if sc == size - 1: opts.append(W)
        sd = rng.choice(opts)
        r, c, d = sr, sc, sd
        occupied = {(r, c)}
        path = []
        mirrors = []
        solchars = []
        ok = True
        for _i in range(m):
            dr, dc = DIRS[d]
            cands = []
            for k in range(1, min(3, size) + 1):
                nr, nc = r + dr * k, c + dc * k
                if not (1 <= nr < size - 1 and 1 <= nc < size - 1):
                    break
                seg = [(r + dr * t, c + dc * t) for t in range(1, k + 1)]
                if any(p in occupied for p in seg):
                    break
                cands.append((nr, nc, seg))
            if not cands:
                ok = False
                break
            nr, nc, seg = rng.choice(cands)
            td = rng.choice([(d + 1) % 4, (d + 3) % 4])
            mirrors.append((nr, nc))
            solchars.append(TURN[(d, td)])
            for p in seg:
                occupied.add(p)
                path.append(p)
            r, c, d = nr, nc, td
        if not ok:
            continue
        dr, dc = DIRS[d]
        final = []
        rr, cc = r, c
        while True:
            rr += dr
            cc += dc
            if not (0 <= rr < size and 0 <= cc < size) or (rr, cc) in occupied:
                break
            final.append((rr, cc))
        if not final:
            continue
        free = [(rr, cc) for rr in range(size) for cc in range(size)
                if (rr, cc) not in occupied and (rr, cc) not in set(final)]
        rng.shuffle(free)
        walls = free[:walls_n]
        sources = [(sr, sc, sd)]
        # Always place the far lamp at the end of the final ray; fill extras from path and ray.
        pool = []
        for p in path + final + final[::-1]:
            if p not in mirrors and p not in pool:
                pool.append(p)
        extra = [p for p in pool if p != final[-1]]
        if len(extra) < lamps_n - 1:
            continue
        lamps = [final[-1]] + rng.sample(extra, lamps_n - 1)
        lamps = sorted(lamps)
        solstr = ''.join(solchars)
        if not set(lamps) <= trace(size, walls, mirrors, list(solstr), sources):
            continue
        sols = all_solutions(size, walls, mirrors, sources, lamps)
        if len(sols) != 1:
            continue
        mask = sum((1 << i) for i, ch in enumerate(solstr) if ch == '/')
        assert sols[0] == mask
        sig = (size, tuple(walls), tuple(mirrors), tuple(sources), tuple(lamps))
        if sig in seen:
            continue
        seen.add(sig)
        par = rng.randint(par_min, min(par_max, m))
        flip_idx = rng.sample(range(m), par)
        start = list(solstr)
        for fi in flip_idx:
            start[fi] = '\\' if start[fi] == '/' else '/'
        return {
            "size": size,
            "walls": [list(p) for p in sorted(walls)],
            "mirrors": [list(p) for p in mirrors],
            "sources": [list(s) for s in sources],
            "lamps": [list(p) for p in lamps],
            "start": ''.join(start),
            "solution": solstr,
            "par": par,
            "budget": par + 4,
        }
    return None


def main():
    seed = 20261231
    rng = random.Random(seed)
    t0 = time.time()
    seen = set()
    levels = []
    for ch in range(6):
        lens = CHAPTERS[ch]["lens"]
        for slot in range(15):
            band = BANDS[ch][slot]
            lv = None
            for attempt in range(30):
                lv = generate(rng, *band, seen)
                if lv is not None:
                    break
            if lv is None:
                raise SystemExit("FAILED chapter %d slot %d band %s" % (ch, slot, band))
            lv.update({"id": len(levels), "chapter": ch, "slot": slot + 1, "lens": lens})
            # Two lamp-room rooms file the two extra optics so every codex card is reachable in campaign play.
            if ch == 0 and slot == 7:
                lv["lens"] = "return"
            if ch == 0 and slot == 14:
                lv["lens"] = "evening"
            levels.append(lv)
            print("L%02d ch%d slot%02d n%d m%d lamps%d par%d" % (lv["id"], ch, slot + 1, lv["size"], len(lv["mirrors"]), len(lv["lamps"]), lv["par"]), flush=True)
    # 366 daily plates: cycle through six representative bands, keyed by month-day.
    import datetime
    daily_bands = [
        (5, 5, 3, 2, 2, 2),
        (5, 5, 3, 2, 2, 3),
        (6, 6, 4, 2, 2, 3),
        (6, 7, 5, 3, 2, 3),
        (6, 7, 5, 3, 3, 3),
        (7, 8, 6, 3, 3, 4),
    ]
    daily = []
    day = datetime.date(2026, 1, 1)
    end = datetime.date(2026, 12, 31)
    i = 0
    while day <= end:
        band = daily_bands[(i + day.day) % len(daily_bands)]
        lv = None
        for attempt in range(40):
            lv = generate(rng, *band, seen)
            if lv is not None:
                break
        if lv is None:
            raise SystemExit("FAILED daily %s" % day.isoformat())
        key = day.strftime("%m-%d")
        lv["key"] = key
        lv["lens"] = CHAPTERS[(i + day.month) % 6]["lens"]
        daily.append(lv)
        i += 1
        day += datetime.timedelta(days=1)
    data = {
        "meta": {"title": "Compile Errors: The Crooked Beam", "book": "Volume II, Book 07", "seed": seed,
                 "levels": len(levels), "daily": len(daily), "generated": "2026-12-30"},
        "lenses": LENSES,
        "chapters": CHAPTERS,
        "levels": levels,
        "daily": daily,
    }
    out = ROOT / "data" / "levels.json"
    out.write_text(json.dumps(data, ensure_ascii=True, separators=(',', ':')), encoding="ascii")
    print("WROTE", out, out.stat().st_size, "bytes; levels", len(levels), "daily", len(daily), "sec", round(time.time() - t0, 1))


if __name__ == "__main__":
    main()