extends Node2D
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
const zones=["Aprikosenhain","Bambuspfad","Nebelsteg","Glockenschrein"]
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
	draw_set_transform(p,0,Vector2(k,k))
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
	center(w-pad-66,h-16,"0.1.1   /   ADMIN" if allow_lab else "0.1.1",11)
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
			btn(p.x-49,p.y-83,98,29,["Yuna · Auftrag","Bao · Schmied","Rin · Mine"][i],["quest","forge","mine"][i])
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
			card(p.x-54,y-23,108,20)
			center(p.x,y-9,m.spec.name,10,gold)
	A.hero(self,o+field.pos,d,field.state,field.anim,field.dir)
	field.draw_vfx(self,o)
	for fx in field.effects:
		var p=o+fx.pos
		center(p.x+1,p.y+1,fx.text,12,ink)
		center(p.x,p.y,fx.text,12,fx.color)
	var s=model.stats(d)
	card(pad,6,185,51)
	txt(pad+8,22,d.nick+"   ·   Lv "+str(d.level),12,gold)
	bar(pad+8,28,92,float(d.hp)/s.hp,red)
	bar(pad+8,36,92,d.mp/100.0,Color("53bce8"))
	bar(pad+8,44,92,float(d.xp)/s.need,mint)
	txt(pad+108,34,"%d LP"%d.hp,10)
	txt(pad+108,47,"%d EP"%d.xp,10,haze)
	var right=w-pad
	btn(right-71,6,71,35,"Menü","menu")
	btn(right-146,6,71,35,"Beutel","bag")
	if allow_lab: btn(right-222,6,72,35,"TEST" if lab else "Admin","admin",lab)
	btn(mid-95,6,158,35,zones[d.zone]+"  ›","map",true)
	if lab:
		card(mid-78,42,128,20)
		center(mid-14,56,"TESTKOPIE  ×"+str(speed),11,gold)
	var step=floori((w-2*pad)/7.0)
	var labels=["Karte","Auftrag","Auto "+("AN" if d.auto else "AUS"),"Trank "+str(d.pots),"Sprung","Block",("%.1f s"%field.cooldown if field.cooldown>0 else skills[d.job])]
	if d.zone==0: labels=["Karte","Auftrag","Schmied","Mine","Sprung","Beutel","Zum Pfad  ›"]
	for i in 7:
		var cmd=["map","quest","auto","heal","jump","block","skill"][i] if d.zone!=0 else ["map","quest","forge","mine","jump","bag","go1"][i]
		btn(pad+i*step,h-49,step-4,40,labels[i],cmd,i==6 or (i==2 and d.auto and d.zone>0))
