extends RefCounted
# Map ids remain stable for 0.1.1 saves. Entries are ordered west to east.
# Stable IDs. Edges are explicit, independent of atlas display order.
const GORGE=5
const FORD=6
const REEDS=7
const VAULT=8
const RIDGE=9
const WIND=10
const RAIN=11
const SALT=12
const BRANCH_KEYS=["ridge_gate","ford_gate","rain_gate"]
const TREES=[322,738,956,218,516,874]
const TIN=6
const EMBER=13
const CHOIR=14
const OPAL=8
static func branch(zone:int)->Vector2:
	return Vector2(231 if zone==2 else 350,-68)

const SHAFT=Vector2(628,-68)
const AREAS={
	WIND:{"west":RIDGE,"style":1},
	RIDGE:{"east":WIND,"west":0,"style":1,"woodcutting":3,"trees":[3,4,5]},
	0:{"upper":RIDGE,"trees":[0,1,2],"west":4,"east":1,"fish":"pond","pier":394},
	1:{"west":0,"east":2,"upper":FORD},
	2:{"west":1,"east":3,"upper":RAIN},
	SALT:{"west":RAIN,"style":2,"fishing":5},
	RAIN:{"east":SALT,"west":2,"style":2,"fish":"rain","pier":429,"fishing":5},
	3:{"west":2},
	4:{"east":0,"upper":GORGE,"nodes":[0,1,2,3]},
	CHOIR:{"east":EMBER,"mining":12},
	EMBER:{"west":CHOIR,"east":VAULT,"nodes":[8,9],"mining":12},
	VAULT:{"west":EMBER,"east":GORGE,"nodes":[6,7],"mining":8},
	GORGE:{"west":VAULT,"east":4,"nodes":[4,5],"mining":5},
	REEDS:{"west":FORD,"style":2},
	FORD:{"east":REEDS,"west":1,"fish":"ford","pier":510,"fishing":2,"style":2}
}

static func style(zone:int)->int:
	return 4 if underground(zone) else AREAS[zone].get("style",zone)

static func trees(zone:int)->Array:
	return AREAS.get(zone,{}).get("trees",[])

static func can_chop(d:Dictionary,node:String)->bool:
	return node.is_valid_int() and str(int(node))==node and int(node) in trees(d.zone) and entry(d,d.zone)==""

static func timber(d:Dictionary,result:Dictionary)->String:
	var node:int=int(result.node_id)
	var wood:int=result.amount
	if node in [3,5]: wood+=result.cycles
	d.wood=d.get("wood",0)+wood
	if d.zone!=RIDGE: return "+%d Holz"%wood
	var period:=3 if node==4 else 6
	var start:int=result.start_visit
	var resin:=floori((start+result.cycles)/float(period))-floori(start/float(period))
	if resin<=0: return "+%d Holz"%wood
	d.resin=d.get("resin",0)+resin
	return "+%d Holz · +%d Harz"%[wood,resin]

static func brew(d:Dictionary)->bool:
	if d.get("resin",0)<4 or d.get("fish",0)<1: return false
	d.resin-=4
	d.fish-=1
	d.pots+=3
	return true

static func fishing_site(zone:int)->String:
	return AREAS.get(zone,{}).get("fish","")

static func nodes(zone:int)->Array:
	return AREAS.get(zone,{}).get("nodes",[])

static func underground(zone:int)->bool:
	return zone==CHOIR or not nodes(zone).is_empty()

static func entry(d:Dictionary,dest:int)->String:
	if not AREAS.has(dest): return "Unbekanntes Gebiet"
	if AREAS[dest].has("woodcutting"):
		var level_axe:int=d.get("professions",{}).get("woodcutting",{}).get("level",1)
		if level_axe<AREAS[dest].woodcutting: return "Harzkamm · Holzfällen %d/%d"%[level_axe,AREAS[dest].woodcutting]
	if AREAS[dest].has("fishing"):
		var rank:int=d.get("professions",{}).get("fishing",{}).get("level",1)
		if rank<AREAS[dest].fishing: return "%s · Fischerei %d/%d"%[NAMES[dest],rank,AREAS[dest].fishing]
	var required:int=AREAS[dest].get("mining",0)
	var level:int=d.get("professions",{}).get("mining",{}).get("level",1)
	if level<required: return "%s · Bergbau %d/%d"%[NAMES[dest],level,required]
	return ""

static func map_allowed(d:Dictionary,dest:int)->bool:
	if (d.zone==CHOIR and dest==EMBER) or (d.zone==EMBER and dest==VAULT) or (d.zone==SALT and dest==RAIN) or (d.zone==WIND and dest==RIDGE) or (d.zone==REEDS and dest==FORD) or (d.zone==VAULT and dest==GORGE): return true
	if entry(d,dest)!="": return false
	return dest in [next(d.zone,-1),next(d.zone,1)] or (int(d.get("visited",1)) & (1<<dest))!=0

const ORDER=[4,0,1,2,3]
const VEINS=[310,550,840,697,222,789,255,826,284,852]
const COPPER=3
const COPPER_LEVEL=3
const COPPER_POWER=3

