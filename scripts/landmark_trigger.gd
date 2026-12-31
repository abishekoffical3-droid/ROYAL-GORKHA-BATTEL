extends Area3D

@export var landmark_id := "landmark"

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("battle_players"):
		LocalProgression.record_landmark_visited(landmark_id)
		queue_free()
