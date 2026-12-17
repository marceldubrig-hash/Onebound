extends RefCounted
const T=preload("res://src/techniques.gd")
var selected:=0

func open(d:Dictionary):
	T.setup(d)
	selected=d.bar[0]

func handle(u,key:String):
	var d:Dictionary=u.d
	if key.begins_with("pick"):
		selected=int(key.substr(4))
		return
	if key.begins_with("place"):
		var slot:=int(key.right(1))
		var old:int=d.bar.find(selected)
		if old>=0: d.bar[old]=d.bar[slot]
		d.bar[slot]=selected
		d.erase("next_skill")
		u.field.stop()
	elif key=="rule": d.rules[selected]=(d.rules[selected]+1)%T.RULES.size()
	elif key=="study":
		if d.books<1 or d.skill>=10: return
		d.books-=1
		d.points+=1
	elif key=="learn":
		if d.points<1 or d.skill>=10: return
		d.points-=1
		d.skill+=1
	else: return
	u.persist()

func draw(u):
	var d:Dictionary=u.d
	var j:int=d.job
	var tint:Color=T.COLORS[j]
	var i:=selected
	u.center(132,12,u.jobs[j]+"  ·  Fähigkeit auswählen",12,u.gold)
	for n in 12:
		var x:=4+(n%4)*65
		var y:=21+int(n/4)*43
		var slot:int=d.bar.find(n)
		u.btn(x,y,60,39,"","tech:pick"+str(n),n==i)
		T.glyph(u,Vector2(x+30,y+19),n,tint if n!=11 else u.gold)
		if slot>=0: u.txt(x+4,y+13,slot+1,10,u.mint)
		if d.rules[n]==0: u.box(x+51,y+31,5,4,u.red)
	u.center(132,166,"Dann Platz wählen · zum Tauschen antippen",11,u.haze,258)
	for n in 6:
		var x:=3+n*44
		u.btn(x,175,40,44,"","tech:place"+str(n),d.bar[n]==i)
		T.glyph(u,Vector2(x+20,191),d.bar[n],u.gold if d.bar[n]==11 else tint)
		u.center(x+20,214,str(n+1),10,u.paper)
	u.card(274,1,258,117,Color("24223c"),tint)
	u.center(403,19,T.TITLES[j][i]+("  ·  Ultimate" if i==11 else ""),15,tint,248)
	u.center(403,37,"%d MP   ·   %d s   ·   %d %% ANG"%[T.MP[i],T.CD[i],roundi(T.power(d,i,false)*100)],12,u.paper)
	var desc:String=T.CLASS[j] if i==0 else T.HINT[i]
	if i in [3,9]: desc+=" · %d %%"%T.heal(j,i)
	if i in [1,7]: desc+=" · %.1f s"%T.shield(j,i)
	if i==11: desc=["Fläche · 1 s Schutz","Großer Pfeilregen","Fläche · bremst","Fläche · 13 % Heilung"][j]
	u.center(403,54,desc,11,u.haze,245)
	var rank:=T.rank(d,i)
	var progress:=str(T.uses(d,i))
	if rank<4: progress+=" / "+str(T.RANKS[rank+1])
	u.center(403,70,T.LABELS[rank]+" · "+progress,11,u.gold)
	u.btn(280,77,246,35,"Auto · "+T.RULES[d.rules[i]]+"  ›","tech:rule",d.rules[i]>0)
	u.center(403,134,("Aktiv · " if T.passive(d) else "Ab Rang 1 · ")+T.PASSIVES[j],11,u.mint if T.passive(d) else u.haze,255)
	u.center(403,153,"Technik %d/10  ·  %d Punkte  ·  %d Bücher"%[d.skill,d.points,d.books],11,u.paper,254)
	u.btn(275,161,124,36,"Buch lesen","tech:study",d.books>0 and d.skill<10)
	u.btn(405,161,126,36,"Rang +1 · 1 P.","tech:learn",d.points>0 and d.skill<10)
	u.center(403,216,"Auto aktiv" if d.auto and d.auto_skill else "Auto aus · Menü → Automatisierung",10,u.haze,252)

func bar(u):
	var d:Dictionary=u.d
	var left:int=u.pad+104
	var width:=mini(51,int((u.w-u.pad-left-156)/6.0))
	left+=int((u.w-u.pad-left-156-width*6)/2.0)
	var y:int=u.h-53
	for n in 6:
		var x:=left+n*width
		var i:int=d.bar[n]
		var cd:float=u.field.timers[i]
		var ready:bool=cd<=0 and d.mp>=T.MP[i]
		var tint:Color=u.gold if i==11 else T.COLORS[d.job]
		u.card(x,y,width-4,46,Color("222138"),tint if ready else u.slate)
		T.glyph(u,Vector2(x+int((width-4)/2),y+18),i,tint if ready else u.haze.darkened(.45))
		if cd>0:
			u.box(x+3,y+41,roundi((width-10)*(1-cd/T.CD[i])),2,tint)
		u.center(x+int((width-4)/2),y+39,("%.1f"%cd) if cd>0 else str(T.MP[i])+" MP",9,u.paper if cd>0 else (u.mint if ready else u.red),width-6)
		if d.auto and d.auto_skill and d.rules[i]>0: u.box(x+4,y+4,4,4,u.mint)
		u.buttons.append([Rect2(x,y,width-4,46),"cast:"+str(i)])
