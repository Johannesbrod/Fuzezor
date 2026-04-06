extends Node


func _ready():
	call_deferred("init")
	
	
func init():
	Globals.current_level = 1
	load_level(1)
		

func load_level(num):
	get_tree().change_scene_to_file("res://Levels/level" + str(num) + ".tscn")


