extends Node2D
## Aprikosenlicht • pixel landscapes. Bake scenery once per viewport and biome.
const Rain=preload("res://src/rain.gd")
const Choir=preload("res://src/choir.gd")
const Salt=preload("res://src/salt.gd")
const Windbreak=preload("res://src/windbreak.gd")
const Reeds=preload("res://src/reeds.gd")
var area:=-1
var zone := 0
var cam := 0.0
var w := 640
var h := 360
var t := 0.0

const INK := 0x232039
const SLATE := 0x38415b
const GOLD := 0xffcb71
const RED := 0xef6656
const IVORY := 0xfff0cc
const JADE := 0x36b9a2
var _key := Vector3i.ZERO
var _sky: ImageTexture
var _ridge: ImageTexture
var _town: ImageTexture
var _canvas: Image
var _rng := RandomNumberGenerator.new()
var _floor_y: int
var sky=preload("res://src/sky.gd").new()
var eco:=false
var _windows:=PackedVector2Array()
var _lamps := PackedVector2Array()

func _r(x:int, y:int, dx:int, dy:int, shade:int):
	if dy <= 0 or dx <= 0:
		return
	_canvas.fill_rect(Rect2i(x,y,dx,dy), Color.hex((shade<<8)|255))

func _dice(a:int,b:int) -> int:
	return _rng.randi_range(a,b)

func _oval(x:int,y:int,rx:int,ry:int,c:int):
	for i in range(-ry,ry+1):
		var rad := roundi(rx*sqrt(1.0-pow(float(i)/(ry+0.35),2)))
		_r(x-rad,y+i,2*rad+1,1,c)

func _pine(x:int,y:int,s:int,c:int):
	_r(x,y-s,1,s,c)
	for j in range(1,s-1,2):
		var half := _dice(1,2)+int(j*0.21)
		_r(x-half,y-s+j,2*half,2,c)


const Ford=preload("res://src/ford.gd")
const RouteData=preload("res://src/routes.gd")
const ORE := RouteData.VEINS
func ore_positions()->Array:
	var points:Array=[]
	for i in RouteData.nodes(area if area>=0 else zone): points.append(ORE[i])
	return points
const MINE := 4

func _cavern():
	# Far geode, faceted shafts of light and a distant abandoned cableway.
	var night := Color("171332")
	var mist := Color("43869d")
	for i in range(64):
		var mid := 0.6+0.4*float(i)/64
		var c := night.lerp(mist,mid*smoothstep(0,51,i))
		_canvas.fill_rect(Rect2i(0,int(h*i/64.0),w,ceili(h/64.0)+1),c)
	for x in range(0,w,2):
		var crest := int(_floor_y*(0.6+0.15*sin(x*0.022)+0.04*cos(x*0.091)))+_dice(-2,2)
		_r(x,crest,2,h-crest,0x354a70)
		if x%10==0:
			_r(x,crest-_dice(3,30),7,36,0x354a70)
	for x in range(0,w,41):
		var base := int(_floor_y*0.57)+roundi(10*sin(x*0.017))
		_r(x,base,6,h-base,0x282e55)
		for j in range(41):
			var line := roundi(10*sin((x+j)*0.017))
			_r(x+j,int(_floor_y*0.57)+line,1,6,0x282e55)
			_r(x+j,int(_floor_y*0.57)+line-5,1,1,0x282e55)
			_r(x+j,base+j,1,4,0x282e55)
			_r(x+j,base+42-j,1,4,0x282e55)
		if x%123==0:
			_r(x,base-9,3,5,0xffbb60)
			_r(x+1,base-8,1,2,IVORY)
	for x in range(0,w+30,30):
		var base := _dice(12,maxi(20,int(_floor_y*0.31)))
		for i in range(30):
			var length := base-int(absf(15-i)*base/19)
			_r(x+i,0,1,length,0x191934)
			_r(x+i,length-6,1,5,0x362955)

func _crystal(x:int,y:int,size:int,tilt:float,colors:Array):
	var radius := maxi(2,int(size*0.21))
	for j in range(size):
		var axis := x+roundi(j*tilt)
		var dy := y-j
		var tip := size-j
		var span := mini(radius,1+int(tip*0.48))
		var apex := tip<radius*2
		_r(axis-span-1,dy,2*span+3,1,INK)
		_r(axis-span,dy,span*2+1,1,colors[1] if apex else colors[0])
		_r(axis-span,dy,span,1,colors[2] if apex else colors[1])
		_r(axis-span,dy,1,1,colors[3])
		if not apex and j>size*0.23:
			_r(axis-1,dy,1,1,colors[2])
		if tip<radius:
			_r(axis,dy,1,1,colors[3])

