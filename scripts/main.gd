extends Node3D

# Lucknow old-city 4v4 arena visual pass.
# Procedural greybox architecture: replace with authored PBR assets for final quality.

const ARENA := 120.0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
 rng.seed = 260126
 _make_world()
 _make_street()
 _make_landmarks()
 _make_market_rows()
 _make_cover_and_spawns()
 _make_player()
 _make_hud()

func _make_world() -> void:
 var env_node := WorldEnvironment.new()
 var env := Environment.new()
 env.background_mode = Environment.BG_SKY
 env.sky = Sky.new()
 var sky_mat := ProceduralSkyMaterial.new()
 sky_mat.sky_top_color = Color(0.20,0.34,0.48)
 sky_mat.sky_horizon_color = Color(0.92,0.67,0.43)
 sky_mat.ground_bottom_color = Color(0.18,0.16,0.13)
 sky_mat.ground_horizon_color = Color(0.68,0.52,0.38)
 env.sky.sky_material = sky_mat
 env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color = Color(0.76,0.66,0.53)
 env.ambient_light_energy = 0.72
 env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
 env.fog_enabled = true
 env.fog_light_color = Color(0.78,0.62,0.45)
 env.fog_density = 0.0018
 env_node.environment = env
 add_child(env_node)
 var sun := DirectionalLight3D.new()
 sun.rotation_degrees = Vector3(-24,-38,0)
 sun.light_color = Color(1.0,0.78,0.56)
 sun.light_energy = 1.45
 sun.shadow_enabled = true
 add_child(sun)

func _material(c: Color, rough := 0.88) -> StandardMaterial3D:
 var m := StandardMaterial3D.new()
 m.albedo_color = c
 m.roughness = rough
 return m

func _box(n: String, p: Vector3, s: Vector3, c: Color, solid := true) -> Node3D:
 var root: Node3D
 if solid:
  root = StaticBody3D.new()
 else:
  root = Node3D.new()
 root.name = n
 root.position = p
 var mesh := MeshInstance3D.new()
 var bm := BoxMesh.new()
 bm.size = s
 mesh.mesh = bm
 mesh.material_override = _material(c)
 root.add_child(mesh)
 if solid:
  var col := CollisionShape3D.new()
  var shape := BoxShape3D.new()
  shape.size = s
  col.shape = shape
  root.add_child(col)
 add_child(root)
 return root

func _cylinder(n: String, p: Vector3, radius: float, height: float, c: Color, sides := 16) -> MeshInstance3D:
 var mesh := MeshInstance3D.new()
 mesh.name = n
 var cm := CylinderMesh.new()
 cm.top_radius = radius
 cm.bottom_radius = radius
 cm.height = height
 cm.radial_segments = sides
 mesh.mesh = cm
 mesh.position = p
 mesh.material_override = _material(c)
 add_child(mesh)
 return mesh

func _sphere(n: String, p: Vector3, scale: Vector3, c: Color) -> void:
 var mesh := MeshInstance3D.new()
 mesh.name = n
 var sm := SphereMesh.new()
 mesh.mesh = sm
 mesh.scale = scale
 mesh.position = p
 mesh.material_override = _material(c)
 add_child(mesh)

func _make_street() -> void:
 _box("Stone avenue",Vector3(0,-0.55,0),Vector3(ARENA,1,ARENA),Color(0.43,0.40,0.34))
 # Broad central avenue with subtle paving slabs.
 for z in range(-52,53,8):
  for x in range(-12,13,8):
   _box("Paving slab",Vector3(x,-0.015,z),Vector3(7.7,0.035,7.7),Color(0.53,0.49,0.42),false)
 # Perimeter walls keep the combat space contained.
 _box("North boundary",Vector3(0,4,-59),Vector3(120,8,2),Color(0.58,0.47,0.36))
 _box("South boundary",Vector3(0,4,59),Vector3(120,8,2),Color(0.58,0.47,0.36))

func _make_facade(center: Vector3, width: float, height: float, depth: float, color: Color) -> void:
 _box("Historic facade",center+Vector3(0,height/2,0),Vector3(width,height,depth),color)
 _box("Carved cornice",center+Vector3(0,height-0.45,0),Vector3(width+0.8,0.7,depth+0.5),Color(0.88,0.77,0.61))
 var count := int(width/4.0)
 for i in range(count):
  var x := center.x-width/2.0+2.0+i*4.0
  _box("Recessed arch window",Vector3(x,center.y+height*0.55,center.z-depth/2.0-0.035),Vector3(1.35,2.8,0.12),Color(0.20,0.16,0.13),false)
  _box("Window sill",Vector3(x,center.y+height*0.55-1.45,center.z-depth/2.0-0.14),Vector3(1.8,0.22,0.3),Color(0.88,0.76,0.59),false)
  _cylinder("Facade column",Vector3(x-1.15,center.y+height*0.48,center.z-depth/2.0-0.18),0.16,3.6,Color(0.89,0.78,0.63),10)
  _cylinder("Facade column",Vector3(x+1.15,center.y+height*0.48,center.z-depth/2.0-0.18),0.16,3.6,Color(0.89,0.78,0.63),10)

