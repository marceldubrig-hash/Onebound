extends Node2D
## Aprikosenlicht • pixel landscapes. Bake scenery once per viewport and biome.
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

func _horizon():
	_canvas = Image.create(w,h,false,Image.FORMAT_RGBA8)
	var top := Color.hex([0x6bbbcfff,0x6cabacff,0x659bc6ff,0x373761ff][zone])
	var low := Color.hex([0xffdb9eff,0xffe6adff,0xffbe94ff,0xf38992ff][zone])
	for i in range(32):
		var c := top.lerp(low, smoothstep(0,22,i))
		_canvas.fill_rect(Rect2i(0,int(h*i/32.0),w,ceili(h/32.0)+1),c)
	var sx := roundi(w*0.65)
	var sy := roundi(h*0.22)
	var radius := clampi(roundi(h*0.062),12,38)
	for i in range(5,0,-1):
		_oval(sx,sy,radius+i*4,radius+i*4,top.lerp(low,0.42).lerp(Color("ffebad"),0.18*(6-i)).to_rgba32()>>8)
	_oval(sx,sy,radius,radius,0xfffadd)
	for i in range(12+int(w/50.0)):
		var x := _dice(0,w)
		var y := _dice(10,maxi(14,int(h*0.44)))
		var c := 0xffe8bc if zone!=3 else 0xc3798f
		for j in range(6):
			_r(x+_dice(-28,18),y+_dice(-2,3),_dice(7,46),_dice(1,3),c)
		_r(x-37,y+7,49,1,c)
		_r(x-44,y+7,4,1,c)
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
	var dark:int = [0x324657,0x1d4149,0x304057,0x332640][zone]
	var mid:int = [0x526576,0x32565a,0x526576,0x553751][zone]
	var edge:int = [0x889184,0x5d8780,0x71928b,0x91616a][zone]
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
	var y := _floor_y
	if zone != 2:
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
			_maple(350,y,145)
			_house(540,y-68,87,1)
			_curtain(105,y-49,31,0xb13847)
			_curtain(237,y-49,35,0x1e6d74)
			_curtain(540,y-117,32,0xc44847)
			_casks(186,y)
			_casks(292,y)
			_casks(471,y-68)
			_maple(730,y,128)
			_house(842,y,74,2)
			_house(997,y,65,1)
			_curtain(842,y-49,31,0x277671)
			_curtain(997,y-49,39,0xa34556)
			_casks(925,y)
			_maple(1080,y,171)
			for pair in [[163,315,77],[634,769,126],[910,1071,78]]:
				var span:int = pair[1]-pair[0]
				for i in range(span):
					var dy := int(17*sin(PI*i/span))
					_r(pair[0]+i,y-pair[2]+dy,1,2,INK)
					if i%34==11:
						_lamp(pair[0]+i,y-pair[2]+dy)
		1:
			for j in range(27):
				_bamboo(_dice(0,1100),y,false)
			for x in [17,38,86,227,243,302,497,551,557,577,642,742,757,812,1014,1064]:
				_bamboo(x,y,true)
			for x in [133,339,702,890,995]:
				_r(x,y-44,6,44,INK)
				_r(x-6,y-45,18,4,INK)
				_lamp(x+3,y-40)
		2:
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
	if zone==2:
		_bank(0,y,192)
		_bank(960,y,144)
	else:
		_bank(0,y,1104)
	var bridge=preload("res://data/encounters.gd").BRIDGES[zone]
	_bridge(bridge[0],y-68,bridge[1])
	_lamp(bridge[0]+3,y-54)
	_lamp(bridge[0]+bridge[1]-9,y-54)
	for rung in bridge[2]: _ladder(rung-394,y)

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
	if _key != Vector3i(zone,w,h):
		_key = Vector3i(zone,w,h)
		_rng.seed = 19871 + zone
		_floor_y = h-78
		_horizon()
		_sky = ImageTexture.create_from_image(_canvas)
		_ranges()
		_ridge = ImageTexture.create_from_image(_canvas)
		_foreground()
		_town = ImageTexture.create_from_image(_canvas)
		_canvas = null
	var pan := roundi(cam)
	draw_texture(_sky,Vector2.ZERO)
	draw_texture(_ridge,Vector2(-roundi(cam*0.42),0))
	if zone==2:
		for i in range(65):
			var px := int(fposmod(i*77+t*13,w))
			draw_rect(Rect2(px,_floor_y-41+(i*29)%117,4+i%9,1),Color(1,0.93,0.74,0.5+0.38*sin(i+t*2)))
	if zone!=1:
		for j in range(5):
			var x := int(fposmod(t*11+w*0.25+j*13-cam*0.09,w+18))-9
			var y := int(h*0.21+sin(j*3.1+t*0.6)*6-absf(j-2)*5)
			var wing := roundi(sin(t*4.5+j*3))
			var c := Color("534158") if zone!=3 else Color("e78b80")
			draw_rect(Rect2(x-1,y,3,1),c)
			draw_rect(Rect2(x-3,y+wing,2,1),c)
			draw_rect(Rect2(x+2,y+wing,2,1),c)
	draw_texture(_town,Vector2(-pan,0))
	for lamp in _lamps:
		var x := lamp.x-pan
		if x > -12 and x < w+12:
			var power := 0.075+0.023*sin(lamp.x+t*4)+0.014*cos(t*6)
			for rad in [13,9,5]:
				draw_circle(Vector2(x,lamp.y),rad,Color(1.0,0.73,0.23,power))
	for i in range(34):
		var x := floorf(fposmod(i*101+12*sin(i+t*1.1)+t*(6+i%10)-cam*1.12,w))
		var y := floorf(fposmod(i*157+t*(8+i%17),_floor_y+15))
		if zone==3:
			y = _floor_y-y
		var c:Color = [Color("ff914e"),Color("cbe870"),Color("ffe39d"),Color("ff8a75")][zone]
		if i%3==0:
			draw_rect(Rect2(x,y,2,1),c)
			draw_rect(Rect2(x+roundi(sin(i+t*3)),y-1,2,1),c)
		else:
			draw_rect(Rect2(x,y,1,1),Color(1.0,0.94,0.65,0.6+0.4*sin(t*3+i)))
