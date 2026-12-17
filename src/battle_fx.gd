extends RefCounted

# Pixel strips instead of antialiased vector primitives. Time comes from
# the simulation, so pausing or changing test speed keeps effects in sync.
const CORE := Color("#fff9d8")
const INK := Color("#232039")
const VERMILION := Color("#ff5047")

static func _px(c: CanvasItem, p: Vector2, width: int, height: int, tint: Color):
	c.draw_rect(Rect2(p.round(),Vector2(width,height)),tint)

static func _spark(c: CanvasItem, p: Vector2, tint: Color):
	_px(c,p-Vector2(2,0),5,1,tint)
	_px(c,p-Vector2(0,2),1,5,tint)
	_px(c,p,1,1,CORE)

static func warning(c: CanvasItem, feet: Vector2, time: float, radius: int):
	var pulse := .5 + .5 * sin(time*31)
	var edge := roundi(radius * time)
	var tint := VERMILION.lerp(CORE, .35 * pulse)
	_px(c,feet-Vector2(radius,5),radius*2,5, Color(VERMILION,.35+.19*pulse))
	_px(c,feet-Vector2(radius,2),radius*2,2,tint)
	for side in [-1,1]:
		_px(c,feet+Vector2(radius*side,-12),2,12,tint)
		_px(c,feet+Vector2(edge*side,-6),2,6,CORE)
		for j in 3:
			_px(c,feet+Vector2((radius-j*3)*side,-12+j),2,2,CORE)
	_px(c,feet-Vector2(4,82),9,15,INK)
	_px(c,feet-Vector2(1,80),3,6,tint)
	_px(c,feet-Vector2(1,72),3,3,CORE)

static func shot(c: CanvasItem, start: Vector2, end: Vector2, job: int, t: float, tint: Color, special: bool):
	if job == 0:
		return
	var direction := 1 if end.x > start.x else -1
	var lead := start.lerp(end,t)
	for k in 6:
		var fade := Color(tint,1 - .14*k)
		var point := start.lerp(end,maxf(0,t-.039*k))
		match job:
			1:
				_px(c,point-Vector2(2,1),5,2,fade)
				if special:
					_px(c,point+Vector2(0,4),3,1,fade)
					_px(c,point-Vector2(0,5),3,1,fade)
			2:
				var spread := 3 + (3 if special else 0)
				_px(c,point-Vector2(1,spread),2,2,fade)
				_px(c,point+Vector2(-1,spread),2,2,fade)
			3:
				_px(c,point+Vector2(0,4*sin(k+t*8)),3,3,fade)
				_px(c,point-Vector2(0,4*sin(k+t*8)),3,3,fade)
	match job:
		1:
			_px(c,lead-Vector2(10 if direction == 1 else 0,0),10,1,CORE)
			_px(c,lead-Vector2(1,1),3,3,CORE)
		2:
			for k in range(-4,5):
				_px(c,lead+Vector2(-abs(k)*direction,k),3,1,tint)
				_px(c,lead+Vector2(-abs(k)*direction,k),1,1,CORE)
		3:
			_px(c,lead-Vector2(4,3),9,7,tint)
			_px(c,lead-Vector2(3,4),7,9,tint)
			_px(c,lead-Vector2(2,2),5,5,CORE)

static func hit(c: CanvasItem, point: Vector2, remaining: float, tint: Color):
	var t := clampf(1-remaining/.16,0,1)
	for i in 7:
		var ray := Vector2.RIGHT.rotated(.23 + TAU*i/7)
		var leading := point + ray*(4+22*t)
		if i % 2:
			_spark(c,leading,tint)
		else:
			_px(c,leading,2,2,CORE)
			_px(c,leading-ray*3,2,2,tint)
