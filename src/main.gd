extends "res://src/ui.gd"

var bg=preload("res://src/scenery.gd").new()
var music=preload("res://src/music.gd").new()
var autosave=0.0
var hinted:=false
var paused=false
var to_pond := false
var wood_target: int = -1
var original={}
var vein=-1
var foot_time=0.0
var pending_side=0
var quitting=false
func finish():
	if quitting: return
	quitting=true
	music.shutdown()
	await get_tree().create_timer(.3).timeout
	get_tree().quit()

var config=ConfigFile.new()
func _ready():
	add_child(bg)
	bg.z_index=-1
	bg.hide()
	add_child(music)
	config.load("user://options.cfg")
	muted=config.get_value("audio","off",false)
	eco=config.get_value("display","eco",false)
	music.start()
	options()
	pack.init(self)
	add_child(edit)
	edit.max_length=13
	edit.placeholder_text="Dein Name"
	edit.size=Vector2(174,35)
	edit.add_theme_font_size_override("font_size",14)
	edit.hide()
	edit.text_submitted.connect(func(_s): edit.release_focus())
	get_tree().auto_accept_quit=false
	layout()
	get_viewport().size_changed.connect(layout)
func options():
	Engine.max_fps=30 if eco else 60
	music.mute(muted)
	config.set_value("audio","off",muted)
	config.set_value("display","eco",eco)
	config.save("user://options.cfg")
func layout():
	var size=get_viewport_rect().size
	w=int(size.x)
	h=int(size.y)
	mid=int(w/2)
	if OS.has_feature("android"):
		var r=DisplayServer.get_display_safe_area()
		var res=DisplayServer.screen_get_size()
		if res.x>0: pad=clampi(ceilf(maxi(r.position.x,res.x-r.end.x)*float(w)/res.x)+6,8,50)
	edit.position=Vector2(mid-264,int(h/2)-104)
func persist():
	if screen!="world" or lab: return true
	autosave=0
	if field.guardian.get("challenge",false): d.at_gate=true
	else: d.erase("at_gate")
	if gathering.job.is_empty(): d.erase("order")
	else: d.order={"job":gathering.job,"node":gathering.node_id}
	if not model.save(slot,d):
		notice("Speicherfehler · Bitte freien Speicher prüfen")
		return false
	return true
func _notification(what):
	if not is_node_ready(): return
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			if not paused:
				paused=true
				persist()
		NOTIFICATION_APPLICATION_RESUMED:
			if paused and screen=="world" and not lab:
				report=model.resume(slot,d)
				if report!="":
					travel(d.zone)
					panel="report"
			paused=false
		NOTIFICATION_WM_GO_BACK_REQUEST:
			if pack.search.has_focus(): pack.search.release_focus()
			elif edit.has_focus(): edit.release_focus()
			elif panel!="": panel=""
			elif screen=="title": finish()
			elif screen=="world": panel="menu"
			else: action("title" if screen=="slots" else "slots")
		NOTIFICATION_WM_CLOSE_REQUEST:
			if persist(): finish()
func notice(s):
	flash=s
	ttl=2.7
func travel(zone,spawn=103):
	stop_gather()
	pending_side=0
	Gear.migrate(d)
	d.zone=zone
	d.visited=int(d.get("visited",1)) | (1<<zone)
	field.setup(d,model,spawn)
	if d.get("bell",false) and not d.has("echo"): d.echo=1
	sync_village()
	music.set_zone(zone)
	cam=clampf(spawn-w*.42,0,maxi(0,1100-w))
	fade=.24
func enter():
	screen="world"
	edit.hide()
	travel(d.zone)
	if report!="": panel="report"
	elif d.played<1: notice("← Sternmine      ·      Yuna wartet      ·      Bambuspfad →")
func leave():
	d=original
	original={}
	field.invincible=false
	lab=false
	speed=1.0
	travel(d.zone)
	panel=""
	notice("Original wieder aktiv")
