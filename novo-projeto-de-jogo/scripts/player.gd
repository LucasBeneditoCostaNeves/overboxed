extends CharacterBody3D

@export var speed := 2.5
@export var turn_speed := 14.0

@onready var model: Node3D = $model
@onready var anim: AnimationPlayer = $model/AnimationPlayer


func _ready() -> void:
	# As animacoes do .glb vem sem loop; ligamos nas que repetem.
	for n in ["idle", "walk", "sprint"]:
		if anim.has_animation(n):
			anim.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	anim.play("idle")


func _physics_process(delta: float) -> void:
	var input := Vector2(
		_axis(KEY_D, KEY_RIGHT) - _axis(KEY_A, KEY_LEFT),
		_axis(KEY_S, KEY_DOWN) - _axis(KEY_W, KEY_UP)
	)
	# Camera fixa olhando para -Z: "cima" na tela = -Z.
	var dir := Vector3(input.x, 0.0, input.y).limit_length(1.0)

	velocity = dir * speed
	move_and_slide()

	if dir.length() > 0.01:
		var target := atan2(dir.x, dir.z) # modelo Kenney olha para +Z
		model.rotation.y = lerp_angle(model.rotation.y, target, turn_speed * delta)
		_play("walk")
	else:
		_play("idle")


func _axis(k1: Key, k2: Key) -> float:
	return 1.0 if Input.is_physical_key_pressed(k1) or Input.is_physical_key_pressed(k2) else 0.0


func _play(anim_name: String) -> void:
	if anim.current_animation != anim_name:
		anim.play(anim_name, 0.15)
