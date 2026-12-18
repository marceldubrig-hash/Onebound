extends Node2D
const Reeds=preload("res://src/reeds.gd")
const Ford=preload("res://src/ford.gd")
const Routes=preload("res://src/routes.gd")
var build_name: String = str(ProjectSettings.get_setting("application/config/version","dev"))
const Rain=preload("res://src/rain.gd")
const Fish = preload("res://src/fishing.gd")
const WOOD_NODES=Routes.TREES
const CHOP_DISTANCE:=33
const Bench=preload("res://src/workbench.gd")
const Orchard=preload("res://src/orchard.gd")
var gathering = preload("res://src/professions.gd").new()
var attribute_pick: int = -1
var profession_tab: String = "mining"
const BeastTabs=preload("res://src/bestiary_tabs.gd")
var bestiary_index: int = 0
const ink=Color("18182e")
const slate=Color("323552")
const paper=Color("fff0cc")
const mint=Color("64ebc4")
const gold=Color("ffcb71")
const red=Color("ef6656")
const haze=Color("b1bdd4")
const dawn=preload("res://art/dawn.png")
const A=preload("res://src/actors.gd")
const jobs=["Eisenwacht","Windläufer","Siegelweber","Laternenhüter"]
const zones=Routes.NAMES
const styles=["Schwert · Schild","Bogen · Tempo","Siegel · Fernkampf","Licht · Fernkampf"]
const skills=["Sonnenhieb","Pfeilhagel","Riss","Sturmlicht"]
const faces=["Sanft","Ernst","Sprossen","Narbe"]
const hair=["Kurz","Zopf","Knoten","Wild"]
const colors=["Nacht","Kupfer","Silber","Pflaume"]
const eyes=["Braun","Jade","Blau","Gold"]
var font=ThemeDB.fallback_font
var buttons=[]
var offset=Vector2.ZERO
var w=640
var h=320
var pad=8
var mid=320
var time=0.0
var d={}
var panel=""
var screen="title"
var slots=[]
var edit=LineEdit.new()
var slot=1
var muted=false
var eco=false
var lab=false
var field=preload("res://src/field.gd").new()
var model=preload("res://src/model.gd").new()
var admin=preload("res://src/admin.gd").new()
var speed=1.0
var cam=0.0
var flash=""
var ttl=0.0
var report=""
var fade=0.0
var allow_lab=OS.has_feature("editor") or OS.has_feature("ob_admin")
func move(x,y):
	offset=Vector2(x,y)
	draw_set_transform(offset)
func box(x,y,a,b,c):
	draw_rect(Rect2(x,y,a,b),c)
func txt(x,y,s,n=12,c=paper):
	draw_string(font,Vector2(x,y),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,n,c)
func center(x,y,s,n=12,c=paper,limit=600):
	while n>8 and font.get_string_size(s,0,-1,n).x>limit:
		n-=1
	txt(round(x-font.get_string_size(s,0,-1,n).x/2),y,s,n,c)
func card(x,y,a,b,c=ink,edge=Color("635971")):
	box(x+3,y+4,a-6,b,Color("14122599"))
	box(x+2,y,a-4,b,edge)
	box(x,y+2,a,b-4,edge)
	box(x+2,y+1,a-4,b-2,c)
	box(x+1,y+2,a-2,b-4,c)
func btn(x,y,a,b,label,cmd,active=false):
	card(x,y,a,b,Color("17615c") if active else slate,mint if active else Color("76718a"))
	center(x+a/2,y+b/2+4,label,12,Color.WHITE if active else paper,a-8)
	buttons.append([Rect2(offset+Vector2(x,y),Vector2(a,b)),cmd])
func shade():
	box(0,0,w,h,Color("0d0e25a9"))
func portrait(p,data,k):
	draw_set_transform(p+offset,0,Vector2(k,k))
	A.hero(self,Vector2.ZERO,data,"idle",time,1)
	draw_set_transform(offset)
func backdrop():
	var size=dawn.get_size()
	var z=maxf(w/size.x,h/size.y)*1.045
	var r=Vector2(w,h)-size*z
	draw_texture_rect(dawn,Rect2(r*Vector2(.5+sin(time*.12)*.28,.53),size*z),false)
	for i in 30:
		var x=fmod(i*113+time*(13+i%4)+sin(time+i)*9,w)
		var y=fmod(i*61+time*(9+i%5),h)
		box(int(x),int(y),4,2,gold if i%3 else red)
		box(int(x)+2,int(y)-1,3,1,red)
