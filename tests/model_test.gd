extends SceneTree

const Model = preload("res://src/model.gd")
var model = Model.new()
var checks := 0
var failures := 0

func expect(value:bool,label:String):
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL ",label)

func _initialize():
	model.store.root = "user://qa_" + str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(model.store.root)
	model.rng.seed = 1234
	for slot in [1,2,3]:
		var d:Dictionary = model.fresh("Held %d"%slot,slot-1)
		d.gold = 10*slot
		expect(model.save(slot,d),"save slot")
		d.gold = 0
		d.bestiary[1] = 77
	for slot in [1,2,3]:
		var d:Dictionary = model.load_slot(slot)
		expect(d.gold == 10*slot and d.bestiary[1] == 0,"slot isolation")
	expect(not model.save(4,model.fresh("X",1)),"no fourth slot")
	var f := FileAccess.open(model.store.path(1),FileAccess.WRITE)
	f.store_string("broken")
	f.close()
	expect(model.load_slot(1).gold == 10,"mirrored save")
	var legacy := var_to_bytes({"slot":3,"version":1,"hero":{"nick":"Alt","job":1,"coins":103}})
	# Inject both historical copies; a newer valid backup must win over an older primary.
	model.store.replace(model.store.path(3),legacy,3)
	model.store.replace(model.store.path(3)+".bak",legacy,3)
	var old:Dictionary = model.load_slot(3)
	expect(old.gold == 103 and old.skill == 0,"migration")
	var a:Dictionary = model.fresh("Lu",3)
	a.gold = 0
	model.forge(a)
	expect(a.smith == 0 and a.ore == 3,"insufficient resources")
	a.gold = 5000
	a.ore = 5000
	for i in 8:
		model.forge(a,1)
		expect(a.plus == i+1,"every upgrade tier")
	for i in 3:
		model.forge(a,-1)
	expect(a.pity == 3 and a.plus == 8 and model.forge_cost(a).chance == 0.05,"no pity override")
	model.forge(a,1)
	var balance:int = a.gold
	model.forge(a)
	expect(a.plus == 9 and a.gold == balance and a.pity == 0,"cap")
	model.kill(a,6)
	expect(a.boss and a.books == 1 and a.runes == 1 and a.armors & 4,"boss loot")
	model.grant_xp(a,99999999)
	expect(a.level == 100 and a.xp == 0 and a.points == 99,"level cap")
	var b:Dictionary = model.fresh("Ba",0)
	model.offline(b,4500)
	expect(b.kills == 0,"no passive unlock")
	b.auto = true
	b.zone = 1
	b.stamp -= 1800
	model.store.write(2,b)
	var stale:Dictionary = b.duplicate(true)
	print(model.resume(2,b))
	expect(b.kills > 0 and not b.boss,"offline gains")
	model.resume(2,stale)
	expect(stale.kills == b.kills and stale.gold == b.gold,"no duplicate rewards")
	model.offline(b,-1000)
	expect(stale.kills == b.kills,"clock rollback")
	var weak:Dictionary = model.fresh("En",0)
	weak.zone = 3
	weak.auto = true
	weak.hp = 1
	model.offline(weak,7200)
	expect(weak.kills == 0,"lethal risk")
	var c:Dictionary = model.fresh("Te",1)
	c.auto = true
	c.zone = 1
	var other:Dictionary = c.duplicate(true)
	var t := Time.get_ticks_msec()
	model.rng.seed = 44
	var result:String = model.offline(c,72*3600)
	print(result)
	expect(c.level == 12 and c.xp == 0 and result.contains("2453 EP"),"batched XP accounting")
	print("72h ms=",Time.get_ticks_msec()-t)
	model.rng.seed = 44
	model.offline(other,900000)
	expect(other.kills == c.kills and other.ore == c.ore,"72h limit")
	# Identical drops with and without automatic sales must balance exactly.
	var seller=c.duplicate(true)
	var control=c.duplicate(true)
	for piece in seller.gear.values():
		if model.Gear.sale_price(seller,piece)>0: piece.autosell=true
	model.rng.seed=123
	model.offline(seller,72*3600)
	model.rng.seed=123
	model.offline(control,72*3600)
	var proceeds:=0
	for piece in seller.gear.values():
		if not piece.get("autosell",false): continue
		var units:int=control.gear[piece.id].count-piece.count
		expect(piece.count==c.gear[piece.id].count and units>=0,"only new duplicates sold")
		proceeds+=units*model.Gear.sale_price(seller,piece)
	expect(proceeds>0 and seller.gold==control.gold+proceeds,"offline sales exact")
	expect(seller.kills==control.kills and seller.bestiary_ledger==control.bestiary_ledger,"drops still counted")
	for id in range(6):
		var cap:int = [12,12,18,18,25,25][id]
		var test:Dictionary = model.fresh("Jin",1)
		test.level = cap - 5
		var previous:int = model.xp_reward(test,id)
		for j in 4:
			test.level += 1
			var earned:int = model.xp_reward(test,id)
			expect(earned > 0 and earned < previous,"XP taper")
			previous = earned
		test.xp = model.stats(test).need-1
		expect(model.kill(test,id)==1 and test.level==cap and test.xp==0,"no XP overshoot")
		var before:int = test.gold
		expect(model.kill(test,id)==0 and test.gold>before,"loot at farm limit")
	var endgame:Dictionary = model.fresh("Ko",3)
	endgame.level = 25
	expect(model.kill(endgame,6)==320,"boss XP beyond zone cap")
	endgame.level = 99
	endgame.xp = model.stats(endgame).need-2
	expect(model.kill(endgame,6)==2 and endgame.level==100,"boss into level 100")
	expect(model.kill(endgame,6)==0,"level 100 XP")
	var close:Dictionary = model.fresh("Pao",0)
	close.auto = true
	close.zone = 1
	close.auto_skill = false
	close.level = 11
	close.hp = 1
	close.pots = 0
	model.offline(close,3600)
	expect(close.kills==1,"melee follow-up costs health even on weak foes")
	for file in DirAccess.get_files_at(model.store.root):
		DirAccess.remove_absolute(model.store.root.path_join(file))
	DirAccess.remove_absolute(model.store.root)
	print("MODEL checks=",checks," failures=",failures)
	quit(1 if failures else 0)
