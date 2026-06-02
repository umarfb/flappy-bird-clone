extends Node

@export var pipe_scene : PackedScene

const SCROLL_SPEED : int = 2
const PIPE_DELAY : int = 50
const PIPE_RANGE : int = 200

var game_running : bool
var game_over : bool
var scroll
var score
var screen_size : Vector2i
var ground_height : int
var pipes : Array

func _ready() -> void:
	screen_size = get_window().size
	ground_height = $MarginContainerGround.get_node("Sprite2D").texture.get_height()
	new_game()

func new_game() -> void:
	# Reset variables
	game_running = false
	game_over = false
	score = 0
	$ScoreLabel.text = "SCORE: " + str(score)
	$GameOver.hide()
	get_tree().call_group("Pipes", "queue_free")
	scroll = 0
	pipes.clear()
	# Generate starting pipes
	generate_pipes()
	$Bird.reset()

func _input(event: InputEvent) -> void:
	if game_over == false:
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				if game_running == false:
					start_game()
				else:
					if $Bird.flying:
						$Bird.flap()

func start_game() -> void:
	game_running = true
	$Bird.flying = true
	$Bird.flap()
	
	# Start pipe timer
	$PipeTimer.start()

func _process(delta : float) -> void:
	if game_running:
		scroll += SCROLL_SPEED
		
		# Reset scroll
		if scroll > screen_size.x:
			scroll = 0
		
		# Move ground node
		$Ground.position.x = -scroll
		
		# Move pipes
		for pipe in pipes:
			pipe.position.x -= SCROLL_SPEED
		
		# Check if bird hits ceiling
		check_top()


func _on_pipe_timer_timeout() -> void:
	generate_pipes()

func generate_pipes() -> void:
	var pipe = pipe_scene.instantiate()
	pipe.position.x = screen_size.x + PIPE_DELAY
	pipe.position.y = (screen_size.y - ground_height) / 2 + randi_range(-PIPE_RANGE, PIPE_RANGE)
	pipe.hit.connect(bird_hit)
	pipe.scored.connect(scored)
	add_child(pipe)
	pipes.append(pipe)

func scored() -> void:
	score += 1
	$ScoreLabel.text = "SCORE: " + str(score)
	
func check_top() -> void:
	if $Bird.position.y < 0:
		$Bird.falling = true
		stop_game()

func stop_game() -> void:
	$GameOverSound.play()
	$PipeTimer.stop()
	$GameOver.show()
	$Bird.flying = false
	game_running = false
	game_over = true
	
func bird_hit() -> void:
	$Bird.falling = true
	#$GameOverSound.play()
	stop_game()

func _on_ground_hit() -> void:
	$Bird.falling = false
	#stop_game()

func _on_game_over_restart() -> void:
	new_game()
