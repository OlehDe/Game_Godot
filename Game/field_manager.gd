extends Control

const GRID_SIZE = 10
const CELL_SIZE = Vector2(50, 51) # твоя клітинка

# 10×10 масив для поля
var field = []

func _ready():
	# 0 = пусто, 1 = зайнято кораблем
	field.resize(GRID_SIZE)
	for i in range(GRID_SIZE):
		field[i] = []
		for j in range(GRID_SIZE):
			field[i].append(0)

func can_place_ship(start: Vector2i, length: int, horizontal: bool) -> bool:
	# Перевіряємо чи влізе корабель
	for k in range(length):
		var x = start.x + (k if horizontal else 0)
		var y = start.y + (0 if horizontal else k)

		# за межами поля?
		if x < 0 or x >= GRID_SIZE or y < 0 or y >= GRID_SIZE:
			return false

		# клітинка вже зайнята або поруч є корабель
		if not is_cell_free(x, y):
			return false

	return true

func place_ship(start: Vector2i, length: int, horizontal: bool):
	for k in range(length):
		var x = start.x + (k if horizontal else 0)
		var y = start.y + (0 if horizontal else k)
		field[y][x] = 1

func is_cell_free(x: int, y: int) -> bool:
	# перевіряємо клітинку і всі навколо (щоб кораблі не торкались)
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			var nx = x + dx
			var ny = y + dy
			if nx >= 0 and nx < GRID_SIZE and ny >= 0 and ny < GRID_SIZE:
				if field[ny][nx] == 1:
					return false
	return true