func _geodes(length:int):
	var dark := [0x242049,0x3e306c,0x653d88,0x8c5bba]
	var deep := [0x182444,0x1c4868,0x226681,0x4595a1]
	for x in range(0,length,56):
		var p := int(_floor_y*(0.82+0.08*sin(x*0.029)))
		var size := _dice(22,87)
		for j in range(3):
			_crystal(x+_dice(-13,15),p+33,_dice(28,maxi(29,size+18)),_rng.randf_range(-0.45,0.42),dark if x%168 else deep)
	for x in range(0,length,5):
		var p := int(_floor_y*(0.82+0.08*sin(x*0.029)))+_dice(-7,6)
		_r(x,p,6,h,0x191830)
		_r(x,p,4,_dice(4,17),0x2d2553)
		_r(x,p,5,2,0x48366b)
	for x in range(0,length,7):
		var z := int(_floor_y*(0.19+0.08*sin(x*0.038)+0.05*cos(x*0.012))) + _dice(-8,9)
		_r(x,0,8,z,0x12132d)
		_r(x,z-5,7,5,0x3b2959)
		_r(x,z,3,_dice(1,16),0x462e69)
		if x%91==0:
			var size := _dice(16,54)
			for j in range(size):
				var r := int((size-j)*0.23)
				_r(x-r,z+j-13,r*2+1,1,0x36225a)
				_r(x,z+j-13,r+1,1,0x6653ae)
				_r(x+r,z+j-13,1,1,0xac9bea)

func _timbers(y:int):
	for x in [68,255,424,640,765,951]:
		_r(x-8,0,16,y,0x131326)
		_r(x-5,0,9,y,0x533446)
		_r(x-4,0,2,y,0x926353)
		for j in range(42):
			_r(x+j,y-125-j,7,9,0x171427)
			_r(x-j-5,y-125-j,7,9,0x171427)
			_r(x+j+2,y-125-j,3,6,0x80504d)
			_r(x-j-3,y-125-j,3,6,0x80504d)
		for j in range(0,y,33):
			_r(x-9,j,18,6,INK)
			_r(x-8,j+1,16,2,0x655663)
			_r(x-6,j+2,2,2,0xbf9270)
	# A suspended tipping cart. The wheels sit in the old haulage groove.
	var cx := 177
	var cy := y-171
	for j in range(9):
		_oval(cx+_dice(-13,13),cy-25+_dice(-3,4),5,4,0x554073)
	for j in range(17):
		var half := 15+int(j*0.33)
		_r(cx-half,cy-8-j,half*2,1,INK)
		_r(cx-half+2,cy-8-j,half*2-4,1,0x79534c if j%5 else 0x321f39)
	_r(cx-23,cy-27,46,5,INK)
	_r(cx-22,cy-26,44,2,0xce8257)
	for side in [-1,1]:
		var px:int = cx+side*11
		_r(px-1,cy-22,3,14,INK)
		_oval(px,cy-5,6,6,INK)
		_oval(px,cy-5,4,4,0xaa6c5a)
		_oval(px,cy-5,2,2,INK)
	_r(0,y-171,1100,14,INK)
	_r(0,y-169,1100,7,0x5c394b)
	_r(0,y-165,1100,1,0x966456)
	for x in [120,363,590,714,911,1022]:
		var hooks := _dice(7,19)
		for i in range(hooks):
			_r(x-1,y-160+i*3,3,3,INK)
			_r(x,y-160+i*3,1,2,0xc97958)
		_lamp(x,y-160+hooks*3)
	_casks(112,y)
	_casks(455,y-68)
	_casks(980,y)

func _ore(x:int,y:int):
	var cuts := [0x783c36,0xc45c38,0xffab5c,0xffedb5] if x in [ORE[3],ORE[4],ORE[5]] else [0x205d92,0x23b3cd,0x73fff0,0xe4ffff]
	if area==RouteData.EMBER: cuts=[0x752346,0xf35635,0xffac37,0xfff4a8]
	if area==RouteData.VAULT: cuts=[0x394977,0x829cce,0xbddefb,0xfffcfb]
	_oval(x,y-7,23,9,0x15162f)
	_oval(x,y-8,20,7,0x484477)
	_crystal(x-6,y-5,21,-0.52,cuts)
	_crystal(x+6,y-5,26,0.46,cuts)
	_crystal(x,y-4,35,-0.08,cuts)
	_crystal(x+5,y-3,18,0.12,[0x5341be,0x8674fa,0xdbbcff,0xffeeff])
	for i in range(18):
		var px := x+_dice(-21,19)
		var py := y-_dice(2,7)
		_r(px,py,4,3,0x4c4278)
		_r(px,py,3,1,0x8696c8)

