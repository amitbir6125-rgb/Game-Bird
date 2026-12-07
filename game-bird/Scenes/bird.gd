extends CharacterBody2D

signal died

var gravity : float = 1400
var jumpForce : float = 480
var alive : bool = true
var flying : bool = false
var start_y : float
var time : float = 0

func _ready() -> void:
	start_y = position.y

func _physics_process(delta: float) -> void:
	time += delta
	if not flying:
		position.y = start_y + sin(time * 4) * 10
		if alive and Input.is_action_just_pressed("Jump"):
			start()
		return

	velocity.y += gravity * delta

	if alive and Input.is_action_just_pressed("Jump"):
		velocity.y = -jumpForce

	rotation = clamp(velocity.y / 900.0, -0.4, 1.3)
	move_and_slide()

	if position.y < 0:
		position.y = 0
		velocity.y = 0
	if alive and position.y > 936:
		die()

func start() -> void:
	flying = true
	velocity.y = -jumpForce

func die() -> void:
	if not alive:
		return
	alive = false
	died.emit()
