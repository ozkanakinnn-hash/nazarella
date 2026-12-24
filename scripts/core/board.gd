class_name Board
extends RefCounted
## Tahtanin kurallari. Ekran bilmez: her hamle, ekranin sirayla oynatacagi
## adimlari (steps) dondurur. Testler ve otomatik oyuncu da bunu kullanir.

const W := 7
const H := 8
const N := W * H
enum { NONE, ROW, COL, KOR, PRISM, BIRD }
const KINDS := ["nazar", "nar", "kehribar", "yonca", "lale", "firuze"]
const POWERS := {"cubuk_y": ROW, "cubuk_d": COL, "kor": KOR, "prizma": PRISM, "kirlangic": BIRD}
const BONUS_MOVES := 5

var mask := PackedByteArray()
var kind := PackedInt32Array()
var power := PackedInt32Array()
var ash := PackedInt32Array()
var ids := PackedInt32Array()
var colors := 5
var moves := 0
var goals := {}      # "nazar": kalan, "kul": kalan
var goals_start := {}
var rng := RandomNumberGenerator.new()
var over := ""       # "", "win", "lose"
var _next_id := 1


static func at(r: int, c: int) -> int:
	return r * W + c


func setup(level: Dictionary, rng_seed := 0) -> void:
	rng.seed = rng_seed if rng_seed != 0 else randi() + 1
	mask.resize(N); kind.resize(N); power.resize(N); ash.resize(N); ids.resize(N)
	colors = int(level.colors)
	moves = int(level.moves)
	over = ""
	goals = {}
	for key in level.goals:
		goals[key] = int(level.goals[key])
	var ash_total := 0
	for r in H:
		var line: String = level.map[r]
		for c in W:
			var ch := line[c]
			var i := at(r, c)
			mask[i] = 0 if ch == "." else 1
			ash[i] = 1 if ch == "a" else (2 if ch == "A" else 0)
			ash_total += ash[i]
			kind[i] = -1
			power[i] = NONE
			ids[i] = 0
	if ash_total > 0:
		goals["kul"] = ash_total
	goals_start = goals.duplicate()
	_fill_start(level)


func _fill_start(level: Dictionary) -> void:
	var fixed: Array = level.get("board", [])
	for attempt in 200:
		for i in N:
			if mask[i] == 0:
				continue
			power[i] = NONE
			if fixed.size() == H and fixed[i / W][i % W] != "?" and fixed[i / W][i % W] != ".":
				kind[i] = int(String(fixed[i / W][i % W]))
				continue
			var k := rng.randi() % colors
			for t in 12:
				kind[i] = k
				if match_at(i).is_empty():
					break
				k = rng.randi() % colors
		if groups().is_empty() and not find_move().is_empty():
			break
	for i in N:
		if mask[i]:
			ids[i] = _new_id()
	for p in level.get("powers", []):
		power[at(int(p[0]), int(p[1]))] = POWERS[p[2]]


func _new_id() -> int:
	_next_id += 1
	return _next_id - 1


func inside(r: int, c: int) -> bool:
	return r >= 0 and c >= 0 and r < H and c < W and mask[r * W + c] == 1


func _plain(r: int, c: int) -> int:
	if r < 0 or c < 0 or r >= H or c >= W:
		return -9
	var i := r * W + c
	return kind[i] if mask[i] == 1 and power[i] == NONE else -9


## i hucresinin icinde oldugu eslesmenin hucreleri (yoksa bos)
func match_at(i: int) -> Array[int]:
	var out: Array[int] = []
	var r := i / W
	var c := i % W
	var k := _plain(r, c)
	if k < 0:
		return out
	var a := c
	while _plain(r, a - 1) == k: a -= 1
	var b := c
	while _plain(r, b + 1) == k: b += 1
	if b - a >= 2:
		for x in range(a, b + 1): out.append(r * W + x)
	a = r
	while _plain(a - 1, c) == k: a -= 1
	b = r
	while _plain(b + 1, c) == k: b += 1
	if b - a >= 2:
		for y in range(a, b + 1):
			if not out.has(y * W + c): out.append(y * W + c)
	for dr in [-1, 0]:
		for dc in [-1, 0]:
			if _plain(r + dr, c + dc) == k and _plain(r + dr, c + dc + 1) == k and _plain(r + dr + 1, c + dc) == k and _plain(r + dr + 1, c + dc + 1) == k:
				for q in [at(r + dr, c + dc), at(r + dr, c + dc + 1), at(r + dr + 1, c + dc), at(r + dr + 1, c + dc + 1)]:
					if not out.has(q): out.append(q)
	return out


