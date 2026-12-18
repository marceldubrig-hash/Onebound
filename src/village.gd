extends RefCounted
const R=preload("res://src/routes.gd")
const A=preload("res://src/actors.gd")
const E=preload("res://src/equipment.gd")
const PEOPLE=["Yuna","Bao","Rin","Mio"]
const ACTION=["quest","forge","mine","market"]
const ROUTE=[3,0,1,2]
const STOPS=[[150,194,204,172],[554,532,552,533],[840,825,807,826]]
const TASKS=[
	["zählt im Schlaf","öffnet die Teestube","prüft die Post","zählt die Glockenschläge"],
	["hält die Glut warm","heizt den Ofen an","prüft Klingen","poliert den Amboss"],
	["sortiert Nachtbestellungen","packt Vorräte","prüft die Lieferung","zählt die Kasse"],
	["sammelt Echos","bietet Tee an","folgt dem Wind","wartet auf die Fähre"]]
const WEATHER=["Klar","Wind","Regen","Nebel"]
const FIND=["","Windpost","Regenblüte","Irrlicht"]
const GIFTS=["","wood","pots","crystals"]
const AMOUNT=[0,3,2,1]
const HINTS=["","Eine Nachricht hängt am roten Drachen.","Eine Blüte sammelt den Regen.","Zwischen den Bäumen schwebt ein Licht."]
const SITES={0:638,1:285,2:361,3:318,6:382,7:710,9:391,10:650,11:277,12:826}
const GOODS=["ore","wood","fish","runes"]
const LOCAL_PRICE=[6,4,7,24]
const STALL=[478,397,414,517]
const LINKS_PER_PAGE:=3
var route_page:=0
var feedback:=""
var crossing:=-5.0
var speaker:=0
var seconds:=0.0
var weather:=0
var hour:=9.0
var day:=0
var phase:=1

func sync(clock:float,sky):
	seconds=clock
	hour=sky.hour
	phase=clampi(floori(hour/6),0,3)
	day=floori((clock+270)/720)
	var v:Vector3=sky.weather
	weather=1+v.max_axis_index() if v.length_squared()>0.0 and v[v.max_axis_index()]>=0.5 else 0

func clock_label()->String:
	var minutes:=floori(hour*60)
	return "%02d:%02d"%[int(minutes/60.0),minutes%60]

func merchant()->int:
	return ROUTE[phase]

func person_x(i:int)->float:
	var path:Array=STOPS[i]
	var local:=fposmod(hour,6)*30
	var x:float=lerpf(path[posmod(phase-1,4)],path[phase],smoothstep(0,4,local))
	return x+14*smoothstep(0,2,fposmod(local,36)-15)-14*smoothstep(0,2,fposmod(local,36)-25) if phase!=0 else x

func moving()->bool:
	var local:=fposmod(hour,6)*30
	var t:=fposmod(local,36)
	return local<4 or (phase!=0 and ((t>=15 and t<17) or (t>=25 and t<27)))

func meet(d:Dictionary,i:int):
	speaker=i
	feedback=""
	var memory:Dictionary=d.get("people",{})
	var row:Dictionary=memory.get(i,{})
	row.returning=row.has("day") and row.day<day
	row.today=row.get("today",0)+1 if row.get("day")==day else 1
	row.day=day
	row.visits=row.get("visits",0)+1
	row.last_smith=d.smith-row.get("smith",d.smith)
	row.smith=d.smith
	row.last_kills=d.kills-row.get("kills",d.kills)
	row.kills=d.kills
	memory[i]=row
	d.people=memory

