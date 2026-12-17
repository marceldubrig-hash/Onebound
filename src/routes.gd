extends RefCounted
# Map ids remain stable for 0.1.1 saves. Entries are ordered west to east.
const ORDER=[4,0,1,2,3]
const VEINS=[310,550,840,697]
const COPPER=3
const COPPER_LEVEL=3
const COPPER_POWER=3

static func mining_power(d:Dictionary)->int:
	var record:Dictionary=d.get("professions",{}).get("mining",{})
	var pick:Dictionary=record.get("tool",{})
	return 1+int(pick.get("tier",0))+int(pick.get("plus",0))+int(record.get("talents",{}).get("yield",0))+int(d.get("armor",0))

static func barrier(d:Dictionary,i:int)->String:
	if d.get("zone",-1)!=4 or i not in range(VEINS.size()): return "Keine Ader an diesem Ort"
	if i!=COPPER: return ""
	var level:int=d.get("professions",{}).get("mining",{}).get("level",1)
	var power:=mining_power(d)
	if level<COPPER_LEVEL or power<COPPER_POWER:
		return "Kupfer · Bergbau %d/%d · Abbaukraft %d/%d"%[level,COPPER_LEVEL,power,COPPER_POWER]
	return ""

static func copper(d:Dictionary,amount:int)->String:
	var reason:=barrier(d,COPPER)
	if reason!="": return reason
	if amount<=0: return ""
	d.seams|=1<<COPPER
	d.copper=d.get("copper",0)+amount
	return "+%d Morgenkupfer"%amount

static func smelt(d:Dictionary)->bool:
	if d.get("copper",0)<2: return false
	d.copper-=2
	d.ore+=10
	return true

const NAMES=["Aprikosenhain","Bambuspfad","Nebelsteg","Glockenschrein","Sternmine"]
const ARMS=[["Dorfklinge","Jadesäbel","Sonnenstahl"],["Reisebogen","Jadebogen","Sonnensehne"],["Tintensiegel","Jadesiegel","Sonnenrune"],["Papierlicht","Jadelicht","Sonnenlaterne"]]
static func next(zone:int,side:int)->int:
	var idx=ORDER.find(zone)+side
	return ORDER[idx] if idx>=0 and idx<ORDER.size() else -1
static func mine(d:Dictionary,i:int)->String:
	if i==COPPER: return copper(d,1)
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
