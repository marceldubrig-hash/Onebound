extends Node
## „Der Kiesel im Mond“ – generated once at launch, voices played by Godot's mixer.
## Each row spans 8 eighth notes, entries are semitones above D4. -99 = rest.
const SONG = [
	[0,-99,7,9,14,-99,-99,12], [9,-99,7,-99,-99,4,2,-99],
	[4,7,9,-99,7,-99,4,2], [0,-99,-99,-99,-99,-99,-99,-99],
	[12,-99,14,16,19,-99,-99,16], [14,-99,12,-99,9,12,7,-99],
	[4,-99,2,4,7,-99,2,-99], [0,-99,-99,-99,-99,2,4,7]
]
const NIGHT = [
	[9,-99,12,9,7,-99,4,7], [9,-99,14,-99,12,-99,9,7],
	[4,7,9,-99,12,-99,14,16], [14,-99,-99,12,9,-99,-99,-99],
	[16,-99,19,16,14,-99,12,9], [7,-99,9,12,14,-99,-99,-99],
	[12,-99,9,-99,7,4,7,-99], [9,-99,-99,-99,-99,-99,7,4]
]
const LOW = [0,-3,-5,0,-8,-3,-5,0]
const DUSK = [-3,-3,-8,-5,-3,-8,-5,-3]
const RATE = 22050
var bank := {}
var voices: Array[AudioStreamPlayer] = []
var rng := RandomNumberGenerator.new()
var pressure := 0.0
var wanted := 0.0

func combat(id:int) -> void:
	wanted=2.0 if id==6 else (1.0 if id>=0 else 0.0)

var zone := -1
var muted := false
var beat := 0
var remaining := 0.0
var pending: Array = []
var last_event := {}
var foot := 0

func start() -> void:
	if not bank.is_empty():
		return
	rng.seed = 19282
	for id in ["silk","air","skin","wood","bell","rush","grit","iron","drop","paper"]:
		bank[id] = _make(id)
	for i in 20:
		var v := AudioStreamPlayer.new()
		add_child(v)
		voices.append(v)
	set_process(true)

func _make(id: String) -> AudioStreamWAV:
	var length: float = {"silk":1.8,"air":2.4,"skin":0.55,"wood":0.11,"bell":1.25,"rush":0.32,"grit":0.14,"iron":0.74,"drop":0.19,"paper":0.21}[id]
	var data := PackedByteArray()
	var n := int(length*RATE)
	data.resize(n*2)
	var breeze := 0.0
	for i in n:
		var t := float(i)/RATE
		var noise := rng.randf_range(-1,1)
		breeze = lerpf(breeze,noise,0.12)
		var a := TAU*293.665*t
		var s := 0.0
		match id:
			"silk":
				s = sin(a+0.12*sin(a*2.0)*exp(-9*t))*exp(-2.6*t)
				s += (0.46*sin(2.004*a)+0.23*sin(3.008*a)+noise*0.2*exp(-48*t))*exp(-7*t)
			"air":
				a += sin(t*31)*0.115*sin(t*3) - 0.9*exp(-20*t)
				s = (sin(a)+0.22*sin(2*a)+0.17*breeze)*pow(sin(PI*t/length),1.2)
			"skin":
				s = (sin(TAU*88*t-2.6*exp(-55*t))+noise*0.36*exp(-52*t))*exp(-11*t)
			"wood":
				s = (sin(2.5*a)+0.32*sin(4.37*a)+noise*0.18)*exp(-45*t)
			"bell":
				s = (0.8*sin(2*a)+0.47*sin(4.04*a)+0.25*sin(5.71*a)*exp(-6*t))*exp(-3.1*t)
			"grit":
				s = (breeze*2.7 + noise*0.23 + 0.31*sin(a*0.47))*exp(-26*t)
			"iron":
				s = (sin(1.43*a)*0.51 + sin(3.83*a)*0.55 + sin(6.6*a)*0.32 + noise*0.33*exp(-48*t))*exp(-8*t)
			"drop":
				s = sin(a*(0.78+t*3.1))*sin(t*PI/length)*exp(-6*t)
			"paper":
				s = (noise*0.28+breeze*1.6)*sin(t*PI/length)*(0.65+0.29*sin(51*t))
			"rush":
				s = (breeze*2.4+sin(a*0.44+8*t*t)*0.4)*sin(PI*t/length)*exp(-4*t)
		s *= minf(1,t*480)*minf(1,(length-t)*45)
		data.encode_s16(i*2,clampi(roundi(s*19000),-32767,32767))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	return wav

