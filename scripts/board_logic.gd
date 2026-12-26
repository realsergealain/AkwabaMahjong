extends RefCounted
## Règles du mahjong solitaire, sans aucun affichage.
## Coordonnées : 1.0 = une tuile en largeur (x) ou en hauteur (y).

## Chaque plateau est une liste de couches ; chaque couche une liste [ligne, nombre de tuiles].
const LAYOUTS := [
	[[[0, 4], [1, 5], [2, 6], [3, 5], [4, 4]], [[1, 3], [2, 4], [3, 3]], [[2, 2]]],
	[[[0, 5], [1, 6], [2, 7], [3, 6], [4, 5]], [[1, 4], [2, 5], [3, 4]], [[2, 4]]],
	[[[0, 5], [1, 5], [2, 4], [3, 3], [4, 3], [5, 4]], [[0, 4], [1, 4], [2, 3], [3, 2], [4, 2], [5, 3]], [[0, 3], [1, 3]]],
	[[[0, 4], [1, 6], [2, 6], [3, 6], [4, 6], [5, 4]], [[1, 4], [2, 4], [3, 4], [4, 4]], [[2, 2], [3, 2]], [[2.5, 2]]],
	[[[0, 1], [1, 3], [2, 5], [3, 7], [4, 5], [5, 3], [6, 1]], [[1, 2], [2, 4], [3, 6], [4, 4], [5, 2]], [[2, 3], [3, 5], [4, 3]], [[3, 2]]],
	[[[0, 6], [1, 5], [2, 4], [3, 3], [4, 4], [5, 5], [6, 6]], [[0, 5], [1, 4], [2, 3], [3, 2], [4, 3], [5, 4], [6, 5]], [[0, 3], [3, 1], [6, 3]]],
	[[[0, 7], [1, 7], [2, 7], [3, 7], [4, 7]], [[0, 6], [1, 5], [2, 4], [3, 5], [4, 6]], [[1, 3], [2, 3], [3, 3]]],
	[[[0, 6], [1, 6], [2, 6], [3, 6], [4, 6], [5, 6], [6, 6]], [[0.5, 5], [1.5, 5], [2.5, 5], [3.5, 5], [4.5, 5], [5.5, 5]], [[1, 4], [3, 4], [5, 4]]],
]

var x := PackedFloat32Array()
var y := PackedFloat32Array()
var layer := PackedInt32Array()
var kind := PackedInt32Array()
var alive: Array[bool] = []
## Ordre de résolution garanti par le générateur (paires d'indices).
var solution: Array = []


func size() -> int:
	return alive.size()


func remaining() -> int:
	return alive.count(true)


func _clear() -> void:
	x.clear()
	y.clear()
	layer.clear()
	kind.clear()
	alive.clear()


func _add(px: float, py: float, l: int) -> void:
	x.append(px)
	y.append(py)
	layer.append(l)
	kind.append(0)
	alive.append(true)


## Construit le plateau (1 à LAYOUTS.size()) avec `used` symboles différents parmi `symbol_count`.
func build(board: int, used: int, symbol_count: int) -> void:
	_clear()
	var layout: Array = LAYOUTS[board - 1]
	for l in layout.size():
		for row: Array in layout[l]:
			for i in int(row[1]):
				_add(i - (int(row[1]) - 1) / 2.0, float(row[0]), l)
	var order := range(symbol_count)
	order.shuffle()
	var kinds: Array = []
	for p in size() / 2.0:
		kinds.append(order[int(p) % used])
	if not _deal(kinds):
		push_error("Plateau %d impossible à distribuer" % board)


func covered(i: int) -> bool:
	for j in size():
		if alive[j] and layer[j] > layer[i] and absf(x[j] - x[i]) < 0.95 and absf(y[j] - y[i]) < 0.95:
			return true
	return false


func is_free(i: int) -> bool:
	if not alive[i] or covered(i):
		return false
	var left := false
	var right := false
	for j in size():
		if j != i and alive[j] and layer[j] == layer[i] and absf(y[j] - y[i]) < 0.95:
			var dx := x[j] - x[i]
			if absf(dx) < 1.05:
				if dx > 0.0:
					right = true
				else:
					left = true
	return not (left and right)


func free_tiles() -> Array:
	return range(size()).filter(is_free)


func find_pair() -> Array:
	var free := free_tiles()
	for a in free.size():
		for b in range(a + 1, free.size()):
			if kind[free[a]] == kind[free[b]]:
				return [free[a], free[b]]
	return []


## Distribue les symboles en jouant la partie à l'avance : il existe toujours une solution.
func _deal(kinds: Array) -> bool:
	var before := alive.duplicate()
	for attempt in 200:
		alive = before.duplicate()
		solution.clear()
		kinds.shuffle()
		var ok := true
		for k in kinds:
			var free := free_tiles()
			if free.size() < 2:
				ok = false
				break
			free.shuffle()
			# Préfère les couches hautes pour éviter de finir sur une pile bloquée.
			free.sort_custom(func(a: int, b: int) -> bool: return layer[a] > layer[b])
			var a: int = free[0]
			var b: int = free[1 + randi() % mini(3, free.size() - 1)]
			kind[a] = k
			kind[b] = k
			solution.append([a, b])
			alive[a] = false
			alive[b] = false
		if ok:
			alive = before
			return true
	alive = before
	return false


## Fin de partie bloquée : peu de tuiles, ou une pile où une seule tuile est accessible.
## Mélanger sur place ne suffit pas (deux tuiles empilées ne forment jamais une paire).
func needs_spread() -> bool:
	return remaining() > 0 and find_pair().is_empty() and (remaining() <= 8 or free_tiles().size() < 2)


## Mélange les tuiles restantes. Si leur disposition est sans issue (pile de deux tuiles),
## elles sont reposées à plat. Renvoie toujours un plateau gagnable.
func shuffle_remaining(spread := false) -> void:
	var left: Array = range(size()).filter(func(i: int) -> bool: return alive[i])
	var kinds: Array = []
	var seen := {}
	for i: int in left:
		if seen.get(kind[i], false):
			kinds.append(kind[i])
			seen[kind[i]] = false
		else:
			seen[kind[i]] = true
	if not spread and _deal(kinds):
		return
	var middle := 0.0
	for i in size():
		middle += y[i] / size()
	var cols := 4
	var rows := ceili(left.size() / float(cols))
	for n in left.size():
		var row := n / cols
		var in_row := mini(cols, left.size() - row * cols)
		x[left[n]] = n % cols - (in_row - 1) / 2.0
		y[left[n]] = middle + row - (rows - 1) / 2.0
		layer[left[n]] = 0
	_deal(kinds)
