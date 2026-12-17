extends SceneTree
# Uses the same scene, menu actions, and completed-cycle payout as the phone.
const Game = preload("res://main.tscn")
var failures: int = 0
var checks: int = 0
var app

func expect(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL: ", message)

func _initialize() -> void:
	call_deferred("_run")

func frames(seconds: float) -> void:
	for i in range(ceili(seconds*60)):
		app._process(1.0/60)

func _run() -> void:
	app = Game.instantiate()
	root.add_child(app)
	app.set_process(false)
	app.muted=true
	app.music.mute(true)
	app.screen="world"
	app.slot=1
	app.d=app.model.fresh("Ernteprobe",0)
	app.travel(4,103)
	var start: int = app.d.ore
	app.action("vein0")
	frames(1.86)
	expect(app.gathering.job=="mining","Path and proximity start mine")
	expect(app.d.ore==start,"First harvest not granted early")
	frames(1.26)
	expect(app.d.ore>=start+1 and app.d.crystals>=1,"First real mining cycle grants old recipe materials")
	var before_timing: int = app.d.ore
	for i in 180:
		if app.gathering.view(app.d).timing_open: break
		app._process(1.0/60)
	app.action("gather_beat")
	expect(app.gathering.view(app.d).timing_used,"Timing input reaches real gathering session")
	frames(app.gathering.duration-app.gathering.elapsed+.01)
	expect(app.d.ore>=before_timing+2,"Timing gives extra material without second payout")
	app.action("professions")
	var previous: int = app.d.ore
	frames(1.5)
	expect(app.d.ore==previous,"Modal pauses gathering")
	app.action("close")
	app.travel(0,200)
	expect(app.gathering.job.is_empty(),"Travel cancels prior order")
	app.action("wood_node0")
	frames(3.35)
	expect(int(app.d.get("wood",0))>=1,"Woodcutting in Aprikosenhain works")
	expect(app.gathering.view(app.d,"woodcutting").xp>0,"Separate woodcutting XP")
	app.action("jump")
	expect(app.gathering.job.is_empty(),"Alternate movement cancels gathering")
	expect(app.persist(),"Live state saves")
	var wood: int = int(app.d.get("wood",0))
	expect(app.model.load_slot(1).wood==wood,"Wood and progress survive reload")
	expect(app.model.load_slot(2).is_empty(),"No resources leak into unused slot")
	app.action("bestiary")
	var unknown: Dictionary = app.model.bestiary_entry(app.d,0)
	expect(unknown.kills==0,"Unknown creature starts undiscovered")
	app.model.kill(app.d,0)
	expect(app.model.bestiary_entry(app.d,0).observed_kills==1,"Actual game model records kill")
	app.action("beast:1")
	expect(app.bestiary_index==1 and app.panel=="bestiary","Bestiary navigation action works")
	app.action("admin")
	expect(app.lab,"Admin enters a detached test hero")
	app.action("adm:tab4")
	app.action("adm:prof1")
	expect(int(app.d.professions.woodcutting.points)>0,"Berufe admin grants talent points using test copy")
	app.action("adm:prof2")
	expect(app.model.bestiary_entry(app.d,0).observed_kills==2,"Lab real sample loot is recorded in test copy")
	app.action("adm:labor5")
	frames(3.0)
	expect(app.gathering.node_id=="3" and app.d.get("copper",0)>=2,"copper lab route")
	var copper_before:int=app.d.copper
	var ore_before:int=app.d.ore
	app.action("professions")
	app.action("gather_mine")
	app.action("smelt")
	expect(app.d.copper==copper_before-2 and app.d.ore==ore_before+10,"copper smelting")
	app.d.professions.mining.talents["yield"]=0
	app.action("close")
	frames(.2)
	expect(app.gathering.job=="" and app.d.copper==copper_before-2,"power loss stops mining")
	app.action("admin")
	app.action("leave_lab")
	expect(not app.d.has("copper"),"copper isolated")
	expect(not app.lab and app.model.bestiary_entry(app.d,0).observed_kills==1 and int(app.d.get("wood",0))==wood,"Leaving admin restores original bestiary and wood")
	app.music.shutdown()
	await create_timer(.3).timeout
	app.queue_free()
	await process_frame
	print("GATHER ROUTE ",checks," checks, failures ",failures)
	quit(0 if failures==0 else 1)