func greeting(d:Dictionary)->String:
	var row:Dictionary=d.get("people",{}).get(speaker,{})
	if speaker==0 and d.get("echo",0)==1: return "Am Steg zählt der Nebel mit. Hör genau hin."
	if speaker==0 and d.get("echo",0)==2: return "Am Schrein fehlt nachts ein Schatten."
	if speaker==0 and d.get("moth_day",-1)==day: return "Der Falter? Vorhin saß sein Schatten auf meiner Hand."
	if speaker==0 and row.get("last_kills",0)>0: return "Seit gestern? Nein, seit eben! Schon %d Gegner weniger."%row.last_kills
	if speaker==1 and row.get("last_smith",0)>0: return "%d Versuche seit deinem Besuch. Der Amboss hat mitgezählt."%row.last_smith
	if speaker==2 and d.workshop: return "Deine Werkstatt läuft. Den Lärm berechne ich extra."
	if speaker==3 and d.get("last_trade","")!="": return "Letztes Mal war es %s. Heute etwas anderes?"%d.last_trade
	if row.get("returning",false): return "Ein neuer Tag und wieder du, %s. Schön!"%d.nick
	if row.get("today",0)>1: return ["Schon wieder da? Die Glocke war’s nicht.","Ich hab deinen Platz am Feuer freigehalten.","Der Trank von vorhin zählt nicht als Frühstück.","Meine Preise hast du dir wohl gemerkt."][speaker]
	if phase==0: return ["Psst. Der Morgen schläft noch.","Der Hammer schläft. Ich leider nicht.","Nachtverkauf. Bitte leise klimpern.","Der Schrein hat mich heute zweimal begrüßt."][speaker]
	if weather==2: return ["Wenn es regnet, blühen die Wege.","Gratis Kühlwasser. Endlich.","Brauchst du trockene Socken?","Bei Regen ist die zweite Ware günstiger."][speaker]
	return ["Wenn der Wind Post bringt, antworte ihm.","Kalt ist nur der Tee. Die Esse brennt.","Was fehlt dir für unterwegs?","Ich ziehe alle sechs Stunden weiter."][speaker]

func offers()->Array:
	var z:=merchant()
	var special:String=["books","wood","pots","crystals"][weather]
	var price:int=[32,4,3,16][weather]
	return [[GOODS[z],2,LOCAL_PRICE[z]], [special,2 if weather in [1,2] else 1,price],["ward" if day%2==0 else "anchor",1,65 if day%2==0 else 90]]

func remaining(d:Dictionary,index:int)->int:
	var record:Dictionary=d.get("market_stock",{})
	var limit:int=[3,2,1][index]
	if record.get("day")!=day: return limit
	return limit-record.sold[index]

func buy(d:Dictionary,index:int)->bool:
	if d.zone!=merchant() or index<0 or index>=3: return false
	var offer:Array=offers()[index]
	if remaining(d,index)<=0:
		feedback="Ausverkauft · neue Lieferung um Mitternacht"
		return false
	if d.gold<offer[2]:
		feedback="Dir fehlen %d Gold."%(offer[2]-d.gold)
		return false
	if d.get("market_stock",{}).get("day")!=day: d.market_stock={"day":day,"sold":[0,0,0]}
	d.market_stock.sold[index]+=1
	d.gold-=offer[2]
	d[offer[0]]=d.get(offer[0],0)+offer[1]
	d.last_trade=E.MATERIALS[offer[0]]
	feedback="+%d %s im Beutel"%[offer[1],d.last_trade]
	return true

func available(d:Dictionary)->bool:
	return not R.underground(d.zone) and weather>0 and d.get("finds",{}).get(d.zone*4+weather)!=day

func collect(d:Dictionary)->bool:
	if not available(d): return false
	var history:Dictionary=d.get("finds",{})
	history[d.zone*4+weather]=day
	d.finds=history
	var key:String=GIFTS[weather]
	d[key]=d.get(key,0)+AMOUNT[weather]
	return true

func trace(d:Dictionary)->bool:
	var n:int=d.get("echo",0)
	return (n==1 and d.zone==2 and weather==3) or (n==2 and d.zone==3 and (hour>=18 or hour<6))

func ferry(d:Dictionary)->bool:
	return d.zone in [0,2] and weather==2 and (d.get("visited",1)&5)==5

func action(u,key:String):
	var d:Dictionary=u.d
	if key in ["previous","next"] and u.panel=="map":
		var pages:=page_count(route_links(d))
		route_page=posmod(route_page+(1 if key=="next" else -1),pages)
		return
	if key.begins_with("talk") and u.panel=="":
		var i:=int(key.right(1))
		if d.zone!=(merchant() if i==3 else 0): return
		meet(d,i)
		u.panel="market" if i==3 else "talk"
	elif key=="service" and u.panel=="talk":
		u.action(ACTION[speaker])
		return
	elif key.begins_with("stock") and u.panel=="market":
		if not buy(d,int(key.right(1))): return
		u.music.sfx("loot")
	elif key=="moth" and u.panel=="" and moth_visible(d):
		d.moth_day=day
		d.moth_count=d.get("moth_count",0)+1
		d.crystals+=1
		u.notice("Mondfalter · +1 Sternsplitter · Sein Schatten fliegt voraus.")
		u.music.sfx("loot_rare")
	elif key=="find" and u.panel=="" and collect(d):
		u.notice("%s · +%d %s"%[FIND[weather],AMOUNT[weather],E.MATERIALS[GIFTS[weather]]])
		u.music.sfx("loot")
	elif key=="echo" and u.panel=="" and trace(d):
		d.echo+=1
		u.music.sfx("loot_rare")
		u.notice("Notiz 0%d · Yuna weiß mehr."%d.echo if d.echo==2 else "Notiz 03 · Im Auftragsbuch nachsehen")
	elif key=="ferry" and u.panel=="map" and ferry(d):
		u.travel(2-d.zone,465)
		crossing=u.time
		u.panel=""
		u.notice("Regenfähre · am anderen Ufer")
	elif key=="notes" and u.panel=="quest":
		u.panel="notes"
		return
	else: return
	u.persist()

