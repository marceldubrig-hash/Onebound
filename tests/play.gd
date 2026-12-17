extends SceneTree
var u
var dest=OS.get_environment("OB_SHOTS")
func step(n=3):
	for i in n: await process_frame
func snap(label):
	assert(u.offset==Vector2.ZERO)
	await step(4)
	if DisplayServer.get_name()!="headless": await RenderingServer.frame_post_draw
	if dest!="" and DisplayServer.get_name()!="headless": root.get_texture().get_image().save_png(dest+"/"+label+".png")
	print(label," ",u.w,"x",u.h)
func tap(cmd):
	await step(2)
	for b in u.buttons:
		assert(Rect2(Vector2.ZERO,Vector2(u.w,u.h)).has_point(b[0].get_center()) or b[1] in ["bell","forge","quest","mine","west","east","vein0","vein1","vein2","pond","wood_node0","wood_node1","wood_node2"])
		if b[1]==cmd:
			var e=InputEventMouseButton.new()
			e.position=b[0].get_center()
			e.pressed=true
			e.button_index=1
			u._unhandled_input(e)
			await step()
			return
	push_error("missing button "+cmd)
	quit(2)
func _initialize():
	call_deferred("run")
func run():
	u=load("res://main.tscn").instantiate()
	root.add_child(u)
	u.model.store.root="user://qa-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(u.model.store.root)
	root.size=Vector2i(1680,756)
	await snap("Titel")
	await tap("slots")
	await tap("slot1")
	u.edit.text="Marcel"
	await tap("hair")
	await snap("Figur")
	await tap("begin")
	u.ttl=0
	await create_timer(.5).timeout
	await snap("Dorf")
	await tap("west")
	await create_timer(1.0).timeout
	assert(u.d.zone==4)
	await snap("Mine")
	u.speed=4
	for i in [2,1,0]:
		await tap("vein"+str(i))
		await create_timer(1.55).timeout
	assert(u.d.crystals>=3)
	await tap("east")
	await create_timer(2.2).timeout
	assert(u.d.zone==0)
	u.speed=1
	await tap("forge")
	await tap("art:page3")
	await tap("make1")
	assert(u.d.weapon==1)
	await snap("Bao")
	await tap("close")
	await tap("bag")
	for slot in ["helm","cape"]:
		var id=u.Gear.find_family(u.d,slot,0).id
		await tap("bag:select:"+str(id))
		await tap("bag:equip")
		assert(u.d[slot])
	await tap("bag:select:"+str(u.d.worn.weapon))
	await snap("Beutel")
	await tap("close")
	for menu in ["forge","quest","mine","map","menu"]:
		await tap(menu)
		await tap("close")
	await tap("admin")
	await tap("adm:tab1")
	await tap("adm:plus8")
	await tap("adm:items0")
	await tap("adm:forge1")
	assert(u.d.plus==9)
	await snap("Schmiede")
	await tap("leave_lab")
	assert(u.d.plus==0 and u.model.load_slot(1).plus==0)
	await tap("map")
	await tap("go1")
	await tap("auto")
	await create_timer(2.5).timeout
	await snap("Pfad")
	root.size=Vector2i(1400,1300)
	await create_timer(1).timeout
	await snap("Innen")
	assert(u.d.kills>0)
	await tap("map")
	await tap("go2")
	await create_timer(.7).timeout
	await snap("Steg")
	root.size=Vector2i(1680,756)
	await tap("admin")
	await tap("adm:tab0")
	await tap("adm:lv5")
	await tap("adm:tab2")
	await tap("adm:spawnPage1")
	await tap("adm:spawn6")
	await create_timer(.55).timeout
	await snap("Schrein")
	await tap("admin")
	await tap("leave_lab")
	await tap("menu")
	await tap("slots")
	await snap("Slots")
	await tap("slot1")
	assert(u.d.zone==2 and u.d.level<10)
	u.music.mute(true)
	await create_timer(.4).timeout
	print("PLAY OK")
	quit()
