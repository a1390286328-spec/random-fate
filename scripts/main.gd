extends Node2D

const WorldGenerator = preload("res://scripts/world/world_generator.gd")
const SaveManager = preload("res://scripts/core/save_manager.gd")
const TILE := 20

var generator = WorldGenerator.new()
var saves = SaveManager.new()
var world: Dictionary = {}
var game_started := false
var player_pos := Vector2(300, 190)
var gold := 20
var reputation := 0
var morality := 0
var message := ""
var message_timer := 0.0
var selected_seed := ""
var current_seed := 0
var nearby_npc: int = -1

func _ready() -> void:
	_seed_from_clock()
	set_process(true)
	queue_redraw()

func _seed_from_clock() -> void:
	current_seed = int(Time.get_unix_time_from_system()) % 2147483647
	selected_seed = str(current_seed)

func _process(delta: float) -> void:
	if message_timer > 0.0:
		message_timer -= delta
		if message_timer <= 0.0:
			message = ""
			queue_redraw()
	if game_started:
		_update_nearby()
	queue_redraw()

func _draw() -> void:
	if not game_started:
		_draw_title()
	else:
		_draw_world()

func _draw_title() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(640, 360)), Color("#17232b"))
	draw_rect(Rect2(70, 55, 500, 250), Color("#263943"))
	draw_string(ThemeDB.fallback_font, Vector2(115, 112), "RANDOM FATE", HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color("#f1d6a8"))
	draw_string(ThemeDB.fallback_font, Vector2(116, 151), "命运由种子决定", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#d4e0d8"))
	draw_string(ThemeDB.fallback_font, Vector2(116, 202), "当前 Seed: " + selected_seed, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(116, 238), "按 ENTER 开始  |  R 重新随机种子", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#f1d6a8"))
	draw_string(ThemeDB.fallback_font, Vector2(116, 270), "方向键 / WASD 移动，靠近村民按 E 互动", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#b8c8c0"))

func _draw_world() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(640, 360)), Color("#293d35"))
	# Village paths and grass tiles.
	for y in range(18):
		for x in range(32):
			var rect := Rect2(x * TILE, y * TILE, TILE, TILE)
			var tile: String = world["map"][y].substr(x, 1)
			var color := Color("#49634a") if (x + y) % 2 == 0 else Color("#435d45")
			if tile == "#":
				color = Color("#24352f")
			elif tile == "H":
				color = Color("#80624a")
			elif x == 15 or y == 8:
				color = Color("#a18b67")
			draw_rect(rect, color)
			draw_rect(rect, Color(0, 0, 0, 0.08), false, 1.0)
	# NPCs.
	for npc in world["npcs"]:
		var p: Vector2 = Vector2(npc["position"])
		draw_circle(p, 7, Color("#e6c18a"))
		draw_circle(p + Vector2(0, -3), 3, Color("#5b3e32"))
		if p.distance_to(player_pos) < 90:
			draw_string(ThemeDB.fallback_font, p + Vector2(-22, -12), npc["name"], HORIZONTAL_ALIGNMENT_LEFT, 70, 10, Color.WHITE)
	# Player.
	draw_rect(Rect2(player_pos - Vector2(6, 8), Vector2(12, 16)), Color("#e7e8d4"))
	draw_circle(player_pos + Vector2(0, -7), 5, Color("#d5a06d"))
	# HUD.
	draw_rect(Rect2(8, 8, 250, 46), Color(0, 0, 0, 0.65))
	draw_string(ThemeDB.fallback_font, Vector2(18, 26), "Seed: %d   金币: %d   声望: %d" % [current_seed, gold, reputation], HORIZONTAL_ALIGNMENT_LEFT, 240, 11, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(18, 43), "WASD/方向键移动  E互动  Q旅途事件  F1-F3存档", HORIZONTAL_ALIGNMENT_LEFT, 280, 10, Color("#f1d6a8"))
	if message != "":
		draw_rect(Rect2(70, 285, 500, 55), Color(0, 0, 0, 0.78))
		draw_string(ThemeDB.fallback_font, Vector2(84, 308), message, HORIZONTAL_ALIGNMENT_LEFT, 470, 12, Color.WHITE)
		draw_string(ThemeDB.fallback_font, Vector2(84, 329), "按 E / ENTER 继续", HORIZONTAL_ALIGNMENT_LEFT, 470, 10, Color("#f1d6a8"))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if not game_started:
			if event.keycode == KEY_R:
				current_seed = int(Time.get_ticks_usec() % 2147483647)
				selected_seed = str(current_seed)
			elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
				_start_game(current_seed)
			queue_redraw()
			return
		if message != "" and (event.keycode == KEY_E or event.keycode == KEY_ENTER):
			message = ""
			queue_redraw()
			return
		match event.keycode:
			KEY_W, KEY_UP: _move(Vector2(0, -1))
			KEY_S, KEY_DOWN: _move(Vector2(0, 1))
			KEY_A, KEY_LEFT: _move(Vector2(-1, 0))
			KEY_D, KEY_RIGHT: _move(Vector2(1, 0))
			KEY_E: _interact()
			KEY_Q: _trigger_event()
			KEY_F1: _save(1)
			KEY_F2: _save(2)
			KEY_F3: _save(3)
			KEY_F5: _load(1)
		queue_redraw()

func _start_game(seed_value: int) -> void:
	current_seed = seed_value
	world = generator.generate(current_seed)
	game_started = true
	player_pos = Vector2(300, 190)
	_show_message("你抵达了雾隐村。这里的每个人似乎都有自己的故事。")

func _move(direction: Vector2) -> void:
	var next := player_pos + direction * 12
	if next.x < 25 or next.x > 615 or next.y < 25 or next.y > 335:
		return
	player_pos = next
	_update_nearby()

func _update_nearby() -> void:
	nearby_npc = -1
	var best := 34.0
	for i in range(world["npcs"].size()):
		var npc: Dictionary = world["npcs"][i]
		var distance := player_pos.distance_to(Vector2(npc["position"]))
		if distance < best:
			best = distance
			nearby_npc = i

func _interact() -> void:
	_update_nearby()
	if nearby_npc < 0:
		_show_message("附近没有可以交谈的人。")
		return
	var npc: Dictionary = world["npcs"][nearby_npc]
	var options := ["你友善地与%s交谈，声望 +2。" % npc["name"], "你送给%s 5枚金币，声望 +4。" % npc["name"], "你追问%s的秘密，善恶倾向 -1。" % npc["name"]]
	if not npc["met"]:
		npc["met"] = true
		_show_message("%s（%s）看了你一眼。性格：%s。%s" % [npc["name"], npc["job"], npc["personality"], options[0]])
		reputation += 2
	else:
		var choice := int(Time.get_ticks_msec() / 1000.0) % 3
		if choice == 0:
			reputation += 2
		elif choice == 1 and gold >= 5:
			gold -= 5
			reputation += 4
		else:
			morality -= 1
		_show_message(options[choice] + "（原型阶段：互动选项将扩展为可选择分支。）")
	world["npcs"][nearby_npc] = npc

func _trigger_event() -> void:
	var available: Array = []
	for event_data in world["events"]:
		if not event_data["consumed"]:
			available.append(event_data)
	if available.is_empty():
		_show_message("这一带暂时没有新的旅途事件。")
		return
	var rng := SeedManager.stream("event_runtime_%d" % int(Time.get_ticks_msec() / 1000))
	var chosen: Dictionary = available[rng.randi_range(0, available.size() - 1)]
	chosen["consumed"] = true
	gold = max(0, gold + int(chosen["gold"]))
	reputation += int(chosen["reputation"])
	for i in range(world["events"].size()):
		if world["events"][i]["id"] == chosen["id"]:
			world["events"][i] = chosen
			break
	_show_message("%s：%s 金币 %+d，声望 %+d。" % [chosen["title"], chosen["description"], chosen["gold"], chosen["reputation"]])

func _save(slot: int) -> void:
	var data := {"seed": current_seed, "player_pos": [player_pos.x, player_pos.y], "gold": gold, "reputation": reputation, "morality": morality, "world": world}
	_show_message("存档成功。" if saves.save_slot(slot, data) else "存档失败。")

func _load(slot: int) -> void:
	var data := saves.load_slot(slot)
	if data.is_empty():
		_show_message("槽位 %d 没有存档。" % slot)
		return
	current_seed = int(data.get("seed", current_seed))
	world = data.get("world", generator.generate(current_seed))
	var pos: Array = data.get("player_pos", [300.0, 190.0])
	player_pos = Vector2(float(pos[0]), float(pos[1]))
	gold = int(data.get("gold", 20))
	reputation = int(data.get("reputation", 0))
	morality = int(data.get("morality", 0))
	game_started = true
	_show_message("已读取槽位 %d。" % slot)

func _show_message(value: String) -> void:
	message = value
	message_timer = 8.0
	queue_redraw()
