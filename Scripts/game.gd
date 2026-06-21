# Main game controller - tile matching puzzle
extends Control

const CARD_SIZE := Vector2(68, 68)
const CARD_GAP := 4
const MAX_SLOTS := 7
const TYPES_COUNT := 12
const CARDS_PER_TYPE := 3

const LAYER_DEFS_36 = [
	{"rows": 3, "cols": 4},
	{"rows": 3, "cols": 4},
	{"rows": 2, "cols": 3},
	{"rows": 2, "cols": 3},
]

var board: Control
var board_bg: ColorRect
var slot_container: HBoxContainer
var end_label: Label
var restart_btn: Button
var info_label: Label
var overlay: ColorRect

var _cards: Array[GameCard] = []
var _slot_items: Array[GameCard] = []
var _slot_indicators: Array[ColorRect] = []
var _animating := false
var _game_over := false


func _ready():
	_build_ui()
	_build_slots()
	restart_btn.pressed.connect(_restart)
	_restart()


func _build_ui():
	board_bg = ColorRect.new()
	board_bg.name = "BoardBg"
	board_bg.color = Color(0.15, 0.15, 0.2, 0.5)
	add_child(board_bg)

	board = Control.new()
	board.name = "Board"
	add_child(board)

	slot_container = HBoxContainer.new()
	slot_container.name = "SlotBar"
	slot_container.alignment = BoxContainer.ALIGN_CENTER
	slot_container.add_theme_constant_override("separation", 8)
	add_child(slot_container)

	overlay = ColorRect.new()
	overlay.name = "Overlay"
	overlay.color = Color(0, 0, 0, 0.5)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.hide()
	add_child(overlay)

	end_label = Label.new()
	end_label.name = "EndLabel"
	end_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	end_label.add_theme_color_override("font_color", Color.WHITE)
	end_label.add_theme_font_size_override("font_size", 48)
	overlay.add_child(end_label)

	restart_btn = Button.new()
	restart_btn.name = "RestartBtn"
	restart_btn.text = "Restart"
	restart_btn.hide()
	overlay.add_child(restart_btn)

	info_label = Label.new()
	info_label.name = "InfoLabel"
	info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	info_label.add_theme_font_size_override("font_size", 20)
	add_child(info_label)


func _restart():
	for c in _cards:
		if is_instance_valid(c):
			c.queue_free()
	_cards.clear()
	_slot_items.clear()
	_game_over = false
	_animating = false
	overlay.hide()
	restart_btn.hide()
	end_label.text = ""
	info_label.text = ""

	_generate_level()
	_update_covered_states()
	_refresh_slots()


func _build_slots():
	for i in range(MAX_SLOTS):
		var slot := ColorRect.new()
		slot.custom_minimum_size = Vector2(56, 56)
		slot.color = Color(1, 1, 1, 0.08)
		slot_container.add_child(slot)
		_slot_indicators.append(slot)


func _generate_level():
	var pool: Array[int] = []
	for t in range(TYPES_COUNT):
		for _i in range(CARDS_PER_TYPE):
			pool.append(t)
	pool.shuffle()

	var idx := 0
	for layer_idx in range(LAYER_DEFS_36.size()):
		var ld = LAYER_DEFS_36[layer_idx]
		var offset_x := layer_idx * 30
		var offset_y := layer_idx * 30

		for r in range(ld.rows):
			for c in range(ld.cols):
				if idx >= pool.size():
					break
				var card := preload("res://Scenes/card.tscn").instantiate()
				card.card_type = pool[idx]
				card.layer = layer_idx
				card.grid_pos = Vector2i(c, r)
				card.position = Vector2(
					offset_x + c * (CARD_SIZE.x + CARD_GAP),
					offset_y + r * (CARD_SIZE.y + CARD_GAP)
				)
				card.clicked.connect(_on_card_clicked)
				board.add_child(card)
				_cards.append(card)
				idx += 1

	_center_board()


