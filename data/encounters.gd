extends RefCounted

# Ordinary spawn list, independent from the persistent shrine guardian.
# Each row contains monster id, x and surface y relative to the main road.
const GROUPS = [
	[],
	[[0,192,0],[1,495,-68],[0,615,-68],[1,463,0],[0,722,0],[1,954,0]],
	[[2,187,0],[3,290,0],[3,553,-68],[2,616,0],[2,795,0],[3,904,0]],
	[[4,192,0],[5,454,-68],[4,615,-68],[5,490,0],[4,659,0]]
]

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
	[584,384,[617,922]]
]