func people(u,o:Vector2):
	if u.d.zone==0:
		for i in 3:
			var p:=o+Vector2(roundf(person_x(i)),0)
			if p.x< -24 or p.x>u.w+24: continue
			var npc={"job":[3,0,2][i],"female":i!=1,"npc":true,"hair":i+1,"skin":i,"color":2-i,"night_robe":phase==0,"eyes":0,"face":i}
			var dir:=1 if u.field.pos.x>person_x(i) else -1
			if moving():
				var t:=fposmod(hour,6)*30
				dir=signi(STOPS[i][phase]-STOPS[i][posmod(phase-1,4)]) if t<4 else (1 if fposmod(t,36)<20 else -1)
			A.hero(u,p,npc,"run" if moving() else "idle",u.time+i,dir)
			if p.x<22 or p.x>u.w-22: continue
			var cmd:="live:talk"+str(i)
			u.icon(p.x-18,p.y-92,["quest","forge","chest"][i],cmd,false,"",36)
			u.buttons.append([Rect2(p.x-21,p.y-53,42,55),cmd])
	if u.d.zone!=merchant(): return
	var p:=o+Vector2(STALL[merchant()],-68)
	if p.x< -45 or p.x>u.w+45: return
	var walk:=fposmod(seconds,22.0)
	var dx:=roundi(12*sin(walk*TAU/22))
	var trader={"job":1,"female":true,"npc":true,"hair":2,"skin":3,"color":3,"eyes":1,"face":1,"cape":true}
	A.hero(u,p+Vector2(dx,0),trader,"run" if abs(dx)<10 else "idle",u.time,1 if cos(walk*TAU/22)>0 else -1)
	for side in [-1,1]:
		u.box(p.x+side*25,p.y-47,3,47,u.ink)
	for j in 8:
		var x:=int(p.x)-31+j*8
		var y:=int(p.y)-51+roundi(sin(u.time*3+j*.6))
		u.box(x,y,8,7,u.ink)
		u.box(x+1,y+1,7,5,u.gold if j%2 else Color("c44e55"))
	u.box(p.x-26,p.y-10,54,10,u.ink)
	u.box(p.x-25,p.y-9,52,3,Color("d69253"))
	for j in 4: u.box(p.x-19+j*11,p.y-14,6,5,u.mint if j%2 else u.gold)
	if p.x<34 or p.x>u.w-34: return
	u.center(p.x,p.y-56,"Mio",11,u.ink)
	u.center(p.x,p.y-57,"Mio",11,u.gold)
	u.buttons.append([Rect2(p.x-31,p.y-53,63,45),"live:talk3"])

func events(u,o:Vector2):
	if u.d.zone==0 and ferry(u.d): draw_boat(u,o)
	if R.underground(u.d.zone): return
	if available(u.d):
		var p:=o+Vector2(SITES[u.d.zone],-80+roundi(3*sin(u.time*2)))
		if p.x>24 and p.x<u.w-24:
			for k in 6:
				var a:float=k*TAU/6+u.time
				u.box(p.x+roundi(17*cos(a)),p.y+roundi(13*sin(a)),2,2,u.gold)
			if weather==1:
				for y in range(-9,10):
					var w:=9-absi(y)
					u.box(p.x-w,p.y+y,2*w+1,1,u.red if y<0 else u.gold)
				for k in 10: u.box(p.x+roundi(3*sin(k*.5+u.time*3)),p.y+9+k,1,1,u.ink)
			elif weather==2:
				u.box(p.x-1,p.y,3,14,u.mint)
				for k in 5:
					var a:float=k*TAU/5+u.time*.4
					u.box(p.x+roundi(6*cos(a))-4,p.y+roundi(6*sin(a))-4,8,8,Color("ff97ad"))
				u.box(p.x-3,p.y-3,6,6,u.gold)
			else:
				for r in [14,10,7]: u.draw_circle(p,r,Color(u.mint,.2))
				u.box(p.x-4,p.y-5,8,11,u.mint)
				u.box(p.x-2,p.y-3,4,6,u.paper)
			u.buttons.append([Rect2(p-Vector2(21,21),Vector2(42,42)),"live:find"])
	if trace(u.d):
		var p:=o+Vector2(667 if u.d.zone==2 else 465,-121)
		if p.x<25 or p.x>u.w-25: return
		for i in 3:
			var r:=fposmod(u.time*8+i*7,21)
			u.draw_arc(p,r,0,TAU,16,Color(u.mint,1-r/21),1.5)
		u.box(p.x-2,p.y-6,4,12,u.paper)
		u.buttons.append([Rect2(p-Vector2(21,21),Vector2(42,42)),"live:echo"])

