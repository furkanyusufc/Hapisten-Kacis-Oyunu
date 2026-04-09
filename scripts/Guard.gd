extends CharacterBody2D

# 1. DEĞİŞKENLER VE HATALARI ÖNLEYEN VARSAYILAN DEĞERLER
@export var chase_speed: float = 150.0  # image_508e69.jpg'deki Nil hatasını çözer
@export var attack_range: float = 300.0 # image_50ac2e.jpg'deki Nil hatasını çözer
@export var vision_range: float = 400.0

enum State {IDLE, CHASE, ATTACK, SEARCH}
var state = State.IDLE

var player: Node2D = null
var last_seen_position: Vector2 = Vector2.ZERO

func _physics_process(delta: float) -> void:
	look_for_player() # Her zaman en yakın oyuncuyu tara

	match state:
		State.IDLE:
			velocity = Vector2.ZERO
		State.CHASE:
			chase()
		State.ATTACK:
			attack_logic()
		State.SEARCH:
			search_logic() # YENİ: Son görülen yere gitme mantığı

	if player != null:
		print("Şu an kovaladığım hedef: ", player.name)

	move_and_slide()

# 2. OYUNCUYU BULMA VE HAFIZAYA ALMA
func look_for_player():
	var players = get_tree().get_nodes_in_group("players")
	if players.is_empty(): return

	# En yakın oyuncuyu bul
	var closest_player = players[0]
	var min_dist = global_position.distance_to(closest_player.global_position)
	
	for p in players:
		var d = global_position.distance_to(p.global_position)
		if d < min_dist:
			min_dist = d
			closest_player = p

	# Görüş mesafesindeyse kovala ve yerini hafızaya al
	if min_dist < vision_range:
		player = closest_player
		last_seen_position = player.global_position # Yerini sürekli güncelle
		if min_dist < attack_range:
			state = State.ATTACK
		else:
			state = State.CHASE
	else:
		# Oyuncu menzilden çıktıysa, durmak yerine son gördüğün yere git!
		if player != null:
			player = null
			state = State.SEARCH

# 3. KOVALAMA MANTIĞI
func chase():
	if player:
		var dir = (player.global_position - global_position).normalized()
		velocity = dir * chase_speed
		# Yönüne göre karakteri döndür
		$Sprite2D.flip_h = dir.x < 0

# 4. SALDIRI MANTIĞI
func attack_logic():
	velocity = Vector2.ZERO # Ateş ederken dur
	# Burada ateş etme fonksiyonunu (shoot) çağırabilirsin

# 5. GELİŞMİŞ ÖZELLİK: ARAMA MANTIĞI
func search_logic():
	# Hafızadaki son noktaya olan mesafe
	var dist_to_last_pos = global_position.distance_to(last_seen_position)
	
	if dist_to_last_pos > 10.0:
		# Seni en son gördüğü noktaya doğru yürür
		var dir = (last_seen_position - global_position).normalized()
		velocity = dir * (chase_speed * 0.7) # Aramayı biraz daha yavaş yapar
		$Sprite2D.flip_h = dir.x < 0
	else:
		# Noktaya ulaştı ve bulamadıysa beklemeye geçer
		velocity = Vector2.ZERO
		state = State.IDLE
