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
	Color(0.91, 0.26, 0.21),
	Color(0.18, 0.55, 0.88),
	Color(0.15, 0.78, 0.39),
	Color(0.96, 0.76, 0.05),
	Color(0.61, 0.15, 0.69),
	Color(0.95, 0.58, 0.04),
	Color(0.07, 0.72, 0.60),
	Color(0.84, 0.15, 0.56),
	Color(0.28, 0.28, 0.84),
	Color(0.80, 0.34, 0.34),
	Color(0.24, 0.62, 0.24),
	Color(0.51, 0.32, 0.95),
]

const TYPE_SYMBOLS = [
	"\u2605", "\u25CF", "\u25A0", "\u2666", "\u2663", "\u2665",
	"\u25B2", "\u25C6", "\u2B1F", "\u2B22", "\u2B21", "\u2B20"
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
	_bg_style.shadow_color = Color(0, 0, 0, 0.25)

	if label:
		label.add_theme_color_override("font_color", Color.WHITE)
		label.add_theme_font_size_override("font_size", 22)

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
