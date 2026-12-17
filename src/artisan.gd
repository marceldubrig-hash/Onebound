extends RefCounted
const E=preload("res://src/equipment.gd")
const R=preload("res://src/routes.gd")
const RECIPES=[
	["Jadestiefel","boots",1,1,1,2,{"ore":3,"wood":5,"gold":20}],
	["Jadehandschuhe","gloves",1,2,0,3,{"ore":5,"wood":6,"gold":35}],
	["Sonnenhelm","helm",2,2,1,4,{"ore":8,"crystals":2,"gold":60}],
	["Sonnenpanzer","armor",2,3,2,20,{"ore":12,"ember":1,"gold":90}],
	["Morgenstern","pendant",2,4,0,8,{"crystals":5,"ember":2,"gold":140}],
	["Nachtfalter","cape",1,5,2,40,{"wood":15,"ember":3,"crystals":6,"gold":180}]
]
var page:=0
var recipe:=0
var target:=0
var message:=""
var burst:=-10.0
var confirm:=false

func open(d:Dictionary,id:int=0):
	E.migrate(d)
	var t:Dictionary=d.gear.get(id,{})
	target=id if t and not t.stored else d.worn.weapon
	page=0
	message=""
	confirm=false
	burst=-10

func choice(d:Dictionary)->Dictionary:
	return d.gear.get(target,{})

func discover(d:Dictionary,night:bool):
	if night and d.smith>=12 and d.get("ember",0)>0: d.moon_pattern=true

func blocked(d:Dictionary)->String:
	if recipe==5 and not d.get("moon_pattern",false): return "Zwölf Versuche. Glut im Mondlicht."
	if recipe>=4 and d.smith<12: return "Meisterrang · %d/12 Versuche"%d.smith
	return ""

func craft(d:Dictionary)->String:
	var reason:=blocked(d)
	if reason!="": return reason
	var r:Array=RECIPES[recipe]
	for key in r[6]:
		if d.get(key,0)<r[6][key]: return "Zu wenig "+E.MATERIALS.get(key,"Gold")
	for key in r[6]: d[key]-=r[6][key]
	var t:=E.make(d,r[1],r[2],r[3],r[4],r[5])
	t.title=r[0]
	if t.slot=="armor": d.armors|=1<<t.family
	target=t.id
	page=0
	return r[0]+" im Beutel"

func socket(d:Dictionary,word:int)->String:
	var t:=choice(d)
	if t.is_empty() or t.stored or t.locked: return "Teil gesperrt oder nicht verfügbar"
	if t.slot=="weapon" and d.worn.weapon!=target: return "Waffe zuerst anlegen"
	if word==0:
		if t.rune>=3 or d.runes<1: return "Keine Rune oder Sockel voll"
		E.separate(d,t)
		t.rune+=1
		d.runes-=1
		if t.slot=="weapon": d.rune=t.rune
		return "Rune eingesetzt"
	if word<1 or word>3 or t.rune!=3 or t.get("word",0)==word: return "Drei Runen und neues Wort nötig"
	if d.get("ember",0)<1: return "Eine Sternenglut fehlt"
	E.separate(d,t)
	d.ember-=1
	t.word=word
	return "Runenwort · "+E.WORDS[word]

func action(u,key:String):
	var d:Dictionary=u.d
	var t:=choice(d)
	var armed:=confirm
	confirm=false
	message=""
	if key.begins_with("page"):
		page=int(key.right(1))
		return
	if key in ["left","right"]:
		var shift:=1 if key=="right" else -1
		if page==1: recipe=posmod(recipe+shift,RECIPES.size())
		else:
			var ids:Array=d.worn.values()
			target=ids[posmod(ids.find(target)+shift,ids.size())]
		return
	if key=="equip" and t:
		E.equip(d,target)
		message="Angelegt"
	elif key=="craft":
		message=craft(d)
		if page==0: burst=u.time
	elif key=="temper" and t:
		if t.plus>=4 and t.plus<9 and d.get("guard","")=="" and not armed and not t.locked:
			confirm=true
			message="Ohne Schutz kann dieses Teil zerbrechen."
			return
		var old:int=t.plus
		var before:int=d.smith
		message=u.model.temper(d,t)
		if not d.gear.has(target): target=d.worn.weapon
		elif t.plus>old: burst=u.time
		if before!=d.smith and t.plus<=old: u.music.sfx("forge_fail")
		if d.get("tool_guard","")!="" and d.get(d.tool_guard,0)==0: d.tool_guard=""
	elif key.begins_with("word"):
		var n:int=d.runes+d.get("ember",0)
		message=socket(d,int(key.right(1)))
		if d.runes+d.get("ember",0)<n: burst=u.time
	else: return
	if burst==u.time: u.music.sfx("forge_ok")
	d.hp=mini(d.hp,u.model.stats(d).hp)
	u.persist()

