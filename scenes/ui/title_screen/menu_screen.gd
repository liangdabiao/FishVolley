class_name MenuScreen
extends Node2D

enum MenuOption {Exhibition, Tournament, Local1v1, Settings}

signal button_click(menuoption)

@onready var exhibition_button := $CanvasLayer/Control/ExhibitionButton
@onready var local1v1_button := $CanvasLayer/Control/Local1v1Button
@onready var settings_button := $CanvasLayer/Control/SettingsButton

# R36S port: keyboard navigation — the pixel buttons are mouse-only by
# default, which is unusable with a gamepad. ui_up/ui_down moves the
# selection, ui_accept confirms, and the selected option is highlighted.
var options := []            # ui_option nodes in display order
var menu_options := []       # matching MenuOption values
var selected_index := 0
var t := 0.0                 # input grace period after screen swap

func _ready():
	exhibition_button.connect("click", on_button_click.bind(MenuOption.Exhibition))
	local1v1_button.connect("click", on_button_click.bind(MenuOption.Local1v1))
	settings_button.connect("click", on_button_click.bind(MenuOption.Settings))
	options = [exhibition_button, local1v1_button, settings_button]
	menu_options = [MenuOption.Exhibition, MenuOption.Local1v1, MenuOption.Settings]
	options[selected_index].set_selected(true)

func on_button_click(mode:MenuOption):
	emit_signal("button_click", mode)

func _process(_delta: float) -> void:
	t += _delta
	if t < 0.3:
		return
	if Input.is_action_just_pressed("ui_down"):
		_move_selection(1)
	elif Input.is_action_just_pressed("ui_up"):
		_move_selection(-1)
	elif Input.is_action_just_pressed("ui_accept"):
		on_button_click(menu_options[selected_index])

func _move_selection(dir: int) -> void:
	selected_index = (selected_index + dir + options.size()) % options.size()
	GameSounds.play(GameSounds.Sound.MenuNav)
	for i in options.size():
		options[i].set_selected(i == selected_index)
