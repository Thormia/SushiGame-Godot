extends Control

# --- KHAI BÁO ĐƯỜNG DẪN (QUAN TRỌNG) ---
# Bạn phải đảm bảo đường dẫn này đúng với cây thư mục bạn đã tạo ở Bước 2.
# Cách kiểm tra: Kéo node từ cột Scene thả vào đây để lấy đường dẫn chuẩn.

# 1. Nơi chứa danh sách nút (Bên trái)
@onready var list_container = $HBoxContainer/LeftPanel/ListContainer

# 2. Các nhãn hiển thị thông tin (Bên phải)
@onready var title_label = $HBoxContainer/RightPanel/TitleLabel
@onready var condition_label = $HBoxContainer/RightPanel/ConditionLabel
@onready var desc_label = $HBoxContainer/RightPanel/DescLabel

# 3. Nút quay lại
@onready var back_btn = $BackButton

func _ready():
	# --- PHẦN 1: TẠO DANH SÁCH NÚT ---
	create_ending_buttons()
	
	# --- PHẦN 2: NỐI NÚT BACK ---
	if back_btn:
		back_btn.pressed.connect(_on_back_pressed)
		
	# Mặc định khi vào màn hình, xóa trắng thông tin bên phải
	clear_info_panel()

func create_ending_buttons():
	# 1. Dọn dẹp: Xóa hết các nút cũ (nếu có) để không bị trùng lặp
	for child in list_container.get_children():
		child.queue_free()
	
	# 2. Lấy danh sách ID từ Global (ending_1, ending_2...)
	# Hàm keys() sẽ lấy ra danh sách các chìa khóa trong Dictionary
	var all_endings = Global.ending_database.keys()
	
	# Sắp xếp lại cho nó theo thứ tự ending_1 -> ending_13 (Tùy chọn)
	all_endings.sort_custom(func(a, b): return a.naturalnocasecmp_to(b) < 0)

	# 3. Vòng lặp tạo nút
	for id in all_endings:
		var data = Global.ending_database[id]
		
		# Tạo một nút mới bằng code (thay vì bấm Ctrl+D bằng tay)
		var btn = Button.new()
		
		# Cài đặt giao diện cho nút
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT # Chữ căn lề trái
		btn.custom_minimum_size.y = 50            # Chiều cao nút là 50px cho dễ bấm
		
		# --- KIỂM TRA MỞ KHÓA ---
		# Nếu ID này nằm trong danh sách đã mở khóa của người chơi
		if id in Global.unlocked_endings:
			btn.text = " ✅ " + data["title"] # Hiện tên thật
			btn.add_theme_color_override("font_color", Color(1, 1, 1)) # Màu trắng
		else:
			# Nếu chưa mở -> Hiện dấu hỏi chấm
			btn.text = " 🔒 [LOCKED] Ending ??" 
			btn.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5)) # Màu xám
		
		# --- KẾT NỐI SỰ KIỆN ---
		# Khi bấm nút -> Gọi hàm _on_ending_selected -> Gửi kèm ID của nút đó
		btn.pressed.connect(_on_ending_selected.bind(id))
		
		# Thêm nút vừa tạo vào trong danh sách (ListContainer)
		list_container.add_child(btn)

func _on_ending_selected(id):
	# Lấy dữ liệu của ending này từ Global
	var data = Global.ending_database[id]
	
	# Kiểm tra xem người chơi đã mở khóa chưa để hiển thị nội dung phù hợp
	if id in Global.unlocked_endings:
		# ĐÃ MỞ: Hiện đầy đủ thông tin
		title_label.text = data["title"]
		condition_label.text = "Điều kiện: " + data["condition"]
		desc_label.text = data["desc"]
		
		# Đổi màu chữ cho đẹp
		title_label.modulate = Color(1, 0.8, 0) # Vàng kim
		condition_label.visible = true
	else:
		# CHƯA MỞ: Hiện gợi ý mập mờ
		title_label.text = "CHƯA MỞ KHÓA"
		condition_label.text = "Điều kiện: ???"
		desc_label.text = "Hãy chơi game và thử các chiến thuật mua đồ khác nhau để mở khóa kết thúc này."
		
		title_label.modulate = Color(0.6, 0.6, 0.6) # Xám
		condition_label.visible = false

func clear_info_panel():
	title_label.text = "CHỌN MỘT ENDING"
	condition_label.text = ""
	desc_label.text = "Danh sách bên trái hiển thị các kết thúc bạn đã tìm thấy."

func _on_back_pressed():
	# Quay về Menu chính
	get_tree().change_scene_to_file("res://Scenes/Main.tscn")
