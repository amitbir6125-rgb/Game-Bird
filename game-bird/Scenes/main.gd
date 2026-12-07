extends Node2D

const PIPE_SCENE = preload("res://Scenes/pipe.tscn")
const SAVE_PATH = "user://best.save"

const LEVELS = 11
const PIPES_PER_LEVEL = 5
const PIPE_SPACING = 340.0
const SCREEN_W = 864.0
const SCREEN_H = 936.0

@onready var bird = $Bird
@onready var pipes = $Pipes
@onready var score_label = $HUD/ScoreLabel
@onready var level_label = $HUD/LevelLabel
@onready var message = $HUD/Message
@onready var best_label = $HUD/BestLabel

var state : String = "ready"
var level : int = 1
var score : int = 0
var best : int = 0
var pipes_spawned : int = 0
var last_pipe : Node2D = null
var can_restart : bool = false

func _ready() -> void:
	randomize()
	load_best()
	bird.died.connect(_on_bird_died)
	score_label.text = "0"
	best_label.text = "Best: %d" % best
	update_level_label()
	message.text = "GAME BIRD\n\nSpace or click to flap\n\nBest: %d" % best

func _process(delta: float) -> void:
	if state == "ready":
		if bird.flying:
			state = "playing"
			message.text = ""
		return

	if state == "dead" or state == "won":
		if can_restart and Input.is_action_just_pressed("Jump"):
			get_tree().reload_current_scene()
		return

	var speed = speed_for_level(level)
	for p in pipes.get_children():
		p.position.x -= speed * delta
		if not p.passed and p.position.x < bird.position.x:
			p.passed = true
			add_point()
		if p.position.x < -100:
			p.queue_free()

	if pipes_spawned < LEVELS * PIPES_PER_LEVEL:
		if not is_instance_valid(last_pipe) or last_pipe.position.x < SCREEN_W + 60 - PIPE_SPACING:
			spawn_pipe()

func speed_for_level(n: int) -> float:
	return 200.0 + (n - 1) * 35.0

func gap_for_level(n: int) -> float:
	return 290.0 - (n - 1) * 6.0

func spawn_pipe() -> void:
	var pipe_level = pipes_spawned / PIPES_PER_LEVEL + 1
	var gap = gap_for_level(pipe_level)
	var p = PIPE_SCENE.instantiate()
	p.setup(gap)
	p.position = Vector2(SCREEN_W + 60, randf_range(gap / 2 + 90, SCREEN_H - gap / 2 - 90))
	p.hit.connect(bird.die)
	pipes.add_child(p)
	last_pipe = p
	pipes_spawned += 1

func add_point() -> void:
	if state != "playing":
		return
	score += 1
	score_label.text = str(score)
	if score > best:
		best_label.text = "Best: %d" % score
	if score % PIPES_PER_LEVEL == 0:
		if level == LEVELS:
			win()
		else:
			level += 1
			update_level_label()
			flash("Level %d!" % level)

func update_level_label() -> void:
	level_label.text = "Level %d / %d" % [level, LEVELS]

func flash(text: String) -> void:
	message.text = text
	await get_tree().create_timer(1.2).timeout
	if state == "playing" and message.text == text:
		message.text = ""

func win() -> void:
	state = "won"
	bird.flying = false
	save_best()
	message.text = "YOU WIN!\n\nAll %d levels done\nScore: %d   Best: %d\n\nSpace to play again" % [LEVELS, score, best]
	allow_restart()

func _on_bird_died() -> void:
	if state != "playing":
		return
	state = "dead"
	save_best()
	message.text = "GAME OVER\n\nScore: %d   Level: %d\nBest: %d\n\nSpace to try again" % [score, level, best]
	allow_restart()

func allow_restart() -> void:
	await get_tree().create_timer(0.6).timeout
	can_restart = true

func load_best() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
		best = f.get_32()

func save_best() -> void:
	if score > best:
		best = score
		var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		f.store_32(best)
