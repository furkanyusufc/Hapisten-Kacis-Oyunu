extends Node

const SAVE_PATH_BASE := "user://saves/"

func save_game(data: Dictionary, slot: String = "slot1") -> void:
	# Artık gelen 'data'yı ekstra bir "player1" içine sarmıyoruz, doğrudan kaydediyoruz.
	var path := "user://save_%s.save" % slot
	var f = FileAccess.open(path, FileAccess.WRITE)
	if f:
		# Doğrudan data'yı JSON'a çeviriyoruz
		f.store_string(JSON.stringify(data)) 
		f.close()
		print("Saved game:", path)
	else:
		push_error("SaveManager: cannot open " + path)
		
func load_game(slot: String = "slot1") -> Dictionary:
	var path := "user://save_%s.save" % slot

	if not FileAccess.file_exists(path):
		return {}

	var f := FileAccess.open(path, FileAccess.READ)
	var raw := f.get_as_text()
	f.close()

	var res: Variant = JSON.parse_string(raw)

	if res == null:
		push_error("JSON parse hatası")
		return {}

	return res