func dialog():
	shade()
	var x=mid-280
	var y=int(h/2)-144
	card(x,y,560,288,ink,Color("b78d5a"))
	var headers={"admin":"ADMIN    /    Testkopie","bag":"Beutel & Ausrüstung","quest":"Yuna   /   Die Frühstücksglocke","map":"Morgenlande   /   Reise","mine":"Rin   /   Werkstatt","forge":"Bao   /   Schmiede","menu":"Reisemenü","settings":"Einstellungen","report":"Während du weg warst","automation":"Automatisierung"}
	txt(x+16,y+29,headers[panel],17,gold)
	btn(x+467,y+7,83,32,"Zurück","close")
	move(x+12,y+48)
	match panel:
		"admin": admin.draw(self)
		"settings":
			btn(14,9,248,43,"Ton   "+("Aus" if muted else "Ein"),"mute",not muted)
			btn(274,9,248,43,"Bildrate   "+("30" if eco else "60")+" FPS","eco",eco)
			center(268,102,"Auf den Weg tippen, um zu laufen. Gegner antippen, um anzugreifen.")
			center(268,128,"Bei roter Bodenmarkierung springen oder blocken.",12,mint)
			center(268,161,"Auto in einem Kampfgebiet aktivieren, um offline weiterzukämpfen.",12,haze)
			center(268,202,"ONEBOUND     /     Marcel Ubrig     /     0.1.1",11,gold)
		"report":
			var chunks=report.split(" · ")
			for i in chunks.size():
				center(268,22+i*23,chunks[i],14,mint if i==0 else paper,522)
			btn(127,180,282,37,"Weiter","close",true)
		"menu":
			for i in 6:
				btn(5+i%2*267,6+int(i/2)*56,258,47,["Beutel","Reisekarte","Automatisierung","Einstellungen","Testkopie verlassen" if lab else "Speichern","Zur Auswahl"][i],["bag","map","automation","settings","leave_lab" if lab else "save","slots"][i])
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
			for i in 4:
				btn(3+134*i,25,127,71,str(i+1)+"  "+zones[i],"go"+str(i),i==d.zone)
			center(268,135,"Reise zu einem Nachbargebiet oder zurück zu einem besuchten Ort.")
			center(268,168,"Normale Gegner geben EP bis Lv 12   /   18   /   25. Kō bis 99.",13,mint)
			if d.boss and d.zone==3: btn(128,183,280,36,"Kō erneut herausfordern","again",true)
			else: center(268,202,"Tippe auf Gegner, um dich zu nähern. Auto kämpft selbstständig.",11,haze)
		"quest":
			center(268,25,["„Die Glocke hat verschlafen. Scheuch fünf Schlafmützen auf.“","„Bao braucht Erz. Bring ihm deine Waffe und schmiede sie auf +1.“","„Kō bewacht die Glocke. Frag ihn höflich. Mit Nachdruck.“","„Danke! Jetzt ist endlich gestern.“"][d.quest],13,paper,526)
			center(268,74,["Besiege 5 Gegner   ·   %d / 5"%mini(5,d.kills),"Verbessere deine Waffe   ·   +%d"%d.plus,"Besiege Kō   ·   "+("Erledigt" if d.boss else "Glockenschrein"),"Morgenlande   ·   3 Aufträge abgeschlossen"][d.quest],16,mint)
			if d.quest<3: btn(100,104,336,38,"Belohnung abholen   ·   %d Gold"%((d.quest+1)*40),"claim",true)
			center(268,185,"Notiz 01   /   Die kleine Glocke schlug, bevor ich sie berührte." if d.get("bell",false) else "Yuna zählt jeden Morgen die Glockenschläge.",12,haze)
		"bag":
			var s=model.stats(d)
			center(268,15,"%s  +%d    ·    ANG %d    DEF %d    ·    Meisterschaft %d    ·    Bonus +%d"%[jobs[d.job],d.plus,s.atk,s.defense,d.mastery,d.affix],13,mint)
			for item in 5:
				preload("res://src/icons.gd").paint(self,4+item*107,29,item)
				var amount=[d.gold,d.ore,d.pots,d.books,d.runes][item]
				center(61+item*107,42,str(amount)+" "+["Gold","Erz","Tränke","Bücher","Runen"][item],11,paper,80)
			for i in 3:
				btn(3+i*178,58,173,38,["Reisegewand","Jadepanzer","Sonnenwacht"][i]+("  ·  fehlt" if not (d.armors & (1<<i)) else ""),"armor"+str(i),i==d.armor)
			btn(3,105,260,40,"Technik %d   ·   %d Punkte"%[d.skill,d.points],"train")
			btn(270,105,260,40,"Rune einsetzen   ·   %d / 3"%d.rune,"socket")
			btn(3,154,260,39,"Buch lesen   +1 Punkt","read")
			btn(270,154,260,39,"Zur Schmiede","forge")
			center(268,214,"EP   %d / %d    ·    Kritisch %d %%    ·    Reichweite %d"%[d.xp,s.need,roundi(s.crit*100),s.reach],11,haze)
		"forge":
			var cost=model.forge_cost(d)
			center(268,21,"%s   +%d   ·   ANG %d"%[jobs[d.job],d.plus,model.stats(d).atk],17,mint)
			center(268,56,"Vorrat   %d Gold   ·   %d Erz   ·   Pechschutz %d / 3"%[d.gold,d.ore,d.pity])
			center(268,90,"Maximum erreicht" if d.plus==9 else "Kosten  %d Gold  +  %d Erz     /     Erfolg  %d %%"%[cost.gold,cost.ore,roundi(cost.chance*100)],14,gold)
			btn(62,117,412,42,"Verbessern","upgrade",true)
			center(268,197,"Keine Abstufung. Nach drei Fehlschlägen gelingt der nächste Versuch.",12,haze)
		"mine":
			center(268,23,"„Gold wächst nicht auf Bäumen. Hab’s versucht.“",14)
			center(268,58,"Bergbau %d   ·   %d Erz    /    %d Gold    /    %d Tränke"%[d.mining,d.ore,d.gold,d.pots],13,mint)
			btn(5,84,255,42,"Erz abbauen","dig",true)
			btn(269,84,255,42,"Heiltrank   ·   5 Gold","buy")
			btn(5,138,519,38,"Werkstatt   ·   "+("alle 60 s ein Erz" if d.workshop else "freischalten für 60 Gold"),"workshop")
			center(268,205,"Die Werkstatt arbeitet während deiner aktiven Spielzeit.",11,haze)
	move(0,0)
