extends RefCounted
## Pixel modules. All coordinates refer to the unmirrored boot anchor.
const INK = Color("232039")
const DEEP = Color("38415b")
const JADE = Color("36b9a2")
const GOLD = Color("ffcb71")
const RED = Color("ef6656")
const WHITE = Color("fff0cc")
const SKIN = [Color("ffdbad"),Color("eaaa76"),Color("bc7754"),Color("84483e")]
const HAIR = [Color("36304c"),Color("b54737"),Color("aeb6d1"),Color("703a72")]
const EYES = [Color("8f4834"),Color("248a72"),Color("3c77bc"),Color("ec9f3a")]
const CLOTH = [Color("b53e4a"),Color("248c79"),Color("7257af"),Color("cb6b32")]
const GLOW = [Color("ff9654"),Color("76fac5"),Color("cf91ff"),Color("87dfff")]

var canvas: CanvasItem
var anchor: Vector2
var facing: int
var flash := false
var scale_px := 1

func _init(c:CanvasItem,p:Vector2,dir:int):
	canvas = c
	anchor = p.round()
	facing = -1 if dir < 0 else 1

func box(x:int,y:int,w:int,h:int,col:Color):
	var left := x if facing > 0 else -x-w
	canvas.draw_rect(Rect2(anchor + Vector2(left,y)*scale_px,Vector2(w,h)*scale_px),WHITE if flash and col!=INK else col)

# Pixel-line brush for articulated limbs, bowstrings and discrete blade poses.
func stroke(x:int,y:int,u:int,v:int,width:int,col:Color):
	var count := maxi(1,maxi(absi(x-u),absi(y-v)))
	var k := width >> 1
	for i in count+1:
		var s := float(i)/count
		box(roundi(x+(u-x)*s)-k,roundi(y+(v-y)*s)-k,width,width,col)

func stamp(x:int,y:int,rows:Array,palette:Array):
	for line:String in rows:
		var i := 0
		while i<line.length():
			var j := i+1
			while j<line.length() and line[j]==line[i]:
				j+=1
			if line[i]!=".":
				box(x+i,y,j-i,1,palette[line.unicode_at(i)-48])
			i=j
		y+=1

static func hero(c:CanvasItem,p:Vector2,d:Dictionary,state:String,t:float,dir:int):
	var a = new(c,p,dir)
	a.person(d,state,t)

