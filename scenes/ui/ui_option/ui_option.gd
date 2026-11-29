extends Label

signal click

@export var hover_color : Color
@export var click_color : Color
@export var normal_color : Color

func _ready():
	connect("mouse_entered", on_mouse_hover.bind())
	connect("mouse_exited", on_mouse_exit.bind())
	connect("gui_input", on_gui_input.bind())

func on_mouse_hover():
	set("theme_override_colors/font_color", hover_color)
	GameSounds.play(GameSounds.Sound.MenuNav)

func on_mouse_exit():
	set("theme_override_colors/font_color", normal_color)

func on_gui_input(e:InputEvent):
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		GameSounds.play(GameSounds.Sound.MenuSelect)
		emit_signal("click")

# R36S port: keyboard navigation highlight (selected via ui_up/ui_down).
func set_selected(selected: bool) -> void:
	set("theme_override_colors/font_color", hover_color if selected else normal_color)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
