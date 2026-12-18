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
	func center(_x,_y,_label,_size,_color): pass

func run():
	u=preload("res://main.tscn").instantiate()
	root.add_child(u)
	u.set_process(false)
	u.slot=1
	u.model.store.root="user://travel-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(u.model.store.root)
	u.screen="world"
	var m=u.model
	u.d=m.fresh("Reise",0)
	var d:Dictionary=u.d
	d.visited=(1<<Routes.NAMES.size())-1
	u.travel(0)
	check(u.persist(),"save travel")
	var v=u.village
	for dim in [Vector2i(711,320),Vector2i(640,577),Vector2i(640,594)]:
		u.w=dim.x
		u.h=dim.y
		u.mid=int(dim.x/2)
		v.weather=2
		await tap("map")
		await bounds(dim)
		check(has_button("live:ferry") and has_button("go5") and has_button("go6"),"first routes")
		var rev=d.revision
		await tap("live:previous")
		await bounds(dim)
		var pages=v.page_count(v.route_links(d))
		check(v.route_page==pages-1 and has_button("go"+str(Routes.NAMES.size()-1)) and not has_button("go5"),"wrap to last page")
		for page in range(pages-2,1,-1):
			await tap("live:previous")
			await bounds(dim)
			check(v.route_page==page,"intermediate page")
			if page==2: check(has_button("go10"),"third page")
		await tap("live:previous")
		await bounds(dim)
		check(has_button("go7") and has_button("go8") and not has_button("go5"),"wrap back")
		await tap("go8")
		check(d.zone==0 and u.panel=="map" and u.flash.contains("Bergbau"),"skill hint")
		for page in range(1,pages): await tap("live:next")
		check(v.route_page==0 and rev==d.revision and m.load_slot(1).revision==rev,"no save on browse")
		await tap("close")
	d.professions={"mining":{"level":8}}
	await tap("map")
	await tap("live:next")
	await tap("go8")
	check(d.zone==8 and m.load_slot(1).zone==8,"travel vault")
	await tap("map")
	await redraw()
	check(v.route_page==1 and has_button("go8") and not has_button("live:ferry"),"focus current, underground")
	await tap("close")
	u.slot=2
	u.d=m.fresh("Neu",2)
	u.travel(0)
	await tap("map")
	await redraw()
	check(v.route_page==0 and not has_button("go8") and not has_button("live:next") and v.route_links(u.d).is_empty(),"clean slot")
	check(m.load_slot(1).zone==8 and m.load_slot(2).is_empty(),"independent")
	var sample=SampleMap.new()
	var links=[]
	for i in 32: links.append(["Nebenweg "+str(i),"go"+str(i)])
	var found=[]
	for page in v.page_count(links):
		v.route_page=page
		sample.buttons.clear()
		v.draw_routes(sample,links,0)
		for i in sample.buttons.size():
			var button=sample.buttons[i]
			check(Rect2(0,0,536,226).encloses(button[0]),"sample bounds")
			for j in i: check(not button[0].intersects(sample.buttons[j][0]),"sample overlap")
			if button[1].begins_with("go"):
				check(button[0].size.x>=136 and button[0].size.y>=43,"sample size")
				found.append(button[1].substr(2).to_int())
	check(found==range(32),"32 targets exactly once")
	u.music.shutdown()
	await create_timer(.3).timeout
	u.queue_free()
	await process_frame
	print("TRAVEL checks=",checks," failures=",failures)
	quit(int(failures>0))