func person(d:Dictionary,state:String,t:float):
	var job := int(d.get("job",0))
	var armor := int(d.get("armor",0))
	var plus := int(d.get("plus",0))
	var hair := int(d.get("hair",0))
	var female := bool(d.get("female",false))
	var skin:Color = SKIN[int(d.get("skin",0))]
	var locks:Color = HAIR[int(d.get("color",0))]
	var robe:Color = CLOTH[job]
	var lining:Color = robe.darkened(.4)
	var metal:Color = [DEEP,Color("98bac7"),GOLD][armor]
	var walking := state=="run" or state=="climb"
	var step := sin(floor(t*12.0)*PI/3.0)
	var bounce := roundi(absf(step)*2.0) if walking else int(sin(t*3.1)>.25)
	var swing := state=="attack" or state=="skill"
	var phase := clampi(floori(t*20),0,8) if swing else -1
	var offset := 0
	if swing:
		offset = [-2,-3,-3,-1,4,5,4,2,1][phase]
		bounce = -int(phase>3)
	match state:
		"jump": bounce=2
		"land","block": bounce=-3
		"hurt": offset=-4; bounce=-2
		"dead":
			box(-14,-4,25,4,INK)
			box(-13,-6,16,5,robe)
			box(-10,-6,3,5,GOLD)
			head(d,6,-1,locks,skin,hair,female,true)
			return
		"respawn":
			for i in 8:
				box(-12+i*4,-int(fposmod(t*40+i*13,48)),1,4,GOLD)
	# Trailing scarf, a second fork added with the first armor.
	var x := offset
	var y := -bounce
	var drift := roundi(sin(t*5))
	var reach := 17 if walking else 12
	box(x-reach,y-20+drift,reach-2,5,INK)
	box(x-reach+1,y-19+drift,reach-3,3,robe)
	box(x-reach+2,y-19+drift,1,3,GOLD)
	if armor>0:
		box(x-10,y-18,8,13,INK)
		box(x-9,y-17,6,11,lining)
		box(x-9,y-8,6,1,metal)
	# Feet move independently while the pelvis follows the same keyframe.
	for side in [-1,1]:
		var stride := roundi(step*4)*int(side) if walking else 0
		var knee := maxi(stride,0)
		if state=="jump": knee = 5 if side>0 else 1
		var foot := int(side)*4+stride
		stroke(x+side*3,y-10,foot,-7-knee,6,INK)
		box(foot-3,-9-knee,6,9,INK)
		box(foot-2,-9-knee,4,5,DEEP)
		box(foot-3,-4-knee,8,4,INK)
		box(foot-2,-4-knee,4,1,GOLD if armor>0 else robe)
		box(foot-2,-2-knee,6,1,Color("88605a"))
	var waist := 5 if female else 6
	box(x-7,y-23,14,14,INK)
	box(x-waist,y-22,waist*2,11,robe)
	box(x-6,y-19,4,9,lining)
	box(x-7,y-13,15,4,INK)
	box(x-6,y-12,13,2,robe)
	box(x-3,y-12,1,2,GOLD)
	stroke(x-3,y-21,x+2,y-16,2,WHITE)
	stroke(x+4,y-21,x-2,y-15,2,metal if armor else DEEP)
	if female:
		box(x-8,y-10,16,3,INK)
		box(x-7,y-10,14,2,lining)
		box(x-6,y-9,12,1,robe)
	box(x-6,y-15,12,2,INK)
	box(x+1,y-15,3,2,GOLD)
	box(x-8,y-21,6,7,INK)
	box(x-7,y-20,4,5,metal if armor else lining)
	box(x-7,y-20,4,1,WHITE if armor else robe)
	box(x-7,y-15,4,3,skin)
	head(d,x,y-21,locks,skin,hair,female,state=="hurt" or fposmod(t,4.0)>3.84)
	var hx := x+int([7,14,7,10][job])
	var hy := y-14
	if walking:
		hy -= roundi(step*3)
		if state=="climb": hy-=7
	if swing:
		hx += [-3,-4,-4,-1,4,5,4,2,0][phase]
		hy += [-5,-9,-10,-9,-4,-3,-2,-1,0][phase]
	if job==1 and swing:
		hx=x+15
		hy=y-18
	if state=="block":
		hy-=4
	stroke(x+5,y-18,hx,hy,6,INK)
	stroke(x+5,y-18,hx,hy,4,robe)
	if not d.get("npc",false) and state!="climb":
		weapon(hx,hy,job,plus,phase,state=="skill")
		if job==0 or state=="block":
			var sx := x+10 if state=="block" else x-7
			stamp(sx-4,y-19,[".0000000.","012222210","013333310","013323310","013222310","013323310","013333310",".0133310.","..01210..","...000..."],[INK,metal,GOLD,lining])
	box(hx-2,hy-2,5,5,INK)
	box(hx-1,hy-1,3,3,skin)
	box(hx-1,hy-1,3,1,skin.lightened(.3))

