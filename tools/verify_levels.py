"""Independent verifier for Compile Errors: The Crooked Beam.

Does not import the generator. Re-implements beam tracing from the written JSON and
checks every plate: unique solution among all 2^m face assignments, par equals Hamming
distance between start and solution, budget equals par + 4, and every lamp is lit.
"""
import itertools, json, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DIRS = [(-1, 0), (0, 1), (1, 0), (0, -1)]


def trace(size, walls, mirrors, chars, source):
    walls = {tuple(p) for p in walls}
    md = {tuple(p): ch for p, ch in zip(mirrors, chars)}
    r, c, d = source
    lit = set()
    seen = set()
    while True:
        dr, dc = DIRS[d]
        r, c = r + dr, c + dc
        if not (0 <= r < size and 0 <= c < size) or (r, c) in walls:
            break
        if (r, c, d) in seen:
            break
        seen.add((r, c, d))
        if (r, c) in md:
            ch = md[(r, c)]
            if ch == '/':
                d = {0: 1, 1: 0, 2: 3, 3: 2}[d]
            else:
                d = {0: 3, 3: 0, 1: 2, 2: 1}[d]
        lit.add((r, c))
    return lit


def check_plate(lv, label):
    n = lv["size"]
    walls = lv["walls"]
    mirrors = lv["mirrors"]
    lamps = {tuple(p) for p in lv["lamps"]}
    src = lv["sources"][0]
    m = len(mirrors)
    assert len(lv["start"]) == m and len(lv["solution"]) == m, label + " start/solution length"
    assert set(lv["start"]) <= set("/\\") and set(lv["solution"]) <= set("/\\"), label + " chars"
    # all layout cells distinct and in bounds; source on border and points inward
    occ = set()
    for name in ("walls", "mirrors", "lamps"):
        for p in lv[name]:
            assert 0 <= p[0] < n and 0 <= p[1] < n, label + " out of bounds " + name
            t = tuple(p)
            assert t not in occ, label + " overlap " + name
            occ.add(t)
    sr, sc, sd = src
    assert (sr, sc) not in occ, label + " overlap source"
    assert (sr in (0, n - 1) or sc in (0, n - 1)), label + " source not on border"
    assert (sr == 0 and sd == 2) or (sr == n - 1 and sd == 0) or (sc == 0 and sd == 1) or (sc == n - 1 and sd == 3), label + " source dir"
    assert len(lv["sources"]) == 1, label + " single source expected"
    assert len(lamps) >= 1, label + " no lamps"
    sol = list(lv["solution"])
    lit = trace(n, walls, mirrors, sol, src)
    assert lamps <= lit, label + " stored solution does not light all lamps"
    sols = []
    for mask in range(1 << m):
        chars = ['/' if (mask >> i) & 1 else '\\' for i in range(m)]
        if lamps <= trace(n, walls, mirrors, chars, src):
            sols.append(mask)
            if len(sols) > 1:
                break
    assert len(sols) == 1, label + " has %d solutions" % len(sols)
    smask = sum((1 << i) for i, ch in enumerate(sol) if ch == '/')
    assert sols[0] == smask, label + " mask mismatch"
    par = sum(1 for a, b in zip(lv["start"], lv["solution"]) if a != b)
    assert par == lv["par"], label + " par mismatch %d vs %d" % (par, lv["par"])
    assert lv["budget"] == par + 4, label + " budget"
    assert par >= 1, label + " trivial par"
    return m, len(lamps), par, n


def main():
    data = json.loads((ROOT / "data" / "levels.json").read_text(encoding="ascii"))
    t0 = time.time()
    stats = []
    for lv in data["levels"]:
        stats.append(check_plate(lv, "level %s" % lv.get("id")))
    keys = set()
    for lv in data["daily"]:
        k = lv["key"]
        assert k not in keys, "daily duplicate key " + k
        keys.add(k)
        check_plate(lv, "daily " + k)
    assert len(keys) == 365, "daily count %d" % len(keys)
    assert len(data["levels"]) == 90
    assert len(data["chapters"]) == 6 and len(data["lenses"]) == 8
    for ch in range(6):
        assert sum(1 for lv in data["levels"] if lv["chapter"] == ch) == 15
    lens_ids = {l["id"] for l in data["lenses"]}
    for lv in data["levels"] + data["daily"]:
        assert lv["lens"] in lens_ids, "unknown lens"
    sizes = sorted(set(s[3] for s in stats))
    mirs = sorted(set(s[0] for s in stats))
    parh = {}
    for s in stats:
        parh[s[2]] = parh.get(s[2], 0) + 1
    print("VERIFY PASS: 90 levels + 365 daily, all unique by exhaustive enumeration")
    print("sizes", sizes, "mirrors", mirs, "par histogram", dict(sorted(parh.items())))
    print("sec", round(time.time() - t0, 2))


if __name__ == "__main__":
    main()