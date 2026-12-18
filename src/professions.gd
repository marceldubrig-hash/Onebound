extends RefCounted
## Pure gathering session. Caller owns movement, visible effects and inventory grants.
const JOBS := {
	"fishing":{"seconds":3.4,"material":"fish","tool":"bamboo_rod","xp":12},
	"mining":{"seconds":1.25,"material":"ore","tool":"basic_pickaxe","xp":8},
	"woodcutting":{"seconds":2.0,"material":"wood","tool":"basic_axe","xp":10},
}
const CAP := 50
const RANK_CAP := 3
const WINDOW_FROM := 0.62
const WINDOW_UNTIL := 0.86

var job := ""
var node_id := ""
var elapsed := 0.0
var duration := 1.0
var timed := false
var early_until := 0.0

func window_start() -> float:
	# Leave enough reaction time even with speed talents and a fast tool.
	return clampf(WINDOW_UNTIL-0.42/duration,0.34,WINDOW_FROM)

func _record(hero:Dictionary, id:String) -> Dictionary:
	var all:Variant = hero.get("professions",{})
	var raw:Variant = all.get(id,{}) if all is Dictionary else {}
	var r:Dictionary = raw.duplicate(true) if raw is Dictionary else {}
	r.level = clampi(int(r.get("level",1)),1,CAP)
	r.xp = maxi(0,int(r.get("xp",0)))
	r.points = clampi(int(r.get("points",0)),0,CAP-1)
	var talents:Variant = r.get("talents",{})
	r.talents = talents.duplicate(true) if talents is Dictionary else {}
	var visits:Variant = r.get("visits",{})
	r.visits = visits.duplicate(true) if visits is Dictionary else {}
	var tool:Variant = r.get("tool",{})
	r.tool = tool.duplicate(true) if tool is Dictionary else {}
	return r

func _store(hero:Dictionary,id:String,r:Dictionary) -> void:
	if not hero.get("professions") is Dictionary:
		hero.professions = {}
	hero.professions[id] = r

func _rank(r:Dictionary,talent:String) -> int:
	return clampi(int(r.talents.get(talent,0)),0,RANK_CAP)

func xp_needed(level:int) -> int:
	return 24 + 12 * (clampi(level,1,CAP)-1)

func _seconds(r:Dictionary) -> float:
	var tool_speed:float = clampf(float(r.tool.get("speed_bonus",0.0)),0.0,1.0)
	return maxf(0.5,float(JOBS[job].seconds)/(1.0+0.12*_rank(r,"tempo")+tool_speed))

func start(hero:Dictionary,id:String,target:String) -> bool:
	if not JOBS.has(id) or target.is_empty() or target.length() > 64:
		return false
	if id == job and target == node_id:
		return true
	job = id
	node_id = target
	early_until = 0.0
	elapsed = 0.0
	timed = false
	duration = _seconds(_record(hero,job))
	return true

func retime(hero:Dictionary) -> void:
	if job.is_empty(): return
	var phase:=elapsed/duration
	duration=_seconds(_record(hero,job))
	elapsed=phase*duration
	early_until=0.0

func stop() -> void:
	job = ""
	node_id = ""
	early_until = 0.0
	elapsed = 0.0
	timed = false

func attempt_timing() -> bool:
	var phase:float = elapsed / duration
	if job.is_empty() or timed or phase > WINDOW_UNTIL:
		return false
	if phase<window_start():
		early_until=elapsed+.22
		return false
	timed = true
	return true

func spend_talent(hero:Dictionary,id:String,talent:String) -> bool:
	if not JOBS.has(id) or talent not in ["tempo","yield"]:
		return false
	var r:Dictionary = _record(hero,id)
	var rank:int = _rank(r,talent)
	if rank >= RANK_CAP or r.points <= 0:
		return false
	r.points -= 1
	r.talents[talent] = rank + 1
	_store(hero,id,r)
	return true

func advance(hero:Dictionary,delta:float) -> Dictionary:
	if job.is_empty() or not is_finite(delta) or delta <= 0:
		return {}
	# At most one award per update: no tab-out catch-up through the foreground loop.
	elapsed += delta
	if elapsed + 0.000001 < duration:
		return {}
	return _credit(hero,1)

# No timing taps while away. Talent yield follows the same three-visit cycle.
func offline_cycles(hero:Dictionary,seconds:float) -> Dictionary:
	if job.is_empty(): return {}
	var cycles:=floori(seconds/duration)
	if cycles<=0: return {}
	return _credit(hero,cycles)

func _credit(hero:Dictionary,cycles:int) -> Dictionary:
	var r:Dictionary = _record(hero,job)
	var visits:int = clampi(int(r.visits.get(node_id,0)),0,1000000000)
	r.visits[node_id] = mini(1000000000,visits+cycles)
	var rank:=_rank(r,"yield")
	var trained:=floori(cycles/3.0)*rank
	for i in cycles%3:
		trained+=int((visits+i)%3<rank)
	var extra:int = int(timed) + trained + cycles*clampi(int(r.tool.get("yield_bonus",0)),0,3)
	var award:int = cycles*int(JOBS[job].xp)
	if r.level < CAP:
		r.xp += award
		while r.level < CAP and r.xp >= xp_needed(r.level):
			r.xp -= xp_needed(r.level)
			r.level += 1
			r.points = mini(CAP-1, r.points+1)
		if r.level == CAP:
			r.xp = 0
	else:
		award = 0
	_store(hero,job,r)
	var result:Dictionary = {"completed":true,"job":job,"node_id":node_id,"material":JOBS[job].material,"cycles":cycles,"amount":cycles+extra,"extra":extra,"bonus":timed,"first":visits==0,"xp":award,"level":r.level}
	if job in ["fishing","woodcutting"]: result.start_visit=visits
	if job=="fishing":
		result.yield_rank=rank
		result.tool_extra=clampi(int(r.tool.get("yield_bonus",0)),0,3)
	early_until = 0.0
	elapsed = 0.0
	timed = false
	duration = _seconds(r)
	return result

func view(hero:Dictionary,id:String="") -> Dictionary:
	var selected:=job if id.is_empty() else id
	var active:=not job.is_empty() and selected == job
	var r:=_record(hero,selected)
	var progress:=clampf(elapsed/duration,0,1) if active else 0.0
	var def:Dictionary = JOBS.get(selected,{})
	return {"active":active,"job":selected,"node_id":node_id if active else "","progress":progress,"timing_open":active and not timed and progress >= window_start() and progress <= WINDOW_UNTIL,"timing_used":active and timed,"early":elapsed<early_until,"window_from":window_start(),"window_until":WINDOW_UNTIL,"level":r.level,"xp":r.xp,"next_xp":xp_needed(r.level) if r.level < CAP else 0,"points":r.points,"talents":{"tempo":_rank(r,"tempo"),"yield":_rank(r,"yield")},"tool":str(r.tool.get("id",def.get("tool",""))),"duration":duration if active else 0.0}
