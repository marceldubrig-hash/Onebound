extends SceneTree
# Fixed loadouts, no admin overrides. Run separately from functional acceptance.
const Gate=preload("res://src/gate.gd")
const Field=preload("res://src/field.gd")
const Model=preload("res://src/model.gd")
func _initialize():
	var m=Model.new()
	if "--compare" in OS.get_cmdline_user_args():
		compare(m)
		quit()
		return
	for level in [12,18,25]:
		for job in 4:
			var results:=[]
			for tier in 5:
				var wins:=0
				var pots:=0
				for run in 20:
					var trial_seed:int=100000*level+job*1000+tier*20+run
					seed(trial_seed)
					m.rng.seed=trial_seed
					var d=m.fresh("Reise",job)
					d.zone=3
					d.level=level
					d.weapons=3
					d.weapon=1
					d.plus=3
					d.armors=3
					d.armor=1
					d.skill=1
					d.auto=true
					d.hp=m.stats(d).hp
					var f=Field.new()
					f.setup(d,m,812)
					f.challenge(tier)
					for tick in 360:
						f.tick(.25)
						if d.boss or f.state=="dead": break
					if d.boss: wins+=1
					pots+=5-d.pots
				results.append("%d/%d"%[wins,pots])
			print(level," ",job," ",results)
	quit()
class Probe extends "res://src/field.gd":
	var trace:=false
	var hits:=0
	var shields:=0
	func _hit(atk:int):
		var before:int=d.hp
		var guarded:=_shield>0 or state=="block"
		super._hit(atk)
		if guarded: shields+=1
		else: hits+=1
		if trace: print("hit ",before," -> ",d.hp," guarded=",guarded," pots=",d.pots)
	func heal():
		var before:int=d.hp
		super.heal()
		if trace: print("pot ",before," -> ",d.hp," left=",d.pots)

func compare(m):
	for level in [12,18]:
		var tier:=3 if level==12 else 4
		for mode in ["base","armor","vit","dex","50%","75%"]:
			var wins:=0
			var pots:=0
			var hits:=0
			var shields:=0
			for run in 20:
				var n:int=100000*level+1000+tier*20+run
				seed(n)
				m.rng.seed=n
				var d=m.fresh("Probe",1)
				d.zone=3
				d.level=level
				d.weapons=3
				d.weapon=1
				d.plus=3
				d.armors=3
				d.armor=1
				d.skill=1
				d.auto=true
				match mode:
					"armor":
						d.armor=2
						d.armors=7
					"vit": d.attributes=[0,0,0,level-1,0,0]
					"dex": d.attributes=[0,level-1,0,0,0,0]
					"50%": pass
					"75%": pass
				d.hp=m.stats(d).hp
				var f=Probe.new()
				f.trace=mode=="base" and run==0
				f.setup(d,m,812)
				f.challenge(tier,50 if mode=="50%" else (75 if mode=="75%" else -1))
				for tick in 360:
					f.tick(.25)
					if d.boss or f.state=="dead": break
				wins+=int(d.boss)
				pots+=5-d.pots
				hits+=f.hits
				shields+=f.shields
			print(level," ",mode," wins=",wins," pots=",pots," hits=",hits," guarded=",shields)
