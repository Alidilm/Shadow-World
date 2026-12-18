extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")

var player: CharacterBody3D
var crystals := 0
var enemies_left := 0
var status_label: Label
var joystick_vector := Vector2.ZERO

func _ready() -> void:
    add_to_group("game")
    _setup_input()
    _make_world()
    _make_player()
    _make_collectibles()
    _make_enemies()
    _make_ui()

func _setup_input() -> void:
    _add_key("move_left", KEY_A)
    _add_key("move_right", KEY_D)
    _add_key("move_forward", KEY_W)
    _add_key("move_back", KEY_S)
    _add_key("jump", KEY_SPACE)
    _add_key("attack", KEY_J)

func _add_key(action: String, keycode: Key) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var ev := InputEventKey.new()
    ev.physical_keycode = keycode
    InputMap.action_add_event(action, ev)

func _material(color: Color, roughness := 1.0) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    return m

func _box(parent: Node3D, name: String, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    mi.name = name
    var mesh := BoxMesh.new()
    mesh.size = size
    mi.mesh = mesh
    mi.position = pos
    mi.material_override = _material(color)
    parent.add_child(mi)
    return mi

func _make_world() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.10, 0.20, 0.30)
    sky_mat.sky_horizon_color = Color(0.55, 0.62, 0.58)
    sky.sky_material = sky_mat
    e.sky = sky
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.65, 0.72, 0.75)
    e.ambient_light_energy = 0.65
    env.environment = e
    add_child(env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -30, 0)
    sun.light_energy = 1.15
    add_child(sun)

    var ground := StaticBody3D.new()
    ground.name = "Ground"
    add_child(ground)
    var ground_mesh := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(90, 90)
    ground_mesh.mesh = plane
    ground_mesh.material_override = _material(Color(0.20, 0.32, 0.20))
    ground.add_child(ground_mesh)
    var col := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(90, 0.5, 90)
    col.shape = shape
    col.position.y = -0.25
    ground.add_child(col)

    # Ancient stone path
    for i in range(12):
        var stone := _box(self, "PathStone", Vector3(2.4, 0.12, 1.4),
            Vector3(0, 0.02, 5 + i * 2.2), Color(0.38, 0.39, 0.34))
        stone.rotation.y = randf_range(-0.12, 0.12)

    # Trees around the playable clearing
    for i in range(42):
        var angle := randf() * TAU
        var radius := randf_range(12, 38)
        var x := cos(angle) * radius
        var z := sin(angle) * radius
        _make_tree(Vector3(x, 0, z))

    # Ruined pillars
    for p in [Vector3(-8,0,9), Vector3(-5,0,12), Vector3(7,0,22), Vector3(10,0,25)]:
        _box(self, "AncientPillar", Vector3(1.0, 3.8, 1.0), p + Vector3(0,1.9,0), Color(0.42,0.43,0.40))

func _make_tree(pos: Vector3) -> void:
    var trunk := MeshInstance3D.new()
    var cyl := CylinderMesh.new()
    cyl.top_radius = 0.22
    cyl.bottom_radius = 0.34
    cyl.height = 2.4
    trunk.mesh = cyl
    trunk.position = pos + Vector3(0,1.2,0)
    trunk.material_override = _material(Color(0.25,0.15,0.09))
    add_child(trunk)
    var crown := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.25
    sphere.height = 2.2
    crown.mesh = sphere
    crown.position = pos + Vector3(0,2.9,0)
    crown.material_override = _material(Color(0.10,0.25,0.13))
    add_child(crown)

func _make_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Hero"
    player.set_script(PlayerScript)
    player.position = Vector3(0, 1.1, 0)
    player.add_to_group("player")
    add_child(player)

    var col := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    col.shape = capsule
    player.add_child(col)

    var body := MeshInstance3D.new()
    var cm := CapsuleMesh.new()
    cm.radius = 0.42
    cm.height = 1.8
    body.mesh = cm
    body.material_override = _material(Color(0.16,0.22,0.38))
    player.add_child(body)

    var head := MeshInstance3D.new()
    var sm := SphereMesh.new()
    sm.radius = 0.25
    sm.height = 0.5
    head.mesh = sm
    head.position.y = 1.0
    head.material_override = _material(Color(0.78,0.62,0.48))
    player.add_child(head)

    var pivot := Node3D.new()
    pivot.name = "CameraPivot"
    pivot.position.y = 1.0
    player.add_child(pivot)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 3.0, 7.5)
    camera.rotation_degrees.x = -16
    pivot.add_child(camera)
    camera.current = true

