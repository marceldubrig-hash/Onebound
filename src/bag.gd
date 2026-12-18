extends RefCounted
const E=preload("res://src/equipment.gd")
const G=preload("res://src/glyph.gd")
const A=preload("res://src/actors.gd")
const Routes=preload("res://src/routes.gd")
const TABS=["Beutel","Waffen","Kleidung","Vorräte","Lager"]
const PAGE=15
const PIXELS={
	"echoash":["...04....0.","......04...","..0........",".....00....","...00430...","..0432230..",".043212330.","04321211230","00000000000"],
	"opal":["....00....","...0440...","..043430..",".04324320.","0432124320","0321112320",".03211220.","..032120..","...0220...","....00...."],
	"salt":["....00....","...0440...","..04330.0.",".043230430",".032213320","..0211220.","...00000.."],
	"feather":["........000.","......00340.",".....023340.","....0234340.","...0244340..","..0234300...","..02430.....",".02300......",".030........","00.........."],
	"resin":[".....00.....","....0340....","....0340....","...033420...","..03344220..",".0323332220.",".0222222110.",".0112221110.","..01111110..","...000000..."],
	"tin":[".....00.....","....0440.00.","..0024320430",".04234304320","043243223210","03211322210.","0122232110..",".01111100...","..00000....."],
	"silk":[".0000000000.",".0333333330.","..04422220..","..02244220..","..02222440..","..04422220..","..02244220..","..02222440..",".0333333330.",".0000000000."],
	"copper":["............",".....333....","....34433...","...3432233..","..33221213..",".3322111133.",".3221133213.",".2111343212.","..11132211..","....1111...."],
	"ember":[".....0......","....030..0..","....0430030.","..003443330.",".0323444320.",".0233444320.",".0123443210.",".0123432100.","..01232100..","...00000...."],
	"armor":[".000....000.","023300003320","032233332230","011422224110",".0112222110.","..02333320..","..02211220..","..03344330..",".0212332120.",".0112222110.",".0000000000."],
	"helm":["....0000....",".0.022220.0.",".0302442030.",".0132442310.",".0222332220.","022233332220","033333333330","011000000110","0210....0120","0330....0330",".00......00."],
	"cape":["....0000....","...033330...","..03244230..","..02333320..","..02211220..",".0221121220.",".0211221220.",".0212221120.","022122211220","033333333330","000000000000"],
	"boots":["...000000...","..0333340...","..0122210...","...033310...","...024210...","...0211100..","..022212340.",".0322111110.",".0443333330.",".0000000000."],
	"gloves":["....00.00...","..00330330..",".0323323300.",".0322322320.",".0322222220.",".0222222100.",".011232210..","..0144210...","..0333330...","..0111110...","...00000...."],
	"pendant":[".0........0.",".030....030.","..030..030..","...033330...","....0330....","...031130...","..03144130..","..03122130..","...031130...","....0330....",".....00....."],
	"fish":[".......00...","....000330..","...02222300.","0.024422230.","03022221040.","03222111110.","0.01111100..","...000330...","......00...."],
	"ward":["..00000000..",".0333333330.",".0322222230.",".0322442230.",".0324444230.","..03244230..","..03222230..","...032230...","....0330....",".....00....."],
	"anchor":["....0000....","...034430...","....0330....","..03333330..","....0330....","....0330....",".00.0330.00.","033003300330",".0333333330.","...033330...",".....00....."]
}
var tab:=0
var page:=0
var chosen:Variant=null
var sort_mode:=0
var starred:=false
var query:=""
var search:LineEdit
var quote:Dictionary={}
var filters:=false
var minimum:=0
var kind:=0
var duplicates:=false
const KINDS=["Alle Teile","Waffe","Rüstung","Helm","Schuhe","Handschuhe","Schmuck","Umhang"]

func clear_filter():
	minimum=0
	kind=0
	duplicates=false

func filtered() -> bool:
	return minimum>0 or kind>0 or duplicates

