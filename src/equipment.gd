extends RefCounted
# Per hero. Active IDs point into gear. Old scalar fields are the combat projections.
const RARITY=["Normal","Fein","Selten","Episch","Legendär","Mythisch"]
const COLORS=[Color("c0cedf"),Color("74dda5"),Color("73b9ff"),Color("d897ff"),Color("ffbb57"),Color("ff707f")]
const SLOTS=["weapon","armor","helm","boots","gloves","pendant","cape"]
const LABEL=["Waffe","Rüstung","Helm","Schuhe","Handschuhe","Schmuck","Umhang"]
const MATERIALS={"ore":"Erz","wood":"Bruchholz","crystals":"Sternsplitter","fish":"Fisch","runes":"Runen","books":"Technikbücher","pots":"Heiltränke","ward":"Siegel","anchor":"Anker"}
const ICONS={"ore":"ore","wood":"wood","crystals":"star","fish":"fish","runes":"rune","books":"book","pots":"heal","ward":"ward","anchor":"anchor"}
const FAMILIES=["Reise","Jade","Sonnen"]
const PARTS={"armor":"panzer","helm":"helm","boots":"stiefel","gloves":"handschuhe","pendant":"amulett","cape":"umhang"}

static func make(d:Dictionary,slot:String,family:int,rarity:int,stat:int=0,bonus:int=0) -> Dictionary:
	d.serial+=1
	var item:Dictionary={"id":d.serial,"slot":slot,"family":family,"rarity":rarity,
		"stat":stat,"bonus":bonus,"plus":0,"rune":0,"count":1,"locked":false,"fav":false,"stored":false}
	d.gear[item.id]=item
	return item

static func current(d:Dictionary,slot:String) -> Dictionary:
	return d.get("gear",{}).get(d.get("worn",{}).get(slot,0),{})

static func find_family(d:Dictionary,slot:String,family:int) -> Dictionary:
	for t:Dictionary in d.gear.values():
		if t.slot==slot and t.family==family: return t
	return {}

static func migrate(d:Dictionary):
	if d.has("gear"): return
	d.gear={}
	d.worn={}
	d.serial=0
	d.vault={}
	d.stacks={}
	for slot in ["weapon","armor"]:
		var mask:int=d[slot+"s"] | 1 | (1<<d[slot])
		d[slot+"s"]=mask
		for i in 3:
			if not (mask & (1<<i)): continue
			var t:=make(d,slot,i,i)
			if i==d[slot]:
				d.worn[slot]=t.id
				if slot=="weapon":
					t.plus=d.plus
					t.rune=d.rune
	for slot in ["helm","cape"]:
		var t:=make(d,slot,0,0)
		if d[slot]: d.worn[slot]=t.id

static func values(t:Dictionary) -> Vector3i:
	if t.is_empty(): return Vector3i.ZERO
	var v:=Vector3i.ZERO
	if t.slot=="weapon": v.x=3*t.family+3*t.plus+2*t.rune
	elif t.slot=="armor": v.y=3*t.family
	v[t.stat]+=t.bonus
	return v

static func bonus(d:Dictionary) -> Vector3i:
	var total:=Vector3i.ZERO
	for id in d.get("worn",{}).values():
		var item:Dictionary=d.gear[id]
		total[item.stat]+=item.bonus
	return total

static func sync_weapon(d:Dictionary):
	var item:=current(d,"weapon")
	if item.is_empty(): return
	item.plus=d.plus
	item.rune=d.rune

static func equip(d:Dictionary,id:int) -> bool:
	var t:Dictionary=d.gear.get(id,{})
	if t.is_empty() or t.stored: return false
	var slot:String=t.slot
	if slot=="weapon":
		sync_weapon(d)
		d.weapon=t.family
		d.plus=t.plus
		d.rune=t.rune
	elif slot=="armor": d.armor=t.family
	elif slot in ["helm","cape"]: d[slot]=true
	d.worn[slot]=id
	return true

