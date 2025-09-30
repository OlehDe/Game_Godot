extends Node2D

var ships = []

func _ready():
	var ship = get_node("Ships/4_corable")
	if ship:
		ships = [ship]
		print("Корабель знайдено")
	else:
		print("Корабель не знайдено")
