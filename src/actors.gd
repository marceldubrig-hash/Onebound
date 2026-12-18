extends RefCounted
## Pixel modules. All coordinates refer to the unmirrored boot anchor.
const Gear=preload("res://src/equipment.gd")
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
	var robe:Color = Color("686497") if d.get("night_robe",false) else CLOTH[job]
	var lining:Color = robe.darkened(.4)
	var metal:Color = [DEEP,JADE,GOLD][armor]
	var patina:Color = [DEEP,Color("176066"),Color("963c35")][armor]
	var weapon_id := clampi(int(d.get("weapon",0)),0,2)
	var chest:=Gear.current(d,"armor")
	if armor and chest:
		metal=metal.lerp(Gear.COLORS[chest.rarity],.38)
	var boots:=Gear.current(d,"boots")
	var gloves:=Gear.current(d,"gloves")
	var pendant:=Gear.current(d,"pendant")
	var walking := state=="run" or state=="climb"
	var step := sin(floor(t*12.0)*PI/3.0)
	var bounce := roundi(absf(step)*2.0) if walking else int(sin(t*3.1)>.25)
	var harvesting := state in ["mining","woodcutting","fishing"]
	var swing := state=="attack" or state=="skill" or harvesting
	var phase := clampi(floori(t*9.0 if harvesting else t*20.0),0,8) if swing else -1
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
	# The travel scarf stays visible on all coats. The mantle moves separately.
	var x := offset
	var y := -bounce
	var drift := roundi(sin(t*5))
	var reach := 17 if walking else 12
	box(x-reach,y-20+drift,reach-2,5,INK)
	box(x-reach+1,y-19+drift,reach-3,3,robe)
	box(x-reach+2,y-19+drift,1,3,GOLD)
	if d.get("cape",false):
		# Three folds; the longest one trails behind the running silhouette.
		var left := x-(23 if walking else 20)
		var rise := 3 if walking else 0
		for i in 18:
			var u := float(i)/17.0
			var edge := roundi(lerpf(x-9,left,sqrt(u)))+roundi(u*sin(i*.36+t*4))
			var row := y-21+i-roundi(rise*u)
			var width := x-edge-3
			box(edge-1,row,width+2,1,INK)
			box(edge,row,width,1,Color("952e45"))
			box(edge+1,row,2,1,RED)
			box(edge+4,row,2,1,Color("5f2646"))
			if i==14 or i==16:
				box(edge,row,width,1,GOLD)
		stroke(x-9,y-19,left+4,y-8-rise,1,GOLD)
		box(left+3,y-10-rise,2,2,WHITE)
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
		if armor:
			box(foot-2,-7-knee,4,3,patina)
			box(foot-2,-7-knee,1,3,metal)
		box(foot-2,-4-knee,4,1,metal if armor else robe)
		box(foot-2,-2-knee,6,1,Color("88605a"))
		if boots:
			var leather:Color=Gear.COLORS[boots.rarity]
			box(foot-2,-6-knee,4,5,leather.darkened(.5))
			box(foot-2,-6-knee,4,1,leather)
			box(foot-1,-3-knee,5,2,leather)
			box(foot+2,-3-knee,1,1,WHITE)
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
	if armor:
		# Overlapping lames, clan-coloured sash and separate shoulder wings.
		var armor_colors := [INK,patina,metal,WHITE,robe]
		stamp(x-8,y-22,[
			".00000000000000.",
			"0122211444112220",
			"0233221444123320",
			"0122211222112210",
			"0221112333211120",
			"0012221222122200",
			".01111222211110.",
			".04444433444440.",
			".00000000000000.",
			"0122220110222210",
			"0111110220111110",
			"0122220220222210",
			"0011110110111100",
			"..0000.00.0000.."
		],armor_colors)
		if armor==2:
			stamp(x-12,y-25,["00.......","02300000.","012232210","002222210",".01111110",".02222220","..000000."],armor_colors)
			stamp(x-3,y-18,["..323..",".32223.","3224223",".32223.","..323.."],armor_colors)
		else:
			stamp(x-10,y-22,[".000000.","02333220","01222210","02111120",".000000."],armor_colors)
	if pendant:
		stroke(x-4,y-20,x,y-16,1,GOLD)
		stroke(x+4,y-20,x,y-16,1,GOLD)
		stamp(x-2,y-18,["..0..",".010.","01210",".010.","..0.."],[INK,Gear.COLORS[pendant.rarity],WHITE])
	head(d,x,y-21,locks,skin,hair,female,state=="hurt" or fposmod(t,4.0)>3.84)
	var hx := x+int([8,16,8,11][job])
	var hy := y-14
	if walking:
		hy -= roundi(step*3)
		if state=="climb": hy-=7
	if swing:
		hx += [-3,-4,-4,-1,4,5,4,2,0][phase]
		hy += [-5,-9,-10,-9,-4,-3,-2,-1,0][phase]
	if job==1 and swing and not harvesting:
		hx=x+15
		hy=y-18
	if state=="block":
		hy-=4
	stroke(x+5,y-18,hx,hy,6,INK)
	stroke(x+5,y-18,hx,hy,4,patina if armor else robe)
	if armor:
		box(x+4,y-21,5,4,INK)
		box(x+4,y-20,5,2,metal)
		box(x+4,y-20,2,1,WHITE)
		box(hx-3,hy-2,2,4,metal)
	if not d.get("npc",false) and state!="climb":
		var tool_color:=JADE
		var tool_plus:=0
		if harvesting:
			var tool:Dictionary=preload("res://src/workbench.gd").active(d,state)
			if not tool.is_empty():
				tool_color=preload("res://src/workbench.gd").COLORS[tool.get("tier",0)]
				tool_plus=tool.get("plus",0)
		if state=="fishing":
			var tip := hy-23+roundi(6*sin(t*TAU))
			var fy := y+2+roundi(sin(t*TAU*3)*2)
			stroke(hx,hy,hx+24,tip,3,INK)
			stroke(hx,hy,hx+24,tip,1,tool_color)
			tool_glow(hx+24,tip,tool_plus,t,tool_color)
			stroke(hx+24,tip,x+54,fy,1,WHITE)
			box(x+52,fy-4,5,5,INK)
			box(x+53,fy-3,3,3,GOLD if phase<5 else JADE)
		elif harvesting:
			var ex:int=hx+[13,7,2,10,16,15,14,13,13][phase]
			var ey:int=hy+[-9,-15,-17,-12,1,4,0,-5,-9][phase]
			if state=="woodcutting" and phase in [4,5]: ex=30
			tool_glow(ex,ey,tool_plus,t,tool_color)
			stroke(hx,hy,ex,ey,4,INK)
			stroke(hx,hy,ex,ey,2,GOLD.darkened(.36))
			if state=="mining":
				stroke(ex-6,ey-2,ex+7,ey+2,4,INK)
				stroke(ex-6,ey-3,ex+6,ey+1,2,tool_color)
			else:
				stamp(ex-4,ey-6,["....00000.","0000233400","0122233340","0122223340","0000223340","....023340","....02340.","....0000.."],[INK,GOLD,tool_color.darkened(.32),tool_color,WHITE])
		else:
			weapon(hx,hy,job,plus,phase,state=="skill",weapon_id,t)
		if (job==0 or state=="block") and not harvesting:
			var sx := x+10 if state=="block" else x-7
			stamp(sx-4,y-19,[".0000000.","012222210","013333310","013323310","013222310","013323310","013333310",".0133310.","..01210..","...000..."],[INK,metal,GOLD,lining])
	box(hx-2,hy-2,5,5,INK)
	box(hx-1,hy-1,3,3,skin)
	box(hx-1,hy-1,3,1,skin.lightened(.3))
	if gloves:
		var cuff:Color=Gear.COLORS[gloves.rarity]
		box(hx-2,hy-1,4,3,cuff.darkened(.25))
		box(hx-2,hy-2,4,1,cuff)
		box(hx-1,hy-2,1,1,WHITE)
		box(x-7,y-15,4,3,cuff)

