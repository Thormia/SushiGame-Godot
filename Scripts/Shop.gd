extends Control

# Đảm bảo đường dẫn này khớp với cây thư mục của bạn
@onready var coin_label = $VBoxContainer/CoinLabel
@onready var item_buttons = [
	$VBoxContainer/ItemContainer/Item1,
	$VBoxContainer/ItemContainer/Item2,
	$VBoxContainer/ItemContainer/Item3
]
@onready var next_btn = $VBoxContainer/NextLevelButton

# Danh sách vật phẩm
var item_database = [
	{"name": "Nước", "cost": 50, "type": "life", "val": 1},
	{"name": "Chip AI", "cost": 50, "type": "tech", "val": 1},
	{"name": "Thiên thạch", "cost": 50, "type": "chaos", "val": 1},
	{"name": "Thánh thư", "cost": 50, "type": "divinity", "val": 1},
	{"name": "Gien VIP", "cost": 150, "type": "life", "val": 3},
	{"name": "Vệ tinh", "cost": 150, "type": "tech", "val": 3},
	{"name": "Hố đen", "cost": 150, "type": "chaos", "val": 3},
	{"name": "Đền thờ", "cost": 150, "type": "divinity", "val": 3}
]

var current_items = [] 

func _ready():
	# 1. Hiện số tiền đang có
	update_coin_ui()
	
	# 2. Random hàng hóa
	generate_shop_items()
	
	# 3. Nối nút Next Level
	next_btn.pressed.connect(_on_next_level_pressed)

func update_coin_ui():
	# Nếu biến coin_label bị lỗi null, hãy kiểm tra lại Bước 1 (Đổi tên)
	if coin_label:
		coin_label.text = "Tài sản: %s Xu" % Global.coins

func generate_shop_items():
	item_database.shuffle()
	current_items.clear()
	
	for i in range(3):
		var btn = item_buttons[i]
		var item_data = item_database[i]
		current_items.append(item_data)
		
		# Hiện tên và giá lên nút
		btn.text = "%s\n(+%s %s)\nGiá: %s" % [item_data["name"], item_data["val"], item_data["type"], item_data["cost"]]
		
		# Reset kết nối cũ để tránh lỗi nhân đôi sự kiện
		if btn.pressed.is_connected(_on_item_bought):
			btn.pressed.disconnect(_on_item_bought)
		
		# Nối hàm mua hàng
		btn.pressed.connect(_on_item_bought.bind(i))
		btn.disabled = false # Mở khóa nút

func _on_item_bought(index):
	var item = current_items[index]
	
	if Global.coins >= item["cost"]:
		# Trừ tiền
		Global.coins -= item["cost"]
		update_coin_ui()
		
		# Cộng chỉ số Ending
		match item["type"]:
			"life": Global.life_score += item["val"]
			"tech": Global.tech_score += item["val"]
			"chaos": Global.chaos_score += item["val"]
			"divinity": Global.divinity_score += item["val"]
		
		print("Đã mua: ", item["name"])
		
		# Khóa nút vừa mua (Chỉ cho mua 1 lần)
		item_buttons[index].disabled = true
		item_buttons[index].text = "ĐÃ MUA"
		
		# GỢI Ý: Nếu bạn muốn mỗi màn chỉ được mua ĐÚNG 1 MÓN
		# thì bỏ comment 2 dòng dưới đây nhé:
		# for btn in item_buttons:
		# 	btn.disabled = true
			
	else:
		print("Không đủ tiền!")

func _on_next_level_pressed():
	Global.current_level += 1
	
	# Nếu vượt quá level 30 -> Vào Ending
	if Global.current_level > 30:
		get_tree().change_scene_to_file("res://Scenes/EndingScreen.tscn")
	else:
		# Nếu chưa -> Tiếp tục chơi
		get_tree().change_scene_to_file("res://Scenes/Game.tscn")
