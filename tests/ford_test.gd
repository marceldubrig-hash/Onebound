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
const Fish=preload("res://src/fishing.gd")
const Ford=preload("res://src/ford.gd")
const Prof=preload("res://src/professions.gd")
func run():
	u=preload("res://main.tscn").instantiate()
	root.add_child(u)
	u.set_process(false)
	u.slot=1
	u.model.store.root="user://ford-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(u.model.store.root)
	u.screen="world"
	var m=u.model
	u.d=m.fresh("Rei",0)
	var d:Dictionary=u.d
	u.travel(1,370)
	u.action("ford_gate")
	check(not u.field.nav.walking and d.zone==1,"locked gate")
	d.professions={"fishing":{"level":2,"talents":{"yield":2},"visits":{"ford":1},"tool":{"yield_bonus":1}}}
	u.action("go6")
	check(d.zone==1,"must discover on foot")
	await tap("ford_gate")
	for i in 300:
		u._process(.02)
		if d.zone==6: break
	check(d.zone==6 and m.load_slot(1).zone==6,"enter and save")
	check(u.field.pos.x==115 and u.field.nav.ladders==[617,922],"ford spawn")
	for dim in [Vector2i(711,320),Vector2i(640,577),Vector2i(640,594)]:
		u.w=dim.x
		u.h=dim.y
		u.mid=int(dim.x/2)
		u.travel(6,855)
		u._process(.01)
		await tap("heron")
		check(u.panel=="heron","heron dialog")
		u.action("show_fish")
		check(d.runes==0,"no free runes")
		await tap("fish_book")
		await redraw()
		for i in u.buttons.size():
			var rect:Rect2=u.buttons[i][0]
			check(Rect2(Vector2.ZERO,dim).encloses(rect),"bounds")
			for j in i: check(not rect.intersects(u.buttons[j][0]),"overlap")
		await tap("close")
	u.travel(6,510)
	await tap("pond")
	for n in 210: u._process(1.0/60)
	check(u.gathering.node_id=="ford" and d.get("fish",0)>0,"live fishing")
	check(u.persist(),"save order")
	var original=m.load_slot(1)
	var invalid=original.duplicate(true)
	invalid.order.node="pond"
	var frozen=invalid.duplicate(true)
	m.offline(invalid,600)
	check(invalid==frozen,"no foreign pond")
	for rank in 4:
		var live=original.duplicate(true)
		live.professions.fishing.talents["yield"]=rank
		live.bait=1
		var away=live.duplicate(true)
		m.rng.seed=451
		m.offline(away,400)
		var state=m.rng.state
		m.rng.seed=451
		var p=Prof.new()
		p.start(live,"fishing","ford")
		for n in floori(340.0/p.duration):
			Fish.land(live,p.advance(live,p.duration),m.rng)
		check(live==away and state==m.rng.state,"same records drops RNG and XP rank "+str(rank))
		check(Ford.caught(away)>=3,"regional species")
	u.stop_gather()
	u.travel(6,855)
	d.bait=1
	m.rng.seed=451
	for n in 30: Fish.land(d,{"amount":1},m.rng)
	await tap("heron")
	var before=d.fish
	await tap("show_fish")
	u.action("show_fish")
	check(d.runes==2 and d.fish==before and m.load_slot(1).rei,"once only, keep fish")
	await tap("close")
	u.action("map")
	await tap("go6")
	check(d.zone==6 and u.panel=="","map unlocked")
	d.professions.fishing.level=1
	u.action("west")
	for i in 500:
		u._process(.025)
		if d.zone==1: break
	check(d.zone==1 and u.field.pos.x==363,"return without lock")
	u.action("go6")
	check(d.zone==1,"map respects profession")
	u.action("admin")
	u.action("adm:zone6")
	check(u.d.zone==6 and u.d.professions.fishing.level==2,"admin travel")
	u.action("leave_lab")
	check(u.d.zone==1 and u.d.professions.fishing.level==1 and m.load_slot(2).is_empty(),"slot and lab isolation")
	u.music.shutdown()
	await create_timer(.3).timeout
	u.queue_free()
	await process_frame
	print("FORD checks=",checks," failures=",failures)
	quit(int(failures>0))
