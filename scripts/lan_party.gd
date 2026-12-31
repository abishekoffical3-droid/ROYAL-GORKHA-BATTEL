extends Node

signal party_status_changed(message: String)

const DEFAULT_PORT := 24560
const MAX_REMOTE_PLAYERS := 3

var peer: ENetMultiplayerPeer
var status_message := "Not connected"

func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

func host_party(port: int = DEFAULT_PORT) -> Error:
	disconnect_party()
	peer = ENetMultiplayerPeer.new()
	var result := peer.create_server(port, MAX_REMOTE_PLAYERS)
	if result != OK:
		_set_status("Could not host LAN party. Port may be unavailable.")
		return result
	multiplayer.multiplayer_peer = peer
	_set_status("Hosting LAN party on UDP port %d. Share your local IP with friends on the same network." % port)
	return OK

func join_party(address: String, port: int = DEFAULT_PORT) -> Error:
	var clean_address := address.strip_edges()
	if clean_address.is_empty():
		_set_status("Enter the host device's local IP address.")
		return ERR_INVALID_PARAMETER
	disconnect_party()
	peer = ENetMultiplayerPeer.new()
	var result := peer.create_client(clean_address, port)
	if result != OK:
		_set_status("Could not start LAN connection. Check the address and port.")
		return result
	multiplayer.multiplayer_peer = peer
	_set_status("Connecting to %s:%d ..." % [clean_address, port])
	return OK

func disconnect_party() -> void:
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null
	peer = null
	_set_status("Not connected")

func get_party_count() -> int:
	if multiplayer.multiplayer_peer == null:
		return 1
	return multiplayer.get_peers().size() + 1

func get_status_message() -> String:
	return status_message

func _on_peer_connected(_peer_id: int) -> void:
	_set_status("LAN party connected: %d / 4 players." % get_party_count())

func _on_peer_disconnected(_peer_id: int) -> void:
	_set_status("A player left. LAN party: %d / 4 players." % get_party_count())

func _on_connected_to_server() -> void:
	_set_status("Connected to LAN party. %d / 4 players." % get_party_count())

func _on_connection_failed() -> void:
	_set_status("LAN connection failed. Check same Wi-Fi/LAN and host address.")
	multiplayer.multiplayer_peer = null
	peer = null

func _on_server_disconnected() -> void:
	_set_status("LAN host disconnected.")
	multiplayer.multiplayer_peer = null
	peer = null

func _set_status(message: String) -> void:
	status_message = message
	party_status_changed.emit(message)
