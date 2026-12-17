extends RefCounted

# A minute of play advances two hours. All regions share the same sun.
const CYCLE := 720.0
const PERIOD := 90.0
const FORECAST := [
	[0,1,2,3,0,1,0,3],
	[1,2,3,1,2,0,1,0],
	[3,0,3,2,1,3,2,0],
	[0,3,1,0,1,2,3,1],
]
const NAMES := ["Klar","Wind","Regen","Nebel"]
var hour := 9.0
var night := 0.0
var twilight := 0.0
var weather := Vector3.ZERO
var light := Color.WHITE
var region := 0
var wind := 0.0

func update(seconds:float,zone:int,forced:int=-1):
	region=zone
	hour=fposmod(9.0+seconds/30.0,24.0)
	var altitude:=sin((hour-6)*PI/12)
	night=1.0-smoothstep(-0.23,0.22,altitude)
	twilight=1.0-smoothstep(0.0,0.47,absf(altitude))
	weather=Vector3.ZERO
	light=Color.WHITE
	if zone==4:
		night=0
		twilight=0
		return
	var pattern:Array=FORECAST[zone]
	var index:=posmod(floori(seconds/PERIOD),pattern.size())
	var mix:=smoothstep(PERIOD-12,PERIOD,fposmod(seconds,PERIOD))
	var states:=[Vector3.ZERO,Vector3.RIGHT,Vector3.UP,Vector3.BACK]
	weather=states[forced] if forced>=0 else states[pattern[index]].lerp(states[pattern[(index+1)%pattern.size()]],mix)
	light=Color.WHITE.lerp(Color("ffa778"),twilight*0.52).lerp(Color("66699e"),night)
	light=light.lerp(Color("788ca5"),weather.y*0.47*(1-night*0.7))

func body(w:int,h:int)->Vector2:
	var phase:=fposmod(hour-6,12)/12
	return Vector2(w*(0.05+0.9*phase),lerpf(h*0.58,maxf(60,h*0.145),sin(phase*PI))).round()

func draw_sky(u:Node2D,w:int,h:int,t:float):
	var top:=Color.hex([0x6bbbcfff,0x6cabacff,0x659bc6ff,0x6861a1ff][region])
	var low:=Color.hex([0xffdb9eff,0xffe6adff,0xffbe94ff,0xf38992ff][region])
	top=top.lerp(Color("101636"),night).lerp(Color("844a80"),twilight*0.58)
	low=low.lerp(Color("554984"),night).lerp(Color("ff9856"),twilight)
	var storm:=weather.y*0.82+weather.z*0.38
	top=top.lerp(Color("607994")*light,storm)
	low=low.lerp(Color("d3dcdb")*light,storm)
	for i in range(32):
		u.draw_rect(Rect2(0,floorf(h*i/48.0),w,ceilf(h/48.0)+1),top.lerp(low,smoothstep(0,29,i)))
	if night>0:
		for i in range(77):
			var p:=Vector2(i*139%w,(i*i*53+7*i)%maxi(1,int(h*0.48)))
			u.draw_rect(Rect2(p,Vector2(1+i%2,1)),Color(1,0.94,0.8,night*(1-storm)*(0.65+0.33*sin(i+t*2))))
	var moon:=hour<6 or hour>=18
	var center:=body(w,h)
	var r:=roundi(h*(0.037 if moon else 0.047))
	var c:=Color("daeeff") if moon else Color("fff7cf")
	for i in range(4,0,-1):
		u.draw_circle(center,r+4*i,Color(c,0.085*(1-storm)))
	for y in range(-r,r+1):
		var dx:=roundi(sqrt(r*r-y*y))
		u.draw_rect(Rect2(center.x-dx,center.y+y,2*dx+1,1),c.lerp(low,storm*0.64))
	if moon:
		for crater in [Vector2(-0.4,-0.25),Vector2(-0.2,0.35),Vector2(0.45,0.1)]:
			u.draw_circle(center+(crater*r).round(),2,Color(0.37,0.51,0.77,0.25))
	for i in range(17):
		var x:=floorf(fposmod(i*173+t*(2+i%4)+wind,w+160))-80
		var y:=floorf(h*(0.07+0.019*(i*7%21)))
		var cloud:=low.lerp(top,0.25).lightened(0.13)
		for j in range(5):
			u.draw_rect(Rect2(x+(i*19+j*31)%49,y+j*2,16+(j*17+i)%38+storm*44,2),Color(cloud,0.39+storm*0.38))

func atmosphere(u:Node2D,w:int,ground:int,t:float,eco:bool):
	if weather.z>0:
		for i in range(14):
			var x:=floorf(fposmod(i*113+t*(4+i%3),w+270))-240
			var y:=ground-24-(i*37)%120+roundi(5*sin(i+t*0.4))
			for j in range(4):
				u.draw_rect(Rect2(x+j*18,y+j*3,230-j*36,25-j*6),Color(Color("dae7e8")*light,0.069*weather.z))
	if weather.y>0:
		for i in range(66 if eco else 135):
			var f:=fposmod(t*(0.81+0.09*(i%6))+i*0.618,1)
			var x:=floorf(fposmod(i*157-44*f,w))
			var end:=ground+(i*31)%54
			var y:=floorf(f*end)
			var c:=Color(0.78,0.89,1,weather.y*0.51)
			if f<0.96:
				u.draw_line(Vector2(x,y),Vector2(x-1,y+4+i%6),c)
			else:
				u.draw_rect(Rect2(x-2,end-1,2,1),c)
				u.draw_rect(Rect2(x+2,end-2,1,1),c)
