extends RefCounted
# Per hero, one entry per species. Baits are reusable lures.
const NAMES = ["Sonnenstint","Jadekarpfen","Mondaal","Sternwal","Weidensilber","Glasgrundel"]
const BAIT = ["Brot","Glanzfliege","Mondwurm"]
const DEPTH = ["Ufer","Mitte","Grund"]
const LENGTH = [9,28,47,105,22,17]
const DENSITY = [0.009,0.021,0.003,0.028,0.012,0.008]

static func land(d:Dictionary, result:Dictionary, rng:RandomNumberGenerator) -> String:
	var depth:int = d.get("depth",0)
	var bait:int = d.get("bait",0)
	var book:Dictionary = d.get("catches",{})
	var summary := ""
	for i in int(result.amount):
		var star := rng.randf() < (0.004 if bait==2 and depth==2 else 0.0004)
		var species:int = 3 if star else (depth if rng.randf()<0.65 else rng.randi_range(0,2))
		if d.get("zone",0)==preload("res://src/routes.gd").FORD and not star:
			if rng.randf()<(0.42 if bait==1 and depth==0 else 0.14): species=4
		if d.get("zone",0)==preload("res://src/routes.gd").RAIN and not star:
			if rng.randf()<(0.36 if bait==2 and depth==1 else 0.08): species=5
		var cm := roundi(LENGTH[species]*rng.randf_range(0.82,1.58)*(1.12 if bait==species else 1.0))
		var grams := roundi(pow(cm,3)*DENSITY[species]*rng.randf_range(.85,1.15))
		var entry:Dictionary = book.get(species,{"count":0,"cm":0,"grams":0})
		entry.count+=1
		entry.cm=maxi(entry.cm,cm)
		entry.grams=maxi(entry.grams,grams)
		book[species]=entry
		if i==0 or star: summary="%s · %d cm · %d g"%[NAMES[species],cm,grams]
	d.catches=book
	d.fish=int(d.get("fish",0))+int(result.amount)
	if rng.randf() < (0.045 if bait==1 else 0.015):
		d.treasure=int(d.get("treasure",0))+1
		d.gold+=25
		var seal := "anchor" if rng.randf()<0.2 else "ward"
		d[seal]=int(d.get(seal,0))+1
		return "Schatz · 25 Gold + "+("Anker" if seal=="anchor" else "Siegel")
	return summary
