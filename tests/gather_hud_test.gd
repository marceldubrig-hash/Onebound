extends SceneTree
# Position tests run in Godot logical units, not a physical Fold7 screenshot.
const HUD = preload("res://src/ui.gd")
var checks: int = 0
var failures: int = 0

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL: ",label)

func _initialize() -> void:
	var ui = HUD.new()
	for dim: Vector2i in [Vector2i(640,320),Vector2i(640,577),Vector2i(747,320),Vector2i(960,720)]:
		ui.w=dim.x
		ui.h=dim.y
		var feet := Vector2(float(dim.x)*.42,dim.y-78)
		var hit: Rect2 = ui.gather_timing_hit(feet)
		expect(is_equal_approx(hit.get_center().x,roundf(feet.x)), "centered over projected player")
		expect(hit.end.y<=feet.y-44.0, "bar and touch zone clear of head")
		expect(hit.size==Vector2(128,48), "consistent touch size")
		var moved: Rect2 = ui.gather_timing_hit(feet+Vector2(29,0))
		expect(is_equal_approx(moved.position.x-hit.position.x,29.0),"follows movement/camera projection")
		for x: float in [0.0, float(dim.x)-1]:
			var edge: Rect2=ui.gather_timing_hit(Vector2(x,feet.y))
			expect(Rect2(8,0,dim.x-16,dim.y).encloses(edge),"inside safe horizontal margins")
	ui.edit.free()
	ui.free()
	print("GATHER HUD ",checks," checks, failures ",failures)
	quit(0 if failures==0 else 1)
