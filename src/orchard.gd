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
