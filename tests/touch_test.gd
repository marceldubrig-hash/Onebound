extends SceneTree
var u
var failures:=0
var checks:=0

func _initialize():
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)

func redraw():
	u.queue_redraw()
	await process_frame
	await process_frame

func tap(point:Vector2):
	var event=InputEventMouseButton.new()
	event.position=point
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=true
	u._unhandled_input(event)

func run():
	u=preload("res://main.tscn").instantiate()
	root.add_child(u)
	u.set_process(false)
	u.screen="world"
	u.d=u.model.fresh("Hain",0)
	for size in [Vector2i(711,320),Vector2i(640,577),Vector2i(640,594)]:
		u.w=size.x
		u.h=size.y
		u.mid=int(size.x/2)
		for index in 3:
			var tree=u.WOOD_NODES[index]
			u.travel(0,tree+57)
			await redraw()
			tap(Vector2(tree-u.cam,u.h-105))
			for j in 65: u._process(1.0/60)
			check(u.gathering.job=="woodcutting" and u.field.dir==1 and abs(u.field.pos.x-tree+33)<1,"stance")
			var before=int(u.d.get("wood",0))
			var hero_pos=u.field.pos+Vector2(-u.cam,u.h-98)
			await redraw()
			tap(hero_pos)
			check(u.gathering.view(u.d).early and not u.gathering.timed,"early")
			u.gathering.elapsed=u.gathering.duration*.7
			await redraw()
			var head=u.gather_timing_hit(u.field.pos+Vector2(-u.cam,u.h-78))
			for b in u.buttons:
				if b[1].begins_with("live:") or b[1] in ["gather_stop","jump","professions","east","west","quest","forge","mine","pond"]:
					check(not head.intersects(b[0]) and not b[0].has_point(hero_pos),"clear "+b[1])
			tap(head.position+Vector2(7,8))
			check(u.gathering.timed,"full panel accepts")
			tap(hero_pos)
			u.advance_gather(.65)
			check(u.d.wood==before+2,"one bonus")
			u.gathering.elapsed=u.gathering.duration*.95
			await redraw()
			tap(hero_pos)
			check(not u.gathering.timed and u.gathering.job=="woodcutting","late")
			u.advance_gather(.15)
			check(u.d.wood==before+3,"normal payout after miss")
			u.gathering.elapsed=u.gathering.duration*.74
			await redraw()
			tap(u.field.pos+Vector2(-u.cam,u.h-99))
			check(u.gathering.timed,"hero accepts")
			await redraw()
			tap(Vector2(u.mid,76))
			check(u.gathering.job=="","stop")
	for job in ["fishing","mining"]:
		u.travel(0 if job=="fishing" else 4,394 if job=="fishing" else 310)
		u.action("pond" if job=="fishing" else "vein0")
		for i in 12: u._process(1.0/60)
		u.gathering.elapsed=u.gathering.duration*.7
		await redraw()
		tap(u.field.pos+Vector2(-u.cam,u.h-99))
		check(u.gathering.timed and u.gathering.job==job,job)
	u.music.shutdown()
	await create_timer(.3).timeout
	u.queue_free()
	await process_frame
	print("TOUCH checks=",checks," failures=",failures)
	quit(int(failures>0))
