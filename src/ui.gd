extends Node2D
const Routes=preload("res://src/routes.gd")
var build_name: String = str(ProjectSettings.get_setting("application/config/version","dev"))
const Fish = preload("res://src/fishing.gd")
const WOOD_NODES: Array[int] = [322,738,956]
const CHOP_DISTANCE:=33
const Bench=preload("res://src/workbench.gd")
const Orchard=preload("res://src/orchard.gd")
var gathering = preload("res://src/professions.gd").new()
var attribute_pick: int = -1
var profession_tab: String = "mining"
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
func world():
	var o=Vector2(-cam,h-78)
	if d.zone==0:
		for i in 3:
			var p=o+Vector2([196,510,840][i],0)
			var npc={"job":[3,0,2][i],"female":i!=1,"npc":true,"hair":i+1,"skin":i,"color":2-i,"eyes":0,"face":i}
			A.hero(self,p,npc,"idle",time+i,-1)
			icon(p.x-18,p.y-92,["quest","forge","chest"][i],["quest","forge","mine"][i],false,"",36)
			buttons.append([Rect2(p.x-21,p.y-53,42,55),["quest","forge","mine"][i]])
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
	if d.zone==0:
		var pool=o+Vector2(450,3)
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
		for i in WOOD_NODES.size():
			var p=o+Vector2(WOOD_NODES[i],0)
			if p.x < -36 or p.x > w+36: continue
			var working:bool=gathering.job=="woodcutting" and gathering.node_id==str(i)
			Orchard.draw_tree(self,p,i,time,gathering.elapsed/gathering.duration if working else -1.0)
			if not working:
				icon(p.x-16,p.y-102,"wood","wood_node"+str(i),false,"",32)
				buttons.append([Rect2(p.x-30,p.y-72,60,74),"wood_node"+str(i)])
	var pv: Dictionary = gathering.view(d)
	if pv.active:
		A.hero(self,o+field.pos,d,pv.job,float(pv.progress),field.dir)
	else:
		A.hero(self,o+field.pos,d,field.state,field.anim,field.dir)
	field.draw_vfx(self,o)
	for drop: Dictionary in field.drops:
		var loot_at: Vector2 = o+drop.pos
		if loot_at.x<0 or loot_at.x>w: continue
		var strength: int = clampi(int(drop.rarity),0,3)
		var beam: Color = [paper,mint,Color("79baff"),Color("e991fc")][strength]
		draw_line(loot_at-Vector2(0,8+strength*6),loot_at+Vector2(0,3),Color(beam,.72),1.0+strength)
		G.paint(self,str({"gold":"gold","ore":"ore","books":"book","runes":"rune","armor":"armor"}.get(drop.item,"bag")),loot_at)
		if int(drop.amount)>1:
			center(loot_at.x,loot_at.y+17,str(drop.amount),9,beam)
	for fx in field.effects:
		var p=o+fx.pos
		center(p.x+1,p.y+1,fx.text,12,ink)
		center(p.x,p.y,fx.text,12,fx.color)
	hud(o)
const G=preload("res://src/glyph.gd")

var selection=-1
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
	elif d.zone==4:
		icon(pad+52,h-53,"mine","dig",true,"",46)
		icon(pad+104,h-112,"wood","professions",false,"",40)
		G.paint(self,"rune",Vector2(pad+129,h-30))
		txt(pad+145,h-26,str(d.crystals)+" / 3" if d.weapons==1 else str(d.crystals),13,mint)
		for i in 3:
			var p=o+Vector2(Routes.VEINS[i],-57)
			G.paint(self,"mine",p+Vector2(0,round(sin(time*3+i)*2)))
			if not (d.seams & (1<<i)): center(p.x+15,p.y,"+",15,gold)
			buttons.append([Rect2(p.x-27,p.y-21,54,88),"vein"+str(i)])
	else:
		icon(pad+52,h-53,"auto","auto",d.auto,"",46,"Auto")
		icon(right-202,h-53,"heal","heal",false,str(d.pots),46)
		icon(right-98,h-53,"block","block",false,"",46)
		icon(right-46,h-53,"skill"+str(d.job),"skill",field.cooldown<=0 and d.mp>=20,("%.1f"%field.cooldown if field.cooldown>0 else ""),46)
	icon(right-(150 if d.zone in [1,2,3] else 46),h-53,"jump","jump",false,"",46)
	if gathering.job!="" and panel=="":
		draw_gather_timing(o+field.pos)
	else:
		var posx=mid if d.zone in [0,4] else mid-42
		G.paint(self,"gold",Vector2(posx-62,h-29))
		txt(posx-48,h-25,str(d.gold),12,gold)
		G.paint(self,"ore",Vector2(posx+20,h-29))
		txt(posx+34,h-25,str(d.ore),12,paper)