func groups() -> Array:
	var g := []
	for r in H:
		var c := 0
		while c < W:
			var k := _plain(r, c)
			var n := 1
			while k >= 0 and _plain(r, c + n) == k: n += 1
			if k >= 0 and n >= 3:
				var cells: Array[int] = []
				for x in n: cells.append(at(r, c + x))
				g.append({"d": "h", "cells": cells})
			c += n
	for c in W:
		var r := 0
		while r < H:
			var k := _plain(r, c)
			var n := 1
			while k >= 0 and _plain(r + n, c) == k: n += 1
			if k >= 0 and n >= 3:
				var cells: Array[int] = []
				for x in n: cells.append(at(r + x, c))
				g.append({"d": "v", "cells": cells})
			r += n
	for r in H - 1:
		for c in W - 1:
			var k := _plain(r, c)
			if k >= 0 and _plain(r, c + 1) == k and _plain(r + 1, c) == k and _plain(r + 1, c + 1) == k:
				var cells: Array[int] = [at(r, c), at(r, c + 1), at(r + 1, c), at(r + 1, c + 1)]
				g.append({"d": "q", "cells": cells})
	return g


func _swap(a: int, b: int) -> void:
	var t := kind[a]; kind[a] = kind[b]; kind[b] = t
	t = power[a]; power[a] = power[b]; power[b] = t
	t = ids[a]; ids[a] = ids[b]; ids[b] = t


func adjacent(a: int, b: int) -> bool:
	return absi(a / W - b / W) + absi(a % W - b % W) == 1


## Eslesme yapan butun hamleler: [a, b, eslesen hucreler]
func legal_moves() -> Array:
	var out := []
	for i in N:
		if mask[i] == 0: continue
		for d in [1, W]:
			var j: int = i + d
			if j >= N or (d == 1 and i % W == W - 1) or mask[j] == 0: continue
			if power[i] != NONE or power[j] != NONE: continue
			_swap(i, j)
			var m := match_at(i)
			for q in match_at(j):
				if not m.has(q): m.append(q)
			_swap(i, j)
			if not m.is_empty(): out.append([i, j, m])
	return out


func find_move() -> Array:
	var best := []
	var best_score := -1.0
	for m in legal_moves():
		var s := score_cells(m[2], m[0], m[1])
		if s > best_score:
			best_score = s
			best = m
	return best


## Hamlenin hedefe katkisi (ipucu ve otomatik oyuncu icin)
func score_cells(cells: Array, a := -1, b := -1) -> float:
	var s := float(cells.size()) * 0.4 + (3.0 if cells.size() > 3 else 0.0) + (3.0 if cells.size() > 4 else 0.0)
	for q in cells:
		if ash[q] > 0: s += 1.6
		var k: int = kind[q]
		if q == a: k = kind[b]
		elif q == b: k = kind[a]
		if k >= 0 and goals.get(KINDS[k], 0) > 0: s += 1.0
	return s


# ---------------------------------------------------------------- hamleler

func swap(a: int, b: int) -> Array:
	if over != "" or moves <= 0 or not adjacent(a, b) or mask[a] == 0 or mask[b] == 0:
		return []
	_swap(a, b)
	if power[a] != NONE or power[b] != NONE:
		moves -= 1
		var steps := [{"t": "swap", "a": a, "b": b, "ok": true}]
		if power[a] != NONE and power[b] != NONE:
			_combo(b, a, steps)
		else:
			var p := a if power[a] != NONE else b
			var o := b if p == a else a
			_fire([[p, power[p], kind[o]]], steps)
		return _resolve(steps, [])
	if match_at(a).is_empty() and match_at(b).is_empty():
		_swap(a, b)
		return [{"t": "swap", "a": a, "b": b, "ok": false}]
	moves -= 1
	return _resolve([{"t": "swap", "a": a, "b": b, "ok": true}], [a, b])


