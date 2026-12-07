extends Node2D

signal hit

var passed : bool = false

func _ready() -> void:
	$Top.body_entered.connect(_on_body_entered)
	$Bottom.body_entered.connect(_on_body_entered)

func setup(gap: float) -> void:
	$Top.position.y = -gap / 2
	$Bottom.position.y = gap / 2

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		hit.emit()
