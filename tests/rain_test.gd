extends SceneTree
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
	u.model.store.root="user://rain-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(u.model.store.root)
	u.screen="world"
	var m=u.model
	u.d=m.fresh("Halm",1)
	var d:Dictionary=u.d
	u.travel(2,266)
	d.professions={"fishing":{"level":4,"talents":{"yield":2},"visits":{"rain":1},"tool":{"yield_bonus":1}}}
	await tap("rain_gate")
	check(not u.field.nav.walking and d.zone==2,"locked gate")
	d.professions.fishing.level=5
	u.action("go11")
	check(d.zone==2,"discover on foot")
	await walk("rain_gate",11)
	check(u.field.pos.x==115 and u.field.nav.ladders==[596,962],"spawn")
	u.travel(11,800)
	u.village.weather=2
	await tap("rain_bell")
	check(d.get("rain_chord",0)==0,"missing catch")
	d.bait=2
	d.depth=1
	u.travel(11,429)
	await tap("pond")
	for n in 210: u._process(1.0/60)
	check(u.gathering.node_id=="rain" and d.get("fish",0)>0,"live fishing")
	check(u.persist(),"save order")
	var original=m.load_slot(1)
	var away=original.duplicate(true)
	var live=original.duplicate(true)
	m.rng.seed=451
	m.offline(away,400)
	var state=m.rng.state
	m.rng.seed=451
	var p=preload("res://src/professions.gd").new()
	p.start(live,"fishing","rain")
	for n in floori(340.0/p.duration):
		preload("res://src/fishing.gd").land(live,p.advance(live,p.duration),m.rng)
	check(live==away and state==m.rng.state,"offline records drops RNG and XP")
	check(away.get("catches",{}).get(5,{}).get("count",0)>=3,"regional species")
	for dim in [Vector2i(711,320),Vector2i(640,577),Vector2i(640,594)]:
		u.w=dim.x
		u.h=dim.y
		u.mid=int(dim.x/2)
		await tap("fish_book")
		await bounds(dim)
		await tap("close")
	u.stop_gather()
	d.catches=away.catches
	var before=d.fish
	u.travel(11,800)
	for weather in [0,2,2,3,3]:
		u.village.weather=weather
		await tap("rain_bell")
		check(m.load_slot(1).get("rain_chord",0)==[0,0,1,3][weather],"persist tone")
	check(d.runes==3 and d.fish==before,"reward once and keep fish")
	d.professions.fishing.level=4
	u.action("west")
	for i in 550:
		u._process(.02)
		if d.zone==2: break
	check(d.zone==2 and u.field.pos.x==280,"free exit")
	u.action("go11")
	check(d.zone==2,"map respects profession")
	u.action("admin")
	u.action("adm:zone11")
	check(u.d.zone==11 and u.d.professions.fishing.level==5 and u.d.rain_chord==0,"admin travel")
	u.action("leave_lab")
	check(u.d.zone==2 and u.d.professions.fishing.level==4 and u.d.rain_chord==3 and m.load_slot(2).is_empty(),"slot and lab isolation")
	u.music.shutdown()
	await create_timer(.3).timeout
	u.queue_free()
	await process_frame
	print("RAIN checks=",checks," failures=",failures)
	quit(int(failures>0))
