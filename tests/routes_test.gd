extends SceneTree
var u
var count=0
var failures=0
func check(ok,msg):
	count+=1
	if not ok:
		printerr("FAIL "+msg)
		failures+=1
func _initialize():
	call_deferred("run")
func run():
	u=load("res://main.tscn").instantiate()
	root.add_child(u)
	u.model.store.root="user://route-test-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(u.model.store.root)
	u.music.mute(true)
	u.set_process(false)
	u.screen="world"
	u.d=u.model.fresh("Probe",0)
	u.field.invincible=true
	u.travel(4)
	for side in [1,-1]:
		for i in 4:
			var before=u.d.zone
			var target=u.Routes.next(before,side)
			u.walk_gate(side)
			for j in 400:
				u.field.tick(.033)
				u.check_path()
				if u.d.zone!=before:break
			check(u.d.zone==target,"zone "+str(target))
			for j in 30:
				u.field.tick(.033)
				u.check_path()
			check(u.d.zone==target,"no bounce")
			check(u.model.load_slot(1).zone==target,"save gate")
	check(u.d.zone==4,"return mine")
	check(u.Routes.next(4,-1)==-1 and u.Routes.next(3,1)==-1,"endpoints")
	for i in 3:
		u.Routes.mine(u.d,i)
	check(u.d.crystals==3 and u.d.ore==6,"first veins")
	check(u.Routes.craft(u.d,1),"craft")
	check(not u.Routes.craft(u.d,1) and u.d.ore==3,"no duplicate craft")
	u.d.crystals=9
	u.d.ore=9
	check(not u.Routes.craft(u.d,2),"boss required")
	u.d.boss=true
	check(u.Routes.craft(u.d,2),"sun gear")
	u.action("admin")
	u.action("adm:zone4")
	u.action("adm:items0")
	u.action("leave_lab")
	check(u.d.crystals==3 and u.d.ore==3,"lab isolation")
	var old=u.d.duplicate(true)
	for k in ["weapon","weapons","helm","cape","seams","crystals","gear","worn","serial","stacks","vault"]: old.erase(k)
	old.zone=0
	u.model.store.write(2,old)
	var legacy=u.model.load_slot(2)
	check(legacy.weapon==0 and legacy.weapons==1 and not legacy.helm and legacy.boss,"old slot")
	u.action("shaft")
	check(not u.field.nav.walking and u.d.zone==4,"profession gate")
	u.d.professions={"mining":{"level":5,"talents":{"yield":3}}}
	u.action("go5")
	check(u.d.zone==4,"no map bypass")
	u.action("shaft")
	for n in 500:
		u.field.tick(.033)
		u.check_path()
		if u.d.zone==5: break
	check(u.d.zone==5 and u.field.pos.x==986,"upper shaft arrival")
	check(u.model.load_slot(1).zone==5,"zone 5 save")
	check(u.field.nav.ladders.size()==3 and u.field.mobs.is_empty(),"gorge layout")
	for dim in [Vector2i(711,320),Vector2i(640,594)]:
		root.size=dim*2
		u._process(.02)
		await process_frame
		await process_frame
		check(u.buttons.any(func(b): return b[1]=="vein5"),"gorge touch")
		check(not u.buttons.any(func(b): return b[1]=="vein0"),"no mine leak")
	var remote=u.d.duplicate(true)
	remote.order={"job":"mining","node":"0"}
	var snap=remote.duplicate(true)
	u.model.offline(remote,120)
	check(remote==snap,"foreign vein rejected")
	remote.order.node="4"
	u.model.offline(remote,120)
	check(remote.get("copper",0)>0 and remote.zone==5,"local offline")
	u.action("vein5")
	for n in 220: u._process(.033)
	check(u.d.get("copper",0)>=2,"gorge harvest")
	u.action("east")
	for n in 300:
		u.field.tick(.033)
		u.check_path()
		if u.d.zone==4: break
	check(u.d.zone==4 and u.field.pos.x==566,"safe return")
	u.action("go5")
	check(u.d.zone==5,"visited fast travel")
	u.action("go4")
	u.d.professions.mining.level=1
	u.action("go5")
	check(u.d.zone==4,"map rechecks skill")
	check(not u.Routes.map_allowed(u.d,999),"unknown destination")
	u.music.shutdown()
	print("ROUTES ",count," checks, failures ",failures)
	quit(1 if failures else 0)