func head(d:Dictionary,x:int,y:int,h:Color,s:Color,style:int,female:bool,blink:bool):
	var dark := h.darkened(.32)
	var shine := h.lightened(.28)
	var shade := s.darkened(.23)
	var eye:Color = EYES[int(d.get("eyes",0))]
	var f := int(d.get("face",0))
	var hat := int(d.get("armor",0))==2
	if style==1 or style==2:
		var px := x-12 if style==1 else x-6
		var py := y-19 if style==1 else y-23
		stamp(px,py,["..00000..",".0122210.","012332210","012222210","011222110",".0111110.","..04440.."],[INK,dark,h,shine,GOLD])
		if style==1:
			box(px-1,py+5,5,11,INK)
			box(px,py+5,3,9,h)
			box(px-2,py+13,4,3,dark)
	if female:
		box(x-9,y-12,6,16,INK)
		box(x-8,y-11,4,14,dark)
		box(x-8,y-10,1,10,h)
	stamp(x-9,y-18,[
		".....00000000......",
		"...002222222200....",
		"..02222333222220...",
		".0223332222222220..",
		".02222222222222220.",
		"022222222222222220.",
		"012222222225225220.",
		"012222222255255520.",
		"012221222544544440.",
		"011211215444444440.",
		".01155154444444440.",
		".01545144444444440.",
		"..0155144444444440.",
		"...011154444444440.",
		"....0115544444440..",
		".....00555555550...",
		".......00000000...."
	],[INK,dark,h,shine,s,shade])
	if style==3:
		for j in 4:
			stroke(x-8+j*4,y-15,x-10+j*5,y-19+(j%2),4,INK)
			stroke(x-8+j*4,y-14,x-10+j*5,y-18+(j%2),2,h)
	if style==0 and not female:
		box(x-8,y-11,5,2,RED)
		box(x-7,y-11,1,2,GOLD)
	if female:
		box(x-9,y-11,4,3,RED)
		box(x-8,y-12,2,5,RED)
		box(x-8,y-10,2,1,GOLD)
		box(x-4,y-6,1,3,GOLD)
		box(x-5,y-4,2,1,WHITE)
	if hat:
		box(x-8,y-15,17,4,INK)
		box(x-7,y-14,15,2,GOLD)
		stroke(x+2,y-13,x-2,y-19,2,GOLD)
		stroke(x+2,y-13,x+6,y-19,2,GOLD)
		box(x+1,y-14,3,3,RED)
	for i in [x-1,x+5]:
		if blink:
			box(i,y-6,3,1,INK)
		else:
			box(i,y-8,3,3,INK)
			box(i+1,y-6,2,1,eye)
			box(i,y-8,1,1,WHITE)
			if female: box(i-1,y-8,1,1,INK)
			if f==1: box(i,y-10,3,1,INK)
	if f==2:
		box(x-2,y-5,1,1,shade)
		box(x,y-4,1,1,shade)
		box(x+6,y-5,1,1,shade)
	if f==3: stroke(x-2,y-4,x,y-6,1,RED)
	box(x+2,y-4,2,1,Color("953e3b") if f!=1 else INK)