func filter_action(u,key:String):
	var d:Dictionary=u.d
	reset_marks()
	page=0
	chosen=null
	match key:
		"filter": filters=not filters
		"reset": clear_filter()
		"rarity": minimum=(minimum+1)%E.RARITY.size()
		"kind": kind=(kind+1)%KINDS.size()
		"copies": duplicates=not duplicates
		"expand":
			var count:int=d.get("pockets",[{}]).size()
			if count>=4 or d.get("wood",0)<10*count: return
			d.wood-=10*count
			if not d.has("pockets"): d.pockets=[{}]
			d.pockets.append({})
			u.persist()
		_:
			var index:=int(key.right(1))
			var pockets:Array=d.get("pockets",[{}])
			if index<0 or index>=pockets.size(): return
			if key.begins_with("save"):
				pockets[index]={"v":1,"kind":kind,"min":minimum,"copies":duplicates}
				d.pockets=pockets
				u.persist()
			elif key.begins_with("load"):
				var preset:Dictionary=pockets[index]
				if preset.get("v")!=1: return
				kind=clampi(preset.kind,0,KINDS.size()-1)
				minimum=clampi(preset.min,0,E.RARITY.size()-1)
				duplicates=preset.copies
				tab=0
				starred=false
				query=""
				search.clear()
				filters=false

func draw_filters(u):
	var pockets:Array=u.d.get("pockets",[{}])
	u.center(280,62,"Beutefilter · Alle Funde bleiben erhalten",14,u.gold)
	u.btn(10,73,170,38,"Ab "+E.RARITY[minimum],"bag:rarity",minimum>0)
	u.btn(188,73,170,38,KINDS[kind],"bag:kind",kind>0)
	u.btn(366,73,183,38,"Nur Duplikate","bag:copies",duplicates)
	u.center(280,130,"Taschen merken diese drei Filter. Speichern ersetzt die Belegung.",11,u.haze,529)
	for i in pockets.size():
		var preset:Dictionary=pockets[i]
		var x:=10+i*136
		var label:="Tasche %d"%(i+1)
		if preset.get("v")==1:
			label=KINDS[preset.kind]+" · "+E.RARITY[preset.min]+(" ×2" if preset.copies else "")
			u.btn(x,140,130,39,label,"bag:load"+str(i),true)
		else: u.center(x+65,165,label+" · leer",11,u.haze)
		u.btn(x,184,130,37,"Speichern "+str(i+1),"bag:save"+str(i))
	if pockets.size()<4:
		var price:=10*pockets.size()
		u.btn(10,234,248,43,"+ Tasche · %d / %d Holz"%[u.d.get("wood",0),price],"bag:expand",u.d.get("wood",0)>=price)
	else: u.center(134,261,"Alle Taschen ausgebaut",12,u.gold)
	u.btn(265,234,137,43,"Zurücksetzen","bag:reset")
	u.btn(409,234,140,43,"Anzeigen","bag:filter",true)
	u.move(0,0)

var multi:=false
var marked:Dictionary={}

func reset_marks():
	quote.clear()
	marked.clear()
	multi=false

func eligible(d:Dictionary,id:Variant) -> bool:
	if id is String:
		var source:Dictionary=d.vault if tab==4 else d
		return E.MATERIALS.has(id) and source.get(id,0)>0
	var t:Dictionary=d.gear.get(id,{})
	if t.is_empty() or t.stored!=(tab==4) or d.worn.get(t.slot)==id: return false
	for flag in ["locked","fav","unique","quest","first"]:
		if t.get(flag,false): return false
	if t.has("roll"):
		var dest:String=("" if t.stored else "vault/")+t.roll
		var other:Dictionary=d.gear.get(d.stacks.get(dest,0),{})
		if other.get("locked",false) or other.get("fav",false): return false
	return true

func transfer(u):
	var d:Dictionary=u.d
	var moved:=0
	for id in marked:
		if not eligible(d,id): continue
		var ok:=E.move_stack(d,id,tab==4) if id is String else E.move_item(d,id)
		if ok: moved+=1
	var skipped:=marked.size()-moved
	reset_marks()
	chosen=null
	page=0
	if moved==0 or u.persist():
		u.notice("%d verschoben · %d übersprungen"%[moved,skipped])

func offer(d:Dictionary) -> Dictionary:
	var lines:Dictionary={}
	var gold:=0
	var copies:=0
	for id in marked:
		var t:Dictionary=d.gear.get(id,{})
		var price:=E.sale_price(d,t)
		if price>0:
			lines[id]=t.count-1
			copies+=t.count-1
			gold+=price*(t.count-1)
	return {"lines":lines,"gold":gold,"copies":copies}