func _portal(x:int,y:int):
	var mine := zone==0 and x==36
	var shades := [0x281f46,0x353273,0x4959a0,0x6b8bf5,0xa0e8ff] if mine else [0x1c2943,0x145467,0x168284,0x26c4af,0xabffe0]
	# Each inset arch opens on a darker passage. Gold crest picks out its keystone.
	for i in range(6):
		var width := 29-i*3
		var shade:int = [INK,shades[4],shades[2],shades[1],shades[0],0x12162b][i]
		_oval(x,y-33,width,width,shade)
		_r(x-width,y-33,width*2+1,33,shade)
	for side in [-1,1]:
		var px:int = x+side*25
		_r(px-5,y-42,11,42,INK)
		_r(px-3,y-40,7,38,0x9a4146 if not mine else 0x66506a)
		_r(px-3,y-40,2,38,0xe9824f if not mine else 0xaa8393)
		for rise in [7,11,37,41]:
			_r(px-6,y-rise,13,3,INK)
			_r(px-5,y-rise,11,1,GOLD)
		for j in range(11):
			var u := x+int(side)*(16+j)
			_r(u,y-54-int(j*0.52),2,3,GOLD)
		_r(px-6,y-46,13,4,INK)
		_r(px-5,y-46,11,1,GOLD)
		_oval(px,y-50,3,4,INK)
		_oval(px,y-50,2,3,shades[4])
	for i in range(3):
		_r(x-18-i*2,y-8+i*3,37+i*4,3,SLATE)
		_r(x-18-i*2,y-8+i*3,37+i*4,1,shades[4-i])
	for i in range(-9,10):
		var v := 9-absi(i)
		_r(x-v-1,y-62+i,2*v+3,1,INK)
		_r(x-v,y-62+i,2*v+1,1,GOLD)
		_r(x-v+2,y-62+i,2*v-3,1,0x763955)
		_r(x-v+5,y-62+i,2*v-9,1,IVORY)

func _portals() -> Array:
	if RouteData.AREAS.has(area):
		var exits:=[]
		if RouteData.next(area,-1)>=0: exits.append(36)
		if RouteData.next(area,1)>=0: exits.append(1064)
		return exits
	if zone==MINE: return [1064]
	if zone==3: return [36]
	return [36,1064]

func _sparkles(pan:int):
	for x in _portals():
		var px:int = x-pan
		if px < -35 or px>w+35: continue
		var glow := Color("94a6ff") if zone==0 and x==36 else Color("84ffdb")
		for i in range(10):
			var up := fposmod(t*14+i*11,42)
			var dx := roundi(sin(i*53+t)*12)
			draw_rect(Rect2(px+dx,_floor_y-9-int(up),1,2),Color(glow,0.85*sin(up*PI/42)))
		for j in range(3):
			draw_circle(Vector2(px,_floor_y-24),17-j*4,Color(glow,0.09+0.04*sin(t*3)))
			draw_circle(Vector2(px,_floor_y-62),10-j*3,Color(Color("ffcd72"),0.08+0.04*cos(t*4)))
		if zone==0 and x==36:
			var center := _floor_y-28+roundi(2*sin(t*3))
			for j in range(13):
				draw_rect(Rect2(px+4-j,center-4+j,2,2),Color("e7a669"))
				draw_rect(Rect2(px-3+j,center-7+int(j*j*0.066),2,2),Color("cef9ff"))
	if zone==MINE:
		for x in ore_positions():
			for r in [16,22,28]:
				draw_circle(Vector2(x-pan,_floor_y-15),r,Color(Color("ff8735") if x in [ORE[3],ORE[4],ORE[5]] else Color("2ef7ff"),0.06+0.027*sin(t*2+x)))
			for i in range(3):
				var px:int = x-pan+i*13-14
				var py := _floor_y-21-int(8*sin(i+t*2))-i*5
				var a := smoothstep(0.35,1,sin(i*7+t*4+x))
				draw_rect(Rect2(px-2,py,5,1),Color(1,1,1,a))
				draw_rect(Rect2(px,py-3,1,7),Color(1,1,1,a))

func _horizon():
	_canvas = Image.create(w,h,false,Image.FORMAT_RGBA8)
	if zone==MINE:
		_cavern()
		return
	var low := Color.hex([0xffdb9eff,0xffe6adff,0xffbe94ff,0xf38992ff][zone])
	# Serrated peaks and snow streaks, separated from nearer ridges by mist.
	var tint := [0x95afb2,0x80afa5,0x999db3,0x835575][zone] as int
	var base := int(_floor_y*0.68)
	for x in range(0,w,2):
		var a := absf(fmod(x*0.008+0.25+0.18*sin(x*0.012),2)-1.0)
		var y := base-int((0.55*a+0.075*sin(x*0.043)+0.06*cos(x*0.073)+0.03*sin(x*0.143))*base*0.78)+_dice(-1,1)
		_r(x,y,2,h-y,tint)
		if a>0.71 and zone!=3:
			_r(x,y,2,int((a-0.7)*50)+_dice(-4,6),0xfce7ca if a>0.85 else 0xcad3bf)
		_r(x,y+_dice(7,26),2,_dice(2,14),0x8c9da7 if zone!=3 else 0x785272)
	for i in range(21):
		var fog := Color.hex((tint<<8)|255).lerp(low,float(i)*0.047)
		_canvas.fill_rect(Rect2i(0,base-22+i*3,w,3),fog)
	_canvas.fill_rect(Rect2i(0,base+41,w,h),low)