func _make_minaret(x: float, z: float, h: float) -> void:
 var base := Vector3(x,0,z)
 _cylinder("Minaret lower shaft",base+Vector3(0,h*0.30,0),0.72,h*0.60,Color(0.69,0.54,0.40))
 _cylinder("Minaret balcony",base+Vector3(0,h*0.62,0),1.05,0.32,Color(0.86,0.75,0.59))
 _cylinder("Minaret upper shaft",base+Vector3(0,h*0.79,0),0.43,h*0.34,Color(0.73,0.59,0.44))
 _cylinder("Minaret crown",base+Vector3(0,h*0.98,0),0.7,0.22,Color(0.88,0.77,0.62))
 _sphere("Minaret finial",base+Vector3(0,h+0.65,0),Vector3(0.18,0.7,0.18),Color(0.28,0.25,0.21))

func _make_dome(x: float, z: float, size: float) -> void:
 _cylinder("Dome drum",Vector3(x,5*size,z),size*0.95,size*1.1,Color(0.72,0.60,0.46))
 _sphere("Ribbed dome silhouette",Vector3(x,6.1*size,z),Vector3(size, size*0.8, size),Color(0.23,0.22,0.20))
 _cylinder("Dome neck",Vector3(x,7.0*size,z),size*0.18,size*0.45,Color(0.84,0.73,0.58),12)

func _make_landmarks() -> void:
 # Landmark massing inspired by Lucknow's historic skyline.
 _make_facade(Vector3(-25,0,-39),34,12,5,Color(0.73,0.61,0.47))
 _make_dome(-25,-39,4.2)
 _make_minaret(-39,-39,22)
 _make_minaret(-11,-39,25)
 _make_minaret(-32,-39,18)
 _make_minaret(-18,-39,18)
 _make_facade(Vector3(31,0,-18),48,10,5,Color(0.67,0.53,0.40))
 _make_dome(31,-18,3.8)
 # Long arcade facing the central road.
 for x in range(10,54,6):
  _box("Arcade pier",Vector3(x,3,-14),Vector3(0.8,6,1.0),Color(0.87,0.75,0.59))
  _box("Arcade shadow bay",Vector3(x+3,3,-14),Vector3(4.8,4.8,0.25),Color(0.22,0.17,0.13),false)
 _make_facade(Vector3(28,0,39),42,9,5,Color(0.75,0.59,0.43))
 _make_dome(28,39,3.2)

func _make_market_rows() -> void:
 for side in [-1.0,1.0]:
  for i in range(7):
   var z := -34.0+i*10.0
   var x := side*24.0
   var wall_color := [Color(0.70,0.51,0.37),Color(0.76,0.63,0.48),Color(0.61,0.48,0.38)][i%3]
   _box("Old city shop",Vector3(x,3,z),Vector3(13,6,8),wall_color)
   _box("Shop dark doorway",Vector3(x,1.8,z-4.06),Vector3(2.6,3.6,0.15),Color(0.18,0.14,0.11),false)
   var awning_color := [Color(0.58,0.24,0.17),Color(0.23,0.32,0.29),Color(0.77,0.61,0.39)][i%3]
   _box("Market awning",Vector3(x,5.1,z-5.0),Vector3(12,0.35,3.2),awning_color,false)
   for j in range(4):
    _box("Stall crate",Vector3(x-4+j*2.5,0.55,z-6.2),Vector3(1.3,1.1,1.0),Color(0.38,0.25,0.15),false)
 # Trees and planted shade along the avenue edges.
 for p in [Vector3(-43,0,-20),Vector3(-43,0,8),Vector3(-43,0,35),Vector3(43,0,-30),Vector3(43,0,5),Vector3(43,0,31)]:
  _cylinder("Tree trunk",p+Vector3(0,2,0),0.55,4,Color(0.28,0.19,0.12),10)
  _sphere("Tree canopy",p+Vector3(0,5.2,0),Vector3(3.8,3.4,3.8),Color(0.17,0.28,0.15))

func _make_cover_and_spawns() -> void:
 for p in [Vector3(-14,1,-8),Vector3(-5,1,10),Vector3(14,1,-4),Vector3(7,1,22),Vector3(-20,1,28),Vector3(19,1,34)]:
  _box("Stone street cover",p,Vector3(5,2,2.2),Color(0.58,0.47,0.36))
 for i in range(4):
  _box("Blue team spawn cover",Vector3(-49+i*3,1,-49),Vector3(2,2,2),Color(0.15,0.34,0.72))
  _box("Red team spawn cover",Vector3(49-i*3,1,49),Vector3(2,2,2),Color(0.72,0.18,0.13))

func _make_player() -> void:
 var player := CharacterBody3D.new()
 player.name = "PrototypePlayer"
 player.position = Vector3(-45,1,-48)
 var visual := MeshInstance3D.new()
 visual.mesh = CapsuleMesh.new()
 visual.position.y = 0.9
 visual.material_override = _material(Color(0.12,0.35,0.78))
 player.add_child(visual)
 var collision := CollisionShape3D.new()
 collision.shape = CapsuleShape3D.new()
 collision.position.y = 0.9
 player.add_child(collision)
 var camera := Camera3D.new()
 camera.position = Vector3(0,5,8)
 camera.rotation_degrees = Vector3(-22,0,0)
 camera.current = true
 player.add_child(camera)
 player.set_script(load("res://scripts/player.gd"))
 add_child(player)

func _make_hud() -> void:
 var layer := CanvasLayer.new()
 var label := Label.new()
 label.text = "INDIAN BATTLE FIELD  |  LUCKNOW OLD CITY  |  4v4 ARENA"
 label.position = Vector2(24,18)
 label.add_theme_font_size_override("font_size",22)
 label.add_theme_color_override("font_color",Color(1.0,0.88,0.68))
 layer.add_child(label)
 add_child(layer)
