extends CharacterBody3D
const SPEED := 6.0
func _physics_process(delta: float) -> void:
 var v := Vector2(Input.get_action_strength("move_right")-Input.get_action_strength("move_left"),Input.get_action_strength("move_back")-Input.get_action_strength("move_forward"))
 var d := Vector3(v.x,0,v.y).normalized()
 velocity.x = d.x*SPEED
 velocity.z = d.z*SPEED
 if not is_on_floor(): velocity.y -= 20.0*delta
 else: velocity.y = -0.1
 move_and_slide()
