extends Node2D


func _on_3d_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/demo_2d.tscn")
	soundwaveMusicManager.play_playlist("game3d")


func _on_2d_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/demo_3d.tscn")
	soundwaveMusicManager.play_playlist("game2d")
