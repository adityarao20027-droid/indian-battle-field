extends Node3D

func _ready() -> void:
 var ground_body := StaticBody3D.new()
 var ground := MeshInstance3D.new()
 var plane := PlaneMesh.new()
 plane.size = Vector2(90,90)
 ground.mesh = plane
 ground.material_override = _material(Color(0.42,0.43,0.35))
 ground_body.add_child(ground)
 var floor_collision := CollisionShape3D.new()
 var floor_shape := BoxShape3D.new()
 floor_shape.size = Vector3(90,1,90)
 floor_collision.shape = floor_shape
 floor_collision.position.y = -0.5
 ground_body.add_child(floor_collision)
 ground_body.position.y = -0.5
 add_child(ground_body)
 var sun := DirectionalLight3D.new()
 sun.rotation_degrees = Vector3(-48,-32,0)
 sun.light_energy = 1.1
 add_child(sun)
 _box("Imambara-inspired facade", Vector3(0,5,-32), Vector3(26,10,3), Color(0.82,0.72,0.56))
 _box("Rumi Darwaza-inspired gateway", Vector3(30,4,0), Vector3(4,8,18), Color(0.84,0.73,0.57))
 _box("Chowk market block", Vector3(-28,3,27), Vector3(24,6,4), Color(0.73,0.49,0.34))
 for p in [Vector3(-18,1,-12),Vector3(-5,1,12),Vector3(15,1,-15),Vector3(22,1,12)]:
  _box("Street cover",p,Vector3(8,2,3),Color(0.72,0.62,0.48))
 for i in range(4):
  _box("Blue team spawn",Vector3(-34+i*3,1,-32),Vector3(2,2,2),Color(0.18,0.38,0.72))
  _box("Red team spawn",Vector3(34-i*3,1,32),Vector3(2,2,2),Color(0.72,0.2,0.16))
 var player := CharacterBody3D.new()
 player.name = "PrototypePlayer"
 player.position = Vector3(-32,1,-32)
 var body := MeshInstance3D.new()
 body.mesh = CapsuleMesh.new()
 body.position.y = 0.9
 body.material_override = _material(Color(0.12,0.35,0.78))
 player.add_child(body)
 var col := CollisionShape3D.new()
 col.shape = CapsuleShape3D.new()
 col.position.y = 0.9
 player.add_child(col)
 var cam := Camera3D.new()
 cam.position = Vector3(0,5,8)
 cam.rotation_degrees = Vector3(-22,0,0)
 cam.current = true
 player.add_child(cam)
 player.set_script(load("res://scripts/player.gd"))
 add_child(player)
 var hud := CanvasLayer.new()
 var label := Label.new()
 label.text = "INDIAN BATTLE FIELD | 4v4 ARENA PROTOTYPE | LUCKNOW"
 label.position = Vector2(24,18)
 label.add_theme_font_size_override("font_size",24)
 hud.add_child(label)
 add_child(hud)

func _material(c: Color) -> StandardMaterial3D:
 var m := StandardMaterial3D.new()
 m.albedo_color = c
 m.roughness = 0.9
 return m

func _box(n: String, p: Vector3, s: Vector3, c: Color) -> void:
 var body := StaticBody3D.new()
 body.name = n
 body.position = p
 var mesh := MeshInstance3D.new()
 var bm := BoxMesh.new()
 bm.size = s
 mesh.mesh = bm
 mesh.material_override = _material(c)
 body.add_child(mesh)
 var col := CollisionShape3D.new()
 var shape := BoxShape3D.new()
 shape.size = s
 col.shape = shape
 body.add_child(col)
 add_child(body)
