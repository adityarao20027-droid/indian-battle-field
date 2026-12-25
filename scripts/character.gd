extends CharacterBody3D

@export var team_color: Color = Color(0.15, 0.35, 0.8)
@export var controlled := false
@export var bot_seed := 1

const WALK_SPEED := 5.8
const SPRINT_SPEED := 8.5
const JUMP_VELOCITY := 5.0
const GRAVITY := 19.0
const MAX_HEALTH := 100.0
var health := MAX_HEALTH
var fire_cooldown := 0.0
var bot_think := 0.0
var anim_clock := 0.0
var move_amount := 0.0
var target: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var model_root: Node3D
var left_leg: Node3D
var right_leg: Node3D
var left_arm: Node3D
var right_arm: Node3D
var muzzle: Marker3D
var weapon_label := "ASSAULT RIFLE"

func _ready() -> void:
 _build_humanoid()
 add_to_group("combatants")
 if controlled:
  add_to_group("player")
  _setup_camera()
  _setup_input()
 else:
  add_to_group("bots")

func _mat(c: Color, metal := 0.0) -> StandardMaterial3D:
 var m := StandardMaterial3D.new()
 m.albedo_color = c
 m.roughness = 0.72
 m.metallic = metal
 return m

func _part(parent: Node3D, mesh: Mesh, pos: Vector3, color: Color, name: String) -> MeshInstance3D:
 var n := MeshInstance3D.new()
 n.name = name
 n.mesh = mesh
 n.position = pos
 n.material_override = _mat(color)
 parent.add_child(n)
 return n

func _build_humanoid() -> void:
 model_root = Node3D.new()
 model_root.name = "FullBodyCharacter"
 add_child(model_root)
 var dark := Color(0.12,0.14,0.16)
 var cloth := team_color
 var skin := Color(0.68,0.48,0.34)
 var torso := CapsuleMesh.new()
 torso.radius = 0.34
 torso.height = 0.95
 _part(model_root,torso,Vector3(0,1.25,0),cloth,"Torso")
 var vest := BoxMesh.new()
 vest.size = Vector3(0.62,0.52,0.22)
 _part(model_root,vest,Vector3(0,1.3,-0.02),dark,"Tactical vest")
 var head := SphereMesh.new()
 head.radius = 0.22
 head.height = 0.44
 _part(model_root,head,Vector3(0,1.98,0),skin,"Head")
 var helmet := SphereMesh.new()
 helmet.radius = 0.25
 helmet.height = 0.2
 _part(model_root,helmet,Vector3(0,2.15,0),Color(0.18,0.22,0.2),"Helmet")
 var leg_mesh := CapsuleMesh.new()
 leg_mesh.radius = 0.13
 leg_mesh.height = 0.78
 left_leg = Node3D.new()
 left_leg.position = Vector3(-0.18,0.78,0)
 model_root.add_child(left_leg)
 _part(left_leg,leg_mesh,Vector3(0,-0.22,0),dark,"Left leg")
 right_leg = Node3D.new()
 right_leg.position = Vector3(0.18,0.78,0)
 model_root.add_child(right_leg)
 _part(right_leg,leg_mesh,Vector3(0,-0.22,0),dark,"Right leg")
 var arm_mesh := CapsuleMesh.new()
 arm_mesh.radius = 0.105
 arm_mesh.height = 0.68
 left_arm = Node3D.new()
 left_arm.position = Vector3(-0.43,1.48,0)
 model_root.add_child(left_arm)
 _part(left_arm,arm_mesh,Vector3(0,-0.25,0),cloth,"Left arm")
 right_arm = Node3D.new()
 right_arm.position = Vector3(0.43,1.48,0)
 model_root.add_child(right_arm)
 _part(right_arm,arm_mesh,Vector3(0,-0.25,0),cloth,"Right arm")
 # Original low-poly rifle silhouette, attached in front of the chest.
 var gun := Node3D.new()
 gun.name = "Original rifle prop"
 gun.position = Vector3(0.48,1.38,-0.42)
 model_root.add_child(gun)
 var receiver := BoxMesh.new()
 receiver.size = Vector3(0.13,0.13,0.62)
 _part(gun,receiver,Vector3(0,0,-0.22),Color(0.12,0.14,0.13),"Receiver")
 var barrel := CylinderMesh.new()
 barrel.top_radius = 0.025
 barrel.bottom_radius = 0.025
 barrel.height = 0.55
 var barrel_part := _part(gun,barrel,Vector3(0,0,-0.76),Color(0.08,0.09,0.08),"Barrel")
 barrel_part.rotation_degrees.x = 90
 var stock := BoxMesh.new()
 stock.size = Vector3(0.12,0.16,0.22)
 _part(gun,stock,Vector3(0,0,0.18),dark,"Stock")
 muzzle = Marker3D.new()
 muzzle.position = Vector3(0,0,-1.05)
 gun.add_child(muzzle)
 var collision := CollisionShape3D.new()
 var capsule_shape := CapsuleShape3D.new()
 capsule_shape.radius = 0.38
 capsule_shape.height = 2.15
 collision.shape = capsule_shape
 collision.position.y = 1.08
 add_child(collision)

func _setup_camera() -> void:
 camera_pivot = Node3D.new()
 camera_pivot.position = Vector3(0,1.65,0)
 add_child(camera_pivot)
 var spring := SpringArm3D.new()
 spring.spring_length = 5.2
 spring.margin = 0.25
 camera_pivot.add_child(spring)
 camera = Camera3D.new()
 camera.position = Vector3(0,0,0)
 camera.current = true
 spring.add_child(camera)

