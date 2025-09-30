extends Node2D

const GRID_SIZE = 10
enum CellState { EMPTY, SHIP, MISS, HIT }

var game_grid = []
var grid_container
var ships = []  

var ship_objects = {}

func _ready():
	print("=== ДІАГНОСТИКА PANEL ===")
	
	if has_node("Field"):
		print("✓ Field знайдено")
		grid_container = get_node("Field/GridContainer")
		
		if grid_container:
			print("✓ GridContainer знайдено")
			
			var panels = grid_container.get_children()
			print("Кількість Panel: ", panels.size())
			
			initialize_grid()
			connect_panels()
			find_and_register_ships()  # Знаходимо та реєструємо кораблі
		else:
			print("✗ GridContainer не знайдено")
	else:
		print("✗ Field не знайдено")

func initialize_grid():
	game_grid = []
	for y in range(GRID_SIZE):
		var row = []
		for x in range(GRID_SIZE):
			row.append(CellState.EMPTY)
		game_grid.append(row)
	print("✓ Поле ініціалізовано")

func find_and_register_ships():
	# Шукаємо всі об'єкти кораблів на сцені
	var ship_nodes = find_children("*", "Node2D")  # Або інший тип ваших кораблів
	
	for ship_node in ship_nodes:
		if "corable" in ship_node.name.lower() or "ship" in ship_node.name.lower():
			print("Знайдено корабель: ", ship_node.name)
			register_ship(ship_node)

func register_ship(ship_node) -> void:
	# Визначаємо позицію корабля на сітці
	var grid_pos := world_to_grid(ship_node.global_position)
	var ship_size = get_ship_size(ship_node)
	var is_horizontal = is_ship_horizontal(ship_node)
	
	# Визначаємо всі клітинки, які займає корабель
	var ship_cells = get_ship_cells(grid_pos, ship_size, is_horizontal)
	
	# Перевіряємо чи корабель правильно розміщений
	if not are_cells_valid(ship_cells):
		print("Попередження: корабель ", ship_node.name, " розміщений некоректно")
		return
	
	# Додаємо корабель до системи
	var ship_data = {
		"node": ship_node,
		"cells": ship_cells,
		"size": ship_size,
		"hits": 0,
		"sunk": false
	}
	
	ships.append(ship_data)
	
	# Позначаємо клітинки на полі
	for cell in ship_cells:
		var x = int(cell.x)
		var y = int(cell.y)
		mark_cell(x, y, CellState.SHIP)
		ship_objects[Vector2(x, y)] = ship_data
	
	print("Зареєстровано корабель: ", ship_node.name, " розміром ", ship_size, " на позиції ", grid_pos)

func world_to_grid(world_pos) -> Vector2i:
	# беремо позицію поля (лінія Field у дереві має бути Control/Node2D з правильною глобальною позицією)
	var field_node = $Field
	if not field_node:
		return Vector2i(-1, -1)
	var field_pos = field_node.global_position
	var relative_pos = world_pos - field_pos

	# Розмір клітинки — підстав свій (в тебе це 50x51)
	var CELL_W := 50.0
	var CELL_H := 51.0

	var col := int(floor(relative_pos.x / CELL_W))
	var row := int(floor(relative_pos.y / CELL_H))
	return Vector2i(col, row)

func get_ship_size(ship_node):
	# Визначаємо розмір корабля за ім'ям або іншими ознаками
	if "4_corable" in ship_node.name:
		return 4
	elif "3_corable" in ship_node.name:
		return 3
	elif "2_corable" in ship_node.name:
		return 2
	elif "1_corable" in ship_node.name:
		return 1
	else:
		# Спробуємо визначити за кількістю дочірніх елементів або розміром
		return 1  # За замовчуванням

func is_ship_horizontal(ship_node):
	# Визначаємо орієнтацію корабля за ротацією або формою
	# Повертає true якщо горизонтальний, false якщо вертикальний
	return ship_node.rotation_degrees == 0  # Простий спосіб - за ротацією

func get_ship_cells(start_pos: Vector2i, size: int, horizontal: bool) -> Array:
	var cells := []
	for i in range(size):
		if horizontal:
			cells.append(Vector2i(start_pos.x + i, start_pos.y))
		else:
			cells.append(Vector2i(start_pos.x, start_pos.y + i))
	return cells

func are_cells_valid(cells):
	for cell in cells:
		if cell.x < 0 or cell.x >= GRID_SIZE or cell.y < 0 or cell.y >= GRID_SIZE:
			return false
	return true

func connect_panels():
	if grid_container == null:
		return
		
	var panels = grid_container.get_children()
	print("Знайдено Panel: ", panels.size())
	
	for i in range(panels.size()):
		var panel = panels[i]
		var x = i % GRID_SIZE
		var y = i / GRID_SIZE
		
		panel.set_meta("grid_x", x)
		panel.set_meta("grid_y", y)
		panel.set_meta("clickable", true)
		
		setup_clickable_panel(panel, x, y)
		panel.name = "cell_" + str(x) + "_" + str(y)

func setup_clickable_panel(panel, x, y):
	if panel is Control:
		# Повна прозорість Panel
		panel.self_modulate = Color.TRANSPARENT
		
		# Альтернативно через theme
		var style_box = StyleBoxEmpty.new()
		panel.add_theme_stylebox_override("panel", style_box)
		
		panel.mouse_filter = Control.MOUSE_FILTER_PASS
		panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		panel.gui_input.connect(_on_panel_gui_input.bind(panel))
		
		var color_rect = ColorRect.new()
		color_rect.name = "ColorRect"
		color_rect.size = panel.size
		color_rect.color = Color.TRANSPARENT
		color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(color_rect)
		
		var label = Label.new()
		label.name = "StateLabel"
		label.text = ""
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.size = panel.size
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(label)