## Guc tasina dokununca patlar
func tap(i: int) -> Array:
	if over != "" or moves <= 0 or mask[i] == 0 or power[i] == NONE:
		return []
	moves -= 1
	var steps := []
	_fire([[i, power[i], -1]], steps)
	return _resolve(steps, [])


func hammer(i: int) -> Array:
	if over != "" or mask[i] == 0:
		return []
	var steps := []
	if power[i] != NONE:
		_fire([[i, power[i], -1]], steps)
	else:
		_clear({i: true}, [], [{"p": "cekic", "i": i}], steps)
	return _resolve(steps, [])


func shuffle() -> Array:
	if over != "":
		return []
	var steps := []
	_shuffle(steps)
	return steps


func add_moves(n: int) -> void:
	moves += n
	if over == "lose":
		over = ""


func progress() -> float:
	var total := 0.0
	var left := 0.0
	for k in goals_start:
		total += goals_start[k]
		left += maxi(0, goals[k])
	return 1.0 if total == 0.0 else 1.0 - left / total


func won() -> bool:
	for k in goals:
		if goals[k] > 0: return false
	return true


# ------------------------------------------------------------ guc taslari

func _row(r: int) -> Array[int]:
	var o: Array[int] = []
	for c in W:
		if inside(r, c): o.append(at(r, c))
	return o


func _col(c: int) -> Array[int]:
	var o: Array[int] = []
	for r in H:
		if inside(r, c): o.append(at(r, c))
	return o


func _disk(i: int, rad: int, cut: int) -> Array[int]:
	var o: Array[int] = []
	var r := i / W
	var c := i % W
	for y in range(r - rad, r + rad + 1):
		for x in range(c - rad, c + rad + 1):
			if inside(y, x) and absi(y - r) + absi(x - c) <= cut: o.append(at(y, x))
	return o


func _top_kind() -> int:
	var n := PackedInt32Array(); n.resize(KINDS.size())
	for i in N:
		if mask[i] and power[i] == NONE and kind[i] >= 0: n[kind[i]] += 1
	var best := 0
	for k in KINDS.size():
		if n[k] > n[best]: best = k
	return best


func _of_kind(k: int) -> Array[int]:
	var o: Array[int] = []
	for i in N:
		if mask[i] and power[i] == NONE and kind[i] == k: o.append(i)
	return o


## Kirlangicin konacagi en gerekli hucre
func _bird_target(hits: Dictionary) -> int:
	var best: Array[int] = []
	var top := -1.0
	for i in N:
		if mask[i] == 0 or hits.has(i): continue
		var s := 0.0
		if ash[i] > 0: s = 2.0 + ash[i]
		elif power[i] == NONE and kind[i] >= 0 and goals.get(KINDS[kind[i]], 0) > 0: s = 1.0
		if s > top:
			top = s
			best = [i]
		elif s == top: best.append(i)
	return -1 if best.is_empty() else best[rng.randi() % best.size()]


## queue: [[hucre, guc, degistirilen renk]] zinciriyle birlikte patlatir
func _fire(queue: Array, steps: Array) -> void:
	var hits := {}
	var fx := []
	var fired := {}
	while not queue.is_empty():
		var q: Array = queue.pop_front()
		var i: int = q[0]
		var p: int = q[1]
		var key := "%d_%d" % [i, p]
		if fired.has(key): continue
		fired[key] = true
		var cells: Array[int] = [i]
		var f := {"p": p, "i": i}
		match p:
			ROW: cells.append_array(_row(i / W))
			COL: cells.append_array(_col(i % W))
			KOR: cells.append_array(_disk(i, 2, 3))
			PRISM:
				var k: int = q[2] if q[2] >= 0 else _top_kind()
				f["targets"] = _of_kind(k)
				f["kind"] = k
				cells.append_array(f["targets"])
			BIRD:
				cells.append_array(_disk(i, 1, 1))
				for c in cells: hits[c] = true
				var t := _bird_target(hits)
				if t >= 0:
					f["to"] = t
					cells.append(t)
					if q.size() > 3: queue.append([t, q[3], -1])
		if q.size() > 4: cells.append_array(q[4])
		fx.append(f)
		for c in cells:
			hits[c] = true
			if power[c] != NONE and c != i: queue.append([c, power[c], -1])
	_clear(hits, [], fx, steps)