func sale_action(u,key:String):
	var current:=offer(u.d)
	if current!=quote or current.lines.is_empty():
		quote.clear()
		u.notice("Auswahl geändert. Bitte erneut prüfen.")
		return
	for id in current.lines:
		var t:Dictionary=u.d.gear[id]
		match key:
			"sell": E.sell_extras(u.d,t,current.lines[id])
			"auto": t.autosell=true
			"manual": t.erase("autosell")
	reset_marks()
	if u.persist():
		u.notice({"sell":"+%d Gold"%current.gold,"auto":"Neue Duplikate werden verkauft.","manual":"Automatischer Verkauf aus."}[key])

func draw_selection(u):
	if quote:
		u.card(286,88,263,104,Color("25243d"))
		u.center(417,110,"%d Stapel · %d Duplikate"%[quote.lines.size(),quote.copies],13,u.gold)
		u.center(417,131,"Ein Exemplar bleibt je Stapel.",11,u.paper)
		u.center(417,150,"Auto gilt nur für neue gleiche Funde.",11,u.haze)
		u.center(417,170,"Bis Selten · kein Verkauf aus dem Lager",11,u.haze)
		u.btn(287,198,128,40,"Auto an","bag:auto")
		u.btn(421,198,127,40,"Auto aus","bag:manual")
		u.btn(287,246,85,40,"Zurück","bag:back")
		if quote.gold: u.btn(378,246,170,40,"Verkaufen · %d Gold"%quote.gold,"bag:sell",true)
		u.move(0,0)
		return
	u.card(286,88,263,104,Color("25243d"))
	u.center(417,111,"%d Stapel ausgewählt"%marked.size(),15,u.gold)
	u.center(417,134,"Ganze Stapel antippen",12,u.paper)
	u.center(417,155,"Angelegt, gesperrt oder favorisiert",11,u.haze)
	u.center(417,173,"bleibt geschützt.",11,u.haze)
	u.btn(287,198,128,40,"Diese Seite","bag:markpage")
	u.btn(421,198,127,40,"Leeren","bag:clear")
	if marked:
		var tradable:bool=not offer(u.d).lines.is_empty()
		u.btn(287,246,128 if tradable else 261,40,"Entnehmen" if tab==4 else "Einlagern","bag:transfer",true)
		if tradable: u.btn(421,246,127,40,"Verkauf …","bag:offer")
	else:
		u.center(417,270,"Noch nichts ausgewählt",12,u.haze)
	u.move(0,0)


func init(u):
	search=LineEdit.new()
	search.placeholder_text="Suchen"
	search.clear_button_enabled=true
	search.max_length=28
	search.add_theme_font_size_override("font_size",13)
	search.size=Vector2(143,33)
	search.hide()
	u.add_child(search)
	search.text_changed.connect(func(value): quote.clear(); marked.clear(); query=value.strip_edges().to_lower(); page=0; chosen=null)
	search.text_submitted.connect(func(_value): search.release_focus())

func open(d:Dictionary):
	filters=false
	clear_filter()
	reset_marks()
	E.migrate(d)
	tab=0
	page=0
	chosen=d.worn.weapon
	starred=false
	query=""
	search.clear()

func rows(d:Dictionary) -> Array:
	var result:Array=[]
	var items:Array=[]
	for t:Dictionary in d.gear.values():
		if t.stored!=(tab==4) or (starred and not t.fav): continue
		if t.rarity<minimum or (kind>0 and t.slot!=E.SLOTS[kind-1]) or (duplicates and t.count<2): continue
		if tab==3 or (tab==1 and t.slot!="weapon") or (tab==2 and t.slot=="weapon"): continue
		if query!="":
			var words:String=E.label(t,Routes.ARMS[d.job])+" "+E.RARITY[t.rarity]+" "+E.LABEL[E.SLOTS.find(t.slot)]
			if not words.to_lower().contains(query): continue
		items.append(t)
	items.sort_custom(func(a,b):
		if a.fav!=b.fav: return a.fav
		if sort_mode==1 and a.rarity!=b.rarity: return a.rarity>b.rarity
		if sort_mode==2: return a.id>b.id
		if a.slot!=b.slot: return E.SLOTS.find(a.slot)<E.SLOTS.find(b.slot)
		return a.id<b.id)
	for t in items: result.append(t.id)
	if tab in [0,3,4] and not starred and not filtered():
		var src:Dictionary=d.vault if tab==4 else d
		for k in E.MATERIALS:
			if int(src.get(k,0))>0 and (query.is_empty() or E.MATERIALS[k].to_lower().contains(query)): result.append(k)
	return result

