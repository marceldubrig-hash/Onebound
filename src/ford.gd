extends RefCounted
const A=preload("res://src/actors.gd")
const R=preload("res://src/routes.gd")
const TREES=[Vector2i(142,138),Vector2i(309,102),Vector2i(695,161),Vector2i(1022,134)]
const HERON=[
	".....00000......","....023332000...","44444330330000..",
	".44402332.......",".....0023.......","......023.......",
	".......023......","........023.....",".......023......",
	"......0230000...",".....023322110..",".....0322111110.",
	".....02111220000","......000000....",".......4.4......",
	".......4.4......",".......4.4......","......44.4......"]

static func banks(c,y:int):
	for tree in TREES:
		for i in tree.y:
			var x:int=tree.x+roundi(10*sin(i*.043))
			c._r(x-7,y-i,15,2,0x30293e)
			c._r(x-4,y-i,8,2,0x71484b)
			c._r(x-4,y-i,2,2,0xaf7251)
		for j in 17:
			var dx:int=j*8-64
			var top:int=y-tree.y+roundi(absf(dx)*.34)
			c._oval(tree.x+dx,top,c._dice(12,21),c._dice(13,23),0x255554)
			c._oval(tree.x+dx,top-6,14,14,0x428665)
			c._oval(tree.x+dx,top-14,10,7,0x90ba61)
	c._bridge(256,y,640)
	c._house(790,y-68,44,1)
	c._curtain(790,y-117,23,0x247776)
	for x in [263,464,880]: c._lamp(x,y-39)

static func sway(c,pan:int,y:int):
	for tree in TREES:
		if tree.x-pan< -85 or tree.x-pan>c.w+85: continue
		for j in range(0,17,2 if c.eco else 1):
			var dx:int=j*8-64
			var top:int=y-tree.y+roundi(absf(dx)*.34)
			var drift:float=sin(c.t*1.4+j*.48+tree.x)*3.0+c.sky.weather.x*12
			var length:int=6+(tree.x+j*7)%11
			for i in length:
				var x:int=tree.x-pan+dx+roundi(drift*i/length)
				c.draw_rect(Rect2(x,top+i*4,2,5),Color("306656")*c.sky.light)
				c.draw_rect(Rect2(x-2+i%2*4,top+i*4,3,3),Color("9ebe58" if i%3==0 else "669946")*c.sky.light)
	for i in 12:
		var x:=roundi(fposmod(c.t*22+i*79,620))+265-pan
		var py:=y+21+(i*29)%44
		c.draw_rect(Rect2(x,py,12,2),Color("b1e2bb")*c.sky.light)
		c.draw_rect(Rect2(x+3,py-2,6,2),Color("639863")*c.sky.light)

static func world(u,o:Vector2):
	var p:=o+Vector2(855,-68)
	if p.x<45 or p.x>u.w-45: return
	var bird=A.new(u,p,1)
	bird.scale_px=3
	bird.stamp(-8,-18,HERON,[u.ink,Color("586582"),Color("a7c7cf"),u.paper,u.gold])
	if sin(u.time*2.7)>.95: u.box(p.x-6,p.y-48,3,3,u.paper)
	u.btn(p.x-42,p.y-95,84,38,"Frau Rei","heron")
	u.buttons.append([Rect2(p.x-26,p.y-55,52,54),"heron"])

static func caught(d:Dictionary)->int:
	return d.get("catches",{}).get(4,{}).get("count",0)

static func claim(d:Dictionary)->bool:
	if d.zone!=R.FORD or d.get("rei",false) or caught(d)<3: return false
	d.rei=true
	d.runes+=2
	return true

static func weave(d:Dictionary)->bool:
	if d.zone!=R.FORD or not d.get("rei",false) or d.get("silk",0)<24: return false
	d.silk-=24
	d.ward=d.get("ward",0)+1
	return true

static func draw(u):
	var done:bool=u.d.get("rei",false)
	u.center(268,23,"Frau Rei · Amt für nasse Angelegenheiten",16,u.gold)
	if done:
		u.center(268,63,"„Dein Fangbuch ist in Ordnung. Bis auf den Eintrag von morgen.“",13,u.paper,520)
		u.center(268,96,"Die Tinte auf der letzten Seite ist noch nass.",12,u.haze)
		u.center(268,133,"Schilfseide %d / 24   ·   Schutzsiegel %d"%[u.d.get("silk",0),u.d.get("ward",0)],13,u.mint)
	else:
		u.center(268,59,"„Drei Weidensilber muss ich zählen. Die schwimmen ständig weg.“",13,u.paper,520)
		u.center(268,91,"Glanzfliege am Ufer · Die Fische darfst du behalten.",12,u.haze)
		u.center(268,128,"Weidensilber im Fangbuch   %d / 3"%mini(3,caught(u.d)),15,u.mint)
	u.btn(6,168,250,45,"Fangbuch","fish_book")
	if not done and caught(u.d)>=3: u.btn(267,168,261,45,"Fänge zeigen · 2 Runen","show_fish",true)
	elif done: u.btn(267,168,261,45,"Schutzsiegel weben","weave",u.d.get("silk",0)>=24)
	else: u.btn(267,168,261,45,"Zurück zum Fluss","close",true)
