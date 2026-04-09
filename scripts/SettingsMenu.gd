# res://scripts/SettingsMenu.gd
extends Control

@onready var master_slider: HSlider = $Panel/VBoxContainer/MasterRow/MasterSlider
@onready var music_slider: HSlider  = $Panel/VBoxContainer/MusicRow/MusicSlider
@onready var sfx_slider: HSlider    = $Panel/VBoxContainer/SfxRow/SfxSlider
@onready var back_button: Button    = $Panel/VBoxContainer/BackButton

func _ready() -> void:
	# Menü, oyun pause iken de çalışabilsin
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	# İlk başta gizli olsun
	hide()

	# Slider sinyalleri
	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)

	# Geri butonu sinyali
	back_button.pressed.connect(_on_back_button_pressed)

func open() -> void:
	show()
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func close() -> void:
	hide()
	get_tree().paused = false

# 0..100 arası slider değerini dB'ye çevir
func _slider_to_db(v: float) -> float:
	if v <= 0.0:
		return -80.0
	return linear_to_db(v / 100.0)

func _on_master_changed(value: float) -> void:
	var idx = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(idx, _slider_to_db(value))

func _on_music_changed(value: float) -> void:
	var idx = AudioServer.get_bus_index("Music") # müzik bus adın farklıysa düzelt
	AudioServer.set_bus_volume_db(idx, _slider_to_db(value))

func _on_sfx_changed(value: float) -> void:
	var idx = AudioServer.get_bus_index("SFX")   # efekt bus adın farklıysa düzelt
	AudioServer.set_bus_volume_db(idx, _slider_to_db(value))

func _on_back_button_pressed() -> void:
	close()
