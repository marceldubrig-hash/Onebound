extends SceneTree
# Exercise CanvasItem API during an actual draw callback; no screenshots here.
class Probe extends Node2D:
	var model = preload("res://src/model.gd").new()
	var field = preload("res://src/field.gd").new()
	func _draw():
		for job in 4:
			var d: Dictionary = model.fresh("Probe",job)
			d.zone = 3
			field.setup(d,model,929)
			field.tap(Vector2(955,-24))
			field.special()
			field.tick(.17)
			field.draw_vfx(self,Vector2(-800,130))
			field.tick(.12)
			field.draw_vfx(self,Vector2(-800,130))
			field.tick(.44)
			field.draw_vfx(self,Vector2(-800,130))
		print("Draw callbacks completed: 12")
		get_tree().quit()

func _initialize():
	root.add_child(Probe.new())
