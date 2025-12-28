extends Control

@onready var name_label = $VBoxContainer/EndingNameLabel
@onready var desc_label = $VBoxContainer/DescriptionLabel
@onready var stats_label = $VBoxContainer/StatsLabel
@onready var menu_btn = $VBoxContainer/MenuButton

func _ready():
	# 1. Tính toán xem đạt Ending nào
	var result = calculate_ending()
	
	# 2. Hiển thị thông tin lên màn hình
	name_label.text = result["title"]
	desc_label.text = result["desc"]
	
	# 3. Hiển thị chỉ số tổng kết để người chơi biết tại sao mình ra ending đó
	stats_label.text = "SỰ SỐNG: %d | CÔNG NGHỆ: %d | HỖN MANG: %d | THẦN THÁNH: %d" % [Global.life_score, Global.tech_score, Global.chaos_score, Global.divinity_score]
	
	# 4. Nối nút về Menu
	if menu_btn:
		menu_btn.pressed.connect(_on_menu_pressed)

func calculate_ending():
	# Lấy các chỉ số từ Global về để so sánh cho gọn
	var life = Global.life_score
	var tech = Global.tech_score
	var chaos = Global.chaos_score
	var div = Global.divinity_score
	var items = Global.items_bought_count
	
	var id = "ending_1" # Giá trị mặc định phòng hờ
	
	# Tìm chỉ số cao nhất và thấp nhất để tính độ cân bằng
	var max_stat = max(life, tech, chaos, div)
	var min_stat = min(life, tech, chaos, div)

	# ======================================================
	# NHÓM C: ENDING ĐẶC BIỆT (Ưu tiên kiểm tra trước nhất)
	# ======================================================
	
	# Ending 13: The Big Crunch (Hỗn mang quá lớn > 100)
	if chaos > 100:
		id = "ending_13"
		
	# Ending 10: The Empty Sandbox (Mua quá ít < 5 món)
	elif items < 5:
		id = "ending_10"
		
	# Ending 11: The Capitalist (Mua đủ 30 món trong 30 màn)
	elif items >= 30:
		id = "ending_11"
		
	# Ending 9: The Balanced Universe (True Ending)
	# Điều kiện: Chỉ số cao nhất > 30 VÀ chênh lệch giữa cao nhất - thấp nhất < 10
	elif max_stat >= 30 and (max_stat - min_stat) <= 10:
		id = "ending_9"
		
	# (Lưu ý: Ending 12 "The Glitch" cần check tên vật phẩm cụ thể nên ta tạm bỏ qua ở đây,
	# hoặc bạn có thể quy ước nếu tech_score = 44 chẳng hạn).

	# ======================================================
	# NHÓM B: ENDING LAI (2 chỉ số cao xấp xỉ nhau)
	# Điều kiện: Chênh lệch giữa 2 chỉ số đó <= 5 điểm
	# ======================================================
	
	# Ending 5: Biomechanical Horror (Life + Tech)
	elif abs(life - tech) <= 5 and max(life, tech) == max_stat:
		id = "ending_5"
		
	# Ending 6: Eco-Terrorism (Life + Chaos)
	elif abs(life - chaos) <= 5 and max(life, chaos) == max_stat:
		id = "ending_6"
		
	# Ending 7: Spiritual Tech (Tech + Divinity)
	elif abs(tech - div) <= 5 and max(tech, div) == max_stat:
		id = "ending_7"
		
	# Ending 8: Doomsday Cult (Chaos + Divinity)
	elif abs(chaos - div) <= 5 and max(chaos, div) == max_stat:
		id = "ending_8"

	# ======================================================
	# NHÓM A: ENDING ĐƠN (1 chỉ số áp đảo)
	# Nếu không rơi vào các trường hợp trên thì xét cái nào cao nhất
	# ======================================================
	else:
		if life == max_stat:
			id = "ending_1" # The Garden Universe
		elif tech == max_stat:
			id = "ending_2" # The Cyberpunk Galaxy
		elif chaos == max_stat:
			id = "ending_3" # The Abyssal Void
		elif div == max_stat:
			id = "ending_4" # The Celestial Kingdom

	# --- BƯỚC QUAN TRỌNG: LƯU VÀO GLOBAL ---
	Global.unlock_ending(id) 
	
	# Lấy dữ liệu text từ Global để hiển thị
	var data = Global.ending_database[id]
	return data

func _on_menu_pressed():
	# Reset lại toàn bộ chỉ số để chơi ván mới
	Global.life_score = 0
	Global.tech_score = 0
	Global.chaos_score = 0
	Global.divinity_score = 0
	Global.items_bought_count = 0
	Global.current_level = 1
	Global.coins = 0
	
	# Về Menu
	get_tree().change_scene_to_file("res://Scenes/Main.tscn")