static func remove(d:Dictionary,slot:String) -> bool:
	if slot in ["weapon","armor"] or not d.worn.has(slot): return false
	d.worn.erase(slot)
	if slot in ["helm","cape"]: d[slot]=false
	return true

static func move_item(d:Dictionary,id:int) -> bool:
	var t:Dictionary=d.gear.get(id,{})
	if t.is_empty() or d.worn.get(t.slot)==id or t.locked: return false
	# Keep one entry per matching roll in each location. An incoming drop
	# never disappears into a previously stored stack.
	if t.has("roll"):
		var src:String=("vault/" if t.stored else "")+t.roll
		var dest:String=("" if t.stored else "vault/")+t.roll
		var other:Dictionary=d.gear.get(d.stacks.get(dest,0),{})
		if other.get("locked",false): return false
		d.stacks.erase(src)
		if other:
			other.count+=t.count
			other.fav=other.fav or t.fav
			d.gear.erase(id)
			return true
		d.stacks[dest]=id
	t.stored=not t.stored
	return true

static func move_stack(d:Dictionary,key:String,withdraw:bool) -> bool:
	if not MATERIALS.has(key): return false
	var src:Dictionary=d.vault if withdraw else d
	var dest:Dictionary=d if withdraw else d.vault
	var count:int=src.get(key,0)
	if count<=0: return false
	dest[key]=int(dest.get(key,0))+count
	src[key]=0
	if not withdraw and key in ["ward","anchor"]:
		for field in ["guard","tool_guard"]:
			if d.get(field,"")==key: d[field]=""
	return true

static func break_weapon(d:Dictionary):
	var id:int=d.worn.weapon
	d.gear.erase(id)
	d.worn.erase("weapon")
	var fallback:=find_family(d,"weapon",0)
	if fallback.is_empty(): fallback=make(d,"weapon",0,0)
	fallback.stored=false
	equip(d,fallback.id)

static func drop(d:Dictionary,family:int,boss:bool,rng:RandomNumberGenerator) -> Dictionary:
	# Equal unworn variants share one row, so long offline runs stay bounded.
	var roll:=rng.randi_range(0,9999)
	var rarity:=5 if roll<2 else (4 if roll<42 else (3 if roll<350 else (2 if roll<1700 else (1 if roll<5100 else 0))))
	if boss: rarity=maxi(2,rarity)
	var slot:String=SLOTS[rng.randi_range(1,5)]
	if (d.armors & (1<<family))==0: slot="armor"
	var stat:=rng.randi_range(0,2)
	var value: int=(rarity+1+rng.randi_range(0,2))*(4 if stat==2 else 1)
	var key:="%s/%d/%d/%d/%d"%[slot,family,rarity,stat,value]
	var item:Dictionary=d.gear.get(d.stacks.get(key,0),{})
	if item.is_empty():
		item=make(d,slot,family,rarity,stat,value)
		item.roll=key
		d.stacks[key]=item.id
	else: item.count+=1
	if slot=="armor": d.armors|=1<<family
	return item

static func label(t:Dictionary,arms:Array) -> String:
	if t.slot=="weapon": return arms[t.family]+" +"+str(t.plus)
	if t.slot=="armor" and t.family==0: return "Reisegewand"
	if t.slot=="armor" and t.family==2: return "Sonnenwacht"
	return FAMILIES[t.family]+PARTS[t.slot]

static func demo(d:Dictionary):
	migrate(d)
	for i in 3:
		for slot in ["weapon","armor"]:
			if find_family(d,slot,i).is_empty(): make(d,slot,i,i)
	d.weapons=7
	d.armors=7
	for i in 6:
		var key:="lab"+str(i)
		if not d.stacks.has(key):
			var item:=make(d,SLOTS[1+i],1+i%2,i,i%3,(i+2)*(4 if i%3==2 else 1))
			d.stacks[key]=item.id
