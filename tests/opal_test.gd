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

func walk(key:String,dest:int):
	await tap(key)
	for i in 550:
		u._process(.02)
		if u.d.zone==dest: break
	check(u.d.zone==dest and u.model.load_slot(1).zone==dest,"walk "+key+" to "+str(dest))

func run():
	u=preload("res://main.tscn").instantiate()
	root.add_child(u)
	u.set_process(false)
	u.slot=1
	u.model.store.root="user://opal-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(u.model.store.root)
	u.screen="world"
	var m=u.model
	u.d=m.fresh("Opal",1)
	var d:Dictionary=u.d
	d.professions={"mining":{"level":11,"tool":{"tier":2,"plus":2},"talents":{"yield":0}}}
	u.travel(8,135)
	u.action("go13")
	check(d.zone==8,"map blocks entry")
	await tap("west")
	for i in 100: u._process(.02)
	check(d.zone==8 and u.field.pos.x>34,"closed gate pushes back")
	d.professions.mining.level=12
	d.professions.mining.tool.plus=1
	await walk("west",13)
	check(u.field.pos.x==1000 and u.field.nav.ladders==[212,442,684,908],"opal layout")
	check(u.music.zone==13 and u.field.mobs.is_empty(),"peaceful and separate score")
	await tap("vein9")
	check(u.vein==-1 and u.gathering.job=="","weak pick")
	for level in [11,12]:
		for power in [7,8,10,11]:
			for id in [6,8,9]:
				var copy=d.duplicate(true)
				copy.professions.mining.level=level
				copy.professions.mining.tool.plus=power-3
				copy.order={"job":"mining","node":str(id)}
				var live=copy.duplicate(true)
				m.offline(copy,120)
				if level<12 or id==6 or power<(8 if id==8 else 11):
					check(copy==live,"no XP or material "+str([level,power,id]))
					continue
				var work=preload("res://src/professions.gd").new()
				work.start(live,"mining",str(id))
				for i in floori(102.0/work.duration):
					var result=work.advance(live,work.duration)
					Routes.regional_ore(live,result.amount,id)
				check(copy==live and copy.opal>0,"offline vs active "+str([level,power,id]))
	d.professions.mining.tool.plus=5
	u.travel(13,284)
	await tap("vein8")
	for i in 400: u._process(.02)
	check(d.get("opal",0)>=4 and not d.has("tin"),"live opal")
	check(u.persist() and m.load_slot(1).order.node=="8","saved order")
	u.stop_gather()
	var n=d.opal
	check(Gear.move_stack(d,"opal",false) and d.vault.opal==n,"deposit")
	check(Gear.move_stack(d,"opal",true) and d.opal==n,"withdraw")
	d.bronze=3
	u.travel(13,852)
	await tap("vein9")
	for i in 95: u._process(.02)
	check(d.opal==n+2 and (d.seams&768)==768,"rich seam")
	d.professions.mining.tool.plus=4
	for i in 100: u._process(.02)
	check(d.opal==n+2 and u.gathering.job=="","cancel after pick change")
	d.professions.mining.level=1
	await walk("east",8)
	u.action("go13")
	check(d.zone==8,"visited lock")
	for dim in [Vector2i(711,320),Vector2i(640,577),Vector2i(640,594)]:
		u.w=dim.x
		u.h=dim.y
		u.mid=int(dim.x/2)
		u.action("admin")
		await tap("adm:tab2")
		await tap("adm:zonePage2")
		await bounds(dim)
		await tap("adm:zone13")
		check(u.d.zone==13 and Routes.barrier(u.d,9)=="","lab ready")
		await tap("bag")
		await tap("bag:tab3")
		await tap("bag:select:opal")
		await bounds(dim)
		var wards=u.d.get("ward",0)
		u.d.runes=0
		await tap("bag:equip")
		check(u.d.opal==120 and u.d.get("ward",0)==wards,"no rune")
		u.d.runes=1
		await tap("bag:equip")
		check(u.d.opal==0 and u.d.runes==0 and u.d.ward==wards+1,"craft")
		await tap("close")
		u.action("leave_lab")
		check(u.d.zone==8 and u.d.opal==n+2 and m.load_slot(1).opal==n+2 and m.load_slot(2).is_empty(),"lab isolated")
	u.music.shutdown()
	await create_timer(.3).timeout
	u.queue_free()
	await process_frame
	print("OPAL checks=",checks," failures=",failures)
	quit(int(failures>0))