## Iki guc tasi yan yana gelince
func _combo(a: int, b: int, steps: Array) -> void:
	var pa := power[a]
	var pb := power[b]
	var pair := [mini(pa, pb), maxi(pa, pb)]
	var lines := func(p: int) -> bool: return p == ROW or p == COL
	power[a] = NONE
	power[b] = NONE
	steps.append({"t": "combo", "a": a, "b": b, "p": pair})
	var r := b / W
	var c := b % W
	if pa == PRISM and pb == PRISM:
		var all := {}
		for i in N:
			if mask[i]: all[i] = true
		_clear(all, [], [{"p": PRISM, "i": b, "targets": all.keys(), "kind": -1}], steps)
	elif pa == PRISM or pb == PRISM:
		var other := pb if pa == PRISM else pa
		var targets := _of_kind(_top_kind())
		var made := []
		var queue := [[b, NONE, -1, NONE, [a]]]
		for t in targets:
			var p := other
			if lines.call(other): p = ROW if rng.randi() % 2 == 0 else COL
			power[t] = p
			made.append({"i": t, "p": p})
			queue.append([t, p, -1])
		steps.append({"t": "convert", "made": made, "from": b})
		_fire(queue, steps)
	elif pa == BIRD or pb == BIRD:
		var carry := pb if pa == BIRD else pa
		if carry == BIRD: _fire([[a, BIRD, -1], [b, BIRD, -1], [at(r, c), 100 + BIRD, -1, NONE, _extra_birds(2)]], steps)
		else: _fire([[b, BIRD, -1, carry, [a]]], steps)
	elif lines.call(pa) and lines.call(pb):
		_fire([[b, ROW, -1], [b, COL, -1, NONE, [a]]], steps)
	elif pa == KOR and pb == KOR:
		_fire([[b, KOR, -1, NONE, _disk(b, 3, 5) + [a]]], steps)
	else:
		var queue := [[b, KOR, -1, NONE, [a]]]
		for d in [-1, 0, 1]:
			if r + d >= 0 and r + d < H: queue.append([at(r + d, c), ROW, -1])
			if c + d >= 0 and c + d < W: queue.append([at(r, c + d), COL, -1])
		_fire(queue, steps)


func _extra_birds(n: int) -> Array:
	var o := []
	var seen := {}
	for x in n:
		var t := _bird_target(seen)
		if t >= 0:
			seen[t] = true
			o.append(t)
	return o


# --------------------------------------------------------- temizle, dusur

func _clear(hits: Dictionary, made: Array, fx: Array, steps: Array) -> void:
	var keep := {}
	for m in made: keep[m.i] = m.p
	var cells := []
	var ash_hit := []
	for i in hits:
		if mask[i] == 0: continue
		if ash[i] > 0:
			ash[i] -= 1
			ash_hit.append({"i": i, "left": ash[i]})
			goals["kul"] = maxi(0, goals["kul"] - 1)
		if kind[i] < 0: continue
		var counted := false
		if power[i] == NONE:
			var g: String = KINDS[kind[i]]
			if goals.get(g, 0) > 0:
				goals[g] -= 1
				counted = true
		if not keep.has(i):
			cells.append({"i": i, "id": ids[i], "k": kind[i], "p": power[i], "goal": counted})
	var made_out := []
	for m in made:
		power[m.i] = m.p
		made_out.append({"i": m.i, "id": ids[m.i], "p": m.p})
	for q in cells:
		kind[q.i] = -1
		power[q.i] = NONE
		ids[q.i] = 0
	steps.append({"t": "clear", "cells": cells, "made": made_out, "ash": ash_hit, "fx": fx, "goals": goals.duplicate(), "progress": progress()})


func _fall(steps: Array) -> void:
	var moved := []
	var spawned := []
	for c in W:
		var slots: Array[int] = []
		for r in range(H - 1, -1, -1):
			if mask[at(r, c)]: slots.append(at(r, c))
		var write := 0
		for read in slots.size():
			var s := slots[read]
			if kind[s] < 0: continue
			if read != write:
				var d := slots[write]
				kind[d] = kind[s]; power[d] = power[s]; ids[d] = ids[s]
				kind[s] = -1; power[s] = NONE; ids[s] = 0
				moved.append({"id": ids[d], "from": s, "to": d})
			write += 1
		var up := 1
		while write < slots.size():
			var d := slots[write]
			kind[d] = rng.randi() % colors
			ids[d] = _new_id()
			spawned.append({"id": ids[d], "k": kind[d], "to": d, "up": up})
			up += 1
			write += 1
	if not moved.is_empty() or not spawned.is_empty():
		steps.append({"t": "fall", "moved": moved, "spawned": spawned})


