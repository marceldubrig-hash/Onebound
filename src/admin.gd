extends RefCounted

# A lab session only mutates the caller's detached hero copy. No save API here.
var offset:=0.0
var forecast:=-1
var fast:=false
var page := 0
var snapshot := {}
var snapshot_slot := -1
var last := "Nur Testkopie · Original bleibt unverändert"
const Gear=preload("res://src/equipment.gd")
const TABS = ["Figur", "Schmiede", "Welt", "Zeit", "Berufe", "Himmel"]
const SPEEDS = [0.25, 1.0, 2.0, 4.0, 8.0]

func _row(u,row:int,labels:Array,prefix:String,selected:int=-1):
	var stride := floori(536.0/labels.size())
	for i in labels.size():
		u.btn(2+i*stride,2+row*32,stride-4,29,str(labels[i]),"adm:"+prefix+str(i),i==selected)

const PAGE_SIZE=5
var zone_page:=0
var spawn_page:=0

func _picker(u,row:int,labels:Array,prefix:String,index:int,selected:int=-1):
	var pages:=maxi(1,ceili(labels.size()/float(PAGE_SIZE)))
	var current:=posmod(index,pages)
	var start:=current*PAGE_SIZE
	var y:=2+row*32
	var stride:=88 if pages>1 else 107
	var left:=48 if pages>1 else 2
	if pages>1:
		u.btn(2,y,42,29,"‹","adm:"+prefix+"Page"+str(posmod(current-1,pages)))
		u.btn(490,y,44,29,"%d/%d ›"%[current+1,pages],"adm:"+prefix+"Page"+str((current+1)%pages))
	for i in range(start,mini(start+PAGE_SIZE,labels.size())):
		u.btn(left+(i-start)*stride,y,stride-4,29,labels[i],"adm:"+prefix+str(i),i==selected)

func draw(u):
	var d:Dictionary = u.d
	_row(u,0,TABS,"tab",page)
	match page:
		0:
			_row(u,1,u.jobs,"job",d.job)
			_row(u,2,["Lv 1","−10","−1","Lv %d"%d.level,"+1","+10","Lv 105"],"lv",3)
			_row(u,3,["LP & MP voll","1 LP","0 MP","Tod","Unverwundbar"],"vital",4 if u.field.invincible else -1)
			_row(u,4,["EP bis kurz vor Aufstieg","+10 Punkte","+5 Bücher","Aussehen","Tempo-Limit"],"xp")
		1:
			_row(u,1,["+0","+1","+2","+3","+4","+5","+6","+7","+8","+9"],"plus",d.plus)
			_row(u,2,["Regulär %d %%"%roundi(100*u.model.forge_cost(d).chance),"Erfolg","Fehler","Abstieg","Bruch"],"forge")
			_row(u,3,["Rüstung I","Rüstung II","Rüstung III","Runen +10","Sockel leeren"],"gear",d.armor)
			_row(u,4,["Vorrat","Gold 0","Erz 0","Ohne","Siegel","Anker","Siegel 0"],"items")
		2:
			_picker(u,1,u.zones,"zone",zone_page,d.zone)
			_row(u,2,["Quest 0","Quest 1","Quest 2","Quest 3","Windbruch-Test"],"quest",d.quest)
			var names:=[]
			for spec in u.model.B.MOBS: names.append(spec.name)
			_picker(u,3,names,"spawn",spawn_page)
			_row(u,4,["Boss neu","Alle Gegner neu","Siege 0","+10 Siege","Puk","Boss-Tor","Weben"],"mob")
		3:
			_row(u,1,["×0,25","×1","×2","×4","×8"],"speed",SPEEDS.find(u.speed))
			_row(u,2,["−1 h","5 min","1 h","24 h","72 h","96 h"],"afk")
			_row(u,3,["Auto: "+("ein" if d.auto else "aus"),"Tränke 0","Tränke +99","Basiswerte"],"test")
			_row(u,4,["Teststand merken","Wiederherstellen" if snapshot_slot==u.slot else "Noch kein Teststand"],"snap")
		4:
			_row(u,1,["Direkt zur Ader","Zum Baum","Berufsbuch","Bestiarium","Zum Teich","Kupfer"],"labor")
			_row(u,2,["Berufs-EP zurücksetzen","Testpunkt pro Beruf","Gegnerbeute auslösen"],"prof")
			_row(u,3,["Material + Runen","Hacke","Axt","Angel"],"bench")
			_row(u,4,["Taschen · 0 Holz","Taschen · 60 Holz","Rotation"],"pocket")
		5:
			_row(u,1,["Morgen","Mittag","Abend","Nacht"],"hour")
			_row(u,2,["Auto","Klar","Wind","Regen","Nebel"],"weather",forecast+1)
			_row(u,3,["12 Minuten","60 Sekunden","Zurücksetzen"],"cycle",int(fast))
			u.center(268,151,"Nur im Freien sichtbar · Vorschau mit Testfigur starten",11,Color("#ffdb91"))
	u.txt(5,178,last.left(74),11,Color("#ffdb91"))
	u.btn(2,189,260,32,"Mit Testfigur spielen","adm:play",true)
	u.btn(266,189,266,32,"Labor verlassen · Original laden","leave_lab")

