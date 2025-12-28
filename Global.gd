extends Node

# --- CẤU HÌNH CHẾ ĐỘ CHƠI ---
var game_mode = "infinity" # "infinity", "standard", "ending"
var current_level = 1
var coins = 0

# --- CHỈ SỐ CHO ENDING ---
var life_score = 0
var tech_score = 0
var chaos_score = 0
var divinity_score = 0
var items_bought_count = 0

# 1. Danh sách các Ending đã mở khóa (Lưu ID của ending)
# Ví dụ: ["ending_1", "ending_5"]
var unlocked_endings = [] 

# 2. Cơ sở dữ liệu 13 Ending (Cố định)
var ending_database = {
	"ending_1": {
		"title": "THE GARDEN UNIVERSE",
		"condition": "Sự sống (Life) cao nhất",
		"desc": "Vũ trụ tràn ngập cây cối và sự sống nguyên thủy. Yên bình nhưng thiếu tiến bộ."
	},
	"ending_2": {
		"title": "THE CYBERPUNK GALAXY",
		"condition": "Công nghệ (Tech) cao nhất",
		"desc": "Toàn bộ các ngôi sao bị bao bọc bởi kim loại. Sinh vật hữu cơ đã tuyệt chủng."
	},
	"ending_3": {
		"title": "THE ABYSSAL VOID",
		"condition": "Hỗn mang (Chaos) cao nhất",
		"desc": "Chiến tranh liên miên. Các thiên hà thiêu đốt lẫn nhau trong ngọn lửa vĩnh cửu."
	},
	"ending_4": {
		"title": "THE CELESTIAL KINGDOM",
		"condition": "Thần thánh (Divinity) cao nhất",
		"desc": "Vũ trụ phát sáng ánh vàng kim. Trật tự tuyệt đối, đẹp đẽ nhưng ngột ngạt."
	},
	"ending_5": {
		"title": "BIOMECHANICAL HORROR",
		"condition": "Sự sống + Công nghệ",
		"desc": "Thịt và Thép hòa làm một. Sinh vật nửa máy thống trị vũ trụ."
	},
	"ending_6": {
		"title": "ECO-TERRORISM",
		"condition": "Sự sống + Hỗn mang",
		"desc": "Thiên nhiên nổi giận. Cây cối khổng lồ ăn thịt các hành tinh."
	},
	"ending_7": {
		"title": "SPIRITUAL TECH",
		"condition": "Công nghệ + Thần thánh",
		"desc": "AI trở thành Chúa Trời. Máy móc được thờ phụng trong các ngôi đền."
	},
	"ending_8": {
		"title": "DOOMSDAY CULT",
		"condition": "Hỗn mang + Thần thánh",
		"desc": "Các nền văn minh tin rằng hủy diệt là con đường duy nhất để về với Chúa."
	},
	"ending_9": {
		"title": "THE BALANCED UNIVERSE",
		"condition": "Cân bằng 4 chỉ số",
		"desc": "Một vũ trụ hoàn hảo. Có sự sống, công nghệ, chiến tranh và đức tin cùng tồn tại."
	},
	"ending_10": {
		"title": "THE EMPTY SANDBOX",
		"condition": "Mua dưới 5 vật phẩm",
		"desc": "Vũ trụ lạnh lẽo và trống rỗng. Bạn là một đấng kiến tạo lười biếng."
	},
	"ending_11": {
		"title": "THE CAPITALIST",
		"condition": "Mua đủ 30 vật phẩm",
		"desc": "Vũ trụ ngập trong biển quảng cáo và rác thải. Mọi hành tinh đều bị đem ra kinh doanh."
	},
	"ending_12": {
		"title": "THE GLITCH",
		"condition": "Gặp lỗi game (Easter Egg)",
		"desc": "Game màn hình xanh (BSOD). Nhân vật chính nhận ra mình chỉ là một nhân vật trong game."
	},
	"ending_13": {
		"title": "THE BIG CRUNCH",
		"condition": "Hỗn mang > 100",
		"desc": "Bạn đã gieo rắc quá nhiều hỗn mang. Vũ trụ sụp đổ vào điểm kỳ dị."
	}
}

# Hàm mở khóa (Gọi hàm này khi người chơi hoàn thành game)
func unlock_ending(id):
	if id not in unlocked_endings:
		unlocked_endings.append(id)
		print("Đã mở khóa ending mới: ", id)
