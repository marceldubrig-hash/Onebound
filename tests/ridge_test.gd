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
	u.model.store.root="user://ridge-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(u.model.store.root)
	u.screen="world"
	var m=u.model
	u.d=m.fresh("Kamm",1)
	var d:Dictionary=u.d
	d.professions={"woodcutting":{"level":2,"talents":{"yield":2}}}
	u.travel(0,320)
	await tap("ridge_gate")
	check(not u.field.nav.walking and d.zone==0,"skill gate")
	d.professions.woodcutting.level=3
	u.action("go9")
	check(d.zone==0,"no hidden skip")
	await walk("ridge_gate",9)
	check(u.field.pos.x==115 and u.field.nav.ladders==[302,679,787] and u.music.zone==9,"arrival")
	u.action("wood_node0")
	check(not u.field.nav.walking and u.wood_target==-1,"no village logs")
	for node in ["0","3","4","5","04","999"]:
		for start in [0,1,2,5,7]:
			var away=d.duplicate(true)
			away.order={"job":"woodcutting","node":node}
			away.professions.woodcutting.visits={node:start}
			var live=away.duplicate(true)
			m.offline(away,120)
			if not Routes.can_chop(d,node):
				check(live==away,"invalid order "+node)
				continue
			var work=preload("res://src/professions.gd").new()
			work.start(live,"woodcutting",node)
			for i in floori(102.0/work.duration):
				Routes.timber(live,work.advance(live,work.duration))
			check(live==away,"active and offline "+node)
			var period:=3 if node=="4" else 6
			check(away.resin==floori((51+start)/float(period))-floori(start/float(period)),"resin period")
			check(away.wood==85+(0 if node=="4" else 51),"wood yield")
	var low=d.duplicate(true)
	low.professions.woodcutting.level=1
	low.order={"job":"woodcutting","node":"4"}
	var snap=low.duplicate(true)
	m.offline(low,259200)
	check(low==snap,"no offline skill bypass")
	for dim in [Vector2i(711,320),Vector2i(640,577),Vector2i(640,594)]:
		u.w=dim.x
		u.h=dim.y
		u.mid=int(dim.x/2)
		for x in [110,368,516,874]:
			u.travel(9,x)
			await redraw()
			for b in u.buttons:
				if not b[1].begins_with("wood_node"): continue
				for other in u.buttons:
					if other[1]!=b[1]: check(not b[0].intersects(other[0]),"tree overlaps "+other[1])
		await tap("ridge_book")
		await bounds(dim)
		check(u.profession_tab=="woodcutting","book")
		await tap("close")
	u.travel(9,515)
	await tap("wood_node4")
	for i in 1350: u._process(.02)
	check(d.get("resin",0)==4 and d.get("wood",0)>0,"live resin")
	check(u.persist() and m.load_slot(1).order.node=="4","remember tree")
	u.stop_gather()
	await tap("ridge_book")
	var before=d.duplicate(true)
	await tap("brew")
	check(d==before,"no fish no cost")
	d.fish=1
	var pots=d.pots
	await tap("brew")
	check(d.fish==0 and d.resin==0 and d.pots==pots+3 and m.load_slot(1).pots==d.pots,"craft saved")
	await tap("close")
	d.professions.woodcutting.level=1
	await walk("west",0)
	check(u.field.pos.x==363,"return")
	u.action("go9")
	check(d.zone==0,"map locked")
	u.action("admin")
	u.action("adm:tab2")
	await tap("adm:zonePage1")
	await tap("adm:zone9")
	check(u.d.zone==9 and u.d.resin==4,"admin")
	await tap("ridge_book")
	await tap("brew")
	u.action("leave_lab")
	check(u.d.zone==0 and u.d.pots==pots+3 and m.load_slot(2).is_empty(),"isolated")
	u.music.shutdown()
	await create_timer(.3).timeout
	u.queue_free()
	await process_frame
	print("RIDGE checks=",checks," failures=",failures)
	quit(int(failures>0))
