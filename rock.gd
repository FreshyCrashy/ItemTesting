class_name Rock extends CharacterBody2D

#region Setup
func setup(type:int) -> void:
	set_hitbox_size(type)
	set_sprite_size(type)
	set_sprite_colour(type)

@onready var coll: CollisionShape2D = $CollisionShape2D
func set_hitbox_size(type:int) -> void:
	coll.shape.set("radius", max(16, 2*type*16))
	coll.shape.set("height", max(32, 2*type*32))

@onready var sprite: Sprite2D = $Icon
func set_sprite_size(type:int) -> void:
	var val: float = max(0.25, type*2*0.25)
	sprite.set("scale", Vector2(val, val))

func set_sprite_colour(type:int) -> void:
	var colour: Color
	match type:
		0:
			colour = Color(1,0,0,1)
		1:
			colour = Color(0,1,0,1)
		2:
			colour = Color(0,0,1,1)
	sprite.set("self_modulate", colour)
#endregion

#region Being Collected 
signal collected(data:int)

#region Version A
'''
var some_data: int <- this is assigned "type" via setup(type)

func be_collected() -> void:
	collected.emit(some_data)
'''
#endregion

#region Version B
func be_collected() -> void:
	var data: int = get_data()
	collected.emit(data)

func get_data() -> int:
	var data: int 
	print("scale: ", sprite.scale)
	match sprite.scale.x:
		0.25:
			data = 0
			print("0.25 found")
		0.5:
			data = 1
			print("0.5 found")
		1.0:
			print("1 found")
			data = 2
	return data
#endregion

#endregion

#region Physics
const GRAVITY: float = 3000.0
func _physics_process(delta:float) -> void:
	apply_gravity(delta)
	move_and_slide()

func apply_gravity(delta:float) -> void:
	velocity.y += GRAVITY * delta
	velocity.y = clamp(velocity.y, -1100.0, 1100.0)
#endregion
