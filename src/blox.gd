extends Area3D

# fuzeDirection is a Vector3 which represent the direction which the Blox was
# fuzed from. If the Blox was attached from the positive x-axis then
# fuzeDirection = (1, 0, 0), negative y-axis: (0, -1, 0) etc.
var fuzeDirection

func _ready():
	# Make the spot of the Blox occupied
	Globals.occupied.append(global_position.round())


# Blox that are not attached to the player are the ones listening for
# collisions with the blox connected to the player so it is the non-connected 
# Blox which emits the Fuze signal.
func _on_area_entered(area):
	if "PlayerBlox" not in area.name:
		return
	if Globals.moving:
		await(SignalBus.move_done)
	# We need to wait until the player is done moving before we can fuze
	
	# Set fuzeDirection by taking the difference between itself and the 
	# Blox it fuzed to.
	fuzeDirection = global_position - area.global_position
	fuzeDirection = fuzeDirection.normalized()
	
	# The Blox which are not connected to the player should have MONITORING TRUE and ONLY MASK 1 TRUE
	# Blox connected to player should have MONITORABLE TRUE and ONLY LAYER 1 TRUE
	
	Globals.occupied.erase(global_position.round())
	SignalBus.fuze.emit(self)