static func mining_power(d:Dictionary)->int:
	var record:Dictionary=d.get("professions",{}).get("mining",{})
	var pick:Dictionary=record.get("tool",{})
	return 1+int(pick.get("tier",0))+int(pick.get("plus",0))+int(record.get("talents",{}).get("yield",0))+int(d.get("armor",0))+clampi(d.get("bronze",0),0,3)

static func barrier(d:Dictionary,i:int)->String:
	if i not in nodes(d.get("zone",-1)): return "Keine Ader an diesem Ort"
	if i<COPPER: return ""
	var level:int=d.get("professions",{}).get("mining",{}).get("level",1)
	var power:=mining_power(d)
	var required:int=AREAS[d.zone].get("mining",COPPER_LEVEL)
	if i>=OPAL:
		var need:=8 if i==OPAL else 11
		if level<required or power<need:
			return "Feueropal · Bergbau %d/%d · Abbaukraft %d/%d"%[level,required,power,need]
		return ""
	if i>=TIN:
		var need:=5 if i==TIN else 7
		if level<required or power<need:
			return "Zinn · Bergbau %d/%d · Abbaukraft %d/%d"%[level,required,power,need]
		return ""
	var strength:=COPPER_POWER+int(i>COPPER)
	if level<required or power<strength:
		return "Kupfer · Bergbau %d/%d · Abbaukraft %d/%d"%[level,required,power,strength]
	return ""

static func regional_ore(d:Dictionary,amount:int,i:int)->String:
	if i<TIN: return copper(d,amount,i)
	var reason:=barrier(d,i)
	if reason!="": return reason
	if amount<=0: return ""
	if i in [TIN+1,OPAL+1]: amount*=2
	d.seams|=1<<i
	if i>=OPAL:
		d.opal=d.get("opal",0)+amount
		return "+%d Feueropal"%amount
	d.tin=d.get("tin",0)+amount
	return "+%d Mondzinn"%amount

static func bronze_cost(d:Dictionary)->int:
	return [4,12,30,0][clampi(d.get("bronze",0),0,3)]

static func cast(d:Dictionary)->bool:
	if d.zone!=VAULT or entry(d,VAULT)!="": return false
	var need:=bronze_cost(d)
	if need==0 or d.get("tin",0)<need or d.get("copper",0)<2*need: return false
	d.tin-=need
	d.copper-=2*need
	d.bronze=d.get("bronze",0)+1
	return true

static func copper(d:Dictionary,amount:int,i:int=COPPER)->String:
	var reason:=barrier(d,i)
	if reason!="": return reason
	if amount<=0: return ""
	if i<COPPER or i>=TIN: return ""
	if i>COPPER: amount*=2
	d.seams|=1<<i
	d.copper=d.get("copper",0)+amount
	return "+%d Morgenkupfer"%amount

static func smelt(d:Dictionary)->bool:
	if d.get("copper",0)<2: return false
	d.copper-=2
	d.ore+=10
	return true

const NAMES=["Aprikosenhain","Bambuspfad","Nebelsteg","Glockenschrein","Sternmine","Kupferklamm","Weidenfurt","Schilfbogen","Zinngewölbe","Harzkamm","Windbruch","Regengrotte","Salzterrassen","Glutstollen","Aschenchor"]
const ARMS=[["Dorfklinge","Jadesäbel","Sonnenstahl"],["Reisebogen","Jadebogen","Sonnensehne"],["Tintensiegel","Jadesiegel","Sonnenrune"],["Papierlicht","Jadelicht","Sonnenlaterne"]]
static func next(zone:int,side:int)->int:
	return AREAS.get(zone,{}).get("west" if side<0 else "east",-1)
static func mine(d:Dictionary,i:int)->String:
	if i>=COPPER: return regional_ore(d,1,i)
	if i not in range(3): return "Unbekannte Ader"
	var first=not (d.seams & (1<<i))
	d.seams |= 1<<i
	d.mining+=1
	var amount=1+mini(3,int(d.mining/20))
	d.ore+=amount
	if first or d.mining%3==0:
		d.crystals+=1
		return "+%d Erz   ·   +1 Sternsplitter"%amount
	return "+%d Erz"%amount
static func craft(d:Dictionary,tier:int,rng:RandomNumberGenerator=null)->bool:
	const Gear=preload("res://src/equipment.gd")
	Gear.migrate(d)
	if tier not in [1,2] or d.weapons & (1<<tier): return false
	var cost=[0,3,6][tier]
	if d.crystals<cost or d.ore<cost or (tier==2 and not d.boss): return false
	d.crystals-=cost
	d.ore-=cost
	d.weapons|=1<<tier
	var item:=Gear.make(d,"weapon",tier,tier+1)
	if rng!=null:
		item.stat=rng.randi_range(0,2)
		item.bonus=rng.randi_range(1,tier+1)*(4 if item.stat==2 else 1)
	Gear.equip(d,item.id)
	return true
