extends Node
class_name MatchFlow

signal match_state_changed(new_state: String)

enum State { PREPARING, IN_PROGRESS, FINISHED }

var state: State = State.PREPARING
var mode := "SOLO"
var elapsed_seconds := 0.0
var max_players := 48
var current_players := 1

func start_local_training() -> void:
	state = State.IN_PROGRESS
	elapsed_seconds = 0.0
	match_state_changed.emit("IN_PROGRESS")

func finish_match() -> void:
	if state == State.FINISHED:
		return
	state = State.FINISHED
	match_state_changed.emit("FINISHED")

func _process(delta: float) -> void:
	if state == State.IN_PROGRESS:
		elapsed_seconds += delta

func get_state_label() -> String:
	match state:
		State.PREPARING:
			return "PREPARING"
		State.IN_PROGRESS:
			return "MATCH IN PROGRESS"
		_:
			return "MATCH FINISHED"

func get_elapsed_label() -> String:
	var total := int(elapsed_seconds)
	return "%02d:%02d" % [total / 60, total % 60]
