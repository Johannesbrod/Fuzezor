extends Area3D

# Emitted when the player completes a level
signal finish
signal restart

# The overall shape of the Blox mass in the current state,
# used to determine movement.
var shape = Vector3(1, 1, 1)

# The level which the player is in.
# A GridMap which can be found in the Main scene 
# which is the only node in the group "world"
var level

# The mesh library of the GridMap, used to determine floor and stuff
var mesh_lib

# The number of goal tiles on the map that have to be reached
var goal_tiles


func _ready():
	level = get_tree().get_first_node_in_group("world")
	mesh_lib = level.mesh_library
	
	# index 2 is the goal tile in the gridmap
	goal_tiles = len(level.get_used_cells_by_item(2))
	Globals.moving = false


func _physics_process(_delta):
	if Globals.moving:
		return
	
	# "Space" used for ray-casting
	#var space_state = get_world_3d().direct_space_state
	
	# If we moved or not
	var moved = false
	# Position of the player i.e the cente of all connected Blox
	var newPos = global_position
	var localPos = position
	
	# Move every child i.e Blox connected to player
	if Input.is_action_just_pressed("right"):
		# Current shape size
		var sX = shape.x
		var sY = shape.y
		
		# Amount we should move the center in x-axis
		var moveX = (sY / 2 + sX / 2)
		
		# FOR THIS TO WORK WE ASSUME PLAYER ALWAYS STARTS AT Y = 0 !!!
		# AND THAT THE FLOOR IS LOCATED AT Y = -1
		# New position of the center in y-axis
		var newY = (sX / 2 - 0.5)
		
		# Amount we should move the center in y-axis
		var moveY = newY - position.y
		
		# Determine the new position of the center
		newPos.x += moveX
		newPos.y += moveY
		
		# If we cannot move the children to the new position we should not move
		if await(rotate_children(Vector3(0, 0, 1), -PI/2, newPos)):
			# Finalize the position
			localPos.x += moveX
			localPos.y += moveY
			
			# Change the shape to match its new position
			shape.x = sY
			shape.y = sX
			
			moved = true
	
	elif Input.is_action_just_pressed("left"):
		
		var sX = shape.x
		var sY = shape.y
		
		var moveX = (sY / 2 + sX / 2)
		
		var newY = (sX / 2 - 0.5)
		
		var moveY = newY - position.y
		
		newPos.x -= moveX
		newPos.y += moveY
	
		if await(rotate_children(Vector3(0, 0, 1), PI/2, newPos)):
			localPos.x -= moveX
			localPos.y += moveY
			
			shape.x = sY
			shape.y = sX
			
			moved = true
		
	elif Input.is_action_just_pressed("forward"):
		
		var sZ = shape.z
		var sY = shape.y
		
		var moveZ = (sY / 2 + sZ / 2)
		
		# FOR THIS TO WORK WE ASSUME PLAYER ALWAYS STARTS AT Y = 0 !!!
		var newY = (sZ / 2 - 0.5)
		
		var moveY = newY - position.y
		
		newPos.z -= moveZ
		newPos.y += moveY
		
		if await(rotate_children(Vector3(1, 0, 0), -PI/2, newPos)):
			localPos.z -= moveZ
			localPos.y += moveY
			
			shape.z = sY
			shape.y = sZ
			
			moved = true
	
	elif Input.is_action_just_pressed("back"):
		
		var sZ = shape.z
		var sY = shape.y
		
		var moveZ = (sY / 2 + sZ / 2)
		
		# FOR THIS TO WORK WE ASSUME PLAYER ALWAYS STARTS AT Y = 0 !!!
		var newY = (sZ / 2 - 0.5)
		
		var moveY = newY - position.y
		
		newPos.z += moveZ
		newPos.y += moveY

		if await(rotate_children(Vector3(1, 0, 0), PI/2, newPos)):
			localPos.z += moveZ
			localPos.y += moveY
			
			shape.z = sY
			shape.y = sZ
			
			moved = true
	
	elif Input.is_action_just_pressed("restart"):
		restart.emit()
	
	position = localPos
	$Shape.mesh.size = shape + Vector3(0.1, 0.1, 0.1)
	
	if moved:
		$MoveSFX.play()
		SignalBus.move_done.emit()
		if at_goal():
			end_level()


