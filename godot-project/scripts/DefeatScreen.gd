extends Control

@onready var message_label = $VBoxContainer/Message
@onready var score_label = $VBoxContainer/Score
@onready var restart_button = $VBoxContainer/RestartButton
@onready var menu_button = $VBoxContainer/MenuButton

var final_score = 0
var defeat_reason = ""

func _ready():
    final_score = get_node("/root/Global").score if has_node("/root/Global") else 0
    message_label.text = "🌱 Oh no! " + defeat_reason + "\nThe mushrooms are sad, but don't worry – you can try again!\n\nFinal Score: " + str(final_score)
    score_label.text = "Your farm efforts were still cozy and kind. 🌟"
    
    restart_button.pressed.connect(_on_restart)
    menu_button.pressed.connect(_on_menu)

func set_defeat(reason: String, sc: int):
    defeat_reason = reason
    final_score = sc
    # Call _ready logic or refresh

func _on_restart():
    get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_menu():
    get_tree().change_scene_to_file("res://scenes/StartScreen.tscn")