# res://scripts/Bullet.gd
extends Area2D

@export var speed := 420.0        # piksel/sn
@export var life_time := 3.0      # saniye
@export var damage: int = 1       # vurunca kaç can götürsün

var direction: Vector2 = Vector2.ZERO
var shooter: Node = null # YENİ: Mermiyi kimin sıktığını burada tutacağız

func _ready() -> void:
	var t := Timer.new()
	t.one_shot = true
	t.wait_time = life_time
	add_child(t)
	t.timeout.connect(queue_free)
	t.start()

func set_direction(dir: Vector2) -> void:
	direction = dir.normalized()

func _physics_process(delta: float) -> void:
	if direction != Vector2.ZERO:
		global_position += direction * speed * delta

# === Çarpışma (Sinyali BURAYA bağladığından emin ol) ===
func _on_body_entered(body: Node2D) -> void:
	# 1. KENDİNİ VURMAYI ENGELLE: Eğer çarptığım obje beni ateşleyen kişiyse yoksay!
	
	print("çarptı:", body.name)
		
	if body == shooter:
		return 
		
	# 2. Çarptığı objenin canı yanabiliyorsa (Player veya Guard fark etmez) hasar ver
	if body.has_method("take_damage"):
		body.take_damage(damage)
	
	if body.is_in_group("guards"):
		print("guarda çarptı!")
		body.die()
	
	# 3. Her halükarda mermiyi yok et (duvara da çarpsa, adama da çarpsa)
	queue_free()
