extends SceneTree
const Bench=preload("res://src/workbench.gd")
var checks:=0
var failures:=0
var u

func _initialize():
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)

func render():
	u.queue_redraw()
	await process_frame
	await process_frame

func run():
	u=preload("res://main.tscn").instantiate()
	root.add_child(u)
	u.screen="world"
	u.d=u.model.fresh("Bao",1)
	u.model.rng.seed=1234
	u.travel(0,200)
	u.set_process(false)
	u.action("tools")
	u.action("bench_craft")
	check(u.d.ore==3 and Bench.active(u.d,"mining").is_empty(),"no partial payment")
	u.action("admin")
	u.action("adm:tab4")
	u.action("adm:bench0")
	for i in 3:
		u.action("adm:bench"+str(i+1))
		check(u.panel=="tools","direct admin entry")
		await render()
		var job:String=u.profession_tab
		var wood:int=u.d.wood
		var ore:int=u.d.ore
		u.action("bench_craft")
		u.action("bench_craft")
		var t:=Bench.active(u.d,job)
		check(u.d.wood==wood-5 and u.d.ore==ore-4 and t.tier>=1,"single payment")
		var old_speed:float=t.speed_bonus
		var old_yield:int=t.yield_bonus
		var runes:int=u.d.runes
		await render()
		u.action("bench_wind" if i==0 else "bench_yield")
		u.action("bench_wind")
		check(u.d.runes==runes-1,"single socket")
		check(is_equal_approx(t.speed_bonus,old_speed+.10) if i==0 else t.yield_bonus==old_yield+1,"active rune")
		for j in 3: u.action("bench_upgrade")
		check(t.plus==3 and u.d.plus==0,"separate upgrades")
		Bench.upgrade(u.d,job,u.model,1)
		await render()
		var snapshot:Dictionary=u.d.duplicate(true)
		u.action("bench_upgrade")
		check(u.bench_confirm and u.d==snapshot,"tool risk requires confirmation")
		await render()
		u.action("bench_anchor")
		check(not u.bench_confirm,"guard cancels pending risk")
		Bench.upgrade(u.d,job,u.model,-3)
		check(t.plus==4 and u.d.tool_guard=="","anchor")
		u.action("bench_ward")
		Bench.upgrade(u.d,job,u.model,-3)
		check(t.plus==3,"ward")
		for j in 6: Bench.upgrade(u.d,job,u.model,1)
		await render()
		check(t.plus==9 and t.yield_bonus>=1,"maximum")
		var gold:int=u.d.gold
		u.action("bench_upgrade")
		check(gold==u.d.gold,"cap free")
		Bench.upgrade(u.d,job,u.model,-2)
		t.plus=8
		Bench.upgrade(u.d,job,u.model,-3)
		check(Bench.active(u.d,job).is_empty() and u.d.weapons==1,"safe replacement")
		u.action("admin")
	u.action("leave_lab")
	check(u.d.ore==3 and not u.d.has("tool_serial"),"lab separation")
	u.d.wood=30
	u.d.ore=30
	u.d.runes=1
	u.action("wood_node0")
	for i in 100: u._process(1.0/60)
	var duration:float=u.gathering.duration
	var phase:float=u.gathering.elapsed/duration
	u.action("professions")
	u.action("gather_wood")
	u.action("tools")
	u.action("bench_craft")
	u.action("bench_yield")
	check(duration>u.gathering.duration and is_equal_approx(phase,u.gathering.elapsed/u.gathering.duration),"retime")
	u.action("close")
	var saved=u.model.load_slot(1)
	check(Bench.active(saved,"woodcutting").socket==2 and Bench.active(saved,"mining").is_empty(),"reload")
	var online=saved.duplicate(true)
	var p=preload("res://src/professions.gd").new()
	p.start(online,"woodcutting","0")
	for i in floori(85/p.duration): online.wood+=p.advance(online,p.duration).amount
	u.model.offline(saved,100)
	check(saved.wood==online.wood and saved.professions==online.professions,"offline parity")
	u.music.shutdown()
	await create_timer(.3).timeout
	u.queue_free()
	await process_frame
	print("WORKBENCH checks=",checks," failures=",failures)
	quit(int(failures>0))
