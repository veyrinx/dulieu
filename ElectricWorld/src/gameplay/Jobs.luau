local Jobs = {}

Jobs.Order = {
	"plant_operator",
	"line_technician",
	"maintenance_technician",
	"renewable_technician",
	"engineer",
	"researcher"
}

Jobs.Definitions = {
	plant_operator = {
		id = "plant_operator",
		name = "Power Plant Operator",
		shortName = "Vận Hành Điện",
		description = "Vận hành các tổ máy nhiệt điện, điều phối sản lượng điện và duy trì sự ổn định của hệ thống tua-bin trong thời gian cao điểm.",
		pay = 46,
		minLevel = 1,
		color = Color3.fromRGB(255, 148, 52),
		duties = {
			"Khởi động và dừng các tổ máy phát điện nhiệt",
			"Điều chỉnh sản lượng điện và tần số hệ thống",
			"Tiếp nhận và xử lý yêu cầu điều độ từ lưới điện"
		}
	},
	line_technician = {
		id = "line_technician",
		name = "Kỹ thuật viên đường dây điện",
		shortName = "kỹ Thuật Điện",
		description = "Tuần tra hành lang truyền tải điện cao thế, kiểm tra cột điện và sửa chữa máy biến áp tại các trạm biến áp.",
		pay = 42,
		minLevel = 1,
		color = Color3.fromRGB(0, 210, 255),
		duties = {
			"Kiểm tra và bảo trì các cột điện truyền tải",
			"Sửa chữa máy biến áp gặp sự cố",
			"Báo cáo các sự cố đường dây cho trung tâm điều độ"
		}
	},
	maintenance_technician = {
		id = "maintenance_technician",
		name = "Kỹ thuật viên bảo trì phương tiện",
		shortName = "Kỹ Thuật Viên",
		description = "Đảm bảo đội phương tiện vận tải của công ty luôn hoạt động ổn định thông qua kiểm tra, chẩn đoán và sửa chữa kịp thời.",
		pay = 44,
		minLevel = 1,
		color = Color3.fromRGB(255, 196, 45),
		duties = {
			"Bảo dưỡng và sửa chữa phương tiện của công ty",
			"Kiểm tra an toàn tại khu vực bảo dưỡng",
			"Hỗ trợ các đội công tác bằng thiết bị chuyên dụng"
		}
	},
	renewable_technician = {
		id = "renewable_technician",
		name = "Renewable Technician",
		shortName = "RENEW TECH",
		description = "Operate wind, solar and hydro assets across the renewable generation sites.",
		pay = 50,
		minLevel = 2,
		color = Color3.fromRGB(40, 208, 124),
		duties = {
			"Bảo trì và sửa chữa tua-bin điện gió",
			"Hiệu chỉnh hệ thống biến tần điện mặt trời",
			"Kiểm tra và bảo dưỡng các tổ máy thủy điện"
		}
	},
	engineer = {
		id = "engineer",
		name = "Grid Engineer",
		shortName = "ENGINEER",
		description = "Vận hành và bảo trì các hệ thống điện gió, điện mặt trời và thủy điện tại các cơ sở sản xuất năng lượng tái tạo.",
		pay = 64,
		minLevel = 3,
		color = Color3.fromRGB(0, 132, 255),
		duties = {
			"Analyze grid stability",
			"Coordinate transmission maintenance",
			"Approve technical operations"
		}
	},
	researcher = {
		id = "researcher",
		name = "Research Scientist",
		shortName = "RESEARCH",
		description = "Develop next generation grid technology at the Power Systems Research Lab.",
		pay = 58,
		minLevel = 4,
		color = Color3.fromRGB(150, 120, 255),
		duties = {
			"Run grid simulations",
			"Publish research findings",
			"Prototype new power technology"
		}
	}
}

function Jobs.get(jobId)
	return Jobs.Definitions[jobId]
end

function Jobs.getAll()
	local list = {}
	for _, jobId in ipairs(Jobs.Order) do
		table.insert(list, Jobs.Definitions[jobId])
	end
	return list
end

return Jobs
