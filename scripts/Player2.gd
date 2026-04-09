extends CharacterBody2D

@export var speed := 200

func _ready() -> void:
	# Bu instance'ı "players" grubuna ekler -> diğer AI / GameManager kolayca bulur
	add_to_group("players")
	# Debug istersen aktif et:
	# print("Player ready. prefix=", input_prefix, " pos=", global_position)


func _physics_process(delta):
	var dir = Vector2.ZERO

	# Girdi kontrolleri (Input Map’te tanımlı olmalı)
	if Input.is_action_pressed("move_up_p2"):
		dir.y -= 1
	if Input.is_action_pressed("move_down_p2"):
		dir.y += 1
	if Input.is_action_pressed("move_left_p2"):
		dir.x -= 1
	if Input.is_action_pressed("move_right_p2"):
		dir.x += 1

	# Yönü normalize et (köşelere çapraz gitmeyi düzgün hale getirir)
	dir = dir.normalized()

	# Hareketi uygulaa
	velocity = dir * speed
	move_and_slide()
