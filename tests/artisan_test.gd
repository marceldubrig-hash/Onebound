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
func run():
	u=preload("res://main.tscn").instantiate()
	root.add_child(u)
	u.set_process(false)
	u.slot=1
	u.model.store.root="user://art-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(u.model.store.root)
	u.screen="world"
	var d:Dictionary=u.model.fresh("Bao",0)
	u.d=d
	Gear.migrate(d)
	u.travel(0,289)
	var a=u.artisan
	var m=u.model
	# Verify ordinary rolls independently of laboratory overrides.
	for plus in range(9):
		for smith in [0,12,60,999]:
			var odds=m.forge_cost({"plus":plus,"smith":smith}).chance
			check(odds>0.0 and odds<=1.0,"valid forge odds")
			if plus<3: check(odds==1.0,"guaranteed early upgrade")
			if plus==8: check(odds==0.05,"fixed final odds")
	for plus in range(4):
		for attempt in range(100):
			var trial=m.fresh("Forge QA",0)
			trial.plus=plus
			trial.gold=1000
			trial.ore=100
			m._roll(trial,0)
			check(trial.plus>=plus and trial.plus<=plus+1,"early upgrade cannot break or downgrade")
			if plus<3: check(trial.plus==plus+1,"ordinary guaranteed success")
	var capped=m.fresh("Forge QA",0)
	capped.plus=9
	var capped_before=capped.duplicate(true)
	m._roll(capped,0)
	check(capped==capped_before,"maximum does not consume resources")
	var missing=m.fresh("Forge QA",0)
	missing.gold=0
	var missing_before=missing.duplicate(true)
	m._roll(missing,0)
	check(missing==missing_before,"insufficient funds atomic")
	m.loot(d,6,1)
	check(d.ember==1,"boss ember")
	d.gold=10000
	d.wood=300
	d.crystals=99
	d.ore=999
	d.runes=90
	d.ember=20
	var t=Gear.make(d,"boots",1,2,1,3)
	t.count=5
	t.roll="repeated"
	d.stacks[t.roll]=t.id
	Gear.equip(d,t.id)
	var original=Gear.current(d,"weapon").duplicate(true)
	t.locked=true
	var snapshot=d.duplicate(true)
	m.temper(d,t,1)
	check(snapshot==d,"lock")
	t.locked=false
	m.temper(d,t,1)
	var rest=d.gear[d.stacks.repeated]
	check(rest.count==4 and rest.plus==0 and t.count==1 and t.plus==1 and d.worn.boots==t.id,"split")
	check(Gear.move_item(d,rest.id),"vault move")
	snapshot=d.duplicate(true)
	m.temper(d,rest,1)
	check(snapshot==d,"vault")
	t.plus=8
	check(m.forge_cost({"plus":8,"smith":999}).chance==0.05,"final odds")
	d.guard="ward"
	d.ward=1
	m.temper(d,t,-3)
	check(d.ward==0 and t.plus==7,"ward")
	d.guard="anchor"
	d.anchor=1
	m.temper(d,t,-2)
	check(t.plus==7 and d.anchor==0,"anchor")
	m.temper(d,t,-1)
	check(t.plus==7,"failure")
	m.temper(d,t,-3)
	check(not d.worn.has("boots") and not d.gear.has(t.id) and d.gear[rest.id].count==4,"break")
	m.temper(d,Gear.current(d,"armor"),-3)
	check(Gear.current(d,"armor").plus==0 and d.armor==0 and Gear.current(d,"weapon")==original,"replacement")
	a.open(d)
	a.recipe=5
	snapshot=d.duplicate(true)
	a.craft(d)
	check(d==snapshot,"hidden")
	d.smith=12
	a.discover(d,false)
	check(not d.get("moon_pattern",false),"day")
	a.discover(d,true)
	check(d.moon_pattern,"night")
	d.wood=0
	snapshot=d.duplicate(true)
	a.craft(d)
	check(d==snapshot,"atomic cost")
	d.wood=300
	for i in 6:
		a.recipe=i
		a.craft(d)
		var item=a.choice(d)
		check(item.title==a.RECIPES[i][0],"craft")
		var before=m.stats(d)
		var v=Gear.compare(d,item)
		Gear.equip(d,item.id)
		var after=m.stats(d)
		check(Vector3i(after.atk-before.atk,after.defense-before.defense,after.hp-before.hp)==v,"set delta")
	check(Gear.sets(Gear.pieces(d))==Vector3i(3,3,0),"sets")
	for item in [a.choice(d),Gear.current(d,"weapon")]:
		a.target=item.id
		for i in 3: a.socket(d,0)
		var prev=m.stats(d)
		a.socket(d,1)
		check(m.stats(d).atk==prev.atk+5,"glut")
		snapshot=d.duplicate(true)
		a.socket(d,1)
		check(snapshot==d,"no double cost")
		a.socket(d,2)
		check(m.stats(d).defense==prev.defense+4 and m.stats(d).atk==prev.atk,"flut")
		a.socket(d,3)
		check(m.stats(d).hp==prev.hp+24 and m.stats(d).defense==prev.defense,"wurzel")
	check(m.save(1,d),"save")
	var loaded=m.load_slot(1)
	check(loaded.gear==d.gear and loaded.stacks==d.stacks and loaded.moon_pattern and m.stats(loaded)==m.stats(d),"reload")
	for size in [Vector2i(711,320),Vector2i(640,577),Vector2i(640,594)]:
		u.w=size.x
		u.h=size.y
		u.mid=int(u.w/2)
		u.action("forge")
		for page in 4:
			await tap("art:page"+str(page))
			await redraw()
			check(a.page==page,"tab")
			for i in u.buttons.size():
				var rect:Rect2=u.buttons[i][0]
				check(Rect2(0,0,u.w,u.h).encloses(rect),"bounds")
				for j in i: check(not rect.intersects(u.buttons[j][0]),"collision")
		await tap("art:page1")
		await tap("art:right")
		await tap("art:craft")
		await tap("art:temper")
		check(a.choice(d).plus==1 and a.burst==u.time,"spark")
		a.choice(d).plus=4
		var smith=d.smith
		await tap("art:temper")
		check(a.confirm and smith==d.smith,"risk prompt")
		await tap("art:temper")
		check(not a.confirm and d.smith==smith+1,"confirmed")
		u.action("close")
	u.music.shutdown()
	await create_timer(.4).timeout
	u.queue_free()
	await process_frame
	print("ARTISAN checks=",checks," failures=",failures)
	quit(int(failures>0))
