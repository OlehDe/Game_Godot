extends Control

signal sunk

var ship_size = 1
var hits = 0
var cells = []  # список клітинок корабля у форматі Vector2i

func _ready():
	# для прикладу – пуста логіка, бо клітинки ти розставляєш сам
	pass

func register_cells(new_cells: Array):
	cells = new_cells

func get_cells() -> Array:
	return cells

func hit():
	hits += 1
	if hits >= size:
		emit_signal("sunk", self)
