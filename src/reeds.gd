extends RefCounted

const HOPPER=[
	"..............00...00","...............00.00.",
	"....00000.....00000..","...0233320...0333330.",
	"..0230002200023440440","..020...0233323440440",
	".020..000233332233330",".02000222333222322220",
	"02002333322211112200.","000222211115555100...",
	"..01111555555510.....","...000011111100......",
	".......000000........"]
const MOTH=[
	"...00.....00...","....00...00....",".....00000.....",
	"....0222220....","...023333320...","...034404430...",
	"...034404430...","....0233320....","....0111110....",
	".....04440.....",".....03330.....",".....04440.....",
	"......030......","......000......"]
const WING=[
	"00000......","0122200....","01233220...","012344320..",
	".012343320.",".012233220.","..01122210.","...0011100.",
	"....01220..","...0124320.","...0123320.","....01100..",".....00...."]
const GREEN=[Color("232039"),Color("245461"),Color("61ab68"),Color("b8e760"),Color("fff6cc"),Color("eeaa46")]
const AMBER=[Color("232039"),Color("673858"),Color("c05059"),Color("ffab55"),Color("fff5ac")]

static func creature(a,id:int,t:float):
	if id==7:
		var leap:=maxf(0,sin(t*5))
		var y:=-17-roundi(8*leap)
		for foot in [-8,4]:
			var x:int=foot-roundi(3*leap)
			a.box(x,y+11,2,6,GREEN[0])
			a.box(x,y+15,6,2,GREEN[0])
			a.box(x+1,y+15,3,1,GREEN[3])
		a.stamp(-11,y,HOPPER,GREEN)
		if leap>.6: a.box(-14,y+8,4,1,GREEN[4])
	else:
		var y:=-25+roundi(3*sin(t*4))
		var lift:=roundi(3*sin(t*16))
		var facing:int=a.facing
		for side in [-1,1]:
			a.facing=side
			a.stamp(-14,y+lift,WING,AMBER)
		a.facing=facing
		a.stamp(-7,y,MOTH,AMBER)
		a.box(-1,y+10,3,2,AMBER[4] if lift>0 else AMBER[3])

static func spool(u,p:Vector2):
	u.box(p.x-6,p.y-7,12,14,u.ink)
	for y in [-6,4]: u.box(p.x-5,p.y+y,10,2,u.gold)
	for i in 4:
		u.box(p.x-4,p.y-4+i*2,8,2,u.mint)
		u.box(p.x-4+i,p.y-4+i*2,3,1,u.paper)

# A bent aqueduct behind the boardwalk, with hollow stone arches.
static func banks(c,y:int):
	for x in [100,413,726]:
		for i in range(-152,153,4):
			var rise:=roundi(161*sqrt(1.0-pow(i/153.0,2)))
			var top:int=y-20-rise
			c._r(x+152+i,top,5,26,0x263957)
			c._r(x+152+i,top+3,4,17,0x447275 if i%24 else 0x365466)
			c._r(x+152+i,top-3,5,6,0x6daa68)
			if i%20==0: c._r(x+152+i,top+3,3,c._dice(5,20),0x357358)
		c._r(x-11,y-52,24,54,0x263957)
		c._r(x-8,y-51,17,52,0x486570)
		c._lamp(x,y-48)
	c._bridge(192,y,768)
	for x in [72,164,368,648,740,964,1012]:
		for i in range(13):
			var h:int=c._dice(14,48)
			c._r(x+i*3,y-h,3,h,0x316455)
			c._r(x+i*3,y-h,1,h,0x85b259)

static func wind(c,pan:int,y:int):
	var light:Color=c.sky.light
	var breeze:float=c.sky.weather.x
	for root in [84,156,361,645,738,950,1016]:
		var start:int=root-pan
		if start< -52 or start>c.w+24: continue
		for j in range(0,7,2 if c.eco else 1):
			var phase:float=c.t*1.7+root*.02+j*.4
			var bend:float=sin(phase)*5+10*breeze
			var height:int=5+(root+j*3)%5
			for i in height:
				var x:int=start+j*5+roundi(bend*pow((i+1.0)/height,2))
				var top:int=y-6*(i+1)
				c.draw_rect(Rect2(x,top,3,7),Color("8ab25e")*light)
				if i==height-1:
					c.draw_rect(Rect2(x-1,top-10,5,12),Color("853f36")*light)
					c.draw_rect(Rect2(x,top-10,2,9),Color("ffc265")*light)
			if not c.eco and j%2==0:
				c.draw_rect(Rect2(start+roundi(sin(phase)*17),y-70+roundi(cos(phase*.7)*22),3,2),Color("ffed87"))
