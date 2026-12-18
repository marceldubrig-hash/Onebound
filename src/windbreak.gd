extends RefCounted

const OWL=[
	"00..............00","0200..........0020","012200000000002210",
	"012322233332223210","022234433334432220","023440044440044320",
	"023405504405504320","023405504405504320","012440044440044210",
	"012334443344433210",".0122223663222210.",".0112322662232110.",
	"..01223233232210..","..01122322322110..","...011222222110...","....0000000000...."]
const KITE=[
	"........00........",".......0440.......","......043340......",
	".....04333340.....","....0433223340....","...043224422340...",
	"..04322455422340..",".0432245555422340.","043224555555422340",
	".0444400550044440.","..01220055002210..","...012244442210...",
	"....0123333210....",".....01233210.....","......012210......",
	".......0110.......","........00........"]
const BARK=[Color("251e37"),Color("513349"),Color("a65138"),Color("e58d47"),Color("fff0c8"),Color("27283f"),Color("ffba36")]
const SKY=[Color("251e37"),Color("273261"),Color("276b91"),Color("4bcecc"),Color("fff6cb"),Color("ef615c")]
const POLES=[100,365,731,988]
const HUB=Vector2(516,-148)

static func creature(a,id:int,t:float):
	if id==9:
		var y:=-19+roundi(sin(t*4))
		for sign_x in [-1,1]:
			a.box(sign_x*4-2,-4,5,4,BARK[0])
			a.box(sign_x*4-1,-3,3,2,BARK[6])
			var lift:=roundi(3*maxf(0,sin(t*6)))
			a.box(sign_x*10-2,y+7-lift,5,8,BARK[0])
			a.box(sign_x*10-1,y+8-lift,3,5,BARK[2])
		a.stamp(-9,y,OWL,BARK)
		if fposmod(t,3.8)<.14:
			for x in [-6,2]: a.box(x,y+6,4,2,BARK[1])
	else:
		var y:=-32+roundi(3*sin(t*3))
		for i in 12:
			var x:=roundi(sin(i*.54-t*6)*(1+i*.36))
			a.box(x-1,y+15+i,2,2,SKY[0])
			if i in [3,7,11]: a.box(x-3,y+15+i,6,2,SKY[5])
		a.stamp(-9,y,KITE,SKY)

static func bank(c,y:int):
	for x in [46,178,320,635,830,1030]:
		var h:int=c._dice(80,151)
		for j in h:
			var px:int=x+roundi(j*.25)
			c._r(px-7,y-j,14,2,0x2d233a)
			c._r(px-4,y-j,5,2,0x935045)
			if j%27==9: c._r(px,y-j,25,4,0x503047)
		c._oval(x+int(h*.25)+20,y-h,42,16,0x38594b)
		c._oval(x+int(h*.25)+33,y-h-8,43,11,0x80a055)
	for x in POLES:
		c._r(x-3,y-136,6,136,0x342139)
		c._r(x-1,y-136,2,136,0xc9794b)
		c._lamp(x,y-98)
	for j in 145:
		var width:=44-int(j*.16)
		c._r(int(HUB.x)-width,y-j,width*2,1,0x362b48)
		c._r(int(HUB.x)-width+4,y-j,width+5,1,0xba6a4c if j%15 else 0x7d4445)
	for j in 6:
		c._r(475+j*6,y-135-j*5,82-12*j,6,0x274457)
		c._r(475+j*6,y-135-j*5,82-12*j,2,0x54a59e)

static func flags(c,pan:int,y:int):
	var light:Color=c.sky.light
	var gust:float=c.sky.weather.x
	var center:=Vector2(-pan,y)+HUB
	var phase:float=c.t*1.1+.2*sin(c.t*2)
	for j in 4:
		var axis:=Vector2.from_angle(phase+j*PI/2)
		for i in range(0,65,3):
			var p:Vector2=(center+axis*i).round()
			c.draw_rect(Rect2(p-Vector2(2,2),Vector2(5,5)),Color("40273e")*light)
			if i>14:
				for k in range(3,14,3):
					var edge:Vector2=(p+axis.orthogonal()*k).round()
					c.draw_rect(Rect2(edge,Vector2(4,4)),(Color("f37454") if i<24 or i>56 else Color("ffedb9"))*light)
	c.draw_circle(center,8,Color("422438")*light)
	c.draw_circle(center,5,Color("ffb94b")*light)
	for x in POLES:
		if x-pan>c.w or x-pan< -80: continue
		for i in range(0,48,2):
			var top:=y-134+roundi((3+gust*4)*sin(i*.18-c.t*6+x)*i/48)
			c.draw_rect(Rect2(x-pan+i,top,2,17-int(i/3)),Color("da4c4a")*light)
			c.draw_rect(Rect2(x-pan+i,top,2,2),Color("ffce6b")*light)
