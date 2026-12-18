extends RefCounted

const FALLS=[139,323,680,1014]
const ROCK=[0x20243c,0x324561,0x496884,0x67a39e]
const BELL=[
	".....000.....","....03430....","....02220....",
	"...0333330...","..034433220..","..034332220..",
	"..032222120..","..032222120..",".03333333220.",
	"0344443333220","0000000000000",".....030....."]

static func ring(d:Dictionary,weather:int)->String:
	if d.zone!=preload("res://src/routes.gd").RAIN: return ""
	var chord:int=d.get("rain_chord",0)
	if chord==3: return "Die Glocke antwortet, bevor du sie berührst."
	var count:int=d.get("catches",{}).get(5,{}).get("count",0)
	if count<3: return "Glasgrundeln %d/3 · Mondwurm in der Mitte"%count
	if weather not in [2,3]: return "Zwei Töne fehlen im Wind. Warte auf Regen oder Nebel."
	var bit:=1 if weather==2 else 2
	d.rain_chord=chord|bit
	if d.rain_chord==3:
		d.runes+=3
		return "Drei Runen · Der dritte Ton kam von unter dem Steg."
	return "Der Regen klingt nach. Jetzt fehlt Nebel." if bit==1 else "Der Nebel summt. Jetzt fehlt Regen."

static func banks(c,y:int):
	for x in range(0,1104,8):
		var roof:=roundi(26+15*cos(x*.015)+6*sin(x*.057))
		c._r(x,0,8,roof,ROCK[0])
		c._r(x,roof,8,6,ROCK[1])
		if c._dice(0,3)==0:
			for i in 6: c._r(x+i,roof+i*4,13-2*i,5,ROCK[1+i%2])
	for x in FALLS:
		var top:int=y-c._dice(130,192)
		for side in [-1,1]:
			for j in 7:
				var px:int=x+side*(42+8*j)
				var h:int=c._dice(0,38)
				c._r(px,top+h,14,y-top-h,ROCK[j%3])
				c._r(px,top+h,14,4,ROCK[3])
		c._r(x-28,top,56,y-top+23,0x1d536e)
		for i in range(-24,27,6):
			c._r(x+i,top,4,y-top+23,0x367f97 if i%12 else 0x66b2b1)
		c._oval(x,top,33,5,0xa0e8d8)
		c._oval(x,y+21,37,5,0x6ab8bc)
	c._bridge(192,y,768)
	for x in [757,843]:
		c._r(x-4,y-153,9,85,0x271f39)
		c._r(x-2,y-153,3,85,0xa35245)
	c._r(739,y-154,122,10,0x232339)
	c._r(743,y-152,114,4,0xe39c4f)
	for x in [205,531,931]: c._lamp(x,y+8)

static func water(c,pan:int,y:int):
	var strength:float=c.sky.weather.y
	for x in FALLS:
		if x-pan< -48 or x-pan>c.w+48: continue
		for i in range(0,18,2 if c.eco else 1):
			var dy:=fposmod(c.t*(75+strength*35+i%5*10)+i*31,134)
			var px:int=x-pan+(i*19)%48-24
			c.draw_rect(Rect2(px,y-123+dy,2,8),Color("b1efed")*c.sky.light)
			var spread:=fposmod(c.t*20+i*11,35)
			c.draw_rect(Rect2(px+spread-17,y+20-sin(PI*spread/35)*8,4,2),Color("ceffff")*c.sky.light)

static func world(u,o:Vector2):
	var p:=o+Vector2(800,-68)
	if p.x<58+u.pad or p.x>u.w-u.pad-58: return
	var tone:int=u.d.get("rain_chord",0)
	var brush=preload("res://src/actors.gd").new(u,p,1)
	brush.scale_px=3
	brush.stamp(-6,-18,BELL,[u.ink,Color("8a4637"),Color("c47942"),u.gold,u.paper])
	for i in 2:
		var lit:bool=(tone&(1<<i))!=0
		u.box(p.x-16+i*25,p.y-10,7,5,u.mint if lit else u.slate)
	u.btn(p.x-53,p.y-101,106,38,"Regenglocke","rain_bell",u.village.weather in [2,3])
	u.buttons.append([Rect2(p.x-24,p.y-56,48,54),"rain_bell"])