func end_level():
	Globals.moving = true
	finish.emit()


# Does a lot of things more than just rotating children
# Also moves the children and animates movement
func rotate_children(rotationAxis, rotationAmount, centerPos):
	# Dictionary which stores the name of a child and its new local position
	var newChildPositions = {}
	# Get the new positions of each child
	for child in $Cubes.get_children():
		var childNewPos = child.position
		# Perform vector rotation to get new position
		childNewPos = childNewPos.rotated(rotationAxis, rotationAmount)

		newChildPositions[child.name] = childNewPos
		
	# Check if every child is above floor
	for key in newChildPositions:
		var childNewPos = newChildPositions[key]
		
		# The new global position of the child
		var newGlobalChildPos = centerPos + childNewPos
		
		# If there is a child which does not have any floor somewhere under it
		# then we should not move
		if is_occupied(newGlobalChildPos.round()) or not floor_below(newGlobalChildPos.round()):
			$AnimationStuck.play("shake")
			await($AnimationStuck.animation_finished)
			return false
		
	# If we made it here we can move
	
	var tween = create_tween()
	
	Globals.moving = true
	
	var animDuration = 0.1
	var diff = centerPos - global_position
	var halfWay = global_position + diff / 2
	
	var lift = Vector3(0, diff.length() / 4, 0)
	
	#tween.set_ease(Tween.EASE_IN_OUT)
	#tween.set_trans(Tween.TRANS_QUAD)
	tween.set_parallel(true)
	tween.tween_property($Cubes, "rotation", rotationAxis * rotationAmount / 2, animDuration)
	tween.tween_property(self, "position", halfWay + lift, animDuration)
	
	tween.chain().tween_property($Cubes, "rotation", rotationAxis * rotationAmount, animDuration)
	tween.tween_property(self, "position", centerPos, animDuration)
	
	await(tween.finished)
	
	# Scuffed solution but i fucking hate working with rotations and shit.
	# So now we animate it rotating but we don't actually rotate it.
	$Cubes.rotation = Vector3(0, 0, 0)
	
	Globals.moving = false
	
	# Finalize the position of each child
	for key in newChildPositions:
		var child = $Cubes.get_node(key)
		
		# Update child position
		child.position = newChildPositions[key]
		
		# Rotate meshes
		child.get_node("Mesh").rotate(rotationAxis, rotationAmount)
	
	return true


# Checks if a positions has a Blox in it, cause if it did
# then we can not move there
func is_occupied(pos):
	if pos in Globals.occupied:
		return true


func get_grid_at(x, y, z):
	# Gets the index of the grids mesh which can be used to access the mesh
	# from the meshlibrary
	var gridMeshIndex = level.get_cell_item(Vector3i(x, y, z))
	# If index is -1 then it means there is no grid in that pos, thus we return null
	if gridMeshIndex == -1:
		return null
	# Otherwise fetch the name of the mesh with said index, it will be used to
	# differentiate different grids, e.g floor, wall, etc
	return mesh_lib.get_item_name(gridMeshIndex)


# ASSUMES THAT THE FLOOR IS ALWAYS AT Y = -1
func floor_below(pos):
	var grid = get_grid_at(pos.x, -1, pos.z)
	if grid == "FloorMesh" or grid == "GoalMesh":
		return true
	return false


# ASSUMES THAT THE FLOOR IS ALWAYS AT Y = -1
func goal_below(pos):
	var grid = get_grid_at(pos.x, -1, pos.z)
	if grid == "GoalMesh":
		return true
	return false


func at_goal():
	var nrAtGoal = 0
	for child in $Cubes.get_children():
		# We only want children at the ground
		var childPos = child.global_position
		if int(round(childPos.y)) == 0:
			if goal_below(childPos.round()):
				nrAtGoal += 1
			else:
				return false
	
	if nrAtGoal == goal_tiles:
		return true
	return false
