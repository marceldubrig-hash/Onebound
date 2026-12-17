extends RefCounted
const A=preload("res://src/actors.gd")
const R=preload("res://src/routes.gd")
const ORDER=[1,0,2]
const ICONS=["Mond","Stern","Sonne"]
const SHELL=[
	"..1.......1..","...1.....1...","..111111111..",
	".12232223221.",".13443234431.","1234431344321",
	"1223331333221",".12222122221.","..111111111..",
	"...1433341...","...1111111..."]
var progress:=0
var wrong:=false

func action(u,key:String):
	var d:Dictionary=u.d
	if d.zone!=R.GORGE: return
	if key=="open" and u.panel=="":
		progress=0
		wrong=false
		u.panel="puk"
		return
	if u.panel!="puk" or d.get("puk_saved",false) or key not in ICONS: return
	wrong=ICONS[ORDER[progress]]!=key
	if wrong:
		progress=0
		u.music.sfx("denied")
		return
	progress+=1
	if progress<ORDER.size():
		u.music.sfx("loot")
		return
	d.puk_saved=true
	d.ward=d.get("ward",0)+1
	u.music.sfx("loot_rare")
	u.persist()

func beetle(u,p:Vector2):
	var freed:bool=u.d.get("puk_saved",false)
	var y:=roundi(p.y-11+sin(u.time*4)*3-(12 if freed else 0))
	var x:=roundi(p.x+sin(u.time*1.6)*(12 if freed else 2))
	var shine:Color=u.mint if freed else u.gold
	u.draw_circle(Vector2(x,y),23+sin(u.time*4)*3,Color(shine,.11))
	for side in [-1,1]:
		var flap:=roundi(5*sin(u.time*20))
		u.box(x+side*15-5,y-3+flap,10,5,Color("92dce6"))
		u.box(x+side*18-3,y-5+flap,6,3,u.paper)
	var brush=A.new(u,Vector2(x,y),1)
	brush.scale_px=2
	brush.stamp(-6,-5,SHELL,[u.ink,Color("91463e"),Color("db793c"),shine,u.paper])

func world(u,o:Vector2):
	var p:=o+Vector2(490,-68)
	if p.x<42 or p.x>u.w-42: return
	beetle(u,p)
	u.card(p.x-28,p.y-55,56,19,u.ink)
	u.center(p.x,p.y-42,"Puk" if u.d.get("puk_saved",false) else "Puk ?",11,u.gold)
	u.buttons.append([Rect2(p.x-29,p.y-56,58,56),"puk:open"])

func draw(u):
	beetle(u,Vector2(268,47))
	if u.d.get("puk_saved",false):
		u.center(268,81,"„Endlich Feierabend. Seit Dienstag war hier Montag.“",14,u.paper)
		u.center(268,114,"Im leeren Käfig summt noch immer etwas.",12,u.haze)
		u.center(268,145,"Puks Geschenk · 1 Schutzsiegel",13,u.gold)
		u.btn(132,172,272,42,"Zurück zur Klamm","close",true)
		return
	u.center(268,70,"„Ich bin der Lampenwart. Irgendwer hat mich mit eingesperrt.“",13,u.paper,520)
	u.center(268,96,"Der Stern geht vor dem Mond. Die Sonne kommt zuletzt.",13,u.gold)
	for i in 3:
		u.btn(8+i*176,113,168,45,ICONS[i],"puk:"+ICONS[i],i in ORDER.slice(0,progress))
	u.center(268,184,"Das Schloss schnappt zurück. Noch mal!" if wrong else "%d von 3 Riegeln offen"%progress,13,u.red if wrong else u.mint)
	u.center(268,207,"Du hast Zeit. Ein Fehlversuch kostet nichts.",11,u.haze)
