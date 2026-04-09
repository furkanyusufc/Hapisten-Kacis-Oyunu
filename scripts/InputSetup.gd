# res://scripts/InputSetup.gd
extends Node

# Bu script oyunun başında bir kere çalıştırılıp
# InputMap içine gerekli tuş atamalarını ekler.
# - Eğer editörde kalıcı olarak Input ayarlarına yazdırmak istersen
#   ProjectSettings.save() çağrısı ekleyebilirsin (opsiyonel).
# - Tek seferlik çalışmasını istiyorsan _ready()'de queue_free() ile kendini silebilirsin.

func _ready() -> void:
	# Oyunun başladığında varsayılan input'ları ekle
	add_default_inputs()
	print("InputSetup: tamamlandı.")
	# Eğer script sahneden sonra otomatik silinsin istersen aşağıdaki satırın yorumunu kaldır:
	# queue_free()

func add_default_inputs() -> void:
	# action_name : Key enum (Key.W gibi). Godot 4 için Key enum kullanıyoruz.
	# Eğer fiziksel klavye düzenine bağlı atama yapmak istersen
	# InputEventKey.physical_scancode özelliğini kullanabilirsin.
	var mappings := {
		# P1 - WASD kontrolleri
		"move_up_p1": Key.W,
		"move_down_p1": Key.S,
		"move_left_p1": Key.A,
		"move_right_p1": Key.D,
		"shoot_p1": Key.Space,
		"interact_p1": Key.E,

		# P2 - Ok tuşları ve sağ Ctrl (örnek)
		"move_up_p2": Key.Up,
		"move_down_p2": Key.Down,
		"move_left_p2": Key.Left,
		"move_right_p2": Key.Right,
		"shoot_p2": Key.ControlRight,
		"interact_p2": Key.Enter
	}

	# mappings içindeki her bir action için döngü
	for action_name in mappings.keys():
		var keycode = mappings[action_name]

		# Eğer bu action henüz yoksa oluştur
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
			print("InputSetup: action eklendi -> ", action_name)

		# Aynı action için önceden eklenmiş KeyEvent'leri temizle
		# (çakışma olmasın diye; joystick vb. event'ler korunur)
		var existing_events = InputMap.get_action_list(action_name)
		for ev in existing_events:
			if ev is InputEventKey:
				InputMap.action_erase_event(action_name, ev)

		# Yeni bir InputEventKey oluştur ve keycode ata
		var key_ev := InputEventKey.new()
		# normalde fiziksel_scancode yerine keycode kullanıyoruz,
		# fakat Türkçe (TR) düzen veya laptoplarda fiziksel scancode
		# farklı davranıyorsa key_ev.physical_scancode = <scancode> kullan.
		key_ev.keycode = keycode
		InputMap.action_add_event(action_name, key_ev)
		print("InputSetup: map -> ", action_name, " = ", keycode)

	# İsteğe bağlı: runtime değişikliklerini proje ayarına kalıcı kaydet
	# (genelde editörde çalıştırınca değişiklik kalıcı olur,
	# ama istersen ProjectSettings.save() ile kesin kaydedebilirsin.)
	# ProjectSettings.save()
