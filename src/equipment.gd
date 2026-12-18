extends RefCounted
# Per hero. Active IDs point into gear. Old scalar fields are the combat projections.
const RARITY=["Normal","Fein","Selten","Episch","Legendär","Mythisch"]
const COLORS=[Color("c0cedf"),Color("74dda5"),Color("73b9ff"),Color("d897ff"),Color("ffbb57"),Color("ff707f")]
const SLOTS=["weapon","armor","helm","boots","gloves","pendant","cape"]
const LABEL=["Waffe","Rüstung","Helm","Schuhe","Handschuhe","Schmuck","Umhang"]
const MATERIALS={"echoash":"Echoasche","opal":"Feueropal","salt":"Rosensalz","feather":"Sturmfeder","resin":"Baumharz","tin":"Mondzinn","silk":"Schilfseide","copper":"Morgenkupfer","ember":"Sternenglut","ore":"Erz","wood":"Bruchholz","crystals":"Sternsplitter","fish":"Fisch","runes":"Runen","books":"Technikbücher","pots":"Heiltränke","ward":"Siegel","anchor":"Anker"}
const ICONS={"echoash":"echoash","opal":"opal","salt":"salt","feather":"feather","resin":"resin","tin":"tin","silk":"silk","copper":"copper","ember":"ember","ore":"ore","wood":"wood","crystals":"star","fish":"fish","runes":"rune","books":"book","pots":"heal","ward":"ward","anchor":"anchor"}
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
	v+=extra(t)
	return v

const WORDS=["","Glut","Flut","Wurzel"]
const WORD_VALUES=[Vector3i.ZERO,Vector3i(5,0,0),Vector3i(0,4,0),Vector3i(0,0,24)]
const SETS=["Reise","Jade","Sonne"]
const SET_VALUES=[Vector3i(0,0,12),Vector3i(0,3,0),Vector3i(3,0,0)]

static func extra(t:Dictionary) -> Vector3i:
	var v:Vector3i=WORD_VALUES[t.get("word",0)]
	if t.slot!="weapon":
		v.y+=t.plus
		v.z+=4*t.rune
	return v

static func pieces(d:Dictionary,replace:Dictionary={}) -> Vector3i:
	var n:=Vector3i.ZERO
	for slot in SLOTS:
		if slot=="weapon": continue
		var t:Dictionary=replace if replace.get("slot")==slot else current(d,slot)
		if t and (t.family!=0 or t.plus>0): n[t.family]+=1
	return n

static func sets(n:Vector3i) -> Vector3i:
	var v:=Vector3i.ZERO
	for i in 3: v+=SET_VALUES[i]*int(n[i]/2.0)
	return v

static func compare(d:Dictionary,t:Dictionary) -> Vector3i:
	return values(t)-values(current(d,t.slot))+sets(pieces(d,t))-sets(pieces(d))

# Preserve the selected ID, even on a worn stack. The remainder keeps the drop key.
static func separate(d:Dictionary,t:Dictionary):
	if not t.has("roll"): return
	d.stacks.erase(t.roll)
	if t.count>1:
		var rest:=t.duplicate(true)
		d.serial+=1
		rest.id=d.serial
		rest.count-=1
		d.gear[rest.id]=rest
		d.stacks[t.roll]=rest.id
		t.count=1
	t.erase("roll")
	t.erase("autosell")

static func broken(d:Dictionary,t:Dictionary):
	d.gear.erase(t.id)
	if d.worn.get(t.slot)==t.id:
		if t.slot=="armor":
			d.worn.erase("armor")
			var replacement:=make(d,"armor",0,0)
			equip(d,replacement.id)
		else: remove(d,t.slot)
	if t.slot=="armor" and find_family(d,"armor",t.family).is_empty():
		d.armors &= ~(1<<t.family)

static func bonus(d:Dictionary) -> Vector3i:
	var total:=Vector3i.ZERO
	for id in d.get("worn",{}).values():
		var item:Dictionary=d.gear[id]
		total[item.stat]+=item.bonus
		total+=extra(item)
	return total+sets(pieces(d))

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
	t.erase("autosell")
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
		t.erase("autosell")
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

# Provisional gold per duplicate. Only unchanged ordinary loot stacks qualify.
static func sale_price(d:Dictionary,t:Dictionary) -> int:
	if not t.has("roll") or t.stored or t.rarity>2 or t.plus or t.rune: return 0
	if d.worn.get(t.slot)==t.id or d.stacks.get(t.roll)!=t.id: return 0
	for flag in ["locked","fav","unique","quest","first","title","word"]:
		if t.get(flag,false): return 0
	return 2+2*t.rarity+t.family

static func sell_extras(d:Dictionary,t:Dictionary,limit:int) -> int:
	var price:=sale_price(d,t)
	if price==0 or limit<=0 or t.count<=1: return 0
	var amount:=mini(limit,t.count-1)
	t.count-=amount
	d.gold+=amount*price
	return amount*price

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
	var suffix:=" +%d"%t.plus if t.plus else ""
	if t.has("title"): return t.title+suffix
	if t.slot=="armor" and t.family==0: return "Reisegewand"+suffix
	if t.slot=="armor" and t.family==2: return "Sonnenwacht"+suffix
	return FAMILIES[t.family]+PARTS[t.slot]+suffix

static func demo(d:Dictionary):
	migrate(d)
	for i in 3:
		for slot in ["weapon","armor"]:
			if find_family(d,slot,i).is_empty(): make(d,slot,i,i)
	d.weapons=7
	d.armors=7
	for i in 6:
		var key:="lab"+str(i)
		if not d.gear.has(d.stacks.get(key,0)):
			var item:=make(d,SLOTS[1+i],1+i%2,i,i%3,(i+2)*(4 if i%3==2 else 1))
			item.roll=key
			item.count=4
			d.stacks[key]=item.id
