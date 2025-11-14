extends CharacterBody2D

#region Physics
const SPEED: float = 500.0
const JUMPFORCE: float = -1500.0
const GRAVITY: float = 3000.0

func _physics_process(delta:float) -> void:
	if Input.is_action_just_pressed("grab"):
		grab()
	elif Input.is_action_just_pressed("throw"):
		throw()
	set_move_velocity(delta)
	set_facing(velocity.x)
	move_and_slide()

func set_move_velocity(delta) -> void:
	if Input.is_action_pressed("right"):
		velocity.x = SPEED
	elif Input.is_action_pressed("left"):
		velocity.x = -SPEED
	else:
		velocity.x = 0
	if Input.is_action_just_pressed("jump"):
		jump()
	if Input.is_action_just_released("jump"):
		stop_jumping()
	apply_gravity(delta)
	
func jump() -> void:
	if is_on_floor():
		velocity.y += JUMPFORCE

func stop_jumping() -> void:
	if velocity.y < 0:
		velocity.y = 0

func apply_gravity(delta:float) -> void:
	velocity.y += GRAVITY*delta
	velocity.y = clamp(velocity.y, -1100.0, 1100)

var facing: int = 1

func set_facing(vel:float) -> void:
	if vel < 0:
		facing = -1
	elif vel > 0:
		facing = 1

func get_facing() -> int:
	return facing
#endregion

#region Grabbing Rocks
@onready var grab_hb: Area2D = $GrabHB
@onready var grab_coll: CollisionShape2D = $GrabHB/CollisionShape2D
@onready var grab_timer: Timer = $GrabDuration
@onready var rock_icon: Sprite2D = $RockIcon
var grabbing: bool = false

func grab() -> void:
	if has_rock():
		return
	adjust_hb_position()
	grabbing = true
	grab_hb.set_deferred("monitoring", true)
	if grab_timer.is_stopped():
		grab_timer.start()

func finish_grab() -> void:
	grab_hb.set_deferred("monitoring", false)
	grabbing = false
	if not has_rock():
		return
	set_icon_colour(get_rock_data())
	rock_icon.show()

func adjust_hb_position() -> void:
	grab_coll.set_position(Vector2(64*get_facing(), 0))

var rock_data: int = -1

func _on_grab_hb_body_entered(rock:Rock) -> void:
	if not grabbing:
		return
	rock_data = rock.get_data()
	finish_grab()
	rock.queue_free()

func _on_timer_timeout() -> void:
	if grabbing:
		finish_grab()

func get_rock_data() -> int:
	return rock_data

func has_rock() -> bool:
	if get_rock_data() >= 0:
		return true
	return false

func set_icon_colour(type:int) -> void:
	var colour: Color
	match type:
		0:
			colour = Color(1,0,0,1)
		1:
			colour = Color(0,1,0,1)
		2:
			colour = Color(0,0,1,1)
	rock_icon.set("self_modulate", colour)
#endregion

#region Throwing Rocks
signal rock_thrown(type:int, pos:Vector2)

func throw() -> void:
	var type: int = get_rock_data()
	if type < 0:
		return
	rock_thrown.emit(type, get_facing())
	rock_data = -1
	rock_icon.hide()
#endregion





