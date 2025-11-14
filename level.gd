extends Node2D

const ROCK_SCENE: String = "res://rock.tscn"
@onready var rocks: Node = $Rocks
@onready var player: CharacterBody2D = $Player

func _ready() -> void:
	player.rock_thrown.connect(create_thrown_rock)

func _physics_process(_delta:float) -> void:
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()
	if Input.is_action_just_pressed("spawn_rock"):
		create_random_rock(get_global_mouse_position())

func create_random_rock(pos:Vector2) -> void:
	randomize()
	var type: int = randi_range(0,2)
	create_rock(type, pos)

func create_rock(type:int, pos:Vector2) -> void:
	var rock: CharacterBody2D = load(ROCK_SCENE).instantiate()
	rock.set_position(pos) #sets position of new rock
	rocks.add_child(rock) #adds new rock to the level
	rock.setup(type) #sets up collision and visuals of the rock

func create_thrown_rock(type:int, dir:int) -> void:
	var pos: Vector2 = Vector2(player.position.x + dir*128, player.position.y-32)
	create_rock(type, pos)