func title():
	var y=int(h*.28)
	var glyphs={"O":[14,17,17,17,17,17,14],"N":[17,25,25,21,19,19,17],"E":[31,16,16,30,16,16,31],"B":[30,17,17,30,17,17,30],"U":[17,17,17,17,17,17,14],"D":[30,17,17,17,17,17,30]}
	for layer in [0,1,2]:
		for i in 8:
			for j in 7:
				for k in 5:
					if glyphs["ONEBOUND"[i]][j] & (16>>k):
						var x=mid-164+i*42+k*7
						var b=y-36+j*7
						if layer==0: box(x-3,b-3,13,16,ink)
						elif layer==1: box(x,b+3,7,7,Color("ac493a"))
						else: box(x,b,7,7,paper if j<4 else gold)
	card(mid-111,y+26,222,25)
	center(mid,y+43,"D I E    M O R G E N L A N D E",12,gold)
	btn(mid-108,h-100,216,39,"Reise beginnen","slots",true)
	btn(mid-88,h-54,176,32,"Einstellungen","settings")
	card(w-pad-131,h-32,130,23)
	center(w-pad-66,h-16,build_name + ("   /   QA" if allow_lab else ""),11)
func duration(s):
	return "%dh %02dm"%[int(s/3600),int(s/60)%60]
func select():
	shade()
	var y=int(h/2)-150
	center(mid,y+24,"Wähle deine Reise",20)
	for i in 3:
		var x=mid-283+i*191
		var c=slots[i]
		card(x,y+37,184,218,ink,Color("ac9062"))
		center(x+92,y+57,"REISE   0"+str(i+1),11,gold)
		if c.is_empty():
			center(x+92,y+139,"+",32,mint)
			center(x+92,y+169,"Freier Platz",13,haze)
		else:
			portrait(Vector2(x+92,y+114),c,1)
			center(x+92,y+132,"%s  ·  Lv %d"%[c.nick,c.level],14,paper,174)
			center(x+92,y+149,"%s  +%d  ·  R%d"%[jobs[c.job],c.plus,c.armor+1],11,mint)
			center(x+92,y+166,zones[c.zone]+("  ·  Auto" if c.auto else "  ·  Aktiv"),11)
			center(x+92,y+182,"Spielzeit  "+duration(c.played),11,haze)
			center(x+92,y+197,"Offline  "+duration(maxi(0,model.now()-c.stamp)),11,haze)
		btn(x+10,y+207,164,34,"Erstellen" if c.is_empty() else "Weiterspielen","slot"+str(i+1),true)
	btn(mid-75,y+262,150,33,"Zurück","title")
func create():
	shade()
	var x=mid-278
	var y=int(h/2)-146
	card(x,y,556,292)
	txt(x+19,y+28,"Deine Figur",18,gold)
	center(x+103,y+217,styles[d.job],12,mint)
	portrait(Vector2(x+96,y+197),d,2.6)
	for i in 4:
		btn(x+205+i%2*167,y+14+int(i/2)*38,162,34,jobs[i],"job"+str(i),d.job==i)
	var labels=["Form   "+("W" if d.female else "M"),"Gesicht   "+faces[d.face],"Haut   "+str(d.skin+1),"Haar   "+hair[d.hair],"Farbe   "+colors[d.color],"Augen   "+eyes[d.eyes]]
	for i in 6:
		btn(x+205+i%2*167,y+101+int(i/2)*40,162,35,labels[i],["female","face","skin","hair","color","eyes"][i])
	btn(x+18,y+239,160,36,"Zurück","slots")
	btn(x+205,y+239,329,36,"Reise beginnen","begin",true)
func bar(x,y,a,f,c):
	box(x-1,y-1,a+2,6,ink)
	box(x,y,a,4,slate)
	box(x,y,round(a*clampf(f,0,1)),4,c)
