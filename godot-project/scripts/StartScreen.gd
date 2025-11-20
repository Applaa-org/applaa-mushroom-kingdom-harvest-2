extends Control

@onready var title_label = $VBoxContainer/Title
@onready var instructions_label = $VBoxContainer/Instructions
@onready var start_button = $VBoxContainer/StartButton

func _ready():
    # Set cozy title
    title_label.text = "🌟 Whispering Woods Farm 🌟"
    
    # Heartwarming instructions
    instructions_label.text = "In a magical forest, talking mushrooms need your help!\n\nHow to Play:\n• Use WASD to move your cozy farmer around the enchanted woods.\n• Press SPACE to plant mushroom crops, befriend mushrooms, harvest, or clear weeds.\n• Click LEFT MOUSE to place decorations and beautify your farm.\n• Complete 5 quests to restore the land and win hearts!\n\nExperience the cozy joy of farming and friendship. Let's grow magic together! 💚"
    
    start_button.pressed.connect(_on_start_pressed)

func _on_start_pressed():
    get_tree().change_scene_to_file("res://scenes/Main.tscn")