func head(d:Dictionary,x:int,y:int,h:Color,s:Color,style:int,female:bool,blink:bool):
	var dark := h.darkened(.32)
	var shine := h.lightened(.28)
	var shade := s.darkened(.23)
	var eye:Color = EYES[int(d.get("eyes",0))]
	var f := int(d.get("face",0))
	var hat := bool(d.get("helm",false))
	if style==1 or (style==2 and not hat):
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
	if style==3 and not hat:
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
		stamp(x-11,y-22,[
			"......0000000000......",
			"....00111222211100....",
			"...0111222111111110...",
			"..011222211111111110..",
			"..011221110111111110..",
			".01111111030111111110.",
			".01111110333011111110.",
			"0011111110301111111100",
			"0222222222222222222220",
			"0333333333333333333330",
			"0000000000000000000000",
			"011110................",
			"022220................",
			"011110................",
			"033330................",
			"000000................"
		],[INK,DEEP,Color("829bad"),Gear.COLORS[Gear.current(d,"helm").get("rarity",0)]])
		for side in [-1,1]:
			stroke(x+2,y-15,x+2+side*6,y-19,3,INK)
			stroke(x+2+side*6,y-19,x+2+side*7,y-23,3,INK)
			stroke(x+2,y-15,x+2+side*6,y-19,2,GOLD)
			stroke(x+2+side*6,y-19,x+2+side*7,y-23,2,GOLD)
		box(x,y-17,5,4,INK)
		box(x+1,y-17,3,3,RED)
		box(x+1,y-17,1,1,WHITE)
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

