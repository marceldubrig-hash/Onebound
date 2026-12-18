extends RefCounted

const Tech=preload("res://src/techniques.gd")
const Gear=preload("res://src/equipment.gd")
var last_gear:Dictionary={}
const B = preload("res://data/balance.gd")
const Store = preload("res://src/slot_store.gd")
const Offline = preload("res://src/offline.gd")
var store := Store.new()
var rng := RandomNumberGenerator.new()

func now() -> int:
	return int(Time.get_unix_time_from_system())

func fresh(nick:String,job:int) -> Dictionary:
	var ledger:=[]
	ledger.resize(BESTIARY_IDS.size())
	ledger.fill(0)
	return {
		"nick":nick,"job":job,"female":false,"face":0,"skin":0,"hair":0,"color":0,"eyes":0,
		"weapon":0,"weapons":1,"helm":false,"cape":false,"crystals":0,"seams":0,"plus":0,"armor":0,"armors":1,"level":1,"xp":0,"hp":B.JOBS[job].hp,"mp":100,
		"gold":30,"ore":3,"pots":5,"kills":0,"zone":0,"quest":0,"boss":false,
		"auto":false,"auto_skill":true,"threshold":35,"priority":0,"avoid_boss":true,
		"played":0.0,"stamp":now(),"skill":0,"books":0,"rune":0,"runes":0,
		"points":0,"mastery":0,"pity":0,"smith":0,"mining":0,"workshop":0,
		"bestiary":ledger,"affix":0,"revision":0
	}

func save(slot:int,d:Dictionary) -> bool:
	Gear.migrate(d)
	Gear.sync_weapon(d)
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
		while d.bestiary.size()<BESTIARY_IDS.size(): d.bestiary.append(0)
		Gear.migrate(d)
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
	var bonus:=Gear.bonus(d)
	var trained:=Tech.passive(d)
	if trained and d.job==0: bonus.y+=1
	if trained and d.job==3: bonus.z+=12
	var a:Array=d.get("attributes",[0,0,0,0,0,0])
	return {
		"hp":j.hp + bonus.z + n*9 + a[3]*4,
		"atk":3*d.get("weapon",0)+j.atk + bonus.x + a[0] + n*2 + d.plus*3 + d.rune*2 + d.affix + mini(10,floori(sqrt(d.mastery/50.0))),
		"delay":j.delay/(1.0+minf(0.35,a[1]*.005)),"reach":j.reach,
		"need":B.XP_BASE + n*B.XP_LINEAR + n*n*B.XP_QUADRATIC,
		"defense":j.defense + bonus.y + floori(n/3.0) + 3*d.armor,
		"spell":1.0+a[2]*.02,"mana":4.0+a[4]*.1+(1 if trained and d.job==2 else 0),"crit":minf(0.60,j.crit+a[5]*.004+(.03 if trained and d.job==1 else 0)),"hit":0.95
	}

func free_attributes(d:Dictionary) -> int:
	var left:int=mini(99,d.level-1)
	for value in d.get("attributes",[]): left-=int(value)
	return maxi(0,left)

const ATTRIBUTE_STATS=["atk","delay","spell","hp","mana","crit"]

# Preview only the changed array. Never copy thousands of inventory entries per frame.
func attribute_preview(d:Dictionary,index:int) -> Dictionary:
	if index not in range(6): return {}
	var trial:=d.duplicate()
	trial.attributes=d.get("attributes",[0,0,0,0,0,0]).duplicate()
	trial.attributes[index]+=1
	var field:String=ATTRIBUTE_STATS[index]
	var before:float=stats(d)[field]
	var after:float=stats(trial)[field]
	return {"before":before,"after":after,"capped":is_equal_approx(before,after)}

func assign(d:Dictionary,index:int) -> bool:
	if index not in range(6) or free_attributes(d)==0: return false
	if attribute_preview(d,index).capped: return false
	if not d.has("attributes"): d.attributes=[0,0,0,0,0,0]
	d.attributes[index]+=1
	if index==3 and d.hp>0: d.hp=mini(stats(d).hp,d.hp+4)
	return true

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

const BESTIARY_IDS := ["blattmops","glutspatz","brueckenkrabbe","nebelkarpfen","siegelgeist","glockenfuchs","torwaechter_ko","halmhuepfer","dochtmotte","zapfenkauz","sturmwimpel","solemolch","salzqualle","russwidder","chorlicht"]
const HABITATS=[1,1,2,2,3,3,3,7,7,10,10,12,12,14,14]
const RESEARCH_STEPS := [5,20,75]
const REGIONAL=["silk","feather","salt","echoash"]
const LOOT_KEYS := ["gold","ore","books","runes","armor","silk","feather","salt","echoash"]