func _on_panel_gui_input(event, panel):
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if not panel.get_meta("clickable", true):
				return
				
			var x = panel.get_meta("grid_x")
			var y = panel.get_meta("grid_y")
			
			set_panel_clickable(panel, false)
			handle_cell_click(x, y, panel)

func handle_cell_click(x, y, panel):
	var current_state = game_grid[y][x]
	var next_state = CellState.EMPTY
	
	match current_state:
		CellState.EMPTY:
			next_state = CellState.MISS
		CellState.SHIP:
			next_state = CellState.HIT
		CellState.HIT, CellState.MISS:
			return
	
	mark_cell(x, y, next_state, panel)
	
	if next_state == CellState.HIT:
		check_ship_sunk(x, y)

func mark_cell(x, y, state: CellState, panel = null):
	if x < 0 or x >= GRID_SIZE or y < 0 or y >= GRID_SIZE:
		return
		
	game_grid[y][x] = state
	
	if panel:
		update_panel_visual(panel, state)
	else:
		update_panel_visual_by_coords(x, y, state)

func update_panel_visual(panel, state):
	var color_rect = panel.get_node("ColorRect")
	var label = panel.get_node("StateLabel")
	
	if not color_rect or not label:
		return
		
	match state:
		CellState.EMPTY:
			color_rect.color = Color.TRANSPARENT
			label.text = ""
		CellState.SHIP:
			color_rect.color = Color.TRANSPARENT
			label.text = ""
		CellState.MISS:
			color_rect.color = Color.TRANSPARENT
			label.text = "●"
			label.add_theme_color_override("font_color", Color("000000ff"))
		CellState.HIT:
			color_rect.color = Color.TRANSPARENT
			label.text = "✕"
	
	set_panel_clickable(panel, false)

func update_panel_visual_by_coords(x, y, state):
	var panel_index = y * GRID_SIZE + x
	var panels = grid_container.get_children()
	
	if panel_index < panels.size():
		var panel = panels[panel_index]
		update_panel_visual(panel, state)

func set_panel_clickable(panel, clickable):
	panel.set_meta("clickable", clickable)
	
	if clickable:
		panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		panel.modulate = Color.WHITE
	else:
		panel.mouse_default_cursor_shape = Control.CURSOR_ARROW
		panel.modulate = Color(1, 1, 1, 0.5)

func check_ship_sunk(hit_x, hit_y) -> void:
	# Знаходимо корабель за координатами
	var hit_cell := Vector2(hit_x, hit_y)
	var hit_ship = ship_objects.get(hit_cell)
	if hit_ship == null:
		# Ніякого корабля під цією клітинкою
		return
	
	# Збільшуємо лічильник попадань
	hit_ship["hits"] = int(hit_ship.get("hits", 0)) + 1
	
	# Перевіряємо чи корабель потоплений
	if int(hit_ship["hits"]) >= int(hit_ship["size"]) and not bool(hit_ship["sunk"]):
		hit_ship["sunk"] = true
		print("Корабель ", hit_ship["node"].name, " потоплений!")
		show_sunk_ship(hit_ship)
		open_cells_around_ship(hit_ship)

func show_sunk_ship(ship):
	# Тут можна додати ефекти для потопленого корабля
	# Наприклад, змінити колір, додати анімацію тощо
	ship.node.modulate = Color.RED  # Червоний колір для потопленого корабля
	print("Візуалізація потоплення корабля: ", ship.node.name)

func open_cells_around_ship(ship):
	var opened_cells = 0

	# проходимось по кожній клітинці корабля
	for cell in ship.cells:
		var x = int(cell.x)
		var y = int(cell.y)

		# перевіряємо всі 8 сусідів (включаючи діагоналі)
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var nx = x + dx
				var ny = y + dy

				# пропускаємо саму клітинку корабля
				if nx == x and ny == y:
					continue

				# перевірка меж поля
				if nx >= 0 and nx < GRID_SIZE and ny >= 0 and ny < GRID_SIZE:
					# якщо клітинка порожня → ставимо МІМО
					if game_grid[ny][nx] == CellState.EMPTY:
						mark_cell(nx, ny, CellState.MISS)
						opened_cells += 1

	print("Відкрито клітинок навколо корабля: ", opened_cells)

func all_ships_sunk() -> bool:
	for ship in ships:
		if not ship.sunk:
			return false
	return true

func get_ship_at(x, y):
	return ship_objects.get(Vector2(x, y))

func reset_game():
	ships.clear()
	ship_objects.clear()
	
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			unlock_cell(x, y)
	
	# Скидаємо стан кораблів
	for ship_node in get_tree().get_nodes_in_group("ships"):  # Додайте кораблі до групи
		ship_node.modulate = Color.WHITE

func unlock_cell(x, y):
	if x < 0 or x >= GRID_SIZE or y < 0 or y >= GRID_SIZE:
		return
		
	var panel_index = y * GRID_SIZE + x
	var panels = grid_container.get_children()
	
	if panel_index < panels.size():
		var panel = panels[panel_index]
		set_panel_clickable(panel, true)
		game_grid[y][x] = CellState.EMPTY
		update_panel_visual(panel, CellState.EMPTY)

func place_ship(ship: Node, start: Vector2i, horizontal: bool):
	ship.set_position_on_grid(start, horizontal)

	# позначаємо ці клітинки як зайняті
	for c in ship.get_cells():
		game_grid[c.y][c.x] = CellState.SHIP