func segment(a:Vector2,b:Vector2,width:int,tint:Color):
	stroke(roundi(a.x),roundi(a.y),roundi(b.x),roundi(b.y),width,tint)

func weapon(x:int,y:int,job:int,plus:int,phase:int,special:bool,kind:int,time:float):
	# A weapon family defines the silhouette. Upgrades only add light.
	var tier := clampi(floori(plus/3.0),0,3)
	var glow:Color = [GLOW[job],Color("65ffe0"),Color("ffb649")][kind]
	var core:Color = [Color("94b6cb"),Color("25b9a2"),Color("ff9c36")][kind]
	var trim:Color = [Color("a55f42"),Color("14665d"),Color("b83d33")][kind]
	var edge := core.lightened(.42)
	var hit := phase>=4 and phase<=6
	var grip := Vector2(x,y)
	var focus := grip
	if job==0 or job==2:
		var aim := Vector2(9,-15)
		if phase>=0:
			aim = [Vector2(3,-18),Vector2(-6,-19),Vector2(-8,-18),Vector2(7,-18),Vector2(19,-7),Vector2(20,1),Vector2(16,9),Vector2(15,6),Vector2(13,-6)][phase]
		var n := aim.normalized()
		var wing := n.orthogonal()
		var base := grip+n*4
		var tip := grip+aim+n*kind
		var bar := wing*4
		var width := 5 if kind==2 else 3
		focus = tip
		if hit:
			for i in 13:
				var point := grip+Vector2(22+tier*2,0).rotated((phase-5)*.49-i*.12)
				box(roundi(point.x),roundi(point.y),2,3 if special else 2,glow)
		if tier>=2:
			segment(base,tip,width+4,Color(glow,.16))
		segment(grip,tip-n*2,width+2,INK)
		segment(base,tip-n*2,width,core)
		segment(tip-n*3,tip+n,2,core)
		segment(base+wing,tip+wing,1,WHITE)
		segment(base-bar,base+bar,4,INK)
		segment(base-bar,base+bar,2,edge)
		if kind==1:
			# Jade crescent with reverse hooks.
			for side in [-1,1]:
				var spur:Vector2 = base+side*bar
				segment(spur,spur+n*5,3,INK)
				segment(spur,spur+n*5,2,core)
			segment(base-wing*2+n*4,tip-wing*4-n*3,2,trim)
			segment(tip-wing*4-n*3,tip,2,core)
		elif kind==2:
			# Solar saw teeth.
			for i in 3:
				var tooth := base+n*(5+i*4)
				segment(tooth,tooth-wing*5-n*3,3,trim)
				segment(tooth,tooth-wing*5-n*3,1,GOLD)
		if job==2:
			for k in [7,11,15]:
				var rune:Vector2 = grip+n*k
				segment(rune,rune,3,INK)
				segment(rune,rune,1,glow)
	elif job==1:
		var pull := 12 if phase==0 else 8 if phase==1 else 4
		focus = grip+Vector2(8,-6)
		for side in [-1,1]:
			var bend := grip+Vector2(1,side*7)
			var notch := grip+Vector2(-5,side*(11))
			var hook := notch+Vector2(5,-side*4)
			if tier>=2:
				segment(bend,notch,7,Color(glow,.34))
			segment(grip,bend,5,INK)
			segment(bend,notch,4,INK)
			segment(grip,bend,3,trim)
			segment(bend,notch,2,core)
			segment(notch,Vector2(x-pull,y),1,WHITE)
			segment(notch,notch,3,edge)
			if kind==1:
				segment(bend,hook+Vector2(6,0),3,trim)
				segment(hook+Vector2(6,0),notch,2,core)
			elif kind==2:
				for i in 3:
					var v := grip+Vector2(2,side*(3+i*2))
					segment(v,v+Vector2(4-i,side*(2+i)),2,core)
					segment(v,v+Vector2(4-i,side*(2+i)),1,GOLD)
		if phase==0:
			var end := x-pull+17
			stroke(end-15,y,end,y,1,WHITE)
			box(end-2,y-1,3,3,glow)
	else:
		var shift := 7 if hit else 5
		var top := x+shift
		focus = Vector2(top,y-16)
		stroke(x-shift,y+11,top,y-17,5,INK)
		stroke(x-shift,y+11,top,y-17,3,trim)
		stroke(x-shift,y+11,top,y-17,1,edge)
		if tier>=2:
			box(top-6,y-23,13,14,Color(glow,.14))
			box(top-8,y-21,17,10,Color(glow,.19))
		var lamp := [INK,trim,edge,core,WHITE]
		match kind:
			0:
				stamp(top-4,y-20,["...000...","..01210..","000000000",".0333330.",".0344430.",".0344430.",".0333330.",".0000000.","...020...","...030..."],[INK,trim,GOLD,RED,WHITE])
			1:
				stamp(top-5,y-23,[".....0.....","....020....","...02320...","..0233320..",".023343320.","02334443320",".023343320.","..0233320..","...02320...","....020....",".....0....."],lamp)
			2:
				stamp(top-6,y-23,["..000000000..",".01222222210.","0121333331210","0213344433120","0213444443120","0213444443120","0213344433120","0121333331210",".01222222210.","..000000000.."],lamp)

	if plus>0:
		for i in plus:
			var mote:=focus+Vector2(4+i%4,0).rotated(floor(time*9)*.13+i*2.4)
			box(roundi(mote.x),roundi(mote.y),1,1,Color(glow,.54+.05*plus))
	if tier==3:
		# Two independent seals follow the tip of a fully forged weapon.
		for i in 2:
			var drift := roundi(sin(time*3+i*PI)*2)
			var pos := focus+Vector2(8-i*3,i*9+drift)
			stamp(roundi(pos.x)-2,roundi(pos.y)-2,["..0..",".010.","01210",".010.","..0.."],[INK,glow,WHITE])
	if tier>=2:
		for i in (4 if tier==3 else 2):
			var angle := floorf(time*9)*.18+i*PI*.5+PI*.45
			var star := focus+Vector2(7*cos(angle),8*sin(angle))
			var r := 2 if tier==3 else 1
			box(roundi(star.x)-r,roundi(star.y),r*2+1,1,glow)
			box(roundi(star.x),roundi(star.y)-r,1,r*2+1,WHITE)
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
	if special and hit:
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
		13,14:
			preload("res://src/choir.gd").creature(self,id,t)
		11,12:
			preload("res://src/salt.gd").creature(self,id,t)
		9,10:
			preload("res://src/windbreak.gd").creature(self,id,t)
		7,8:
			preload("res://src/reeds.gd").creature(self,id,t)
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


func tool_glow(x:int,y:int,plus:int,t:float,tint:Color):
	for i in plus:
		var angle:=t*TAU+i*2.4
		box(x+roundi(8*cos(angle)),y+roundi(7*sin(angle)),2,2,WHITE if i%3==0 else tint)
