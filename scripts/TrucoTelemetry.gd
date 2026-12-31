extends Node

const SUPABASE_REST_URL := "https://xilgcutwvznkjenswupx.supabase.co/rest/v1/truco_ai_hands"

static func send_anonymous_hand(tree: SceneTree, anon_key: String, payload: Dictionary) -> void:
	if tree == null or anon_key.is_empty():
		return
	var http := HTTPRequest.new()
	http.timeout = 4.0
	tree.root.add_child(http)
	http.request_completed.connect(func(_res, _code, _hdrs, _body):
		if is_instance_valid(http):
			http.queue_free()
	)
	var hdrs := PackedStringArray([
		"Content-Type: application/json",
		"apikey: " + anon_key,
		"Authorization: Bearer " + anon_key,
		"Prefer: return=minimal",
	])
	http.request(SUPABASE_REST_URL, hdrs, HTTPClient.METHOD_POST, JSON.stringify(payload))