func research_multiplier(d:Dictionary,id:int) -> float:
	var bonus:=0
	for step in RESEARCH_STEPS:
		if d.bestiary[id]>=step: bonus+=2
	return 1.0+bonus*0.01

func bestiary_entry(d:Dictionary,id:int) -> Dictionary:
	if id < 0 or id >= BESTIARY_IDS.size():
		return {}
	var key:String = BESTIARY_IDS[id]
	var record:Dictionary = d.get("bestiary_ledger",{}).get(key,{})
	var mob := enemy(id)
	var kills:int = maxi(0,int(d.bestiary[id]))
	var rank := 0
	for step in RESEARCH_STEPS:
		if kills >= step:
			rank += 1
	var counts := {}
	for item in LOOT_KEYS:
		if item in REGIONAL and not mob.has(item): continue
		counts[item] = int(record.get(item,0))
	return {"id":key,"name":mob.name,"kills":kills,
		"observed_kills":int(record.get("observed_kills",0)), "drops":counts,
		"chances":{"echoash":mob.get("echoash",0.0),"salt":mob.get("salt",0.0),"feather":mob.get("feather",0.0),"silk":mob.get("silk",0.0),"gold":1.0,"ore":mob.ore,"books":1.0 if id == 6 else mob.book,
			"runes":1.0 if id == 6 else mob.rune,"armor":1.0 if id == 6 else mob.gear},
		"research":rank,"next_research":RESEARCH_STEPS[rank] if rank < RESEARCH_STEPS.size() else 0}

func kill(d:Dictionary,id:int,breakdown:Dictionary={}) -> int:
	var earned := xp_reward(d,id)
	breakdown.merge(loot(d,id,1),true)
	if earned > 0:
		grant_xp(d,earned)
	return earned

func loot(d:Dictionary,id:int,count:int) -> Dictionary:
	Gear.migrate(d)
	last_gear={}
	var mob := enemy(id)
	var result := {"gold":mob.gold * count,"ore":0,"books":0,"runes":0,"armor":0}
	if count <= 0:
		result.gold = 0
		return result
	var regional:=""
	for key in REGIONAL:
		if mob.has(key):
			regional=key
			result[key]=0
			break
	d.kills += count
	d.bestiary[id] += count
	d.mastery += count
	if id == 6:
		d.boss = true
		d.ember=d.get("ember",0)+count
	d.gold += result.gold
	for i in count:
		if regional!="" and rng.randf()<mob[regional]:
			result[regional]+=1
			d[regional]=d.get(regional,0)+1
		if rng.randf() < mob.ore:
			d.ore += 1
			result.ore += 1
		if rng.randf() < mob.book or id == 6:
			d.books += 1
			result.books += 1
		if rng.randf() < mob.rune or id == 6:
			d.runes += 1
			result.runes += 1
		if rng.randf() < mob.gear or id == 6:
			last_gear=Gear.drop(d,mob.armor,id==6,rng)
			if id!=6 and last_gear.rarity>=3: d.ember=d.get("ember",0)+1
			result.armor += 1
			if last_gear.get("autosell",false):
				var proceeds:=Gear.sell_extras(d,last_gear,1)
				if proceeds>0:
					result["sold"]=result.get("sold",0)+1
					result["sale_gold"]=result.get("sale_gold",0)+proceeds
	var ledger:Dictionary = d.get("bestiary_ledger",{})
	var key:String = BESTIARY_IDS[id]
	var row:Dictionary = ledger.get(key,{})
	row["observed_kills"] = int(row.get("observed_kills",0)) + count
	for item in LOOT_KEYS:
		if not result.has(item): continue
		row[item] = int(row.get(item,0)) + int(result[item])
	ledger[key] = row
	d["bestiary_ledger"] = ledger
	return result

func forge_cost(d:Dictionary) -> Dictionary:
	if d.plus >= 9:
		return {"gold":0,"ore":0,"chance":0.0}
	var chance:float = B.FORGE[d.plus]
	if d.plus in range(3,8):
		chance+=mini(5,int(d.smith/12.0))*0.01
	return {"gold":10*(d.plus+1),"ore":1+floori(d.plus/2.0),"chance":chance}

func forge_outcome(plus:int,chance:float,roll:int) -> int:
	if roll<roundi(chance*100): return 1
	if roll>=100-B.BREAK_RISK[plus]: return -3
	if plus>=4 and roll>=100-B.BREAK_RISK[plus]-20: return -2
	return -1

