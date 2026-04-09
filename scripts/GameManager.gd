# GameManager.gd
# Oyunda alarm/uyarı yönetimi yapan merkezi node script'i.
# Bunu Level root'a ekleyebilir veya Project Settings -> Autoload ile tekil (singleton) yapabilirsin.

extends Node  # Bu script herhangi bir Node üzerine bağlanır (Node, Node2D vb. olabilir)

# Alarmın aktif olup olmadığını tutan değişken (boolean)
var alarm_active: bool = false

# Sinyaller (diğer nesneler/bileşenler bu sinyallere bağlanabilir)
# "alarm_started" -> alarm başladığında gönderilir, origin: alarmı başlatan pozisyon (Vector2)
signal alarm_started(origin: Vector2)
# "alarm_cleared" -> alarm temizlendiğinde gönderilir (parametresiz)
signal alarm_cleared()

# Alarm başlatma fonksiyonu
# origin: alarmı başlatan pozisyonu bildir (ör. guard veya kamera pozisyonu)
func start_alarm(origin: Vector2) -> void:
	# Eğer zaten alarm aktifse tekrar işleme girme
	if alarm_active:
		return

	# Alarm durumunu aktif yap
	alarm_active = true

	# "alarm_started" sinyalini yayınla; UI, ses veya diğer sistemler bunu dinleyebilir
	emit_signal("alarm_started", origin)

	# Tüm guard (düşman) nesnelerine haber ver:
	# Sahnedeki "guards" grubuna ait tüm node'ların "on_alert" metodunu çağırır.
	# (Her guard node'u Editor'da veya kodla add_to_group("guards") ile 'guards' grubuna eklenmiş olmalı)
	get_tree().call_group("guards", "on_alert", origin)

# Alarmı temizleme fonksiyonu
func clear_alarm() -> void:
	# Alarm durumunu kapat
	alarm_active = false

	# "alarm_cleared" sinyalini yayınla; UI veya guardlar buna bağlanabilir
	emit_signal("alarm_cleared")
	
func _on_SaveButton_pressed() -> void:
	save_current_state("slot1")

func save_current_state(slot: String = "slot1") -> void:
	var p1 := get_node("Players/Player")           # sahnenize göre path düzeltin
	var p2 := get_node("Players/Node2D")          # player2 path
	var guard := get_node("Guard2")               # guard path

	if p1 == null or p2 == null or guard == null:
		push_error("Node bulunamadı!")
		return

	var data := {
		"player1": {
			"pos": {
				"x": p1.global_position.x,
				"y": p1.global_position.y
			},
			"hp": p1.hp,
			"has_gun": p1.has_gun
		},
		"player2": {
			"pos": {
				"x": p2.global_position.x,
				"y": p2.global_position.y
			},
			"hp": p2.hp,
			"has_gun": p2.has_gun if p2.has_method("has_gun") else false
		},
		"guard2": {
			"pos": {
				"x": guard.global_position.x,
				"y": guard.global_position.y
			},
			"hp": guard.hp if guard.has_method("hp") else null
		}
	}
	SaveManager.save_game(data, slot)
