extends SceneTree
const Store = preload("res://src/slot_store.gd")
var failures := 0
var checks := 0

func check(ok:bool, label:String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ",label)

func raw(file:String,bytes:PackedByteArray) -> void:
	var f := FileAccess.open(file,FileAccess.WRITE)
	f.store_buffer(bytes)
	f.close()

func _initialize() -> void:
	var s = Store.new()
	s.root = "user://save_v3_test_%s" % str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(s.root)
	var old := {"nick":"Alt","job":2,"level":99,"zone":3,"coins":33,"saved_at":100,"profession_data":{"ore":7}}
	var v1 := var_to_bytes({"slot":1,"version":1,"hero":old})
	check(s.replace(s.path(1),v1,1),"write legacy envelope")
	var migrated:Dictionary = s.read(1)
	check(migrated.get("gold")==33 and not migrated.has("coins") and migrated.get("profession_data")==old.profession_data,"deterministic lossless v1 migration")
	check(s.read(1)==migrated,"read idempotent")
	migrated.level=105
	check(s.write(1,migrated) and s.read(1)==migrated,"105 round trip")
	check(FileAccess.get_file_as_bytes(s.path(1)+".legacy")==s.checksum(v1)+v1,"original archive")
	var v2:=var_to_bytes({"slot":2,"version":2,"hero":{"nick":"Zwei","job":0,"level":100,"zone":0,"gold":9}})
	check(s.replace(s.path(2),v2,2) and s.read(2).get("level")==100,"100 and v2 supported")
	migrated.saved_at=200
	migrated.gold=40
	var interrupted:=var_to_bytes({"slot":1,"version":3,"revision":2,"hero":migrated})
	check(s.replace(s.path(1)+".bak",interrupted,1) and s.read(1).get("saved_at")==200,"new backup wins after interrupted mirror")
	raw(s.path(1),PackedByteArray([0]))
	check(s.read(1).get("gold")==40 and s.read(1).get("saved_at")==200,"corrupt primary does not replay claimed window")
	var foreign:=FileAccess.get_file_as_bytes(s.path(1)+".bak")
	raw(s.path(2)+".bak",foreign)
	check(s.read(2).get("nick")=="Zwei","foreign backup cannot replace slot 2")
	var future:=var_to_bytes({"slot":3,"version":500,"hero":migrated})
	raw(s.path(3),s.checksum(future)+future)
	check(s.read(3).is_empty() and not s.write(3,migrated) and FileAccess.get_file_as_bytes(s.path(3))==s.checksum(future)+future,"future primary never overwritten")
	raw(s.path(1)+".bak",PackedByteArray([0]))
	check(not s.write(1,migrated),"both corrupt copies protected")
	var legacy4=var_to_bytes({"slot":3,"version":4,"revision":45,"hero":migrated})
	raw(s.path(3),s.checksum(legacy4)+legacy4)
	check(s.read(3)==migrated and s.write(3,migrated),"v4 to v5")
	check(FileAccess.get_file_as_bytes(s.path(3)+".v4")==s.checksum(legacy4)+legacy4,"byte exact v4 archive")
	check(s._inspect(s.path(3),3).version==15 and s.read(3)==migrated,"v15 round trip")
	var v5=var_to_bytes({"slot":3,"version":5,"revision":48,"hero":migrated})
	raw(s.path(3),s.checksum(v5)+v5)
	var upgraded=s.read(3)
	upgraded.zone=5
	check(s.write(3,upgraded) and s.read(3).zone==5,"migrate v5 and enter gorge")
	check(FileAccess.get_file_as_bytes(s.path(3)+".v5")==s.checksum(v5)+v5,"archive v5 before gorge")
	var v6=var_to_bytes({"slot":3,"version":6,"revision":60,"hero":upgraded})
	raw(s.path(3),s.checksum(v6)+v6)
	var ford=s.read(3)
	ford.zone=6
	check(s.write(3,ford) and s.read(3).zone==6,"v6 to v15")
	check(FileAccess.get_file_as_bytes(s.path(3)+".v6")==s.checksum(v6)+v6,"archive v6")
	ford.bestiary=[1,2,3,4,5,6,77]
	var v7=var_to_bytes({"slot":3,"version":7,"revision":80,"hero":ford})
	raw(s.path(3),s.checksum(v7)+v7)
	var current=preload("res://src/model.gd").new()
	current.store=s
	var reed=current.load_slot(3)
	check(reed.bestiary==[1,2,3,4,5,6,77,0,0,0,0,0,0,0,0],"preserve Ko and extend ledger")
	reed.zone=7
	check(current.save(3,reed) and current.load_slot(3).zone==7,"v7 to v15")
	check(FileAccess.get_file_as_bytes(s.path(3)+".v7")==s.checksum(v7)+v7,"archive v7")
	var v8=var_to_bytes({"slot":3,"version":8,"revision":90,"hero":reed})
	raw(s.path(3),s.checksum(v8)+v8)
	var vault=current.load_slot(3)
	vault.zone=8
	check(current.save(3,vault) and current.load_slot(3).zone==8,"v8 to v15")
	check(FileAccess.get_file_as_bytes(s.path(3)+".v8")==s.checksum(v8)+v8,"archive v8")
	var v9=var_to_bytes({"slot":3,"version":9,"revision":100,"hero":vault})
	raw(s.path(3),s.checksum(v9)+v9)
	var ridge=current.load_slot(3)
	ridge.zone=9
	check(current.save(3,ridge) and current.load_slot(3).zone==9,"v9 to v15")
	check(FileAccess.get_file_as_bytes(s.path(3)+".v9")==s.checksum(v9)+v9,"archive v9")
	ridge.bestiary=[1,2,3,4,5,6,77,8,9]
	ridge.bestiary_ledger={"dochtmotte":{"silk":7}}
	var v10=var_to_bytes({"slot":3,"version":10,"revision":110,"hero":ridge})
	raw(s.path(3),s.checksum(v10)+v10)
	var wind=current.load_slot(3)
	check(wind.bestiary==[1,2,3,4,5,6,77,8,9,0,0,0,0,0,0] and wind.bestiary_ledger==ridge.bestiary_ledger,"v10 records preserved")
	wind.zone=10
	check(current.save(3,wind) and current.load_slot(3).zone==10,"v10 to v15")
	check(FileAccess.get_file_as_bytes(s.path(3)+".v10")==s.checksum(v10)+v10,"archive v10")
	wind.catches={4:{"count":7,"cm":27,"grams":89}}
	var v11=var_to_bytes({"slot":3,"version":11,"revision":120,"hero":wind})
	raw(s.path(3),s.checksum(v11)+v11)
	var rain=current.load_slot(3)
	rain.zone=11
	check(current.save(3,rain) and current.load_slot(3).catches==wind.catches and current.load_slot(3).zone==11,"v11 to v15")
	check(FileAccess.get_file_as_bytes(s.path(3)+".v11")==s.checksum(v11)+v11,"archive v11")
	rain.bestiary=rain.bestiary.slice(0,11)
	rain.rain_chord=1
	var v12=var_to_bytes({"slot":3,"version":12,"revision":130,"hero":rain})
	raw(s.path(3),s.checksum(v12)+v12)
	var salt=current.load_slot(3)
	check(salt.bestiary==rain.bestiary+[0,0,0,0] and salt.rain_chord==1,"v12 ledger and bell")
	salt.zone=12
	check(current.save(3,salt) and current.load_slot(3).zone==12,"v13 location")
	check(FileAccess.get_file_as_bytes(s.path(3)+".v12")==s.checksum(v12)+v12,"archive v12")
	salt.salt=37
	salt.seams=255
	var v13=var_to_bytes({"slot":3,"version":13,"revision":140,"hero":salt})
	raw(s.path(3),s.checksum(v13)+v13)
	var ember=current.load_slot(3)
	check(ember.salt==37 and ember.seams==255 and not ember.has("opal"),"preserve v13 materials")
	ember.zone=13
	ember.opal=72
	ember.seams|=512
	check(current.save(3,ember) and current.load_slot(3).seams==767 and current.load_slot(3).opal==72,"v14 opal")
	check(FileAccess.get_file_as_bytes(s.path(3)+".v13")==s.checksum(v13)+v13,"archive v13")
	ember.bestiary=ember.bestiary.slice(0,13)
	ember.bestiary[12]=64
	var v14=var_to_bytes({"slot":3,"version":14,"revision":150,"hero":ember})
	raw(s.path(3),s.checksum(v14)+v14)
	var choir=current.load_slot(3)
	check(choir.bestiary==ember.bestiary+[0,0] and choir.opal==72,"v14 ledger and opal")
	choir.zone=14
	choir.echoash=12
	check(current.save(3,choir) and current.load_slot(3).echoash==12,"v15 ash")
	check(FileAccess.get_file_as_bytes(s.path(3)+".v14")==s.checksum(v14)+v14,"archive v14")
	print("SAVE V3 checks=",checks," failures=",failures)
	for fn in DirAccess.get_files_at(s.root):
		DirAccess.remove_absolute(s.root.path_join(fn))
	DirAccess.remove_absolute(s.root)
	quit(0 if failures==0 else 1)
