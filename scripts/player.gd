extends CharacterBody3D

@export var move_speed := 5.0
@export var jump_velocity := 5.0
@export var attack_range := 2.4
@export var attack_damage := 1

var gravity := 15.0
var move_input := Vector2.ZERO
var attack_cooldown := 0.0
var camera_pivot: Node3D

func _ready() -> void:
    camera_pivot = get_node_or_null("CameraPivot")

func _physics_process(delta: float) -> void:
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    var input_dir := move_input
    if input_dir.length() < 0.05:
        input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var basis_dir := Vector3(input_dir.x, 0, input_dir.y)
    if camera_pivot:
        basis_dir = camera_pivot.global_basis * basis_dir
        basis_dir.y = 0
    basis_dir = basis_dir.normalized()
    velocity.x = basis_dir.x * move_speed
    velocity.z = basis_dir.z * move_speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity
    move_and_slide()
    if basis_dir.length() > 0.1:
        var target_yaw := atan2(-basis_dir.x, -basis_dir.z)
        rotation.y = lerp_angle(rotation.y, target_yaw, 10.0 * delta)

func attack() -> void:
    if attack_cooldown > 0.0:
        return
    attack_cooldown = 0.55
    var best: Node3D = null
    var best_dist := attack_range
    for enemy in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(enemy):
            continue
        var d := global_position.distance_to(enemy.global_position)
        if d < best_dist:
            best_dist = d
            best = enemy
    if best and best.has_method("take_damage"):
        best.take_damage(attack_damage)