func _make_collectibles() -> void:
    for i in range(8):
        var crystal := Area3D.new()
        crystal.name = "Crystal"
        crystal.position = Vector3(randf_range(-10,10), 0.85, randf_range(8,28))
        crystal.add_to_group("crystals")
        add_child(crystal)
        var mesh := MeshInstance3D.new()
        var prism := PrismMesh.new()
        prism.size = Vector3(0.65, 1.0, 0.65)
        mesh.mesh = prism
        mesh.material_override = _material(Color(0.15,0.85,1.0), 0.25)
        crystal.add_child(mesh)
        var cs := CollisionShape3D.new()
        var sphere := SphereShape3D.new()
        sphere.radius = 1.0
        cs.shape = sphere
        crystal.add_child(cs)
        crystal.body_entered.connect(_on_crystal_body_entered.bind(crystal))

func _on_crystal_body_entered(body: Node3D, crystal: Area3D) -> void:
    if body == player:
        crystals += 1
        crystal.queue_free()
        _update_status()

func _make_enemies() -> void:
    for p in [Vector3(-6,1,16), Vector3(6,1,19), Vector3(2,1,30)]:
        var enemy := CharacterBody3D.new()
        enemy.name = "ShadowCreature"
        enemy.set_script(EnemyScript)
        enemy.position = p
        add_child(enemy)
        var col := CollisionShape3D.new()
        var capsule := CapsuleShape3D.new()
        capsule.radius = 0.48
        capsule.height = 1.6
        col.shape = capsule
        enemy.add_child(col)
        var mesh := MeshInstance3D.new()
        var sm := SphereMesh.new()
        sm.radius = 0.58
        sm.height = 1.5
        mesh.mesh = sm
        mesh.material_override = _material(Color(0.16,0.06,0.20))
        enemy.add_child(mesh)
    enemies_left = 3

func enemy_defeated() -> void:
    enemies_left = maxi(0, enemies_left - 1)
    _update_status()

func _make_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(16, 14)
    panel.custom_minimum_size = Vector2(270, 70)
    layer.add_child(panel)
    var v := VBoxContainer.new()
    panel.add_child(v)
    var title := Label.new()
    title.text = "SHADOW WORLD  |  جهان سایه‌ها"
    title.add_theme_font_size_override("font_size", 17)
    v.add_child(title)
    status_label = Label.new()
    v.add_child(status_label)
    _update_status()

    var hint := Label.new()
    hint.text = "حرکت: WASD / دکمه‌های لمسی   |   حمله: J / حمله"
    hint.position = Vector2(16, 92)
    layer.add_child(hint)

    _make_touch_button(layer, "↑", Vector2(100, -145), "forward")
    _make_touch_button(layer, "↓", Vector2(100, -65), "back")
    _make_touch_button(layer, "←", Vector2(20, -105), "left")
    _make_touch_button(layer, "→", Vector2(180, -105), "right")
    _make_touch_button(layer, "حمله", Vector2(-150, -100), "attack")

func _make_touch_button(layer: CanvasLayer, caption: String, offset: Vector2, action: String) -> void:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size = Vector2(68, 62) if action != "attack" else Vector2(100, 70)
    b.anchor_left = 1.0 if action != "attack" else 0.0
    b.anchor_right = 1.0 if action != "attack" else 0.0
    b.anchor_top = 1.0
    b.anchor_bottom = 1.0
    b.position = offset
    b.add_theme_font_size_override("font_size", 20)
    layer.add_child(b)
    if action == "attack":
        b.pressed.connect(player.attack)
    else:
        b.button_down.connect(_touch_move.bind(action, true))
        b.button_up.connect(_touch_move.bind(action, false))

func _touch_move(action: String, pressed: bool) -> void:
    var v := Vector2.ZERO
    if player:
        v = player.move_input
    match action:
        "forward": v.y = -1.0 if pressed else 0.0
        "back": v.y = 1.0 if pressed else 0.0
        "left": v.x = -1.0 if pressed else 0.0
        "right": v.x = 1.0 if pressed else 0.0
    player.move_input = v

func _update_status() -> void:
    if status_label:
        status_label.text = "کریستال‌ها: %d / 8     موجودات سایه: %d" % [crystals, enemies_left]