func gather_timing_hit(feet:Vector2) -> Rect2:
	var x:=clampf(roundf(feet.x)-64,pad,maxf(pad,w-pad-128))
	return Rect2(x,roundf(feet.y)-102,128,48)

func thumb_hit() -> Rect2:
	return Rect2(w-pad-178,h-55,124,48)

func draw_gather_timing(feet:Vector2):
	var pv:Dictionary=gathering.view(d)
	if not pv.active: return
	var hit:=gather_timing_hit(feet)
	var thumb:=thumb_hit()
	var lit:bool=pv.timing_open
	var done:bool=pv.timing_used
	var early:bool=pv.early
	var late:bool=pv.progress>pv.window_until
	var accent:Color=mint if done else (gold if lit else haze)
	var label: String="Bei Gold tippen"
	if late: label="Nächste Runde"
	elif early: label="Zu früh"
	if lit: label="HIER TIPPEN"
	if done: label="Treffer!  +1"
	var x:=int(hit.position.x)
	var y:=int(hit.position.y)
	var cx:=int(hit.get_center().x)
	var span:=108
	var start:=x+10
	var left:=start+roundi(span*pv.window_from)
	var right:=start+roundi(span*pv.window_until)
	var cursor:=start+roundi(span*pv.progress)
	if lit:
		var halo:=2+roundi(sin(time*16))
		draw_rect(hit.grow(halo),Color(gold,.32))
	card(x,y,128,48,Color("154642") if done else (Color("55331e") if lit else ink),accent)
	center(cx,y+17,label,12,accent,119)
	box(start-2,y+24,span+4,14,Color("100e22"))
	box(start,y+26,span,10,slate)
	box(start,y+26,cursor-start,10,Color("488492"))
	box(left,y+26,right-left,10,mint if done else gold)
	for j in range(left+3,right-2,6): box(j,y+26,2,3,Color("855338"))
	box(cursor-3,y+22,7,18,ink)
	box(cursor-1,y+22,3,18,paper)
	box(cursor-4,y+21,9,3,paper)
	box(cx-4,y+48,8,2,accent)
	box(cx-2,y+50,4,2,accent)
	buttons.append([hit,"gather_beat"])
	# Second target stays fixed under the thumb, even as the camera moves.
	var tx:=int(thumb.position.x)
	var ty:=int(thumb.position.y)
	card(tx,ty,124,48,mint if done else (gold if lit else slate),paper if lit else accent)
	var fg:Color=ink if lit or done else paper
	center(tx+62,ty+20,"+1 SICHER" if done else ("TIPPEN!" if lit else "BONUS"),15,fg)
	center(tx+62,ty+36,"Treffer" if done else ("Jetzt" if lit else ("Zu spät" if late else ("Zu früh" if early else "Bei Gold tippen"))),11,fg)
	buttons.append([thumb,"gather_beat"])
	btn(mid-46,h-52,92,42,"Beenden","gather_stop")

