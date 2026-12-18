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
	u.model.store.root="user://tin-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(u.model.store.root)
	u.screen="world"
	var m=u.model
	u.d=m.fresh("Zinn",1)
	var d:Dictionary=u.d
	d.professions={"mining":{"level":7,"tool":{"tier":2,"plus":2},"talents":{"yield":0}}}
	u.travel(5,135)
	u.action("go8")
	check(d.zone==5,"map blocks entry")
	await tap("west")
	for i in 100: u._process(.02)
	check(d.zone==5 and u.field.pos.x>34,"closed gate pushes back")
	d.professions.mining.level=8
	d.professions.mining.tool.plus=1
	await walk("west",8)
	check(u.field.pos.x==1000 and u.field.nav.ladders==[171,423,671,906],"vault layout")
	check(u.music.zone==8 and u.field.mobs.is_empty(),"peaceful and separate score")
	await tap("vein7")
	check(u.vein==-1 and u.gathering.job=="","weak pick")
	for level in [7,8]:
		for power in [4,5,6,7]:
			for id in [4,6,7]:
				var copy=d.duplicate(true)
				copy.professions.mining.level=level
				copy.professions.mining.tool.plus=power-3
				copy.order={"job":"mining","node":str(id)}
				var live=copy.duplicate(true)
				m.offline(copy,120)
				if level<8 or id==4 or power<(5 if id==6 else 7):
					check(copy==live,"no XP or material "+str([level,power,id]))
					continue
				var work=preload("res://src/professions.gd").new()
				work.start(live,"mining",str(id))
				for i in floori(102.0/work.duration):
					var result=work.advance(live,work.duration)
					Routes.regional_ore(live,result.amount,id)
				check(copy==live and copy.tin>0,"offline vs active "+str([level,power,id]))
	d.professions.mining.tool.plus=2
	u.travel(8,245)
	await tap("vein6")
	for i in 400: u._process(.02)
	check(d.get("tin",0)>=4 and not d.has("copper"),"live tin")
	check(u.persist() and m.load_slot(1).order.node=="6","saved order")
	u.stop_gather()
	d.silk=24
	for item in ["silk","tin"]:
		var n=d[item]
		check(Gear.move_stack(d,item,false) and d[item]==0 and d.vault[item]==n,"deposit "+item)
		check(Gear.move_stack(d,item,true) and d[item]==n and d.vault[item]==0,"withdraw "+item)
	d.tin=46
	d.copper=7
	for dim in [Vector2i(711,320),Vector2i(640,577),Vector2i(640,594)]:
		u.w=dim.x
		u.h=dim.y
		u.mid=int(dim.x/2)
		for inset in [8,50]:
			u.pad=inset
			for position in [105,548,1000]:
				u.travel(8,position)
				await redraw()
				var mark:Rect2
				for b in u.buttons:
					if b[1]=="foundry": mark=b[0]
				if position==548: check(mark.has_area(),"visible over furnace")
				if mark.has_area():
					for b in u.buttons:
						if b[1]!="foundry": check(not mark.intersects(b[0]),"foundry overlaps "+b[1])
		u.pad=8
		u.travel(8,548)
		await tap("foundry")
		check(u.panel=="foundry","open")
		await bounds(dim)
		var snap=d.duplicate(true)
		await tap("cast_bronze")
		check(d==snap,"atomic shortage")
		await tap("close")
	d.copper=92
	await tap("foundry")
	for rank in [1,2,3]:
		await tap("cast_bronze")
		check(d.get("bronze",0)==rank and Routes.mining_power(d)==5+rank,"power "+str(rank))
		check(m.load_slot(1).get("bronze",0)==rank,"persist "+str(rank))
	check(d.tin==0 and d.copper==0,"exact cost")
	d.tin=100
	d.copper=100
	var capped=d.duplicate(true)
	u.action("cast_bronze")
	check(d==capped,"cap")
	await tap("close")
	u.travel(8,826)
	await tap("vein7")
	for i in 95: u._process(.02)
	check(d.tin==102,"rich seam")
	d.professions.mining.level=1
	for i in 100: u._process(.02)
	check(d.tin==102 and u.gathering.job=="","cancel on lost skill")
	check(Routes.map_allowed(d,5),"map retreat")
	await walk("east",5)
	check(u.field.pos.x==100,"west entrance")
	u.action("go8")
	check(d.zone==5,"visited lock")
	u.action("admin")
	u.action("adm:tab2")
	await tap("adm:zonePage1")
	await tap("adm:zone8")
	check(u.d.zone==8 and u.d.tin==46 and u.d.professions.mining.level==8,"lab")
	u.travel(8,548)
	await tap("foundry")
	await tap("cast_bronze")
	check(u.d.bronze==1 and u.d.tin==42 and m.load_slot(1).bronze==3,"lab casting isolated")
	u.action("leave_lab")
	check(u.d.zone==5 and u.d.tin==102 and u.d.professions.mining.level==1 and m.load_slot(2).is_empty(),"isolation")
	u.music.shutdown()
	await create_timer(.3).timeout
	u.queue_free()
	await process_frame
	print("TIN checks=",checks," failures=",failures)
	quit(int(failures>0))