func action(u,key:String):
	var d:Dictionary = u.d
	if key=="play":
		u.panel = ""
		return
	var cut:=key.length()
	while cut>0 and key.unicode_at(cut-1) in range(48,58): cut-=1
	if cut==0 or cut==key.length(): return
	var i:=int(key.substr(cut))
	var cmd:=key.left(cut)
	if i<0 or (cmd not in ["zone","spawn","zonePage","spawnPage"] and i>9): return
	var model = u.model
	last = ""
	match cmd:
		"tab":
			page = clampi(i,0,TABS.size()-1)
		"hour":
			offset=([7,12,17,0][i]-9)*30.0-d.played
			last="Himmel auf %02d Uhr gestellt."%[7,12,17,0][i]
		"weather":
			forecast=i-1
		"cycle":
			fast=i==1
			if i==2:
				offset=0
				forecast=-1
		"labor":
			match i:
				0:
					u.travel(4,310)
					u.action("vein0")
					u.panel=""
				1:
					u.travel(0,u.WOOD_NODES[0]-u.CHOP_DISTANCE)
					u.action("wood_node0")
					u.panel=""
				2: u.panel="professions"
				3: u.action("bestiary")
				4:
					u.travel(0,394)
					u.action("pond")
				5:
					if not d.has("professions"): d.professions={}
					d.professions.mining={"level":3,"talents":{"yield":2}}
					u.travel(4,u.Routes.VEINS[u.Routes.COPPER])
					u.panel=""
					u.action("vein3")
		"bench":
			if i==0:
				d.wood=999
				d.ore=9999
				d.gold=99999
				d.runes=99
				d.ward=99
				d.anchor=99
				last="Vorrat für alle Werkzeuge aufgefüllt"
			else:
				u.profession_tab=["mining","woodcutting","fishing"][i-1]
				u.panel="tools"
		"pocket":
			if i==2:
				d.bar=[0,4,6,8,2,5]
				d.rules=[2,0,2,0,2,2,2,0,2,0,0,0]
				d.auto=true
				d.auto_skill=true
				d.rotate_skills=true
				d.next_skill=0
				d.mp=100
				u.field.timers.fill(0.0)
				u.action("automation")
				return
			d.erase("pockets")
			d.wood=60*i
			u.action("bag")
			u.action("bag:filter")
		"prof":
			match i:
				0:
					if u.has_method("stop_gather"): u.stop_gather()
					d.erase("professions")
					last="Berufsfortschritt der Testkopie zurückgesetzt"
				1:
					var skills: Dictionary = d.get("professions",{})
					for skill: String in ["mining","woodcutting","fishing"]:
						var record: Dictionary = skills.get(skill,{})
						record.points=int(record.get("points",0))+1
						skills[skill]=record
					d.professions=skills
					last="+1 Talentpunkt je Beruf, nur in der Testkopie"
				2:
					u.travel(1,386)
					u.field._spawn(0,Vector2(420,0))
					u.field._kill(u.field.mobs.back())
					u.panel=""
		"job":
			d.job = i
			d.hp = model.stats(d).hp
			d.mp = 100
		"lv":
			if i != 3:
				d.level = clampi(d.level + [-105,-10,-1,0,1,10,105][i],1,105)
				d.xp = 0
				d.points = d.level-1
				d.hp = model.stats(d).hp
		"vital":
			match i:
				0:
					d.hp = model.stats(d).hp
					d.mp = 100
					u.field.cooldown = 0.0
				1: d.hp = 1
				2: d.mp = 0
				3:
					d.hp = 0
					u.panel = ""
				4: u.field.invincible = not u.field.invincible
		"xp":
			match i:
				0: d.xp = model.stats(d).need - 1 if d.level < 100 else 0
				1: d.points += 10
				2: d.books += 5
				3: d.female = not d.female
				4:
					d.level=100
					d.xp=0
					d.attributes=[0,70,0,0,0,0]
					if u.has_method("action"):
						u.action("attributes")
						u.action("stat_1")
		"plus":
			d.plus = i
			Gear.sync_weapon(d)
			d.pity = 0
		"forge":
			last = model.forge(d,[0,1,-1,-2,-3][i])
		"items":
			match i:
				0:
					d.gold = 99999
					d.ore = 9999
					d.runes = 99
					d.books = 99
					d.pots = 99
					Gear.demo(d)
					d.gear[d.stacks.lab0].locked=true
					d.gear[d.stacks.lab1].fav=true
					last="Beuteltest · ein Stapel gesperrt, einer favorisiert"
					d.crystals = 99
					d.ember=20
					d.wood=99
					d.smith=maxi(12,d.smith)
					d.weapons = 7
				1: d.gold = 0
				2: d.ore = 0
				3: d.guard=""
				6:
					d.guard="ward"
					d.ward=0
					last="Siegel fehlt · Versuch muss kostenlos bleiben"
				4,5:
					d.guard="ward" if i==4 else "anchor"
					d[d.guard]=1
					last="Aktiv: "+("Siegel" if i==4 else "Anker")
		"gear":
			if i < 3:
				Gear.migrate(d)
				d.armors |= 1 << i
				var item:=Gear.find_family(d,"armor",i)
				if item.is_empty(): item=Gear.make(d,"armor",i,i)
				Gear.equip(d,item.id)
			elif i == 3:
				d.runes += 10
			else:
				d.rune = 0
				Gear.sync_weapon(d)
		"zonePage": zone_page=i
		"spawnPage": spawn_page=i
		"zone":
			if i>=u.zones.size(): return
			if i in [9,10]:
				if not d.has("professions"): d.professions={}
				if not d.professions.has("woodcutting"): d.professions.woodcutting={}
				d.professions.woodcutting.level=maxi(3,d.professions.woodcutting.get("level",1))
				d.fish=1
				d.resin=4
			if i==14:
				if not d.has("professions"): d.professions={}
				if not d.professions.has("mining"): d.professions.mining={}
				d.professions.mining.level=maxi(12,d.professions.mining.get("level",1))
				d.level=maxi(26,d.level)
				d.hp=model.stats(d).hp
				d.pots=maxi(d.pots,20)
				d.opal=40
				d.echoash=12
				d.auto=true
			if i==13:
				if not d.has("professions"): d.professions={}
				if not d.professions.has("mining"): d.professions.mining={}
				d.professions.mining.level=maxi(12,d.professions.mining.get("level",1))
				d.professions.mining.tool={"id":"mining_lab","tier":3,"plus":4,"base_speed":10,"speed_bonus":0.18,"yield_bonus":1,"socket":0}
				d.bronze=3
				d.opal=120
				d.runes=maxi(1,d.runes)
			if i==8:
				if not d.has("professions"): d.professions={}
				if not d.professions.has("mining"): d.professions.mining={}
				d.professions.mining.level=maxi(8,d.professions.mining.get("level",1))
				d.bronze=0
				d.copper=92
				d.tin=46
			if i in [6,7,11,12]:
				if not d.has("professions"): d.professions={}
				if not d.professions.has("fishing"): d.professions.fishing={}
				d.professions.fishing.level=maxi(5 if i>=11 else 2,d.professions.fishing.get("level",1))
			if i==12:
				d.level=maxi(d.level,22)
				d.hp=model.stats(d).hp
				d.pots=maxi(d.pots,20)
				d.fish=2
				d.salt=4
				d.auto=true
			if i==11:
				d.bait=2
				d.depth=1
				d.rain_chord=0
				forecast=2
			u.travel(i)
			u.panel = ""
		"quest":
			if i==4:
				d.level=maxi(d.level,18)
				d.hp=model.stats(d).hp
				d.mp=100
				d.pots=maxi(d.pots,20)
				d.feather=6
				d.auto=true
				action(u,"zone10")
				return
			if i in range(4): d.quest=i
		"spawn":
			if i>=model.B.MOBS.size(): return
			if i == 6:
				d.boss = false
				u.travel(3)
				u.field.boss_spawn()
				u.field.pos = Vector2(835,0)
				d.avoid_boss = false
			else:
				if not preload("res://data/encounters.gd").GROUPS.has(d.zone):
					u.travel(1)
				if u.field.mobs.size() < 24:
					var x := clampf(u.field.pos.x+72,15,1084)
					u.field._spawn(i,Vector2(x,0))
				else:
					u.notice("Höchstens 24 Gegner")
			u.panel = ""
		"mob":
			match i:
				0:
					action(u,"spawn6")
					return
				1: u.travel(d.zone)
				2: d.kills = 0
				3: d.kills += 10
				6:
					d.rei=true
					d.silk=24
					u.travel(6,855)
					u.panel="heron"
				5:
					u.travel(3,828)
					u.panel=""
				4:
					d.erase("puk_saved")
					u.travel(5,490)
					u.panel=""
		"speed": u.speed = SPEEDS[i]
		"afk":
			last = model.offline(d,[-3600,300,3600,86400,259200,345600][i])
		"test":
			match i:
				0: d.auto = not d.auto
				1: d.pots = 0
				2: d.pots += 99
				3:
					var s:Dictionary = model.stats(d)
					last = "ANG %d · DEF %d · %d LP · %.2f s · Reichweite %d"%[s.atk,s.defense,s.hp,s.delay,s.reach]
		"snap":
			if i == 0:
				snapshot = d.duplicate(true)
				snapshot_slot = u.slot
				last = "Testfigur gemerkt · nur für diese Laborsitzung"
			elif snapshot_slot == u.slot and not snapshot.is_empty():
				d.clear()
				d.merge(snapshot.duplicate(true))
				if u.has_method("stop_gather"): u.stop_gather()
				u.field.setup(d,model,54)
				last = "Testfigur wiederhergestellt · Gebiet neu gestartet"
			else:
				last = "Bitte zuerst einen Teststand merken."
	if last == "":
		last = "Lv %d · LP %d · MP %d · +%d · %d Gold · %d Erz · %d Siege"%[d.level,d.hp,d.mp,d.plus,d.gold,d.ore,d.kills]
