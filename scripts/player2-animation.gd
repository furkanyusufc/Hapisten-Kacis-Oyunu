# player2-animation.gd
extends CharacterBody2D

@export var bullet_scene: PackedScene

@onready var muzzle: Node2D = $Gun/Muzzle
var last_dir: Vector2 = Vector2.RIGHT
var has_gun = false

@export var max_hp: int = 5
var hp: int = max_hp

@onready var hp_bar: ProgressBar = get_node("/root/Level1/UI/HpBar2")

@export var speed: float = 300.0

@onready var anim: AnimationPlayer = $AnimationPlayer

var fire_cooldown: float = 0.0   
@export var fire_rate: float = 0.3    

func _ready() -> void:
	print(muzzle)
	add_to_group("players")
	call_deferred("_load_from_save")
	_update_hp_bar() # OYUN BAŞLADIĞINDA BARI EŞİTLEMEK İÇİN BUNU EKLEDİK

func _load_from_save() -> void:
	if SaveManager:
		var data: Dictionary = SaveManager.load_game("slot1") 
		
		if data != null and not data.is_empty():
			if data.has("player2"):
				var d: Dictionary = data["player2"]
				
				if d.has("pos"):
					var pos = d["pos"]
					global_position = Vector2(float(pos["x"]), float(pos["y"]))
			
				# CANI YÜKLEME KISMI
				if d.has("hp"):
					hp = int(d["hp"])
					_update_hp_bar() # Can yüklendikten sonra barı anında güncelle!

func _physics_process(delta: float) -> void:
	
	#var move_dir := Vector2.ZERO
	var move_dir := Vector2.ZERO

	if Input.is_action_pressed("move_left_p2"):
		move_dir.x -= 1
	if Input.is_action_pressed("move_right_p2"):
		move_dir.x += 1
	if Input.is_action_pressed("move_up_p2"):
		move_dir.y -= 1
	if Input.is_action_pressed("move_down_p2"):
		move_dir.y += 1

	if move_dir != Vector2.ZERO:
		move_dir = move_dir.normalized()
		velocity = move_dir * speed
		last_dir = move_dir
	else:
		velocity = Vector2.ZERO

	move_and_slide()

	# --------- ATEŞ COOLDOWN ---------
	if fire_cooldown > 0.0:
		fire_cooldown -= delta

	if has_gun and Input.is_action_pressed("shoot_p2") and fire_cooldown <= 0.0:
		_shoot()
		fire_cooldown = fire_rate
	
func _update_hp_bar() -> void:
	if hp_bar:
		hp_bar.value = hp

func _update_hud_hp() -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud:
		hud.set_hp(hp)

func take_damage(amount: int) -> void:
	hp -= amount
	hp = clamp(hp, 0, max_hp)

	_update_hp_bar()
	#_update_hud_hp()

	if hp <= 0:
		# Ölme / respawn buraya
		die()

func _shoot() -> void:
	if bullet_scene == null:
		push_warning("Player: bullet_scene Inspector'dan atanmadı!")
		return

	var b := bullet_scene.instantiate()
	if b == null:
		return
	
	b.shooter = self 
	
	get_tree().current_scene.add_child(b)

	if muzzle != null:
		b.global_position = muzzle.global_position
	else:
		b.global_position = global_position

	var dir := last_dir
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT   

	if b.has_method("set_direction"):
		b.set_direction(dir)
	elif b.has_variable("direction"):
		b.direction = dir
	
	if $ShootSound:
		$ShootSound.play()


func die():
	queue_free()

func load_player():
	var data_to_save = {
		"pos": {"x": global_position.x, "y": global_position.y},
		"hp": hp,
		"has_gun": has_gun
	}
	return data_to_save