var gate=preload("res://src/gate.gd").new()
var puk=preload("res://src/klamm.gd").new()
var village=preload("res://src/village.gd").new()
func world():
	var o=Vector2(-cam,h-78)
	village.wildlife(self,o)
	village.people(self,o)
	if d.zone==0:
		var b=o+Vector2(600,-68)
		box(b.x-2,b.y-22,4,20,ink)
		box(b.x-5,b.y-16,10,9,gold)
		box(b.x-7,b.y-8,14,2,gold)
		buttons.append([Rect2(b-Vector2(16,30),Vector2(32,32)),"bell"])
	for m in field.mobs:
		var p=o+m.pos
		if p.x< -60 or p.x>w+60: continue
		var y=p.y-(89 if m.id==6 else 42)
		A.mob(self,p,m.id,time,m.dir,m.hurt)
		bar(p.x-17,y,34,float(m.hp)/m.spec.hp,red)
		if is_same(m,field.target) or m.id==6:
			var tag_y=y-(43 if m.id!=6 else 28)
			card(p.x-54,tag_y,108,19)
			center(p.x,tag_y+13,m.spec.name,10,gold)
	if d.zone in [0,1,2] and gathering.job=="":
		var branch:Vector2=o+Routes.branch(d.zone)
		if branch.x>pad+60 and branch.x<w-pad-60:
			var dest:int=Routes.AREAS[d.zone].upper
			var ready:bool=Routes.entry(d,dest)==""
			var label:String=zones[dest]+" ›" if ready else ["Holzfällen 3 ›","Fischerei 2 ›","Fischerei 5 ›"][d.zone]
			btn(branch.x-57,branch.y-116,114,36,label,Routes.BRANCH_KEYS[d.zone],ready)
	if Routes.fishing_site(d.zone)!="":
		var pool:Vector2=o+Vector2(Routes.AREAS[d.zone].pier+56,3)
		for j in 5:
			var width_px=48-abs(2-j)*6
			box(pool.x-width_px,pool.y+j*4-7,width_px*2,4,[ink,Color("337184"),Color("43a49c"),Color("36778c"),ink][j])
		for j in 6:
			box(pool.x-34+j*12+round(sin(time*3+j)*4),pool.y+j%3*3-2,7,2,mint)
		var fx=pool.x+round(sin(time*1.7)*21)
		box(fx-6,pool.y,11,5,gold)
		box(fx-9,pool.y-1,4,7,gold)
		box(fx+2,pool.y+1,2,2,ink)
		if gathering.job!="fishing":
			btn(pool.x-32,pool.y-54,64,33,"Angeln","pond")
		buttons.append([Rect2(pool.x-41,pool.y-16,82,32),"pond"])
	if not Routes.trees(d.zone).is_empty():
		for i in Routes.trees(d.zone):
			var p=o+Vector2(WOOD_NODES[i],0)
			if p.x < -36 or p.x > w+36: continue
			var working:bool=gathering.job=="woodcutting" and gathering.node_id==str(i)
			var phase:float=gathering.elapsed/gathering.duration if working else -1.0
			if d.zone==Routes.RIDGE: Orchard.pine(self,p,i,time,phase)
			else: Orchard.draw_tree(self,p,i,time,phase)
			if not working:
				if d.zone==Routes.RIDGE:
					btn(p.x-38,p.y-108,76,36,"Harz" if i==4 else "Holz","wood_node"+str(i))
				else: icon(p.x-16,p.y-102,"wood","wood_node"+str(i),false,"",32)
				buttons.append([Rect2(p.x-30,p.y-72,60,74),"wood_node"+str(i)])
	village.events(self,o)
	if d.zone==Routes.VAULT:
		var furnace_x:=int(o.x)+548
		if furnace_x>pad+60 and furnace_x<w-pad-60:
			btn(clampi(furnace_x-57,pad+114,w-pad-228),o.y-139,114,38,"Bronzeguss","foundry",true)
	if d.zone==Routes.GORGE: puk.world(self,o)
	if d.zone==Routes.RAIN: Rain.world(self,o)
	if d.zone==Routes.FORD: Ford.world(self,o)
	if d.zone==3: gate.world(self,o)
	var pv: Dictionary = gathering.view(d)
	if pv.active:
		A.hero(self,o+field.pos,d,pv.job,float(pv.progress),field.dir)
	else:
		A.hero(self,o+field.pos,d,field.state,field.anim,field.dir)
	field.draw_vfx(self,o)
	for drop: Dictionary in field.drops:
		var loot_at: Vector2 = o+drop.pos
		if loot_at.x<0 or loot_at.x>w: continue
		var strength: int = clampi(int(drop.rarity),0,5)
		var beam: Color = Gear.COLORS[strength]
		draw_line(loot_at-Vector2(0,8+strength*6),loot_at+Vector2(0,3),Color(beam,.72),1.0+strength)
		if drop.get("gear",{}):
			BagUI.sprite(self,loot_at,drop.gear.slot,beam,drop.gear.family)
		elif drop.item=="echoash": BagUI.sprite(self,loot_at,"echoash",Color("dfbbff"))
		elif drop.item=="salt": BagUI.sprite(self,loot_at,"salt",Color("ffa7bc"))
		elif drop.item=="feather": BagUI.sprite(self,loot_at,"feather",mint)
		elif drop.item=="silk":
			Reeds.spool(self,loot_at)
		else: G.paint(self,str({"gold":"gold","ore":"ore","books":"book","runes":"rune","armor":"armor"}.get(drop.item,"bag")),loot_at)
		if int(drop.amount)>1:
			center(loot_at.x,loot_at.y+17,str(drop.amount),9,beam)
	for fx in field.effects:
		var p=o+fx.pos
		center(p.x+1,p.y+1,fx.text,12,ink)
		center(p.x,p.y,fx.text,12,fx.color)
	hud(o)
const G=preload("res://src/glyph.gd")

const Gear=preload("res://src/equipment.gd")
const BagUI=preload("res://src/bag.gd")
var pack=BagUI.new()
var book=preload("res://src/skill_book.gd").new()
func icon(x,y,key,cmd,active=false,badge="",size=42,caption=""):
	var q=int(size/2)
	card(x,y,size,size,Color("15534e") if active else Color("222138"),mint if active else Color("c4995f"))
	box(x+4,y+3,size-8,2,Color("fff0cc29"))
	box(x+4,y+size-5,size-8,2,Color("0c0c2299"))
	G.paint(self,key,Vector2(x+q,y+q-(5 if caption else 0)))
	if caption: center(x+q,y+size-5,caption,9,paper,size-4)
	if badge!="":
		var a=maxi(15,8+str(badge).length()*6)
		box(x+size-a,y+size-13,a,13,ink)
		center(x+size-a/2,y+size-3,str(badge),10,gold)
	if cmd!="": buttons.append([Rect2(offset+Vector2(x,y),Vector2(size,size)),cmd])