func command(u,key:String):
	var d:Dictionary=u.d
	if key=="filter" or filters:
		filter_action(u,key)
		return
	if multi and quote and key in ["sell","auto","manual"]:
		sale_action(u,key)
		return
	quote.clear()
	if multi and key=="offer":
		quote=offer(d)
		return
	if key=="multi":
		multi=not multi
		marked.clear()
		return
	if multi:
		match key:
			"markpage":
				var ids:=rows(d)
				for id in ids.slice(page*PAGE,(page+1)*PAGE):
					if eligible(d,id): marked[id]=true
				return
			"clear":
				marked.clear()
				return
			"transfer":
				transfer(u)
				return
			"equip","move","lock","fav": return
	if key.begins_with("tab"):
		marked.clear()
		tab=int(key.right(1))
		if tab==3: clear_filter()
		page=0
		starred=false
		chosen=null
		return
	if key.begins_with("select:"):
		var ref:=key.substr(7)
		var id:Variant=int(ref) if ref.is_valid_int() else ref
		if multi:
			if marked.has(id): marked.erase(id)
			elif eligible(d,id): marked[id]=true
			else: u.notice("Dieser Stapel ist geschützt.")
		else: chosen=id
		return
	match key:
		"sort":
			sort_mode=(sort_mode+1)%3
			page=0
			chosen=null
			return
		"favonly":
			marked.clear()
			starred=not starred
			page=0
			chosen=null
			return
		"next","prev":
			page+=1 if key=="next" else -1
			chosen=null
			return
	if chosen==null: return
	if chosen is String:
		if key=="move":
			if E.move_stack(d,chosen,tab==4): chosen=null
		elif key=="equip" and tab!=4 and chosen=="echoash":
			if d.get("echoash",0)<12 or d.get("opal",0)<40:
				u.notice("Du brauchst 12 Echoasche und 40 Feueropale im Beutel.")
				return
			d.echoash-=12
			d.opal-=40
			d.runes+=1
			if d.echoash==0: chosen=null
			u.notice("Eine Rune · Auf der Rückseite steht dein Name.")
		elif key=="equip" and tab!=4 and chosen=="opal":
			if d.get("opal",0)<120 or d.get("runes",0)<1:
				u.notice("Du brauchst 120 Feueropale und eine Rune im Beutel.")
				return
			d.opal-=120
			d.runes-=1
			d.ward=d.get("ward",0)+1
			if d.opal==0: chosen=null
			u.notice("Schmiedesiegel geformt · Schützt vor Bruch.")
		elif key=="equip" and tab!=4 and chosen=="salt":
			if d.get("salt",0)<4 or d.get("fish",0)<2:
				u.notice("Du brauchst 4 Rosensalz und 2 Fische im Beutel.")
				return
			d.salt-=4
			d.fish-=2
			d.pots+=4
			if d.salt==0: chosen=null
			u.notice("Vier Heiltränke · Der Fisch war schon mal frischer.")
		elif key=="equip" and tab!=4 and chosen=="feather":
			if d.get("feather",0)<6 or d.get("resin",0)<4:
				u.notice("Du brauchst 6 Sturmfedern und 4 Baumharz im Beutel.")
				return
			d.feather-=6
			d.resin-=4
			d.books+=1
			if d.feather==0: chosen=null
			u.notice("Ein neues Technikbuch · Der Wind blättert schon vor.")
		elif key=="equip" and tab!=4:
			var action:String={"pots":"heal","books":"read","runes":"socket"}.get(chosen,"")
			if action!="": u.action(action)
	else:
		var t:Dictionary=d.gear.get(chosen,{})
		if t.is_empty(): return
		match key:
			"equip":
				if d.worn.get(t.slot)==t.id:
					E.remove(d,t.slot)
				else: E.equip(d,t.id)
				d.hp=mini(d.hp,u.model.stats(d).hp)
				u.music.sfx("armor")
			"lock":
				t.locked=not t.locked
				t.erase("autosell")
			"fav":
				t.fav=not t.fav
				t.erase("autosell")
			"move":
				if E.move_item(d,t.id): chosen=null
				else: u.notice("Erst ablegen oder Stapel entsperren")
	u.persist()

