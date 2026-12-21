extends Node
## Independent deterministic random streams derived from one world seed.

var world_seed: int = 0

func set_seed(value: int) -> void:
	world_seed = value

func random_seed() -> int:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	world_seed = int(rng.randi())
	return world_seed

func stream(stream_name: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = _stable_hash("%d:%s" % [world_seed, stream_name])
	return rng

func _stable_hash(value: String) -> int:
	# Godot's String.hash() is deterministic for the same input.
	return int(value.hash()) & 0x7fffffffffffffff
