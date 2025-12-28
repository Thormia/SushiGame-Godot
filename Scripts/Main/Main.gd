extends Node2D

#@onready var startButton = $"CanvasLayer/Control/Start Button";
@onready var quitButton = $"CanvasLayer/Control/Quit Button";

func _ready():
	#startButton.connect("pressed", _on_start_button_pressed);
	quitButton.connect("pressed", _on_quit_button_pressed);

#func _on_start_button_pressed():
	#get_tree().change_scene_to_file("res://Scenes/Game.tscn");
	#SoundManager.playSFX("Click");

func _on_quit_button_pressed():
	get_tree().quit();
	
func _on_infinity_button_pressed():
	# Sửa GameData -> Global
	Global.game_mode = "infinity"
	get_tree().change_scene_to_file("res://Scenes/Game.tscn")

func _on_standard_button_pressed():
	# Nút này chuyển sang màn chọn Level
	get_tree().change_scene_to_file("res://Scenes/LevelSelect.tscn")

func _on_ending_button_pressed():
	get_tree().change_scene_to_file("res://Scenes/EndingCollection.tscn")
	
	

func _on_test_ending_pressed():
	# Giả vờ đã chơi xong
	Global.life_score = 60 # Hack điểm Life cao
	Global.tech_score = 10
	Global.items_bought_count = 10
	get_tree().change_scene_to_file("res://Scenes/EndingScreen.tscn")
