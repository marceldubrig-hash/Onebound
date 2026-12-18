extends RefCounted

# Order follows the character selector, then the monster atlas.
const JOBS = [
	{"hp":112,"atk":11,"delay":0.74,"reach":44,"defense":3,"crit":0.08},
	{"hp":85,"atk":8,"delay":0.54,"reach":150,"defense":1,"crit":0.16},
	{"hp":82,"atk":15,"delay":0.94,"reach":125,"defense":1,"crit":0.11},
	{"hp":96,"atk":12,"delay":0.81,"reach":112,"defense":2,"crit":0.10}
]
const MOBS = [
	{"name":"Blattmops","hp":25,"atk":4,"xp":12,"gold":3,"ore":0.32,"delay":1.8,"reach":30,"respawn":3.0,"armor":1,"gear":0.06,"book":0.015,"rune":0.01},
	{"name":"Glutspatz","hp":36,"atk":6,"xp":17,"gold":4,"ore":0.25,"delay":1.6,"reach":32,"respawn":3.4,"armor":1,"gear":0.06,"book":0.02,"rune":0.015},
	{"name":"Brückenkrabbe","hp":78,"atk":10,"xp":29,"gold":7,"ore":0.5,"delay":1.9,"reach":38,"respawn":3.8,"armor":1,"gear":0.1,"book":0.025,"rune":0.02},
	{"name":"Nebelkarpfen","hp":66,"atk":12,"xp":32,"gold":8,"ore":0.35,"delay":1.6,"reach":48,"respawn":3.8,"armor":1,"gear":0.08,"book":0.03,"rune":0.025},
	{"name":"Siegelgeist","hp":126,"atk":16,"xp":49,"gold":12,"ore":0.42,"delay":1.5,"reach":48,"respawn":4.2,"armor":2,"gear":0.04,"book":0.04,"rune":0.04},
	{"name":"Glockenfuchs","hp":154,"atk":19,"xp":62,"gold":15,"ore":0.48,"delay":1.8,"reach":40,"respawn":4.8,"armor":2,"gear":0.04,"book":0.05,"rune":0.05},
	{"name":"Torwächter Kō","hp":610,"atk":29,"xp":320,"gold":95,"ore":1.0,"delay":2.4,"reach":55,"respawn":20.0,"armor":2,"gear":1.0,"book":1.0,"rune":1.0},
	{"name":"Halmhüpfer","hp":52,"atk":8,"xp":21,"gold":5,"ore":0.18,"delay":1.7,"reach":34,"respawn":3.5,"armor":1,"gear":0.07,"book":0.02,"rune":0.012,"silk":0.001},
	{"name":"Dochtmotte","hp":61,"atk":9,"xp":25,"gold":6,"ore":0.12,"delay":1.8,"reach":43,"respawn":3.7,"armor":1,"gear":0.07,"book":0.025,"rune":0.015,"silk":0.003},
	{"name":"Zapfenkauz","hp":93,"atk":13,"xp":36,"gold":9,"ore":0.21,"delay":1.9,"reach":34,"respawn":4.0,"armor":1,"gear":0.085,"book":0.018,"rune":0.02,"feather":0.05},
	{"name":"Sturmwimpel","hp":112,"atk":14,"xp":42,"gold":10,"ore":0.17,"delay":1.65,"reach":49,"respawn":4.2,"armor":2,"gear":0.045,"book":0.021,"rune":0.03,"feather":0.09},
	{"name":"Solemolch","hp":116,"atk":15,"xp":45,"gold":11,"ore":0.18,"delay":1.8,"reach":36,"respawn":4.3,"armor":2,"gear":0.065,"book":0.019,"rune":0.022,"salt":0.12},
	{"name":"Salzqualle","hp":98,"atk":16,"xp":43,"gold":10,"ore":0.16,"delay":2.1,"reach":61,"respawn":4.6,"armor":1,"gear":0.045,"book":0.022,"rune":0.024,"salt":0.16},
	{"name":"Rußwidder","hp":146,"atk":16,"xp":54,"gold":13,"ore":0.25,"delay":1.95,"reach":35,"respawn":4.3,"armor":2,"gear":0.07,"book":0.018,"rune":0.018,"echoash":0.13},
	{"name":"Chorlicht","hp":108,"atk":18,"xp":49,"gold":12,"ore":0.12,"delay":2.2,"reach":73,"respawn":4.7,"armor":1,"gear":0.04,"book":0.026,"rune":0.02,"echoash":0.18}
]
const FORGE = [1.0,1.0,1.0,0.80,0.65,0.50,0.35,0.20,0.05]
const BREAK_RISK = [0,0,0,0,3,6,10,16,24]
const MAX_LEVEL = 100
const OFFLINE_LIMIT = 72 * 3600
const EFFICIENCY = 0.85
const WALK_TIME = 0.95
const XP_BASE = 48
const XP_LINEAR = 14
const XP_QUADRATIC = 3
# Last four levels before each farm limit grant 80%, 60%, 40%, then 20%.
const XP_CAP = [12,12,18,18,25,25,MAX_LEVEL,16,16,20,20,23,23,26,26]
const XP_TAPER = 4
