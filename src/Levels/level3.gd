extends "res://level_base.gd"


func init():
	await get_tree().create_timer(3.0).timeout
	HUD.show_info()
