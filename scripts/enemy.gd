extends CharacterBody3D

var health := 2
var speed := 1.65
var gravity := 15.0
var target: Node3D

func _ready() -> void:
    add_to_group("enemies")
    target = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
    if not is_instance_valid(target):
        return
    var to_player := target.global_position - global_position
    to_player.y = 0
    if to_player.length() > 1.7 and to_player.length() < 18.0:
        var dir := to_player.normalized()
        velocity.x = dir.x * speed
        velocity.z = dir.z * speed
        rotation.y = atan2(-dir.x, -dir.z)
    else:
        velocity.x = move_toward(velocity.x, 0, speed)
        velocity.z = move_toward(velocity.z, 0, speed)
    if not is_on_floor():
        velocity.y -= gravity * delta
    move_and_slide()

func take_damage(amount: int) -> void:
    health -= amount
    if health <= 0:
        get_tree().call_group("game", "enemy_defeated")
        queue_free()
