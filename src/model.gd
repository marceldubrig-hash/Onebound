extends RefCounted

const B = preload("res://data/balance.gd")
const Store = preload("res://src/slot_store.gd")
const Offline = preload("res://src/offline.gd")
var store := Store.new()
var rng := RandomNumberGenerator.new()

func now() -> int:
	return int(Time.get_unix_time_from_system())

func fresh(nick:String,job:int) -> Dictionary:
	return {
		"nick":nick,"job":job,"female":false,"face":0,"skin":0,"hair":0,"color":0,"eyes":0,
		"weapon":0,"weapons":1,"helm":false,"cape":false,"crystals":0,"seams":0,"plus":0,"armor":0,"armors":1,"level":1,"xp":0,"hp":B.JOBS[job].hp,"mp":100,
		"gold":30,"ore":3,"pots":5,"kills":0,"zone":0,"quest":0,"boss":false,
		"auto":false,"auto_skill":true,"threshold":35,"priority":0,"avoid_boss":true,
		"played":0.0,"stamp":now(),"skill":0,"books":0,"rune":0,"runes":0,
		"points":0,"mastery":0,"pity":0,"smith":0,"mining":0,"workshop":0,
		"bestiary":[0,0,0,0,0,0,0],"affix":0,"revision":0
	}

func save(slot:int,d:Dictionary) -> bool:
	var committed := d.duplicate(true)
	committed.stamp = maxi(d.stamp,now())
	committed.revision = int(d.get("revision",0)) + 1
	if not store.write(slot,committed):
		return false
	d.stamp = committed.stamp
	d.revision = committed.revision
	return true

func load_slot(slot:int) -> Dictionary:
	var d := store.read(slot)
	if not d.is_empty():
		d.merge(fresh(d.nick,d.job),false)
	return d

func resume(slot:int,d:Dictionary) -> String:
	# A second callback may still hold the old preview. Always claim from disk.
	var committed := load_slot(slot)
	if committed.is_empty():
		return "Spielstand fehlt."
	var elapsed := now() - int(committed.stamp)
	var report := offline(committed,elapsed)
	if not save(slot,committed):
		return "Speichern fehlgeschlagen · keine Gutschrift"
	d.clear()
	d.merge(committed)
	return report

func offline(d:Dictionary,seconds:int) -> String:
	return Offline.simulate(self,d,seconds)

func enemy(id:int) -> Dictionary:
	return B.MOBS[id]

func stats(d:Dictionary) -> Dictionary:
	var j:Dictionary = B.JOBS[d.job]
	var n:int = d.level - 1
	return {
		"hp":j.hp + n*9,
		"atk":3*d.get("weapon",0)+j.atk + n*2 + d.plus*3 + d.rune*2 + d.affix + mini(10,floori(sqrt(d.mastery/50.0))),
		"delay":j.delay,"reach":j.reach,
		"need":B.XP_BASE + n*B.XP_LINEAR + n*n*B.XP_QUADRATIC,
		"defense":j.defense + floori(n/3.0) + 3*d.armor,
		"crit":j.crit,"hit":0.95
	}

func grant_xp(d:Dictionary,amount:int) -> void:
	d.xp += maxi(0,amount)
	while d.level < B.MAX_LEVEL:
		var need:int = stats(d).need
		if d.xp < need:
			break
		d.level += 1
		d.points += 1
		d.xp -= need
		d.hp = stats(d).hp
		d.mp = 100
	if d.level >= B.MAX_LEVEL:
		d.xp = 0

func xp_reward(d:Dictionary,id:int) -> int:
	var cap:int = B.XP_CAP[id]
	var remaining:int = cap - d.level
	if remaining <= 0:
		return 0
	var amount:int = enemy(id).xp
	if id != 6 and remaining <= B.XP_TAPER:
		amount = maxi(1,roundi(amount * float(remaining) / (B.XP_TAPER+1)))
	if remaining == 1:
		amount = mini(amount,stats(d).need-d.xp)
	return amount

func kill(d:Dictionary,id:int) -> int:
	var earned := xp_reward(d,id)
	loot(d,id,1)
	if earned > 0:
		grant_xp(d,earned)
	return earned

func loot(d:Dictionary,id:int,count:int) -> void:
	var mob := enemy(id)
	d.kills += count
	d.bestiary[id] += count
	d.mastery += count
	if id == 6:
		d.boss = true
	d.gold += mob.gold * count
	for i in count:
		if rng.randf() < mob.ore:
			d.ore += 1
		if rng.randf() < mob.book or id == 6:
			d.books += 1
		if rng.randf() < mob.rune or id == 6:
			d.runes += 1
		if rng.randf() < mob.gear or id == 6:
			d.armors |= 1 << mob.armor
			d.affix = maxi(d.affix,rng.randi_range(1,3))

func forge_cost(d:Dictionary) -> Dictionary:
	if d.plus >= 9:
		return {"gold":0,"ore":0,"chance":0.0}
	var chance:float = B.FORGE[d.plus]
	if d.pity >= B.MAX_FAILS:
		chance = 1.0
	return {"gold":10*(d.plus+1),"ore":1+floori(d.plus/2.0),"chance":chance}

func forge(d:Dictionary,forced:int=0) -> String:
	if d.plus >= 9:
		return "Maximum +9"
	var cost := forge_cost(d)
	if d.gold < cost.gold or d.ore < cost.ore:
		return "Fehlt noch · Preis %d Gold, %d Erz" % [cost.gold,cost.ore]
	d.gold -= cost.gold
	d.ore -= cost.ore
	d.smith += 1
	if forced > 0 or (forced == 0 and (cost.chance >= 1.0 or rng.randf() < cost.chance)):
		d.plus += 1
		d.pity = 0
		return "Erfolg · Waffe +%d" % d.plus
	d.pity += 1
	return "Daneben · +%d bleibt · Schutz %d/%d" % [d.plus,mini(d.pity,B.MAX_FAILS),B.MAX_FAILS]
