extends RefCounted
const TITLES=[
	["Sonnenhieb","Eisenwall","Kreisbeil","Blutzoll","Amboss","Klingenatem","Zornstoß","Stahlhaut","Spaltkeil","Banner","Richtschlag","Sonnenfall"],
	["Pfeilhagel","Federtritt","Fächerschuss","Wildkräuter","Frostpfeil","Rückenwind","Doppelschuss","Windmantel","Durchschuss","Quellwind","Falkenauge","Sternenregen"],
	["Riss","Spiegelhaut","Wellenring","Seelenfaden","Eisriss","Manakreis","Doppelsiegel","Schutzkreis","Bannmal","Zeitquelle","Leerensog","Weltenbruch"],
	["Sturmlicht","Nachtwache","Funkenflug","Morgenrot","Dämmerung","Glühwürmchen","Zwillingslicht","Lichthülle","Sonnenlanze","Heimkehr","Schlusslicht","Polarlicht"]]
const MP=[20,14,18,22,12,0,16,24,24,30,18,45]
const CD=[4,8,6,9,5,12,4,14,7,16,6,28]
const POWER=[2.0,1.1,1.6,1.05,1.35,0.8,1.85,1.25,2.6,1.15,1.4,4.2]
const HEAL=[0,0,0,20,0,0,0,0,0,32,0,0]
const SHIELD=[0,1.5,0,0,0,0,0,3.0,0,0,0,0]
const RULES=["Manuell","Intelligent","Immer","Nur Boss","LP < 45 %","Gruppe"]
const DEFAULT=[0,1,2,3,5,11]
const PASSIVES=["Eisenherz · +1 DEF","Jagdfieber · +3 % Krit","Fluss · +1 MP/s","Wärme · +12 LP"]
const CLASS=["Nahbereich · längerer Schutz","Einzelziel · +35 % Schaden","Fläche · bremst Gegner","Fläche · heilt dich um 13 %"]
const HINT=["","Kurzer Schutz","Flächenschlag","Selbstheilung","Bremst 4 s","Gibt 24 MP","Erhöhte Kritchance","Langer Schutz","Wuchtiger Treffer","Heilt und gibt 12 MP","Doppelt unter 40 % Gegner-LP","Ultimate · Flächenschaden"]
const COLORS=[Color("ffb553"),Color("91f5ca"),Color("bca1ff"),Color("87dfff")]
const RANKS=[0,25,120,500,2000]
const LABELS=["Schüler","Adept","Experte","Meister","Perfekter Meister"]

static func setup(d:Dictionary):
	if not d.has("bar"): d.bar=DEFAULT.duplicate()
	if not d.has("rules"): d.rules=[1,1,1,1,1,1,1,1,1,1,1,1]
	if not d.has("uses"): d.uses={}

static func uses(d:Dictionary,i:int)->int:
	return d.get("uses",{}).get(d.job*12+i,0)

static func rank(d:Dictionary,i:int)->int:
	return RANKS.bsearch(uses(d,i),false)-1

static func passive(d:Dictionary)->bool:
	return d.skill>=1

static func heal(job:int,i:int)->int:
	return HEAL[i]+(13 if job==3 and i in [0,11] else (7 if job==3 and HEAL[i]>0 else 0))

static func shield(job:int,i:int)->float:
	return SHIELD[i]+(1.0 if job==0 and i in [1,7,11] else 0.0)

static func area(job:int,i:int)->bool:
	return i in [2,11] or (i==0 and job!=1)

static func power(d:Dictionary,i:int,low:bool)->float:
	var f:float=(POWER[i]+0.15*d.skill)*(1.0+rank(d,i)*0.07)
	if d.job==1 and not area(1,i): f*=1.35
	if d.job==2 and i in [2,11]: f*=1.15
	if i==10 and low: f*=2
	return f

# Equal priorities rotate only after a committed automatic cast.
# The hero keeps the next bar position across pauses and offline intervals.
static func advance_rotation(d:Dictionary,cast:int):
	if not d.get("rotate_skills",false): return
	var slot:int=d.bar.find(cast)
	if slot>=0: d.next_skill=(slot+1)%d.bar.size()

static func pick(d:Dictionary,timers:Array,boss:bool,group:bool,hp:float,low:bool)->int:
	if not d.auto_skill: return -1
	var best:=-1
	var score:=-1
	var start:int=d.get("next_skill",0) if d.get("rotate_skills",false) else 0
	for slot in d.bar.size():
		var i:int=d.bar[posmod(start+slot,d.bar.size())]
		var rule:int=d.rules[i]
		if timers[i]>0 or MP[i]>d.mp or rule==0: continue
		if (rule==3 and not boss) or (rule==4 and hp>=0.45) or (rule==5 and not group): continue
		var priority:=10
		if rule==1:
			match i:
				1,7:
					if hp>0.58: continue
					priority=70
				2:
					if not group: continue
					priority=40
				3,9:
					if hp>0.72: continue
					priority=90
				5:
					if d.mp>30: continue
					priority=65
				10:
					if not low: continue
					priority=55
				11:
					if not boss and not group: continue
					priority=60
		if priority>score:
			score=priority
			best=i
	return best

# Draw a different pixel glyph for every technique, using class colours.
const SIGNS=[
	["00001","00011","10110","01100","10100"],["11111","10101","10101","01010","00100"],
	["00100","01010","10101","01010","00100"],["01010","11111","11111","01110","00100"],
	["10101","01110","11111","01110","10101"],["00010","00100","01111","00100","01000"],
	["01001","11011","10010","00100","01000"],["00100","01110","11111","01010","11011"],
	["00100","01110","11111","00100","00100"],["00100","00100","11111","00100","00100"],
	["11011","01010","00100","01010","11011"],["10101","11111","01110","11111","10001"]]
static func glyph(u,p:Vector2,i:int,c:Color):
	for y in 5:
		for x in 5:
			if SIGNS[i][y][x]=="1": u.box(p.x+x*4-10,p.y+y*4-10,4,4,c)

static func fx(c:CanvasItem,p:Vector2,i:int,job:int,f:float):
	var tint:Color=COLORS[job]
	var n:=22 if i==11 else 9
	for k in n:
		var angle:=TAU*k/n+f*(1+job*.5)
		var r:float=(12+f*(60 if i==11 else 22)) if i not in [1,7] else 26.0
		var v:=Vector2(cos(angle),sin(angle))
		var at:=p+v*r
		if i in [3,5,9]: at=p+Vector2(20*cos(angle),12-f*48+9*sin(angle))
		var col:=Color(tint if k%3 else Color("fff3be"),1-f)
		c.draw_rect(Rect2(at.round(),Vector2(3,3)),col)
		if i in [0,2,6,8,10,11]: c.draw_line(at,at-v*8,col,2)
		if i in [3,9]: c.draw_rect(Rect2(at.round()+Vector2(-2,1),Vector2(7,1)),col)