func inventory():
	var s=model.stats(d)
	card(3,0,204,217,Color("28253f"))
	center(105,20,jobs[d.job]+"   ·   "+str(d.level),13,gold)
	portrait(Vector2(98,135),d,1.9)
	for i in 4:
		icon(11+146*(i%2),33+53*int(i/2),["helm","cape","armor","weapon"][i],"pick"+str([6,7,d.armor+3,d.weapon][i]),[d.helm,d.cape,true,true][i],["","",str(d.armor+1),"+"+str(d.plus)][i])
	center(105,161,Routes.ARMS[d.job][d.weapon]+"  +"+str(d.plus),12,mint)
	center(105,183,"ANG %d     DEF %d     LP %d"%[s.atk,s.defense,s.hp],11)
	btn(9,188,192,32,"Attribute   ·   %d frei"%model.free_attributes(d),"attributes",model.free_attributes(d)>0)
	var names=Routes.ARMS[d.job]+["Reisegewand","Jadepanzer","Sonnenwacht","Helm","Umhang","Rune","Buch","Trank","Technik"]
	for i in 12:
		var x=216+i%6*53
		var y=2+int(i/6)*53
		var key=["weapon","weapon","weapon","armor","armor","armor","helm","cape","rune","book","heal","skill"+str(d.job)][i]
		var have=(d.weapons&(1<<i)) if i<3 else ((d.armors&(1<<(i-3))) if i<6 else 1)
		var badge=["I","II","III","I","II","III","" if not d.helm else "AN","" if not d.cape else "AN",str(d.runes),str(d.books),str(d.pots),str(d.points)][i]
		icon(x,y,key,"pick"+str(i),selection==i,badge,47)
		if i<6:
			box(x+6,y+5,35,3,[haze,mint,gold][i%3])
			if not have: box(x+2,y+2,43,43,Color("08081bb6"))
	card(216,112,312,51,Color("24223c"))
	if selection>=0:
		var note=["ANG +0","ANG +3","ANG +6","DEF +0","DEF +3","DEF +6","Optik","Optik","Sockel %d/3"%d.rune,"+1 Punkt","+45 % LP","Rang %d/10"%d.skill][selection]
		center(372,132,names[selection],14,gold)
		center(372,151,note,11,mint)
	else:
		center(372,133,"Gegenstand antippen",13,gold)
		center(372,151,"%d Gold   ·   %d Erz   ·   %d Splitter"%[d.gold,d.ore,d.crystals],11)
	btn(216,174,113,38,"Schmiede","forge")
	var label="Wählen"
	if selection>=0:
		label="Anlegen" if selection<6 else ["Abnehmen" if d.helm else "Anlegen","Ablegen" if d.cape else "Anlegen","Einsetzen","Lesen","Trinken","Trainieren"][selection-6]
		if selection in [d.weapon,d.armor+3]: label="Angelegt"
	btn(336,174,192,38,label,"use",selection>=0)
func smith():
	var cost=model.forge_cost(d)
	card(0,0,185,216,slate)
	portrait(Vector2(86,128),d,2.15)
	center(92,151,Routes.ARMS[d.job][d.weapon]+" +"+str(d.plus),13,gold)
	for i in 9: box(16+i*17,164,14,5,mint if i<d.plus else ink)
	center(92,190,"Bruchrisiko %d %%"%model.B.BREAK_RISK[mini(8,d.plus)] if d.plus<9 else "Maximalstufe",12,red if d.plus>=4 and d.plus<9 else mint)
	center(92,207,"Ab +4 auch Abstufung",10,haze)
	var guard=d.get("guard","")
	btn(199,186,162,34,"Siegel %d · Bruch → −1"%d.get("ward",0),"ward",guard=="ward")
	btn(366,186,162,34,"Anker %d · Stufe halten"%d.get("anchor",0),"anchor",guard=="anchor")
	for i in 3:
		G.paint(self,["gold","ore","rune"][i],Vector2(214+109*i,13))
		txt(230+109*i,17,str([d.gold,d.ore,d.crystals][i]),12,paper)
	center(363,51,"Maximum" if d.plus==9 else "%d Gold   +   %d Erz    ·    %d %%"%[cost.gold,cost.ore,roundi(cost.chance*100)],13,gold)
	btn(199,64,329,41,"Verbessern   +%d"%mini(9,d.plus+1),"upgrade",d.plus<9)
	for i in [1,2]:
		var x=199+167*(i-1)
		var own=d.weapons&(1<<i)
		center(x+81,135,"Im Beutel" if own else ("Kō besiegen" if i==2 and not d.boss else "%d Erz + %d Splitter"%[3*i,3*i]),11,haze)
		btn(x,144,162,36,Routes.ARMS[d.job][i],"make"+str(i),not own and (i==1 or d.boss))
