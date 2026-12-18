extends SceneTree
const Gear=preload("res://src/equipment.gd")
const Routes=preload("res://src/routes.gd")
var u
var checks:=0
var failures:=0
func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)
func _initialize():
	call_deferred("run")
func redraw():
	u.queue_redraw()
	await process_frame
	await process_frame
func tap(key:String):
	await redraw()
	for b in u.buttons:
		if b[1]==key:
			var e=InputEventMouseButton.new()
			e.position=b[0].get_center()
			e.button_index=MOUSE_BUTTON_LEFT
			e.pressed=true
			u._unhandled_input(e)
			return
	check(false,"button missing "+key)
func bounds(dim:Vector2i):
	await redraw()
	for i in u.buttons.size():
		var rect:Rect2=u.buttons[i][0]
		check(Rect2(Vector2.ZERO,dim).encloses(rect),"bounds "+u.buttons[i][1])
		for j in i: check(not rect.intersects(u.buttons[j][0]),"overlap "+u.buttons[i][1])

func has_button(cmd:String)->bool:
	return u.buttons.any(func(b): return b[1]==cmd)

class SampleMap:
	var haze:=Color.WHITE
	var buttons:=[]
	func btn(x,y,w,h,label,cmd,_active=false):
		buttons.append([Rect2(x,y,w,h),cmd,label])
	func center(_x,_y,_label,_size,_color,_limit): pass

const Tabs=preload("res://src/bestiary_tabs.gd")
func run():
	var mock=SampleMap.new()
	var counts=[]
	for i in 32: counts.append(i%2)
	var cursor=0
	var seen=[]
	for page in Tabs.pages(32):
		mock.buttons.clear()
		Tabs.draw(mock,counts,cursor,32)
		for i in mock.buttons.size():
			var b=mock.buttons[i]
			check(Rect2(0,0,536,226).encloses(b[0]),"inside")
			for j in i: check(not b[0].intersects(mock.buttons[j][0]),"separate")
			var code=b[1].substr(6)
			if not code.is_valid_int(): continue
			var id=Tabs.select(cursor,code,32)
			check(b[2]==("?" if counts[id]==0 else str(id+1)),"no unknown label leak")
			seen.append(id)
		cursor=Tabs.select(cursor,"next",32)
	check(seen==range(32) and cursor==0,"all entries and wrap")
	check(Tabs.select(0,"previous",32)==28,"last page")
	for invalid in ["-1","1x","99","01",""]:
		check(Tabs.select(6,invalid,32)==6,"reject invalid")
	u=preload("res://main.tscn").instantiate()
	root.add_child(u)
	u.set_process(false)
	u.slot=1
	u.model.store.root="user://atlas-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(u.model.store.root)
	u.screen="world"
	u.d=u.model.fresh("Archiv",0)
	u.d.bestiary[6]=77
	u.travel(3)
	check(u.persist(),"legacy ledger")
	var original=u.d.duplicate(true)
	for size in [Vector2i(711,320),Vector2i(640,577),Vector2i(640,594)]:
		u.w=size.x
		u.h=size.y
		u.mid=int(size.x/2)
		u.action("bestiary")
		await bounds(size)
		check(u.bestiary_index==6,"Ko local")
		await tap("beast:next")
		await bounds(size)
		check(has_button("beast:8") and not has_button("beast:6"),"new page")
		await tap("beast:8")
		check(u.bestiary_index==8,"last species")
		await tap("beast:previous")
		await tap("beast:6")
		check(u.model.bestiary_entry(u.d,6).research==3 and u.d==original,"unchanged research")
		await tap("close")
	u.slot=2
	u.d=u.model.fresh("Leer",1)
	u.travel(3)
	u.action("bestiary")
	check(u.bestiary_index==0 and u.model.bestiary_entry(u.d,6).research==0,"fresh slot")
	check(u.model.load_slot(1).bestiary[6]==77 and u.model.load_slot(2).is_empty(),"no writes")
	u.music.shutdown()
	await create_timer(.3).timeout
	u.queue_free()
	await process_frame
	print("ATLAS checks=",checks," failures=",failures)
	quit(int(failures>0))
