extends "res://src/ui.gd"

var bg=preload("res://src/scenery.gd").new()
var music=preload("res://src/music.gd").new()
var autosave=0.0
var paused=false
var mine_cd=0.0
var original={}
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
			elif screen=="title": get_tree().quit()
			elif screen=="world": panel="menu"
			else: action("title" if screen=="slots" else "slots")
		NOTIFICATION_WM_CLOSE_REQUEST:
			if persist(): get_tree().quit()
func notice(s):
	flash=s
	ttl=2.7
func travel(zone):
	d.zone=zone
	d.visited=int(d.get("visited",1)) | (1<<zone)
	field.setup(d,model,80)
	music.set_zone(zone)
	cam=0
	fade=.24
func enter():
	screen="world"
	edit.hide()
	travel(d.zone)
	if report!="": panel="report"
	elif d.played<1: notice("Tippe auf Yuna oder wähle „Zum Pfad“.")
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
	music.sfx("click")
	if key.begins_with("adm:"):
		if lab: admin.action(self,key.substr(4))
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
		if abs(dest-d.zone)<=1 or d.get("visited",1)&(1<<dest):
			travel(dest)
			panel=""
			persist()
		else: notice("Besuche zuerst "+zones[dest-1])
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
		"heal": field.heal()
		"again":
			field.boss_spawn()
			field.pos=Vector2(812,0)
			panel=""
		"jump": field.jump()
		"block": field.block()
		"skill": field.special(); music.sfx("skill")
		"upgrade":
			notice(model.forge(d))
			music.sfx("forge")
			persist()
		"buy":
			if d.gold>=5: d.gold-=5; d.pots+=1
			else: notice("Zu wenig Gold")
		"workshop":
			if not d.workshop and d.gold>=60: d.gold-=60; d.workshop=1
			elif not d.workshop: notice("Zu wenig Gold")
		"dig":
			if mine_cd<=0:
				d.mining+=1
				d.ore+=1+mini(3,int(d.mining/20))
				mine_cd=1.5
				music.sfx("forge")
			else: notice("Noch %.1f s"%mine_cd)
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
			field.tap(e.position+Vector2(cam,78-h))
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
			field.tick(delta*speed)
			if kills<d.kills: music.sfx("loot")
			elif field.state!=state and field.state in ["attack","hurt"]: music.sfx("hit")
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
