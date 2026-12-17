extends "res://src/ui.gd"

var bg=preload("res://src/scenery.gd").new()
var music=preload("res://src/music.gd").new()
var autosave=0.0
var paused=false
var mine_cd=0.0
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
	if not model.save(slot,d):
		notice("Speicherfehler · Bitte freien Speicher prüfen")
		return false
	return true
func _notification(what):
	if not is_node_ready(): return
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			if not paused:
				paused=persist()
		NOTIFICATION_APPLICATION_RESUMED:
			if paused and screen=="world" and not lab:
				report=model.resume(slot,d)
				if report!="":
					travel(d.zone)
					panel="report"
			paused=false
		NOTIFICATION_WM_GO_BACK_REQUEST:
			if edit.has_focus(): edit.release_focus()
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
	vein=-1
	pending_side=0
	selection=-1
	d.zone=zone
	d.visited=int(d.get("visited",1)) | (1<<zone)
	field.setup(d,model,spawn)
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
	buttons.clear()
	ttl=0
	if key not in ["upgrade","skill","jump","block","heal","dig"] and not key.begins_with("adm:forge"):
		music.sfx(key)
	if key in ["west","east"]:
		walk_gate(-1 if key=="west" else 1)
		return
	if key.begins_with("vein"):
		vein=int(key.right(1))
		pending_side=0
		field.stop()
		field.nav.walk(Vector2(Routes.VEINS[vein],0))
		return
	if key.begins_with("pick"):
		selection=int(key.substr(4))
		return
	if key=="use":
		use_item()
		return
	if key.begins_with("make"):
		var tier=int(key.right(1))
		if Routes.craft(d,tier):
			notice(Routes.ARMS[d.job][tier]+" angelegt")
			music.sfx("forge_ok")
			persist()
		else:
			music.sfx("denied")
			notice("Kō zuerst besiegen" if tier==2 and not d.boss else "Material fehlt oder bereits im Beutel")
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
		if d.armors & (1<<a): d.armor=a
		else: notice("Noch nicht gefunden")
		return
	if key.begins_with("go"):
		var dest=int(key.right(1))
		if abs(Routes.ORDER.find(dest)-Routes.ORDER.find(d.zone))<=1 or d.get("visited",1)&(1<<dest):
			travel(dest)
			panel=""
			persist()
		else: notice("Folge zuerst den Toren am Gebietsrand.")
		return
	match key:
		"title": screen="title"
		"slots":
			if lab: leave()
			if not persist(): return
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
				d=d.duplicate(true)
				admin=preload("res://src/admin.gd").new()
				lab=true
				field.setup(d,model,field.pos.x)
			panel="admin"
		"leave_lab":
			if lab: leave()
		"close": panel=""
		"menu","settings","bag","quest","forge","map","mine","automation": panel=key
		"mute": muted=not muted; options()
		"eco": eco=not eco; options()
		"save":
			if persist(): notice("Reise gespeichert")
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
		"again":
			field.boss_spawn()
			field.pos=Vector2(812,0)
			panel=""
		"jump":
			field.jump()
			music.sfx("jump" if field.nav.airborne else "denied")
		"block":
			field.block()
			music.sfx("block" if field.state=="block" else "denied")
		"skill": field.special()
		"upgrade":
			var before=[d.plus,d.smith]
			notice(model.forge(d))
			forge_sound(before)
			persist()
		"buy":
			if d.gold>=5: d.gold-=5; d.pots+=1
			else: notice("Zu wenig Gold")
		"workshop":
			if not d.workshop and d.gold>=60: d.gold-=60; d.workshop=1
			elif not d.workshop: notice("Zu wenig Gold")
		"dig":
			if d.zone==4:
				var nearest=0
				for i in 3:
					if abs(field.pos.x-Routes.VEINS[i])<abs(field.pos.x-Routes.VEINS[nearest]): nearest=i
				action("vein"+str(nearest))
		"socket":
			if d.runes and d.rune<3: d.rune+=1; d.runes-=1
			else: notice("Keine Rune oder Sockel voll")
		"train":
			if d.points>0 and d.skill<10: d.points-=1; d.skill+=1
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
			vein=-1
			pending_side=0
			if world_pos.x<=45 and Routes.next(d.zone,-1)>=0: walk_gate(-1)
			elif world_pos.x>=1055 and Routes.next(d.zone,1)>=0: walk_gate(1)
			else: field.tap(world_pos)
func _process(delta):
	if paused: return
	time+=delta
	ttl-=delta
	fade-=delta
	mine_cd-=delta
	bg.visible=screen=="world"
	if bg.visible:
		if panel=="":
			var kills=d.kills
			var state=field.state
			var level=d.level
			var pots=d.pots
			field.tick(delta*speed)
			if level<d.level: music.sfx("level")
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
			if field.message!="":
				notice(field.message)
				field.message=""
			if d.workshop: d.ore+=int((d.played+delta)/60)-int(d.played/60)
			d.played+=delta
			cam=lerpf(cam,clampf(field.pos.x-w*.42,0,maxi(0,1100-w)),1-exp(-delta*8))
		autosave+=delta
		if autosave>12 and not lab: persist()
		bg.zone=d.zone
		bg.w=w
		bg.h=h
		bg.cam=round(cam)
		bg.t=time
		bg.queue_redraw()
	queue_redraw()
func _draw():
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
	vein=-1
	pending_side=side
	field.stop()
	field.nav.walk(Vector2(12 if side<0 else 1088,0))

func check_path():
	if field.state in ["dead","respawn"]:
		pending_side=0
		return
	if field.pos.y!=0: return
	var side=-1 if field.pos.x<=34 else (1 if field.pos.x>=1066 else 0)
	if side!=0 and (pending_side==side or field.target.is_empty()):
		var dest=Routes.next(d.zone,side)
		if dest>=0:
			travel(dest,1000 if side<0 else 100)
			field.dir=side
			music.sfx("gate")
			persist()
			return
	if d.zone==4 and vein>=0 and abs(field.pos.x-Routes.VEINS[vein])<6:
		if mine_cd<=0:
			notice(Routes.mine(d,vein))
			mine_cd=1.25
			music.sfx("dig")
			field.effects.append({"pos":field.pos-Vector2(0,54),"text":"+ Erz","color":mint,"life":.75})
		else: notice("Noch %.1f s"%mine_cd)
		vein=-1

func forge_sound(before):
	music.sfx("denied" if d.smith==before[1] else ("forge_ok" if d.plus>before[0] else "forge_fail"))
func use_item():
	match selection:
		0,1,2:
			if d.weapons & (1<<selection): d.weapon=selection
			else: notice("Bei Bao schmieden"); return
		3,4,5:
			if d.armors & (1<<(selection-3)): d.armor=selection-3
			else: notice("Noch nicht gefunden"); return
		6: d.helm=not d.helm
		7: d.cape=not d.cape
		8: action("socket"); return
		9: action("read"); return
		10: action("heal"); return
		11: action("train"); return
		_: return
	music.sfx("armor")
	persist()