func _ranges():
	var length := maxi(1250,w+360)
	_canvas = Image.create(length,h,false,Image.FORMAT_RGBA8)
	if zone==MINE:
		_geodes(length)
		return
	for layer in range(2):
		var c := [[0x658693,0x416579],[0x52847a,0x335b5e],[0x687d96,0x475974],[0x624563,0x433451]][zone][layer] as int
		for x in range(0,length,3):
			var y := int(_floor_y*(0.78+layer*0.17) - 19*sin(x*0.027+layer*3) - 18*cos(x*0.043)-13*cos(x*0.012+layer))
			_r(x,y,3,h-y,c)
			if _dice(0,2)==1:
				_pine(x,y+2,_dice(7,23),c)
			if layer==0 and x%303==60:
				_r(x-8,y-42,16,45,c)
				_r(x,y-66,1,24,c)
				for k in range(3):
					var p := y-45+k*12
					for j in range(6):
						var d := 4+j*2+k
						_r(x-d,p+j,2*d,1,c)
					_r(x-17,p+4,3,2,c)
					_r(x+14,p+4,3,2,c)
					for j in [-5,0,5]:
						_r(x+j,p+7,2,3,GOLD)
	if zone==2:
		_r(0,_floor_y-42,length,120,0x43879a)
		for j in range(560):
			_r(_dice(0,length),_floor_y+_dice(-42,77),_dice(4,40),1,[0x316588,0x60b1ad,0x86cabe][_dice(0,2)])

func _lamp(x:int,y:int):
	_r(x-4,y,9,17,INK)
	_r(x-6,y+3,13,11,0x942f46)
	_r(x-5,y+2,10,12,RED)
	_r(x-4,y+3,7,9,0xff9951)
	_r(x-3,y+4,2,6,GOLD)
	for i in range(4):
		_r(x-5,y+3+i*3,11,1,0xc84841)
	_r(x,y+17,1,5,GOLD)
	_r(x-1,y+21,3,4,RED)
	_lamps.append(Vector2(x,y+8))

func _roof(x:int,y:int,b:int):
	# A fan of individually edged ceramic tiles, golden brackets and upturned hip.
	for i in range(-b,b):
		var u := absf(i)/b
		var deep := int(8*pow(u,7))
		var bottom := y-deep
		var start := y-23+int(maxf(0,(u-0.68))*52)-deep
		_r(x+i,start,1,bottom-start+6,INK)
		_r(x+i,start+2,1,bottom-start-4,0x25445b)
		if (i+b)%6<2:
			_r(x+i,start+2,1,bottom-start-5,0x41717c)
		_r(x+i,start+1,1,2,0x659393)
		_r(x+i,bottom-4,1,2,0x3e7984)
		_r(x+i,bottom,1,1,0x94b8a4)
		if (i+b)%6<3:
			_r(x+i,bottom+2,1,2,0x977153)
		if (i+b)%12==0 and u<0.82:
			_r(x+i,bottom+6,5,4,0x703949)
			_r(x+i,bottom+6,3,2,0xde8f56)
	for side in [-1,1]:
		var edge:int = x+side*b
		_r(edge-1,y-17,4,9,INK)
		_r(edge,y-16,2,4,GOLD)
	_r(x-int(b*0.68),y-25,2*int(b*0.68),3,INK)
	_r(x-int(b*0.68),y-25,2*int(b*0.68),1,0x91ac9c)

func _house(x:int,y:int,b:int,floors:int):
	for i in range(floors):
		var z := y-i*55
		var a := b-i*14
		_r(x-a,z-62,a*2,62,INK)
		_r(x-a+3,z-52,a*2-6,46,0xb96c4b)
		_r(x-a+6,z-46,a*2-12,36,0xf3c382)
		_r(x-a+6,z-46,a*2-12,9,0xd78e58)
		for j in range(-a+10,a-21,24):
			_windows.append(Vector2(x+j+11,z-24))
			_r(x+j,z-40,22,32,INK)
			_r(x+j+2,z-38,18,24,0xffb64f)
			_r(x+j+3,z-35,15,20,0xffda80)
			for k in range(4):
				_r(x+j+1+k*5,z-38,1,25,0x814045)
				_r(x+j+1,z-37+k*6,20,1,0x814045)
			_r(x+j+1,z-13,20,4,0x8b4642)
		for j in [-a,-2,a-6]:
			_r(x+j,z-54,7,53,INK)
			_r(x+j+1,z-51,4,44,0x923647)
			_r(x+j+1,z-49,1,41,0xef7452)
			_r(x+j,z-11,6,2,GOLD)
		_r(x-a,z-6,2*a,2,0xc88d5e)
		_roof(x,z-60,a+15)
		if i==0:
			_lamp(x-a+2,z-51)
			_lamp(x+a-3,z-51)
		else:
			_r(x-a-5,z-18,2*a+10,4,INK)
			_r(x-a-5,z-18,2*a+10,1,RED)
			for j in range(-a,a+1,8):
				_r(x+j,z-15,3,11,0x783143)
				_r(x+j,z-15,1,10,RED)

