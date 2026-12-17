extends RefCounted

# Two walkable surfaces linked by a ladder. One-way platforms catch the
# descending sweep of a jump, so crossing a surface on a slow frame is safe.
var start := 340.0
var end := 660.0
const TOP := -68.0
var ladder := 394.0
var ladders := [394]

func configure(zone:int):
	var bridge = preload("res://data/encounters.gd").BRIDGES[zone]
	start = bridge[0]
	end = start+bridge[1]
	ladders = bridge[2]
	ladder = ladders[0]

func via(x:float) -> float:
	if climbing: return ladder
	var best:float = ladders[0]
	for k in ladders:
		if absf(feet.x-k)+absf(x-k)<absf(feet.x-best)+absf(x-best): best=k
	return best
const SPEED := 126.0
const CLIMB := 81.0
const GRAVITY := 720.0
const TAKEOFF := -342.0

var feet := Vector2.ZERO
var facing := 1
var walking := false
var destination := Vector2.ZERO
var airborne := false
var climbing := false
var vy := 0.0

func on_bridge(x: float) -> bool:
	return x >= start and x <= end

func walk(to: Vector2):
	ladder = via(to.x)
	destination = Vector2(clampf(to.x, 12, 1088), TOP if on_bridge(to.x) and to.y <= -34 else 0.0)
	walking = true

func halt():
	walking = false
	if climbing:
		destination = Vector2(ladder, TOP if feet.y < TOP / 2 else 0.0)
		walking = true

func launch():
	if airborne or climbing:
		return
	vy = TAKEOFF
	airborne = true

func _horizontal(x: float, dt: float):
	if absf(x - feet.x) > .001:
		facing = signi(roundi((x - feet.x) * 1000))
	feet.x = move_toward(feet.x, x, SPEED * dt)

func advance(dt: float) -> String:
	if airborne:
		if walking:
			_horizontal(destination.x,dt)
		var prev := feet.y
		feet.y += vy * dt + .5 * GRAVITY * dt * dt
		vy += GRAVITY * dt
		var floor_y := TOP if on_bridge(feet.x) and prev <= TOP else 0.0
		if vy >= 0 and feet.y >= floor_y:
			feet.y = floor_y
			airborne = false
			vy = 0
			return "land"
		return "jump"
	if not walking:
		return "idle"
	if feet.y != destination.y:
		if feet.x != ladder:
			_horizontal(ladder,dt)
			return "run"
		feet.y = move_toward(feet.y, destination.y, CLIMB * dt)
		climbing = feet.y != destination.y
		return "climb" if climbing else "land"
	climbing = false
	_horizontal(destination.x,dt)
	walking = feet.x != destination.x
	return "run" if walking else "idle"