func hud(o):
	var s=model.stats(d)
	card(pad,6,179,52,ink,Color("b69061"))
	portrait(Vector2(pad+23,52),d,1)
	center(pad+106,21,d.nick+"   ·   Lv "+str(d.level),12,gold,130)
	for i in 3:
		var y=26+9*i
		var value=[d.hp,d.mp,d.xp][i]
		var cap=[s.hp,100,s.need][i]
		bar(pad+46,y,97,float(value)/cap,[red,Color("53bce8"),mint][i])
		center(pad+160,y+5,str(int(value)),9,paper,30)
	var right=w-pad
	icon(right-42,6,"menu","menu")
	icon(right-90,6,"bag","bag")
	if allow_lab: icon(right-138,6,"admin","admin",lab,"",42,"Test" if lab else "Admin")
	card(mid-69,6,144,31,ink,Color("a98b63"))
	G.paint(self,"map",Vector2(mid-50,21))
	center(mid+16,26,zones[d.zone],12,paper,108)
	buttons.append([Rect2(mid-69,6,144,34),"map"])
	if lab:
		card(mid-60,40,120,19)
		center(mid,54,"TEST  ×"+str(speed),10,gold)
	for side in [-1,1]:
		var dest=Routes.next(d.zone,side)
		if dest<0: continue
		var px=o.x+(36 if side<0 else 1064)
		var xx=pad if side<0 else right-108
		var yy=h-220
		var cmd="west" if side<0 else "east"
		var here=px>=0 and px<=w
		if here:
			buttons.append([Rect2(px-32,o.y-78,64,97),cmd])
			yy=h-220
		card(xx,yy,108,27,Color("222138e6"),gold if here else Color("947b65"))
		center(xx+54,yy+18,("‹  " if side<0 else "")+zones[dest]+("  ›" if side>0 else ""),11,gold if here else paper,102)
		buttons.append([Rect2(xx,yy-5,108,39),cmd])
	icon(pad,h-53,"quest","quest",false,"!" if [d.kills>=5,d.plus>=1,d.boss,false][d.quest] else "",46)
	if d.zone==0:
		icon(pad+52,h-53,"forge","forge",false,"",46)
		icon(pad+104,h-53,"chest","mine",false,"",46)
		icon(pad+156,h-53,"wood","professions",false,"",46)
	elif d.zone==Routes.RIDGE:
		btn(pad+52,h-53,104,46,"Harz %d"%d.get("resin",0),"ridge_book")
	elif d.zone in [Routes.FORD,Routes.RAIN]:
		btn(pad+52,h-53,104,46,"Fangbuch","fish_book")
	elif not Routes.nodes(d.zone).is_empty():
		icon(pad+52,h-53,"mine","dig",true,"",46)
		icon(pad+104,h-112,"wood","professions",false,"",40)
		G.paint(self,"rune",Vector2(pad+129,h-30))
		txt(pad+145,h-26,"Kraft %d"%Routes.mining_power(d) if d.zone==Routes.EMBER else str(d.crystals)+" / 3" if d.weapons==1 else str(d.crystals),13,mint)
		if d.zone==4:
			var shaft:=Vector2(o)+Routes.SHAFT
			var open:bool=Routes.entry(d,Routes.GORGE)==""
			if shaft.x>=pad+62 and shaft.x<=right-62:
				btn(shaft.x-61,shaft.y-55,122,38,"Kupferklamm ›" if open else "Bergbau 5 ›","shaft",open)
		for i in Routes.nodes(d.zone):
			if gathering.job=="mining" and gathering.node_id==str(i): continue
			var p=o+Vector2(Routes.VEINS[i],-57)
			G.paint(self,"mine",p+Vector2(0,round(sin(time*3+i)*2)))
			if i>=Routes.COPPER:
				center(p.x,p.y-17,("Opal · 8" if i==Routes.OPAL else "Opal · 11") if i>=Routes.OPAL else ("Zinn" if i>=Routes.TIN else "Kupfer"),11,gold if Routes.barrier(d,i)=="" else haze)
			elif not (d.seams & (1<<i)): center(p.x+15,p.y,"+",15,gold)
			buttons.append([Rect2(p.x-27,p.y-21,54,88),"vein"+str(i)])
	else:
		icon(pad+52,h-53,"auto","auto",d.auto,"",46,"Auto")
		icon(right-150,h-53,"heal","heal",false,str(d.pots),46)
		icon(right-98,h-53,"block","block",false,"",46)
		book.bar(self)
	icon(right-46,h-53,"jump","jump",false,"",46)
	if preload("res://data/encounters.gd").GROUPS.has(d.zone): return
	var posx=mid
	G.paint(self,"gold",Vector2(posx-62,h-29))
	txt(posx-48,h-25,str(d.gold),12,gold)
	G.paint(self,"ore",Vector2(posx+20,h-29))
	txt(posx+34,h-25,str(d.ore),12,paper)
	if gathering.job!="" and panel=="":
		draw_gather_timing(o+field.pos)

