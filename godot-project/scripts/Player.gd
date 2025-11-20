extends CharacterBody2D

const SPEED = 150.0
var gravity = 0  # Top-down, no gravity

@onready var sprite = $Sprite2D
@onready var collision_shape = $CollisionShape2D

signal interacted(position: Vector2)
signal decorated(position: Vector2)

func _ready():
    # Ensure sprite is set from assets (cozy farmer design)
    if sprite.texture == null:
        # Placeholder for evocative art - in real project, load from assets
        print("Load cozy farmer sprite: res://assets/sprites/player_farmer.png")

func _physics_process(delta):
    # Standard WASD movement for cozy exploration
    var input_vector = Vector2.ZERO
    if Input.is_action_pressed("move_left"):
        input_vector.x -= 1
    if Input.is_action_pressed("move_right"):
        input_vector.x += 1
    if Input.is_action_pressed("move_up"):
        input_vector.y -= 1
    if Input.is_action_pressed("move_down"):
        input_vector.y += 1
    
    if input_vector.length() > 0:
        input_vector = input_vector.normalized()
    
    velocity = input_vector * SPEED
    move_and_slide()
    
    # Face movement direction for cute animation feel
    if input_vector.x != 0:
        sprite.flip_h = input_vector.x < 0
    
    # Spacebar: Plant or interact (e.g., befriend, harvest)
    if Input.is_action_just_pressed("plant_interact"):
        var interact_pos = global_position
        interacted.emit(interact_pos)
    
    # Left mouse: Decorate or select
    if Input.is_action_just_pressed("mouse_interact"):
        var mouse_pos = get_global_mouse_position()
        decorated.emit(mouse_pos)

# Health for potential defeat (e.g., if pests overwhelm, but keep cozy)
var health = 100
var max_health = 100

func take_damage(amount: int):
    health -= amount
    if health <= 0:
        # Emit defeat signal to FarmManager
        get_tree().call_group("farm_manager", "on_player_defeat")