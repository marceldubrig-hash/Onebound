extends SceneTree

const Field = preload("res://src/field.gd")
const Model = preload("res://src/model.gd")
var model = Model.new()
var checks := 0
var failed := 0

func check(ok: bool, what: String):
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL: ",what)

func wait_seconds(f, seconds: float):
	for i in range(roundi(seconds * 30)):
		f.tick(1.0/30)

func _initialize():
	seed(1599)
	model.rng.seed = 25
	var f := Field.new()
	var d := model.fresh("Mika", 0)
	f.setup(d,model,47)
	f.tap(Vector2(541,-76))
	wait_seconds(f,3.2)
	check(f.state == "climb" and f.pos.x == 394, "ladder")
	wait_seconds(f,2.1)
	check(f.pos == Vector2(541,-68), "platform")
	f.tap(Vector2(932,1))
	wait_seconds(f,7)
	check(f.pos == Vector2(932,0),"descent")
	f.tap(Vector2(480,0))
	wait_seconds(f,4)
	f.jump()
	wait_seconds(f,.72)
	check(f.state == "land" and f.pos.y == -68, "jump through platform")
	f.tap(Vector2(394,-31))
	wait_seconds(f,1)
	f.tap(Vector2(611,-55))
	wait_seconds(f,3)
	check(f.pos == Vector2(611,-68), "ladder reversal")
	f.jump()
	wait_seconds(f,1.3)
	check(f.pos == Vector2(611,-68), "jump on platform")
	f.tap(Vector2(-400,3))
	wait_seconds(f,8)
	check(f.pos == Vector2(12,0), "map bounds")
	d.zone = 1
	f.setup(d,model,170)
	var victim: Dictionary = f.mobs[0]
	f.tap(victim.pos)
	f.special()
	wait_seconds(f,.2)
	check(victim.hp == 25 and d.mp == 80, "attack windup")
	wait_seconds(f,.1)
	check(victim.hp < 25 and f.cooldown > 3, "impact")
	wait_seconds(f,2)
	check(d.kills == 1 and f.mobs.size()==5 and d.xp == 12, "single kill")
	wait_seconds(f,3)
	check(f.mobs.size()==6, "respawn")
	f.setup(d,model,164)
	victim = f.mobs[0]
	f.tap(victim.pos)
	wait_seconds(f,.18)
	f.pos = Vector2(35,0)
	wait_seconds(f,.12)
	check(victim.hp == 25,"no phantom hit after separation")
	for job in range(4):
		d = model.fresh("Test", job)
		d.zone = 1
		f.setup(d,model,35)
		f.tap(f.mobs[1].pos)
		wait_seconds(f,10)
		check(d.bestiary[1] > 0 and f.pos.y == -68,"reach upper enemy job " + str(job))
		d.auto = true
		wait_seconds(f,65)
		check(d.kills >= 7 and d.level > 1, "auto job " + str(job))
	d = model.fresh("Test",0)
	d.zone = 3
	f.setup(d,model,948)
	check(f.guardian.is_empty(),"no automatic guardian")
	f.boss_spawn()
	wait_seconds(f,1.1)
	check(f.mobs.back().charge > 0, "boss telegraph")
	f.block()
	wait_seconds(f,.6)
	check(d.hp == 112, "guard boss")
	wait_seconds(f,3.6)
	check(d.hp < 112, "boss damage")
	var old_hp: int = d.hp
	f.heal()
	check(d.pots == 4 and d.hp > old_hp,"potion")
	wait_seconds(f,6.35)
	check(f.state == "dead", "death")
	wait_seconds(f,2.1)
	check(f.pos.x == 54 and d.hp == 112, "hero respawn")
	d.level = 99
	d.auto = true
	d.priority = 2
	f.setup(d,model,945)
	f.boss_spawn()
	wait_seconds(f,2)
	check(not d.boss and f.target.get("id",-1) != 6, "avoid boss")
	d.avoid_boss = false
	f.stop()
	wait_seconds(f,8)
	check(d.boss and d.bestiary[6] == 1, "boss priority")
	f.boss_spawn()
	f.boss_spawn()
	check(f.mobs.filter(func(m): return m.id == 6).size() == 1,"boss reset")
	d.zone = 2
	f.setup(d,model,820)
	f.mobs.clear()
	f.tap(Vector2(710,-68))
	wait_seconds(f,2.1)
	check(f.pos==Vector2(710,-68),"east ladder")
	f.tap(Vector2(180,0))
	wait_seconds(f,6.4)
	check(f.pos==Vector2(180,0),"west descent")
	# Vary frame lengths, interrupt ladder travel, retarget and start attacks
	# while jumping. End every sequence with a known, reachable destination.
	for job in range(4):
		d = model.fresh("Probe",job)
		d.zone = 2
		f.setup(d,model,18)
		f.invincible = true
		var legal := true
		for i in 1200:
			match randi() % 11:
				0: f.jump()
				1: f.special()
				2: f.block()
				3: f.tap(Vector2(randf_range(0,1100),randf_range(-100,0)))
				4:
					if not f.mobs.is_empty():
						f.tap(f.mobs.pick_random().pos)
				5: d.auto = not d.auto
				6: f.stop()
			f.tick(randf_range(.005,.28))
			legal = legal and f.pos.is_finite() and f.pos.x >= 12 and f.pos.x <= 1088 and f.pos.y <= 0
			legal = legal and f.mobs.size() <= 6 and f.effects.size() < 60
			for m in f.mobs:
				legal = legal and (m.pos.y == 0 or f.nav.on_bridge(m.pos.x))
		check(legal, "random movement bounds " + str(job))
		d.auto = false
		f.tap(Vector2(15,0))
		wait_seconds(f,13)
		check(f.pos == Vector2(15,0), "recover after interrupts " + str(job))
	print("Field tests: %d / %d passed" % [checks-failed, checks])
	quit(1 if failed else 0)