func _center_board():
	if _cards.is_empty():
		return
	var min_x := 9999.0
	var min_y := 9999.0
	var max_x := -9999.0
	var max_y := -9999.0
	for c in _cards:
		if c.position.x < min_x: min_x = c.position.x
		if c.position.y < min_y: min_y = c.position.y
		if c.position.x + CARD_SIZE.x > max_x: max_x = c.position.x + CARD_SIZE.x
		if c.position.y + CARD_SIZE.y > max_y: max_y = c.position.y + CARD_SIZE.y

	var board_w := max_x - min_x
	var board_h := max_y - min_y
	var board_left := (720 - board_w) * 0.5
	board.position = Vector2(board_left, 80)
	board_bg.position = Vector2(board_left - 12, 80 - 12)
	board_bg.size = Vector2(board_w + 24, board_h + 24)


func _update_covered_states():
	for card in _cards:
		if card.is_collected:
			continue
		card.is_covered = false

	for i in range(_cards.size()):
		var a := _cards[i]
		if a.is_collected:
			continue
		var rect_a := Rect2(a.position, CARD_SIZE)

		for j in range(_cards.size()):
			if i == j:
				continue
			var b := _cards[j]
			if b.is_collected or b.layer <= a.layer:
				continue
			var rect_b := Rect2(b.position, CARD_SIZE)

			if rect_a.intersects(rect_b, false):
				a.is_covered = true
				break

	for card in _cards:
		card.refresh_visual()


func _on_card_clicked(card: GameCard):
	if _game_over or _animating or card.is_collected:
		return

	card.is_collected = true
	card.hide()

	_slot_items.append(card)
	_refresh_slots()
	_check_match()

	if not _animating:
		_update_covered_states()
		_check_win_lose()


func _check_match():
	var counts: Dictionary = {}
	for card in _slot_items:
		counts[card.card_type] = counts.get(card.card_type, 0) + 1

	var match_type := -1
	for type_id in counts:
		if counts[type_id] >= 3:
			match_type = type_id
			break

	if match_type == -1:
		return

	_animating = true
	var removed := 0
	var i := 0
	while i < _slot_items.size() and removed < 3:
		if _slot_items[i].card_type == match_type:
			_slot_items.remove_at(i)
			removed += 1
		else:
			i += 1

	_refresh_slots()
	_animating = false
	_check_match()

	if not _animating:
		_update_covered_states()
		_check_win_lose()


func _check_win_lose():
	var all_collected := true
	for c in _cards:
		if not c.is_collected:
			all_collected = false
			break

	if all_collected:
		_game_over = true
		overlay.show()
		restart_btn.show()
		end_label.text = "You Win!"
		info_label.text = "You Win!"
		return

	if _slot_items.size() >= MAX_SLOTS:
		_game_over = true
		overlay.show()
		restart_btn.show()
		end_label.text = "Game Over"
		info_label.text = "Game Over"


func _refresh_slots():
	for i in range(MAX_SLOTS):
		var slot := _slot_indicators[i]
		if i < _slot_items.size():
			var card := _slot_items[i]
			var color = GameCard.TYPE_COLORS[card.card_type % GameCard.TYPE_COLORS.size()]
			slot.color = color
		else:
			slot.color = Color(1, 1, 1, 0.08)


func _process(delta):
	# Keep overlay fullscreen
	if overlay.visible:
		overlay.size = size
	# Position UI elements
	var sw = size.x
	var sh = size.y
	slot_container.position = Vector2(40, sh - 90)
	slot_container.size = Vector2(sw - 100, 60)
	end_label.position = Vector2(sw/2 - 160, sh/2 - 60)
	end_label.size = Vector2(320, 50)
	restart_btn.position = Vector2(sw/2 - 80, sh/2 + 30)
	restart_btn.size = Vector2(160, 50)
	info_label.position = Vector2(sw/2 - 200, 40)
	info_label.size = Vector2(400, 40)
