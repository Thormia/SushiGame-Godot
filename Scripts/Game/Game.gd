extends Node2D

@export var score:int = 0;
@export var isGameOver:bool = false;
@export var isGameOverProcessed:bool = false;

@onready var scoreText:Label = $CanvasLayer/Control/Score;
@onready var bestScoreTitle:Label = $"CanvasLayer/Control/Best Score Title";
@onready var bestScoreText:Label = $"CanvasLayer/Control/Best Score";
@onready var Fruits:Node2D = $Fruits;
@onready var GameOver = preload("res://Scenes/GameOver.tscn");

var targetScore:int = 1000 # Điểm mục tiêu mặc định
var isVictory:bool = false # Biến để kiểm tra đã thắng chưa

var bestScore:int = 0;
var syncableBestScore:bool = false;

func _ready():
	bestScore = SaveManager.loadScore();
	bestScoreText.text = "​%s" % bestScore;
	
	# Kiểm tra chế độ chơi từ file Global
	if Global.game_mode == "infinity":
		print("Chế độ Vô Tận: Hiện điểm cao")
		bestScoreTitle.visible = true
		bestScoreText.visible = true
		bestScore = SaveManager.loadScore();
		bestScoreText.text = "%s" % bestScore;
		
	elif Global.game_mode == "standard":
		bestScoreTitle.visible = false
		bestScoreText.visible = false
		
		# --- CÔNG THỨC TÍNH ĐIỂM MỤC TIÊU ---
		# Ví dụ: Level 1 = 1000, Level 2 = 2000, Level 30 = 30000
		targetScore = Global.current_level * 1000 
		
		# Hiển thị mục tiêu lên màn hình cho người chơi biết
		# (Tạm thời dùng ô Best Score để hiện Target cho đỡ phải vẽ thêm UI)
		bestScoreTitle.text = "TARGET"
		bestScoreTitle.visible = true
		bestScoreText.text = str(targetScore)
		bestScoreText.visible = true
	# -----------------------------

	SoundManager.playBGM();

func _process(_delta):
	if Global.game_mode == "infinity":
		scoreText.text = "%s" % score;
		
		# Logic so sánh điểm cao chỉ chạy ở Infinity
		if(bestScore < score):
			bestScoreText.text = "%s" % score;
			if(!syncableBestScore):
				syncableBestScore = true;
				const duration = 0.2;
				const finalColor = Color(200, 0, 0);
				create_tween().tween_property(bestScoreTitle, "theme_override_colors/font_outline_color", finalColor, duration);
				create_tween().tween_property(bestScoreText, "theme_override_colors/font_outline_color", finalColor, duration);
	elif Global.game_mode == "standard":
		# Hiển thị kiểu: Điểm Hiện Tại / Mục Tiêu
		scoreText.text = "%s / %s" % [score, targetScore]
		
		# --- LOGIC KIỂM TRA CHIẾN THẮNG ---
		if score >= targetScore and !isGameOver and !isVictory:
			level_complete() # Gọi hàm xử lý thắng
	# Logic Game Over giữ nguyên (hoặc sửa sau này nếu Standard có điều kiện thua khác)
	if(isGameOver && !isGameOverProcessed):
		isGameOverProcessed = true;
		
		# Chỉ lưu điểm nếu là Infinity
		if Global.game_mode == "infinity":
			if(bestScore < score): SaveManager.saveData(score);
			
		Fruits.process_mode = Node.PROCESS_MODE_DISABLED;
		
		# Take a screenshot of game
		await RenderingServer.frame_post_draw;
		var viewport = get_viewport();
		var img = viewport.get_texture().get_image();
		var screenshotTexture = ImageTexture.create_from_image(img);
		screenshotTexture.set_size_override(Vector2(img.get_width() / 3.0, img.get_height() / 3.0))
		
		# Update "GameOver" Scene ui
		var gameOverNode = GameOver.instantiate();
		var textureRect:TextureRect = gameOverNode.get_node("Control/Screenshot");
		var faderRect:ColorRect = gameOverNode.get_node("Control/Fader");
		textureRect.texture = screenshotTexture;
		faderRect.modulate = Color(0, 0, 0, 0);
		gameOverNode.get_node("Control/Score Bubble/Score").text = "%s" % score;
		
		# Xử lý hiển thị Best Score trong bảng Game Over
		var bestScoreBubble = gameOverNode.get_node("Control/BestScore Bubble/Score")
		if Global.game_mode == "infinity":
			bestScoreBubble.text = "%s" % (score if(bestScore < score) else bestScore);
		else:
			bestScoreBubble.text = "---"; # Không hiện best score ở chế độ khác
			
		add_child(gameOverNode, true);
		gameOverNode.name = "GameOver";
		gameOverNode.screenshotImage = img;
		faderRect.get_node("AnimationPlayer").play("Fade In");
		
		
func level_complete():
	print("VICTORY! Level Passed!")
	isVictory = true
	isGameOver = true 
	Fruits.process_mode = Node.PROCESS_MODE_DISABLED
	
	# --- TÍNH TIỀN THƯỞNG (NEW) ---
	var base_reward = 100 # Qua màn được 100 xu
	var bonus_reward = 0
	
	# Nếu chơi giỏi, điểm vượt quá mục tiêu thì thưởng thêm (10 điểm thừa = 1 xu)
	if score > targetScore:
		bonus_reward = int((score - targetScore) / 10)
	
	var total_reward = base_reward + bonus_reward
	
	# Cộng vào ví tổng
	Global.coins += total_reward
	print("Nhận được: %s xu. Tổng hiện có: %s" % [total_reward, Global.coins])
	# ------------------------------
	
	# --- HIỆN BẢNG THÔNG BÁO ---
	await RenderingServer.frame_post_draw
	var winNode = GameOver.instantiate()
	
	# (Mẹo nhỏ) Tận dụng bảng Game Over để hiện số tiền nhận được
	# Thay vì hiện Best Score, ta hiện số Coin vừa nhận
	var coinLabel = winNode.get_node("Control/BestScore Bubble/Score")
	if coinLabel:
		coinLabel.text = "+%s Coins" % total_reward
		# Đổi màu chữ sang màu vàng cho giống tiền (nếu muốn)
		coinLabel.modulate = Color(1, 1, 0) 
	
	add_child(winNode)
	
	# Đợi 3 giây để người chơi nhìn thấy tiền thưởng rồi mới qua Shop
	await get_tree().create_timer(3.0).timeout
	go_to_shop()

func go_to_shop():
	# Chuyển sang màn hình Shop (Bạn cần tạo Scene này ở bước 3)
	# Lưu ý: Sửa đường dẫn nếu bạn lưu file tên khác
	var shop_scene_path = "res://Scenes/Shop.tscn"
	
	if ResourceLoader.exists(shop_scene_path):
		get_tree().change_scene_to_file(shop_scene_path)
	else:
		print("LỖI: Chưa tạo file Shop.tscn! Đang reload lại game tạm...")
		Global.current_level += 1 # Tạm thời tăng level để test nếu chưa có shop
		get_tree().reload_current_scene()
