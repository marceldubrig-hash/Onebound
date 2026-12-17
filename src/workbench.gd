extends RefCounted

# Each profession owns its own active tool. No weapon fields are mutated.
const NAMES={"mining":"Spitzhacke","woodcutting":"Axt","fishing":"Angel"}
const TIERS=["Normal","Fein","Selten","Episch"]
const COLORS=[Color("ced8e2"),Color("64ebc4"),Color("83bfff"),Color("e991fc")]
const RUNES=["Leer","Wind","Ernte"]

static func active(d:Dictionary,job:String) -> Dictionary:
	return d.get("professions",{}).get(job,{}).get("tool",{})

static func save_tool(d:Dictionary,job:String,tool:Dictionary):
	if not d.has("professions"): d.professions={}
	if not d.professions.has(job): d.professions[job]={}
	d.professions[job].tool=tool

static func craft(d:Dictionary,job:String,rng:RandomNumberGenerator) -> String:
	if not NAMES.has(job): return "Unbekannter Beruf"
	if not active(d,job).is_empty(): return "Bereits ausgerüstet"
	if d.get("wood",0)<5 or d.ore<4: return "Du brauchst 5 Holz und 4 Erz"
	var roll:=rng.randi_range(0,99)
	var tier:=3 if roll<5 else (2 if roll<25 else 1)
	var speed:=rng.randi_range(4,8)+tier*2
	d.wood-=5
	d.ore-=4
	d.tool_serial=int(d.get("tool_serial",0))+1
	var tool:Dictionary={"id":job+"_"+str(d.tool_serial),"tier":tier,"plus":0,
		"base_speed":speed,"speed_bonus":speed*.01,"yield_bonus":int(tier==3),"socket":0}
	save_tool(d,job,tool)
	return "%s · %s angelegt"%[TIERS[tier],NAMES[job]]

static func refresh(tool:Dictionary):
	var plus:int=tool.get("plus",0)
	var socket:int=tool.get("socket",0)
	if not tool.has("base_speed"):
		tool.base_speed=roundi(tool.get("speed_bonus",0.0)*100)
		tool.base_yield=int(tool.get("yield_bonus",0))
	tool.speed_bonus=.01*(tool.base_speed+plus*2+10*int(socket==1))
	tool.yield_bonus=int(tool.get("base_yield",int(tool.get("tier",0)==3)))+int(socket==2)+int(plus>=6)

static func socket(d:Dictionary,job:String,rune:int) -> String:
	var tool:=active(d,job)
	if tool.is_empty(): return "Zuerst ein Werkzeug herstellen"
	if rune not in [1,2] or tool.get("socket",0)!=0: return "Sockel belegt"
	if d.runes<1: return "Eine freie Rune fehlt"
	d.runes-=1
	tool.socket=rune
	refresh(tool)
	return RUNES[rune]+" eingesetzt"

static func cost(d:Dictionary,tool:Dictionary,model) -> Dictionary:
	return model.forge_cost({"plus":tool.get("plus",0),"smith":d.smith})

static func upgrade(d:Dictionary,job:String,model,forced:int=0) -> String:
	var tool:=active(d,job)
	if tool.is_empty(): return "Zuerst ein Werkzeug herstellen"
	# Reuse weapon probabilities and guards on a detached workpiece.
	var work:Dictionary={"weapon":0,"weapons":1,"pity":0,"plus":tool.get("plus",0)}
	for key in ["gold","ore","smith","anchor","ward"]:
		work[key]=d.get(key,0)
	work.guard=d.get("tool_guard","")
	var message:String=model.forge(work,forced)
	if work.smith==d.smith: return message
	for key in ["gold","ore","smith","anchor","ward"]:
		d[key]=work[key]
	d.tool_guard=work.guard
	if d.get("guard","")!="" and d.get(d.guard,0)==0: d.guard=""
	if int(tool.get("plus",0))>=4 and work.plus==0:
		save_tool(d,job,{})
		return "Bruch · Ersatzwerkzeug aktiv"
	tool.plus=work.plus
	refresh(tool)
	return message.replace("Waffe",NAMES[job])