func _maple(x:int,y:int,s:int):
	var start := x
	for j in range(s):
		start = x+roundi(7*sin(j*0.08)+j*0.12)
		_r(start-7,y-j,16,1,INK)
		_r(start-5,y-j,8,1,0x63384a)
		_r(start-6,y-j,2,1,0x9a4c46)
		if j==int(s*0.42) or j==int(s*0.64):
			var sign_x := -1 if j<int(s*0.6) else 1
			for i in range(s-j-4):
				var u := start+int(i*(0.6+0.2*sin(i*0.091)))*sign_x
				var breadth := maxi(2,11-int(i*0.14))
				_r(u-3,y-j-i,breadth,2,INK)
				_r(u-3,y-j-i,2,2,0x7d3e4e)
				if i>25:
					_r(u+int((i-25)*0.22)*sign_x,y-j-i,5,3,INK)
	for k in range(30):
		var px := start+_dice(-60,60)
		var py := y-s+int(absf(px-start)*0.41)+_dice(-28,16)
		_oval(px,py,22,12,0x863049 if zone!=3 else 0x633461)
		for j in range(39):
			var a := _dice(-23,23)
			var b := _dice(-16,9)+int(absf(a)*0.21)
			var index := clampi(int((11-b)/7.0)+_dice(-1,0),0,3)
			var color:int = [0x9f314a,0xd64943,0xf56b40,0xffac50][index] if zone!=3 else [0x703565,0x983969,0xcc4c66,0xec795e][index]
			_r(px+a,py+b,_dice(2,10),_dice(2,5),color)
			_r(px+a-2,py+b+2,2,2,color)

func _bamboo(x:int,y:int,near:bool):
	var c := 0x163f44 if near else 0x538473
	var light := 0x70b36e if near else 0x679579
	var drift := _rng.randf_range(-0.15,0.15)
	for j in range(0,y+35,2):
		var u := x+int(j*drift)
		_r(u,y-j,9,2,c)
		_r(u+1,y-j,4,2,light)
		_r(u+1,y-j,1,2,0x9ab96e if near else 0x79a47a)
		if j%36==0:
			_r(u-1,y-j,11,3,c)
			_r(u,y-j,9,1,light)
			var side := 1 if _dice(0,1)==1 else -1
			for i in range(22):
				_r(u+i*side,y-j-i,2,2,c)
			for i in range(7):
				var r := _dice(6,23)
				var slope := _rng.randf_range(-0.5,1.3)
				for k in range(15):
					_r(u+(r+k)*side,y-j-r+int(k*slope),2,1+int(3*sin(k*0.22)),light if i%4==0 else c)

func _gate(x:int,y:int,b:int):
	for side in [-1,1]:
		var px:int=x+side*(b-20)
		_r(px-8,y-130,17,130,INK)
		_r(px-6,y-125,12,120,0x972d4a)
		_r(px-6,y-120,7,112,0xdc4847)
		_r(px-6,y-116,2,109,0xfa7e52)
		for j in [17,22,93,119]:
			_r(px-8,y-j,17,2,INK)
			_r(px-7,y-j,15,1,GOLD)
		_r(px-12,y-15,25,15,INK)
		_r(px-11,y-13,22,5,SLATE)
		_lamp(px-19*side,y-86)
	_r(x-b,y-103,2*b,12,INK)
	_r(x-b+2,y-102,2*b-4,6,0xc64347)
	_r(x-b+2,y-102,2*b-4,1,RED)
	_r(x-b-6,y-129,2*b+12,13,INK)
	_r(x-b-4,y-127,2*b+8,7,0xc64347)
	_roof(x,y-131,b+14)
	_r(x-12,y-123,25,36,INK)
	_r(x-10,y-121,21,32,GOLD)
	_r(x-9,y-120,19,30,0x68304e)
	for j in range(8):
		var radius := 7-absi(j*2-7)
		_r(x-radius,y-113+j*2,2*radius+1,2,GOLD)
	_r(x-2,y-108,5,5,INK)

func _bridge(x:int,y:int,length:int):
	for i in range(x,x+length,64):
		var post := 88 if y==_floor_y else 68
		_r(i,y,12,post,INK)
		_r(i+2,y+5,6,post-5,0x674050)
		_r(i+2,y+6,2,post-6,0x975649)
		if post==68:
			_r(i-2,y+post-6,16,6,INK)
			_r(i-2,y+post-5,16,1,0x9b775e)
		for j in range(24):
			_r(i+8+j,y+32-j,5,6,INK)
			if i>x:
				_r(i-j,y+32-j,5,6,INK)
		_r(i-4,y+12,20,7,INK)
		_r(i-3,y+13,18,3,0xba7148)
		for j in range(2):
			_r(i+j*32,y-23,6,24,INK)
			_r(i+j*32+1,y-22,3,21,0xb35447)
			_r(i+j*32,y-23,6,2,GOLD)
	_r(x+length-5,y-23,5,24,INK)
	_r(x+length-5,y-23,5,2,GOLD)
	_r(x,y-18,length,5,INK)
	_r(x,y-18,length,1,0xe98856)
	_r(x,y-17,length,2,0xa14943)
	_r(x,y,length,15,INK)
	_r(x,y,length,3,GOLD)
	_r(x,y+3,length,5,0xab5541)
	_r(x,y+11,length,1,0x8e4844)
	for i in range(x,x+length,16):
		_r(i,y,2,8,0x793746)
		_r(i+2,y,2,7,0xdf8452)
		_r(i+6,y+5,2,1,0x582e42)
		_r(i+4,y+9,8,1,0x8e4844)