func gather_timing_hit(feet:Vector2) -> Rect2:
	var x:=clampf(roundf(feet.x)-46,pad,maxf(pad,w-pad-92))
	return Rect2(x,roundf(feet.y)-89,92,44)

func draw_gather_timing(feet:Vector2):
	var pv:Dictionary=gathering.view(d)
	if not pv.active: return
	var hit:=gather_timing_hit(feet)
	var lit:bool=pv.timing_open
	var done:bool=pv.timing_used
	var x:=int(hit.get_center().x)-36
	var y:=int(hit.get_center().y)-4
	var left:=x+roundi(72*pv.window_from)
	var right:=x+roundi(72*pv.window_until)
	var cursor:=x+roundi(72*pv.progress)
	box(x-3,y-1,78,10,ink)
	box(x-1,y-3,74,14,ink)
	box(x,y,72,8,slate)
	box(x,y,cursor-x,8,Color("487c91"))
	box(left,y,right-left,8,gold if lit else Color("be8b49"))
	if done:
		box(x,y,72,8,mint)
		center(x+36,y-6,"+1",11,paper)
	else:
		box(cursor-2,y-2,5,12,ink)
		box(cursor-1,y-2,3,12,paper)
		if lit:
			box(x-2,y-3,76,1,gold)
			box(x-2,y+10,76,1,gold)
			box(x+33,y+12,7,2,gold)
			box(x+35,y+14,3,2,gold)
	# Either the bar or the hero accepts the same optional bonus.
	buttons.append([hit,"gather_beat"])
	buttons.append([Rect2(roundf(feet.x)-23,hit.end.y,46,48),"gather_beat"])

var artisan=preload("res://src/artisan.gd").new()

var bench_confirm:=false

func smith():
	if artisan.choice(d).is_empty(): artisan.open(d)
	artisan.draw(self)

