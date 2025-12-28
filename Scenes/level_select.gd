extends Control

# ĐƯỜNG DẪN QUAN TRỌNG:
# @onready var biến_đại_diện = $Đường/Dẫn/Tới/Node/Trong/Scene
@onready var grid = $GridContainer
@onready var back_btn = $BackButton

func _ready():
	# Gọi hàm tạo nút ngay khi màn hình hiện lên
	setup_level_buttons()
	
	# Kết nối nút Back (nếu chưa nối tay)
	if back_btn:
		back_btn.pressed.connect(_on_back_button_pressed)

func setup_level_buttons():
	# 1. Lấy danh sách toàn bộ con của GridContainer (30 cái nút)
	var buttons = grid.get_children()
	
	# 2. Chạy vòng lặp để xử lý từng nút một
	for i in range(buttons.size()):
		var btn = buttons[i]
		
		# Tính số level (Máy đếm từ 0, nên Level phải là i + 1)
		var level_number = i + 1
		
		# Thay đổi chữ trên nút thành số (1, 2, 3...)
		btn.text = str(level_number)
		
		# --- QUAN TRỌNG: KẾT NỐI TÍN HIỆU ---
		# Trước khi nối, ngắt kết nối cũ để tránh lỗi nhân đôi
		if btn.pressed.is_connected(_on_level_pressed):
			btn.pressed.disconnect(_on_level_pressed)
		
		# Nối sự kiện bấm nút với hàm xử lý
		# .bind(level_number): Gắn kèm "mảnh giấy" ghi số level vào nút
		btn.pressed.connect(_on_level_pressed.bind(level_number))

# Hàm này chạy khi người chơi bấm chọn 1 level bất kỳ
func _on_level_pressed(lvl_num):
	print("Người chơi chọn Level: ", lvl_num)
	
	# 1. Ghi vào sổ Global
	Global.game_mode = "standard"   # Chế độ Cốt truyện
	Global.current_level = lvl_num  # Level muốn chơi
	
	# 2. Chuyển sang màn chơi Game
	# (Kiểm tra kỹ xem file Game của bạn có đúng đường dẫn này không)
	get_tree().change_scene_to_file("res://Scenes/Game.tscn")

func _on_back_button_pressed():
	# Quay về Menu chính
	get_tree().change_scene_to_file("res://Scenes/Main.tscn")
