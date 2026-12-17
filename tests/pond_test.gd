extends SceneTree
var u
var failures:=0
var checks:=0

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)

func _initialize():
	call_deferred("run")

func frames(n:int):
	for i in n: u._process(1.0/60)

func run():
	u=preload("res://main.tscn").instantiate()
	root.add_child(u)
	u.set_process(false)
	u.screen="world"
	u.d=u.model.fresh("Teich",1)
	u.travel(0,200)
	u.model.rng.seed=177
	u.action("professions")
	u.action("gather_fish")
	u.action("fish_book")
	u.action("bait")
	u.action("depth")
	u.action("pond")
	frames(180)
	check(u.gathering.job=="fishing" and u.d.get("fish",0)==0,"walk first")
	for i in 220:
		if u.gathering.view(u.d).timing_open: break
		frames(1)
	u.action("gather_beat")
	u.action("gather_beat")
	frames(90)
	check(u.d.fish==2,"one bonus")
	frames(204)
	check(u.d.fish==3,"automatic")
	check(u.persist(),"persist")
	var loaded=u.model.load_slot(1)
	check(loaded.catches==u.d.catches and loaded.depth==1 and loaded.bait==1,"records")
	for size in [Vector2i(711,320),Vector2i(640,594)]:
		u.w=size.x
		u.h=size.y
		u.mid=int(size.x/2)
		for p in ["","professions","fish_book","forge","bestiary","attributes"]:
			u.panel=p
			u.queue_redraw()
			await process_frame
			await process_frame
			var found=false
			for b in u.buttons:
				if b[1] in ["gather_beat","fish_book","pond","ward","anchor","beast:1","stat_2"]:
					check(Rect2(Vector2.ZERO,size).encloses(b[0]),"on screen "+b[1])
					found=true
			check(found,"controls "+p)
	u.action("admin")
	u.action("adm:lv5")
	u.action("attributes")
	u.action("stat_3")
	check(not u.d.has("attributes"),"preview only")
	u.action("assign")
	check(u.d.attributes[3]==1,"confirm")
	u.action("admin")
	u.action("adm:xp4")
	check(u.panel=="attributes" and u.attribute_pick==1,"lab cap scenario")
	u.queue_redraw()
	await process_frame
	await process_frame
	for b in u.buttons: check(b[1]!="assign","no ineffective confirmation")
	u.action("assign")
	check(u.d.attributes[1]==70 and u.model.free_attributes(u.d)==29,"cap protected")
	u.action("admin")
	u.action("adm:tab4")
	u.action("adm:labor4")
	frames(240)
	check(u.d.fish==4,"admin pond")
	u.action("admin")
	u.action("adm:tab1")
	u.action("adm:items0")
	for i in 3:
		u.action("adm:items"+str(i+3))
		u.action("adm:items0")
		u.model.Gear.equip(u.d,u.model.Gear.find_family(u.d,"weapon",2).id)
		u.action("adm:plus8")
		u.action("adm:forge4")
		check(u.d.plus==[0,7,8][i] and u.d.weapon==[0,2,2][i],"break protection")
		check(u.d.get("guard","")=="","single use")
	u.action("adm:forge3")
	check(u.d.plus==7,"downgrade")
	u.action("leave_lab")
	check(u.d.fish==3 and u.d.weapon==0 and u.d.smith==0 and not u.d.has("attributes"),"restore")
	var a=u.d.duplicate(true)
	a.gold=5000000
	a.ore=5000000
	var hits=0
	for i in 10000:
		a.plus=8
		u.model.forge(a)
		hits+=int(a.plus==9)
	check(hits>420 and hits<580,"5 percent")
	print("Seeded +9 successes ",hits," / 10000")
	for i in 200:
		a.plus=3
		u.model.forge(a)
		check(a.plus>=3,"safe miss")
	for i in 3:
		a.plus=i
		u.model.forge(a)
		check(a.plus==i+1,"safe upgrade")
	a.depth=2
	a.bait=2
	for i in 4000:
		u.Fish.land(a,{"amount":1},u.model.rng)
	check(a.catches.size()==4 and a.treasure>0 and a.anchor>0 and a.ward>0,"rare catches and treasure")
	u.music.mute(false)
	for target in [0,6,-1]:
		u.music.combat(target)
		for i in 120: u.music._process(1.0/60)
		check(u.music.pressure==float({0:1,6:2,-1:0}[target]),"audio transition")
	u.music.shutdown()
	await create_timer(.3).timeout
	u.queue_free()
	await process_frame
	print("POND checks=",checks," failures=",failures)
	quit(int(failures>0))
