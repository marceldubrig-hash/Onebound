extends SceneTree
var checks:=0
var failures:=0
var model=preload("res://src/model.gd").new()

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)

func _initialize():
	model.store.root="user://away"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(model.store.root)
	for job in ["fishing","mining","woodcutting"]:
		var d=model.fresh("Probe",0)
		d.order={"job":job,"node":"pond" if job=="fishing" else "0"}
		d.zone=4 if job=="mining" else 0
		d.auto=true
		var field={"mining":"ore","fishing":"fish","woodcutting":"wood"}[job]
		var copy=d.duplicate(true)
		d.stamp-=120
		check(model.store.write(1,d),"write")
		model.resume(1,d)
		var total=d.get(field,0)
		check(total>0 and d.kills==0,"single task")
		model.resume(1,d)
		check(d.get(field,0)==total,"no replay")
		var p=preload("res://src/professions.gd").new()
		p.start(copy,job,d.order.node)
		for j in floori(102/p.duration):
			p.advance(copy,p.duration)
			if job=="mining": preload("res://src/routes.gd").mine(copy,0)
		check(copy.professions==d.professions,"same XP")
		if job=="mining": check(copy.ore==total and copy.crystals==d.crystals,"same mining")
		var a=d.duplicate(true)
		var b=d.duplicate(true)
		model.rng.seed=1234
		model.offline(a,72*3600)
		model.rng.seed=1234
		model.offline(b,96*3600)
		check(a==b,"cap")
	var hero=model.fresh("Held",1)
	check(not model.assign(hero,0),"no free points at start")
	hero.level=7
	for i in 6:
		var old=model.stats(hero)
		check(model.assign(hero,i) and old!=model.stats(hero),"attribute "+str(i))
	check(not model.assign(hero,3) and model.free_attributes(hero)==0,"no overspend")
	check(model.save(2,hero) and model.load_slot(2).attributes==hero.attributes,"save")
	check(not model.load_slot(1).has("attributes"),"separate")
	print("AWAY checks=",checks," failures=",failures)
	quit(int(failures>0))
