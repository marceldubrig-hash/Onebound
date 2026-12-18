extends RefCounted

# Pixel clusters are drawn back to front. The roots stay fixed during impact.
const Brush=preload("res://src/actors.gd")
const FOLIAGE=[Color("24223c"),Color("204047"),Color("246056"),Color("348264"),Color("60a564"),Color("9bc869"),Color("d9df80")]
const BARK=[Color("24223c"),Color("503447"),Color("79474a"),Color("aa6046"),Color("d68b51")]
const LEAVES=[
	".....00000.....",
	"...004655500...",
	"..05554445540..",
	".0544455444430.",
	"044435443343330",
	"033443333433230",
	"023333232332220",
	".0222322221120.",
	"..01122111000..",
	"....00000......"]
const TRUNK=[
	"..00......00...",
	"..030....0320..",
	"...030..0320...",
	"...02300320....",
	"....0243210....",
	".....043210....",
	"....0433210....",
	"....0432210....",
	"....0323210....",
	"....0343210....",
	"....0432110....",
	"...043322110...",
	"..04323322110..",
	".0332012310210.",
	"00000.0000.0000"]
const FRUIT=[Color("502d45"),Color("d65640"),Color("ff923c"),Color("ffe480")]

static func draw_tree(c:CanvasItem,pos:Vector2,index:int,seconds:float,phase:float):
	var a=Brush.new(c,pos,1)
	a.box(-22,-2,44,4,Color("22183188"))
	a.box(-15,-4,30,7,Color("22183166"))
	a.scale_px=2
	a.stamp(-7,-15,TRUNK,BARK)
	var kick:=clampf((phase-.48)*6,0,1)
	var sway:=roundi(sin(seconds*1.7+index)*.7+sin(kick*TAU)*(1-kick)*2)
	var leaves=FOLIAGE.duplicate()
	if index==1:
		leaves[4]=Color("4fa977")
		leaves[5]=Color("80c785")
	elif index==2:
		leaves[4]=Color("97ad55")
		leaves[5]=Color("ddc956")
	for p:Vector2i in [Vector2i(-15,-20),Vector2i(1,-21),Vector2i(-8,-24),Vector2i(-13,-26),Vector2i(-1,-27),Vector2i(-8,-32)]:
		a.stamp(p.x+sway,p.y,LEAVES,leaves)
	a.scale_px=1
	for p:Vector2i in [Vector2i(-19,-31),Vector2i(15,-38),Vector2i(-10,-50),Vector2i(3,-28),Vector2i(6,-47)]:
		a.stamp(p.x+2*sway,p.y,["..0..",".030.","03220","02210",".010."],FRUIT)
	for i in 4:
		var step:=fposmod(seconds*.28+i*.243+index*.17,1.0)
		var x:=roundi(-24+i*14+4*sin(step*9+i))
		a.box(x,-33+roundi(step*34),3,2,leaves[4+i%3])
	if phase>=.48 and phase<.78:
		var t:float=(phase-.48)/.30
		for i in 5:
			a.box(-7-roundi(t*(12+4*i)),-13-roundi(42*t*(1-t))+roundi(i*t*5),3,2,BARK[3+i%2])

# Baked ridge silhouette, bark and plank stacks. Branch tips move separately.
static func ridge(c,y:int):
	for x in range(34,1100,47):
		var h:int=c._dice(91,204)
		c._r(x-4,y-h,9,h,0x353048)
		c._r(x-2,y-h,3,h,0x825146)
		for j in 4:
			for k in range(0,39,3):
				var r:=3+floori(k*.6)+j*2
				c._r(x-r,y-h+j*23+k,2*r,4,[0x548566,0x34615e,0x255053,0x203949][j])
				if k%9==0: c._r(x-r,y-h+j*23+k,6,3,0x7d9961)
	c._house(615,y-68,46,1)
	c._curtain(615,y-123,25,0xbb633f)
	for x in [125,440,738,995]:
		for j in 3:
			for i in 4-j:
				var p:int=x+i*15+j*7
				c._oval(p,y-j*13-7,8,8,0x321f38)
				c._oval(p,y-j*13-7,6,6,0xc87b48)
				c._oval(p,y-j*13-7,3,3,0x7e4935)
		c._lamp(x+20,y-52)

static func pine(c:CanvasItem,pos:Vector2,index:int,seconds:float,phase:float):
	var a=Brush.new(c,pos,1)
	var kick:=clampf((phase-.48)*6,0,1)
	var sway:=roundi(2*sin(seconds*1.6+index)+sin(kick*TAU)*(1-kick)*5)
	a.box(-9,-70,18,70,BARK[0])
	a.box(-6,-68,12,68,BARK[2])
	a.box(-4,-68,4,68,BARK[4])
	var tips:=Color("d4cd58") if index==4 else Color("8ccd78")
	for j in 3:
		var offset:=roundi(sway*(1+j)*.33)
		var y:=-64-15*j
		for k in range(0,36,3):
			var radius:=3+floori(k*(.88-j*.13))
			a.box(offset-radius,y+k,radius*2,5,FOLIAGE[0])
			a.box(offset-radius+2,y+k,radius*2-4,3,FOLIAGE[2+j])
			if k%6==0: a.box(offset-radius+2,y+k,4,2,tips)
	for j in (3 if index==4 else 1):
		var py:=-25+roundi(fposmod(seconds*3+j*6,18))
		a.box(-7,py,6,6,BARK[1])
		a.box(-6,py,4,4,Color("ffb43c"))
		a.box(-6,py,2,2,Color("fff3b1"))
	if phase>=.48 and phase<.78:
		var t:float=(phase-.48)/.30
		for i in 5: a.box(-7-roundi(t*(12+4*i)),-13-roundi(42*t*(1-t))+roundi(i*t*5),3,2,BARK[3+i%2])
