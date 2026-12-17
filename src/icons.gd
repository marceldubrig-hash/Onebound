extends RefCounted
# Compact pixel stamps drawn at integer multiples of the inventory grid.
const STAMPS=[
["..gggg..",".gllllg.","glggglyg","glgyglyy","gyggglry","gylllyry",".gyyyry.","..rrrr.."],
["...ss...","..slls..",".slwsss.","slwssbbs","slsbbbbs","ssbbsbbs",".bbbbbs.","..sss..."],
["..yyyy..","..slls..","..s..s..",".slllls.","slrrrrrs","slrrrrys","srrrryys",".ssssss."],
[".sssssss","slllllbs","sbbbbbbs","sbggggbs","sbbbbbbs","sbbgbbbs","sbbyybbs",".sssssss"],
["...gg...","..gllg..",".gltttg.","gltbbttg","gttbbltg",".gttltg.","..gttg..","...gg..."]]
const PALETTE={"l":Color("fff0cc"),"g":Color("ffcb71"),"y":Color("d97d35"),"r":Color("ed514a"),"s":Color("96afc7"),"b":Color("435486"),"t":Color("36b9a2"),"w":Color.WHITE}
static func paint(c,x,y,id):
	for j in 8:
		for i in 8:
			var k=STAMPS[id][j][i]
			if k!=".": c.draw_rect(Rect2(x+2*i,y+2*j,2,2),PALETTE[k])