func _bank(x:int,y:int,length:int):
	var dark:int = [0x324657,0x1d4149,0x304057,0x332640,0x20243d][zone]
	var mid:int = [0x526576,0x32565a,0x526576,0x553751,0x393357][zone]
	var edge:int = [0x889184,0x5d8780,0x71928b,0x91616a,0x6c698b][zone]
	_r(x,y,length,85,INK)
	for j in range(5):
		for i in range(x-16*(j%2),x+length,32):
			var c := mid if _dice(0,2)==0 else dark
			var z := y+j*16
			_r(i+1,z+2,30,13,c)
			_r(i+3,z+1,26,15,c)
			_r(i+2,z+2,26,1,edge if j==0 else mid)
			_r(i+2,z+3,1,5,mid)
			for k in range(5):
				_r(i+_dice(3,23),z+_dice(3,13),_dice(1,6),_dice(1,2),INK if k==0 else mid)
	if zone==MINE:
		_r(x,y-1,length,3,0x58cbc5)
		for i in range(170):
			_r(_dice(x,x+length),y+_dice(0,6),_dice(1,5),1,0xa0f6ee)
		return
	var leaf:int = [0x89b845,0x49ad71,0x7bc75f,0xcd5857][zone]
	for i in range(x,x+length,4):
		var height := _dice(3,8)
		_r(i,y,4,height+2,0x1c3741)
		_r(i,y,4,height,0x337365 if zone!=3 else 0x7f3b59)
		_r(i,y-1,4,mini(height,4),leaf)
		_r(i,y-1,4,1,0xdee56f if zone!=3 else 0xff9560)
		if _dice(0,3)==0 and i<1100:
			_r(i,y-4,1,4,leaf)
			_r(i+1,y-5,1,2,leaf)
			_r(i+3,y-3,1,2,leaf)
		if _dice(0,10)==0:
			for j in range(_dice(4,17)):
				_r(i,y+j*2,1,3,0x30605a)
				_r(i+_dice(-2,1),y+j*2+2,3,2,leaf if j%4==0 else 0x417560)

func _curtain(x:int,y:int,b:int,c:int):
	_r(x-17,y+2,34,46,INK)
	_r(x-15,y+5,30,40,0x53334a)
	_r(x-13,y+8,26,37,0x37283d)
	_r(x-22,y+45,44,3,0x9e785d)
	_r(x-b-3,y-3,b*2+6,3,INK)
	for i in range(4):
		var length := _dice(16,19)
		var u := x-b+int(i*b/2.0)
		var ww := int(b/2.0)-1
		_r(u-1,y,ww+2,length+1,INK)
		_r(u,y,ww,length,c)
		_r(u,y+length-3,ww,1,GOLD)
		_r(u+1,y+1,1,length-5,RED if c==0xb13847 else 0x44948a)
		var cx := u+int(ww/2.0)
		_oval(cx,y+7,4,4,IVORY)
		_oval(cx,y+7,3,3,c)
		_r(cx-1,y+6,3,3,GOLD)

func _casks(x:int,y:int):
	for j in range(3):
		var px := x-12+(j%2)*12+int(j/2.0)*6
		var py := y-13-int(j/2.0)*12
		_r(px,py,12,13,INK)
		_r(px+1,py+1,10,11,0x784448)
		_r(px+2,py+1,6,11,0xb76a46)
		_r(px+2,py+1,2,11,0xe29b59)
		for dy in [2,9]:
			_r(px,py+dy,12,2,INK)
			_r(px+2,py+dy,5,1,0x8c9391)