func set_zone(next: int) -> void:
	wanted=0.0
	if next != zone:
		zone = clampi(next,-1,14)
		beat = 0
		remaining = 0.0

func mute(value: bool) -> void:
	muted = value
	if value:
		pending.clear()
		last_event.clear()
		for v in voices:
			v.stop()

func _note(id: String, key: float, db: float) -> void:
	if muted:
		return
	for v in voices:
		if not v.playing:
			v.stream = bank[id]
			v.pitch_scale = pow(2.0,key/12)
			v.volume_db = db
			v.play()
			break

# Hold delayed notes on this node only. Pausing, muting and closing cancel
# tails without timers firing against a freed scene or stale playback handles.
func _later(time: float, id: String, key: float, db: float) -> void:
	if pending.size() < 32:
		pending.append([time,id,key,db])

func _arp(id: String, keys: Array, db: float, gap := 0.09) -> void:
	_note(id,keys[0],db)
	for i in range(1,keys.size()):
		_later(i*gap,id,keys[i],db-i*0.6)

func sfx(kind: String) -> void:
	if muted or bank.is_empty():
		return
	var now := Time.get_ticks_msec()
	var interval := 100 if kind in ["step","ladder","hit"] else 30
	if now - int(last_event.get(kind,-1000)) < interval:
		return
	last_event[kind] = now
	if kind.begins_with("adm:"):
		_note("wood",3,-23)
		return
	if kind.begins_with("job") or kind.begins_with("slot") and kind != "slots":
		_note("silk",[0,4,7,9][clampi(kind.right(1).to_int(),0,3)],-16)
		return
	if kind.begins_with("armor"):
		_note("paper",-2,-15)
		_later(0.08,"iron",2,-24)
		return
	if kind.begins_with("go"):
		kind = "gate"
	match kind:
		"timing_hit": _note("bell",12,-23)
		"cast":
			_note("rush",4,-21)
			_later(.26,"drop",-5,-16)
		"catch": _arp("drop",[2,9,14],-16,.065)
		"step","ladder":
			foot = 1-foot
			_note("wood" if kind=="ladder" else "grit",rng.randf_range(-6,-4)+3*foot,-24 if kind=="ladder" else -19)
		"jump":
			_note("rush",6,-15)
			_note("drop",-10,-21)
		"land":
			_note("grit",-6,-11)
			_note("skin",6,-20)
		"hit","hurt":
			_note("grit",3,-11)
			_note("skin",rng.randf_range(3,6),-12)
		"attack0":
			_note("rush",5,-11)
			_later(0.10,"iron",4,-23)
		"attack1":
			_note("silk",-2,-17)
			_note("paper",9,-11)
		"attack2":
			_note("rush",1,-15)
			_note("bell",-5,-22)
		"attack3":
			_note("drop",1,-15)
			_later(0.10,"silk",7,-20)
		"skill0","skill":
			_note("rush",-7,-10)
			_later(0.15,"iron",-6,-14)
			_later(0.21,"skin",-5,-13)
		"skill1":
			_arp("paper",[-1,4,10],-11,0.07)
			_note("silk",14,-16)
		"skill2":
			_arp("bell",[-5,2,7],-18)
			_note("rush",-6,-11)
		"skill3":
			_arp("drop",[4,7,14,19],-16,0.07)
			_note("air",7,-19)
		"block":
			_note("iron",-4,-13)
			_note("wood",-10,-15)
		"death":
			_note("skin",-7,-12)
			_arp("silk",[4,0,-5,-12],-14,0.24)
		"respawn","begin":
			_arp("silk",[0,7,14],-16,0.15)
			_note("air",0,-19)
		"level":
			_arp("bell",[0,4,7,12],-16,0.11)
			_later(0.33,"silk",0,-13)
		"heal":
			_arp("drop",[-4,3,7],-14,0.1)
		"chop": _arp("wood",[-9,-4],-15,0.07)
		"loot_rare": _arp("bell",[7,12,16,19],-16,0.07)
		"loot","buy","claim":
			_arp("bell",[7,14],-20,0.06)
		"chest":
			_note("wood",-9,-14)
			_later(0.12,"paper",-9,-14)
			_later(0.29,"bell",9,-16)
		"forge_ok","forge_fail","upgrade":
			_note("iron",-2,-12)
			_note("skin",0,-15)
			if kind=="forge_ok":
				_later(0.20,"bell",4,-16)
				_later(0.32,"bell",12,-16)
			elif kind=="forge_fail":
				_later(0.17,"iron",-11,-17)
				_later(0.26,"grit",-9,-10)
		"denied": _arp("wood",[-5,-11],-17)
		"dig","mine":
			_note("iron",rng.randf_range(-8,-5),-17)
			_later(0.07,"grit",0,-12)
			_later(0.15,"grit",6,-16)
		"forge","workshop": _arp("iron",[-6,1],-20,0.12)
		"socket": _arp("bell",[2,9],-18)
		"train": _arp("silk",[-5,0],-16)
		"bell": _arp("bell",[-12,-5],-14,0.24)
		"gate","again":
			_note("rush",-9,-13)
			_later(0.13,"wood",-10,-16)
			_later(0.21,"wood",-8,-20)
		"save": _arp("silk",[7,12],-18,0.05)
		"bag","open","quest","map","read","menu","settings","slots","admin","automation":
			_note("paper",3,-16)
			_note("wood",2,-24)
		"title","close","leave_lab": _note("paper",-4,-17)
		"female","face","skin","hair","color","eyes": _note("drop",rng.randf_range(7,11),-21)
		"auto","auto_skill","avoid_boss","threshold","priority","eco","mute": _arp("wood",[1,6],-23,0.048)
		_: _note("wood",-4,-20)

