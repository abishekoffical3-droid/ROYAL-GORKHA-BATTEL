extends Area3D
class_name LootPickup

@export var item_name: String = "Supply"
@export_enum("ammo", "armor", "medkit") var item_type: String = "ammo"
@export var amount: int = 30

func collect(player: Node) -> bool:
	if player == null:
		return false
	match item_type:
		"ammo":
			player.add_ammo(amount)
		"armor":
			player.armor = mini(100, player.armor + amount)
		"medkit":
			player.health = mini(100, player.health + amount)
		_:
			return false
	queue_free()
	return true
