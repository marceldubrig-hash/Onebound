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
	u.model.store.root="user://echoash-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(u.model.store.root)
	u.screen="world"
	var m=u.model
	for mob in m.B.MOBS: check(mob.armor in range(Gear.SETS.size()),"valid drop family "+mob.name)
	u.d=m.fresh("Chor",1)
	var d:Dictionary=u.d
	u.travel(0)
	u.action("go14")
	check(d.zone==0,"no hidden skip")
	for dim in [Vector2i(711,320),Vector2i(640,577),Vector2i(640,594)]:
		u.w=dim.x
		u.h=dim.y
		u.mid=int(dim.x/2)
		await tap("admin")
		await tap("adm:tab2")
		await bounds(dim)
		await tap("adm:zonePage2")
		await tap("adm:zone14")
		check(u.lab and u.d.zone==14 and u.d.auto and u.d.level==26 and u.panel=="","quick start")
		await tap("bag")
		await tap("bag:tab3")
		await tap("bag:select:echoash")
		await tap("bag:equip")
		check(u.d.echoash==0 and u.d.opal==0 and u.d.runes==1,"press rune")
		await tap("close")
		for i in 1200: u._process(.02)
		check(u.d.kills>0 and not u.d.boss,"auto live")
		await tap("admin")
		await tap("leave_lab")
		check(u.d.zone==0 and u.d.level==1 and u.d.books==0 and u.d.kills==0 and not m.load_slot(1).has("echoash"),"lab isolated")
	d.professions={"mining":{"level":12}}
	d.level=32
	d.hp=m.stats(d).hp
	u.travel(13,133)
	u._process(.01)
	await redraw()
	check(u.bg._portals()==[36,1064],"both mine exits visible")
	await walk("west",14)
	check(u.field.pos.x==1000 and u.field.nav.ladders==[172,406,552,832],"echoash approach")
	check(u.field.mobs.size()==6 and u.music.zone==14,"music spawn")
	check(Routes.underground(14) and Routes.nodes(14).is_empty(),"underground combat")
	u.action("dig")
	await redraw()
	var controls=[]
	for b in u.buttons: controls.append(b[1])
	check("auto" in controls and not "dig" in controls and "heal" in controls,"combat controls")
	check(u.bg._portals()==[1064],"east gate only")
	m.rng.seed=451
	d.auto=true
	for i in 1800: u._process(.02)
	check(d.kills>0 and d.kills==d.bestiary[13]+d.bestiary[14],"field names")
	var report=m.offline(d,1200)
	check(d.bestiary[13]>0 and d.bestiary[14]>0 and d.bestiary[6]==0,"no boss")
	check(report.contains("Echoasche") and d.get("echoash",0)>=12,"ash offline")
	var a=m.bestiary_entry(d,13)
	var b=m.bestiary_entry(d,14)
	check(a.drops.echoash+b.drops.echoash==d.get("echoash",0) and not d.has("silk"),"regional ledger")
	d.auto=false
	u.action("bestiary")
	for id in [13,14]:
		if id==14: await tap("beast:next")
		await tap("beast:"+str(id))
		check(u.bestiary_index==id,"portrait")
	await tap("close")
	await tap("bag")
	await tap("bag:tab3")
	await tap("bag:select:echoash")
	var runes=d.runes
	var ashes=d.echoash
	d.opal=39
	await tap("bag:equip")
	check(d.runes==runes and d.echoash==ashes and d.opal==39,"shortage")
	d.opal=40
	await tap("bag:equip")
	check(d.runes==runes+1 and d.echoash==ashes-12 and m.load_slot(1).runes==d.runes,"bind persist")
	await tap("close")
	await tap("map")
	await tap("go14")
	check(d.zone==14 and u.panel=="","map two digits")
	d.professions.mining.level=1
	await walk("east",13)
	check(u.field.pos.x==100 and u.field.mobs.is_empty(),"return without level")
	u.action("west")
	for i in 90: u._process(.02)
	check(d.zone==13 and u.field.pos.x>34,"level gate on reentry")
	u.action("admin")
	await tap("adm:tab2")
	await tap("adm:zonePage2")
	await tap("adm:zone14")
	check(u.d.zone==14,"admin two digits")
	await tap("admin")
	await tap("adm:spawnPage2")
	await tap("adm:spawn14")
	check(u.field.mobs.back().id==14,"spawn two digits")
	u.action("leave_lab")
	check(u.d.zone==13 and m.load_slot(2).is_empty(),"slots")
	u.music.shutdown()
	await create_timer(.3).timeout
	u.queue_free()
	await process_frame
	print("CHOIR checks=",checks," failures=",failures)
	quit(int(failures>0))
