extends RefCounted

const PAGE_SIZE=7

static func pages(total:int)->int:
	return maxi(1,ceili(total/float(PAGE_SIZE)))

static func page_of(id:int)->int:
	return floori(id/float(PAGE_SIZE))

static func select(current:int,command:String,total:int)->int:
	match command:
		"next","previous":
			var diff:=1 if command=="next" else -1
			return posmod(page_of(current)+diff,pages(total))*PAGE_SIZE
		_:
			if command.is_valid_int():
				var id:=int(command)
				if id>=0 and id<total and str(id)==command: return id
	return current

static func draw(u,kills:Array,current:int,total:int):
	var start:=page_of(current)*PAGE_SIZE
	if total>PAGE_SIZE:
		u.btn(2,2,46,42,"‹","beast:previous")
		u.btn(488,2,46,42,"›","beast:next")
		u.center(83,192,"Seite %d / %d"%[page_of(current)+1,pages(total)],11,u.haze,120)
	for id in range(start,mini(start+PAGE_SIZE,total)):
		var discovered:bool=id<kills.size() and kills[id]>0
		u.btn(52+(id-start)*62,2,59,42,str(id+1) if discovered else "?","beast:"+str(id),current==id)