func weapon(x:int,y:int,job:int,plus:int,phase:int,special:bool):
	var glow:Color = GLOW[job]
	var core := glow if plus>4 else Color("acd8df")
	var trim := GOLD if plus>1 else DEEP
	var hit := phase>=4 and phase<=6
	if job==0 or job==2:
		var aim := Vector2(9,-15)
		if phase>=0:
			aim = [Vector2(3,-18),Vector2(-6,-19),Vector2(-8,-18),Vector2(7,-18),Vector2(19,-7),Vector2(20,1),Vector2(16,9),Vector2(15,6),Vector2(13,-6)][phase]
		var tip := Vector2(x,y)+aim
		var n := aim.normalized()
		var base := Vector2(x,y)+n*4
		var crossbar := n.orthogonal()*4
		if hit:
			for i in 13:
				var point := Vector2(x,y)+Vector2(22,0).rotated((phase-5)*.49-i*.12)
				box(roundi(point.x),roundi(point.y),2,3 if special else 2,glow)
		stroke(x,y,int(tip.x),int(tip.y),5,INK)
		stroke(x,y,int(tip.x),int(tip.y),3,core)
		stroke(x,y-1,int(tip.x),int(tip.y)-1,1,WHITE)
		stroke(roundi(base.x-crossbar.x),roundi(base.y-crossbar.y),roundi(base.x+crossbar.x),roundi(base.y+crossbar.y),2,trim)
		if job==2:
			for k in [7,11,15]:
				box(x+roundi(n.x*k)-1,y+roundi(n.y*k)-1,2,2,glow)
	elif job==1:
		var pull := 12 if phase==0 else 8 if phase==1 else 4
		for side in [-1,1]:
			stroke(x,y,x-5,y+side*12,4,INK)
			stroke(x,y,x-5,y+side*12,2,trim if plus>1 else Color("c98254"))
			stroke(x-5,y+side*12,x-pull,y,1,WHITE)
			box(x-6,y+side*12,3,2,glow)
		if phase==0:
			var end := x-pull+17
			stroke(end-15,y,end,y,1,WHITE)
			box(end-2,y-1,3,3,glow)
	else:
		var shift := 7 if hit else 4
		stroke(x-shift,y+11,x+shift,y-17,4,INK)
		stroke(x-shift,y+11,x+shift,y-17,2,Color("b96745"))
		stamp(x+shift-4,y-20,["...000...","..01210..","000000000",".0333330.",".0344430.",".0344430.",".0333330.",".0000000.","...020...","...030..."],[INK,trim,GOLD,RED,WHITE])
	if special and hit:
		match job:
			0:
				for k in 9:
					var v := Vector2(17,0).rotated((phase-5)*.49-k*.16)
					box(x+roundi(v.x),y+roundi(v.y),2,2,WHITE)
			1:
				for k in [-1,1]:
					stroke(x-2,y+7*k,x+6,y+3*k,1,glow)
					stroke(x+6,y+3*k,x+10,y+3*k,1,WHITE)
			2:
				stamp(x+14,y-6,["...1...","..101..",".10.01.","10.1.01",".10.01.","..101..","...1..."],[glow,WHITE])
			3:
				for k in 12:
					var v := Vector2(10,0).rotated(k*PI/6+phase*.14)
					box(x+7+roundi(v.x),y-16+roundi(v.y),2,2,glow)
	if (special and hit) or plus>=7:
		for k in 5:
			var px := x+4+((k*7+phase*2)%17)
			var py := y-14+((k*9+phase)%23)
			box(px-1,py,3,1,glow)
			box(px,py-1,1,3,WHITE)

static func mob(c:CanvasItem,p:Vector2,id:int,t:float,dir:int,hurt:bool):
	var a = new(c,p,dir)
	a.flash = hurt
	a.creature(id,t)

