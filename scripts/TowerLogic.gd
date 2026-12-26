class_name TowerLogic
extends RefCounted

## Pure game logic for the Vertical Tower & Elevator Sim.
## No rendering, no input, no nodes — fully headless-testable.

const FLOOR_COUNT := 10
const CAPACITY := 4
const SPEED := 2.2            # floors per second
const WIN_TARGET := 12        # deliveries needed to win
const START_TIME := 60.0      # seconds per round

var floor_count: int = FLOOR_COUNT
var capacity: int = CAPACITY
var win_target: int = WIN_TARGET

var floor_pos: float = 0.0     # continuous floor position (floors are 0-indexed)
var target_floor: int = 0
var moving: bool = false

## Each person: {"id": int, "from": int, "to": int, "in_car": bool}
var people: Array = []
var next_id: int = 1

var elapsed: float = 0.0
var time_left: float = START_TIME
var delivered: int = 0
var game_over: bool = false
var won: bool = false

var spawn_timer: float = 0.0
var rng := RandomNumberGenerator.new()

func _init() -> void:
	rng.randomize()

func seed(s: int) -> void:
	rng.seed = s

func reset() -> void:
	floor_pos = 0.0
	target_floor = 0
	moving = false
	people.clear()
	next_id = 1
	elapsed = 0.0
	time_left = START_TIME
	delivered = 0
	game_over = false
	won = false
	spawn_timer = 0.0

func move_to_floor(f: int) -> void:
	if game_over:
		return
	f = clampi(f, 0, floor_count - 1)
	target_floor = f
	moving = absf(floor_pos - float(f)) > 0.001

func waiting_count() -> int:
	var n := 0
	for p in people:
		if not p.in_car:
			n += 1
	return n

func in_car_count() -> int:
	var n := 0
	for p in people:
		if p.in_car:
			n += 1
	return n

func update(delta: float) -> void:
	if game_over:
		return

	elapsed += delta
	time_left -= delta
	if time_left <= 0.0:
		time_left = 0.0
		game_over = true
		won = false
		return

	if moving:
		var step := SPEED * delta
		var diff := float(target_floor) - floor_pos
		if absf(diff) <= step:
			floor_pos = float(target_floor)
			moving = false
		else:
			floor_pos += sign(diff) * step

	_at_floor()

	spawn_timer -= delta
	if spawn_timer <= 0.0:
		_spawn()
		var t := clampf(elapsed / 60.0, 0.0, 1.0)
		spawn_timer = lerpf(0.9, 0.45, t)

	if delivered >= win_target:
		game_over = true
		won = true

func _at_floor() -> void:
	var here := int(round(floor_pos))

	# Alight everyone whose destination is this floor.
	for p in people:
		if p.in_car and p.to == here:
			p.in_car = false
			delivered += 1

	# Board everyone waiting here, up to capacity.
	for p in people:
		if not p.in_car and p.from == here:
			if in_car_count() < capacity:
				p.in_car = true

func _spawn() -> void:
	var from := rng.randi_range(0, floor_count - 1)
	var to := rng.randi_range(0, floor_count - 1)
	if to == from:
		to = (to + 1) % floor_count
	people.append({"id": next_id, "from": from, "to": to, "in_car": false})
	next_id += 1

## Test helpers (not part of the runtime API)
func _test_add_person(from: int, to: int) -> void:
	people.append({"id": next_id, "from": from, "to": to, "in_car": false})
	next_id += 1