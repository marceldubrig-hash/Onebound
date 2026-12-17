extends RefCounted

# Work values. Normal preserves the original 610 HP / 29 ATK and base loot.
const NAMES=["Leicht","Normal","Schwer","Hardcore","Albtraum"]
const HP=[365,610,945,1420,2060]
const ATK=[18,29,39,50,64]
const GOLD=[55,95,160,245,380]
const EMBERS=[1,1,2,3,5]
const WIND=[1.40,.95,.90,.85,.80]
const RADIUS=[74,102,102,113,120]
const HINT=[
	"Kleine Trefferzone. Unter 50 % LP wird Kō langsamer.",
	"Unter 50 % LP holt Kō schneller aus.",
	"Unter 60 % LP folgt ein zweiter Schlag.",
	"Ab 70 % LP trifft das Echo deinen letzten Standort.",
	"Ab 75 % LP folgt dein Echo. Ab 35 % ein dritter Schlag."]
var choice:=-1
var potion_limit:=-1
const LIMITS=[0,20,35,50,75]

func cycle_limit(d:Dictionary):
	var current:int=d.threshold if potion_limit<0 else potion_limit
	potion_limit=LIMITS[(LIMITS.find(current)+1)%LIMITS.size()]

static func danger(stats:Dictionary,tier:int,limit:int)->String:
	var damage:=maxi(1,ATK[tier]*2-stats.defense)
	if damage>=stats.hp: return "Ein Volltreffer ist tödlich. Spring oder blocke!"
	if limit==0: return "Automatische Heiltränke aus."
	if damage*100>stats.hp*limit:
		return "Volltreffer −%d LP · Trank greift erst bei %d LP"%[damage,floori(stats.hp*limit/100.0)]
	return ""


static func phase(b:Dictionary)->int:
	var fraction:float=float(b.hp)/b.spec.hp
	if b.tier==4 and fraction<=.35: return 3
	return 2 if fraction<=[.5,.5,.6,.7,.75][b.tier] else 1

static func windup(b:Dictionary,hero_x:float,hit:int=0):
	if hit==0:
		b.stage=phase(b)
		b.mark=hero_x
	b.strike=hit
	var duration:float=WIND[b.tier]
	if b.stage>1: duration+=.3 if b.tier==0 else -.12
	if hit>0: duration=.72 if hit==1 else .63
	b.wind=duration
	b.charge=duration
	b.radius=RADIUS[b.tier] if hit==0 else (66 if hit==1 else 140)
	b.center=b.mark if hit==1 and b.tier>=3 else b.pos.x

static func resolve(f,b:Dictionary):
	if f.pos.y==b.pos.y and absf(f.pos.x-b.center)<=b.radius:
		f._hit(b.spec.atk*(2 if b.strike==0 else 1))
	if b.tier>=2 and b.strike+1<b.stage and f.d.hp>0:
		windup(b,f.pos.x,b.strike+1)
	else:
		b.wait=b.spec.delay

func draw(u):
	for i in NAMES.size():
		var count:int=u.d.get("ko_wins",{}).get(i,0)
		u.btn(4,2+i*44,166,40,NAMES[i]+(" · %d ×"%count if count else ""),"gate:"+str(i),choice==i)
	u.card(182,2,350,153,Color("28253f"))
	if choice<0:
		u.center(357,44,"Wähle die Stärke des Wächters.",15,u.gold)
		u.center(357,80,"Spring aus dem roten Bereich oder blocke.",12,u.paper)
		u.center(357,114,"Der Kampf beginnt erst mit deiner Bestätigung.",11,u.haze)
		return
	u.center(357,26,"Kō · "+NAMES[choice],16,u.gold)
	u.center(357,52,"%d LP   ·   %d Angriff"%[HP[choice],ATK[choice]],13,u.paper)
	u.center(357,79,HINT[choice],12,u.mint,340)
	u.center(357,108,"%d Gold   ·   %d Sternenglut"%[GOLD[choice],EMBERS[choice]],13,u.gold)
	var limit:int=u.d.threshold if potion_limit<0 else potion_limit
	var warning:=danger(u.model.stats(u.d),choice,limit)
	if not u.d.auto: warning="Auto-Kampf aus · Tränke manuell einsetzen."
	elif u.d.pots==0: warning="Keine Heiltränke im Beutel."
	u.center(357,135,warning if warning!="" else "Trankwahl gilt nur für diesen Versuch.",11,u.red if warning!="" else u.haze,338)
	if u.d.auto and u.d.pots>0:
		u.btn(182,167,158,49,"Trank · %d %%"%limit if limit else "Trank · aus","gate:potion",potion_limit>=0)
		u.btn(347,167,185,49,"Tor öffnen · "+NAMES[choice],"gate:enter",true)
	else:
		u.btn(182,167,350,49,"Tor öffnen · "+NAMES[choice],"gate:enter",true)

func world(u,o:Vector2):
	if u.field.guardian.is_empty():
		var p:=o+Vector2(931,-76)
		if p.x<70 or p.x>u.w-70: return
		for i in 5:
			var a:float=u.time*1.6+i*TAU/5.0
			u.box(roundi(p.x+sin(a)*40)-2,roundi(p.y+cos(a)*27)-2,5,5,u.gold)
		u.btn(p.x-65,p.y-21,130,42,"Kō · Boss-Tor","gate:open",true)
		return
	var b:Dictionary=u.field.guardian
	u.card(u.mid-112,61,224,31,u.ink)
	u.center(u.mid,75,"Kō · %s · Phase %d"%[NAMES[b.tier],phase(b)],11,u.gold)
	u.bar(u.mid-102,81,204,float(b.hp)/b.spec.hp,u.red)
