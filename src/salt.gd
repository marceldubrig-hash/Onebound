extends RefCounted

const PEARL=[Color("251e40"),Color("644069"),Color("c25980"),Color("ff98a1"),Color("fff0d6"),Color("73f6ed")]
const MOLCH=[
	"0..0.....000.00.","03030...04440440","0233000034043400",
	".023223333333330","..01223333443330","...011224444440.",
	"....0000000000.."]
const JELLY=[
	".....00000.....","...004445400...","..04455333440..",
	".0433333223340.",".0332233332330.","032204333402230",
	"023300333003320","012333444333210",".0011000001100."]
static func creature(a,id:int,t:float):
	if id==11:
		for i in 8:
			var h:=roundi(2*sin(t*6+i*.6))
			a.box(-7-i,-5+h,2,3,PEARL[2])
		for i in [-1,1]:
			a.box(4*i+roundi(sin(t*7)*i)-2,-3,4,3,PEARL[1])
		a.stamp(-8,-9,MOLCH,PEARL)
	else:
		var y:=-24+roundi(3*sin(t*3))
		for i in range(-4,5,2):
			for j in 10-abs(i):
				a.box(i+roundi(sin(t*4+i+j*.4)),y+8+j,1,2,PEARL[5 if j%5==0 else 3])
		a.stamp(-7,y,JELLY,PEARL)

static func bank(c,y:int):
	for row in 3:
		for x in range(-120,1100,144):
			var top:int=y-136+row*48+int(sin(x*.04+row)*14)
			var left:int=x+row*34
			c._r(left,top,144,y-top,0x844973)
			c._r(left,top,144,14,0xffcfbb)
			c._r(left+4,top+2,136,9,0x68bbbf)
			for i in 8:
				c._r(left+i*18,top+14,16,6+abs(x+i*7)%23,0xcb7291)
	for x in [57,324,588,964]:
		for i in 5:
			var h:int=50-abs(i-2)*15
			c._r(x+i*9,y-h,9,h,0xf195a4)
			c._r(x+i*9,y-h,3,h,0xffd5bd)
			c._r(x+i*9+2,y-h-4,5,5,0xfff1de)

static func sparkle(c,pan:int,y:int):
	for i in range(0,40,2 if c.eco else 1):
		var x:int=(i*173)%1080-pan
		if x<0 or x>c.w: continue
		var cycle:=fposmod(c.t*.45+i*.31,1)
		var dy:=y-12-i%4*29-cycle*19
		var size:=roundi(3*sin(cycle*PI))
		c.draw_rect(Rect2(x-size,dy,2*size+1,1),PEARL[4]*c.sky.light)
		c.draw_rect(Rect2(x,dy-size,1,2*size+1),PEARL[4]*c.sky.light)
