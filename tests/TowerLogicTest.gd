extends SceneTree

## Headless smoke test for TowerLogic. Run:
##   godot --headless --path <project> --script res://tests/TowerLogicTest.gd
## Exits 0 when all assertions pass, 1 otherwise.

var failures: int = 0
var passes: int = 0

func _init() -> void:
	_test_move_to_floor()
	_test_car_arrives_and_drops()
	_test_capacity_limit()
	_test_win_condition()
	_test_time_limit()
	_test_spawn_is_valid()

	if failures == 0:
		print("PASS: %d assertions" % passes)
	else:
		print("FAIL: %d of %d assertions failed" % [failures, passes + failures])
	quit(1 if failures > 0 else 0)

func _check(name: String, cond: bool) -> void:
	if cond:
		passes += 1
	else:
		failures += 1
		print("  FAIL: %s" % name)

func _fresh() -> TowerLogic:
	var l := TowerLogic.new()
	l.seed(12345)
	l.reset()
	l.spawn_timer = 100000.0
	return l

func _advance(l: TowerLogic, seconds: float) -> void:
	# Prevent background spawns so assertions are deterministic.
	l.spawn_timer = 100000.0
	var steps := maxi(1, int(seconds / 0.05))
	var dt := seconds / float(steps)
	for i in steps:
		l.update(dt)

func _test_move_to_floor() -> void:
	var l := _fresh()
	l.move_to_floor(3)
	l.move_to_floor(3)
	_check("target_floor set to 3", l.target_floor == 3)
	_check("moving is true after move", l.moving)

func _test_car_arrives_and_drops() -> void:
	var l := _fresh()
	l._test_add_person(0, 3)
	l._test_add_person(0, 3)
	l.move_to_floor(0)
	_check("waiting before boarding is 2", l.waiting_count() == 2)
	_check("in car before boarding is 0", l.in_car_count() == 0)

	# Board at floor 0.
	_advance(l, 0.5)
	_check("car boards at floor 0", l.in_car_count() == 2)
	_check("nobody waiting at floor 0 after boarding", l.waiting_count() == 0)

	# Drive to floor 3 (3 floors at 2.2/s ~= 1.36s), give slack.
	l.move_to_floor(3)
	_advance(l, 2.5)

	_check("car arrived at floor 3", absf(l.floor_pos - 3.0) < 0.001)
	_check("both people delivered", l.delivered == 2)

func _test_capacity_limit() -> void:
	var l := _fresh()
	l.capacity = 2
	for i in 3:
		l._test_add_person(0, 9)
	l.move_to_floor(0)
	_advance(l, 0.5)
	_check("car boards at most capacity (2)", l.in_car_count() == 2)
	_check("one person still waiting", l.waiting_count() == 1)

func _test_win_condition() -> void:
	var l := _fresh()
	l.win_target = 2
	l._test_add_person(0, 1)
	l._test_add_person(1, 0)
	# Deliver both: go to 1, then 0.
	l.move_to_floor(1)
	_advance(l, 2.0)
	l.move_to_floor(0)
	_advance(l, 2.0)
	_check("win after reaching target deliveries", l.won == true)
	_check("game stops once won", l.game_over == true)

func _test_time_limit() -> void:
	var l := _fresh()
	l.time_left = 1.0
	_advance(l, 1.5)
	_check("game over when time expires", l.game_over == true)
	_check("not won when out of time", l.won == false)

func _test_spawn_is_valid() -> void:
	var l := _fresh()
	l.spawn_timer = 0.0
	l.win_target = 1000
	l.time_left = 1000.0
	l.update(0.0)
	_advance(l, 12.0)
	_check("at least one person spawned", l.people.size() > 0)
	var valid := true
	for p in l.people:
		if p.from == p.to:
			valid = false
		if p.from < 0 or p.from >= TowerLogic.FLOOR_COUNT:
			valid = false
		if p.to < 0 or p.to >= TowerLogic.FLOOR_COUNT:
			valid = false
	_check("all spawned people have valid floors and distinct from/to", valid)