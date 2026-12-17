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
const T=preload("res://src/techniques.gd")
const Field=preload("res://src/field.gd")
func run():
	u=preload("res://main.tscn").instantiate()
	root.add_child(u)
	u.set_process(false)
	u.slot=1
	u.model.store.root="user://skill-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(u.model.store.root)
	var m=u.model
	for j in 4:
		for i in 12:
			var d:Dictionary=m.fresh("Echo",j)
			d.zone=1
			d.hp=40
			d.mp=60
			var f=Field.new()
			f.setup(d,m,170)
			var victim=f.mobs[0]
			victim.hp=9999
			f._spawn(0,Vector2(198,0))
			var second=f.mobs.back()
			f.target=victim
			f.special(i)
			f.tick(.1)
			check(f.state=="skill" and d.mp==60-T.MP[i] and f.timers[i]>0,"cost")
			f.tick(.15)
			check(T.uses(d,i)==1 and victim.hp<9999 and f.ripple>0,"impact %d %d"%[j,i])
			check((second.hp<25)==T.area(j,i),"splash")
			check((d.hp>40)==(T.heal(j,i)>0),"healing")
			check((f._shield>0)==(T.shield(j,i)>0),"guard")
			f.special(i)
			check(not f._queued,"cooldown")
			d.uses[j*12+i]=2000
			check(T.rank(d,i)==4,"master")
		var hero=m.fresh("Test",j)
		var prev=m.stats(hero)
		hero.skill=1
		var stat=["defense","crit","mana","hp"][j]
		check(m.stats(hero)[stat]>prev[stat],"passive")
	u.screen="world"
	u.d=m.fresh("Klee",2)
	var d:Dictionary=u.d
	d.books=1
	u.travel(1,170)
	var off=d.duplicate(true)
	off.auto=true
	off.rules.fill(0)
	var base=off.duplicate(true)
	base.auto_skill=false
	m.rng.seed=83
	m.offline(off,180)
	m.rng.seed=83
	m.offline(base,180)
	check(off.kills==base.kills and off.mp==base.mp and off.hp==base.hp,"manual offline")
	var times=[0,0,0,0,0,0,0,0,0,0,0,0]
	d.rules.fill(0)
	check(T.pick(d,times,true,true,.2,true)==-1,"manual")
	for rule in range(2,6):
		d.rules[0]=rule
		check(T.pick(d,times,true,true,.2,true)==0,"positive")
		check((T.pick(d,times,false,false,1,false)==0)==(rule==2),"negative")
	var live=d.duplicate(true)
	live.auto=true
	live.rotate_skills=true
	live.rules.fill(2)
	var duel=Field.new()
	duel.setup(live,m,170)
	duel.target=duel.mobs[0]
	duel.target.hp=9999
	duel.tick(.1)
	check(duel.cast==live.bar[0] and live.next_skill==1,"live automatic rotation")
	duel.special(live.bar[2])
	for frame in 90:
		duel.tick(1.0/60)
		if not duel._queued: break
	check(live.next_skill==1 and duel.cast==live.bar[2],"manual does not move cursor")
	var cycle=d.duplicate(true)
	cycle.rules.fill(2)
	cycle.rotate_skills=true
	for n in 12:
		var picked=T.pick(cycle,times,false,false,1,false)
		check(picked==cycle.bar[n%6],"round robin")
		T.advance_rotation(cycle,picked)
	times[cycle.bar[0]]=1
	check(T.pick(cycle,times,false,false,1,false)==cycle.bar[1],"skip cooldown")
	times.fill(0)
	cycle.rules.fill(1)
	cycle.next_skill=4
	check(T.pick(cycle,times,false,false,.2,false)==3,"heal before rotation")
	cycle.rules.fill(2)
	cycle.auto=true
	cycle.next_skill=0
	cycle.hp=m.stats(cycle).hp
	cycle.mp=100
	m.offline(cycle,6)
	check(cycle.kills>0 and cycle.next_skill>0,"offline committed rotation")
	check(m.save(2,cycle) and m.load_slot(2).next_skill==cycle.next_skill,"rotation reload")
	d.rules.fill(1)
	check(T.pick(d,times,false,false,.2,false)==3,"heal before offense")
	check(T.pick(d,times,true,false,1,false)==11,"ultimate")
	d.mp=0
	check(T.pick(d,times,false,false,1,false)==5,"recover")
	d.mp=100
	for size in [Vector2i(711,320),Vector2i(640,577),Vector2i(640,594)]:
		u.w=size.x
		u.h=size.y
		u.mid=int(u.w/2)
		for inset in [8,50]:
			u.pad=inset
			await redraw()
			var count:=0
			for b in u.buttons:
				if b[1].begins_with("cast:"):
					count+=1
					for other in u.buttons:
						if other[1]!=b[1]: check(not b[0].intersects(other[0]),"HUD "+other[1])
			check(count==6,"six")
			await tap("bag")
			await tap("tech")
			await redraw()
			for i in u.buttons.size():
				check(Rect2(Vector2.ZERO,size).encloses(u.buttons[i][0]),"inside")
				for k in i: check(not u.buttons[i][0].intersects(u.buttons[k][0]),"collision")
			await tap("tech:pick10")
			await tap("tech:place2")
			check(d.bar[2]==10,"assign")
			await tap("tech:pick0")
			await tap("tech:place3")
			check(d.bar[3]==0 and d.bar.count(0)==1,"swap")
			await tap("tech:rule")
			await tap("close")
	u.action("automation")
	await tap("rotate_skills")
	check(d.rotate_skills and d.next_skill==0,"toggle on")
	await tap("rotate_skills")
	check(not d.rotate_skills,"toggle off")
	u.action("tech")
	u.action("tech:study")
	u.action("tech:learn")
	u.action("tech:rule")
	var saved=m.load_slot(1)
	check(saved.bar==d.bar and saved.rules==d.rules and saved.skill==1 and saved.books==0 and saved.points==0,"save")
	u.action("close")
	await tap("cast:10")
	u.field.tick(.3)
	check(T.uses(d,10)==1,"cast button")
	u.action("admin")
	u.action("adm:pocket2")
	check(u.d.rotate_skills and u.panel=="automation","lab rotation")
	u.action("leave_lab")
	check(not u.d.rotate_skills,"lab rotation isolated")
	u.music.shutdown()
	await create_timer(.3).timeout
	u.queue_free()
	await process_frame
	print("SKILLS checks=",checks," failures=",failures)
	quit(int(failures>0))
