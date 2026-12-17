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
var zone := -1
var muted := false
var beat := 0
var remaining := 0.0

func start() -> void:
	if not bank.is_empty():
		return
	rng.seed = 19282
	for id in ["silk","air","skin","wood","bell","rush"]:
		bank[id] = _make(id)
	for i in 20:
		var v := AudioStreamPlayer.new()
		add_child(v)
		voices.append(v)
	set_process(true)

func _make(id: String) -> AudioStreamWAV:
	var length: float = {"silk":1.8,"air":2.4,"skin":0.55,"wood":0.11,"bell":1.25,"rush":0.32}[id]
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
	if next != zone:
		zone = clampi(next,-1,3)
		beat = 0
		remaining = 0.0

func mute(value: bool) -> void:
	muted = value
	if value:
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

func sfx(kind: String) -> void:
	match kind:
		"hit":
			_note("rush",7,-8)
			_note("skin",rng.randf_range(3,6),-10)
		"loot":
			_note("bell",7,-17)
			_note("bell",14,-21)
		"click": _note("wood",-4,-20)
		"forge":
			_note("bell",-5,-9)
			_note("wood",-8,-10)
			_note("skin",0,-9)
		"skill":
			_note("rush",-7,-7)
			_note("silk",12,-12)
			_note("bell",2,-14)

func _process(delta: float) -> void:
	if muted or bank.is_empty():
		return
	remaining -= delta
	if remaining > 0:
		return
	remaining = maxf(remaining,-0.05)+30.0/[66,80,94,99,110][zone+1]
	var bar := (beat >> 3) % 8
	var sub := beat % 8
	var shadow := zone == 3 or (zone > 0 and beat >= 64)
	var score: Array = NIGHT if shadow else SONG
	var low: int = (DUSK if shadow else LOW)[bar]
	var key: int = score[bar][sub]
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

func _exit_tree():
	mute(true)
	for v in voices: v.stream=null
	voices.clear()
	bank.clear()