func draw(u):
	var d:Dictionary=u.d
	for i in 4:
		u.btn(2+i*134,0,130,33,["Veredeln","Rezepte","Runen & Sets","Waffen"][i],"art:page"+str(i),page==i)
	if page==3:
		u.center(268,60,"%d Erz    ·    %d Sternsplitter"%[d.ore,d.crystals],13,u.gold)
		for i in [1,2]:
			var x:int=4+267*(i-1)
			var own:bool=(d.weapons&(1<<i))!=0
			u.card(x,73,257,72,u.slate,E.COLORS[i])
			u.center(x+128,99,R.ARMS[d.job][i],15,E.COLORS[i],240)
			u.center(x+128,125,"Im Besitz" if own else ("Kō zuerst besiegen" if i==2 and not d.boss else "%d Erz + %d Splitter"%[3*i,3*i]),12,u.paper)
			if not own: u.btn(x,153,257,40,"Schmieden & anlegen","make"+str(i),i==1 or d.boss)
		u.center(268,218,message,11,u.gold,525)
		return
	var t:=choice(d)
	if t.is_empty(): return
	var r:Array=RECIPES[recipe]
	var pattern:=page==1
	var hidden:bool=pattern and recipe==5 and not d.get("moon_pattern",false)
	var color:Color=E.COLORS[r[3] if pattern else t.rarity]
	if hidden: color=u.haze
	u.card(2,41,188,155,Color("24223c"),color)
	u.btn(8,50,37,41,"‹","art:left")
	u.btn(147,50,37,41,"›","art:right")
	var age:float=u.time-burst
	var bounce:=roundi(5*sin(age*PI*3)) if age>=0 and age<0.33 else 0
	if hidden: u.center(96,83,"?",26,u.haze)
	else: u.BagUI.sprite(u,Vector2(96,73-bounce),r[1] if pattern else t.slot,color,r[2] if pattern else t.family)
	if age>=0 and age<0.68:
		if age<0.28:
			var strike:=sin(age*PI/0.28)
			var head:=Vector2(123-14*strike,51+13*strike).round()
			for j in 9:
				u.box(head.x+j*2,head.y+j,3,4,Color("824636"))
				u.box(head.x+j*2,head.y+j,2,1,u.gold)
			u.box(head.x-6,head.y-6,13,14,u.ink)
			u.box(head.x-5,head.y-5,11,11,Color("949abd"))
			u.box(head.x-5,head.y-5,11,3,u.paper)
			u.box(head.x-5,head.y+3,11,3,u.gold)
		for i in 18:
			var a:=i*2.4
			var radius:=11+age*(33+i%5*7)
			var x:=96+roundi(cos(a)*radius)
			var y:=74+roundi(sin(a)*radius*0.53+age*age*26-age*17)
			u.box(x,y,2+i%2,2,Color(u.gold if i%2 else u.mint,1-age/0.68))
	u.center(96,111,("Unbekannt" if hidden else r[0]) if pattern else E.label(t,R.ARMS[d.job]),14,color,176)
	if pattern:
		u.center(96,133,"Geheimes Muster" if hidden else E.RARITY[r[3]]+" · "+E.SETS[r[2]],11,u.paper)
		u.center(96,154,"" if hidden else "+%d "%r[5]+["ANG","DEF","LP"][r[4]],12,u.mint)
		u.center(96,181,"Rezept %d / %d"%[recipe+1,RECIPES.size()],11,u.haze)
		u.center(368,56,"Meisterschmied" if d.smith>=12 else "Meisterrang · %d / 12 Versuche"%d.smith,13,u.gold)
		if hidden:
			u.center(367,94,"Bao senkt die Stimme.",12,u.paper)
			u.center(367,121,"„Bring mir die Glut, wenn die Sonne schläft.“",11,u.haze,317)
		else:
			var i:=0
			for key in r[6]:
				var need:int=r[6][key]
				var have:int=d.get(key,0)
				var y:=78+i*19
				u.txt(221,y,E.MATERIALS.get(key,"Gold"),12,u.paper)
				u.center(463,y,"%d / %d"%[have,need],12,u.mint if have>=need else u.red,126)
				i+=1
		if blocked(d)!="": u.center(367,176,blocked(d),12,u.haze,317)
		else: u.btn(203,155,329,41,"Herstellen","art:craft",true)
	else:
		var worn:bool=d.worn.get(t.slot)==target
		u.center(96,131,E.SETS[t.family]+" · "+E.RARITY[t.rarity],11,u.haze)
		for i in 9: u.box(17+i*18,142,14,4,u.mint if i<t.plus else u.ink)
		if not worn: u.btn(10,155,172,35,"Anlegen","art:equip")
		else: u.btn(10,155,172,35,"Zum Beutel","bag")
		if page==0:
			var cost:Dictionary=u.model.forge_cost({"plus":t.plus,"smith":d.smith})
			u.center(367,56,"%d Gold   ·   %d Erz   ·   %d Glut"%[d.gold,d.ore,d.get("ember",0)],12,u.paper,320)
			u.center(367,77,"Maximalstufe" if t.plus==9 else "%d Gold + %d Erz    ·    %d %% Erfolg"%[cost.gold,cost.ore,roundi(cost.chance*100)],13,u.gold)
			var guard:String=d.get("guard","")
			var risk:int=u.model.B.BREAK_RISK[mini(8,t.plus)]
			var warning: String="Kein Stufenverlust"
			if t.plus>=4 and t.plus<9 and guard!="anchor":
				warning="Abstufung möglich · "+("Siegel gegen Bruch" if guard=="ward" else "%d %% Bruch"%risk)
			u.center(367,96,warning,11,u.red if warning.contains("Abstufung") else u.mint,325)
			if not worn and t.slot=="weapon": u.btn(203,104,329,41,"Waffe zuerst anlegen","art:equip")
			elif t.locked: u.btn(203,104,329,41,"Gesperrt · Zum Beutel","bag")
			elif t.plus<9: u.btn(203,104,329,41,"Risiko bestätigen" if confirm else "Aufwerten auf +%d"%(t.plus+1),"art:temper",not confirm)
			u.btn(203,154,161,42,"Siegel %d · Bruch → −1"%d.get("ward",0),"ward",guard=="ward")
			u.btn(370,154,162,42,"Anker %d · Stufe halten"%d.get("anchor",0),"anchor",guard=="anchor")
		else:
			var n:=E.pieces(d)
			u.center(367,54,"Je 2 Teile · Reise ab +1 · ohne Waffen",11,u.haze)
			for i in 3:
				u.center(257+110*i,74,["Reise +12 LP","Jade +3 DEF","Sonne +3 ANG"][i],11,u.paper,105)
				for j in 6: u.box(218+i*110+j*14,81,11,5,u.mint if n[i]>j else u.slate)
			u.center(367,109,"%d/3 Sockel    ·    %d Runen    ·    %d Glut"%[t.rune,d.runes,d.get("ember",0)],12,u.gold)
			if not worn and t.slot=="weapon": u.btn(203,146,329,42,"Waffe zuerst anlegen","art:equip")
			elif t.locked: u.btn(203,146,329,42,"Gesperrt · Zum Beutel","bag")
			elif t.rune<3:
				u.center(367,135,"Drei Runen öffnen ein Runenwort.",11,u.haze)
				u.btn(203,154,329,42,"Rune einsetzen · "+("+2 ANG" if t.slot=="weapon" else "+4 LP"),"art:word0",true)
			else:
				u.center(367,133,"Wort wählen oder ersetzen · 1 Sternenglut",11,u.haze)
				for i in 3:
					u.btn(203+i*111,154,107,42,["Glut +5 ANG","Flut +4 DEF","Wurzel +24 LP"][i],"art:word"+str(i+1),t.get("word",0)==i+1)
	u.center(268,219,message if message!="" else ("Sternenglut gibt es bei Kō und ab epischer Gegnerbeute." if pattern else "Pfeile wechseln angelegte Teile · Im Beutel kannst du weitere auswählen."),11,u.gold if message!="" else u.haze,526)
