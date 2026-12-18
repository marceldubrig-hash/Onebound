extends RefCounted

const Routes=preload("res://src/routes.gd")
const T=preload("res://src/techniques.gd")
const B = preload("res://data/balance.gd")

static func simulate(model,d:Dictionary,seconds:int) -> String:
	if seconds < 0:
		return "Geräteuhr zurückgestellt · keine Gutschrift"
	if d.get("at_gate",false):
		d.erase("at_gate")
		return "Der Versuch am Boss-Tor endet ohne Offline-Kampf."
	if seconds < 5:
		return ""
	var order:Dictionary=d.get("order",{})
	if not order.is_empty():
		var p=preload("res://src/professions.gd").new()
		var job:String=order.get("job","")
		var node:String=order.get("node","")
		if job=="mining":
			if not node.is_valid_int() or str(int(node))!=node: return "Unbekannte Ader"
			var reason:=Routes.barrier(d,int(node))
			if reason!="": return reason
		if job=="fishing" and (node=="" or node!=Routes.fishing_site(d.zone) or Routes.entry(d,d.zone)!=""):
			return "Angelplatz nicht erreichbar"
		if job=="woodcutting" and not Routes.can_chop(d,node): return "Baum nicht erreichbar"
		if job in ["mining","woodcutting","fishing"]:
			p.start(d,job,node)
			var result:Dictionary=p.offline_cycles(d,mini(seconds,B.OFFLINE_LIMIT)*B.EFFICIENCY)
			if result.is_empty(): return "Noch keine Ernte"
			match job:
				"woodcutting":
					return "Holzfällen · "+Routes.timber(d,result)
				"mining":
					if int(node)>=Routes.COPPER: return Routes.regional_ore(d,result.amount,int(node))
					var ore:int=d.ore
					var crystals:int=d.crystals
					var runs:int=result.cycles
					while runs>0 and d.mining<60:
						preload("res://src/routes.gd").mine(d,int(node))
						runs-=1
					if runs>0:
						preload("res://src/routes.gd").mine(d,int(node))
						runs-=1
						d.crystals+=floori((d.mining+runs)/3.0)-floori(d.mining/3.0)
						d.mining+=runs
						d.ore+=runs*4
					d.ore+=result.extra
					return "Bergbau · %d Erz · %d Sternsplitter"%[d.ore-ore,d.crystals-crystals]
				"fishing":
					var treasure:int=d.get("treasure",0)
					var count:int=d.get("fish",0)
					var cycle:Dictionary={"amount":1}
					for i in result.cycles:
						cycle.amount=1+result.tool_extra+int((result.start_visit+i)%3<result.yield_rank)
						preload("res://src/fishing.gd").land(d,cycle,model.rng)
					return "Angeln · %d Fische · %d Schätze"%[d.fish-count,d.get("treasure",0)-treasure]
	var roster:=preload("res://data/encounters.gd").species(d.zone)
	if not d.auto or roster.is_empty() or d.hp <= 0:
		return "Ruhezeit · kein Auto-Kampf"
	var left := mini(seconds,B.OFFLINE_LIMIT) * B.EFFICIENCY
	# Keep the original batch eligibility even when priority selects one target.
	var region:=roster
	if d.priority==1:
		var weakest:int=roster[0]
		for candidate in roster:
			if model.enemy(candidate).hp<=model.enemy(weakest).hp: weakest=candidate
		roster=[weakest]
	var cap:int=0
	for enemy in roster: cap=maxi(cap,B.XP_CAP[enemy])
	var start := d.duplicate(true)
	var xp := 0
	var stopped := false
	var count := 0
	T.setup(d)
	var timers:Array=[]
	timers.resize(12)
	timers.fill(0.0)
	while left > 0:
		var id:int = roster[count % roster.size()]
		var m:Dictionary = model.enemy(id)
		var s:Dictionary = model.stats(d)
		# Average critical and miss rates. At most one spell per creature.
		if roster.size()<=2 and count % 2 == 0 and left > 120 and d.level >= cap and damage_free(model,s,region):
			# Batch pairs when damage can only grow and no enemy gets to strike.
			var a:int = roster[0]
			var b:int = roster[-1]
			var ca := maxf(B.WALK_TIME+s.delay,model.enemy(a).respawn/2.0)
			var cb := maxf(B.WALK_TIME+s.delay,model.enemy(b).respawn/2.0)
			var pairs := floori(left/(ca+cb))
			model.loot(d,a,pairs)
			model.loot(d,b,pairs)
			count += pairs*2
			left -= pairs*(ca+cb)
			# Conserve mana against targets defeated with one ordinary strike.
			d.mp = minf(100,d.mp + pairs*(ca+cb)*s.mana)
			continue
		var chosen:=T.pick(d,timers,false,false,float(d.hp)/s.hp,false)
		var spell:=chosen>=0
		var bonus:float=T.power(d,chosen,false)*s.spell-1.0 if spell else 0.0
		var damage:float = s.atk * (1.0+0.75*s.crit) * s.hit * model.research_multiplier(d,id)
		var swings := maxi(1,ceili(m.hp / damage - bonus))
		var in_melee:bool = s.reach <= 60
		var needs_followup:bool = s.atk * (1.0+bonus) < m.hp
		if in_melee and needs_followup:
			swings = maxi(swings,2)
		var fight:float = swings * s.delay
		var cycle := maxf(B.WALK_TIME + fight,m.respawn/2.0)
		if left < cycle:
			break
		var attacks := floori(maxf(0.0,fight - (s.reach-m.reach)/70.0) / m.delay)
		# First contact is faster than a full repeat interval.
		if in_melee and needs_followup:
			attacks = maxi(1,attacks)
		var hp:float = d.hp
		# A lethal first contact must resolve before crediting an on-hit heal.
		if in_melee and attacks>0 and hp<=maxi(1,m.atk-s.defense):
			stopped=true
			break
		if spell: hp=minf(s.hp,hp+roundi(T.heal(d.job,chosen)*.01*s.hp))
		if spell: attacks=maxi(0,attacks-floori(T.shield(d.job,chosen)/m.delay))
		var pots:int = d.pots
		for i in attacks:
			hp -= maxi(1,m.atk-s.defense)
			if hp <= 0:
				stopped = true
				break
			if pots > 0 and hp*100 <= d.threshold*s.hp:
				pots -= 1
				hp = minf(s.hp,hp+roundi(s.hp*0.45))
		if stopped:
			break
		d.hp = roundi(hp)
		d.pots = pots
		if spell:
			T.advance_rotation(d,chosen)
			timers[chosen]=T.CD[chosen]
			d.mp-=T.MP[chosen]
			if chosen in [5,9]: d.mp+=24 if chosen==5 else 12
		for i in 12:
			if timers[i]>0: timers[i]=maxf(0,timers[i]-cycle)
		d.mp = minf(100,d.mp + cycle*s.mana)
		left -= cycle
		count += 1
		xp += model.kill(d,id)
	var suffix := " · Rückzug" if stopped else ""
	if d.get("echoash",0)>start.get("echoash",0):
		suffix+=" · %d Echoasche"%(d.echoash-start.get("echoash",0))
	if d.get("salt",0)>start.get("salt",0):
		suffix+=" · %d Rosensalz"%(d.salt-start.get("salt",0))
	if d.get("feather",0)>start.get("feather",0):
		suffix+=" · %d Sturmfedern"%(d.feather-start.get("feather",0))
	if d.get("silk",0)>start.get("silk",0):
		suffix+=" · %d Schilfseide"%(d.silk-start.get("silk",0))
	if d.level >= cap:
		suffix += " · EP-Limit %d" % cap
	if seconds > B.OFFLINE_LIMIT:
		suffix += " · 72h-Limit"
	return "%d Siege · %d EP · %d Gold · %d Erz · %d Tränke verbraucht%s" % [
		count,xp,d.gold-start.gold,d.ore-start.ore,start.pots-d.pots,suffix]

static func damage_free(model,s:Dictionary,roster:Array[int]) -> bool:
	for id in roster:
		var m:Dictionary = model.enemy(id)
		if s.atk * s.hit < m.hp or s.delay - (s.reach-m.reach)/70.0 >= m.delay:
			return false
	return true
