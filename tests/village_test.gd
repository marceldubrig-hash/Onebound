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
func at_hour(h:int,z:int,w:int,x:int):
	u.d.played=(h-9)*30.0+720
	u.travel(z,x)
	u.bg.sky.update(u.d.played,z,w)
	u.village.sync(u.d.played,u.bg.sky)

func run():
	u=preload("res://main.tscn").instantiate()
	root.add_child(u)
	u.set_process(false)
	u.slot=1
	u.model.store.root="user://village-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(u.model.store.root)
	u.screen="world"
	var d:Dictionary=u.model.fresh("Mika",1)
	u.d=d
	var v=u.village
	var sky=u.bg.sky
	d.gold=1000
	for s in range(0,720,2):
		sky.update(s,0)
		v.sync(s,sky)
		check(v.person_x(0)<242 and v.person_x(1)>512 and v.person_x(2)<856,"clear lanes")
	for i in 4:
		at_hour(6*i+1,v.ROUTE[i],i,v.STALL[v.ROUTE[i]])
		check(v.merchant()==d.zone and v.weather==i,"route")
		check(v.offers()[1][0]==["books","wood","pots","crystals"][i],"weather offer")
		check(v.offers()[0][0]==v.GOODS[d.zone],"local")
		if i>0:
			var before:int=d.get(v.GIFTS[i],0)
			check(v.collect(d) and not v.collect(d),"single weather find")
			check(d[v.GIFTS[i]]==before+v.AMOUNT[i],"reward")
	for size in [Vector2i(711,320),Vector2i(640,577),Vector2i(640,594)]:
		u.w=size.x
		u.h=size.y
		u.mid=int(u.w/2)
		for h in [1,9,13,19]:
			for i in 3:
				at_hour(h,0,2,[190,535,825][i])
				await tap("live:talk"+str(i))
				check(u.panel=="talk" and v.speaker==i,"dialog")
				await tap("live:service")
				check(u.panel==v.ACTION[i],"service")
				u.action("close")
			var z:int=v.ROUTE[int(h/6)]
			at_hour(h,z,1,v.STALL[z])
			if z==1:
				await redraw()
				var gate:Rect2
				for b in u.buttons:
					if b[1]=="ford_gate": gate=b[0]
				check(gate.has_area(),"ford gate visible during market")
				for b in u.buttons:
					if b[1]!="ford_gate": check(not gate.intersects(b[0]),"ford overlaps "+b[1])
			await tap("live:talk3")
			check(u.panel=="market","merchant")
			await redraw()
			for i in u.buttons.size():
				check(Rect2(Vector2.ZERO,size).encloses(u.buttons[i][0]),"bounds")
				for k in i: check(not u.buttons[i][0].intersects(u.buttons[k][0]),"separate")
			u.action("close")
	at_hour(9,0,0,478)
	await tap("live:talk3")
	var gold:int=d.gold
	await tap("live:stock0")
	check(d.gold==gold-6 and d.ore==5,"purchase")
	d.gold=0
	var snap=d.duplicate(true)
	check(not v.buy(d,1) and snap==d,"atomic shortage")
	d.gold=500
	check(v.buy(d,0) and v.buy(d,0) and not v.buy(d,0),"limit")
	u.action("close")
	at_hour(13,1,1,395)
	check(not v.buy(d,0),"restock exploit")
	at_hour(9,0,0,478)
	d.played+=720
	u.sync_village()
	check(v.remaining(d,0)==3,"new day")
	v.meet(d,0)
	d.kills+=7
	v.meet(d,0)
	check(v.greeting(d).contains("7"),"memory")
	at_hour(21,0,0,200)
	await tap("live:moth")
	check(d.moth_count==1 and not v.moth_visible(d),"moth")
	at_hour(9,0,2,600)
	d.finds={}
	await tap("live:find")
	check(not v.available(d),"find")
	d.visited=1
	check(not v.ferry(d),"no bypass")
	d.visited=5
	await tap("map")
	await tap("live:ferry")
	check(d.zone==2,"ferry")
	at_hour(9,0,0,600)
	u.field.pos=Vector2(600,-68)
	await tap("bell")
	check(d.echo==1 and d.bell,"bell")
	at_hour(9,2,0,660)
	check(not v.trace(d),"fog required")
	at_hour(9,2,3,660)
	await tap("live:echo")
	check(d.echo==2,"echo")
	at_hour(12,3,3,465)
	check(not v.trace(d),"dark required")
	at_hour(21,3,0,465)
	await tap("live:echo")
	check(d.echo==3 and not v.trace(d),"complete")
	await tap("quest")
	await tap("live:notes")
	check(u.panel=="notes","journal")
	var saved=u.model.load_slot(1)
	check(saved.echo==3 and saved.people==d.people and saved.finds==d.finds and saved.moth_count==1 and saved.market_stock==d.market_stock,"persistence")
	u.action("close")
	u.action("admin")
	u.d.people[0].visits=500
	u.action("leave_lab")
	check(u.d.people[0].visits!=500,"isolation")
	u.action("puk:open")
	check(u.panel=="","Puk only in gorge")
	u.travel(5,490)
	var wards:int=d.get("ward",0)
	await tap("puk:open")
	await tap("puk:Sonne")
	check(u.puk.progress==0 and u.puk.wrong and d.get("ward",0)==wards,"free retry")
	for key in ["Stern","Mond","Sonne"]: await tap("puk:"+key)
	check(d.puk_saved and d.ward==wards+1,"Puk reward")
	await tap("close")
	await tap("puk:open")
	u.action("puk:Sonne")
	check(d.ward==wards+1 and u.model.load_slot(1).puk_saved,"single grant saved")
	await tap("close")
	u.action("admin")
	u.action("adm:mob4")
	check(not u.d.has("puk_saved"),"restart in lab")
	u.action("leave_lab")
	check(u.d.puk_saved and u.d.ward==wards+1,"Puk lab isolation")
	u.music.shutdown()
	await create_timer(.3).timeout
	u.queue_free()
	await process_frame
	print("VILLAGE checks=",checks," failures=",failures)
	quit(int(failures>0))