func _resolve(steps: Array, pair: Array) -> Array:
	_fall(steps)
	_cascade(steps, pair)
	if won():
		over = "win"
		_fiesta(steps)
		steps.append({"t": "end", "r": "win"})
	elif moves <= 0:
		over = "lose"
		steps.append({"t": "end", "r": "lose"})
	elif not _has_power() and legal_moves().is_empty():
		_shuffle(steps)
	return steps


func _has_power() -> bool:
	for i in N:
		if power[i] != NONE: return true
	return false


func _cascade(steps: Array, pair: Array) -> void:
	var chain := 0
	while chain < 40:
		var g := groups()
		if g.is_empty(): return
		chain += 1
		var hits := {}
		var made := []
		var taken := {}
		var in_h := {}
		var in_v := {}
		for q in g:
			for i in q.cells:
				hits[i] = true
				if q.d == "h": in_h[i] = true
				elif q.d == "v": in_v[i] = true
		g.sort_custom(func(x, y): return x.cells.size() > y.cells.size())
		var used := {}
		var make := func(cells: Array, p: int, prefer: Array) -> void:
			for i in cells:
				if used.has(i): return
			var spot: int = cells[cells.size() / 2]
			for x in prefer:
				if cells.has(x):
					spot = x
					break
			for i in cells: used[i] = true
			made.append({"i": spot, "p": p})
		for q in g:
			if q.d != "q" and q.cells.size() >= 5: make.call(q.cells, PRISM, pair)
		for q in g:
			if q.d != "h": continue
			for i in q.cells:
				if in_v.has(i) and not used.has(i):
					var cells: Array = q.cells.duplicate()
					for v in g:
						if v.d == "v" and v.cells.has(i):
							for x in v.cells:
								if not cells.has(x): cells.append(x)
					make.call(cells, KOR, [i])
					break
		for q in g:
			if q.d != "q" and q.cells.size() == 4: make.call(q.cells, COL if q.d == "h" else ROW, pair)
		for q in g:
			if q.d == "q": make.call(q.cells, BIRD, pair)
		var step_at := steps.size()
		_clear(hits, made, [], steps)
		steps[step_at]["chain"] = chain
		_fall(steps)
		pair = []


## Kazaninca kalan hamleler guc tasina donusup patlar
func _fiesta(steps: Array) -> void:
	var left := moves
	if left <= 0: return
	var pool: Array[int] = []
	for i in N:
		if mask[i] and power[i] == NONE and kind[i] >= 0: pool.append(i)
	for i in range(pool.size() - 1, 0, -1):
		var j := rng.randi() % (i + 1)
		var t := pool[i]; pool[i] = pool[j]; pool[j] = t
	var made := []
	var queue := []
	for x in mini(mini(left, 12), pool.size()):
		var p := [ROW, COL, KOR][rng.randi() % 3] as int
		power[pool[x]] = p
		made.append({"i": pool[x], "p": p})
		queue.append([pool[x], p, -1])
	steps.append({"t": "fiesta", "made": made, "left": left})
	_fire(queue, steps)
	_fall(steps)
	_cascade(steps, [])


func _shuffle(steps: Array) -> void:
	var cells: Array[int] = []
	for i in N:
		if mask[i] and power[i] == NONE: cells.append(i)
	for attempt in 300:
		for i in range(cells.size() - 1, 0, -1):
			var j := rng.randi() % (i + 1)
			_swap(cells[i], cells[j])
		if groups().is_empty() and not legal_moves().is_empty(): break
		if attempt > 150:
			for i in cells: kind[i] = rng.randi() % colors
	var state := []
	for i in N:
		if mask[i]: state.append({"i": i, "id": ids[i], "k": kind[i], "p": power[i]})
	steps.append({"t": "shuffle", "state": state})
