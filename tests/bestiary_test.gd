extends SceneTree

const Model = preload("res://src/model.gd")
const Field = preload("res://src/field.gd")
var failures := 0

func expect(ok:bool, message:String) -> void:
	if not ok:
		print("FAIL: ",message)
		failures += 1

func _init() -> void:
	var model := Model.new()
	var old := model.fresh("Alt",0)
	old.bestiary[0] = 84
	var v := model.bestiary_entry(old,0)
	expect(v.kills == 84 and v.research == 3 and v.observed_kills == 0 and v.drops.ore == 0, "legacy kills are not fabricated drop history")
	var hero := model.fresh("Prüfung",0)
	var other := model.fresh("Zweiter Slot",0)
	var counts := {}
	var initial_gold:int = hero.gold
	model.rng.seed = 828
	model.kill(hero,0,counts)
	expect(hero.gold == initial_gold + counts.gold and counts.gold == 3, "one grant")
	v = model.bestiary_entry(hero,0)
	expect(v.kills == 1 and v.observed_kills == 1 and v.drops == counts and is_equal_approx(v.chances.ore,0.32), "live kill breakdown is the recorded drop")
	model.loot(hero,0,20)
	v = model.bestiary_entry(hero,0)
	expect(v.kills == 21 and v.observed_kills == 21 and v.research == 2 and v.next_research == 75, "batched payout records exactly once")
	expect(model.bestiary_entry(other,0).observed_kills == 0, "hero isolation")
	var field := Field.new()
	hero.zone = 3
	field.setup(hero,model,812)
	field.boss_spawn()
	var boss:Dictionary = {}
	for mob:Dictionary in field.mobs:
		if mob.id == 6:
			boss = mob
	expect(not boss.is_empty(),"boss present")
	if not boss.is_empty():
		initial_gold = hero.gold
		field._kill(boss)
		expect(field.drops.size() == 5 and field.rare_drop_serial == 1 and hero.gold == initial_gold + 95, "boss grants the baseline and publishes visual drops once")
		var gold:int = hero.gold
		field.tick(0.5)
		field.tick(0.5)
		expect(field.drops.is_empty() and hero.gold == gold,"animation expiry changes no payouts")
	print("Bestiary tests: ",failures," failures")
	quit(0 if failures == 0 else 1)
