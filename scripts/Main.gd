extends Control

## Presentation + input for the Vertical Tower & Elevator Sim.
## All gameplay rules live in TowerLogic (pure, testable).

const FLOOR_COUNT := 10
const HUD_TOP := 140.0
const BOTTOM_PAD := 60.0
const CAR_W := 120.0

var logic: TowerLogic
var reset_button: Button

func _ready() -> void:
	logic = TowerLogic.new()
	logic.reset()
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	set_process(true)

func _build_ui() -> void:
	reset_button = Button.new()
	reset_button.text = "New Game"
	reset_button.anchor_right = 1.0
	reset_button.offset_left = -170
	reset_button.offset_right = -16
	reset_button.offset_top = 16
	reset_button.offset_bottom = 80
	reset_button.pressed.connect(_on_reset)
	add_child(reset_button)

func _on_reset() -> void:
	logic.reset()
	queue_redraw()

func _process(delta: float) -> void:
	logic.update(delta)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_tap(event.position)
	elif event is InputEventScreenTouch and event.pressed:
		_tap(event.position)

func _tap(pos: Vector2) -> void:
	var floor_h := _floor_height()
	var idx := int(floor((pos.y - HUD_TOP) / floor_h))
	if idx >= 0 and idx < FLOOR_COUNT:
		logic.move_to_floor(idx)
		queue_redraw()

func _floor_height() -> float:
	return minf((size.y - HUD_TOP - BOTTOM_PAD) / float(FLOOR_COUNT), 96.0)

func _floor_y(i: int) -> float:
	return HUD_TOP + float(i) * _floor_height()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.09, 0.12))

	var w := size.x
	var cx := w * 0.5
	var floor_h := _floor_height()

	# Floor lines + labels
	for i in FLOOR_COUNT:
		var y := _floor_y(i)
		draw_line(Vector2(40, y), Vector2(w - 40, y), Color(0.24, 0.27, 0.34), 2.0)
		draw_string(ThemeDB.fallback_font, Vector2(24, y + 8), str(i + 1),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.62, 0.67, 0.78))

	# Elevator car
	var car_h: float = floor_h * 0.62
	var cy: float = _floor_y(int(round(logic.floor_pos))) - car_h * 0.5
	draw_rect(Rect2(cx - CAR_W * 0.5, cy, CAR_W, car_h), Color(0.95, 0.75, 0.25))
	draw_rect(Rect2(cx - CAR_W * 0.5, cy, CAR_W, car_h), Color(1, 1, 1, 0.35), false, 2.0)

	# People waiting at their floor
	for p in logic.people:
		if not p.in_car:
			var y := _floor_y(int(p.from))
			draw_circle(Vector2(w - 96, y), 9, _person_color(p))

	# People inside the car
	var slot := 0
	for p in logic.people:
		if p.in_car:
			var off := float(slot % 3) * 22.0 - 22.0
			draw_circle(Vector2(cx - 34 + off, cy + car_h * 0.32), 7, Color(1, 1, 1))
			slot += 1

	# HUD
	var status := "Rush hour"
	var status_color := Color(0.6, 0.9, 0.65)
	if logic.game_over:
		status = "You win!" if logic.won else "Time's up"
		status_color = Color(1.0, 0.82, 0.35)

	draw_string(ThemeDB.fallback_font, Vector2(24, 44),
		"Delivered %d / %d" % [logic.delivered, logic.win_target],
		HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(0.92, 0.94, 1))
	draw_string(ThemeDB.fallback_font, Vector2(24, 82),
		"Waiting %d   Time %.0fs" % [logic.waiting_count(), logic.time_left],
		HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.7, 0.75, 0.88))
	draw_string(ThemeDB.fallback_font, Vector2(24, 116), status,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 26, status_color)

func _person_color(p: Dictionary) -> Color:
	var hue := fmod(float(p.id) * 0.61803398875, 1.0)
	return Color.from_hsv(hue, 0.55, 1.0)