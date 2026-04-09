extends CharacterBody2D

var has_gun = false

@export var max_hp: int = 5
var hp: int = max_hp

@onready var hp_bar: ProgressBar = get_node("/root/Level1/UI/HpBar")
var hud: Node = null

# --- Hareket ve Ateş Ayarları ---
@export var speed: float = 300.0      
@export var bullet_scene: PackedScene 
@export var fire_rate: float = 0.3    

var fire_cooldown: float = 0.0        
@onready var muzzle: Node2D = $Gun/Muzzle
var last_dir: Vector2 = Vector2.RIGHT

func _ready() -> void:
	add_to_group("players")
	
	# OYUNU SADECE BİR KERE YÜKLÜYORUZ
	if SaveManager:
		var data: Dictionary = SaveManager.load_game("slot1")
		
		# Eğer veri varsa (boş değilse) yükle
		if data != null and not data.is_empty():
			if data.has("player1"):
				var d: Dictionary = data["player1"]

				if d.has("pos"):
					var pos = d["pos"]
					# X ve Y'yi metin değil sayı (float) olarak okuyup pozisyonu ayarlıyoruz
					global_position = Vector2(float(pos["x"]), float(pos["y"]))

				if d.has("hp"):
					hp = int(d["hp"])

				if d.has("has_gun"):
					has_gun = bool(d["has_gun"])
	
	# Yükleme bittikten sonra barları 1 kere güncelle
	_update_hp_bar()
	_update_hud_hp()

func _update_hp_bar() -> void:
	if hp_bar:
		hp_bar.value = hp

func _update_hud_hp() -> void:
	var hud_node := get_tree().get_first_node_in_group("hud")
	if hud_node:
		hud_node.set_hp(hp)

func take_damage(amount: int) -> void:
	hp -= amount
	hp = clamp(hp, 0, max_hp)

	_update_hp_bar()
	_update_hud_hp()

	if hp <= 0:
		# Ölme / respawn buraya
		die()

func _physics_process(delta: float) -> void:
	# --------- HAREKET GİRDİLERİ ---------
	var move_dir := Vector2.ZERO

	if Input.is_action_pressed("move_left_p1"):
		move_dir.x -= 1
	if Input.is_action_pressed("move_right_p1"):
		move_dir.x += 1
	if Input.is_action_pressed("move_up_p1"):
		move_dir.y -= 1
	if Input.is_action_pressed("move_down_p1"):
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

	if has_gun and Input.is_action_pressed("shoot_p1") and fire_cooldown <= 0.0:
		_shoot()
		fire_cooldown = fire_rate

	# --------- KAYDETME (SAVE) İŞLEMİ ---------
	if Input.is_action_just_pressed("save_game"):
		# Objeleri bul (Eğer sahnede yoksalar oyun çökmesin diye get_node_or_null kullanıyoruz)
		var p1 = get_node_or_null("/root/Level1/Players/Player")
		var p2 = get_node_or_null("/root/Level1/Players/Node2D")
		var guard = get_node_or_null("/root/Level1/Guard2")

		var data: Dictionary = {}

		if p1:
			data["player1"] = {
				# İŞTE EN ÖNEMLİ KISIM: X ve Y'yi ayırarak kaydediyoruz!
				"pos": {"x": p1.global_position.x, "y": p1.global_position.y},
				"hp": p1.hp,
				"has_gun": p1.has_gun
			}

		if p2:
			data["player2"] = {
				"pos": {"x": p2.global_position.x, "y": p2.global_position.y},
				"hp": p2.hp,
				"has_gun": p1.has_gun
			}

		if guard:
			data["guard2"] = {
				"pos": {"x": guard.global_position.x, "y": guard.global_position.y},
			}
		
		if SaveManager:
			# NOT: SaveManager içindeki kod bu 'data'yı alıp tekrar "player1" içine sarabilir.
			SaveManager.save_game(data, "slot1")
			print("Oyun başarıyla kaydedildi!")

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

	var dir := velocity.normalized()
	if dir == Vector2.ZERO:
		dir = last_dir
		
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT   

	if b.has_method("set_direction"):
		b.set_direction(dir)
	elif b.has_variable("direction"):
		b.direction = dir
	
	if $ShootSound:
		$ShootSound.play()

func give_weapon(id: String):
	if id == "gun":
		has_gun = true

func die():
	queue_free()