func risk_text(plus:int,guard:String) -> String:
	if plus<4 or plus>=9: return "Kein Stufenverlust"
	if guard=="anchor": return "Anker schützt vor Bruch und Abstufung"
	var risk:int=B.BREAK_RISK[plus]
	if guard=="ward": return "Mit Siegel · %d %% Abstufung · kein Bruch"%(20+risk)
	return "20 %% Abstufung · %d %% Bruch"%risk

func clear_spent_guard(d:Dictionary):
	for field in ["guard","tool_guard"]:
		var key:String=d.get(field,"")
		if key in ["ward","anchor"] and d.get(key,0)==0: d[field]=""

# Forced outcomes are selected by the isolated laboratory only.
func forge(d:Dictionary,forced:int=0) -> String:
	if not d.has("job"): return _roll(d,forced)
	if not d.has("gear"):
		var trial:=d.duplicate(true)
		Gear.migrate(trial)
		var message:=forge(trial,forced)
		if trial.smith!=d.smith: d.merge(trial,true)
		return message
	if Gear.current(d,"weapon").locked: return "Waffe gesperrt · im Beutel entsperren"
	var before:int=d.smith
	var result:=_roll(d,forced)
	if d.smith!=before:
		Gear.sync_weapon(d)
		clear_spent_guard(d)
		d.hp=mini(d.hp,stats(d).hp)
	return result

func _roll(d:Dictionary,forced:int) -> String:
	if d.plus >= 9: return "Maximum +9"
	var cost := forge_cost(d)
	if d.gold < cost.gold or d.ore < cost.ore:
		return "Fehlt noch · Preis %d Gold, %d Erz" % [cost.gold,cost.ore]
	var guard:String=d.get("guard","")
	if guard!="" and (guard not in ["anchor","ward"] or d.get(guard,0)<=0):
		return "Schutz fehlt · Auswahl ändern"
	d.gold-=cost.gold
	d.ore-=cost.ore
	d.smith+=1
	var outcome:=forced
	if outcome==0:
		outcome=forge_outcome(d.plus,cost.chance,rng.randi_range(0,99))
	if outcome==1:
		d.plus+=1
		d.pity=0
		return "Erfolg · Waffe +%d"%d.plus
	d.pity+=1
	if outcome==-1: return "Daneben · +%d bleibt"%d.plus
	if guard=="anchor" or (guard=="ward" and outcome==-3):
		d[guard]-=1
		d.guard=""
		if guard=="anchor": return "Anker verbraucht · +%d bleibt"%d.plus
		d.plus=maxi(0,d.plus-1)
		return "Siegel verbraucht · Bruch verhindert · +%d"%d.plus
	if outcome==-2:
		d.plus=maxi(0,d.plus-1)
		return "Abgestuft auf +%d"%d.plus
	# A broken starter is replaced by a bare starter, so combat remains possible.
	d.weapons=(d.weapons & ~(1<<d.weapon)) | 1
	if d.has("gear"):
		Gear.break_weapon(d)
		return "Bruch · Ersatzwaffe +%d angelegt"%d.plus
	d.weapon=0
	d.plus=0
	return "Bruch"

# Roll clothing with the same risk table, without ever projecting it onto the weapon.
func temper(d:Dictionary,t:Dictionary,forced:int=0) -> String:
	if t.is_empty() or not is_same(d.gear.get(t.id),t) or t.stored or t.locked: return "Teil nicht verfügbar oder gesperrt"
	if t.slot=="weapon":
		if d.worn.weapon!=t.id: return "Waffe zuerst anlegen"
		return forge(d,forced)
	var trial:={"plus":t.plus,"weapon":1,"weapons":3}
	for key in ["gold","ore","smith","pity","guard","anchor","ward"]:
		trial[key]=d.get(key,"" if key=="guard" else 0)
	var result:=_roll(trial,forced)
	if trial.smith==d.smith: return result
	for key in ["gold","ore","smith","pity","guard","anchor","ward"]: d[key]=trial[key]
	clear_spent_guard(d)
	if trial.weapons!=3:
		Gear.separate(d,t)
		Gear.broken(d,t)
		d.hp=mini(d.hp,stats(d).hp)
		return "Bruch · ein Teil verloren"
	if trial.plus!=t.plus:
		Gear.separate(d,t)
		t.plus=trial.plus
		d.hp=mini(d.hp,stats(d).hp)
	return result.replace("Waffe",Gear.LABEL[Gear.SLOTS.find(t.slot)])
