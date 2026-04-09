extends CanvasLayer   # Eğer HUDRoot bir Control ise

@export var max_hearts: int = 3
@export var heart_full: Texture2D
@export var heart_empty: Texture2D

@onready var hearts_container: HBoxContainer = $TopBar/Hearts

func _ready() -> void:
	add_to_group("hud")          # Player buradan bulacak
	_create_hearts(max_hearts)
	set_hp(max_hearts)

func _create_hearts(count: int) -> void:
	for c in hearts_container.get_children():
		c.queue_free()

	for i in count:
		var tex := TextureRect.new()
		tex.texture = heart_full
		tex.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		hearts_container.add_child(tex)

func set_hp(current_hp: int) -> void:
	var child_count := hearts_container.get_child_count()
	for i in child_count:
		var tex := hearts_container.get_child(i) as TextureRect
		if i < current_hp:
			tex.texture = heart_full
		else:
			tex.texture = heart_empty
