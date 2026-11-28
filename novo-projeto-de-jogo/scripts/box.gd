class_name Box
extends StaticBody3D

enum Weight { LIGHT, HEAVY }

@export var code := "A123":
	set(v):
		code = v
		if is_node_ready():
			_refresh()
@export var weight := Weight.LIGHT:
	set(v):
		weight = v
		if is_node_ready():
			_refresh()

@onready var mesh: MeshInstance3D = $Mesh
@onready var label: Label3D = $Label


func _ready() -> void:
	add_to_group("box")
	_refresh()


# Multiplicador de velocidade do player ao carregar.
func carry_speed_factor() -> float:
	return 0.6 if weight == Weight.HEAVY else 1.0


# Liga/desliga a colisao (desligada enquanto o player segura a caixa).
func set_collision_enabled(enabled: bool) -> void:
	$CollisionShape3D.disabled = not enabled


func _refresh() -> void:
	label.text = code
	var mat := StandardMaterial3D.new()
	if weight == Weight.HEAVY:
		mat.albedo_color = Color(0.55, 0.36, 0.2)
		mesh.scale = Vector3(1.3, 1.3, 1.3)
	else:
		mat.albedo_color = Color(0.82, 0.62, 0.38)
		mesh.scale = Vector3.ONE
	mesh.material_override = mat
	$CollisionShape3D.scale = mesh.scale
	label.position.y = 0.2 + 0.2 * mesh.scale.y + 0.01
