extends RefCounted

const Path = preload("res://src/path.gd")
const IMPACT := .23
const SWING := .45
const MANA := 20
const GUARD := .75
const Rules = preload("res://data/encounters.gd")
const Gate=preload("res://src/gate.gd")
var guardian:Dictionary={}
var victory:=false
const SUN := Color("#ffcb71")
const BLOOD := Color("#ff776d")
const JADE := Color("#78ffd1")
const MAGIC := [Color("#ffb553"), Color("#91f5ca"), Color("#bca1ff"), Color("#87dfff")]

var nav := Path.new()
var pos: Vector2:
	get: return nav.feet
	set(p): nav.feet = p
var dir: int:
	get: return nav.facing
	set(n): nav.facing = n
var state := "idle"
var anim := 0.0
var mobs: Array = []
var effects: Array = []
var drops: Array[Dictionary] = []
var rare_drop_serial: int = 0
var message := ""
var invincible := false
var cooldown := 0.0
var target: Dictionary = {}
var d: Dictionary
var model
var _stats: Dictionary
var _waiting: Array = []
var _victim: Dictionary = {}
var _swing_wait := 0.0
var _guard_wait := 0.0
var _mana := 0.0
var _clock := 0.0
const Tech=preload("res://src/techniques.gd")
var timers:Array=[]
var queued:=-1
var cast:=0
var ripple:=0.0
var hit_point:=Vector2.ZERO
var last_cast:=0
var _queued := false
var _leisure := 0.0
var _shield := 0.0

func setup(data: Dictionary, rules, start_x: float):
	d = data
	Tech.setup(d)
	timers.resize(12)
	timers.fill(0.0)
	ripple=0
	queued=-1
	cast=0
	model = rules
	nav = Path.new()
	nav.configure(data.zone)
	pos = Vector2(clampf(start_x, 12, 1088), 0)
	state = "idle"
	anim = 0
	guardian={}
	victory=false
	mobs.clear()
	effects.clear()
	drops.clear()
	_waiting.clear()
	target = {}
	_victim = {}
	message = ""
	cooldown = 0
	_guard_wait = 0
	_swing_wait = 0
	_clock = 0
	_mana = 0
	_leisure = 0
	_shield = 0
	_queued = false
	_stats = model.stats(d)
	if d.zone==0 or preload("res://src/routes.gd").underground(d.zone):
		return
	for spec in Rules.GROUPS[d.zone]:
		_spawn(spec[0],Vector2(spec[1],spec[2]))


func _spawn(id: int, p: Vector2):
	var spec: Dictionary = model.enemy(id)
	mobs.append({"pos":p, "home":p, "id":id, "hp":spec.hp, "dir":-1, "hurt":false,
		"charge":0.0, "wait":.6, "flash":0.0, "slow":0.0, "spec":spec, "alert":false})

func boss_spawn(tier:int=1):
	if d.zone != 3 or tier not in range(5):
		message = "Kō wartet am Schrein."
		return
	for m in mobs.duplicate():
		if m.id == 6:
			if is_same(m, target):
				stop()
			mobs.erase(m)
	_spawn(6, Rules.BOSS_HOME)
	guardian=mobs.back()
	guardian.spec=guardian.spec.duplicate()
	guardian.tier=tier
	guardian.spec.hp=Gate.HP[tier]
	guardian.hp=guardian.spec.hp
	guardian.spec.atk=Gate.ATK[tier]
	guardian.spec.gold=Gate.GOLD[tier]
	guardian.challenge=false

func challenge(tier:int,limit:int=-1):
	if d.zone!=3 or not guardian.is_empty() or tier not in range(5): return
	setup(d,model,812)
	mobs.clear()
	boss_spawn(tier)
	guardian.challenge=true
	if limit in Gate.LIMITS: guardian.potion_limit=limit
	target=guardian


func _pose(next: String):
	if state != next:
		state = next
		anim = 0

