extends Control
class_name WinOverlay
## The score after the bear's walk, with "Play again" and "Next maze". It stays until she
## chooses: R plays again and Enter goes to the next maze. The buttons never take
## keyboard focus (`focus_mode` 0 in the scene), so Space, her Go key, cannot press one by
## habit (block 4.1r).

signal replay_pressed
signal next_pressed

@onready var _replay_button: Button = $PanelContainer/MarginContainer/Content/ReplayButton
@onready var _next_button: Button = $PanelContainer/MarginContainer/Content/NextButton


func _ready() -> void:
	if _replay_button != null:
		_replay_button.pressed.connect(_on_replay_pressed)
	if _next_button != null:
		_next_button.pressed.connect(_on_next_pressed)


func show_overlay() -> void:
	visible = true


## Sets the headline and the line under it, such as the hand-over score.
func set_result(title: String, subtitle: String) -> void:
	$PanelContainer/MarginContainer/Content/Title.text = title
	$PanelContainer/MarginContainer/Content/Subtitle.text = subtitle


func hide_overlay() -> void:
	visible = false


func _on_replay_pressed() -> void:
	replay_pressed.emit()


func _on_next_pressed() -> void:
	next_pressed.emit()
