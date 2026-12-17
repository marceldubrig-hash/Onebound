extends RefCounted
# Per-slot binary envelope. Object deserialization is deliberately disabled.
const VERSION = 2
const MAX_BYTES = 2 * 1024 * 1024
var root := "user://"

func path(slot:int) -> String:
	return root.path_join("onebound_%d.sav" % slot)

func decode(file:String, slot:int) -> Dictionary:
	if not FileAccess.file_exists(file):
		return {}
	var f := FileAccess.open(file, FileAccess.READ)
	if not f or f.get_length() < 33 or f.get_length() > MAX_BYTES:
		return {}
	var digest := f.get_buffer(32)
	var body := f.get_buffer(f.get_length() - 32)
	if digest != checksum(body):
		return {}
	var data = bytes_to_var(body)
	if not data is Dictionary or data.get("slot") != slot:
		return {}
	if data.get("version",0) not in [1,VERSION] or not data.get("hero") is Dictionary:
		return {}
	var hero:Dictionary = data.hero
	if not hero.get("nick") is String or not hero.get("job") is int or hero.job not in range(4):
		return {}
	if hero.get("level",1) not in range(1,100) or hero.get("zone",0) not in range(4):
		return {}
	if data.version == 1 and hero.has("coins"):
		hero.gold = hero.coins
		hero.erase("coins")
	return hero

func checksum(bytes:PackedByteArray) -> PackedByteArray:
	var hash_context := HashingContext.new()
	hash_context.start(HashingContext.HASH_SHA256)
	hash_context.update(bytes)
	return hash_context.finish()

func read(slot:int) -> Dictionary:
	if slot not in range(1,4):
		return {}
	var hero := decode(path(slot),slot)
	if hero.is_empty():
		hero = decode(path(slot)+".bak",slot)
	return hero

func replace(file:String, body:PackedByteArray, slot:int) -> bool:
	var tmp := file + ".new"
	var f := FileAccess.open(tmp,FileAccess.WRITE)
	if not f:
		return false
	f.store_buffer(checksum(body))
	f.store_buffer(body)
	f.flush()
	f.close()
	if decode(tmp,slot).is_empty():
		return false
	return DirAccess.rename_absolute(tmp,file) == OK

func write(slot:int, hero:Dictionary) -> bool:
	if slot not in range(1,4):
		return false
	var body := var_to_bytes({"slot":slot,"version":VERSION,"hero":hero})
	if not replace(path(slot),body,slot):
		return false
	# Mirror the same committed rewards. A damaged primary must not replay a claim.
	if not replace(path(slot)+".bak",body,slot):
		push_warning("Reservekopie für Platz %d konnte nicht aktualisiert werden." % slot)
	return true
