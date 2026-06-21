# Card class for the tile-matching game
extends Panel

class_name GameCard

signal clicked(card: GameCard)

@export var card_type: int = 0
@export var layer: int = 0
@export var grid_pos: Vector2i

var is_covered: bool = false
var is_collected: bool = false

@onready var label: Label = $Label

const TYPE_COLORS = [
	Color(0.91, 0.26, 0.21),  # 0 - Red
	Color(0.18, 0.55, 0.88),  # 1 - Blue
	Color(0.15, 0.78, 0.39),  # 2 - Green
	Color(0.96, 0.76, 0.05),  # 3 - Yellow
	Color(0.61, 0.15, 0.69),  # 4 - Purple
	Color(0.95, 0.58, 0.04),  # 5 - Orange
	Color(0.07, 0.72, 0.60),  # 6 - Teal
	Color(0.84, 0.15, 0.56),  # 7 - Pink
	Color(0.28, 0.28, 0.84),  # 8 - Indigo
	Color(0.80, 0.34, 0.34),  # 9 - Salmon
	Color(0.24, 0.62, 0.24),  # 10 - Dark Green
	Color(0.51, 0.32, 0.95),  # 11 - Violet
]

const TYPE_SYMBOLS = [
	"★", "●", "■", "♦", "♣", "♥",
	"▲", "◆", "⬟", "⬢", "⬡", "⬠"
]

var _bg_style: StyleBoxFlat


func _ready():
	custom_minimum_size = Vector2(68, 68)
	size = Vector2(68, 68)
	mouse_filter = Control.MOUSE_FILTER_STOP

	mouse_entered.connect(_on_mouse_enter)
	mouse_exited.connect(_on_mouse_exit)

	_bg_style = StyleBoxFlat.new()
	_bg_style.corner_radius_top_left = 8
	_bg_style.corner_radius_top_right = 8
	_bg_style.corner_radius_bottom_left = 8
	_bg_style.corner_radius_bottom_right = 8
	_bg_style.shadow_size = 3
	_bg_style.shadow_offset = Vector2(1, 2)
	_bg_style.shadow_color = Color(0, 0, 0, 0.25)

	refresh_visual()


func refresh_visual():
	var bg_color = TYPE_COLORS[card_type % TYPE_COLORS.size()]

	if is_covered:
		bg_color = bg_color.darkened(0.35)
		modulate = Color(1, 1, 1, 0.55)
	else:
		modulate = Color(1, 1, 1, 1)

	_bg_style.bg_color = bg_color
	add_theme_stylebox_override("panel", _bg_style)

	if label:
		label.text = TYPE_SYMBOLS[card_type % TYPE_SYMBOLS.size()]


func _gui_input(event: InputEvent):
	if event is InputEventMouseButton \
		and event.button_index == MOUSE_BUTTON_LEFT \
		and event.pressed \
		and not is_covered \
		and not is_collected:
		emit_signal("clicked", self)
		accept_event()


func _on_mouse_enter():
	if is_covered or is_collected:
		return
	scale = Vector2(1.08, 1.08)


func _on_mouse_exit():
	scale = Vector2(1, 1)