func _note(p: Vector2, text: String, color: Color):
	effects.append({"pos":p - Vector2(0, 40), "text":text, "color":color, "life":.83})

func stop():
	target = {}
	_victim = {}
	_queued = false
	nav.halt()
	_leisure = .75

func tap(p: Vector2):
	if state in ["dead", "respawn"]:
		return
	var closest := INF
	var pick: Dictionary = {}
	for m in mobs:
		var big: bool = m.id == 6
		var center: Vector2 = m.pos - Vector2(0, 27 if big else 15)
		var dist := center.distance_to(p)
		if dist <= (43 if big else 29) and dist < closest:
			closest = dist
			pick = m
	stop()
	if not pick.is_empty():
		target = pick
		return
	for rung in nav.ladders:
		if absf(p.x-rung)<14 and p.y<=-16 and p.y>=-70:
			p = Vector2(rung, 0 if pos.y == Path.TOP else Path.TOP)
	nav.walk(p)

func _choose(auto_mode: bool) -> Dictionary:
	var best := INF
	var result: Dictionary = {}
	for m in mobs:
		if auto_mode and m.id == 6 and not m.challenge and d.get("avoid_boss", true):
			continue
		var score: float = absf(m.pos.x - pos.x)
		if m.pos.y != pos.y:
			score = absf(pos.x - nav.via(m.pos.x)) + 108 + absf(m.pos.x - nav.via(m.pos.x))
		match int(d.get("priority",0)) if auto_mode else 0:
			1: score += 1200.0 * m.hp
			2: score -= 2000 if m.id == 6 else 0
		if score < best:
			best = score
			result = m
	return result

func special(i:int=0):
	if i<0 or i>=12: return
	if state in ["dead","respawn"]:
		return
	if timers[i] > 0:
		message = "Noch %.1f s Abklingzeit" % timers[i]
		return
	if d.mp < Tech.MP[i]:
		message = "Du brauchst %d MP."%Tech.MP[i]
		return
	if target.is_empty():
		target = _choose(false)
	if target.is_empty():
		message = "Kein Ziel in Sicht."
		return
	queued=i
	_queued = true

func block():
	if state in ["dead","respawn"] or nav.climbing or nav.airborne or _guard_wait > 0:
		return
	_pose("block")
	_guard_wait = 1.4
	_victim = {}

func jump():
	if state in ["dead","respawn"] or nav.climbing or nav.airborne:
		return
	_victim = {}
	nav.launch()
	_pose("jump")

func heal():
	if state == "dead":
		return
	if d.pots <= 0:
		message = "Keine Tränke mehr."
		return
	_stats = model.stats(d)
	if d.hp >= _stats.hp:
		return
	d.pots -= 1
	_restore(roundi(_stats.hp * Rules.POTION))

func _restore(amount: int):
	var before := int(d.hp)
	d.hp = mini(_stats.hp, d.hp + amount)
	_note(pos, "+%d" % (d.hp - before), JADE)

func tick(delta: float):
	_stats = model.stats(d)
	var remain := minf(.5, delta)
	while remain > 0:
		var dt := minf(remain, 1.0/60)
		_step(dt)
		remain -= dt

