extends CharacterBody3D

@export var speed := 2.5
@export var turn_speed := 14.0
@export var pickup_range := 0.9

@onready var model: Node3D = $model
@onready var anim: AnimationPlayer = $model/AnimationPlayer

var held_box: Box = null
var _hold_point: Node3D
var _e_was_down := false


func _ready() -> void:
	# As animacoes do .glb vem sem loop; ligamos nas que repetem.
	for n in ["idle", "walk", "sprint", "holding-both"]:
		if anim.has_animation(n):
			anim.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	# Ponto onde a caixa fica enquanto carregada (gira junto com o modelo).
	_hold_point = Node3D.new()
	_hold_point.name = "HoldPoint"
	_hold_point.position = Vector3(0.0, 0.45, 0.35)
	model.add_child(_hold_point)
	anim.play("idle")


func _physics_process(delta: float) -> void:
	_handle_interact()

	var input := Vector2(
		_axis(KEY_D, KEY_RIGHT) - _axis(KEY_A, KEY_LEFT),
		_axis(KEY_S, KEY_DOWN) - _axis(KEY_W, KEY_UP)
	)
	# Camera fixa olhando para -Z: "cima" na tela = -Z.
	var dir := Vector3(input.x, 0.0, input.y).limit_length(1.0)

	var factor := held_box.carry_speed_factor() if held_box else 1.0
	velocity = dir * speed * factor
	move_and_slide()

	var moving := dir.length() > 0.01
	if moving:
		var target := atan2(dir.x, dir.z) # modelo Kenney olha para +Z
		model.rotation.y = lerp_angle(model.rotation.y, target, turn_speed * delta)

	if held_box and anim.has_animation("holding-both"):
		_play("holding-both")
		anim.speed_scale = 1.0 if moving else 0.0 # parado: congela a pose
	else:
		anim.speed_scale = 1.0
		_play("walk" if moving else "idle")


# Tecla E: pega a caixa mais proxima ou solta a que esta na mao.
func _handle_interact() -> void:
	var down := Input.is_physical_key_pressed(KEY_E)
	if down and not _e_was_down:
		if held_box:
			_drop()
		else:
			_pick_up()
	_e_was_down = down


func _pick_up() -> void:
	var best: Box = null
	var best_dist := pickup_range
	for node in get_tree().get_nodes_in_group("box"):
		var d := global_position.distance_to(node.global_position)
		if d < best_dist:
			best_dist = d
			best = node
	if best == null:
		return
	held_box = best
	held_box.set_collision_enabled(false)
	held_box.reparent(_hold_point, false)
	held_box.transform = Transform3D.IDENTITY
	held_box.position.y = -0.2 # centraliza a caixa no ponto de seguranca


func _drop() -> void:
	var facing := model.global_transform.basis.z.normalized()
	var spot := global_position + facing * 0.6
	spot.y = 0.0
	held_box.reparent(get_parent(), true)
	held_box.global_position = spot
	held_box.global_rotation = Vector3.ZERO
	held_box.set_collision_enabled(true)
	held_box = null


func _axis(k1: Key, k2: Key) -> float:
	return 1.0 if Input.is_physical_key_pressed(k1) or Input.is_physical_key_pressed(k2) else 0.0


func _play(anim_name: String) -> void:
	if anim.current_animation != anim_name:
		anim.play(anim_name, 0.15)