func dialog():
	shade()
	var x=mid-280
	var y=int(h/2)-144
	card(x,y,560,288,ink,Color("b78d5a"))
	var headers={"tools":"Werkbank   /   "+Bench.NAMES[profession_tab],"attributes":"Attribute   /   "+jobs[d.get("job",0)],"fish_book":"Aprikosenteich   /   Fangbuch","admin":"ADMIN    /    Testkopie","bag":"Beutel & Ausrüstung","quest":"Yuna   /   Die Frühstücksglocke","map":"Morgenlande   /   Reise","mine":"Rin   /   Werkstatt","forge":"Bao   /   Schmiede","menu":"Reisemenü","settings":"Einstellungen","report":"Während du weg warst","automation":"Automatisierung","professions":"Berufe & Werkzeuge","bestiary":"Bestiarium der Morgenlande"}
	txt(x+16,y+29,headers[panel],17,gold)
	icon(x+515,y+5,"close","close",false,"",36)
	move(x+12,y+48)
	match panel:
		"admin": admin.draw(self)
		"settings":
			btn(14,9,248,43,"Ton   "+("Aus" if muted else "Ein"),"mute",not muted)
			btn(274,9,248,43,"Bildrate   "+("30" if eco else "60")+" FPS","eco",eco)
			center(268,102,"Auf den Weg tippen, um zu laufen. Gegner antippen, um anzugreifen.")
			center(268,128,"Bei roter Bodenmarkierung springen oder blocken.",12,mint)
			center(268,161,"Auto in einem Kampfgebiet aktivieren, um offline weiterzukämpfen.",12,haze)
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
			btn(273,6,258,43,"Spezialangriff   "+("an" if d.auto_skill else "aus"),"auto_skill",d.auto_skill)
			btn(4,57,258,43,"Heiltrank unter %d %%"%d.threshold,"threshold")
			btn(273,57,258,43,"Boss meiden","avoid_boss",d.avoid_boss)
			btn(4,109,527,43,"Zielwahl   ·   "+["Nächster Gegner","Wenig Leben","Boss zuerst"][d.priority],"priority")
			center(268,180,"Offline bis zu 72 h bei 85 % Effizienz. Keine Bosskämpfe.",12,mint)
			center(268,202,"Beute wird automatisch eingesammelt.",12,haze)
		"map":
			box(40,70,451,3,slate)
			for i in 5:
				var z=Routes.ORDER[i]
				icon(27+i*106,45,["mine","chest","skill1","rune","star"][i],"go"+str(z),d.zone==z,"",54)
				center(54+i*106,121,zones[z],12,mint if z==d.zone else paper,104)
			if d.boss and d.zone==3: btn(128,164,280,42,"Kō erneut herausfordern","again",true)
			else: center(268,173,"Entdeckte Orte und Nachbargebiete sind direkt erreichbar.",12,haze)
		"quest":
			center(268,25,["„Die Glocke hat verschlafen. Scheuch fünf Schlafmützen auf.“","„Bao braucht Erz. Bring ihm deine Waffe und schmiede sie auf +1.“","„Kō bewacht die Glocke. Frag ihn höflich. Mit Nachdruck.“","„Danke! Jetzt ist endlich gestern.“"][d.quest],13,paper,526)
			center(268,74,["Besiege 5 Gegner   ·   %d / 5"%mini(5,d.kills),"Verbessere deine Waffe   ·   +%d"%d.plus,"Besiege Kō   ·   "+("Erledigt" if d.boss else "Glockenschrein"),"Morgenlande   ·   3 Aufträge abgeschlossen"][d.quest],16,mint)
			if d.quest<3: btn(100,104,336,38,"Belohnung abholen   ·   %d Gold"%((d.quest+1)*40),"claim",true)
			center(268,185,"Notiz 01   /   Die kleine Glocke schlug, bevor ich sie berührte." if d.get("bell",false) else "Yuna zählt jeden Morgen die Glockenschläge.",12,haze)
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
			btn(6,174,254 if profession_tab=="fishing" else 521,40,"Werkbank","tools",true)
		"tools": draw_tools()
		"attributes":
			var values=d.get("attributes",[0,0,0,0,0,0])
			var names=["Stärke","Geschick","Intelligenz","Vitalität","Weisheit","Glück"]
			var free=model.free_attributes(d)
			center(268,14,"%d frei   ·   Empfehlung: %s   ·   EP %d / %d"%[free,["Stärke & Vitalität","Geschick & Glück","Intelligenz & Weisheit","Weisheit & Vitalität"][d.job],d.xp,model.stats(d).need],12,gold)
			for i in 6:
				btn(4+177*(i%3),26+46*int(i/3),171,40,"%s   %d"%[names[i],values[i]],"stat_"+str(i),attribute_pick==i)
			var s=model.stats(d)
			var vals=[s.atk,1000*s.delay,s.spell*100,s.hp,s.mana,s.crit*100]
			var units=["Angriff","Angriffsabstand in ms","Technik in %","Max. LP","MP pro Sekunde","Kritisch in %"]
			var i=attribute_pick
			if i>=0:
				var copy=d.duplicate(true)
				model.assign(copy,i)
				var after=model.stats(copy)
				var changes=[after.atk,1000*after.delay,after.spell*100,after.hp,after.mana,after.crit*100]
				center(268,139,"%s    %.1f  →  %.1f"%[units[i],vals[i],changes[i]],14,mint)
			else: center(268,139,"Wert wählen, Vorschau prüfen und dann bestätigen.",13,mint)
			center(268,163,"Ein Punkt pro Stufe. Die Verteilung ist dauerhaft.",11,haze)
			btn(5,178,180,39,"Beutel","bag")
			if i>=0 and free>0: btn(191,178,338,39,"+1 "+names[i]+" bestätigen","assign",true)
		"fish_book":
			btn(5,0,258,37,"Köder · "+Fish.BAIT[d.get("bait",0)],"bait")
			btn(273,0,255,37,"Tiefe · "+Fish.DEPTH[d.get("depth",0)],"depth")
			center(268,56,"Art                         Anzahl              Längster           Schwerster",12,mint)
			for i in 4:
				var entry:Dictionary=d.get("catches",{}).get(i,{})
				var ry=77+i*21
				center(91,ry,Fish.NAMES[i] if entry else "???",13,gold if i==3 else paper)
				center(215,ry,str(entry.get("count",0)),13,paper)
				center(327,ry,"%d cm"%entry.get("cm",0),13,mint)
				center(448,ry,"%d g"%entry.get("grams",0),13,mint)
			center(268,162,"Schätze: %d   ·   Glanzfliege lockt Schätze. Mondwurm am Grund für Sternwale."%d.get("treasure",0),11,haze,526)
			btn(5,176,178,38,"Berufe","professions")
			if d.zone==0: btn(189,176,339,38,"Zum Teich & angeln","pond",true)
			else: center(360,201,"Teich im Aprikosenhain",13,gold)
		"bestiary":
			for i in 7:
				var entry: Dictionary = model.bestiary_entry(d,i)
				var ix: int = 7+75*i
				btn(ix,2,70,42,"?" if int(entry.kills)==0 else str(i+1),"beast:"+str(i),i==bestiary_index)
			var info: Dictionary = model.bestiary_entry(d,bestiary_index)
			var seen: bool = int(info.kills)>0
			if seen:
				A.mob(self,Vector2(83,153)+offset,bestiary_index,time,1,false)
				center(330,68,str(info.name),17,gold)
				center(330,94,"Siege: %d  ·  Forschung: %d/3"%[info.kills,info.research],13,mint)
				center(330,117,"Protokoll: %d   ·   Schaden +%d %%   ·   %s"%[info.observed_kills,2*info.research,zones[mini(3,1+int(bestiary_index/2))]],11,haze)
				var drops: Dictionary = info.drops
				var chances: Dictionary = info.chances
				var names: Array[String] = ["Erz","Buch","Rune","Rüstung"]
				var keys: Array[String] = ["ore","books","runes","armor"]
				for i in 4:
					var ax: int = 166+89*i
					G.paint(self,["ore","book","rune","armor"][i],offset+Vector2(ax+26,141))
					center(ax+26,168,names[i]+" "+str(drops.get(keys[i],0)),11,paper,84)
					center(ax+26,186,"%.1f %%"%(100.0*float(chances.get(keys[i],0.0))),10,mint)
				center(330,211,"Gold fällt garantiert. Zähler umfasst neue und erfasste Offline-Siege.",10,haze,390)
			else:
				center(268,110,"Unbekannte Spur",17,gold)
				center(268,141,"Besiege dieses Wesen, um den Eintrag zu öffnen.",12,haze)
		"bag": inventory()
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
			btn(194,29,336,38,"Auf +%d   ·   %d Gold + %d Erz   ·   %d %%"%[plus+1,cost.gold,cost.ore,roundi(cost.chance*100)],"bench_upgrade",true)
		else: center(360,54,"Maximalstufe +9",15,gold)
		center(360,85,"Abstieg 20 %%  ·  Bruch %d %% inkl. Rune"%model.B.BREAK_RISK[plus] if plus in range(4,9) else "Kein Bruchrisiko",12,red if plus in range(4,9) else mint)
		var guard=d.get("tool_guard","")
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