func _step(dt: float):
	_clock += dt
	anim += dt
	for i in 12:
		if timers[i]>0: timers[i]=maxf(0,timers[i]-dt)
	cooldown=timers[0]
	ripple=maxf(0,ripple-dt)
	_swing_wait -= dt
	_guard_wait -= dt
	_leisure -= dt
	_shield -= dt
	for i in range(effects.size()-1, -1, -1):
		var fx: Dictionary = effects[i]
		fx.pos.y -= 30 * dt
		fx.life -= dt
		if fx.life <= 0:
			effects.remove_at(i)
	for i in range(drops.size()-1,-1,-1):
		var drop:Dictionary = drops[i]
		var velocity:Vector2 = drop.velocity
		velocity.y += 230.0 * dt
		drop.velocity = velocity
		var point:Vector2 = drop.pos + velocity * dt
		point.y = minf(point.y, float(drop.floor))
		drop.pos = point
		drop.life -= dt
		if drop.life <= 0.0:
			drops.remove_at(i)
	for i in range(_waiting.size()-1, -1, -1):
		var entry: Dictionary = _waiting[i]
		entry.time -= dt
		if entry.time <= 0:
			_spawn(entry.id, entry.home)
			_waiting.remove_at(i)
	if d.hp <= 0 and state != "dead":
		_down()
	if state == "dead":
		if anim >= 1.2:
			if guardian.get("challenge",false):
				mobs.clear()
				guardian={}
				for spec in Rules.GROUPS[3]:
					_spawn(spec[0],Vector2(spec[1],spec[2]))
			pos = Vector2(54,0)
			d.hp = _stats.hp
			d.mp = 100
			_pose("respawn")
			_shield = 2.5
			message = "Der Wegstein hat sich an dich erinnert."
		return
	if state == "respawn":
		if anim < .65:
			return
		_pose("idle")
	_mana += dt * _stats.mana
	if _mana >= 1:
		d.mp = mini(100, d.mp + int(_mana))
		_mana -= int(_mana)
	if d.auto and d.pots > 0 and d.hp * 100 <= _stats.hp * guardian.get("potion_limit",d.get("threshold",35)):
		heal()
	for m in mobs:
		_ai(m,dt)
		if state == "dead":
			return
	if state in ["attack","skill"]:
		if anim >= IMPACT and not _victim.is_empty():
			_impact()
			_victim = {}
		if anim < SWING:
			return
		_pose("idle")
	if (state == "block" and anim < GUARD) or (state == "hurt" and anim < .13) or (state == "land" and anim < .09):
		return
	if target.is_empty() and d.auto and not nav.walking and not nav.airborne and _leisure <= 0:
		target = _choose(true)
	if not target.is_empty():
		var dx: float = target.pos.x - pos.x
		if not nav.airborne and pos.y == target.pos.y and absf(dx) <= _stats.reach:
			nav.halt()
			dir = 1 if dx >= 0 else -1
			if _swing_wait <= 0:
				_victim = target
				_swing_wait = _stats.delay
				var chosen:=queued if _queued else -1
				var automatic:bool=chosen<0 and d.auto and d.auto_skill
				if automatic:
					var group:=false
					for m in mobs:
						if not is_same(m,target) and m.pos.y==target.pos.y and absf(m.pos.x-target.pos.x)<=100:
							group=true
							break
					chosen=Tech.pick(d,timers,target.id==6,group,float(d.hp)/_stats.hp,target.hp<.4*target.spec.hp)
				_queued=false
				if chosen>=0 and timers[chosen]<=0 and d.mp>=Tech.MP[chosen]:
					cast=chosen
					if automatic: Tech.advance_rotation(d,cast)
					d.mp-=Tech.MP[cast]
					timers[cast]=float(Tech.CD[cast])
					cooldown=timers[0]
					_pose("skill")
				else:
					_pose("attack")
				return
		else:
			nav.walk(target.pos)
	_pose(nav.advance(dt))