func action(key):
	var confirmed:=bench_confirm
	bench_confirm=false
	if key!="gather_beat": buttons.clear()
	ttl=0
	if key not in ["bench_upgrade","art:temper","upgrade","skill","jump","block","heal","dig","gather_beat"] and not key.begins_with("adm:forge"):
		music.sfx(key)
	if key=="rain_bell" and d.zone==Routes.RAIN and panel=="":
		var message:=Rain.ring(d,village.weather)
		if d.get("rain_chord",0)>0: music.sfx("gate")
		persist()
		notice(message)
		return
	if key=="heron" and d.zone==Routes.FORD and panel=="":
		panel="heron"
		return
	if key=="weave" and panel=="heron":
		if Ford.weave(d):
			music.sfx("loot_rare")
			persist()
		else: notice("24 Schilfseide aus dem Schilfbogen nötig")
		return
	if key=="show_fish" and panel=="heron":
		if Ford.claim(d):
			music.sfx("loot_rare")
			persist()
		return
	if key.begins_with("gate:"):
		if screen!="world" or d.zone!=3 or not field.guardian.is_empty() or field.state in ["dead","respawn"]: return
		if key=="gate:open" and panel=="":
			gate.choice=-1
			gate.potion_limit=-1
			panel="gate"
		elif panel=="gate":
			var choice:String=key.substr(5)
			if choice in ["0","1","2","3","4"]: gate.choice=int(choice)
			elif choice=="potion" and d.auto and d.pots>0 and gate.choice in range(5): gate.cycle_limit(d)
			elif choice=="enter" and gate.choice in range(5):
				field.challenge(gate.choice,gate.potion_limit)
				persist()
				pending_side=0
				panel=""
				music.sfx("gate")
		return
	if key.begins_with("puk:"):
		puk.action(self,key.substr(4))
		return
	if key.begins_with("live:"):
		village.action(self,key.substr(5))
		return
	if key=="tech":
		book.open(d)
		panel="tech"
		return
	if panel=="tech" and key.begins_with("tech:"):
		book.handle(self,key.substr(5))
		return
	if key.begins_with("cast:") and panel=="":
		var id:=int(key.substr(5))
		if id in d.bar: field.special(id)
		return
	if key=="forge":
		artisan.open(d,pack.chosen if panel=="bag" and pack.chosen is int else 0)
		var known:bool=d.get("moon_pattern",false)
		artisan.discover(d,bg.sky.night>0.75 and not Routes.underground(d.zone))
		if not known and d.get("moon_pattern",false):
			artisan.message="Mondmuster entdeckt · Schau in die Rezepte"
			persist()
		panel="forge"
		return
	if panel=="forge" and key.begins_with("art:"):
		var known:bool=d.get("moon_pattern",false)
		artisan.action(self,key.trim_prefix("art:"))
		artisan.discover(d,bg.sky.night>0.75 and not Routes.underground(d.zone))
		if not known and d.get("moon_pattern",false):
			artisan.message+=" · Mondmuster entdeckt"
			persist()
		return
	if key=="foundry" and d.zone==Routes.VAULT and panel=="":
		panel="foundry"
		return
	if key=="cast_bronze" and panel=="foundry":
		if Routes.cast(d):
			music.sfx("forge_ok")
			persist()
		else: notice("Prüfe Bergbaulevel und Vorräte im Beutel.")
		return
	if key=="smelt" and panel=="professions" and profession_tab=="mining":
		if Routes.smelt(d):
			music.sfx("forge_ok")
			if persist(): notice("2 Morgenkupfer → 10 Erz")
		else:
			music.sfx("denied")
			notice("Du brauchst 2 Morgenkupfer.")
		return
	if key=="tools":
		panel="tools"
		return
	if key.begins_with("bench_") and panel=="tools":
		var info:String=""
		var old_plus:int=Bench.active(d,profession_tab).get("plus",0)
		var before:int=d.smith
		if key=="bench_upgrade" and old_plus in range(4,9) and d.get("tool_guard","")=="" and not confirmed:
			bench_confirm=true
			notice("Bei Bruch gehen Werkzeug und Rune verloren.")
			return
		match key:
			"bench_craft": info=Bench.craft(d,profession_tab,model.rng)
			"bench_wind","bench_yield": info=Bench.socket(d,profession_tab,1 if key=="bench_wind" else 2)
			"bench_upgrade": info=Bench.upgrade(d,profession_tab,model)
			"bench_ward","bench_anchor":
				var guard:String=key.trim_prefix("bench_")
				if d.get("tool_guard","")==guard: d.tool_guard=""
				elif d.get(guard,0)>0: d.tool_guard=guard
				else: info="Schutz gibt es in Angelschätzen"
		if info!="":
			notice(info)
			if key=="bench_upgrade":
				music.sfx("denied" if before==d.smith else "forge_ok" if Bench.active(d,profession_tab).get("plus",0)>old_plus else "forge_fail")
		if gathering.job==profession_tab: gathering.retime(d)
		persist()
		return
	if key=="attributes":
		panel="attributes"
		attribute_pick=-1
		return
	if key.begins_with("stat_"):
		attribute_pick=int(key.right(1))
		return
	if key=="assign":
		if model.assign(d,attribute_pick):
			attribute_pick=-1
			music.sfx("level")
			persist()
		return
	if key=="pond" and screen=="world" and Routes.fishing_site(d.zone)!="":
		if Routes.entry(d,d.zone)!="":
			notice(Routes.entry(d,d.zone))
			return
		stop_gather()
		to_pond=true
		pending_side=0
		panel=""
		field.stop()
		field.nav.walk(Vector2(Routes.AREAS[d.zone].pier,0))
		return
	if key in ["bait","depth"]:
		d[key]=(int(d.get(key,0))+1)%3
		persist()
		return
	if key=="brew" and panel=="professions" and profession_tab=="woodcutting":
		if Routes.brew(d):
			if persist(): notice("4 Harz und 1 Fisch → 3 Heiltränke")
		else: notice("Du brauchst 4 Baumharz und 1 Fisch im Beutel.")
		return
	if key in Routes.BRANCH_KEYS and d.get("zone",-1) in [0,1,2] and key==Routes.BRANCH_KEYS[d.zone] and field.state not in ["dead","respawn"]:
		var reason:=Routes.entry(d,Routes.AREAS[d.zone].upper)
		if reason!="":
			notice(reason+(" · Übe am Dorfteich" if d.zone!=0 else " · Übe an den Obstbäumen"))
			return
		stop_gather()
		pending_side=0
		field.stop()
		field.nav.walk(Routes.branch(d.zone))
		return
	if key=="shaft" and d.zone==4:
		var reason:=Routes.entry(d,Routes.GORGE)
		if reason!="":
			notice(reason)
			return
		stop_gather()
		pending_side=0
		field.stop()
		field.nav.walk(Routes.SHAFT)
		return
	if key in ["west","east"]:
		walk_gate(-1 if key=="west" else 1)
		return
	if key.begins_with("vein") or key.begins_with("wood_node"):
		var mining: bool = key.begins_with("vein")
		var node:String=key.trim_prefix("vein" if mining else "wood_node")
		if screen!="world" or not node.is_valid_int() or str(int(node))!=node: return
		if not mining and not Routes.can_chop(d,node): return
		var index:=int(node)
		var nodes: Array = Routes.VEINS if mining else WOOD_NODES
		if index < 0 or index >= nodes.size(): return
		if mining:
			var reason:=Routes.barrier(d,index)
			if reason!="":
				notice(reason)
				music.sfx("denied")
				return
		stop_gather()
		vein = index if mining else -1
		wood_target = index if not mining else -1
		pending_side=0
		field.stop()
		field.nav.walk(Vector2(nodes[index]-(0 if mining else CHOP_DISTANCE),0))
		return
	if key.begins_with("talent:"):
		var parts: PackedStringArray = key.split(":")
		if parts.size() == 3 and gathering.spend_talent(d,parts[1],parts[2]):
			notice("Berufstalent verbessert")
			music.sfx("level")
			persist()
		else: notice("Kein Talentpunkt verfügbar oder Rang erreicht")
		return
	if key.begins_with("beast:"):
		if panel=="bestiary":
			bestiary_index=BeastTabs.select(bestiary_index,key.substr(6),model.BESTIARY_IDS.size())
		return
	if key=="bag":
		pack.open(d)
		panel="bag"
		return
	if key.begins_with("bag:") and panel=="bag":
		pack.command(self,key.trim_prefix("bag:"))
		return
	if key.begins_with("make"):
		var tier=int(key.right(1))
		if Routes.craft(d,tier,model.rng):
			d.hp=mini(d.hp,model.stats(d).hp)
			artisan.open(d)
			artisan.burst=time
			artisan.message=Routes.ARMS[d.job][tier]+" angelegt"
			music.sfx("forge_ok")
			persist()
		else:
			music.sfx("denied")
			artisan.message="Kō zuerst besiegen" if tier==2 and not d.boss else "Material fehlt oder bereits im Beutel"
		return
	if key.begins_with("adm:"):
		if lab:
			var before=[d.plus,d.smith]
			admin.action(self,key.substr(4))
			if key.begins_with("adm:forge"): forge_sound(before)
		return
	if key.begins_with("slot") and key!="slots":
		slot=int(key.right(1))
		d=slots[slot-1]
		if d.is_empty():
			d=model.fresh("",0)
			screen="create"
			edit.text=""
			edit.show()
		else:
			report=model.resume(slot,d)
			enter()
		return
	if key.begins_with("job"):
		d.job=int(key.right(1))
		return
	if key.begins_with("armor"):
		var a=int(key.right(1))
		var target:=Gear.find_family(d,"armor",a)
		if target and Gear.equip(d,target.id): persist()
		else: notice("Noch nicht gefunden")
		return
	if key.begins_with("go"):
		var dest=int(key.substr(2))
		if Routes.map_allowed(d,dest):
			travel(dest)
			panel=""
			persist()
		else:
			var reason:=Routes.entry(d,dest)
			notice(reason if Routes.AREAS.has(dest) and reason!="" and (d.get("visited",1)&(1<<dest))!=0 else "Folge zuerst den Toren am Gebietsrand.")
		return
	match key:
		"title": screen="title"
		"slots":
			if lab: leave()
			if not persist(): return
			stop_gather()
			music.set_zone(-1)
			panel=""
			edit.hide()
			screen="slots"
			slots=[model.load_slot(1),model.load_slot(2),model.load_slot(3)]
		"begin":
			d.nick=edit.text.strip_edges()
			if d.nick=="": notice("Gib deiner Figur einen Namen."); return
			d.hp=model.stats(d).hp
			if not model.save(slot,d): notice("Speichern fehlgeschlagen"); return
			report=""
			enter()
		"female": d.female=not d.female
		"face","skin","hair","color","eyes": d[key]=(d[key]+1)%4
		"admin":
			if not allow_lab: return
			if not lab:
				if not persist(): return
				original=d
				stop_gather()
				d=d.duplicate(true)
				admin=preload("res://src/admin.gd").new()
				lab=true
				field.setup(d,model,field.pos.x)
			panel="admin"
		"leave_lab":
			if lab: leave()
		"close": panel=""
		"map":
			village.open_map(d)
			panel="map"
		"bestiary":
			bestiary_index=0
			for id in model.BESTIARY_IDS.size():
				if model.HABITATS[id]==d.zone and d.bestiary[id]>0:
					bestiary_index=id
					break
			panel=key
		"menu","settings","quest","mine","automation","professions": panel=key
		"gather_beat":
			if gathering.attempt_timing():
				music.sfx("timing_hit")
		"gather_stop": stop_gather()
		"gather_mine": profession_tab="mining"
		"gather_fish": profession_tab="fishing"
		"fish_book": panel="fish_book"
		"ridge_book":
			profession_tab="woodcutting"
			panel="professions"
		"gather_wood": profession_tab="woodcutting"
		"mute": muted=not muted; options()
		"eco": eco=not eco; options()
		"save":
			if persist(): notice("Reise gespeichert")
		"rotate_skills":
			d.rotate_skills=not d.get("rotate_skills",false)
			d.next_skill=0
			persist()
		"auto","auto_skill","avoid_boss":
			d[key]=not d[key]
			if key=="auto" and not d.auto: field.stop()
			persist()
		"threshold": d.threshold=[0,20,35,50,75][([0,20,35,50,75].find(d.threshold)+1)%5]
		"priority": d.priority=(d.priority+1)%3
		"heal":
			var before=d.pots
			field.heal()
			music.sfx("heal" if d.pots<before else "denied")
		"jump":
			stop_gather()
			field.jump()
			music.sfx("jump" if field.nav.airborne else "denied")
		"block":
			field.block()
			music.sfx("block" if field.state=="block" else "denied")
		"skill": field.special()
		"ward","anchor":
			artisan.confirm=false
			artisan.message=""
			if d.get("guard","")==key: d.guard=""
			elif d.get(key,0)>0: d.guard=key
			else: artisan.message="Schutz findest du in Angelschätzen"
		"upgrade":
			var before=[d.plus,d.smith]
			notice(model.forge(d))
			d.hp=mini(d.hp,model.stats(d).hp)
			if d.get("tool_guard","")!="" and d.get(d.tool_guard,0)==0: d.tool_guard=""
			forge_sound(before)
			persist()
		"buy":
			if d.gold>=5: d.gold-=5; d.pots+=1
			else: notice("Zu wenig Gold")
		"workshop":
			if not d.workshop and d.gold>=60: d.gold-=60; d.workshop=1
			elif not d.workshop: notice("Zu wenig Gold")
		"dig":
			if Routes.underground(d.zone):
				var nearest:int=Routes.nodes(d.zone)[0]
				for i in Routes.nodes(d.zone):
					if abs(field.pos.x-Routes.VEINS[i])<abs(field.pos.x-Routes.VEINS[nearest]): nearest=i
				action("vein"+str(nearest))
		"socket":
			if Gear.current(d,"weapon").get("locked",false): notice("Waffe ist gesperrt")
			elif d.runes and d.rune<3:
				d.rune+=1
				d.runes-=1
				Gear.sync_weapon(d)
				notice("Rune eingesetzt · Angriff +2")
			else: notice("Keine Rune oder Sockel voll")
		"train":
			if d.points>0 and d.skill<10:
				d.points-=1
				d.skill+=1
				persist()
			else: notice("Punkte fehlen oder Technik auf Rang 10")
		"read":
			if d.books>0: d.books-=1; d.points+=1
			else: notice("Kein Buch im Beutel")
		"claim":
			if [d.kills>=5,d.plus>=1,d.boss,false][d.quest]:
				d.quest+=1
				d.gold+=40*d.quest
				notice("+%d Gold"%(40*d.quest))
				music.sfx("loot")
				persist()
			else: notice("Der Auftrag läuft noch.")
		"bell":
			if field.pos.distance_to(Vector2(600,-68))<54:
				d.bell=true
				d.echo=maxi(1,d.get("echo",0))
				persist()
				notice("… Der Ton war schneller als deine Hand.   /   Notiz 01")
				music.sfx("loot")
			else: field.tap(Vector2(600,-68))