func dialog():
	shade()
	if panel=="bag":
		pack.draw(self)
		return
	var x=mid-280
	var y=int(h/2)-144
	card(x,y,560,288,ink,Color("b78d5a"))
	var headers={"foundry":"Zinngewölbe   /   Bronzeguss","heron":"Weidenfurt   /   Die Fischzählung","gate":"Glockenschrein   /   Tor des Wächters","puk":"Kupferklamm   /   Die letzte Schicht","talk":"Aprikosenhain","market":"Mios Wanderstand","notes":"Auftragsbuch   /   Notizen","tech":"Fähigkeiten   /   "+jobs[d.get("job",0)],"tools":"Werkbank   /   "+Bench.NAMES[profession_tab],"attributes":"Attribute   /   "+jobs[d.get("job",0)],"fish_book":"Fischerei   /   Fangbuch","admin":"ADMIN    /    Testkopie","bag":"Beutel & Ausrüstung","quest":"Yuna   /   Die Frühstücksglocke","map":"Morgenlande   /   Reise","mine":"Rin   /   Werkstatt","forge":"Bao   /   Schmiede","menu":"Reisemenü","settings":"Einstellungen","report":"Während du weg warst","automation":"Automatisierung","professions":"Berufe & Werkzeuge","bestiary":"Bestiarium der Morgenlande"}
	txt(x+16,y+29,headers[panel],17,gold)
	icon(x+515,y+5,"close","close",false,"",36)
	move(x+12,y+48)
	match panel:
		"heron": Ford.draw(self)
		"gate": gate.draw(self)
		"puk": puk.draw(self)
		"tech": book.draw(self)
		"talk","market","notes": village.draw(self)
		"admin": admin.draw(self)
		"settings":
			btn(14,9,248,43,"Ton   "+("Aus" if muted else "Ein"),"mute",not muted)
			btn(274,9,248,43,"Bildrate   "+("30" if eco else "60")+" FPS","eco",eco)
			center(268,102,"Auf den Weg tippen, um zu laufen. Gegner antippen, um anzugreifen.")
			center(268,128,"Bei roter Bodenmarkierung springen oder blocken.",12,mint)
			center(268,161,"Auto in einem Kampfgebiet aktivieren, um offline weiterzukämpfen.",12,haze)
			center(268,182,"Sammeln: Bei Gold auf Figur oder Balken tippen. Zum Aufhören weglaufen.",11,paper)
			center(268,202,"ONEBOUND     /     Marcel Ubrig     /     "+build_name,11,gold)
		"report":
			var chunks=report.split(" · ")
			for i in chunks.size():
				center(268,22+i*23,chunks[i],14,mint if i==0 else paper,522)
			btn(127,180,282,37,"Weiter","close",true)
		"menu":
			for i in 6:
				btn(5+i%2*267,6+int(i/2)*56,258,47,["Beutel","Reisekarte","Automatisierung","Einstellungen","Testkopie verlassen" if lab else "Speichern","Zur Auswahl"][i],["bag","map","automation","settings","leave_lab" if lab else "save","slots"][i])
				G.paint(self,["bag","map","auto","settings","save","slots"][i],Vector2(31+i%2*267,29+int(i/2)*56))
			btn(5,174,258,42,"Berufsbuch","professions")
			btn(272,174,258,42,"Bestiarium","bestiary")
		"automation":
			btn(4,6,258,43,"Auto-Kampf   "+("an" if d.auto else "aus"),"auto",d.auto)
			btn(273,6,258,43, "Fähigkeiten   "+("an" if d.auto_skill else "aus"),"auto_skill",d.auto_skill)
			btn(4,57,258,43,"Heiltrank unter %d %%"%d.threshold,"threshold")
			btn(273,57,258,43,"Boss meiden","avoid_boss",d.avoid_boss)
			btn(4,109,258,43,"Ziel   ·   "+["Nächster Gegner","Wenig Leben","Boss zuerst"][d.priority],"priority")
			var rotate:bool=d.get("rotate_skills",false)
			btn(273,109,258,43,"Rotation   ·   "+("ab Platz %d"%(d.get("next_skill",0)+1) if rotate else "aus"),"rotate_skills",rotate)
			center(268,166,"Bei gleicher Priorität wechseln sich bereite Techniken ab.",11,haze)
			center(268,181,"Offline bis zu 72 h bei 85 % Effizienz. Keine Bosskämpfe.",11,mint)
			btn(5,188,525,34,"Fähigkeiten und Auto-Regeln","tech")
		"map":
			box(40,70,451,3,slate)
			for i in 5:
				var z=Routes.ORDER[i]
				icon(27+i*106,45,["mine","chest","skill1","rune","star"][i],"go"+str(z),d.zone==z,"",54)
				center(54+i*106,121,zones[z],12,mint if z==d.zone else paper,104)
			village.map_info(self)
		"quest":
			center(268,25,["„Die Glocke hat verschlafen. Scheuch fünf Schlafmützen auf.“","„Bao braucht Erz. Bring ihm deine Waffe und schmiede sie auf +1.“","„Kō bewacht die Glocke. Frag ihn höflich. Mit Nachdruck.“","„Danke! Jetzt ist endlich gestern.“"][d.quest],13,paper,526)
			center(268,74,["Besiege 5 Gegner   ·   %d / 5"%mini(5,d.kills),"Verbessere deine Waffe   ·   +%d"%d.plus,"Besiege Kō   ·   "+("Erledigt" if d.boss else "Glockenschrein"),"Morgenlande   ·   3 Aufträge abgeschlossen"][d.quest],16,mint)
			if d.quest<3: btn(100,104,336,38,"Belohnung abholen   ·   %d Gold"%((d.quest+1)*40),"claim",true)
			if d.get("bell",false): btn(100,157,336,41,"Notizen   ·   %d / 3"%d.get("echo",1),"live:notes")
			else: center(268,185,"Yuna zählt jeden Morgen die Glockenschläge.",12,haze)
		"professions":
			var pv: Dictionary = gathering.view(d,profession_tab)
			btn(6,5,170,36,"Bergbau","gather_mine",profession_tab=="mining")
			btn(182,5,170,36,"Holzfällen","gather_wood",profession_tab=="woodcutting")
			btn(358,5,170,36,"Angeln","gather_fish",profession_tab=="fishing")
			center(268,66,"Berufsstufe %d   ·   %d/%d EP   ·   %d Talentpunkte"%[pv.level,pv.xp,pv.next_xp,pv.points],14,mint)
			var tool=Bench.active(d,profession_tab)
			center(268,89,"%s +%d   ·   %s   ·   Holz %d   ·   Erz %d"%[Bench.NAMES[profession_tab],tool.get("plus",0),Bench.TIERS[tool.get("tier",0)],d.get("wood",0),d.ore],12,paper)
			btn(6,105,254,42,"Tempo  %d/3"%pv.talents.tempo,"talent:"+profession_tab+":tempo")
			btn(273,105,254,42,"Mehrertrag  %d/3"%pv.talents.yield,"talent:"+profession_tab+":yield")
			center(133,167,"12 % höheres Tempo je Rang",10,haze)
			center(400,167,"Regelmäßig 1 Material extra",10,haze)
			if profession_tab=="fishing":
				btn(273,174,254,40,"Fangbuch  ·  %d Fische"%d.get("fish",0),"fish_book",true)
			if profession_tab=="mining":
				btn(273,174,254,40,"Kupfer %d · 2 → 10 Erz"%d.get("copper",0),"smelt",d.get("copper",0)>=2)
			var label:String="Werkbank · Kraft %d"%Routes.mining_power(d) if profession_tab=="mining" else "Werkbank"
			if profession_tab=="woodcutting":
				btn(273,174,254,40,"4 Harz + 1 Fisch → 3 Tränke","brew",d.get("resin",0)>=4 and d.get("fish",0)>0)
			btn(6,174,254,40,label,"tools",true)
		"tools": draw_tools()
		"attributes":
			var values=d.get("attributes",[0,0,0,0,0,0])
			var names=["Stärke","Geschick","Intelligenz","Vitalität","Weisheit","Glück"]
			var free=model.free_attributes(d)
			center(268,14,"%d frei   ·   Empfehlung: %s   ·   EP %d / %d"%[free,["Stärke & Vitalität","Geschick & Glück","Intelligenz & Weisheit","Weisheit & Vitalität"][d.job],d.xp,model.stats(d).need],12,gold)
			for i in 6:
				btn(4+177*(i%3),26+46*int(i/3),171,40,"%s   %d"%[names[i],values[i]],"stat_"+str(i),attribute_pick==i)
			var i=attribute_pick
			var preview:Dictionary=model.attribute_preview(d,i)
			var hint="Pro Stufe bis 100 gibt es einen Punkt. Die Wahl ist dauerhaft."
			if preview:
				var units=["Angriff","Abstand in ms","Technik in %","Max. LP","MP pro Sekunde","Kritisch in %"]
				var factor:float=[1,1000,100,1,1,100][i]
				var help=["Verstärkt deine Treffer.","Kürzerer Abstand bedeutet schnellere Angriffe.","Verstärkt deine Techniken.","Erhöht deine maximalen Lebenspunkte.","Füllt Mana schneller auf.","Erhöht die Chance auf kritische Treffer."]
				center(268,137,"%s    %.1f  →  %.1f"%[units[i],preview.before*factor,preview.after*factor],14,mint)
				hint="Maximum erreicht. Wähle einen anderen Wert." if preview.capped else help[i]+" Dauerhafte Wahl."
			else: center(268,137,"Wert antippen, Wirkung prüfen, dann bestätigen.",13,mint)
			center(268,160,hint,11,haze,518)
			btn(5,178,180,39,"Beutel","bag")
			if preview and free>0 and not preview.capped: btn(191,178,338,39,"+1 "+names[i]+" bestätigen","assign",true)
			elif free==0: center(360,202,"Vorschau · keine freien Punkte",12,haze)
		"fish_book":
			btn(5,0,258,37,"Köder · "+Fish.BAIT[d.get("bait",0)],"bait")
			btn(273,0,255,37,"Tiefe · "+Fish.DEPTH[d.get("depth",0)],"depth")
			center(268,56,"Art                         Anzahl              Längster           Schwerster",12,mint)
			for i in Fish.NAMES.size():
				var entry:Dictionary=d.get("catches",{}).get(i,{})
				var ry=69+i*15
				center(91,ry,Fish.NAMES[i] if entry else "???",13,gold if i==3 else paper)
				center(215,ry,str(entry.get("count",0)),13,paper)
				center(327,ry,"%d cm"%entry.get("cm",0),13,mint)
				center(448,ry,"%d g"%entry.get("grams",0),13,mint)
			if d.zone==Routes.RAIN:
				center(268,162,"Glasgrundel · Mondwurm in der Mitte   ·   Glocke bei Regen und Nebel",11,haze,526)
			else: center(268,162,"Schätze: %d   ·   Glanzfliege lockt Schätze. Mondwurm am Grund für Sternwale."%d.get("treasure",0),11,haze,526)
			btn(5,176,178,38,"Berufe","professions")
			if d.zone==Routes.RAIN: btn(189,176,339,38,"In der Grotte angeln","pond",true)
			elif d.zone==Routes.FORD: btn(189,176,339,38,"Am Fluss angeln","pond",true)
			elif d.zone==0: btn(189,176,339,38,"Zum Teich & angeln","pond",true)
			else: center(360,201,"Teich im Aprikosenhain",13,gold)
		"foundry":
			var need:=Routes.bronze_cost(d)
			center(268,24,"Bronzefassung   ·   Rang %d / 3"%d.get("bronze",0),17,gold)
			center(268,57,"Jeder Rang gibt deiner Figur dauerhaft +1 Abbaukraft.",13,paper)
			center(268,86,"Abbaukraft %d   ·   Kupfer %d   ·   Zinn %d"%[Routes.mining_power(d),d.get("copper",0),d.get("tin",0)],13,mint)
			if need>0:
				center(268,128,"Benötigt %d Morgenkupfer und %d Mondzinn aus dem Beutel."%[need*2,need],12,paper)
				btn(36,163,464,43,"Fassung gießen · +1 Abbaukraft","cast_bronze",d.get("tin",0)>=need and d.get("copper",0)>=2*need)
			else: center(268,156,"Die Fassung trägt drei Kerben. Die vierte war schon da.",13,gold)
		"bestiary":
			BeastTabs.draw(self,d.bestiary,bestiary_index,model.BESTIARY_IDS.size())
			var info: Dictionary = model.bestiary_entry(d,bestiary_index)
			var seen: bool = int(info.kills)>0
			if seen:
				A.mob(self,Vector2(83,153),bestiary_index,time,1,false)
				center(330,68,str(info.name),17,gold)
				center(330,94,"Siege: %d  ·  Forschung: %d/3"%[info.kills,info.research],13,mint)
				center(330,117,"Protokoll: %d   ·   Schaden +%d %%   ·   %s"%[info.observed_kills,2*info.research,zones[model.HABITATS[bestiary_index]]],11,haze)
				var drops: Dictionary = info.drops
				var chances: Dictionary = info.chances
				var names: Array[String] = ["Erz","Buch","Rune","Ausrüstung"]
				var keys: Array[String] = ["ore","books","runes","armor"]
				for i in 4:
					var ax: int = 166+89*i
					G.paint(self,["ore","book","rune","armor"][i],Vector2(ax+26,141))
					center(ax+26,168,names[i]+" "+str(drops.get(keys[i],0)),11,paper,84)
					center(ax+26,186,"%.1f %%"%(100.0*float(chances.get(keys[i],0.0))),10,mint)
				if chances.echoash>0:
					center(330,211,"Echoasche ×%d · %.1f %% · Rune prägen"%[drops.echoash,chances.echoash*100],11,gold,390)
				elif chances.salt>0:
					center(330,211,"Rosensalz ×%d · %.1f %% · Fisch einlegen"%[drops.salt,chances.salt*100],11,gold,390)
				elif chances.feather>0:
					center(330,211,"Sturmfedern ×%d · %.1f %% · Im Beutel binden"%[drops.feather,chances.feather*100],11,gold,390)
				elif chances.silk>0:
					center(330,211,"Schilfseide ×%d · %.1f %% · Bei Frau Rei weben"%[drops.silk,chances.silk*100],11,gold,390)
				else: center(330,211,"Gold fällt garantiert. Zähler umfasst neue und erfasste Offline-Siege.",10,haze,390)
			else:
				center(268,110,"Unbekannte Spur",17,gold)
				center(268,141,"Besiege dieses Wesen, um den Eintrag zu öffnen.",12,haze)
		"forge": smith()
		"mine":
			G.paint(self,"chest",Vector2(265,34),2)
			center(268,80,"%d Gold   ·   %d Erz   ·   %d Tränke"%[d.gold,d.ore,d.pots],14,gold)
			btn(12,101,250,42,"Trank  ·  5 Gold","buy")
			btn(273,101,250,42,"+1 Erz / Minute" if d.workshop else "Werkstatt  ·  60 Gold","workshop",d.workshop)
			center(268,184,"Zum Bergbau durch das Westtor gehen.",12,mint)
	move(0,0)