func draw(u):
	var d:Dictionary=u.d
	if u.panel=="notes":
		u.center(268,22,"Lose Seiten · "+str(d.get("echo",0))+" / 3",15,u.gold)
		for i in 3:
			var line:String=["Die Glocke klang vor meiner Berührung. Yuna lauscht nach Osten.","Im Nebel am Steg antwortete das Wasser mit meiner Stimme.","Am Schrein war mein Schatten schon da. Er wartete auf mich."][i]
			u.card(7,34+i*47,520,39,u.slate)
			u.txt(17,59+i*47,"0%d"%(i+1),12,u.gold)
			u.center(286,59+i*47,line if d.get("echo",0)>i else "· · ·",12,u.paper,470)
		u.btn(132,182,270,39,"Zurück zu den Aufträgen","quest")
		return
	u.center(268,17,"%s   ·   %s   ·   %s"%[PEOPLE[speaker],clock_label(),TASKS[speaker][phase]],13,u.gold,526)
	u.center(268,45,"„"+greeting(d)+"“",13,u.paper,521)
	if u.panel=="talk":
		u.center(268,78,"Besuch %d   ·   %s"%[d.people[speaker].visits,WEATHER[weather]],11,u.haze)
		u.btn(91,100,354,44,["Aufträge & Notizen","Zur Schmiede","Vorräte & Werkstatt"][speaker],"live:service",true)
		u.btn(91,153,354,43,"Bis später","close")
		return
	for i in 3:
		var x:=4+i*178
		var offer:Array=offers()[i]
		var count:=remaining(d,i)
		u.card(x,60,172,80,u.slate)
		u.center(x+86,77,["Aus der Region","Wetterangebot","Tagesangebot"][i],10,u.haze)
		u.BagUI.sprite(u,Vector2(x+86,98),E.ICONS[offer[0]],u.gold)
		u.center(x+86,129,"%d × %s"%[offer[1],E.MATERIALS[offer[0]]],12,u.paper,162)
		if count>0: u.btn(x,146,172,39,"%d Gold · noch %d"%[offer[2],count],"live:stock"+str(i),d.gold>=offer[2])
		else: u.center(x+86,170,"Ausverkauft",12,u.haze)
	u.center(268,211,"%d Gold   ·   "%d.gold+(feedback if feedback!="" else "Neue Vorräte um Mitternacht"),12,u.mint,520)

func route_links(d:Dictionary)->Array:
	var links:Array=[]
	if ferry(d): links.append(["Fähre → "+R.NAMES[2-d.zone],"live:ferry"])
	for dest in R.NAMES.size():
		if dest in R.ORDER or not R.AREAS.has(dest): continue
		if d.get("visited",1)&(1<<dest):
			var label:String=R.NAMES[dest]
			if not R.map_allowed(d,dest): label="× "+label
			links.append([label,"go"+str(dest)])
	return links

static func page_count(links:Array)->int:
	return maxi(1,ceili(links.size()/float(LINKS_PER_PAGE)))

func open_map(d:Dictionary):
	route_page=0
	var links:=route_links(d)
	for i in links.size():
		if links[i][1]=="go"+str(d.zone):
			route_page=floori(float(i)/LINKS_PER_PAGE)
			break

func map_info(u):
	var d:Dictionary=u.d
	u.center(268,19,"Tag %d   ·   %s   ·   %s       Mio → %s"%[day+1,clock_label(),"Unter Tage" if R.underground(d.zone) else WEATHER[weather],R.NAMES[merchant()]],13,u.gold,520)
	u.center(268,145,HINTS[weather] if available(d) else "Mio zieht um 6, 12, 18 und 0 Uhr weiter.",11,u.haze,522)
	draw_routes(u,route_links(d),d.zone)

