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
	u.model.store.root="user://wind-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(u.model.store.root)
	u.screen="world"
	var m=u.model
	u.d=m.fresh("Wind",1)
	var d:Dictionary=u.d
	u.travel(0)
	u.action("go10")
	check(d.zone==0,"no hidden skip")
	for dim in [Vector2i(711,320),Vector2i(640,577),Vector2i(640,594)]:
		u.w=dim.x
		u.h=dim.y
		u.mid=int(dim.x/2)
		await tap("admin")
		await tap("adm:tab2")
		await bounds(dim)
		await tap("adm:quest4")
		check(u.lab and u.d.zone==10 and u.d.auto and u.d.level==18 and u.panel=="","quick start")
		await tap("bag")
		await tap("bag:tab3")
		await tap("bag:select:feather")
		await tap("bag:equip")
		check(u.d.feather==0 and u.d.resin==0 and u.d.books==1,"book binding")
		await tap("close")
		for i in 1200: u._process(.02)
		check(u.d.kills>0 and not u.d.boss,"auto live")
		await tap("admin")
		await tap("leave_lab")
		check(u.d.zone==0 and u.d.level==1 and u.d.books==0 and u.d.kills==0 and not m.load_slot(1).has("feather"),"lab isolated")
	d.professions={"woodcutting":{"level":3}}
	d.level=25
	d.hp=m.stats(d).hp
	u.travel(9,906)
	await walk("east",10)
	check(u.field.pos.x==100 and u.field.nav.ladders==[252,503,867],"wind approach")
	check(u.field.mobs.size()==6 and u.music.zone==10,"music spawn")
	m.rng.seed=451
	d.auto=true
	for i in 1800: u._process(.02)
	check(d.kills>0 and d.kills==d.bestiary[9]+d.bestiary[10],"field names")
	var report=m.offline(d,1200)
	check(d.bestiary[9]>0 and d.bestiary[10]>0 and d.bestiary[6]==0,"no boss")
	check(report.contains("Sturmfedern") and d.get("feather",0)>=6,"feathers offline")
	var a=m.bestiary_entry(d,9)
	var b=m.bestiary_entry(d,10)
	check(a.drops.feather+b.drops.feather==d.get("feather",0) and not d.has("silk"),"regional ledger")
	d.auto=false
	u.action("bestiary")
	for id in [9,10]:
		await tap("beast:"+str(id))
		check(u.bestiary_index==id,"portrait")
	await tap("close")
	await tap("bag")
	await tap("bag:tab3")
	await tap("bag:select:feather")
	var books=d.books
	var feathers=d.feather
	d.resin=3
	await tap("bag:equip")
	check(d.books==books and d.feather==feathers and d.resin==3,"shortage")
	d.resin=4
	await tap("bag:equip")
	check(d.books==books+1 and d.feather==feathers-6 and m.load_slot(1).books==d.books,"bind persist")
	await tap("close")
	await tap("map")
	await tap("go10")
	check(d.zone==10 and u.panel=="","map two digits")
	d.professions.woodcutting.level=1
	await walk("west",9)
	check(u.field.pos.x==1000 and u.field.mobs.is_empty(),"return without level")
	u.action("admin")
	await tap("adm:tab2")
	await tap("adm:zonePage2")
	await tap("adm:zone10")
	check(u.d.zone==10,"admin two digits")
	await tap("admin")
	await tap("adm:spawnPage2")
	await tap("adm:spawn10")
	check(u.field.mobs.back().id==10,"spawn two digits")
	u.action("leave_lab")
	check(u.d.zone==9 and m.load_slot(2).is_empty(),"slots")
	u.music.shutdown()
	await create_timer(.3).timeout
	u.queue_free()
	await process_frame
	print("WIND checks=",checks," failures=",failures)
	quit(int(failures>0))