func _impact():
	if _victim.hp <= 0 or _victim.pos.y != pos.y or absf(_victim.pos.x - pos.x) > _stats.reach:
		return
	var job := int(d.job)
	var active := state == "skill"
	var power: float = Tech.power(d,cast,_victim.hp<.4*_victim.spec.hp)*_stats.spell if active else 1.0
	var center: Vector2 = _victim.pos
	if active:
		last_cast=cast
		ripple=.52
		hit_point=pos if cast in [1,3,5,7,9] else center
		var healing:=Tech.heal(job,cast)
		if healing: _restore(roundi(healing*.01*_stats.hp))
		if cast in [5,9]: d.mp=mini(100,d.mp+(24 if cast==5 else 12))
		_shield=maxf(_shield,Tech.shield(job,cast))
		var key:=job*12+cast
		var old:=Tech.rank(d,cast)
		d.uses[key]=Tech.uses(d,cast)+1
		if Tech.rank(d,cast)>old: message=Tech.TITLES[job][cast]+" · "+Tech.LABELS[old+1]
	for m in mobs.duplicate():
		var primary := is_same(m, _victim)
		if not primary:
			if not active or not Tech.area(job,cast) or m.pos.y!=center.y: continue
			if d.auto and d.avoid_boss and m.id==6: continue
			if cast==0 and job==0:
				if absf(m.pos.x-pos.x)>68: continue
			elif absf(m.pos.x-center.x)>(145 if cast==11 else 100): continue
		if not active and randf() > _stats.hit:
			_note(m.pos, "Daneben", Color.WHITE)
			continue
		var crit: bool = randf() < _stats.crit+(.45 if active and cast==6 else 0.0)
		var scale: float = power * (Rules.CRITICAL if crit else 1.0)
		var damage := maxi(1, roundi(_stats.atk * scale * model.research_multiplier(d,m.id)))
		m.hp -= damage
		m.alert = true
		m.flash = .16
		m.hurt = true
		if active and (cast==4 or (job==2 and cast in [0,2,11])):
			m.slow=4.0 if cast==4 else Rules.SIGIL_SLOW_SECONDS
		_note(m.pos, str(damage) + ("!" if crit else ""), MAGIC[job] if active else SUN)
		if m.hp <= 0:
			_kill(m)

func _kill(m: Dictionary):
	if not mobs.any(func(entry): return is_same(entry,m)): return
	var level := int(d.level)
	var breakdown:Dictionary = {}
	var old_ember:int=d.get("ember",0)
	var earned:int = model.kill(d, m.id, breakdown)
	if m.id==6:
		var extra:int=Gate.GOLD[m.tier]-breakdown.gold
		d.gold+=extra
		breakdown.gold+=extra
		d.bestiary_ledger[model.BESTIARY_IDS[6]].gold+=extra
		d.ember+=Gate.EMBERS[m.tier]-1
		if not d.has("ko_wins"): d.ko_wins={}
		d.ko_wins[m.tier]=d.ko_wins.get(m.tier,0)+1
		guardian={}
		victory=true
	if d.get("ember",0)>old_ember: _note(m.pos+Vector2(0,-54),"+%d Sternenglut"%(d.ember-old_ember),Color("ffbb57"))
	if breakdown.has("sale_gold"):
		_note(m.pos+Vector2(0,-38),"Verkauf +%d Gold"%breakdown.sale_gold,SUN)
	var rare := false
	var spread := 0
	for item in model.LOOT_KEYS:
		var amount := int(breakdown.get(item,0))
		if amount <= 0:
			continue
		var rarity:int = {"gold":0,"ore":1,"books":2,"runes":2,"armor":3}[item]
		var gear:Dictionary=model.last_gear if item=="armor" else {}
		if not gear.is_empty(): rarity=gear.rarity
		var offset:float = float([0,-19,19,-37,37][spread])
		spread += 1
		rare = rare or rarity >= 2
		drops.append({"pos":m.pos + Vector2(0,-25), "item":item,"gear":gear,"amount":amount,"rarity":rarity,
			"life":.85, "velocity":Vector2(offset*2.7,-91.0-absf(offset)*.4), "floor":float(m.pos.y)-7.0})
	if rare:
		rare_drop_serial += 1
	_stats = model.stats(d)
	_note(m.pos - Vector2(0,14), ("+%d EP" % earned) if earned else ("+%d Gold" % m.spec.gold), JADE)
	if level != d.level:
		message = "Stufe %d erreicht!" % d.level
	if m.id == 6:
		message = "Kō · %s · %d Gold · %d Glut"%[Gate.NAMES[m.tier],Gate.GOLD[m.tier],Gate.EMBERS[m.tier]]
		if m.challenge:
			for spec in Rules.GROUPS[3]:
				_waiting.append({"time":1.2,"id":spec[0],"home":Vector2(spec[1],spec[2])})
	else:
		_waiting.append({"time":m.spec.respawn, "id":m.id, "home":m.home})
	if is_same(m, target):
		target = {}
		_queued = false
	mobs.erase(m)