func draw_tools():
	var t:=Bench.active(d,profession_tab)
	var tier:int=t.get("tier",0)
	var plus:int=t.get("plus",0)
	var tint:Color=Bench.COLORS[tier]
	card(4,0,180,167,Color("28253f"),tint)
	draw_set_transform(offset+Vector2(70,102),0,Vector2(1.7,1.7))
	A.hero(self,Vector2.ZERO,d,profession_tab,fposmod(time*.58,1.0),1)
	draw_set_transform(offset)
	center(94,121,"%s +%d"%[Bench.NAMES[profession_tab],plus],14,tint)
	center(94,140,Bench.TIERS[tier],12,paper)
	center(94,157,"Tempo +%d %%   ·   Ertrag +%d"%[roundi(t.get("speed_bonus",0)*100),t.get("yield_bonus",0)],11,mint,172)
	center(360,17,"%d Holz    %d Erz    %d Gold    %d Runen"%[d.get("wood",0),d.ore,d.gold,d.runes],12,paper,332)
	if t.is_empty():
		center(360,53,"Das Reisewerkzeug bleibt als Ersatz.",12,haze)
		center(360,77,"Neues Werkzeug mit zufälligem Tempo",12,paper)
		center(360,95,"und einem freien Runensockel.",12,paper)
		btn(194,118,336,43,"Herstellen   ·   5 Holz + 4 Erz","bench_craft",true)
	else:
		var cost:=Bench.cost(d,t,model)
		if plus<9:
			btn(194,29,336,38,"Bruchrisiko bestätigen" if bench_confirm else "Auf +%d   ·   %d Gold + %d Erz   ·   %d %%"%[plus+1,cost.gold,cost.ore,roundi(cost.chance*100)],"bench_upgrade",true)
		else: center(360,54,"Maximalstufe +9",15,gold)
		var guard=d.get("tool_guard","")
		center(360,85,model.risk_text(plus,guard),12,red if plus in range(4,9) and guard!="anchor" else mint)
		btn(194,95,164,35,"Siegel %d · Bruch → −1"%d.get("ward",0),"bench_ward",guard=="ward")
		btn(364,95,166,35,"Anker %d · Stufe halten"%d.get("anchor",0),"bench_anchor",guard=="anchor")
		if t.get("socket",0)==0:
			center(360,154,"1 Rune dauerhaft einsetzen",12,haze)
			btn(194,174,164,40,"Wind · +10 % Tempo","bench_wind")
			btn(364,174,166,40,"Ernte · +1 Ertrag","bench_yield")
		else:
			center(360,172,"Sockel   ·   "+Bench.RUNES[t.socket],14,tint)
			center(360,199,"+10 % Tempo" if t.socket==1 else "+1 Ertrag je Runde",12,mint)
	btn(4,174,180,40,"Berufsbuch","professions")
