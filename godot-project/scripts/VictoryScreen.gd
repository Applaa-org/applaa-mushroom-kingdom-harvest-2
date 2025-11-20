extends Control

@onready var congrats_label = $VBoxContainer/Congrats
@onready var score_label = $VBoxContainer/Score
@onready var restart_button = $VBoxContainer/RestartButton
@onready var next_button = $VBoxContainer/NextButton
@onready var menu_button = $VBoxContainer/MenuButton

var final_score = 0

func _ready():
    # Get score from global or signal - for now, assume passed or global
    final_score = get_node("/root/Global").score if has_node("/root/Global") else 0  # Placeholder global
    congrats_label.text = "🎉 Congratulations! 🎉\nThe forest is restored, and your mushroom friends are overjoyed!\n\nFinal Score: " + str(final_score)
    score_label.text = "You completed all quests with heartwarming success! 💖"
    
    restart_button.pressed.connect(_on_restart)
    next_button.pressed.connect(_on_next)
    menu_button.pressed.connect(_on_menu)

func _on_restart():
    get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_next():
    # Placeholder for next level - cozy expansion
    print("Next cozy adventure unlocked!")
    get_tree().change_scene_to_file("res://scenes/Main.tscn")  # Reuse for now

func _on_menu():
    get_tree().change_scene_to_file("res://scenes/StartScreen.tscn")