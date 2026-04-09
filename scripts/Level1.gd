extends Node2D

@onready var settings_menu: Control = $UI/SettingsMenu  # yolu sahne hiyerarşine göre düzelt

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"): # Varsayılan ESC
		if settings_menu.visible:
			settings_menu.close()
		else:
			settings_menu.open()