func _ai(m: Dictionary, dt: float):
	m.flash -= dt
	m.hurt = m.flash > 0
	m.slow -= dt
	m.wait -= dt
	var boss: bool = m.id == 6
	var dist := absf(m.pos.x - pos.x)
	var on_level: bool = pos.y == m.pos.y
	if m.charge > 0:
		m.charge = maxf(0, m.charge - dt)
		if m.charge == 0:
			Gate.resolve(self,m)
		return
	var focus := is_same(m, target)
	var passive: bool = boss and not m.challenge and d.auto and d.get("avoid_boss",true) and not focus
	if not on_level or passive:
		m.alert = false
	elif focus or dist < (103 if boss else 60):
		m.alert = true
	elif dist > 192:
		m.alert = false
	var dest: float = clampf(m.home.x + 19 * sin(1.05 * _clock + m.home.x),12,1088)
	var speed := 18.0
	if m.alert:
		if dist < m.spec.reach:
			m.dir = 1 if pos.x > m.pos.x else -1
			if m.wait <= 0:
				if boss:
					Gate.windup(m,pos.x)
				else:
					_hit(m.spec.atk)
					m.wait = m.spec.delay
			return
		speed = 36.0 if boss else 46.0
		dest = pos.x
	else:
		m.wait = maxf(m.wait,.48)
	if m.slow > 0:
		speed *= Rules.SIGIL_SPEED_FACTOR
	if absf(dest - m.pos.x) > .3:
		m.dir = 1 if dest > m.pos.x else -1
	m.pos.x = move_toward(m.pos.x, dest, speed * dt)

func _hit(atk: int):
	if invincible or _shield > 0:
		return
	if state == "block":
		_note(pos, "Block", JADE)
		return
	var damage := maxi(1, atk - _stats.defense)
	d.hp = maxi(0, d.hp - damage)
	_note(pos, "-%d" % damage, BLOOD)
	if d.hp <= 0:
		_down()
	elif not state in ["attack", "skill"]:
		_pose("hurt")

func _down():
	stop()
	nav.airborne = false
	nav.climbing = false
	nav.walking = false
	_pose("dead")

const FX = preload("res://src/battle_fx.gd")
func draw_vfx(c: CanvasItem, origin: Vector2):
	if d.is_empty():
		return
	var tint: Color = MAGIC[int(d.job)]
	if ripple>0: Tech.fx(c,origin+hit_point-Vector2(0,21),last_cast,d.job,1-ripple/.52)
	if _shield>0: c.draw_arc(origin+pos-Vector2(0,20),26,0,TAU,18,Color(tint,.65),2)
	for m in mobs:
		var p: Vector2 = origin + m.pos
		if m.charge > 0:
			FX.warning(c,origin+Vector2(m.center,m.pos.y),m.charge/m.wind,m.radius)
		if m.hurt:
			FX.hit(c,p-Vector2(0,28 if m.id == 6 else 15),m.flash,tint)
	if not _victim.is_empty() and anim >= .06 and anim < IMPACT:
		var start := origin + pos + Vector2(dir*13,-19)
		var end: Vector2 = origin + _victim.pos - Vector2(0,28 if _victim.id == 6 else 15)
		FX.shot(c,start,end,int(d.job),(anim-.06)/(IMPACT-.06),tint,state == "skill")
