extends RefCounted
## Three-slot JSON save system.

const SAVE_DIR := "user://saves"

func save_slot(slot: int, data: Dictionary) -> bool:
	if slot < 1 or slot > 3:
		return false
	var dir := DirAccess.open("user://")
	if dir == null:
		return false
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		dir.make_dir_recursive("saves")
	var file := FileAccess.open("%s/slot_%d.json" % [SAVE_DIR, slot], FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true

func load_slot(slot: int) -> Dictionary:
	if slot < 1 or slot > 3:
		return {}
	var path := "%s/slot_%d.json" % [SAVE_DIR, slot]
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	return parsed if parsed is Dictionary else {}
