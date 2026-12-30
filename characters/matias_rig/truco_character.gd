extends Node2D
class_name TrucoCharacterRig

## Emitida en el instante exacto en que el puño golpea la mesa (ideal para sonido + camera shake).
signal table_slammed(intensity: float)
## Emitida cuando una carta boca abajo sale disparada hacia la mesa.
signal card_thrown(card_index: int)

@export_range(0, 3) var visible_cards: int = 3:
	set(value):
		visible_cards = clampi(value, 0, 3)
		_refresh_cards()

@export var auto_blink: bool = true

@onready var skeleton: Skeleton2D = $Skeleton2D
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var head_poly: Polygon2D = $Meshes/HeadBase
@onready var cards_pivot: Node2D = $Skeleton2D/Root/Pelvis/Spine/Chest/ArmR_Upper/ArmR_Forearm/HandR/CardsPivot
@onready var left_hand_poly: Polygon2D = $Meshes/ArmLeftHand
@onready var left_fist_poly: Polygon2D = $Meshes/ArmLeftFist

var _blink_timer: float = 2.8
var _face_mat: ShaderMaterial

func _ready() -> void:
	if head_poly and head_poly.material is ShaderMaterial:
		_face_mat = head_poly.material as ShaderMaterial
	_set_fist(false)
	_refresh_cards()
	if anim_player.has_animation("idle"):
		anim_player.play("idle")

func _process(delta: float) -> void:
	if not auto_blink or _face_mat == null:
		return
	_blink_timer -= delta
	if _blink_timer <= 0.0:
		_trigger_blink()
		_blink_timer = randf_range(2.6, 5.2)

func play_anim(anim_name: String, blend: float = 0.16) -> void:
	if not anim_player.has_animation(anim_name):
		push_warning("Animación no encontrada: %s" % anim_name)
		return
	_set_fist(anim_name in ["slam_table", "angry"])
	anim_player.play(anim_name, blend)

func set_cards_count(count: int) -> void:
	visible_cards = count

func set_expression(params: Dictionary) -> void:
	if _face_mat == null:
		return
	for key in params.keys():
		var k: String = str(key)
		var val: float = float(params[key])
		if k == "smile":
			val = clampf(val, 0.0, 0.85)
		elif k == "jaw_open":
			val = clampf(val, 0.0, 0.75)
		_face_mat.set_shader_parameter(k, val)

func slam_table() -> void:
	play_anim("slam_table", 0.08)

func throw_card(card_index: int = -1) -> void:
	var idx: int = card_index if card_index >= 0 else maxi(0, visible_cards - 1)
	play_anim("throw_card", 0.1)
	card_thrown.emit(idx)

## Llamable desde Call Method Track en AnimationPlayer
func _on_table_slam_impact(intensity: float = 1.0) -> void:
	table_slammed.emit(intensity)

func _set_fist(use_fist: bool) -> void:
	if left_hand_poly:
		left_hand_poly.visible = not use_fist
	if left_fist_poly:
		left_fist_poly.visible = use_fist

func _refresh_cards() -> void:
	if cards_pivot == null:
		return
	for i in range(3):
		var card: Sprite2D = cards_pivot.get_node_or_null("CardBack%d" % (i + 1)) as Sprite2D
		if card:
			card.visible = i < visible_cards

func _trigger_blink() -> void:
	var tw: Tween = create_tween()
	tw.tween_method(func(v: float): _face_mat.set_shader_parameter("blink", v), 0.0, 1.0, 0.07)
	tw.tween_method(func(v: float): _face_mat.set_shader_parameter("blink", v), 1.0, 0.0, 0.11)