func _unhandled_input(e):
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		for i in range(buttons.size()-1,-1,-1):
			if buttons[i][0].has_point(e.position):
				action(buttons[i][1])
				return
		if screen=="world" and panel=="":
			var world_pos=e.position+Vector2(cam,78-h)
			stop_gather()
			pending_side=0
			if world_pos.x<=45 and Routes.next(d.zone,-1)>=0: walk_gate(-1)
			elif world_pos.x>=1055 and Routes.next(d.zone,1)>=0: walk_gate(1)
			else: field.tap(world_pos)
func sync_village():
	var clock:float=d.played+(admin.offset if lab else 0.0)
	bg.sky.update(clock,Routes.style(d.zone),admin.forecast if lab else -1)
	village.sync(clock,bg.sky)

func _process(delta):
	if paused: return
	time+=delta
	ttl-=delta
	fade-=delta
	bg.visible=screen=="world"
	if bg.visible:
		if panel=="":
			var kills=d.kills
			var state=field.state
			var level=d.level
			var rare: int = field.rare_drop_serial
			var pots=d.pots
			field.tick(delta*speed)
			if field.victory:
				field.victory=false
				persist()
			if level<d.level:
				music.sfx("level")
				if level==1: notice("Stufe 2 · Im Beutel kannst du deinen ersten Attributpunkt vergeben.")
			if field.rare_drop_serial!=rare: music.sfx("loot_rare")
			elif kills<d.kills: music.sfx("loot")
			if pots>d.pots: music.sfx("heal")
			if state!=field.state:
				var event={"attack":"attack"+str(d.job),"skill":"skill"+str(d.job),"dead":"death"}.get(field.state,field.state)
				if event not in ["idle","run","climb","jump","block"]: music.sfx(event)
			foot_time-=delta
			if field.state in ["run","climb"] and foot_time<=0:
				music.sfx("step" if field.state=="run" else "ladder")
				foot_time=.28
			check_path()
			if not gathering.job.is_empty() and not hinted and not lab:
				hinted=true
				if not config.get_value("display","timing_hint",false):
					config.set_value("display","timing_hint",true)
					config.save("user://options.cfg")
					notice("Bei Gold auf Figur oder Balken tippen · Weglaufen beendet")
			advance_gather(delta*speed)
			music.combat(field.target.get("id",-1))
			if field.message!="":
				notice(field.message)
				field.message=""
			if d.workshop: d.ore+=int((d.played+delta)/60)-int(d.played/60)
			d.played+=delta
			cam=lerpf(cam,clampf(field.pos.x-w*.42,0,maxi(0,1100-w)),1-exp(-delta*8))
		autosave+=delta
		if autosave>12 and not lab: persist()
		bg.area=d.zone
		bg.zone=Routes.style(d.zone)
		bg.w=w
		bg.h=h
		bg.cam=round(cam)
		bg.t=time
		bg.eco=eco
		if lab and admin.fast and panel=="":
			admin.offset+=11.0*delta
		sync_village()
		bg.sky.wind+=delta*(bg.sky.weather.x*24+bg.sky.weather.y*8)
		bg.queue_redraw()
	queue_redraw()
