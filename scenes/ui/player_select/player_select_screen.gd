extends Node2D

signal back
signal start_game(setup, fish1, fish2, difficulty)

@onready var play_button := $CanvasLayer/TextureRect/PlayButton
@onready var back_button := $CanvasLayer/TextureRect/BackButton
@onready var char1_select := $CanvasLayer/TextureRect/CharacterSelect
@onready var char2_select := $CanvasLayer/TextureRect/CharacterSelect2
@onready var player_two_label := $CanvasLayer/TextureRect/PlayerTwoLabel
@onready var controls_2_texture := $CanvasLayer/TextureRect/ControlsPlayerTwoTexture
@onready var difficulty_picker := $CanvasLayer/TextureRect/DifficultyLevel

var current_setup := MenuScreen.MenuOption.Exhibition

# R36S port: keyboard navigation — ui_left/right cycles your fish,
# ui_up/down switches PLAY/BACK, ui_accept activates, ui_cancel goes back.
var selected := "play"
var t := 0.0

func initialize_screen(menu_option: MenuScreen.MenuOption):
	current_setup = menu_option

func _ready():
	play_button.connect("click", on_play_pressed.bind())
	back_button.connect("click", on_back_pressed.bind())
	if current_setup == MenuScreen.MenuOption.Exhibition:
		player_two_label.text = "CPU"
		controls_2_texture.visible = false
		difficulty_picker.visible = true
	_update_highlight()

func _process(_delta: float) -> void:
	t += _delta
	if t < 0.3:
		return
	if Input.is_action_just_pressed("ui_down"):
		selected = "back"
		_update_highlight()
	elif Input.is_action_just_pressed("ui_up"):
		selected = "play"
		_update_highlight()
	elif Input.is_action_just_pressed("ui_accept"):
		if selected == "play":
			on_play_pressed()
		else:
			on_back_pressed()
	elif Input.is_action_just_pressed("ui_cancel"):
		on_back_pressed()
	elif Input.is_action_just_pressed("ui_left") and selected == "play":
		char1_select.on_prev_press()
	elif Input.is_action_just_pressed("ui_right") and selected == "play":
		char1_select.on_next_press()

func _update_highlight() -> void:
	play_button.set_selected(selected == "play")
	back_button.set_selected(selected == "back")

func on_play_pressed():
	emit_signal("start_game", current_setup, char1_select.current_index, char2_select.current_index, difficulty_picker.current_index)

func on_back_pressed():
	emit_signal("back")
