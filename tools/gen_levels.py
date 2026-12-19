#!/usr/bin/env python3
"""Deterministic 7x7 rotating-pipe level generator for The Waterworks.

Each level is an induced winding pipe path from the Intake (0,0) to the Outfall
(6,6) over a 7x7 brass valve grid. Path tiles carry exactly two openings; all
other cells are single-opening blind stubs. Tapping rotates a tile clockwise.
The canonical path solution is guaranteed by construction and checked here.
"""
import json
import random
from collections import deque
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GRID = 7
CELLS = 49
SEED = 20261224

N, E, S, W = 1, 2, 4, 8
DIRS = [(-1, 0, N, S), (0, 1, E, W), (1, 0, S, N), (0, -1, W, E)]


def idx(r, c):
    return r * GRID + c


def rc(i):
    return i // GRID, i % GRID


def base_snake():
    """49-cell Hamiltonian snake from (0,0) to (6,6)."""
    cells = []
    for r in range(GRID):
        cols = range(GRID) if r % 2 == 0 else range(GRID - 1, -1, -1)
        for c in cols:
            cells.append(idx(r, c))
    assert cells[0] == 0 and cells[-1] == 48
    return cells


def find_path(rng, target_len):
    """Random shortcutting of the 7x7 snake to an odd target length (13..49)."""
    assert 13 <= target_len <= 49 and target_len % 2 == 1
    path = base_snake()
    guard = 0
    while len(path) > target_len and guard < 20000:
        guard += 1
        pairs = []
        for i in range(len(path) - 2):
            ri, ci = rc(path[i])
            for j in range(i + 2, len(path)):
                rj, cj = rc(path[j])
                if abs(ri - rj) + abs(ci - cj) == 1:
                    removed = j - i - 1
                    if removed >= 2 and len(path) - removed >= target_len:
                        pairs.append((i, j))
        if not pairs:
            break
        i, j = rng.choice(pairs)
        path = path[:i + 1] + path[j:]
    # If we removed too much in one jump, retry from the full snake.
    if len(path) != target_len:
        if len(path) < target_len:
            return find_path(rng, target_len)
        return find_path(rng, target_len)
    # Random symmetry around the main diagonal keeps corners fixed and adds variety.
    if rng.random() < 0.5:
        path = [idx(rc(p)[1], rc(p)[0]) for p in path]
    return path


def mask_for_path(path):
    masks = [0] * CELLS
    for k in range(len(path) - 1):
        a, b = path[k], path[k + 1]
        ra, ca = rc(a)
        rb, cb = rc(b)
        if rb == ra - 1:
            da, db = N, S
        elif rb == ra + 1:
            da, db = S, N
        elif cb == ca + 1:
            da, db = E, W
        else:
            da, db = W, E
        masks[a] |= da
        masks[b] |= db
    # External intake flange on the west edge of (0,0), outfall on east edge of (6,6).
    masks[0] |= W
    masks[48] |= E
    return masks


def rot_mask(mask, rot):
    rot %= 4
    return ((mask << rot) | (mask >> (4 - rot))) & 15 if rot else mask


def flow_reaches_outlet(masks, rots):
    q = deque([0])
    seen = {0}
    while q:
        cur = q.popleft()
        m = rot_mask(masks[cur], rots[cur])
        r, c = rc(cur)
        for dr, dc, bit, opp in DIRS:
            if not (m & bit):
                continue
            nr, nc = r + dr, c + dc
            if not (0 <= nr < GRID and 0 <= nc < GRID):
                continue
            nxt = idx(nr, nc)
            if nxt in seen:
                continue
            nm = rot_mask(masks[nxt], rots[nxt])
            if nm & opp:
                seen.add(nxt)
                q.append(nxt)
    return 48 in seen, seen