func _draw():
	if panel!="bag" and pack.search.visible: pack.search.hide()
	move(0,0)
	buttons.clear()
	if screen!="world": backdrop()
	match screen:
		"title": title()
		"slots": select()
		"create": create()
		"world": world()
	if panel!="":
		buttons.clear()
		dialog()
	if ttl>0:
		var y=64 if panel=="" and screen=="world" else h-32
		var length=clampf(font.get_string_size(flash,0,-1,12).x+30,135,w-24)
		card(mid-length/2,y,length,25,ink,gold)
		center(mid,y+17,flash,12,gold,length-10)
	if fade>0: box(0,0,w,h,Color(0.08,0.06,0.15,fade*3))

func walk_gate(side):
	if Routes.next(d.zone,side)<0 or field.state in ["dead","respawn"]: return
	stop_gather()
	pending_side=side
	field.stop()
	field.nav.walk(Vector2(12 if side<0 else 1088,0))

func check_path():
	if field.state in ["dead","respawn"]:
		stop_gather()
		pending_side=0
		return
	if d.zone in [0,1,2] and field.target.is_empty() and not field.nav.airborne and field.pos.distance_to(Routes.branch(d.zone))<9:
		var upper:int=Routes.AREAS[d.zone].upper
		var reason:=Routes.entry(d,upper)
		if reason!="":
			field.nav.walk(Routes.branch(d.zone)+Vector2(30,0))
			notice(reason)
			return
		travel(upper,115)
		music.sfx("gate")
		persist()
		return
	if d.zone==4 and not field.nav.airborne and field.pos.distance_to(Routes.SHAFT)<9:
		var dest:int=Routes.AREAS[d.zone].upper
		var reason:=Routes.entry(d,dest)
		if reason!="":
			field.nav.walk(Vector2(598,-68))
			notice(reason)
			return
		travel(dest,986)
		music.sfx("gate")
		persist()
		return
	if field.pos.y!=0: return
	var side=-1 if field.pos.x<=34 else (1 if field.pos.x>=1066 else 0)
	if side!=0 and (pending_side==side or field.target.is_empty()):
		var dest=Routes.next(d.zone,side)
		if dest>=0:
			if dest in [Routes.VAULT,Routes.SALT] and Routes.entry(d,dest)!="":
				notice(Routes.entry(d,dest))
				pending_side=0
				field.nav.walk(Vector2(82 if side<0 else 1018,0))
				return
			var arrival:int=1000 if side<0 else 100
			if (d.zone==Routes.FORD and dest==1) or (d.zone==Routes.RIDGE and dest==0): arrival=363
			if d.zone==Routes.RAIN and side<0: arrival=280
			if d.zone==Routes.GORGE and dest==4: arrival=566
			travel(dest,arrival)
			field.dir=side
			music.sfx("gate")
			persist()
			return
	if to_pond and Routes.fishing_site(d.zone)!="" and not field.nav.walking and abs(field.pos.x-Routes.AREAS[d.zone].pier)<6:
		field.stop()
		field.dir=1
		gathering.start(d,"fishing",Routes.fishing_site(d.zone))
		to_pond=false
		music.sfx("cast")
	if Routes.underground(d.zone) and vein>=0 and not field.nav.walking and abs(field.pos.x-Routes.VEINS[vein])<6:
		field.stop()
		gathering.start(d,"mining",str(vein))
		vein=-1
	if wood_target in Routes.trees(d.zone) and not field.nav.walking and abs(field.pos.x-(WOOD_NODES[wood_target]-CHOP_DISTANCE))<6:
		field.stop()
		field.dir=1
		gathering.start(d,"woodcutting",str(wood_target))
		wood_target=-1

