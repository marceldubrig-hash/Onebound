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
	var encounters=preload("res://data/encounters.gd")
	for zone in [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,999]:
		var expected:Array={1:[0,1],2:[2,3],3:[4,5],7:[7,8],10:[9,10],12:[11,12],14:[13,14]}.get(zone,[])
		check(encounters.species(zone)==expected,"spawn rotation "+str(zone))
		for priority in [0,1]:
			for seconds in [60,7200]:
				var fighter=model.fresh("Patrouille",1)
				fighter.level=100
				fighter.auto=true
				fighter.zone=zone
				fighter.priority=priority
				var before=fighter.duplicate(true)
				model.offline(fighter,seconds)
				if expected.is_empty():
					check(fighter==before,"no enemies "+str(zone))
					continue
				var targets=expected.duplicate()
				if priority==1:
					targets=[expected[0] if model.enemy(expected[0]).hp<model.enemy(expected[1]).hp else expected[1]]
				for id in fighter.bestiary.size():
					check((fighter.bestiary[id]>0)==targets.has(id),"regional credit "+str([zone,priority,seconds,id]))
	var routes=preload("res://src/routes.gd")
	for level in [1,3]:
		for strength in [0,2]:
			var miner=model.fresh("Erz",0)
			miner.zone=4
			miner.order={"job":"mining","node":"3"}
			miner.professions={"mining":{"level":level,"talents":{"yield":strength}}}
			var original=miner.duplicate(true)
			model.offline(miner,120)
			if level==3 and strength==2:
				var p=preload("res://src/professions.gd").new()
				p.start(original,"mining","3")
				for n in floori(102/p.duration):
					var result=p.advance(original,p.duration)
					routes.copper(original,result.amount)
				check(miner==original and miner.copper>0,"same copper payout and XP")
				check(model.save(3,miner) and model.load_slot(3).copper==miner.copper,"save copper")
			else:
				check(miner==original,"level and power checked before XP")
				check(not routes.smelt(miner) and miner==original,"no partial smelting")
	var tools=model.fresh("Test",0)
	tools.professions={"mining":{"tool":{"tier":1,"plus":1}}}
	check(routes.mining_power(tools)==3,"tool power")
	tools.armor=1
	check(routes.mining_power(tools)==4,"armor power")
	for job in 4:
		var probe=model.fresh("Grenze",job)
		probe.level=100
		for i in 6:
			var old=probe.duplicate(true)
			var view=model.attribute_preview(probe,i)
			check(old==probe and not view.capped,"preview isolated")
			check(model.assign(probe,i) and model.stats(probe)[model.ATTRIBUTE_STATS[i]]==view.after,"accurate preview")
		probe.attributes=[0,69,0,0,0,0]
		check(model.assign(probe,1),"final effective point")
		var copy=probe.duplicate(true)
		check(model.attribute_preview(probe,1).capped and not model.assign(probe,1) and probe==copy,"no wasted point")
		check(model.free_attributes(probe)==29 and model.assign(probe,3),"reallocate available point")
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
