extends Control

const GRID_SIZE = 10
enum CellState { EMPTY, SHIP, MISS, HIT }

var game_grid = []
var grid_container
var ships = []
var ship_objects = {}

@export var ship_size := 2  # Змінено з 3 на 2

var cells: Array[Vector2i] = []
var is_sunk := false

const PARTS = 2  # Змінено з 3 на 2
var hits = 0

func _ready():
	initialize_grid()
	set_ship_cells()
	place_ship_on_grid() 
	
	var buttons = find_children("*", "Button", true, false)
	for i in range(buttons.size()):
		var btn = buttons[i]
		var x = i % GRID_SIZE
		var y = i / GRID_SIZE
		setup_battle_button(btn, x, y)
		btn.add_theme_color_override("font_color", Color.BLACK)
		
	print("🔧 Корабель розміщено на клітинках: ", cells)

func set_ship_cells():
	cells.clear()
	# Розміщуємо корабель розміром 2 по горизонталі
	for i in range(PARTS):  # Тепер 2 клітинки
		cells.append(Vector2i(i, 0))  # Клітинки (0,0), (1,0)

func place_ship_on_grid():
	# Позначаємо клітинки корабля як SHIP в game_grid
	for cell in cells:
		var x = cell.x
		var y = cell.y
		if x >= 0 and x < GRID_SIZE and y >= 0 and y < GRID_SIZE:
			game_grid[y][x] = CellState.SHIP
			print("✅ Корабель на клітинці: ", x, ", ", y)

func setup_battle_button(button: Button, x: int, y: int):
	# Зберігаємо координати
	button.set_meta("grid_x", x)
	button.set_meta("grid_y", y)
	
	# Налаштовуємо вигляд
	button.text = ""  # Спочатку пуста
	button.add_theme_font_size_override("font_size", 20)
	
	# Підключаємо сигнал
	button.pressed.connect(_on_battle_button_pressed.bind(button))

func update_button_visual(button: Button, state):
	# Спочатку скидаємо всі кольори
	button.self_modulate = Color.WHITE
	
	match state:
		CellState.EMPTY:
			button.text = ""
			button.disabled = false
		CellState.SHIP:
			button.text = ""
			button.disabled = false
		CellState.MISS:
			button.text = "●"
			button.add_theme_color_override("font_color", Color.BLUE)
			button.disabled = true
		CellState.HIT:
			button.text = "✘"
			button.add_theme_color_override("font_color", Color.BLACK)
			button.disabled = true
			
func _on_battle_button_pressed(button: Button):
	var x = button.get_meta("grid_x")
	var y = button.get_meta("grid_y")
	
	print("🎯 Клік по кнопці: ", x, ", ", y)
	print("📊 Стан клітинки: ", game_grid[y][x])
	
	# Перевіряємо чи це клітинка корабля
	var is_ship_cell = false
	for cell in cells:
		if cell.x == x and cell.y == y:
			is_ship_cell = true
			break
	
	print("🚢 Це клітинка корабля: ", is_ship_cell)
	
	# Визначаємо стан клітинки
	var current_state = game_grid[y][x]
	var next_state = CellState.EMPTY
	
	match current_state:
		CellState.EMPTY:
			next_state = CellState.MISS
		CellState.SHIP:
			next_state = CellState.HIT
		CellState.HIT, CellState.MISS:
			return  # Вже натискали
	
	# Оновлюємо гру
	mark_cell(x, y, next_state, button)
	
	# Якщо потрапили в корабель
	if next_state == CellState.HIT:
		hits += 1
		print("💥 Попадання! hits: ", hits, "/", PARTS)
		
		# Перевіряємо чи корабель потоплений (тепер потрібно 2 попадання)
		if hits >= PARTS and not is_sunk:
			sink_ship()
			
func mark_cell(x, y, state: CellState, button = null):
	if x < 0 or x >= GRID_SIZE or y < 0 or y >= GRID_SIZE:
		return
		
	game_grid[y][x] = state
	
	if button:
		update_button_visual(button, state)
	else:
		update_button_visual_by_coords(x, y, state)

func update_button_visual_by_coords(x, y, state):
	var button_index = y * GRID_SIZE + x
	var buttons = find_children("*", "Button", true, false)
	
	if button_index < buttons.size():
		var button = buttons[button_index]
		update_button_visual(button, state)

func sink_ship():
	is_sunk = true
	print("🚢 Корабель потоплений! hits: ", hits)
	$Sprite2D.modulate = Color.WHITE
	enlarge_sprite()

func initialize_grid():
	game_grid = []
	for y in range(GRID_SIZE):
		var row = []
		for x in range(GRID_SIZE):
			row.append(CellState.EMPTY)
		game_grid.append(row)
	print("✅ Поле ініціалізовано")

func enlarge_sprite():
	print("🔧 Викликано enlarge_sprite, is_sunk = ", is_sunk)
	
	if is_sunk:
		print("🔧 Завантажуємо текстуру...")
		var new_texture = load("res://accets/2_corabel_potonuv.jpg")  # Зміни на текстуру для 2-секційного корабля
		if new_texture:
			$Sprite2D.texture = new_texture
			print("✅ Текстуру завантажено успішно!")
		else:
			print("❌ Не вдалося завантажити текстуру!")
		
		# Виправлено: збільшуємо Sprite2D замість Panel
		$Panel.scale = Vector2(2, 3)
		print("📏 Корабель змінив вигляд після потоплення!")

# ----------- Перетягування корабля ------------
var dragging := false
var offset := Vector2.ZERO
const CELL_SIZE = 50.1

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				if $Sprite2D.get_rect().has_point($Sprite2D.to_local(event.position)):
					dragging = true
					offset = position - event.position
			else:
				if dragging:
					dragging = false
					snap_to_grid()
	elif event is InputEventMouseMotion and dragging:
		position = event.position + offset

func snap_to_grid():
	var grid_x = round(position.x / CELL_SIZE) * CELL_SIZE
	var grid_y = round(position.y / CELL_SIZE) * CELL_SIZE
	position = Vector2(grid_x, grid_y)

func set_position_on_grid(start_cell: Vector2i, horizontal: bool) -> void:
	cells.clear()
	for i in range(ship_size):  # Використовуємо ship_size (2)
		var cx = start_cell.x + (i if horizontal else 0)
		var cy = start_cell.y + (0 if horizontal else i)
		cells.append(Vector2i(cx, cy))

func get_cells() -> Array[Vector2i]:
	return cells