static func compact(n:int) -> String:
	if n>=1000000: return "%dM"%floori(n/1000000.0)
	if n>=1000: return "%dk"%floori(n/1000.0)
	return str(n)

static func sprite(u,pos:Vector2,kind:String,color:Color,family:int=0):
	if kind=="resin": color=Color("f48d28")
	if kind=="tin": color=Color("acc6eb")
	if kind=="copper": color=Color("df783e")
	if PIXELS.has(kind):
		var brush=A.new(u,pos,1)
		brush.scale_px=2
		var trim:Color=[u.gold,u.mint,Color("ff904f")][family]
		brush.stamp(-6,-5,PIXELS[kind],[u.ink,color.darkened(.5),color,trim,u.paper])
	elif kind=="weapon":
		var brush=A.new(u,pos+Vector2(-3,6),1)
		brush.weapon(0,0,u.d.job,0,-1,false,family,u.time)
	else: G.paint(u,kind,pos)

func draw(u):
	var d:Dictionary=u.d
	var x:int=u.mid-280
	var y:int=int(u.h/2)-149
	u.card(x,y,560,298,u.ink,Color("9c815b"))
	u.move(x,y)
	u.btn(10,5,125,35,"Filter aktiv" if filtered() else "Taschen","bag:filter",filtered() or filters)
	u.icon(514,5,"close","close",false,"",36)
	if filters:
		search.hide()
		draw_filters(u)
		return
	search.position=Vector2(x+141,y+6)
	search.show()
	u.btn(291,5,80,35,["Art","Seltenheit","Neueste"][sort_mode],"bag:sort")
	u.btn(377,5,45,35,"★","bag:favonly",starred)
	u.btn(428,5,80,35,"Abbruch" if multi else "Mehrfach","bag:multi",multi)
	for i in 5: u.btn(10+109*i,46,104,35,TABS[i],"bag:tab"+str(i),tab==i)
	var ids:=rows(d)
	var pages:=maxi(1,ceili(ids.size()/float(PAGE)))
	page=clampi(page,0,pages-1)
	var start:=page*PAGE
	if chosen==null or not ids.has(chosen):
		chosen=ids[start] if not ids.is_empty() else null
	var stats:Dictionary=u.model.stats(d)
	for i in PAGE:
		var xx:=10+(i%5)*54
		var yy:=88+int(i/5)*52
		if i+start>=ids.size():
			u.card(xx,yy,49,47,Color("222138"),Color("393851"))
			continue
		var id:Variant=ids[start+i]
		var t:Dictionary=d.gear.get(id,{})
		var tint:Color=E.COLORS[t.rarity] if not t.is_empty() else u.haze
		var active:bool=marked.has(id) if multi else is_same(id,chosen)
		u.card(xx,yy,49,47,tint.darkened(.64) if active else Color("26253f"),u.gold if active else tint.darkened(.26))
		# The canvas is already translated. Only pointer bounds need the screen offset.
		var pos:=Vector2(xx+24,yy+21)
		if not t.is_empty():
			sprite(u,pos,t.slot,tint,t.family)
			if d.worn.get(t.slot)==t.id: u.txt(xx+4,yy+42,"AN",9,u.mint)
			if t.get("autosell",false): u.txt(xx+3,yy+13,"AU",10,u.gold)
			if t.fav: u.txt(xx+4,yy+12,"★",11,u.gold)
			if t.locked: u.txt(xx+35,yy+12,"S",10,u.red)
			if t.count>1: u.center(xx+34,yy+42,compact(t.count),10,u.paper,26)
			elif t.plus: u.txt(xx+30,yy+42,"+"+str(t.plus),10,u.gold)
		else:
			sprite(u,pos,E.ICONS[id],u.mint)
			u.center(xx+24,yy+42,compact((d.vault if tab==4 else d)[id]),10,u.paper,45)
		u.box(xx+4,yy+2,41,2,tint)
		if multi and not eligible(d,id): u.box(xx+2,yy+4,45,41,Color("131326aa"))
		if active: u.box(xx+5,yy+44,39,2,u.gold)
		u.buttons.append([Rect2(u.offset+Vector2(xx,yy),Vector2(49,47)),"bag:select:"+str(id)])
	if page>0: u.btn(10,246,52,40,"‹","bag:prev")
	if page<pages-1: u.btn(223,246,52,40,"›","bag:next")
	u.center(143,256,"%d / %d    ·    %d Gold"%[page+1,pages,d.gold],12,u.gold,155)
	u.center(143,276,"ANG %d   DEF %d   LP %d"%[stats.atk,stats.defense,stats.hp],11,u.paper,156)
	if multi:
		draw_selection(u)
		return
	u.card(286,88,263,104,Color("25243d"))
	u.portrait(Vector2(327,173),d,1.52)
	if chosen==null:
		u.center(457,126,"Keine Treffer" if query!="" or starred or filtered() else "Noch leer",14,u.haze)
		u.center(457,151,"ANG %d   DEF %d   LP %d"%[stats.atk,stats.defense,stats.hp],11,u.paper,172)
	elif chosen is String:
		var count:int=(d.vault if tab==4 else d)[chosen]
		u.center(456,111,E.MATERIALS[chosen],15,u.gold)
		u.center(456,135,str(count)+" Stück",13,u.paper)
		var note:String="Im Lager" if tab==4 else {"echoash":"12 Asche + 40 Opale → 1 Rune","opal":"120 Opale + 1 Rune → 1 Siegel","salt":"4 Salz + 2 Fisch → 4 Tränke","feather":"6 Federn + 4 Harz → 1 Buch","resin":"Berufsbuch · Holzfällen","tin":"Bronzeguss im Zinngewölbe","silk":"Bei Frau Rei weben","copper":"Berufsbuch · Bergbau","ember":"Kō oder epische Beute","runes":"Für "+Routes.ARMS[d.job][d.weapon]+" · %d/3"%d.rune,"books":"+1 Technikpunkt","pots":"+45 % LP","wood":"Werkbank","ore":"Schmiede und Werkbank","crystals":"Bei Bao verarbeiten","ward":"Bruch wird Abstufung","anchor":"Schützt die Stufe"}.get(chosen,"Im Beutel")
		u.center(456,159,note,11,u.haze,173)
		u.btn(287,198,128,40,"Entnehmen" if tab==4 else "Einlagern","bag:move")
		if tab!=4 and chosen in ["pots","books","runes","feather","salt","opal","echoash"]:
			u.btn(421,198,127,40,{"pots":"Trinken","books":"Lesen","runes":"In Waffe","feather":"Buch binden","salt":"Einlegen","opal":"Siegel formen","echoash":"Rune prägen"}[chosen],"bag:equip",true)
	else:
		var t:Dictionary=d.gear[chosen]
		var worn:=E.current(d,t.slot)
		var is_worn:bool=worn.get("id")==t.id
		u.center(456,106,E.label(t,Routes.ARMS[d.job]),14,E.COLORS[t.rarity],176)
		var tag:String=E.RARITY[t.rarity]+" · "+E.SETS[t.family]+" · "+(E.WORDS[t.word] if t.get("word",0) else "%d/3 Runen"%t.rune)
		u.center(456,123,tag,11,u.haze,176)
		var v:=E.values(t)
		var delta:=E.compare(d,t)
		for j in 3:
			u.center(397+59*j,144,["ANG","DEF","LP"][j]+" "+str(v[j]),11,u.paper,57)
			u.center(397+59*j,159,"%+d"%delta[j],11,u.mint if delta[j]>0 else (u.red if delta[j]<0 else u.haze))
		u.center(456,181,"Angelegt" if is_worn else ("Δ mit Set · "+E.label(worn,Routes.ARMS[d.job]) if worn else "Freier Platz"),10,u.haze,177)
		if t.count>1: u.center(326,186,"×%d"%t.count,10,u.haze,72)
		if tab!=4 and (not is_worn or t.slot not in ["weapon","armor"]):
			u.btn(287,198,74,40,"Ablegen" if is_worn else "Anlegen","bag:equip",true)
		elif is_worn: u.center(324,222,"Aktiv",12,u.mint)
		if not is_worn:
			u.btn(287 if tab==4 else 365,198,145 if tab==4 else 67,40,"Zurückholen" if tab==4 else "Lagern","bag:move")
		u.btn(436,198,72,40,"Entsperren" if t.locked else "Sperren","bag:lock",t.locked)
		u.btn(512,198,37,40,"★" if t.fav else "☆","bag:fav",t.fav)
	u.btn(287,246,83,40,"Attribute","attributes")
	u.btn(375,246,83,40,"Schmiede","forge")
	u.btn(463,246,85,40,"Fähigkeiten","tech")
	u.move(0,0)