func creature(id:int,t:float):
	var bob := roundi(sin(t*4.0))
	var beat := roundi(sin(t*9.0))
	var float_y := -7+bob*2
	match id:
		0: # Blattmops
			box(-7,-4,5,4,INK)
			box(3,-4,5,4,INK)
			box(-6,-3,3,2,WHITE)
			box(4,-3,3,2,WHITE)
			var leaf := [INK,Color("236064"),JADE,Color("a7e373"),WHITE,Color("dba473"),RED]
			stamp(-14,-14+beat,[".0000..","023320.","020020.","010220.","01120..",".01110."],leaf)
			stamp(-9,-25+bob,[
				"..........00000.....",
				".........023320.....",
				"........023220......",
				"....000001110..000..",
				"....02332100..0220..",
				".....0111200000210..",
				"..0000112333332100..",
				".023321233333332220.",
				".022212222222222220.",
				".0121144444444442210",
				".0111444444444444210",
				".0214444004444004410",
				"02114444004444004410",
				"02114444444004444410",
				"02114455440440445510",
				"0122144444466444410.",
				"012221544444444410..",
				".0112215555555510...",
				"..01111111111110....",
				"...000000000000....."
			],leaf)
			box(-6,-7+bob,13,4,Color("236064"))
			box(-5,-6+bob,10,1,JADE)
		1: # Glutspatz
			var bird := [INK,Color("923944"),RED,Color("ff9856"),GOLD,WHITE]
			stamp(-15,float_y-12,["0000000..","02333220.",".01222220","..0011120","..0232220","...000000"],bird)
			stamp(-8,float_y-20,[
				".......00..........",
				"....00.030.........",
				"....030032000......",
				".....022333320.....",
				"....02333333320....",
				"...0233322222220...",
				"..02222225555520...",
				".022222255500550...",
				".0122222555005500..",
				"012222225555554440.",
				"012222225555543330.",
				"01122222255555000..",
				".01122225555550....",
				"..011225555550.....",
				"...0111555540......",
				"....00000000.......",
				"......04.04........"
			],bird)
			stamp(-13,float_y-14+beat*3,["00000000..","023333220.",".022222220","..01222210","..0222210.","...01210..","....000..."],bird)
			for i in 3:
				box(-12+i*4,float_y-3+((i+beat)%3),1,2,GOLD)
		2: # Brückenkrabbe
			var crab := [INK,Color("953b44"),RED,Color("ff9958"),WHITE,GOLD]
			for i in [-1,1]:
				for j in 3:
					var foot := int(i)*(10+j*3)
					stroke(i*6,-7,foot,-6+j+beat,4,INK)
					stroke(foot,-6+j+beat,foot+i,-2,3,INK)
					stroke(i*6,-7,foot,-6+j+beat,2,RED)
				stroke(i*8,-7,i*14,-12+beat,4,INK)
				stamp(i*14-5,-23+beat,["..00...00..",".030...030.","0330...0330","03220.02220","03222022220","02222222210",".012222110.","..0111110..","...00000..."],crab)
			stamp(-10,-19+bob,[
				".....000.....000.....",
				"....04440...04440....",
				"....04000...04000....",
				"....04000...04000....",
				"...000200000002000...",
				"..02333333333333220..",
				".0233553322233553220.",
				"023333322222222222210",
				"022222222222222222210",
				"012222222000222222110",
				".0111222222222211110.",
				"..01111444444411110..",
				"...011144444441110...",
				"....0011111111100....",
				"......000000000......"
			],crab)
		3: # Nebelkarpfen
			var koi := [INK,Color("39538a"),Color("4c9ecd"),Color("7ee4e5"),WHITE,RED,GOLD]
			stamp(-17,float_y-17+beat*2,["0000......","032200....","03222200..",".03222220.","..01221220","...0111220","..0122210.",".0222210..","0322100...","02100.....","000......."],koi)
			stamp(-10,float_y-21,[
				".....000000.............",
				"......0322200...........",
				"......032332200.........",
				"......012322210.........",
				"....0000000000000.......",
				"...0333334444555500.....",
				"..032233444455555440....",
				".02232333444455544440...",
				"022232233344444400440...",
				"012222322334444400440...",
				".012222222344444444460..",
				"..011222222344444446600.",
				"...01111122333333330....",
				"....000111122222220.....",
				".......00000000000......"
			],koi)
			stamp(-4,float_y-12+beat,["..00000.",".0333210","0322210.","022110..","00000..."],koi)
			stroke(10,float_y-9,15,float_y-5+beat,1,GOLD)
			box(16,float_y-17-bob,2,2,Color("acf7ff"))
		4: # Siegelgeist
			var ghost := [INK,Color("685b94"),Color("aaa1d6"),Color("d8e6e5"),WHITE,RED,GOLD]
			stamp(-10,float_y-24,[
				".......000000.......",
				".....0044444400.....",
				"....044444444440....",
				"...04444444444440...",
				"..0444444444444430..",
				"..0443333333333330..",
				".043300000000000330.",
				".043000000000000030.",
				".043000660000660030.",
				".043000660000660030.",
				".043000000000000030.",
				".043300000000000330.",
				".043333333333333330.",
				".044445555555554430.",
				".034444440604444330.",
				"03234444406044443230",
				"03034444400044433030",
				"00.03444444444330.00",
				"...03444444443320...",
				"...03233444333220...",
				"..033222333223320...",
				"..000022222201220...",
				"......000000.0000..."
			],ghost)
			stamp(-2,float_y-27,["00000","06660","06560","05550","06560","06660","00000"],ghost)
			for i in [-1,1]:
				stamp(i*13-2,float_y-13+beat*i*2,["..0..",".030.",".0320","03220","03120",".000."],ghost)
		5: # Glockenfuchs
			var fox := [INK,Color("a0473f"),Color("e77738"),GOLD,WHITE,RED]
			stamp(-19,-24+beat*2,["....0000....","...04440....","..044440....",".04444440...",".04444440...","0443433320..","0333333220..","03333222220.","03332222220.","032222222220","012222222220",".01222222110","..011111110.","...0000000.."],fox)
			box(-9,-14,17,11,INK)
			box(-8,-13,15,9,fox[2])
			for i in [-7,-2,4]:
				box(i,-7,4,7,INK)
				box(i+1,-6,2,4,fox[1])
			stamp(-8,-30+bob,[
				".00..............00.",
				".030............030.",
				".0330..........0330.",
				".03230........03230.",
				".032230000000032230.",
				".032133333333331230.",
				".032233333333332230.",
				".023333335533333320.",
				".022333355553333220.",
				"02222333355333322220",
				"02244223333332244220",
				"03444002233220044430",
				".044440022220044440.",
				"..0444444444444440..",
				"...00444400444400...",
				".....0044444400.....",
				".......000000......."
			],fox)
			stamp(-3,-14+bob,["055555555550",".0003333000.","...033330...","...033030...","....0000...."],fox)
		6:
			guardian(bob,beat,t)

