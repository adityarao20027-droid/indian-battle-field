extends Node3D

func _ready() -> void:
 _setup_world()
 _build_lucknow_arena()
 _spawn_squads()
 _build_hud()

func _mat(c: Color) -> StandardMaterial3D:
 var m := StandardMaterial3D.new()
 m.albedo_color = c
 m.roughness = 0.82
 return m

func _setup_world() -> void:
 var world := WorldEnvironment.new()
 var env := Environment.new()
 env.background_mode = Environment.BG_SKY
 env.sky = Sky.new()
 env.sky.sky_material = ProceduralSkyMaterial.new()
 env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color = Color(0.68,0.66,0.6)
 env.ambient_light_energy = 0.8
 env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
 env.tonemap_exposure = 1.15
 env.fog_enabled = true
 env.fog_light_color = Color(0.78,0.67,0.52)
 env.fog_density = 0.0018
 world.environment = env
 add_child(world)
 var sun := DirectionalLight3D.new()
 sun.rotation_degrees = Vector3(-38,-28,0)
 sun.light_energy = 1.35
 sun.shadow_enabled = true
 add_child(sun)

func _box(n: String,p: Vector3,s: Vector3,c: Color) -> void:
 var body := StaticBody3D.new()
 body.name = n
 body.position = p
 var mesh := MeshInstance3D.new()
 var bm := BoxMesh.new()
 bm.size = s
 mesh.mesh = bm
 mesh.material_override = _mat(c)
 body.add_child(mesh)
 var col := CollisionShape3D.new()
 var shape := BoxShape3D.new()
 shape.size = s
 col.shape = shape
 body.add_child(col)
 add_child(body)

func _build_lucknow_arena() -> void:
 _box("Paved arena floor",Vector3(0,-0.5,0),Vector3(100,1,100),Color(0.43,0.42,0.36))
 for x in [-49.0,49.0]:
  _box("Boundary",Vector3(x,3,0),Vector3(2,6,100),Color(0.58,0.48,0.37))
 for z in [-49.0,49.0]:
  _box("Boundary",Vector3(0,3,z),Vector3(100,6,2),Color(0.58,0.48,0.37))
 # Main monument courtyard and arched market lanes, in sandstone palette.
 _box("Bara Imambara facade",Vector3(0,6,-35),Vector3(30,12,4),Color(0.78,0.67,0.52))
 _box("Rumi Darwaza gateway",Vector3(34,5,0),Vector3(5,10,22),Color(0.82,0.68,0.5))
 _box("Chowk market north",Vector3(-32,4,30),Vector3(22,8,5),Color(0.68,0.48,0.34))
 _box("Chowk market south",Vector3(26,4,-28),Vector3(22,8,5),Color(0.72,0.54,0.39))
 for p in [Vector3(-20,1,-12),Vector3(-6,1,12),Vector3(12,1,-15),Vector3(22,1,14),Vector3(0,1,0),Vector3(-34,1,0)]:
  _box("Stone street cover",p,Vector3(8,2.2,3),Color(0.67,0.58,0.46))
 # Decorative arch rhythm on the facades.
 for i in range(6):
  _box("Facade pier",Vector3(-12+i*4,5,-32),Vector3(0.7,10,4.5),Color(0.57,0.42,0.31))
  _box("Market arcade pier",Vector3(-40+i*3,3,27),Vector3(0.6,6,5),Color(0.53,0.38,0.29))
 # Domes and minaret-like towers.
 for p in [Vector3(-8,13,-35),Vector3(8,13,-35),Vector3(34,11,-8),Vector3(34,11,8)]:
  var dome := MeshInstance3D.new()
  var sphere := SphereMesh.new()
  sphere.radius = 3.2
  sphere.height = 5.2
  dome.mesh = sphere
  dome.position = p
  dome.material_override = _mat(Color(0.63,0.54,0.43))
  add_child(dome)
 for x in [-15.0,-9.0,9.0,15.0]:
  _box("Minaret tower",Vector3(x,8,-35),Vector3(1.2,16,1.2),Color(0.72,0.59,0.44))
 # Tree clusters.
 for p in [Vector3(-40,2,-18),Vector3(40,2,22),Vector3(-38,2,18),Vector3(18,2,38)]:
  var trunk := MeshInstance3D.new()
  var cyl := CylinderMesh.new()
  cyl.height = 4
  cyl.top_radius = 0.35
  cyl.bottom_radius = 0.5
  trunk.mesh = cyl
  trunk.position = p
  trunk.material_override = _mat(Color(0.25,0.17,0.1))
  add_child(trunk)
  var crown := MeshInstance3D.new()
  var foliage := SphereMesh.new()
  foliage.radius = 3.2
  crown.mesh = foliage
  crown.position = p+Vector3(0,3,0)
  crown.material_override = _mat(Color(0.16,0.29,0.16))
  add_child(crown)

func _spawn_squads() -> void:
 var blue := Color(0.13,0.32,0.68)
 var red := Color(0.62,0.17,0.13)
 for i in range(4):
  _spawn_actor(Vector3(-35+i*3,0,-30),blue,i==0,i+1)
  _spawn_actor(Vector3(35-i*3,0,30),red,false,i+5)

func _spawn_actor(p: Vector3,c: Color,is_player: bool,seed: int) -> void:
 var actor := CharacterBody3D.new()
 actor.set_script(load("res://scripts/character.gd"))
 actor.set("team_color",c)
 actor.set("controlled",is_player)
 actor.set("bot_seed",seed)
 actor.position = p
 add_child(actor)

func _build_hud() -> void:
 var layer := CanvasLayer.new()
 var label := Label.new()
 label.text = "INDIAN BATTLE FIELD  |  LUCKNOW  |  4v4\nWASD MOVE  •  SHIFT SPRINT  •  SPACE JUMP  •  F FIRE"
 label.position = Vector2(24,18)
 label.add_theme_font_size_override("font_size",22)
 label.add_theme_color_override("font_color",Color(1,0.92,0.76))
 layer.add_child(label)
 _add_touch_button(layer,"FIRE",Vector2(-145,-165),"fire")
 _add_touch_button(layer,"JUMP",Vector2(-255,-165),"jump")
 _add_touch_button(layer,"SPRINT",Vector2(-365,-165),"sprint")
 _add_touch_button(layer,"UP",Vector2(100, -185),"move_forward")
 _add_touch_button(layer,"DOWN",Vector2(100, -75),"move_back")
 _add_touch_button(layer,"LEFT",Vector2(45, -130),"move_left")
 _add_touch_button(layer,"RIGHT",Vector2(155, -130),"move_right")
 add_child(layer)

func _add_touch_button(layer: CanvasLayer, caption: String, offset: Vector2, action: String) -> void:
 var button := Button.new()
 button.text = caption
 button.custom_minimum_size = Vector2(92,72)
 button.anchor_left = 1.0
 button.anchor_right = 1.0
 button.anchor_top = 1.0
 button.anchor_bottom = 1.0
 button.offset_left = offset.x
 button.offset_right = offset.x + 92
 button.offset_top = offset.y
 button.offset_bottom = offset.y + 72
 button.modulate = Color(1,1,1,0.78)
 button.button_down.connect(func(): Input.action_press(action))
 button.button_up.connect(func(): Input.action_release(action))
 layer.add_child(button)
