extends Control

const PARTS := 4
const CELL_SIZE := Vector2(50, 51) # розмір однієї клітинки (у тебе 50x51)

var hits := 0

var dragging := false
var drag_offset := Vector2.ZERO

func _ready():
	# Щоб Control приймав GUI-події
	mouse_filter = MOUSE_FILTER_STOP

	# Підключаємо кнопки всередині корабля для логіки попадання
	for btn in find_children("*", "Button", true, false):
		btn.pressed.connect(_on_part_pressed.bind(btn))

func _on_part_pressed(btn: Button) -> void:
	hits += 1
	btn.disabled = true
	btn.modulate = Color.RED
	if hits >= PARTS:
		_sink_ship()

func _sink_ship() -> void:
	print("🚢 Корабель потоплений!")
	if has_node("Sprite2D"):
		$Sprite2D.modulate = Color(0.3, 0.3, 0.3)


# ---- Drag & drop через GUI-події ----
func _gui_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				# Починаємо перетягування (event.position — у локальних координатах контролу)
				dragging = true
				drag_offset = event.position
				get_tree().set_input_as_handled()
			else:
				# Відпустили — припиняємо і прив'язуємо до сітки
				if dragging:
					dragging = false
					_snap_to_grid()
	elif event is InputEventMouseMotion and dragging:
		# Рухаємося відносно батьківського Control (де лежить поле)
		var parent = get_parent()
		if parent:
			var parent_mouse = parent.get_local_mouse_position()
			position = parent_mouse - drag_offset


func _snap_to_grid():
	# Обчислюємо індекси клітинки (колонка, рядок)
	var col := int(round(position.x / CELL_SIZE.x))
	var row := int(round(position.y / CELL_SIZE.y))

	# Обмеження в межах поля (параметризуй FIELD_SIZE/GRID_SIZE у менеджері поля)
	col = clamp(col, 0, 10 - PARTS) # якщо корабель горизонтальний і займає PARTS клітин
	row = clamp(row, 0, 10 - 1)

	# Ставимо точно в верхній-лівий кут клітинки
	position = Vector2(col * CELL_SIZE.x, row * CELL_SIZE.y)