func guardian(bob:int,beat:int,t:float):
	var mask := [INK,DEEP,Color("a4424a"),RED,GOLD,WHITE,Color("a5ede0"),JADE]
	# Heavy two-pixel chisel marks on the gate idol. Floating sockets and bells.
	scale_px = 2
	for side in [-1,1]:
		var x := int(side)*8
		stamp(x-5,-9,["..0000000..",".011111110.",".011000110.",".044444440.",".022222220.","01111111110","01111111110","04444444440","00000000000"],mask)
	stamp(-13,-25+bob,[
		"....000000000000000000....",
		"...02111111111111111120...",
		"..0232000111111110002320..",
		".023332440011110044233320.",
		".023332224400004422233320.",
		"02322222222444422222222320",
		"02222211111077011111222220",
		"01111111110766701111111110",
		".044444440766667044444440.",
		"..0111111107667011111110..",
		"..0444444440770444444440..",
		".011122211110011112221110.",
		".011122211100001112221110.",
		"01112222110444401122221110",
		"01112222110422401122221110",
		"04444444400433400444444440",
		"00000000000044000000000000"
	],mask)
	for side in [-1,1]:
		var x := int(side)*16
		stamp(x-5,-24+bob,["..0000000..",".044444440.","04222222240","04233233240","04222222240","04444444440",".011111110.",".044444440.",".000000000."],mask)
		stamp(x-5,-14+beat*side,["..0000000..",".011111110.","01104440110","01107770110","01104440110","01111111110","01001001010",".000000000."],mask)
	stamp(-12,-39+bob,[
		"00....................00",
		"040..................040",
		"0450.....000000.....0540",
		"044500000022220000005440",
		".0444455555335555544440.",
		".0244555553333555554420.",
		".0220555555335555550220.",
		".0335555555555555555330.",
		"032553355553355553355230",
		"022555333553355333555220",
		"022550000335533000055220",
		".0255077000000007705520.",
		".0255507760000677055520.",
		".0255550000550000555520.",
		"..05535555555555553550..",
		"..05533350000005333550..",
		"...055355554455553550...",
		"....0555044444405550....",
		".....05500000000550.....",
		".......0000000000......."
	],mask)
	scale_px=1
	for i in 7:
		var y := int(fposmod(t*22+i*23,68))
		box(roundi(sin(i*2.7+t*.8)*50),-y-10,2,4,JADE)