func _process(delta: float) -> void:
	if muted or bank.is_empty():
		return
	for i in range(pending.size()-1,-1,-1):
		var cue: Array = pending[i]
		cue[0] -= delta
		if cue[0] <= 0:
			_note(cue[1],cue[2],cue[3])
			pending.remove_at(i)
	pressure=move_toward(pressure,wanted,delta*1.35)
	remaining -= delta
	if remaining > 0:
		return
	remaining = maxf(remaining,-0.05)+30.0/[66,80,94,99,110,72,61,83,104,75,92,112,68,88,74,84][zone+1]
	var bar := (beat >> 3) % 8
	var sub := beat % 8
	var shadow := zone >= 3 or (zone > 0 and beat >= 64)
	var score: Array = NIGHT if shadow else SONG
	var low: int = (DUSK if shadow else LOW)[bar]
	var key: int = score[bar][sub]
	if zone==1 and sub in [1,5]: _note("wood",low+7,-25)
	if zone==2 and sub in [0,3,7]: _note("drop",low+sub,-26)
	if zone==3 and sub==0: _note("bell",low-12,-19)
	if zone==0 and sub==3: _note("air",low+12,-29)
	if pressure>0.01 and sub in [0,3,4,6]:
		_note("skin",-5 if sub==0 else 3,-36+22*minf(pressure,1))
		if pressure>1:
			_note("iron",low-7,-39+21*(pressure-1))
			if sub==0: _note("air",low-12,-35+20*(pressure-1))
	if zone==14:
		if sub in [0,4]:
			_note("air",low+7,-25)
			_later(.12,"air",low+12,-27)
		if sub in [2,3,7]:
			var chime:int=low+[19,15,12][[2,3,7].find(sub)]
			_note("bell",chime,-22)
			_later(.36,"air",chime-12,-28)
		beat=(beat+1)%128
		return
	if zone==13:
		if sub in [0,5]: _note("iron",low,-27)
		if sub in [1,3,6]:
			var pitch:int=low+[12,13,19][[1,3,6].find(sub)]
			_note("air",pitch,-21)
			_later(.32,"bell",pitch-12,-28)
		beat=(beat+1)%128
		return
	if zone==12:
		if sub in [0,4]: _note("wood",low,-24)
		if sub in [0,2,5,6]:
			var tone:int=low+[12,17,21,19][[0,2,5,6].find(sub)]
			_note("bell",tone,-24)
			_later(.17,"drop",tone-7,-27)
		beat=(beat+1)%128
		return
	if zone==11:
		if sub==0: _note("air",low,-25)
		if sub in [1,4,7]:
			var pitch:int=LOW[bar]+[12,19,14][[1,4,7].find(sub)]
			_note("drop",pitch,-21)
			_later(.27,"bell",pitch+5,-30)
		beat=(beat+1)%128
		return
	if zone==10:
		if sub in [0,3,5]: _note("skin",low+4,-22)
		if sub in [1,2,4,7]:
			var wind_note:int=low+[19,15,12,17][[1,2,4,7].find(sub)]
			_note("air",wind_note,-21)
			_later(.14,"wood",wind_note-12,-28)
		beat=(beat+1)%128
		return
	if zone==9:
		if sub in [0,4]: _note("wood",LOW[bar],-22)
		if sub in [1,3,6]:
			_note("silk",LOW[bar]+[7,14,12][[1,3,6].find(sub)],-21)
			_later(.27,"air",LOW[bar]+19,-30)
		beat=(beat+1)%128
		return
	if zone==8:
		if sub==0: _note("air",low-5,-24)
		if sub in [2,3,6]:
			_note("iron",low+sub,-28)
			_later(.26,"bell",low+12+(7 if sub==6 else 0),-26)
		beat=(beat+1)%128
		return
	if zone==7:
		if sub in [0,3,6]: _note("wood",low+7,-25)
		if sub in [1,4,5,7]:
			var pitch:int=LOW[bar]+[12,19,17,14][[1,4,5,7].find(sub)]
			_note("air",pitch,-21)
			if sub==7: _later(.16,"silk",pitch-7,-27)
		beat=(beat+1)%128
		return
	if zone==6:
		if sub==0: _note("silk",LOW[bar],-22)
		if sub in [2,5,7]:
			var tone:int=LOW[bar]+[7,12,16][[2,5,7].find(sub)]
			_note("drop",tone,-23)
			_later(.19,"air",tone+5,-30)
		beat=(beat+1)%128
		return
	if zone==5:
		if sub==0: _note("air",low-12,-19)
		if sub in [1,4,6]:
			_note("drop",low+7,-23)
			_later(.37,"bell",low+12+(5 if sub==4 else 0),-29)
		beat=(beat+1)%128
		return
	if zone == 4:
		# Sparse, resonant answer from the far wall of the quarry.
		if sub == 0:
			_note("air",low-7,-19)
			_note("skin",-5,-21)
		if sub in [2,6] and key > -99:
			_note("bell",key-12,-24)
			_later(0.29,"bell",key-12.09,-32)
		if sub == 4:
			_note("silk",low,-18)
		beat = (beat+1)%128
		return
	if sub == 0:
		_note("silk",low-12,-15)
		_note("air",low,-22)
	if sub == 4 or (zone > 0 and sub in [2,6]):
		_note("silk",low-5,-23)
	if key > -99:
		_note("silk",key,-15 if sub % 2 == 0 else -18)
		if beat >= 64 and sub in [0,4]:
			_note("air",key,-19)
	elif sub >= 2 and score[bar][sub-2] > -99:
		_note("silk",score[bar][sub-2]+0.04,-30)
	if zone == -1 and sub == 0 and bar in [0,4]:
		_note("bell",key,-26)
	if zone == 0 and sub == 6 and bar % 2:
		_note("wood",-8,-30)
	if zone > 0:
		if sub in [0,4] or (bar % 2 == 1 and sub == 7):
			_note("skin",0 if sub == 0 else 4,-16 if sub == 0 else -22)
		if sub in [2,6] or (zone == 3 and sub == 3):
			_note("wood",-6,-25)
	beat = (beat+1)%128

func shutdown() -> void:
	set_process(false)
	mute(true)
	for v in voices:
		v.stream = null

func _exit_tree() -> void:
	shutdown()
	voices.clear()
	bank.clear()
