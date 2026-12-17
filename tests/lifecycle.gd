extends SceneTree
# OS-independent pointer dispatch and application events, isolated files.
var u
func _initialize():
	call_deferred("run")
func press(cmd):
	await process_frame
	await process_frame
	for b in u.buttons:
		if b[1]==cmd:
			for down in [true,false]:
				var e=InputEventMouseButton.new()
				e.position=b[0].get_center()
				e.button_index=1
				e.pressed=down
				root.push_input(e,true)
				await process_frame
			return
	push_error("Missing "+cmd)
	quit(2)
func run():
	u=load("res://main.tscn").instantiate()
	root.add_child(u)
	u.model.store.root="user://qa-flow-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(u.model.store.root)
	u.music.mute(true)
	await press("settings")
	await press("close")
	await press("slots")
	for i in 3:
		await press("slot"+str(i+1))
		u.edit.text="Probe"+str(i+1)
		await press("job"+str(i+1))
		await press("female")
		await press("begin")
		assert(u.d.job==i+1 and u.d.female)
		await press("mine")
		await press("buy")
		assert(u.d.pots==6)
		await press("close")
		await press("map")
		await press("go1")
		await press("auto")
		u.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		var d=u.model.load_slot(i+1)
		d.stamp-=900
		u.model.store.write(i+1,d)
		u.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		assert(u.d.kills>0 and u.panel=="report")
		var n=u.d.kills
		u.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		assert(n==u.d.kills)
		await press("close")
		await press("menu")
		await press("slots")
		assert(u.slots[i].job==i+1)
	print("FLOW OK, 3 slots, menus, pause, simulated elapsed time, resume twice")
	quit()
