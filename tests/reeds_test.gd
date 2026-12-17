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
	u.model.store.root="user://reeds-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(u.model.store.root)
	u.screen="world"
	var m=u.model
	u.d=m.fresh("Halm",1)
	var d:Dictionary=u.d
	d.level=18
	d.hp=m.stats(d).hp
	d.professions={"fishing":{"level":2}}
	u.travel(0)
	u.action("go7")
	check(d.zone==0,"no direct skip")
	u.travel(6,855)
	await walk("east",7)
	check(u.field.pos.x==100 and u.field.nav.ladders==[278,525,838],"arrival and paths")
	check(u.field.mobs.size()==6 and u.music.zone==7,"local music and enemies")
	m.rng.seed=341
	d.auto=true
	for i in 1550: u._process(.02)
	check(d.kills>0 and d.kills==d.bestiary[7]+d.bestiary[8] and not d.boss,"active combat")
	var report=m.offline(d,259200)
	check(d.bestiary[7]>0 and d.bestiary[8]>0 and d.bestiary[6]==0,"offline roster")
	check(report.contains("Schilfseide") and d.get("silk",0)>=24,"local silk")
	check(d.get("silk",0)<480,"rare protection after 72h")
	var a=m.bestiary_entry(d,7)
	var b=m.bestiary_entry(d,8)
	check(a.drops.silk+b.drops.silk==d.get("silk",0),"ledger")
	check(a.chances.silk==.001 and b.chances.silk==.003,"odds")
	d.auto=false
	for dim in [Vector2i(711,320),Vector2i(640,577),Vector2i(640,594)]:
		u.w=dim.x
		u.h=dim.y
		u.mid=int(dim.x/2)
		u.action("bestiary")
		for id in [7,8]:
			await tap("beast:"+str(id))
			check(u.bestiary_index==id,"species selected")
			await bounds(dim)
		await tap("close")
		u.action("map")
		await bounds(dim)
		await tap("go7")
		check(d.zone==7 and u.panel=="","map")
	d.professions.fishing.level=1
	check(Routes.map_allowed(d,6),"safe map return")
	await walk("west",6)
	check(u.field.pos.x==1000 and u.field.mobs.is_empty(),"return to safe bank")
	u.travel(6,855)
	await tap("heron")
	var before=d.duplicate(true)
	u.action("weave")
	check(d==before,"no weaving before quest")
	d.rei=true
	var silk:int=d.silk
	await tap("weave")
	check(d.silk==silk-24 and d.ward==1 and m.load_slot(1).ward==1,"one seal saved")
	d.silk=23
	await tap("weave")
	check(d.silk==23 and d.ward==1,"no overdraft")
	await tap("close")
	u.action("admin")
	u.action("adm:tab2")
	await tap("adm:zonePage1")
	await tap("adm:zone7")
	check(u.d.zone==7 and u.d.professions.fishing.level==2,"admin visit")
	for id in [7,8]:
		u.action("admin")
		if id==7: await tap("adm:spawnPage1")
		await tap("adm:spawn"+str(id))
		check(u.field.mobs.back().id==id,"admin spawn")
	u.action("admin")
	await tap("adm:mob6")
	check(u.panel=="heron" and u.d.silk==24,"lab weave ready")
	await tap("weave")
	check(u.d.silk==0 and u.d.ward==2 and m.load_slot(1).ward==1,"lab weave isolated")
	u.action("leave_lab")
	check(u.d.zone==6 and u.d.silk==23 and u.d.professions.fishing.level==1 and m.load_slot(2).is_empty(),"isolation")
	u.music.shutdown()
	await create_timer(.3).timeout
	u.queue_free()
	await process_frame
	print("REEDS checks=",checks," failures=",failures)
	quit(int(failures>0))
