extends RefCounted
# Per-slot binary envelope. Object deserialization is deliberately disabled.
const VERSION = 10
const MAX_BYTES = 2 * 1024 * 1024
const MAX_REVISION = 9_000_000_000_000_000
var root := "user://"

func path(slot:int) -> String:
	return root.path_join("onebound_%d.sav" % slot)

func checksum(bytes:PackedByteArray) -> PackedByteArray:
	var hash_context := HashingContext.new()
	hash_context.start(HashingContext.HASH_SHA256)
	hash_context.update(bytes)
	return hash_context.finish()

# Keep an authenticated, unsupported envelope distinguishable from damage.
func _inspect(file:String, slot:int) -> Dictionary:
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
	var version = data.get("version")
	if not version is int or version < 1:
		return {}
	if version > VERSION:
		return {"future":true}
	var revision = data.get("revision") if version >= 3 else 0
	if not revision is int or revision < 0 or revision >= MAX_REVISION:
		return {}
	if version >= 3 and revision == 0:
		return {}
	if not data.get("hero") is Dictionary:
		return {}
	var hero:Dictionary = data.hero
	var level = hero.get("level",1)
	var zone = hero.get("zone",0)
	if not hero.get("nick") is String or not hero.get("job") is int or hero.job not in range(4):
		return {}
	if not level is int or level < 1 or level > 105 or not zone is int or not preload("res://src/routes.gd").AREAS.has(zone):
		return {}
	if version == 1 and hero.has("coins"):
		if not hero.has("gold"):
			hero.gold = hero.coins
		hero.erase("coins")
	return {"hero":hero,"revision":revision,"version":version,"bytes":digest+body}

func decode(file:String, slot:int) -> Dictionary:
	return _inspect(file,slot).get("hero",{})

func _pick(primary:Dictionary, backup:Dictionary) -> Dictionary:
	if primary.get("future",false) or backup.get("future",false):
		return {"future":true}
	if int(backup.get("revision",-1)) > int(primary.get("revision",-1)):
		return backup
	return primary

func read(slot:int) -> Dictionary:
	if slot not in range(1,4):
		return {}
	return _pick(_inspect(path(slot),slot),_inspect(path(slot)+".bak",slot)).get("hero",{})

func _stage_bytes(dest:String, bytes:PackedByteArray) -> bool:
	var f := FileAccess.open(dest,FileAccess.WRITE)
	if not f:
		return false
	f.store_buffer(bytes)
	f.flush()
	var ok := f.get_error() == OK
	f.close()
	return ok and FileAccess.get_file_as_bytes(dest) == bytes

func replace(file:String, body:PackedByteArray, slot:int) -> bool:
	var tmp := file + ".new"
	if body.size() + 32 > MAX_BYTES or not _stage_bytes(tmp,checksum(body)+body):
		return false
	if decode(tmp,slot).is_empty():
		return false
	return DirAccess.rename_absolute(tmp,file) == OK

func write(slot:int, hero:Dictionary) -> bool:
	if slot not in range(1,4):
		return false
	var primary := path(slot)
	var backup := primary + ".bak"
	var previous := _pick(_inspect(primary,slot),_inspect(backup,slot))
	if previous.get("future",false):
		return false
	# Don't silently create a new character over two damaged copies.
	if previous.is_empty() and (FileAccess.file_exists(primary) or FileAccess.file_exists(backup)):
		return false
	var next_revision := int(previous.get("revision",0))+1
	if next_revision >= MAX_REVISION:
		return false
	if previous.has("version") and previous.version < VERSION:
		var archive := primary + (".v%d"%previous.version if previous.version>=3 else ".legacy")
		if not FileAccess.file_exists(archive):
			if not _stage_bytes(archive + ".new",previous.bytes):
				return false
			if DirAccess.rename_absolute(archive + ".new",archive) != OK:
				return false
	var body := var_to_bytes({"slot":slot,"version":VERSION,"revision":next_revision,"hero":hero})
	# Commit on the first successful rename. If interrupted here, read picks
	# the committed backup over the previous primary by its newer revision.
	if not replace(backup,body,slot):
		return false
	if not replace(primary,body,slot):
		push_warning("Hauptkopie für Platz %d konnte nicht aktualisiert werden; Reservekopie ist gültig." % slot)
	return true
