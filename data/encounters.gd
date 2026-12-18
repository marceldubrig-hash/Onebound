extends RefCounted

# Ordinary spawn list, independent from the persistent shrine guardian.
# Each row contains monster id, x and surface y relative to the main road.
const GROUPS = {
	1: [[0,192,0],[1,495,-68],[0,615,-68],[1,463,0],[0,722,0],[1,954,0]],
	2: [[2,187,0],[3,290,0],[3,553,-68],[2,616,0],[2,795,0],[3,904,0]],
	14: [[13,891,0],[14,782,-68],[13,648,0],[13,472,-68],[14,329,0],[14,206,-68]],
	12: [[11,194,0],[12,263,-68],[11,404,-68],[12,526,0],[12,702,-68],[11,875,0]],
	10: [[9,197,0],[10,288,-68],[9,456,0],[9,590,-68],[10,756,0],[10,906,-68]],
	7: [[7,218,0],[8,340,-68],[7,490,0],[8,595,-68],[7,810,-68],[8,921,0]],
	3: [[4,192,0],[5,454,-68],[4,615,-68],[5,490,0],[4,659,0]]
}

# First appearance determines the stable offline rotation, independent of spawn count.
static func species(zone:int)->Array[int]:
	var ids:Array[int]=[]
	for spawn in GROUPS.get(zone,[]):
		if not ids.has(spawn[0]): ids.append(spawn[0])
	return ids

const BOSS_HOME = Vector2(955,0)
const BOSS_RADIUS = 102
const BOSS_WINDUP = .95
const BOSS_DAMAGE = 2
const SPECIAL_MULTIPLIER = 2.0
const PER_RANK = .15
const SPECIAL_DELAY = 4.0
const CRITICAL = 1.75
const BOW_FOCUS = 1.35
const LANTERN_HEAL = .13
const SIGIL_SLOW_SECONDS = 2.4
const SIGIL_SPEED_FACTOR = .35
const POTION = .45
const MANA_PER_SECOND = 4

# left, length, ladder positions
const BRIDGES = [
	[340,320,[394]],
	[340,320,[394,630]],
	[212,576,[266,733]],
	[404,256,[583]],
	[340,320,[394]],
	[168,672,[267,532,736]],
	[584,384,[617,922]],
	[240,624,[278,525,838]],
	[132,816,[171,423,671,906]],
	[274,544,[302,679,787]],
	[218,736,[252,503,867]],
	[554,448,[596,962]],
	[148,640,[178,366,631,758]],
	[180,752,[212,442,684,908]],
	[136,736,[172,406,552,832]]
]