func _foreground():
	_canvas = Image.create(maxi(1100,w),h,false,Image.FORMAT_RGBA8)
	_lamps.clear()
	_windows.clear()
	var y := _floor_y
	if zone==MINE:
		if area==RouteData.VAULT:
			for x in [90,318,742,970]:
				for i in 5:
					_crystal(x+16*i,y-6,_dice(70,165),.18*(i-2),[0x202442,0x40487a,0x6880ad,0x96b6da])
			for x in [386,548,710]:
				_r(x-4,0,9,y-166,0x302a49)
				_lamp(x,y-166)
			for i in 7:
				_r(505+i*3,y-14-i*13,86-6*i,14,0x25243b)
				_r(507+i*3,y-12-i*13,82-6*i,10,0x74435b)
				_r(507+i*3,y-12-i*13,82-6*i,2,0xbc705b)
			_r(522,y-47,52,47,0x201c33)
			_r(535,y-55,26,10,0x201c33)
			_lamp(548,y-32)
		elif area==RouteData.CHOIR: Choir.organ(self,y)
		elif area==RouteData.EMBER:
			for x in [60,390,566,742,1038]:
				for i in range(-4,5):
					var height:int=148-absi(i)*22+_dice(0,15)
					_r(x+i*11,y-height,11,height,0x211c37)
					_r(x+i*11,y-height,9,height,0x492642)
					_r(x+i*11,y-height,3,height,0x873842)
					_r(x+i*11,y-height,9,3,0xba5843)
				_lamp(x,y-142)
			for x in [156,493,639,951]:
				_oval(x,y-6,32,8,0x391a38)
				_oval(x,y-6,27,5,0xf14d32)
		elif area==5:
			for x in [54,151,341,487,620,876,993]:
				var rise:=_dice(65,148)
				_crystal(x,y+8,rise,-0.24,[0x382440,0x743c48,0xb56147,0xf6a461])
				_crystal(x+18,y+5,int(rise*.73),.3,[0x26263b,0x364254,0x407577,0x7db799])
			for x in [306,605,918]:
				_r(x-1,0,3,y-136,0x643736)
				_lamp(x,y-136)
		else: _timbers(y)
	elif zone != 2:
		for i in range(160):
			var x := _dice(0,1100)
			_oval(x,y-8,_dice(13,40),_dice(10,36),0x305458 if zone!=3 else 0x452a48)
			var leafy := 0x49836a if zone!=3 else 0x693956
			var offset := _dice(12,28)
			for j in range(22):
				var u := _dice(-13,13)
				var v := _dice(-4,7)+int(absf(u)*0.5)
				_r(x+u,y-offset+v,_dice(2,7),_dice(2,5),leafy)
				if v<2:
					_r(x+u,y-offset+v,3,2,0x71a364 if zone!=3 else 0xae4a65)
	match zone:
		0:
			_maple(23,y,167)
			_house(105,y,61,2)
			_house(237,y,66,1)
			_maple(274,y,145)
			_house(540,y-68,87,1)
			_curtain(105,y-49,31,0xb13847)
			_curtain(237,y-49,35,0x1e6d74)
			_curtain(540,y-117,32,0xc44847)
			_casks(186,y)
			_casks(292,y)
			_casks(471,y-68)
			_maple(798,y,128)
			_house(842,y,74,2)
			_house(997,y,65,1)
			_curtain(842,y-49,31,0x277671)
			_curtain(997,y-49,39,0xa34556)
			_casks(892,y)
			_maple(1080,y,171)
			for pair in [[163,315,77],[634,769,126],[910,1071,78]]:
				var span:int = pair[1]-pair[0]
				for i in range(span):
					var dy := int(17*sin(PI*i/span))
					_r(pair[0]+i,y-pair[2]+dy,1,2,INK)
					if i%34==11:
						_lamp(pair[0]+i,y-pair[2]+dy)
		1:
			if area==RouteData.WIND: Windbreak.bank(self,y)
			elif area==RouteData.RIDGE:
				preload("res://src/orchard.gd").ridge(self,y)
			else:
				for j in range(27):
					_bamboo(_dice(0,1100),y,false)
				for x in [17,38,86,227,243,302,497,551,557,577,642,742,757,812,1014,1064]:
					_bamboo(x,y,true)
				for x in [133,339,702,890,995]:
					_r(x,y-44,6,44,INK)
					_r(x-6,y-45,18,4,INK)
					_lamp(x+3,y-40)
		2:
			if area==RouteData.SALT: Salt.bank(self,y)
			elif area==RouteData.RAIN: Rain.banks(self,y)
			elif area==RouteData.REEDS: Reeds.banks(self,y)
			elif area==RouteData.FORD: Ford.banks(self,y)
			else:
				_maple(29,y,135)
				_house(145,y,52,1)
				_gate(850,y,71)
				_maple(1072,y,135)
				_bridge(192,y,768)
				for i in range(195,960,128):
					if i>200:
						_lamp(i+2,y+14)
		3:
			_maple(35,y,185)
			_maple(257,y,106)
			_gate(166,y,71)
			_maple(440,y,186)
			_house(543,y-68,54,1)
			_maple(1030,y,155)
			_gate(931,y,112)
	if area==RouteData.FORD:
		_bank(0,y,256)
		_bank(896,y,208)
	elif zone==2:
		_bank(0,y,192)
		_bank(960,y,144)
	else:
		_bank(0,y,1104)
	var bridge=preload("res://data/encounters.gd").BRIDGES[area if area>=0 else zone]
	_bridge(bridge[0],y-68,bridge[1])
	_lamp(bridge[0]+3,y-54)
	_lamp(bridge[0]+bridge[1]-9,y-54)
	for rung in bridge[2]: _ladder(rung-394,y)

	if area in [0,1,2]: _portal(RouteData.branch(area).x,y-68)
	if zone==MINE and area in [-1,4]: _portal(628,y-68)
	for x in _portals():
		_portal(x,y)
	if zone==MINE:
		for x in ore_positions():
			_ore(x,y)

func _ladder(dx:int,y:int):
	# Ladder has a distinct dark outline against water and bamboo.
	for x in [384+dx,400+dx]:
		_r(x,y-73,5,73,INK)
		_r(x+1,y-73,3,72,0xcc7746)
		_r(x+1,y-73,1,72,GOLD)
	for i in range(8):
		_r(383+dx,y-69+i*9,23,5,INK)
		_r(384+dx,y-68+i*9,21,2,0xffc270)
		_r(386+dx,y-68+i*9,2,2,0x915242)
		_r(401+dx,y-68+i*9,2,2,0x915242)

