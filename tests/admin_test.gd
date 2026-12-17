extends SceneTree

var model = preload("res://src/model.gd").new()
var field = preload("res://src/field.gd").new()
var admin = preload("res://src/admin.gd").new()
var speed := 1.0
var jobs := ["a","b","c","d"]
var zones := ["A","B","C","D","E"]
var panel := "admin"
var slot := 2
var d:Dictionary
var buttons := []
var checks := 0
var failures := 0

func notice(_text): pass
func txt(_x,_y,_label,_size,_color): pass
func btn(x,y,w,h,_label,key,_active=false):
	expect(x>=0 and y>=0 and x+w<=536 and y+h<=226,"admin geometry")
	buttons.append(key)
func travel(zone,spawn=54):
	d.zone = zone
	field.setup(d,model,spawn)
func expect(ok:bool,label:String):
	checks += 1
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func _initialize():
	var original:Dictionary = model.fresh("Held",0)
	d = original.duplicate(true)
	travel(0)
	for page in range(4):
		admin.action(self,"tab"+str(page))
		buttons.clear()
		admin.draw(self)
		expect(buttons.has("leave_lab"),"exit from every tab")
		for button in buttons:
			if button.begins_with("adm:"):
				admin.action(self,button.trim_prefix("adm:"))
	admin.action(self,"items0")
	for i in 10:
		admin.action(self,"plus%d"%i)
		expect(d.plus==i,"+0 to +9")
	admin.action(self,"plus7")
	admin.action(self,"items6")
	var copy=d.duplicate(true)
	admin.action(self,"forge4")
	expect(copy==d,"missing ward, no charge")
	admin.action(self,"items3")
	admin.action(self,"forge2")
	expect(d.pity==1 and d.plus==7,"forced miss")
	admin.action(self,"forge1")
	expect(d.pity==0 and d.plus==8,"forced hit")
	admin.action(self,"snap0")
	d.bestiary[1] = -100
	admin.action(self,"snap1")
	expect(d.bestiary[1]>=0 and is_same(d,field.d),"detached snapshot")
	for i in 7:
		admin.action(self,"spawn%d"%i)
		expect(field.mobs.back().id==i,"spawn")
	expect(original.zone == 0 and original.ore == 3 and original.plus == 0,"original untouched")
	print("ADMIN checks=",checks," failures=",failures)
	quit(1 if failures else 0)