def make_level(i, rng):
    # Path length climbs from 13 to 25 over the campaign.
    target_len = min(25, 13 + 2 * (i // 2))
    path = None
    while path is None:
        path = find_path(rng, target_len)
        if path is None:
            target_len -= 1
    masks = mask_for_path(path)
    active = [0] * CELLS
    sol_rot = [0] * CELLS
    for p in path:
        active[p] = 1
        sol_rot[p] = 0
    # Blind single-opening stubs on all non-path cells.
    for cell in range(CELLS):
        if active[cell]:
            continue
        masks[cell] = rng.choice([N, E, S, W])
    # Initial rotations: each active tile is turned away from solution by delta.
    # A corner tile has four distinct rotations (cap 3 clockwise turns away);
    # a straight two-opening pipe is symmetric under a half-turn, so its only
    # real offset is one quarter-turn (cap 1). Target par climbs from 10 to 46.
    init_rot = [0] * CELLS
    order = list(path)
    rng.shuffle(order)
    caps = []
    for cell in order:
        straight = masks[cell] in (N | S, E | W)
        caps.append(1 if straight else 3)
    max_par = sum(caps)
    # Target par climbs from 10 to 37 over the 24 levels (the ceiling is set by
    # how many straight pipes a 25-cell path contains, each worth at most 1 turn).
    target_par = min(max_par, 10 + round(i * 27 / 23))
    rng.shuffle(order)
    # Recompute caps in the shuffled order (order was already shuffled once above).
    caps = [1 if masks[cell] in (N | S, E | W) else 3 for cell in order]
    suffix = [0] * (len(order) + 1)
    for k in range(len(order) - 1, -1, -1):
        suffix[k] = suffix[k + 1] + caps[k]
    remaining = target_par
    par = 0
    for k, cell in enumerate(order):
        cap = caps[k]
        lo = max(0, remaining - suffix[k + 1])
        hi = min(cap, remaining)
        delta = rng.randint(lo, hi)
        init_rot[cell] = (0 - delta) % 4
        par += delta
        remaining -= delta
    assert par == target_par
    for cell in range(CELLS):
        if cell not in path:
            init_rot[cell] = rng.randrange(4)
    # Check initial state is not solved and canonical orientation is solved.
    ok_init, _ = flow_reaches_outlet(masks, init_rot)
    ok_sol, wet = flow_reaches_outlet(masks, sol_rot)
    assert not ok_init, f"level {i} starts solved"
    assert ok_sol, f"level {i} canonical solution fails"
    return {
        "number": i + 1,
        "masks": masks,
        "initial_rot": init_rot,
        "solution_rot": sol_rot,
        "active": "".join(str(x) for x in active),
        "path": path,
        "path_len": len(path),
        "par": par,
        "solution_wet": len(wet),
    }


def main():
    rng = random.Random(SEED)
    levels = [make_level(i, rng) for i in range(24)]
    # Target par curve is non-decreasing across the campaign; re-seed attempts if not.
    pars = [lv["par"] for lv in levels]
    assert pars[0] <= 14 and pars[-1] >= 35, f"par curve out of range: {pars}"
    assert all(pars[i] <= pars[i + 1] for i in range(len(pars) - 1)), f"par curve not monotonic: {pars}"
    out = {
        "seed": SEED,
        "grid": GRID,
        "levels": levels,
    }
    (ROOT / "tools" / "levels.json").write_text(json.dumps(out, indent=1) + "\n", encoding="utf-8", newline="\n")
    lines = [
        "extends RefCounted",
        "## Generated 7x7 rotating-pipe boards for Hidden Ones: The Waterworks.",
        "## Regenerate with: python3 tools/gen_levels.py",
        "",
        "const LEVELS := [",
    ]
    for lv in levels:
        lines.append("\t{")
        lines.append(f'\t\t"number": {lv["number"]},')
        lines.append(f'\t\t"masks": {lv["masks"]},')
        lines.append(f'\t\t"initial_rot": {lv["initial_rot"]},')
        lines.append(f'\t\t"solution_rot": {lv["solution_rot"]},')
        lines.append(f'\t\t"active": "{lv["active"]}",')
        lines.append(f'\t\t"path_len": {lv["path_len"]},')
        lines.append(f'\t\t"par": {lv["par"]},')
        lines.append("\t},")
    lines.append("]")
    lines.append("")
    (ROOT / "scripts" / "level_data.gd").write_text("\n".join(lines), encoding="utf-8", newline="\n")
    print("Generated 24 levels, par:", pars)
    print("path lengths:", [lv["path_len"] for lv in levels])
    print("solution wet:", [lv["solution_wet"] for lv in levels])


if __name__ == "__main__":
    main()