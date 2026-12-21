extends RefCounted
## Creates a compact village, NPC roster and reusable event deck from a seed.

const NPC_NAMES := ["阿澄", "老周", "米娅", "铁匠洛克", "旅店老板", "小满", "伊恩", "药师青禾", "巡林员", "吟游诗人"]
const JOBS := ["村民", "铁匠", "旅店老板", "学徒", "商人", "猎人", "药师", "守卫"]
const PERSONALITIES := ["谨慎", "热情", "多疑", "健谈", "沉默", "乐观", "固执"]
const SECRETS := ["藏着一封旧信", "正在寻找失踪的亲人", "欠下一笔债", "知道森林里的秘密", "捡到一枚奇怪的徽章", "其实来自远方"]
const EVENT_TITLES := ["林间脚印", "遗失的钱袋", "陌生旅人", "破损的路标", "夜里的歌声", "古井微光", "受伤的信鸽", "废弃营火"]
const EVENT_TEXTS := ["你发现了一些不寻常的痕迹。", "一个陌生人向你提出请求。", "路边似乎有什么东西在闪光。", "远处传来一阵奇怪的声响。"]

func generate(seed_value: int) -> Dictionary:
	SeedManager.set_seed(seed_value)
	var npc_rng := SeedManager.stream("npcs")
	var event_rng := SeedManager.stream("events")
	var npcs: Array[Dictionary] = []
	for i in range(10):
		npcs.append({
			"id": i,
			"name": NPC_NAMES[i],
			"job": JOBS[npc_rng.randi_range(0, JOBS.size() - 1)],
			"personality": PERSONALITIES[npc_rng.randi_range(0, PERSONALITIES.size() - 1)],
			"secret": SECRETS[npc_rng.randi_range(0, SECRETS.size() - 1)],
			"position": Vector2i(112 + (i % 5) * 88, 112 + int(i / 5) * 88),
			"met": false,
			"event_done": false
		})
	var events: Array[Dictionary] = []
	for i in range(20):
		events.append({
			"id": i,
			"title": EVENT_TITLES[event_rng.randi_range(0, EVENT_TITLES.size() - 1)],
			"description": EVENT_TEXTS[event_rng.randi_range(0, EVENT_TEXTS.size() - 1)],
			"gold": event_rng.randi_range(-5, 15),
			"reputation": event_rng.randi_range(-2, 4),
			"consumed": false
		})
	return {
		"seed": seed_value,
		"map": _make_map(),
		"npcs": npcs,
		"events": events
	}

func _make_map() -> Array[String]:
	var rows: Array[String] = []
	for y in range(18):
		var row := ""
		for x in range(32):
			if x == 0 or y == 0 or x == 31 or y == 17:
				row += "#"
			elif (x >= 5 and x <= 9 and y >= 4 and y <= 7) or (x >= 21 and x <= 25 and y >= 10 and y <= 13):
				row += "H"
			else:
				row += "."
		rows.append(row)
	return rows