func _draw():
	if w < 1 or h < 90:
		return
	if _key != Vector3i(area if area>=0 else zone,w,h):
		_key = Vector3i(area if area>=0 else zone,w,h)
		_rng.seed = 19871 + (area if area>=0 else zone)
		_floor_y = h-78
		_horizon()
		_sky = ImageTexture.create_from_image(_canvas)
		_ranges()
		_ridge = ImageTexture.create_from_image(_canvas)
		_foreground()
		_town = ImageTexture.create_from_image(_canvas)
		_canvas = null
	var pan := roundi(cam)
	if zone!=MINE:
		sky.draw_sky(self,w,h,t)
	draw_texture(_sky,Vector2.ZERO,sky.light)
	draw_texture(_ridge,Vector2(-roundi(cam*0.42),0),sky.light)
	if zone==2:
		for i in range(65):
			var px := int(fposmod(i*77+t*13,w))
			draw_rect(Rect2(px,_floor_y-41+(i*29)%117,4+i%9,1),Color(1,0.93,0.74,0.5+0.38*sin(i+t*2)))
	if zone!=1 and zone!=MINE:
		for j in range(5):
			var x := int(fposmod(t*11+w*0.25+j*13-cam*0.09,w+18))-9
			var y := int(h*0.21+sin(j*3.1+t*0.6)*6-absf(j-2)*5)
			var wing := roundi(sin(t*4.5+j*3))
			var c := Color("534158") if zone!=3 else Color("e78b80")
			draw_rect(Rect2(x-1,y,3,1),c)
			draw_rect(Rect2(x-3,y+wing,2,1),c)
			draw_rect(Rect2(x+2,y+wing,2,1),c)
	draw_texture(_town,Vector2(-pan,0),sky.light)
	if area==RouteData.CHOIR: Choir.pulse(self,pan,_floor_y)
	if area==RouteData.EMBER:
		for vent in [156,493,639,951]:
			var sx:int=vent-pan
			if sx< -36 or sx>w+36: continue
			for i in range(0,12,2 if eco else 1):
				var rise:=fposmod(t*(23+i)+i*17,65)
				var px:=sx-22+i*4+roundi(3*sin(rise*.16))
				draw_rect(Rect2(px,_floor_y-8-rise,2,2),Color("ffba49",1-rise/65))
				draw_rect(Rect2(px,_floor_y-7+roundi(sin(i+t*4)),4,2),Color("ffdb67"))
	if area==RouteData.FORD: Ford.sway(self,pan,_floor_y)
	if area==RouteData.VAULT:
		for i in 11:
			var rise:=roundi(19+8*sin(t*7+i*2)+11*sin(i*PI/10))
			var px:=526+4*i-pan
			draw_rect(Rect2(px,_floor_y-rise,4,rise),Color("e85931"))
			draw_rect(Rect2(px,_floor_y-rise*.6,4,rise*.6),Color("ffcc5e"))
			var spark:=fposmod(t*28+i*17,54)
			draw_rect(Rect2(px+roundi(sin(spark*.2)*4),_floor_y-22-spark,2,2),Color("fff3b1"))
	if area==RouteData.SALT: Salt.sparkle(self,pan,_floor_y)
	if area==RouteData.RAIN: Rain.water(self,pan,_floor_y)
	if area==RouteData.WIND: Windbreak.flags(self,pan,_floor_y)
	if area==RouteData.REEDS: Reeds.wind(self,pan,_floor_y)
	if zone!=MINE:
		sky.atmosphere(self,w,_floor_y,t,eco)
		if sky.night>0:
			for window in _windows:
				var p:Vector2=window-Vector2(pan,0)
				if p.x< -26 or p.x>w+26: continue
				draw_circle(p,24,Color(1,0.6,0.2,sky.night*0.12))
				for j in [-8,-3,2,7]:
					draw_rect(Rect2(p.x+j,p.y-12,3,23),Color(1,0.73,0.29,sky.night*(0.48+0.05*sin(t*3+p.x))))

	_sparkles(pan)
	for lamp in _lamps:
		if zone==0 and (lamp.x<65 or lamp.x>1036) and lamp.y>_floor_y-58:
			continue
		var x := lamp.x-pan
		if x > -12 and x < w+12:
			var power:float = 0.075+sky.night*0.14+0.023*sin(lamp.x+t*4)+0.014*cos(t*6)
			for rad in [13,9,5]:
				draw_circle(Vector2(x,lamp.y),rad,Color(1.0,0.73,0.23,power))
	for i in range(17 if eco else 34):
		var x := floorf(fposmod(i*101+(sky.wind if zone!=MINE else 0.0)+12*sin(i+t*1.1)+t*(6+i%10)-cam*1.12,w))
		var y := floorf(fposmod(i*157+t*(8+i%17),_floor_y+15))
		if zone==3 or zone==MINE:
			y = _floor_y-y
		var c:Color = [Color("ff914e"),Color("cbe870"),Color("ffe39d"),Color("ff8a75"),Color("7efbef")][zone]
		if i%3==0:
			draw_rect(Rect2(x,y,2,1),c)
			draw_rect(Rect2(x+roundi(sin(i+t*3)),y-1,2,1),c)
		else:
			draw_rect(Rect2(x,y,1,1),Color(1.0,0.94,0.65,0.6+0.4*sin(t*3+i)))