func _setup_input() -> void:
 _bind_key("move_forward",KEY_W)
 _bind_key("move_back",KEY_S)
 _bind_key("move_left",KEY_A)
 _bind_key("move_right",KEY_D)
 _bind_key("jump",KEY_SPACE)
 _bind_key("fire",KEY_F)
 _bind_key("sprint",KEY_SHIFT)
 _bind_key("reload",KEY_R)

func _bind_key(action: String, key: Key) -> void:
 if not InputMap.has_action(action):
  InputMap.add_action(action)
 var event := InputEventKey.new()
 event.physical_keycode = key
 InputMap.action_add_event(action,event)

func _unhandled_input(event: InputEvent) -> void:
 if not controlled:
  return
 if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
  rotate_y(-event.relative.x * 0.003)
  camera_pivot.rotate_x(-event.relative.y * 0.003)
  camera_pivot.rotation.x = clampf(camera_pivot.rotation.x,deg_to_rad(-55),deg_to_rad(35))
 if event is InputEventScreenDrag:
  if event.position.x > get_viewport().get_visible_rect().size.x * 0.42:
   rotate_y(-event.relative.x * 0.004)
   camera_pivot.rotate_x(-event.relative.y * 0.004)
   camera_pivot.rotation.x = clampf(camera_pivot.rotation.x,deg_to_rad(-55),deg_to_rad(35))

func _physics_process(delta: float) -> void:
 fire_cooldown = maxf(0.0,fire_cooldown-delta)
 if controlled:
  _player_motion(delta)
  if Input.is_action_pressed("fire") and fire_cooldown <= 0.0:
   _fire_weapon()
 else:
  _bot_motion(delta)
 _animate_body(delta)

func _player_motion(delta: float) -> void:
 var input := Input.get_vector("move_left","move_right","move_forward","move_back")
 var wish := (transform.basis * Vector3(input.x,0,input.y)).normalized()
 var speed := SPRINT_SPEED if Input.is_action_pressed("sprint") else WALK_SPEED
 velocity.x = move_toward(velocity.x,wish.x*speed,22.0*delta)
 velocity.z = move_toward(velocity.z,wish.z*speed,22.0*delta)
 if not is_on_floor():
  velocity.y -= GRAVITY*delta
 else:
  velocity.y = -0.2
  if Input.is_action_just_pressed("jump"):
   velocity.y = JUMP_VELOCITY
 move_amount = Vector2(velocity.x,velocity.z).length()/SPRINT_SPEED
 move_and_slide()

func _bot_motion(delta: float) -> void:
 bot_think -= delta
 if bot_think <= 0.0:
  bot_think = 0.35
  target = null
  var best_distance := INF
  for candidate in get_tree().get_nodes_in_group("combatants"):
   if candidate == self or not is_instance_valid(candidate):
    continue
   if candidate.team_color == team_color:
    continue
   var candidate_distance := global_position.distance_to(candidate.global_position)
   if candidate_distance < best_distance:
    best_distance = candidate_distance
    target = candidate
 if target == null or not is_instance_valid(target):
  return
 var to_target := target.global_position-global_position
 var distance := to_target.length()
 var direction := to_target.normalized()
 look_at(Vector3(target.global_position.x,global_position.y,target.global_position.z),Vector3.UP)
 if distance > 10.0:
  velocity.x = direction.x*WALK_SPEED*0.72
  velocity.z = direction.z*WALK_SPEED*0.72
 else:
  velocity.x = move_toward(velocity.x,0,18*delta)
  velocity.z = move_toward(velocity.z,0,18*delta)
  if fire_cooldown <= 0.0:
   _bot_fire()
 if not is_on_floor():
  velocity.y -= GRAVITY*delta
 else:
  velocity.y = -0.2
 move_amount = Vector2(velocity.x,velocity.z).length()/WALK_SPEED
 move_and_slide()

func _fire_weapon() -> void:
 fire_cooldown = 0.14
 if camera == null:
  return
 var from := camera.global_position
 var to := from + (-camera.global_transform.basis.z)*100.0
 var query := PhysicsRayQueryParameters3D.create(from,to)
 query.exclude = [get_rid()]
 var hit := get_world_3d().direct_space_state.intersect_ray(query)
 if hit.has("collider"):
  var victim = hit["collider"]
  if victim is CharacterBody3D and victim != self and victim.has_method("take_damage"):
   victim.take_damage(25.0)

func _bot_fire() -> void:
 fire_cooldown = 0.65
 if target and is_instance_valid(target):
  target.take_damage(4.0)

func take_damage(amount: float) -> void:
 health = maxf(0.0,health-amount)
 if health <= 0.0:
  if controlled:
   health = MAX_HEALTH
   global_position = Vector3(-35,0,-30)
  else:
   queue_free()

func _animate_body(delta: float) -> void:
 anim_clock += delta * (5.0 + move_amount*8.0)
 if left_leg:
  left_leg.rotation.x = sin(anim_clock)*0.62*move_amount
  right_leg.rotation.x = -sin(anim_clock)*0.62*move_amount
  left_arm.rotation.x = -sin(anim_clock)*0.35*move_amount
  right_arm.rotation.x = sin(anim_clock)*0.35*move_amount
