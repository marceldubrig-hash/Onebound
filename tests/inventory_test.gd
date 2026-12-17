extends SceneTree
const Gear=preload("res://src/equipment.gd")
const Routes=preload("res://src/routes.gd")
var u
var checks:=0
var failures:=0
func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)
func _initialize():
	call_deferred("run")
func redraw():
	u.queue_redraw()
	await process_frame
	await process_frame
func tap(key:String):
	await redraw()
	for b in u.buttons:
		if b[1]==key:
			var e=InputEventMouseButton.new()
			e.position=b[0].get_center()
			e.button_index=MOUSE_BUTTON_LEFT
			e.pressed=true
			u._unhandled_input(e)
			return
	check(false,"button missing "+key)
func run():
	u=preload("res://main.tscn").instantiate()
	root.add_child(u)
	u.set_process(false)
	u.model.store.root="user://bag-"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(u.model.store.root)
	var old:Dictionary=u.model.fresh("Mika",1)
	old.weapons=7
	old.weapon=1
	old.plus=8
	old.rune=2
	old.helm=true
	old.armors=7
	old.armor=2
	old.affix=3
	old.gold=900
	old.ore=100
	old.runes=6
	old.wood=30
	var stats:Dictionary=u.model.stats(old)
	var body=var_to_bytes({"slot":1,"version":3,"revision":45,"hero":old})
	var file=u.model.store.path(1)
	check(u.model.store.replace(file,body,1),"legacy setup")
	u.d=u.model.load_slot(1)
	var d:Dictionary=u.d
	check(u.model.stats(d)==stats and d.helm and d.gear.size()==8,"all gains preserved")
	u.screen="world"
	u.travel(0,272)
	check(u.persist(),"v4 first save")
	check(FileAccess.get_file_as_bytes(file+".v3")==u.model.store.checksum(body)+body,"exact archive")
	var jade=Gear.current(d,"weapon")
	var basic=Gear.find_family(d,"weapon",0)
	check(jade.plus==8 and jade.rune==2 and basic.plus==0 and basic.rune==0,"single legacy allocation")
	Gear.equip(d,basic.id)
	u.action("socket")
	u.action("upgrade")
	check(d.plus==1 and d.rune==1 and d.runes==5,"starter upgraded")
	Gear.equip(d,jade.id)
	check(d.plus==8 and d.rune==2,"return to jade")
	jade.locked=true
	var balance=d.gold
	u.action("socket")
	u.action("upgrade")
	check(d.gold==balance and d.runes==5 and d.rune==2,"lock blocks modification")
	jade.locked=false
	u.model.forge(d,-3)
	check(d.weapon==0 and d.plus==1 and d.rune==1 and not d.gear.has(jade.id),"break only selected")
	d.crystals=3
	check(Routes.craft(d,1,u.model.rng) and d.plus==0 and d.rune==0,"recraft independent")
	var fresh=Gear.current(d,"weapon")
	check(fresh.id!=jade.id and fresh.bonus>0,"new identity")
	var boots=Gear.make(d,"boots",2,4,2,20)
	var max_hp:int=u.model.stats(d).hp
	check(Gear.equip(d,boots.id) and u.model.stats(d).hp==max_hp+20,"stat bonus")
	check(not Gear.move_item(d,boots.id),"worn protection")
	check(Gear.remove(d,"boots") and u.model.stats(d).hp==max_hp,"remove")
	u.action("bag")
	for dim in [Vector2i(711,320),Vector2i(640,577),Vector2i(640,594)]:
		u.w=dim.x
		u.h=dim.y
		u.mid=int(dim.x/2)
		for j in 5:
			await tap("bag:tab"+str(j))
			await redraw()
			check(u.pack.tab==j,"tab")
			var screen:=Rect2(Vector2.ZERO,dim)
			var seen:Array=[Rect2(u.pack.search.position,u.pack.search.size)]
			for b in u.buttons:
				check(screen.encloses(b[0]),"bounds "+b[1])
				for hit in seen:
					if hit.intersects(b[0]): check(false,"overlap "+b[1])
				seen.append(b[0])
		await tap("bag:multi")
		await tap("bag:tab0")
		await tap("bag:markpage")
		await redraw()
		var occupied:Array=[Rect2(u.pack.search.position,u.pack.search.size)]
		for b in u.buttons:
			check(Rect2(Vector2.ZERO,dim).encloses(b[0]),"batch bounds")
			for hit in occupied: check(not hit.intersects(b[0]),"batch overlap")
			occupied.append(b[0])
		await tap("bag:multi")
		check(u.pack.marked.is_empty(),"cancel selection")
		await tap("bag:filter")
		await redraw()
		occupied.clear()
		for b in u.buttons:
			check(Rect2(Vector2.ZERO,dim).encloses(b[0]),"filter bounds")
			for hit in occupied: check(not hit.intersects(b[0]),"filter overlap")
			occupied.append(b[0])
		await tap("bag:filter")
	await tap("bag:filter")
	await tap("bag:rarity")
	for i in 4: await tap("bag:kind")
	await tap("bag:save0")
	await tap("bag:reset")
	await tap("bag:load0")
	check(u.pack.rows(d)==[boots.id],"saved slot + rarity filter")
	await tap("bag:filter")
	await tap("bag:copies")
	check(u.pack.rows(d).is_empty(),"duplicates filter")
	await tap("bag:reset")
	await tap("bag:filter")
	await tap("bag:tab2")
	await tap("bag:select:"+str(boots.id))
	await tap("bag:fav")
	await tap("bag:favonly")
	check(u.pack.rows(d)==[boots.id],"favorites")
	await tap("bag:lock")
	await tap("bag:move")
	check(not boots.stored,"lock protects storage")
	await tap("bag:lock")
	await tap("bag:move")
	await tap("bag:tab4")
	check(boots.stored and u.pack.rows(d)==[boots.id],"personal vault")
	await tap("bag:move")
	check(not boots.stored,"return")
	await tap("bag:tab3")
	await redraw()
	await tap("bag:select:wood")
	await tap("bag:move")
	check(d.wood==0 and d.vault.wood==30,"move full stack")
	d.wood=7
	await tap("bag:tab4")
	await tap("bag:move")
	check(d.wood==37 and d.vault.wood==0,"merge stack")
	await tap("bag:tab0")
	u.pack.search.text="stiefel"
	u.pack.search.text_changed.emit("stiefel")
	await redraw()
	check(u.pack.rows(d)==[boots.id],"search")
	await tap("bag:equip")
	check(Gear.current(d,"boots").id==boots.id,"tap equip")
	await tap("close")
	await redraw()
	check(not u.pack.search.visible,"search dismissed")
	var restored=u.model.load_slot(1)
	check(restored.worn==d.worn and restored.gear==d.gear and restored.vault==d.vault,"reload")
	check(restored.pockets==d.pockets,"filter persistence")
	check(u.model.load_slot(2).is_empty(),"slot isolation")
	u.action("admin")
	u.action("adm:pocket0")
	await tap("bag:expand")
	check(u.d.wood==0 and not u.d.has("pockets"),"no free expansion")
	u.action("admin")
	u.action("adm:pocket1")
	check(u.d.wood==60 and u.pack.filters,"pocket scenario")
	u.action("admin")
	u.action("adm:items0")
	check(u.d.gear.size()>d.gear.size(),"demo equipment")
	u.action("bag")
	u.action("bag:multi")
	check(not u.pack.eligible(u.d,u.d.stacks.lab0) and not u.pack.eligible(u.d,u.d.stacks.lab1),"admin protected stacks")
	await tap("bag:filter")
	var wood_before=u.d.wood
	for i in 4: u.action("bag:expand")
	check(u.d.wood==wood_before-60 and u.d.pockets.size()==4,"expansion paid once per tier")
	check(u.model.load_slot(1).pockets.size()==1,"pockets isolated")
	await tap("bag:filter")
	await tap("bag:multi")
	var sample_id=u.d.stacks.lab2
	var sample_gear=u.d.gear[sample_id]
	u.action("bag:tab2")
	await tap("bag:select:"+str(sample_id))
	await tap("bag:offer")
	var initial_gold=u.d.gold
	check(u.pack.quote.copies==3 and u.d.gold==initial_gold,"offer has no cost")
	await tap("bag:sell")
	check(sample_gear.count==1 and u.d.gold==initial_gold+3*Gear.sale_price(u.d,sample_gear),"one copy retained")
	await tap("bag:multi")
	await tap("bag:select:"+str(sample_id))
	await tap("bag:offer")
	await tap("bag:auto")
	check(sample_gear.autosell,"opt-in")
	u.action("bag:multi")
	u.action("bag:tab3")
	u.action("bag:markpage")
	u.action("bag:transfer")
	check(u.d.ore==0 and u.model.load_slot(1).ore==restored.ore,"batch lab isolation")
	u.action("admin")
	u.action("leave_lab")
	check(u.d.gear==restored.gear,"lab isolated")
	var seller=u.model.fresh("Händler",0)
	Gear.migrate(seller)
	seller.armors=7
	var seed_value=100
	while true:
		u.model.rng.seed=seed_value
		u.model.loot(seller,6,1)
		if u.model.last_gear.rarity==2: break
		seed_value+=1
	var product=u.model.last_gear
	product.autosell=true
	var prev=seller.gold
	u.model.rng.seed=seed_value
	var receipt=u.model.loot(seller,6,1)
	check(receipt.sold==1 and product.count==1 and seller.gold==prev+receipt.gold+receipt.sale_gold,"automatic duplicate only")
	for flag in ["locked","fav","first","quest","unique","stored"]:
		product[flag]=true
		check(Gear.sale_price(seller,product)==0,"protected "+flag)
		product[flag]=false
	check(u.model.save(2,seller) and u.model.load_slot(2).gear[product.id].autosell,"persist sale rule")
	check(not u.model.load_slot(1).gear.values().any(func(g): return g.get("autosell",false)),"isolated sale rule")
	check(Gear.move_item(seller,product.id) and not product.has("autosell"),"vault clears rule")
	var clone=d.duplicate(true)
	var sample=Gear.drop(clone,1,false,u.model.rng)
	check(Gear.move_item(clone,sample.id),"store rolled gear")
	var second:Dictionary={}
	for i in 20000:
		second=Gear.drop(clone,1,false,u.model.rng)
		if second.roll==sample.roll: break
	check(second.id!=sample.id and second.roll==sample.roll and not second.stored and sample.count==1,"new drop in bag")
	check(Gear.move_item(clone,sample.id) and second.count==2 and not clone.gear.has(sample.id),"recombine without duplication")
	u.model.rng.seed=177
	var total:int=u.model.loot(d,6,20000).armor
	var found:=0
	for k in d.stacks: found+=d.gear[d.stacks[k]].count
	check(total==found and total==20000 and var_to_bytes(d).size()<500000,"compact loot")
	check(u.persist(),"large save")
	for k in ["boots","gloves","pendant","helm","armor"]:
		var item=Gear.find_family(d,k,2)
		check(not item.is_empty() and Gear.equip(d,item.id),"wear "+k)
	await redraw()
	u.action("bag")
	await tap("bag:multi")
	await tap("bag:markpage")
	var marked=u.pack.marked.keys()
	check(marked.size()>0 and not marked.has(d.worn.weapon),"exclude equipped")
	await tap("bag:next")
	await tap("bag:markpage")
	check(u.pack.marked.size()>marked.size(),"cross-page selection")
	var protected=d.gear[marked[0]]
	protected.locked=true
	var rev=d.revision
	await tap("bag:transfer")
	check(not protected.stored and d.revision==rev+1,"recheck lock and save once")
	check(u.model.load_slot(1).gear==d.gear,"batch persisted")
	await tap("bag:tab4")
	await tap("bag:multi")
	await tap("bag:markpage")
	await tap("bag:transfer")
	await tap("bag:tab3")
	await tap("bag:multi")
	await tap("bag:select:wood")
	await tap("bag:select:ore")
	await tap("bag:transfer")
	check(d.wood==0 and d.ore==0 and d.vault.wood>0 and d.vault.ore>0,"batch materials")
	await tap("bag:tab0")
	await tap("bag:next")
	check(u.pack.page==1,"pagination")
	await tap("bag:prev")
	await tap("bag:sort")
	check(u.pack.page==0 and u.pack.sort_mode==1,"sort")
	u.music.shutdown()
	await create_timer(.3).timeout
	u.queue_free()
	await process_frame
	print("INVENTORY checks=",checks," failures=",failures)
	quit(int(failures>0))
