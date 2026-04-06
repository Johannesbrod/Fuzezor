# This node is a template node for all levels. A level inherits everything 
# from this node and then the level can make local changes to form a 
# unique level. To create a new level, simply create a new inherited node 
# from level_base.tscn and start creating. Make sure to name levels correctly
# and place them in the /Levels folder

extends Node

#For naming newly instantiated blox
var FuzeNr = 1


func _ready():
	SignalBus.fuze.connect(_fuze)
	$Music.play()
	
	HUD.fade_in()
	
	var pBlox = preload("res://player_blox.tscn")
	pBlox = pBlox.instantiate()
	$PlayerV2/Cubes.add_child(pBlox)
	init()
	
	
# Can be used by levels if they want some own beahaviour in ready
func init():
	pass
	
	
func _fuze(b):
	$ClackSFX.play()
	
	var player = $PlayerV2
	
	var cubeNode = $PlayerV2/Cubes
	var relPos = b.position - player.global_position
	var fuzeDir = b.fuzeDirection
	var pShape = player.shape
	
	# Need to remove the exisitng Blox and create a new one for some reason
	var pBlox = preload("res://player_blox.tscn")
	call_deferred("remove_child", b)
	pBlox = pBlox.instantiate()
	cubeNode.add_child(pBlox)
	
	pBlox.position = relPos
	pBlox.name = "PlayerBlox%d" %FuzeNr
	FuzeNr += 1
	
	
	
	# How much the center should be moved after the fuze
	var offset = Vector3(0, 0, 0)
	
	# Fuze X direction
	if abs(fuzeDir.x) == 1:
		if abs(relPos.x) <= pShape.x / 2:
			# Inside shape, do nothing
			pass
		else:
			# Outside shape, expand it
			offset = fuzeDir / 2
			player.shape.x += 1
	
	# Fuze Y direction
	elif abs(fuzeDir.y) == 1:
		if abs(relPos.y) <= pShape.y / 2:
			pass
		else:
			offset = fuzeDir / 2
			player.shape.y += 1
	
	# Fuze Z direction		
	elif abs(fuzeDir.z) == 1:
		if abs(relPos.z) <= pShape.z / 2:
			pass
		else:
			offset = fuzeDir / 2
			player.shape.z += 1
	
	# Change the position so we stay in the center of all Blox
	# and move children in opposite direction
	player.position += offset
	
	for child in cubeNode.get_children():
		child.position -= offset


func fade_out():
	var tween = create_tween()
	tween.set_ease(tween.EASE_IN)
	tween.tween_property($Music, "volume_db", -80, 1.5)
	await(HUD.fade_out())
	

func _on_player_v_2_finish():
	Globals.current_level += 1
	Globals.occupied.clear()
	
	await(fade_out())
	
	get_tree().change_scene_to_file("res://Levels/level" + str(Globals.current_level) + ".tscn")


func _on_player_v_2_restart():
	Globals.occupied.clear()
	
	await(fade_out())
	
	get_tree().reload_current_scene()