func draw_routes(u,links:Array,zone:int):
	if links.is_empty():
		u.center(268,187,"Entdeckte Orte und Nachbargebiete sind direkt erreichbar.",12,u.haze)
		return
	var pages:=page_count(links)
	var page:=clampi(route_page,0,pages-1)
	var start:=page*LINKS_PER_PAGE
	var count:=mini(LINKS_PER_PAGE,links.size()-start)
	var left:=4
	if pages>1:
		left=54
		u.btn(4,163,45,43,"‹","live:previous")
		u.btn(487,163,45,43,"›","live:next")
		u.center(268,223,"Nebenwege   %d / %d"%[page+1,pages],11,u.haze)
	var width:=floori((536.0-2*left)/count)
	for i in count:
		var link:Array=links[start+i]
		u.btn(left+width*i,163,width-4,43,link[0],link[1],link[1]=="go"+str(zone))

func moth_visible(d:Dictionary)->bool:
	return d.zone==0 and hour>=21 and hour<23 and d.get("moth_day",-1)!=day

func wildlife(u,o:Vector2):
	if R.underground(u.d.zone): return
	var t:float=u.time
	var light:Color=u.bg.sky.light
	var breeze:float=u.bg.sky.weather.x
	for j in range(12 if u.eco else 24):
		var x:=roundi(o.x)+32+((j*151)%1032)
		if x<0 or x>u.w or (u.d.zone==0 and abs(x-450)<50): continue
		var sway:=roundi(sin(t*2+j)*(1+breeze*2)+breeze*2)
		var stem:=Color("408457")*light
		for k in 4:
			u.box(x+roundi(sway*k*.33),o.y-2*k,2,2,stem)
		u.box(x-2,o.y-3,3,2,Color("79af5e")*light)
		u.box(x+sway-1,o.y-7,4,2,Color("ffbf64")*light)
	if u.d.zone==2 and ferry(u.d): draw_boat(u,o)
	if u.time-crossing<1.3 and u.d.zone in [0,2]:
		var f:=clampf((u.time-crossing)/1.3,0,1)
		for i in 28:
			var drift:=(1 if i%2==0 else -1)*(10+f*(16+3*i))
			u.box(roundi(o.x+465+drift),roundi(o.y+8-sin(f*PI)*(9+i%5*5)),3,2,Color(u.mint,1-f))
	if u.d.zone!=0: return
	if weather==2:
		var step:=fposmod(t,3.8)
		var f:=smoothstep(.2,.8,step)-smoothstep(2.1,2.7,step)
		var frog:=A.new(u,o+Vector2(490-24*f,-roundi(18*sin(f*PI))),-1 if step<2.1 else 1)
		frog.stamp(-6,-8,["..000..000..","..04100410..",".0323332320.","032222222220","021133331120","000222222000","..01111110..","..00....00.."],[u.ink,Color("358064"),Color("87be54"),Color("cae98a"),u.paper])
	if not moth_visible(u.d): return
	var p:=o+Vector2(230+roundi(30*sin(t*.9)),-130+roundi(8*sin(t*2)))
	if p.x<u.pad+130 or p.x>u.w-u.pad-130: return
	u.draw_circle(p,19,Color(u.mint,.13))
	for side in [-1,1]:
		var wing:=A.new(u,p,side)
		wing.stamp(0,-6,[".......00","....00320","..0033220",".03344320","032443210","01233310.","0122210..","0132210..",".024210..",".03210...","..010....","...0....."] if sin(t*10)>0 else ["..00",".020","0320","0420","0420","0320","0210","0310","020.","010.","00.."],[u.ink,Color("308488"),u.mint,u.paper,u.gold])
	u.box(p.x-1,p.y-4,2,10,u.gold)
	u.buttons.append([Rect2(p-Vector2(21,21),Vector2(42,42)),"live:moth"])

func draw_boat(u,o:Vector2):
	var t:float=u.time
	var boat_x:=roundi(o.x+450+sin(t*.72)*21)
	var boat_y:=roundi(o.y+9+sin(t*2.7)*2)
	for j in 3:
		u.box(boat_x-15+j*2,boat_y+j*2,30-4*j,2,[u.ink,Color("be743b"),u.ink][j])
	u.box(boat_x-4,boat_y-13,1,13,u.ink)
	for k in 6:
		u.box(boat_x-2,boat_y-13+k*2,2+k,2,u.paper)
