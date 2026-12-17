extends SceneTree
var u
var dest=OS.get_environment("OB_SHOTS")
func step(n=3):
	for i in n: await process_frame
func snap(label):
	await step(4)
	await RenderingServer.frame_post_draw
	if dest!="": root.get_texture().get_image().save_png(dest+"/"+label+".png")
	print(label," ",u.w,"x",u.h)
func tap(cmd):
	await step(2)
	for b in u.buttons:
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
	await tap("bag")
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
