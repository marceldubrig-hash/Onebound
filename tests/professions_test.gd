extends SceneTree
const Prof = preload("res://src/professions.gd")
var checks:=0
var failures:=0
func check(ok:bool,what:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: ",what)
func _initialize() -> void:
	var p:=Prof.new()
	var a:Dictionary = {"ore":31,"star_shards":3}
	var b:Dictionary = {}
	check(not p.start(a,"fake","one"),"invalid profession")
	check(p.start(a,"mining","one"),"start mining")
	check(not p.attempt_timing(),"timing early")
	check(p.advance(a,0.9).is_empty(),"partial no grant")
	check(p.start(a,"mining","one") and p.view(a).progress > 0.6,"same target preserves timing")
	check(p.attempt_timing() and not p.attempt_timing(),"good timing once")
	var first:=p.advance(a,0.35)
	check(first.amount==2 and first.first and first.bonus,"timed gather")
	check(a.ore==31 and a.star_shards==3,"legacy inventory untouched")
	var second:=p.advance(a,1.25)
	check(second.amount==1 and not second.first and not second.bonus,"repeat passive cycle")
	p.advance(a,500)
	check(p.view(a).level==2 and p.view(a).points==1 and p.view(a).progress==0.0,"level-up, point, capped frame award")
	check(p.view(b,"mining").level==1 and not b.has("professions"),"per hero progress")
	check(not p.spend_talent(a,"woodcutting","yield") and p.spend_talent(a,"mining","tempo"),"per job talent points")
	check(p.start(a,"woodcutting","tree") and p.view(a).tool=="basic_axe","switch equipment")
	p.advance(a,1.0)
	p.stop()
	check(p.advance(a,4.0).is_empty() and not a.professions.has("woodcutting"),"cancel pending wood")
	p.start(a,"woodcutting","tree")
	var wood:=p.advance(a,2.0)
	check(wood.amount==1 and wood.material=="wood" and a.professions.mining.level==2,"wood distinct")
	check(p.start(a,"mining","two") and p.view(a).duration < 1.25 and p.view(a).tool=="basic_pickaxe","tempo affects next cycle")
	var resumed:=Prof.new()
	var loaded:Dictionary = bytes_to_var(var_to_bytes(a))
	check(resumed.view(loaded,"mining").level==2 and resumed.view(loaded,"mining").talents.tempo==1 and not resumed.view(loaded).active,"save roundtrip and no stale timer")
	print("PROFESSIONS checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
