extends Area2D # Eğer bu bir alan ise Area2D kullanmalısın

@export var weapon_id : String = "gun"

func _on_body_entered(body):
	if body.is_in_group("players"):
		body.has_gun = true
		queue_free()
	"""if body.is_in_group("players"):
		if "has_gun" in body:
			body.has_gun = true
		
		if body.has_method("give_weapon"):
			body.give_weapon(weapon_id)
			
		queue_free() # Bu satır artık hata vermemeli
"""
