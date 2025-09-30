extends Control

signal sunk

var ship_size = 1  # Обов'язково додайте цю змінну
var hits = 0
var cells = []

func _ready():
	pass

func register_cells(new_cells: Array):
	cells = new_cells

func get_cells() -> Array:
	return cells

func hit():
	hits += 1
	if hits >= ship_size:
		emit_signal("sunk", self)
