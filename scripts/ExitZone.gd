extends Area2D

#@export var next_scene_path : String

@export var next_scene_path := "res://scdene/Level2.tscn"

var inside_players := []

func _on_body_entered(body):
	if body.is_in_group("players"):
		print("player girdi:", body.name)
		inside_players.append(body)
		check_transition()

func _on_body_exited(body):
	if body.is_in_group("players"):
		inside_players.erase(body)

func check_transition():
	if inside_players.size() >= 2:
		get_tree().change_scene_to_file(next_scene_path)
