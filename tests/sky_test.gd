extends SceneTree
var checks:=0
var failures:=0
func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)
func _initialize():
	call_deferred("run")
func run():
	var sky=preload("res://src/sky.gd").new()
	for size in [Vector2i(711,320),Vector2i(640,577),Vector2i(640,594)]:
		for start in [0,360]:
			sky.update(start,0)
			var morning=sky.body(size.x,size.y)
			sky.update(start+90,0)
			var high=sky.body(size.x,size.y)
			check(high.x>morning.x and high.y<morning.y and high.y>38,"arc")
			check(sky.night==float(start==360),"sun or moon")
	for zone in 4:
		var kinds=[]
		for j in 8:
			sky.update(90*j,zone)
			if not kinds.has(sky.weather): kinds.append(sky.weather)
			var current=sky.weather
			sky.update(90*j-.01,zone)
			check(current.distance_to(sky.weather)<0.001,"continuous weather")
		check(kinds.size()==4,"regional rotation")
	sky.update(450,4,2)
	check(sky.weather==Vector3.ZERO and sky.light==Color.WHITE,"cave")
	var u=preload("res://main.tscn").instantiate()
	root.add_child(u)
	u.set_process(false)
	u.screen="world"
	u.d=u.model.fresh("Licht",0)
	u.travel(0,287)
	u.action("admin")
	u.action("adm:tab5")
	check(u.admin.page==5,"preview")
	u.action("adm:hour3")
	u.action("adm:weather2")
	u.action("adm:cycle1")
	u.action("adm:play")
	u._process(.05)
	check(u.bg.sky.night==1 and u.bg.sky.weather==Vector3.RIGHT and u.bg.sky.hour>.015,"preview time")
	for size in [Vector2i(711,320),Vector2i(640,577),Vector2i(640,594)]:
		u.w=size.x
		u.h=size.y
		u.mid=int(u.w/2)
		for zone in u.Routes.AREAS:
			u.travel(zone,300)
			for kind in 4:
				u.admin.forecast=kind
				u._process(.01)
				await process_frame
				await process_frame
				check(u.bg._key==Vector3i(zone,u.w,u.h),"viewport")
	u.lab=false
	u._process(.01)
	check(u.bg.sky.hour>=9 and u.bg.sky.hour<10,"clock isolated")
	u.music.shutdown()
	await create_timer(.3).timeout
	u.queue_free()
	await process_frame
	print("SKY checks=",checks," failures=",failures)
	quit(int(failures>0))
