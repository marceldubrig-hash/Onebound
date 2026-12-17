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
const Gate=preload("res://src/gate.gd")
func run():
	u=preload("res://main.tscn").instantiate()
	root.add_child(u)
	u.set_process(false)
	u.slot=1
	u.model.store.root="user://gate-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(u.model.store.root)
	u.screen="world"
	var m=u.model
	var f=u.field
	u.d=m.fresh("Kō",0)
	var d:Dictionary=u.d
	d.boss=true
	d.auto=true
	d.avoid_boss=false
	u.travel(3,850)
	u.action("again")
	u.action("gate:enter")
	f.tick(.5)
	check(f.guardian.is_empty() and d.boss,"old flag and auto cannot summon")
	check(Gate.danger({"hp":238,"defense":9},4,35).contains("119"),"lethal threshold warning")
	check(Gate.danger({"hp":238,"defense":9},4,50)=="","threshold covers full hit")
	for dim in [Vector2i(711,320),Vector2i(640,577),Vector2i(640,594)]:
		u.w=dim.x
		u.h=dim.y
		u.mid=int(dim.x/2)
		u.travel(3,840)
		await tap("gate:open")
		u.action("gate:enter")
		check(f.guardian.is_empty() and u.panel=="gate","explicit choice required")
		await tap("gate:4")
		await tap("gate:potion")
		check(u.gate.potion_limit==50 and d.threshold==35,"attempt preview")
		await redraw()
		for i in u.buttons.size():
			var rect:Rect2=u.buttons[i][0]
			check(Rect2(Vector2.ZERO,dim).encloses(rect),"bounds")
			for j in i: check(not rect.intersects(u.buttons[j][0]),"overlap")
		await tap("close")
		check(f.guardian.is_empty(),"cancel")
	await tap("gate:open")
	check(u.gate.potion_limit==-1,"cancel forgets limit")
	await tap("gate:3")
	await tap("gate:potion")
	await tap("gate:enter")
	d.hp=48
	f.tick(.04)
	check(d.pots==4 and d.hp>48 and m.load_slot(1).threshold==35,"early drink without global change")
	u.travel(3,840)
	d.hp=48
	f.tick(.04)
	check(d.pots==4 and d.hp==48,"original threshold after travel")
	d.auto=false
	for tier in 5:
		u.travel(3,840)
		await tap("gate:open")
		await tap("gate:"+str(tier))
		check(f.guardian.is_empty(),"no early spawn")
		await tap("gate:enter")
		var b:Dictionary=f.guardian
		check(b.tier==tier and b.hp==Gate.HP[tier] and f.mobs.size()==1,"isolated arena")
		var paused=m.load_slot(1)
		var gold:int=d.gold
		var embers:int=d.get("ember",0)
		m.offline(paused,7200)
		check(paused.gold==gold and paused.bestiary==d.bestiary,"no offline credit")
		b.hp=1
		f.invincible=true
		Gate.windup(b,813)
		var hits=0
		while b.charge>0 and hits<4:
			if hits==1: check(b.center==(813 if tier>=3 else b.pos.x),"warning center")
			f._ai(b,b.wind+.01)
			hits+=1
		check(hits==[1,1,2,2,3][tier],"phase hit count")
		f._kill(b)
		f._kill(b)
		u._process(.01)
		check(d.gold-gold==Gate.GOLD[tier] and d.ember-embers==Gate.EMBERS[tier],"single payout")
		check(m.load_slot(1).ko_wins[tier]==1 and not m.load_slot(1).has("at_gate"),"save after win")
		check(f.guardian.is_empty() and d.bestiary[6]==tier+1,"one kill")
	check(m.enemy(6).hp==610 and m.enemy(6).atk==29,"base stats immutable")
	check(m.bestiary_entry(d,6).drops.gold==d.gold-30,"ledger")
	u.travel(3,840)
	f.challenge(4)
	f.invincible=false
	d.hp=0
	for i in 6: f.tick(.4)
	check(f.guardian.is_empty() and d.bestiary[6]==5 and f.mobs.size()==5,"defeat restores shrine")
	u.action("admin")
	u.action("adm:mob5")
	await tap("gate:open")
	await tap("gate:2")
	await tap("gate:enter")
	f._kill(f.guardian)
	u.action("leave_lab")
	check(u.d.ko_wins[2]==1 and m.load_slot(1).ko_wins[2]==1,"lab isolation")
	for job in 4:
		for tier in 5:
			var hero=m.fresh("Durchlauf",job)
			hero.zone=3
			hero.level=100
			hero.hp=m.stats(hero).hp
			hero.auto=true
			hero.avoid_boss=true
			var trial=preload("res://src/field.gd").new()
			trial.setup(hero,m,812)
			trial.challenge(tier)
			for i in 180:
				trial.tick(.25)
				if hero.boss: break
			check(hero.boss and hero.bestiary[6]==1,"live class %d tier %d"%[job,tier])
	u.music.shutdown()
	await create_timer(.3).timeout
	u.queue_free()
	await process_frame
	print("GATE checks=",checks," failures=",failures)
	quit(int(failures>0))
