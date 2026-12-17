extends SceneTree
# Fixed loadouts, no admin overrides. Run separately from functional acceptance.
const Gate=preload("res://src/gate.gd")
const Field=preload("res://src/field.gd")
const Model=preload("res://src/model.gd")
func _initialize():
	var m=Model.new()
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
