extends Control



var cells: Array[Vector2i] = []

var is_sunk := false

const PARTS = 4
var hits = 0

func _ready():
	var buttons = find_children("*", "Button", true, false)
	for btn in buttons:
		btn.pressed.connect(_on_part_pressed.bind(btn))

func _on_part_pressed(btn: Button):
	hits += 1
	btn.disabled = true
	btn.modulate = Color.RED

	if hits >= PARTS:
		sink_ship()

func sink_ship():
	print("🚢 Корабель потоплений!")
	$Sprite2D.modulate = Color(0.3, 0.3, 0.3)

# ----------- Перетягування корабля ------------
var dragging := false
var offset := Vector2.ZERO
const CELL_SIZE = 50.1

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				# ✅ перевіряємо клік саме по спрайту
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
	"""
	Розставляє корабель у клітинках поля.
	start_cell – Vector2i(x, y), звідки починається корабель
	horizontal – true якщо горизонтально, false якщо вертикально
	"""
	cells.clear()
	for i in range(size):
		var cx = start_cell.x + (i if horizontal else 0)
		var cy = start_cell.y + (0 if horizontal else i)
		cells.append(Vector2i(cx, cy))

func check_sunk(hits: Array[Vector2i]) -> void:
	"""
	Перевіряє чи всі клітинки корабля влучені.
	hits – масив клітинок куди вже було стріляно.
	"""
	for c in cells:
		if not hits.has(c):
			return  # ще не потоплений
	is_sunk = true
	print(name, " потоплений!")

func get_cells() -> Array[Vector2i]:
	return cells