func stop_gather() -> void:
	gathering.stop()
	to_pond=false
	vein=-1
	wood_target=-1

func advance_gather(delta:float) -> void:
	if gathering.job.is_empty(): return
	if field.state in ["dead","respawn","run","jump","climb"]:
		stop_gather()
		return
	if gathering.job=="woodcutting" and not Routes.can_chop(d,gathering.node_id):
		stop_gather()
		return
	if gathering.job=="mining" and int(gathering.node_id)>=Routes.COPPER:
		var reason:=Routes.barrier(d,int(gathering.node_id))
		if reason!="":
			stop_gather()
			notice(reason)
			return
	var result: Dictionary = gathering.advance(d,delta)
	if result.is_empty(): return
	var say: String
	if result.job=="fishing":
		say=Fish.land(d,result,model.rng)
		music.sfx("catch")
		field.effects.append({"pos":field.pos+Vector2(45,-25),"text":say,"color":gold,"life":1.25})
		return
	if result.job=="mining" and int(result.node_id)>=Routes.COPPER:
		say=Routes.regional_ore(d,result.amount,int(result.node_id))
	elif result.job=="mining":
		var previous_ore: int = d.ore
		var previous_crystals: int = d.crystals
		Routes.mine(d,int(result.node_id))
		d.ore+=int(result.extra)
		say="+%d Erz"%(d.ore-previous_ore)
		if d.crystals>previous_crystals: say+=" · Splitter"
	else:
		say=Routes.timber(d,result)
	music.sfx("chop" if result.job=="woodcutting" else "dig")
	field.effects.append({"pos":field.pos+Vector2(32,-19),"text":say,"color":mint,"life":.75})

func forge_sound(before):
	music.sfx("denied" if d.smith==before[1] else ("forge_ok" if d.plus>before[0] else "forge_fail"))
