extends Node2D

@onready var player = get_node("../Player")
@onready var ui_score = get_node("../UI/ScoreLabel")
@onready var ui_quests = get_node("../UI/QuestLabel")
@onready var audio_player = AudioStreamPlayer.new()  # For SFX

var score = 0
var completed_quests = 0
var total_quests = 5
var crops_planted = 0
var mushrooms_befriended = 0
var decorations_placed = 0
var weeds_removed = 0
var crops_harvested = 0

# Quest tracking from spec
var quests = [
    {"id": 1, "completed": false, "target": 3, "current": 0, "type": "plant_crops"},
    {"id": 2, "completed": false, "target": 1, "current": 0, "type": "befriend_mushrooms"},
    {"id": 3, "completed": false, "target": 2, "current": 0, "type": "remove_weeds"},
    {"id": 4, "completed": false, "target": 4, "current": 0, "type": "place_decorations"},
    {"id": 5, "completed": false, "target": 0, "current": 0, "type": "harvest_crops"}  # Target all planted
]

# Farm elements (instances)
var crop_instances = []
var mushroom_instances = []
var decoration_instances = []
var weed_instances = []

# Timers for cozy growth
var growth_timer = Timer.new()

func _ready():
    add_child(audio_player)
    add_child(growth_timer)
    growth_timer.wait_time = 10.0  # Crops grow in 10s
    growth_timer.timeout.connect(_on_growth_timeout)
    growth_timer.start()
    
    # Connect player signals
    player.interacted.connect(_on_player_interact)
    player.decorated.connect(_on_player_decorate)
    
    # Spawn initial elements (evocative positions)
    spawn_initial_elements()
    
    # Load cozy music
    var music = load("res://assets/music/cozy_forest.ogg")
    if music:
        var music_player = AudioStreamPlayer.new()
        add_child(music_player)
        music_player.stream = music
        music_player.play()
    
    # Add to group for defeat
    add_to_group("farm_manager")
    
    update_ui()

func spawn_initial_elements():
    # Spawn 2 weeds and 1 mushroom for quests
    for i in range(2):
        var weed = preload("res://scenes/Weed.tscn").instantiate()
        weed.position = Vector2(randf_range(200, 1000), randf_range(200, 500))
        add_child(weed)
        weed_instances.append(weed)
    
    var mushroom = preload("res://scenes/Mushroom.tscn").instantiate()
    mushroom.position = Vector2(400, 300)
    add_child(mushroom)
    mushroom_instances.append(mushroom)

func _on_player_interact(pos: Vector2):
    # Check for nearby interactables (cozy range 50px)
    for crop in crop_instances:
        if pos.distance_to(crop.position) < 50:
            harvest_crop(crop)
            return
    
    for mushroom in mushroom_instances:
        if pos.distance_to(mushroom.position) < 50:
            befriend_mushroom(mushroom)
            return
    
    for weed in weed_instances:
        if pos.distance_to(weed.position) < 50:
            remove_weed(weed)
            return
    
    # Plant new crop if on farmable ground (simple check: y > 200)
    if pos.y > 200:
        plant_crop(pos)
        play_sfx("plant")

func _on_player_decorate(pos: Vector2):
    # Place decoration
    place_decoration(pos)
    play_sfx("befriend")  # Reuse for cozy placement sound

func plant_crop(pos: Vector2):
    var crop_scene = preload("res://scenes/Crop.tscn")
    var crop = crop_scene.instantiate()
    crop.position = pos
    add_child(crop)
    crop_instances.append(crop)
    crops_planted += 1
    score += 10
    update_quest("plant_crops", 1)
    update_ui()

func harvest_crop(crop):
    crop.queue_free()
    crop_instances.erase(crop)
    crops_harvested += 1
    score += 20
    play_sfx("harvest")
    update_quest("harvest_crops", 1)
    update_ui()
    # Check if all harvested for final quest
    if crops_harvested >= crops_planted:
        complete_quest(5)

func befriend_mushroom(mushroom):
    if not mushroom.befriended:
        mushroom.befriended = true
        mushrooms_befriended += 1
        score += 50
        play_sfx("befriend")
        update_quest("befriend_mushrooms", 1)
        update_ui()

func remove_weed(weed):
    weed.queue_free()
    weed_instances.erase(weed)
    weeds_removed += 1
    score += 15
    update_quest("remove_weeds", 1)
    update_ui()

func place_decoration(pos: Vector2):
    var decor_scene = preload("res://scenes/Decoration.tscn")
    var decor = decor_scene.instantiate()
    decor.position = pos
    add_child(decor)
    decoration_instances.append(decor)
    decorations_placed += 1
    score += 20
    update_quest("place_decorations", 1)
    update_ui()

func update_quest(quest_type: String, increment: int):
    for q in quests:
        if q.type == quest_type:
            q.current += increment
            if q.current >= q.target:
                complete_quest(q.id)

func complete_quest(id: int):
    for q in quests:
        if q.id == id and not q.completed:
            q.completed = true
            completed_quests += 1
            score += 100
            play_sfx("quest_complete")
            update_ui()
            if completed_quests >= total_quests:
                on_victory()

func _on_growth_timeout():
    # Cozy growth: Crops ready to harvest
    for crop in crop_instances:
        if not crop.harvested:
            crop.ready_to_harvest = true  # Set in Crop script

func update_ui():
    ui_score.text = "Score: " + str(score)
    ui_quests.text = "Quests: " + str(completed_quests) + "/" + str(total_quests)

func play_sfx(sound_name: String):
    var sfx_path = "res://assets/sounds/" + sound_name + ".wav"
    var sfx = load(sfx_path)
    if sfx:
        audio_player.stream = sfx
        audio_player.play()

# Win condition: All quests complete
func on_victory():
    get_tree().change_scene_to_file("res://scenes/VictoryScreen.tscn")

# Defeat: e.g., if too many pests or time, but for cozy, simulate wilt
func on_defeat(reason: String = "Crops wilted!"):
    get_tree().change_scene_to_file("res://scenes/DefeatScreen.tscn")

func on_player_defeat():
    on_defeat("Farmer tired out!")

# For pests (light defeat trigger)
func spawn_pest():
    var pest = preload("res://scenes/Pest.tscn").instantiate()
    pest.position = Vector2(randf_range(0, 1280), randf_range(0, 720))
    add_child(pest)
    # Pests could wilt crops over time, leading to defeat if not removed