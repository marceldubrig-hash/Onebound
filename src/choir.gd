extends RefCounted

const COAL=[Color("171329"),Color("39324c"),Color("665876"),Color("ef8c63"),Color("ffe2ac"),Color("ff5539")]
const RAM=[
	"..........00000...", "....000000344430..","..002222203003430.",
	".0221122203040340.", "02211111103300300.","021111111103330240",
	"011121111110005110",".01111111111111330","..000111000000000."]
const VEIL=[Color("211635"),Color("483267"),Color("9052a6"),Color("e497cd"),Color("ffedcc"),Color("8effff")]
const VOICE=[
	"......0......",".....040.....","...0034300...","..023343320..",
	".02344444320.","0124404044210","0124444444210","0123440443210",
	".01234443210.","..012333210..","...0122210...","....00100...."]
const STANDS=[160,550,940]

static func creature(a,id:int,t:float):
	if id==13:
		for i in 4:
			var x:int=[-7,-4,3,5][i]
			var lift:=roundi(maxf(0,sin(t*8+i*PI))*2)
			a.box(x,-5,2,5-lift,COAL[0])
			a.box(x,-2-lift,2,1,COAL[3])
		a.stamp(-9,-12+roundi(sin(t*4)),RAM,COAL)
	else:
		var y:=-24+roundi(3*sin(t*3))
		for i in [-1,1]:
			for j in 9:
				var dx:int=i*(4+roundi(sin(j*.45+t*4)*2))
				a.box(dx,y+9+j,2,2,VEIL[3 if j==8 else 1])
			a.box(i*8,y+3,1,5,VEIL[5])
		a.stamp(-6,y,VOICE,VEIL)
		if sin(t*5)>.25: a.box(-1,y+7,3,2,VEIL[0])

static func organ(c,y:int):
	for x in STANDS:
		for i in range(-6,7):
			var px:int=x+i*15
			var h:int=190-absi(i)*18
			c._r(px-7,y-h,15,h,0x21182f)
			c._r(px-5,y-h+2,11,h-2,0x53304c)
			c._r(px-3,y-h+2,3,h-2,0xa65a59)
			c._r(px-6,y-h+4,13,4,0xe89466)
			c._r(px-4,y-h+14,9,13,0x241d37)
		for j in 4:
			c._r(x-110+j*6,y-8-7*j,220-j*12,8,0x372039)
			c._r(x-110+j*6,y-8-7*j,220-j*12,2,0xa75e59)
		c._lamp(x,y-48)

static func pulse(c,pan:int,y:int):
	for x in STANDS:
		if x-pan< -120 or x-pan>c.w+120: continue
		for i in range(-6,7,2 if c.eco else 1):
			var rise:=fposmod(c.t*20+i*9+x,38)
			var px:int=x+i*15-pan
			var top:int=y-190+absi(i)*18
			var light:=Color("ffb365",.45+.4*sin(c.t*4+i*.7))
			c.draw_rect(Rect2(px-3,top+16,7,9),light)
			c.draw_rect(Rect2(px+sin(rise*.2)*4,top-rise,2,2),light)
