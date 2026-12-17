extends Node2D
const Routes=preload("res://src/routes.gd")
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
	center(w-pad-66,h-16,"0.1.2   /   ADMIN" if allow_lab else "0.1.2",11)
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
			var p=o+Vector2([210,510,840][i],0)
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
	A.hero(self,o+field.pos,d,field.state,field.anim,field.dir)
	field.draw_vfx(self,o)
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
	elif d.zone==4:
		icon(pad+52,h-53,"mine","dig",true,"",46)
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
	var posx=mid if d.zone in [0,4] else mid-42
	G.paint(self,"gold",Vector2(posx-62,h-29))
	txt(posx-48,h-25,str(d.gold),12,gold)
	G.paint(self,"ore",Vector2(posx+20,h-29))
	txt(posx+34,h-25,str(d.ore),12,paper)
func inventory():
	var s=model.stats(d)
	card(3,0,204,217,Color("28253f"))
	center(105,20,jobs[d.job]+"   ·   "+str(d.level),13,gold)
	portrait(Vector2(98,135),d,1.9)
	for i in 4:
		icon(11+146*(i%2),33+53*int(i/2),["helm","cape","armor","weapon"][i],"pick"+str([6,7,d.armor+3,d.weapon][i]),[d.helm,d.cape,true,true][i],["","",str(d.armor+1),"+"+str(d.plus)][i])
	center(105,161,Routes.ARMS[d.job][d.weapon]+"  +"+str(d.plus),12,mint)
	center(105,183,"ANG %d     DEF %d     LP %d"%[s.atk,s.defense,s.hp],11)
	center(105,202,"EP  %d / %d    ·    MP %d"%[d.xp,s.need,d.mp],10,haze)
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
	center(92,194,"Schutz  %d / 3"%mini(d.pity,3),12)
	for i in 3:
		G.paint(self,["gold","ore","rune"][i],Vector2(214+109*i,13))
		txt(230+109*i,17,str([d.gold,d.ore,d.crystals][i]),12,paper)
	center(363,51,"Maximum" if d.plus==9 else "%d Gold   +   %d Erz    ·    %d %%"%[cost.gold,cost.ore,roundi(cost.chance*100)],13,gold)
	btn(199,64,329,41,"Verbessern   +%d"%mini(9,d.plus+1),"upgrade",d.plus<9)
	for i in [1,2]:
		var x=199+167*(i-1)
		var own=d.weapons&(1<<i)
		center(x+81,135,"Im Beutel" if own else ("Kō besiegen" if i==2 and not d.boss else "%d Erz + %d Splitter"%[3*i,3*i]),11,haze)
		btn(x,148,162,39,Routes.ARMS[d.job][i],"make"+str(i),not own and (i==1 or d.boss))
	center(363,209,"Sternsplitter findest du in der Mine.",11,mint)
func dialog():
	shade()
	var x=mid-280
	var y=int(h/2)-144
	card(x,y,560,288,ink,Color("b78d5a"))
	var headers={"admin":"ADMIN    /    Testkopie","bag":"Beutel & Ausrüstung","quest":"Yuna   /   Die Frühstücksglocke","map":"Morgenlande   /   Reise","mine":"Rin   /   Werkstatt","forge":"Bao   /   Schmiede","menu":"Reisemenü","settings":"Einstellungen","report":"Während du weg warst","automation":"Automatisierung"}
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
			center(268,202,"ONEBOUND     /     Marcel Ubrig     /     0.1.2",11,gold)
		"report":
			var chunks=report.split(" · ")
			for i in chunks.size():
				center(268,22+i*23,chunks[i],14,mint if i==0 else paper,522)
			btn(127,180,282,37,"Weiter","close",true)
		"menu":
			for i in 6:
				btn(5+i%2*267,6+int(i/2)*56,258,47,["Beutel","Reisekarte","Automatisierung","Einstellungen","Testkopie verlassen" if lab else "Speichern","Zur Auswahl"][i],["bag","map","automation","settings","leave_lab" if lab else "save","slots"][i])
				G.paint(self,["bag","map","auto","settings","save","slots"][i],Vector2(31+i%2*267,29+int(i/2)*56))
			center(268,200,"Siege %d   ·   Spielzeit %s   ·   Reise %d"%[d.kills,duration(d.played),slot],12,haze)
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
		"bag": inventory()
		"forge": smith()
		"mine":
			G.paint(self,"chest",Vector2(265,34),2)
			center(268,80,"%d Gold   ·   %d Erz   ·   %d Tränke"%[d.gold,d.ore,d.pots],14,gold)
			btn(12,101,250,42,"Trank  ·  5 Gold","buy")
			btn(273,101,250,42,"+1 Erz / Minute" if d.workshop else "Werkstatt  ·  60 Gold","workshop",d.workshop)
			center(268,184,"Zum Bergbau durch das Westtor gehen.",12,mint)
	move(0,0)
