extends Area3D
class_name LootPickup

@export var item_name: String = "Supply"
@export_enum("ammo", "armor", "medkit") var item_type: String = "ammo"
@export var amount: int = 30

func collect(player: Node) -> bool:
	if player == null or not player.has_method("collect_loot"):
		return false
	if not player.collect_loot(item_name, item_type, amount):
		return false
	queue_free()
	return true
