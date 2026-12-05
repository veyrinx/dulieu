local LocalizationService = game:GetService("LocalizationService")

local Locale = {}

local currentLanguage = "en"
local listeners = {}

local EXACT = {
	["MISSIONS"] = "NHIỆM VỤ",
	["JOBS"] = "VIỆC LÀM",
	["COMPANY"] = "CÔNG TY",
	["SUPPLY"] = "VẬT TƯ",
	["FLEET"] = "ĐỘI XE",
	["GRID"] = "LƯỚI",
	["SYSTEM"] = "HỆ THỐNG",
	["ADMIN"] = "QUẢN TRỊ",
	["SUCCESS"] = "THÀNH CÔNG",
	["INFO"] = "THÔNG TIN",
	["WARNING"] = "CẢNH BÁO",
	["ERROR"] = "LỖI",
	["LANGUAGE"] = "NGÔN NGỮ",
	["ENGLISH"] = "ENGLISH",
	["TIẾNG VIỆT"] = "TIẾNG VIỆT",
	["AUTOMATIC"] = "TỰ ĐỘNG",
	["PREFERENCES"] = "TÙY CHỌN",
	["AUTOMATIC USES YOUR ROBLOX LANGUAGE SETTING."] = "TỰ ĐỘNG DÙNG NGÔN NGỮ ROBLOX CỦA BẠN.",
	["REDEEM GIFTCODE"] = "ĐỔI GIFTCODE",
	["ENTER A CODE FROM VIETURE STUDIO TO CLAIM REWARDS."] = "NHẬP MÃ TỪ VIETURE STUDIO ĐỂ NHẬN THƯỞNG.",
	["GIFTCODE"] = "GIFTCODE",
	["REDEEM"] = "ĐỔI MÃ",
	["VIETURE STUDIO // ADMIN CONSOLE"] = "VIETURE STUDIO // BẢNG QUẢN TRỊ",
	["GIFTCODE STORE"] = "KHO GIFTCODE",
	["LOCAL CACHE"] = "BỘ NHỚ TẠM",
	["READ / WRITE"] = "ĐỌC / GHI",
	["READ ONLY"] = "CHỈ ĐỌC",
	["CREATE GIFTCODE"] = "TẠO GIFTCODE",
	["REWARDS ARE VALIDATED AND STORED BY THE SERVER."] = "PHẦN THƯỞNG ĐƯỢC MÁY CHỦ KIỂM TRA VÀ LƯU TRỮ.",
	["CODE"] = "MÃ",
	["CASH"] = "TIỀN",
	["USES"] = "LƯỢT DÙNG",
	["DAYS"] = "SỐ NGÀY",
	["ITEM ID"] = "MÃ VẬT PHẨM",
	["QTY"] = "SỐ LƯỢNG",
	["VEHICLE ID"] = "MÃ XE",
	["GRANT REWARDS"] = "CẤP THƯỞNG",
	["PLAYER NAME"] = "TÊN NGƯỜI CHƠI",
	["REP"] = "UY TÍN",
	["SEND GRANT"] = "GỬI THƯỞNG",
	["GLOBAL ANNOUNCEMENT"] = "THÔNG BÁO TOÀN CẦU",
	["ANNOUNCEMENT MESSAGE"] = "NỘI DUNG THÔNG BÁO",
	["SEND ANNOUNCEMENT"] = "GỬI THÔNG BÁO",
	["GIFTCODES"] = "DANH SÁCH GIFTCODE",
	["NO GIFTCODES CREATED YET."] = "CHƯA CÓ GIFTCODE NÀO.",
	["ACTIVE"] = "HOẠT ĐỘNG",
	["REVOKED"] = "ĐÃ THU HỒI",
	["REVOKE"] = "THU HỒI",
	["ONLINE PLAYERS"] = "NGƯỜI CHƠI TRỰC TUYẾN",
	["KICK"] = "MỜI RA",
	["RECENT AUDIT LOG"] = "NHẬT KÝ QUẢN TRỊ GẦN ĐÂY",
	["Mission notifications"] = "Thông báo nhiệm vụ",
	["Interface sound effects"] = "Hiệu ứng âm thanh giao diện",
	["Ambient music"] = "Nhạc nền",
	["FIELD OPERATING SYSTEM"] = "HỆ ĐIỀU HÀNH HIỆN TRƯỜNG",
	["GRID LINK // ONLINE"] = "KẾT NỐI LƯỚI // TRỰC TUYẾN",
	["CONNECTING TO GRID..."] = "ĐANG KẾT NỐI LƯỚI...",
	["FIELD PHONE"] = "ĐIỆN THOẠI HIỆN TRƯỜNG",
	["CLOSE PHONE"] = "ĐÓNG ĐIỆN THOẠI",
	["P  FIELD PHONE"] = "P  ĐIỆN THOẠI HIỆN TRƯỜNG",
	["GRID OPERATIONS SIMULATION"] = "MÔ PHỎNG VẬN HÀNH LƯỚI ĐIỆN",
	["INITIALIZING GRID UPLINK..."] = "ĐANG KHỞI TẠO KẾT NỐI LƯỚI...",
	["GRID CLOCK ONLINE"] = "ĐỒNG HỒ LƯỚI TRỰC TUYẾN",
	["GRID TELEMETRY LINKED"] = "ĐÃ LIÊN KẾT DỮ LIỆU LƯỚI",
	["SYNCING GENERATION DATA"] = "ĐANG ĐỒNG BỘ DỮ LIỆU PHÁT ĐIỆN",
	["CALIBRATING DAYLIGHT CYCLE"] = "ĐANG HIỆU CHỈNH CHU KỲ NGÀY",
	["GRID ONLINE"] = "LƯỚI TRỰC TUYẾN",
	["VIETURE STUDIO PRESENTS"] = "VIETURE STUDIO GIỚI THIỆU",
	["UNEMPLOYED"] = "THẤT NGHIỆP",
	["UNEMPLOYED - OPEN PHONE"] = "THẤT NGHIỆP - MỞ ĐIỆN THOẠI",
	["Interact"] = "Tương tác",
	["Service Unit"] = "Bảo dưỡng tổ máy",
	["Service Turbine"] = "Bảo dưỡng tuabin",
	["Clock In"] = "Chấm công",
	["Clock In / Out"] = "Chấm công / Tan ca",
	["Grid Monitor"] = "Bảng điều khiển lưới",
	["Fleet Shop"] = "Cửa hàng đội xe",
	["Inspect Tower"] = "Kiểm tra cột điện",
	["Repair Transformer"] = "Sửa máy biến áp",
	["Mission Board"] = "Bảng nhiệm vụ",
	["Use Terminal"] = "Dùng máy trạm",
	["Calibrate"] = "Hiệu chỉnh",
	["Start / Stop Generator"] = "Khởi động / Dừng máy phát",
	["Open Power Grid"] = "Mở lưới điện",
	["Open Company Hub"] = "Mở trung tâm công ty",
	["Company Hub"] = "Trung tâm công ty",
	["Power Grid"] = "Lưới điện",
	["Recall"] = "Thu hồi xe",
	["LINE TECHNICIAN"] = "KỸ THUẬT VIÊN ĐƯỜNG DÂY",
	["PLANT OPERATOR"] = "NHÂN VIÊN VẬN HÀNH NHÀ MÁY",
	["ELECTRICAL ENGINEER"] = "KỸ SƯ ĐIỆN",
	["SCADA TERMINAL"] = "MÁY TRẠM SCADA",
	["TRAINEE"] = "THỰC TẬP SINH",
	["TECHNICIAN"] = "KỸ THUẬT VIÊN",
	["FIELD SPECIALIST"] = "CHUYÊN VIÊN HIỆN TRƯỜNG",
	["SENIOR SPECIALIST"] = "CHUYÊN VIÊN CAO CẤP",
	["CHIEF ENGINEER"] = "KỸ SƯ TRƯỞNG",
	["GRID LEGEND"] = "HUYỀN THOẠI LƯỚI ĐIỆN",
	["CEO"] = "GIÁM ĐỐC",
	["MEMBER"] = "THÀNH VIÊN",
	["ONLINE"] = "TRỰC TUYẾN",
	["STABLE"] = "ỔN ĐỊNH",
	["STRAINED"] = "CĂNG THẲNG",
	["CRITICAL"] = "NGUY HIỂM",
	["MORNING"] = "BUỔI SÁNG",
	["AFTERNOON"] = "BUỔI CHIỀU",
	["EVENING"] = "BUỔI TỐI",
	["NIGHT"] = "BAN ĐÊM",
	["SUCCESS"] = "THÀNH CÔNG",
	["INFO"] = "THÔNG TIN",
	["WARNING"] = "CẢNH BÁO",
	["ERROR"] = "LỖI",
	["ON"] = "BẬT",
	["OFF"] = "TẮT",
	["READY"] = "SẴN SÀNG",
	["READY AT DEPOT"] = "SẴN SÀNG TẠI KHO",
	["READY TO DEPLOY"] = "SẴN SÀNG TRIỂN KHAI",
	["DEPLOYED IN FIELD"] = "ĐANG HOẠT ĐỘNG HIỆN TRƯỜNG",
	["DEPLOY FROM FLEET DEPOT"] = "TRIỂN KHAI TỪ KHO XE",
	["DEPLOY ACTIVE"] = "TRIỂN KHAI XE",
	["TRAVEL TO DEPOT"] = "DI CHUYỂN ĐẾN KHO",
	["RECALL VEHICLE"] = "THU HỒI XE",
	["CURRENTLY DEPLOYED"] = "ĐANG TRIỂN KHAI",
	["SET ACTIVE"] = "ĐẶT LÀM XE CHÍNH",
	["ACTIVE VEHICLE"] = "XE ĐANG DÙNG",
	["NO ACTIVE VEHICLE"] = "CHƯA CÓ XE ĐANG DÙNG",
	["FLEET DEPOT"] = "KHO ĐỘI XE",
	["OWNED VEHICLES"] = "XE SỞ HỮU",
	["FLEET CATALOG"] = "DANH MỤC ĐỘI XE",
	["Unlock additional vehicles"] = "Mở khóa thêm xe",
	["Select the active hover platform"] = "Chọn xe hover đang dùng",
	["Vehicle deployment is only available while standing inside the Fleet Depot service yard."] = "Chỉ có thể triển khai xe khi đứng trong sân dịch vụ Kho Đội Xe.",
	["AUTHORIZED FIELD SUPPLIES"] = "VẬT TƯ HIỆN TRƯỜNG ĐƯỢC CẤP PHÉP",
	["Purchased equipment is delivered instantly to your field inventory."] = "Thiết bị đã mua được chuyển ngay vào kho hiện trường của bạn.",
	["Connecting to supply network..."] = "Đang kết nối mạng cung ứng...",
	["BUY"] = "MUA",
	["USE"] = "DÙNG",
	["OWNED"] = "ĐÃ CÓ",
	["ACTIVE ASSIGNMENT"] = "ĐANG ĐẢM NHẬN",
	["ACTIVE CONTRACTS"] = "HỢP ĐỒNG ĐANG LÀM",
	["ACTIVE MISSIONS"] = "NHIỆM VỤ ĐANG LÀM",
	["AVAILABLE CONTRACTS"] = "HỢP ĐỒNG KHẢ DỤNG",
	["CLAIM REWARD"] = "NHẬN THƯỞNG",
	["ABANDON"] = "TỪ BỎ",
	["IN PROGRESS"] = "ĐANG THỰC HIỆN",
	["MISSION LOG FULL"] = "NHẬT KÝ NHIỆM VỤ ĐẦY",
	["ACCEPT"] = "NHẬN",
	["LOCKED"] = "ĐÃ KHÓA",
	["ANY CREW"] = "MỌI ĐỘI",
	["Loading mission network..."] = "Đang tải mạng nhiệm vụ...",
	["No missions accepted. Pick a contract below to dispatch."] = "Chưa nhận nhiệm vụ nào. Chọn một hợp đồng bên dưới để điều phối.",
	["Job and level requirements apply"] = "Áp dụng yêu cầu nghề nghiệp và cấp độ",
	["EMPLOYMENT BOARD"] = "BẢNG TUYỂN DỤNG",
	["Join a utility crew to earn a salary. Clock in at a job station in the world before your shift begins."] = "Tham gia một đội tiện ích để nhận lương. Vào ca tại trạm làm việc trên bản đồ trước khi ca bắt đầu.",
	["CURRENT: UNEMPLOYED"] = "HIỆN TẠI: THẤT NGHIỆP",
	["CLOCKED IN"] = "ĐÃ VÀO CA",
	["OFF SHIFT"] = "NGOÀI CA",
	["SHIFT ACTIVE"] = "CA ĐANG HOẠT ĐỘNG",
	["CLOCK IN AT SITE STATION"] = "VÀO CA TẠI TRẠM CÔNG TRƯỜNG",
	["JOIN CREW"] = "THAM GIA ĐỘI",
	["RESIGN"] = "TỪ CHỨC",
	["Loading employment records..."] = "Đang tải hồ sơ việc làm...",
	["COMPANY REGISTRY"] = "ĐĂNG KÝ CÔNG TY",
	["COMPANY TREASURY"] = "QUỸ CÔNG TY",
	["COMPANY CHAT"] = "CHAT CÔNG TY",
	["FOUND A COMPANY"] = "THÀNH LẬP CÔNG TY",
	["JOIN AN EXISTING COMPANY"] = "THAM GIA CÔNG TY HIỆN CÓ",
	["FOUND COMPANY  -  $2,500"] = "THÀNH LẬP CÔNG TY  -  $2,500",
	["Company name"] = "Tên công ty",
	["TAG"] = "MÃ TAG",
	["Exact company name"] = "Tên công ty chính xác",
	["JOIN"] = "THAM GIA",
	["REGISTRATION FEE"] = "PHÍ ĐĂNG KÝ",
	["MAX MEMBERS"] = "THÀNH VIÊN TỐI ĐA",
	["YOUR CASH"] = "TIỀN CỦA BẠN",
	["MEMBERS"] = "THÀNH VIÊN",
	["INFRASTRUCTURE PROJECTS"] = "DỰ ÁN HẠ TẦNG",
	["Company funded grid upgrades"] = "Nâng cấp lưới do công ty tài trợ",
	["COMPANY CHAT"] = "CHAT CÔNG TY",
	["Messages are shared with online members"] = "Tin nhắn chia sẻ với thành viên trực tuyến",
	["Message your company..."] = "Nhắn cho công ty...",
	["No messages yet. Coordinate a dispatch with your crew."] = "Chưa có tin nhắn. Điều phối nhiệm vụ với đội của bạn.",
	["SEND"] = "GỬI",
	["LEAVE COMPANY"] = "RỜI CÔNG TY",
	["CONFIRM LEAVE"] = "XÁC NHẬN RỜI",
	["Leave or dissolve your company. The CEO role transfers automatically."] = "Rời hoặc giải tán công ty. Vai trò CEO sẽ tự động chuyển giao.",
	["Connecting to company registry..."] = "Đang kết nối sổ đăng ký công ty...",
	["Syncing company record..."] = "Đang đồng bộ hồ sơ công ty...",
	["COMPLETE"] = "HOÀN THÀNH",
	["Contribute cash to fund infrastructure projects. Contributions increase your company standing."] = "Góp tiền để tài trợ dự án hạ tầng. Đóng góp làm tăng uy tín công ty của bạn.",
	["GENERATION PLANTS"] = "NHÀ MÁY PHÁT ĐIỆN",
	["Live unit output and online status"] = "Sản lượng và trạng thái tổ máy trực tiếp",
	["TRANSMISSION STATUS"] = "TRẠNG THÁI TRUYỀN TẢI",
	["Substation transformer health"] = "Tình trạng máy biến áp trạm biến áp",
	["SPINNING RESERVE"] = "DỰ PHÒNG QUAY",
	["Dispatch a line technician to repair faulted transformers at Substation 07."] = "Điều kỹ thuật viên đường dây đến sửa máy biến áp bị lỗi tại Trạm Biến Áp 07.",
	["Awaiting grid control telemetry..."] = "Đang chờ dữ liệu điều khiển lưới...",
	["SYSTEM ACTIONS"] = "THAO TÁC HỆ THỐNG",
	["SYNC FIELD DATA"] = "ĐỒNG BỘ DỮ LIỆU HIỆN TRƯỜNG",
	["RESPAWN"] = "HỒI SINH",
	["FIELD CONTROLS"] = "ĐIỀU KHIỂN HIỆN TRƯỜNG",
	["P - Open or close the field phone"] = "P - Mở hoặc đóng điện thoại hiện trường",
	["WASD - Move  |  Space - Jump"] = "WASD - Di chuyển  |  Space - Nhảy",
	["E - Interact with equipment and stations"] = "E - Tương tác với thiết bị và trạm",
	["Drive - Sit in a deployed vehicle seat"] = "Lái - Ngồi vào ghế xe đã triển khai",
	["OPERATOR RECORD"] = "HỒ SƠ NHÂN VIÊN",
	["LEVEL"] = "CẤP",
	["REPUTATION"] = "UY TÍN",
	["MISSIONS COMPLETED"] = "NHIỆM VỤ HOÀN THÀNH",
	["REPAIRS LOGGED"] = "LƯỢT SỬA CHỮA",
	["TOWER INSPECTIONS"] = "LƯỢT KIỂM TRA CỘT ĐIỆN",
	["Loading field operating system..."] = "Đang tải hệ điều hành hiện trường...",
	["Electric World // Grid Operations Client"] = "Electric World // Ứng dụng điều hành lưới",
	["Build 1.0.0  |  Network online"] = "Bản 1.0.0  |  Mạng trực tuyến",
	["NO COMPANY"] = "CHƯA CÓ CÔNG TY",
	["GRID LINK // ONLINE"] = "KẾT NỐI LƯỚI // TRỰC TUYẾN",
	["CURRENT ASSIGNMENT"] = "NHIỆM VỤ HIỆN TẠI",
	["REP"] = "UY TÍN",
	["ONLINE"] = "TRỰC TUYẾN",

	["Power Plant Operator"] = "Nhân viên vận hành nhà máy điện",
	["Line Technician"] = "Kỹ thuật viên đường dây",
	["Fleet Maintenance Technician"] = "Kỹ thuật viên bảo trì đội xe",
	["Renewable Technician"] = "Kỹ thuật viên năng lượng tái tạo",
	["Grid Engineer"] = "Kỹ sư lưới điện",
	["Research Scientist"] = "Nhà nghiên cứu khoa học",
	["PLANT OP"] = "VẬN HÀNH NM",
	["LINE TECH"] = "KỸ THUẬT ĐƯỜNG DÂY",
	["FLEET TECH"] = "KỸ THUẬT ĐỘI XE",
	["RENEW TECH"] = "KỸ THUẬT TÁI TẠO",
	["ENGINEER"] = "KỸ SƯ",
	["RESEARCH"] = "NGHIÊN CỨU",
	["Run thermal generation units, balance output and keep the turbine hall stable during peak demand."] = "Vận hành tổ máy nhiệt điện, cân bằng sản lượng và giữ ổn định gian tuabin trong giờ cao điểm.",
	["Patrol the high voltage transmission corridor, inspect towers and repair substation transformers."] = "Tuần tra hành lang truyền tải cao áp, kiểm tra cột điện và sửa máy biến áp trạm biến áp.",
	["Keep the company hover fleet operational with inspections, diagnostics and rapid repairs."] = "Giữ đội xe hover của công ty hoạt động qua kiểm tra, chẩn đoán và sửa chữa nhanh.",
	["Operate wind, solar and hydro assets across the renewable generation sites."] = "Vận hành các cơ sở gió, mặt trời và thủy điện tại các khu phát điện tái tạo.",
	["Analyze grid performance, plan transmission work and lead complex technical projects."] = "Phân tích hiệu suất lưới, lập kế hoạch truyền tải và dẫn dắt các dự án kỹ thuật phức tạp.",
	["Develop next generation grid technology at the Power Systems Research Lab."] = "Phát triển công nghệ lưới điện thế hệ mới tại Phòng Nghiên cứu Hệ thống Điện.",
	["Start and stop thermal generator units"] = "Khởi động và dừng tổ máy phát nhiệt điện",
	["Maintain plant output and frequency"] = "Duy trì sản lượng và tần số nhà máy",
	["Respond to grid dispatch requests"] = "Phản hồi yêu cầu điều phối của lưới",
	["Inspect transmission towers"] = "Kiểm tra cột truyền tải",
	["Repair faulted transformers"] = "Sửa máy biến áp bị lỗi",
	["Report line faults to grid control"] = "Báo lỗi đường dây cho điều khiển lưới",
	["Service company vehicles"] = "Bảo dưỡng xe của công ty",
	["Run depot safety sweeps"] = "Thực hiện kiểm tra an toàn kho xe",
	["Support field crews with equipment"] = "Hỗ trợ đội hiện trường bằng thiết bị",
	["Service wind turbines"] = "Bảo dưỡng tuabin gió",
	["Calibrate solar inverters"] = "Hiệu chỉnh bộ nghịch lưu mặt trời",
	["Inspect hydro units"] = "Kiểm tra tổ máy thủy điện",
	["Analyze grid stability"] = "Phân tích độ ổn định lưới",
	["Coordinate transmission maintenance"] = "Điều phối bảo trì truyền tải",
	["Approve technical operations"] = "Phê duyệt thao tác kỹ thuật",
	["Run grid simulations"] = "Chạy mô phỏng lưới điện",
	["Publish research findings"] = "Công bố kết quả nghiên cứu",
	["Prototype new power technology"] = "Thử nghiệm công nghệ điện mới",

	["Transformer Repair Kit"] = "Bộ sửa máy biến áp",
	["Volt Coffee"] = "Cà phê Volt",
	["Company Hard Hat"] = "Mũ bảo hộ công ty",
	["Insulated Gloves"] = "Găng tay cách điện",
	["Research Notebook"] = "Sổ tay nghiên cứu",
	["Diagnostic Scanner"] = "Máy quét chẩn đoán",
	["Consumable"] = "Tiêu hao",
	["Uniform"] = "Đồng phục",
	["Equipment"] = "Thiết bị",
	["Field kit that repairs the closest faulted substation transformer from anywhere on the map."] = "Bộ dụng cụ sửa máy biến áp trạm gần nhất bị lỗi từ mọi vị trí trên bản đồ.",
	["High caffeine ration. Instantly grants 60 experience."] = "Khẩu phần giàu caffeine. Nhận ngay 60 kinh nghiệm.",
	["Standard issue Electric World safety helmet. A mark of a certified technician."] = "Mũ bảo hộ tiêu chuẩn của Electric World. Dấu hiệu của kỹ thuật viên được chứng nhận.",
	["Class 4 insulated gloves. Increases all job salary payments by 6%."] = "Găng tay cách điện cấp 4. Tăng 6% mọi khoản lương công việc.",
	["Encrypted field notes. Increases mission experience rewards by 8%."] = "Ghi chú hiện trường được mã hóa. Tăng 8% kinh nghiệm thưởng nhiệm vụ.",
	["Portable grid analyzer. Increases mission cash rewards by 10%."] = "Máy phân tích lưới di động. Tăng 10% tiền thưởng nhiệm vụ.",

	["Cadet Hover"] = "Hover Cadet",
	["Grid Ranger"] = "Grid Ranger",
	["Titan Utility"] = "Titan Tiện Ích",
	["Volt GT"] = "Volt GT",
	["Utility"] = "Tiện ích",
	["Field"] = "Hiện trường",
	["Heavy"] = "Hạng nặng",
	["Sport"] = "Thể thao",
	["Reliable company issue hover platform. Slow, stable and easy to handle."] = "Nền tảng hover tiêu chuẩn của công ty. Chậm, ổn định và dễ điều khiển.",
	["Rugged field response hovercraft built for transmission corridor patrols."] = "Hovercraft ứng cứu hiện trường bền bỉ, chuyên tuần tra hành lang truyền tải.",
	["Heavy lift utility platform with reinforced hover pads and a wide service deck."] = "Nền tảng tiện ích nâng hạng nặng với đệm hover gia cố và sàn dịch vụ rộng.",
	["High performance electric hover coupe. Fast, agile and unmistakable on the boulevard."] = "Coupe hover điện hiệu suất cao. Nhanh, linh hoạt và nổi bật trên đại lộ.",

	["Thermal Station"] = "Trạm Nhiệt Điện",
	["Blue River Hydro"] = "Thủy Điện Sông Xanh",
	["Aurora Wind Farm"] = "Trang Trại Gió Aurora",
	["Solaris PV Farm"] = "Trang Trại Mặt Trời Solaris",
	["THERMAL"] = "NHIỆT ĐIỆN",
	["HYDRO"] = "THỦY ĐIỆN",
	["WIND"] = "GIÓ",
	["SOLAR"] = "MẶT TRỜI",

	["Substation Expansion"] = "Mở rộng trạm biến áp",
	["Renewable Initiative"] = "Sáng kiến năng lượng tái tạo",
	["Grid Modernization"] = "Hiện đại hóa lưới điện",
	["Research Grant"] = "Tài trợ nghiên cứu",
	["Fund a second transformer bay and additional switchgear at Substation 07."] = "Tài trợ khoang máy biến áp thứ hai và thiết bị đóng cắt bổ sung tại Trạm Biến Áp 07.",
	["Upgrade inverter firmware and turbine diagnostics across the renewable sites."] = "Nâng cấp firmware bộ nghịch lưu và chẩn đoán tuabin tại các khu năng lượng tái tạo.",
	["Deploy automated frequency response controls and modernize the SCADA network."] = "Triển khai điều khiển tần số tự động và hiện đại hóa mạng SCADA.",
	["Sponsor the Power Systems Lab next generation storage research program."] = "Tài trợ chương trình nghiên cứu lưu trữ thế hệ mới của Phòng Hệ thống Điện.",

	["Transformer Triage"] = "Phân loại máy biến áp",
	["Transmission Line Patrol"] = "Tuần tra đường dây truyền tải",
	["Thermal Startup"] = "Khởi động nhiệt điện",
	["Depot Safety Sweep"] = "Kiểm tra an toàn kho xe",
	["Wind Turbine Service"] = "Bảo dưỡng tuabin gió",
	["Solar Inverter Calibration"] = "Hiệu chỉnh nghịch lưu mặt trời",
	["Grid Stability Analysis"] = "Phân tích ổn định lưới",
	["Hydro Unit Inspection"] = "Kiểm tra tổ máy thủy điện",
	["Transformer Overhaul"] = "Đại tu máy biến áp",
	["Research Uplink"] = "Kết nối nghiên cứu",
	["Renewable Asset Sweep"] = "Kiểm tra tài sản tái tạo",
	["Emergency Response"] = "Ứng phó khẩn cấp",
	["Night Dispatch"] = "Điều phối ban đêm",
	["Restore substation transformer capacity"] = "Khôi phục công suất máy biến áp trạm",
	["Inspect three transmission towers"] = "Kiểm tra ba cột truyền tải",
	["Bring two thermal generating units online"] = "Đưa hai tổ máy nhiệt điện vào vận hành",
	["Inspect two field assets for the depot"] = "Kiểm tra hai thiết bị hiện trường cho kho xe",
	["Service two turbines at Aurora Wind Farm"] = "Bảo dưỡng hai tuabin tại Trang Trại Gió Aurora",
	["Calibrate three solar inverters"] = "Hiệu chỉnh ba bộ nghịch lưu mặt trời",
	["Inspect four towers for the engineering team"] = "Kiểm tra bốn cột điện cho đội kỹ thuật",
	["Inspect both hydro turbine units"] = "Kiểm tra cả hai tổ máy thủy điện",
	["Repair two transformers"] = "Sửa hai máy biến áp",
	["Run three grid simulation sessions"] = "Chạy ba phiên mô phỏng lưới",
	["Calibrate inverters and service a turbine"] = "Hiệu chỉnh nghịch lưu và bảo dưỡng một tuabin",
	["Repair a transformer and inspect two towers"] = "Sửa một máy biến áp và kiểm tra hai cột điện",
	["Cycle three thermal units for the night load"] = "Luân chuyển ba tổ máy nhiệt cho phụ tải ban đêm",
	["Repair a substation transformer"] = "Sửa một máy biến áp trạm biến áp",
	["Inspect transmission towers"] = "Kiểm tra cột truyền tải",
	["Toggle thermal generator units"] = "Bật tắt tổ máy phát nhiệt điện",
	["Inspect field equipment"] = "Kiểm tra thiết bị hiện trường",
	["Service wind turbines"] = "Bảo dưỡng tuabin gió",
	["Calibrate solar inverters"] = "Hiệu chỉnh bộ nghịch lưu mặt trời",
	["Inspect towers for analysis"] = "Kiểm tra cột điện để phân tích",
	["Inspect hydro units"] = "Kiểm tra tổ máy thủy điện",
	["Repair transformers"] = "Sửa máy biến áp",
	["Run research simulations"] = "Chạy mô phỏng nghiên cứu",
	["Service a wind turbine"] = "Bảo dưỡng một tuabin gió",
	["Repair the damaged transformer"] = "Sửa máy biến áp bị hư hại",
	["Inspect storm damaged towers"] = "Kiểm tra cột điện bị bão làm hư hại",
	["Cycle thermal generator units"] = "Luân chuyển tổ máy phát nhiệt điện",

	["Unknown item."] = "Vật phẩm không tồn tại.",
	["Unknown job."] = "Công việc không tồn tại.",
	["Unknown mission."] = "Nhiệm vụ không tồn tại.",
	["Unknown vehicle."] = "Xe không tồn tại.",
	["Unknown generating unit."] = "Tổ máy phát không tồn tại.",
	["Unknown generator plant."] = "Nhà máy phát điện không tồn tại.",
	["Unknown solar site."] = "Cơ sở mặt trời không tồn tại.",
	["Unknown turbine site."] = "Cơ sở tuabin không tồn tại.",
	["Unknown turbine unit."] = "Tổ máy tuabin không tồn tại.",
	["Unknown transformer."] = "Máy biến áp không tồn tại.",
	["Unknown company project."] = "Dự án công ty không tồn tại.",
	["Mission abandoned."] = "Đã từ bỏ nhiệm vụ.",
	["Mission is not active."] = "Nhiệm vụ không còn hoạt động.",
	["Mission already active."] = "Nhiệm vụ đã được nhận.",
	["Mission objectives are not complete."] = "Mục tiêu nhiệm vụ chưa hoàn thành.",
	["No vehicle is deployed."] = "Chưa triển khai xe nào.",
	["Vehicle is not owned."] = "Bạn chưa sở hữu xe này.",
	["Select an owned vehicle first."] = "Hãy chọn một xe bạn sở hữu trước.",
	["Vehicle recalled to the depot."] = "Xe đã được thu hồi về kho.",
	["Active vehicle is already deployed."] = "Xe đang dùng đã được triển khai.",
	["Travel to the Fleet Depot to deploy a vehicle."] = "Hãy đến Kho Đội Xe để triển khai xe.",
	["Vehicle auto-recalled - too far from the driver."] = "Xe tự động thu hồi - quá xa người lái.",
	["Company not found."] = "Không tìm thấy công ty.",
	["Company is full."] = "Công ty đã đủ thành viên.",
	["Company name too short."] = "Tên công ty quá ngắn.",
	["A company with that name already exists."] = "Đã có công ty trùng tên.",
	["You are already in a company."] = "Bạn đã ở trong một công ty.",
	["You are not in a company."] = "Bạn chưa ở trong công ty nào.",
	["Join a company first."] = "Hãy tham gia một công ty trước.",
	["Leave your current company first."] = "Hãy rời công ty hiện tại trước.",
	["Company dissolved."] = "Công ty đã giải tán.",
	["You left the company."] = "Bạn đã rời công ty.",
	["Not enough cash."] = "Không đủ tiền.",
	["Not enough cash for the company registration."] = "Không đủ tiền đăng ký công ty.",
	["Invalid contribution amount."] = "Số tiền đóng góp không hợp lệ.",
	["Invalid project funding amount."] = "Số tiền tài trợ dự án không hợp lệ.",
	["Project already completed."] = "Dự án đã hoàn thành.",
	["Company treasury does not have that much."] = "Quỹ công ty không đủ số tiền đó.",
	["No faulted transformers found."] = "Không tìm thấy máy biến áp bị lỗi.",
	["This unit was just serviced."] = "Tổ máy này vừa được bảo dưỡng.",
	["Inverter calibration on cooldown."] = "Hiệu chỉnh nghịch lưu đang hồi chiêu.",
	["You need a job before clocking in. Open the Jobs app."] = "Bạn cần có việc làm trước khi vào ca. Mở ứng dụng Việc Làm.",
	["You do not have a job."] = "Bạn chưa có việc làm.",
	["You resigned from your position."] = "Bạn đã từ chức.",
	["You do not have that item."] = "Bạn không có vật phẩm đó.",
	["This item is equipped automatically."] = "Vật phẩm này được tự động trang bị.",
	["Giftcode not found."] = "Không tìm thấy mã quà tặng.",
	["Giftcode is no longer active."] = "Mã quà tặng không còn hiệu lực.",
	["Giftcode has expired."] = "Mã quà tặng đã hết hạn.",
	["Giftcode has been fully redeemed."] = "Mã quà tặng đã được dùng hết.",
	["You already redeemed this giftcode."] = "Bạn đã dùng mã quà tặng này rồi.",
	["Please wait before redeeming another giftcode."] = "Vui lòng chờ trước khi dùng mã quà tặng khác.",
	["Invalid giftcode."] = "Mã quà tặng không hợp lệ.",
	["Giftcode system is temporarily unavailable."] = "Hệ thống mã quà tặng tạm thời không khả dụng.",
	["Giftcode could not be redeemed."] = "Không thể sử dụng mã quà tặng.",
	["Giftcode could not be applied. Please contact support."] = "Không thể áp dụng mã quà tặng. Vui lòng liên hệ hỗ trợ.",
	["Profile is not ready yet."] = "Hồ sơ chưa sẵn sàng.",
	["Admin access required."] = "Cần quyền quản trị.",
	["ADMIN ROLE REQUIRED."] = "CẦN QUYỀN QUẢN TRỊ.",
	["You do not have admin access."] = "Bạn không có quyền quản trị.",
	["Invalid giftcode format."] = "Định dạng mã quà tặng không hợp lệ.",
	["That giftcode already exists."] = "Mã quà tặng đó đã tồn tại.",
	["Giftcode needs at least one reward."] = "Mã quà tặng cần ít nhất một phần thưởng.",
	["Giftcode storage is unavailable."] = "Kho lưu mã quà tặng không khả dụng.",
	["Giftcode could not be created."] = "Không thể tạo mã quà tặng.",
	["Player is not online."] = "Người chơi không trực tuyến.",
	["Player profile is not ready."] = "Hồ sơ người chơi chưa sẵn sàng.",
	["Invalid grant amount."] = "Số lượng cấp không hợp lệ.",
	["No reward values were provided."] = "Chưa nhập phần thưởng nào.",
	["Grant exceeds the configured admin limit."] = "Phần thưởng vượt giới hạn quản trị.",
	["Invalid item quantity."] = "Số lượng vật phẩm không hợp lệ.",
	["Invalid use limit."] = "Giới hạn lượt dùng không hợp lệ.",
	["Invalid expiry days."] = "Số ngày hết hạn không hợp lệ.",
	["Reward values must be positive."] = "Giá trị phần thưởng phải dương.",
	["Reward value exceeds the admin limit."] = "Giá trị phần thưởng vượt giới hạn quản trị.",
	["Unknown item id."] = "Mã vật phẩm không tồn tại.",
	["Unknown vehicle id."] = "Mã xe không tồn tại.",
	["UPGRADES"] = "NÂNG CẤP",
	["PERSONAL UPGRADE CENTER"] = "TRUNG TÂM NÂNG CẤP CÁ NHÂN",
	["Permanent improvements for your field career."] = "Cải thiện vĩnh viễn cho sự nghiệp hiện trường của bạn.",
	["SKILL TRACKS"] = "NHÁNH KỸ NĂNG",
	["Permanent bonuses applied to your career."] = "Thưởng vĩnh viễn áp dụng cho sự nghiệp của bạn.",
	["UPGRADE"] = "NÂNG CẤP",
	["MAXED"] = "TỐI ĐA",
	["MAX LEVEL"] = "CẤP TỐI ĐA",
	["NO EXTRA SLOTS"] = "CHƯA CÓ VỊ TRÍ THÊM",
	["Unknown upgrade."] = "Nâng cấp không tồn tại.",
	["Connecting to upgrade network..."] = "Đang kết nối mạng nâng cấp...",
	["Safety Certification"] = "Chứng Chỉ An Toàn",
	["Advanced safety credentials and hazard pay. Increases salary earned while clocked in."] = "Chứng chỉ an toàn nâng cao và phụ cấp nguy hiểm. Tăng lương khi đang trong ca.",
	["Efficiency Training"] = "Huấn Luyện Hiệu Suất",
	["Structured simulations and field drills. Increases experience earned from all sources."] = "Mô phỏng bài bản và thực hành hiện trường. Tăng kinh nghiệm nhận được từ mọi nguồn.",
	["Field Negotiation"] = "Đàm Phán Hiện Trường",
	["Contract negotiation skills. Increases cash rewards from missions."] = "Kỹ năng đàm phán hợp đồng. Tăng tiền thưởng từ nhiệm vụ.",
	["Mobility Rig"] = "Bộ Trợ Lực Di Chuyển",
	["Lightweight exosuit tuning. Increases your walking speed."] = "Tinh chỉnh bộ xương trợ lực nhẹ. Tăng tốc độ di chuyển.",
	["Mission Logistics"] = "Hậu Cần Nhiệm Vụ",
	["Better dispatch planning. Adds extra active mission slots."] = "Lập kế hoạch điều phối tốt hơn. Thêm vị trí nhiệm vụ đang làm."
}

local PATTERNS = {}

local function addPattern(pattern, handler)
	table.insert(PATTERNS, {
		pattern = pattern,
		handler = handler
	})
end

local function resolveLanguage(value)
	if value == "vi" or value == "en" then
		return value
	end
	local success, localeId = pcall(function()
		return LocalizationService.RobloxLocaleId
	end)
	if success and type(localeId) == "string" and string.sub(string.lower(localeId), 1, 2) == "vi" then
		return "vi"
	end
	return "en"
end

function Locale.tr(text)
	if type(text) ~= "string" or text == "" or currentLanguage ~= "vi" then
		return text
	end
	local exact = EXACT[text]
	if exact then
		return exact
	end
	for _, entry in ipairs(PATTERNS) do
		local captures = { string.match(text, entry.pattern) }
		if captures[1] ~= nil then
			local success, result = pcall(entry.handler, table.unpack(captures))
			if success and type(result) == "string" then
				return result
			end
		end
	end
	return text
end

function Locale.getLanguage()
	return currentLanguage
end

function Locale.setLanguage(value)
	local resolved = resolveLanguage(value)
	if resolved == currentLanguage then
		return
	end
	currentLanguage = resolved
	for _, listener in ipairs(listeners) do
		task.spawn(function()
			local success, err = pcall(listener, currentLanguage)
			if not success then
				warn("[ElectricWorld] Locale listener error: " .. tostring(err))
			end
		end)
	end
end

function Locale.subscribe(listener)
	table.insert(listeners, listener)
	return function()
		for index, existing in ipairs(listeners) do
			if existing == listener then
				table.remove(listeners, index)
				break
			end
		end
	end
end

function Locale.languageName(value)
	if value == "vi" then
		return "TIẾNG VIỆT"
	end
	return "ENGLISH"
end

addPattern("^%- (.+)$", function(text)
	return "- " .. Locale.tr(text)
end)

addPattern("^Open (.+)$", function(text)
	return "MỞ " .. Locale.tr(text)
end)

addPattern("^CURRENT: (.+)$", function(text)
	return "HIỆN TẠI: " .. Locale.tr(text)
end)

addPattern("^ON DUTY // (.+)$", function(text)
	return "ĐANG TRỰC // " .. Locale.tr(text)
end)

addPattern("^(%d+) REP$", function(count)
	return count .. " UY TÍN"
end)

addPattern("^(%d+) ACTIVE MISSIONS$", function(count)
	return count .. " NHIỆM VỤ ĐANG LÀM"
end)

addPattern("^(%d+) OF (%d+) SLOTS IN USE$", function(count, total)
	return count .. " / " .. total .. " VỊ TRÍ ĐANG DÙNG"
end)

addPattern("^LEVEL (%d+)$", function(level)
	return "CẤP " .. level
end)

addPattern("^LEVEL (%d+) REQUIRED$", function(level)
	return "CẦN CẤP " .. level
end)

addPattern("^REQUIRES LEVEL (%d+)$", function(level)
	return "CẦN CẤP " .. level
end)

addPattern("^REQUIRES (.+)$", function(requirement)
	return "CẦN " .. Locale.tr(requirement)
end)

addPattern("^COOLDOWN (.+)$", function(time)
	return "HỒI CHIÊU " .. time
end)

addPattern("^%$(%d+) / MIN$", function(pay)
	return "$" .. pay .. " / PHÚT"
end)

addPattern("^LOAD (%d+) MW / GEN (%d+) MW$", function(load, generation)
	return "TẢI " .. load .. " MW / PHÁT " .. generation .. " MW"
end)

addPattern("^RESERVE ([%+%-]?%d+) MW$", function(reserve)
	return "DỰ PHÒNG " .. reserve .. " MW"
end)

addPattern("^WIND FACTOR (%d+)%%  |  SOLAR FACTOR (%d+)%%$", function(wind, solar)
	return "GIÓ " .. wind .. "%%  |  MẶT TRỜI " .. solar .. "%%"
end)

addPattern("^DEMAND (%d+) MW  |  GENERATION ([%d%.]+) MW  |  DELIVERED ([%d%.]+) MW$", function(demand, generation, delivered)
	return "NHU CẦU " .. demand .. " MW  |  PHÁT " .. generation .. " MW  |  CẤP " .. delivered .. " MW"
end)

addPattern("^(%d+)/(%d+) UNITS ONLINE  |  FACTOR (%d+)%%  |  CAPACITY ([%d%.]+) MW$", function(online, total, factor, capacity)
	return online .. "/" .. total .. " TỔ MÁY TRỰC TUYẾN  |  HỆ SỐ " .. factor .. "%%  |  CÔNG SUẤT " .. capacity .. " MW"
end)

addPattern("^TRANSFORMER (.+)$", function(transformerId)
	return "MÁY BIẾN ÁP " .. transformerId
end)

addPattern("^TOP SPEED (%d+)  |  TURN ([%d%.]+)$", function(speed, turn)
	return "TỐC ĐỘ " .. speed .. "  |  QUAY " .. turn
end)

addPattern("^TOP SPEED (%d+)  |  CLASS (.+)$", function(speed, class)
	return "TỐC ĐỘ " .. speed .. "  |  LOẠI " .. Locale.tr(class)
end)

addPattern("^OWNED x(%d+)$", function(count)
	return "ĐÃ CÓ x" .. count
end)

addPattern("^FUND (%d+)$", function(amount)
	return "GÓP " .. amount
end)

addPattern("^FUNDED (%S+) OF (%S+)  |  REWARD (%S+) %+ (%d+) XP$", function(funded, required, reward, xp)
	return "ĐÃ GÓP " .. funded .. " / " .. required .. "  |  THƯỞNG " .. reward .. " + " .. xp .. " XP"
end)

addPattern("^TREASURY (%S+)   |   REPUTATION (%d+)   |   MEMBERS (%d+)/(%d+)$", function(treasury, reputation, members, maxMembers)
	return "QUỸ " .. treasury .. "   |   UY TÍN " .. reputation .. "   |   THÀNH VIÊN " .. members .. "/" .. maxMembers
end)

addPattern("^(%d+) registered operators$", function(count)
	return count .. " nhân viên đã đăng ký"
end)

addPattern("^FOUND COMPANY  %-  (.+)$", function(amount)
	return "THÀNH LẬP CÔNG TY  -  " .. amount
end)

addPattern("^WELCOME TO (.+) %- open your phone to get started%.$", function(gameName)
	return "CHÀO MỪNG ĐẾN " .. gameName .. " - mở điện thoại để bắt đầu."
end)

addPattern("^HIRED %- (.+)$", function(jobName)
	return "ĐÃ NHẬN VIỆC - " .. Locale.tr(jobName)
end)

addPattern("^CLOCKED IN %- (.+)$", function(jobName)
	return "ĐÃ VÀO CA - " .. Locale.tr(jobName)
end)

addPattern("^CLOCKED OUT %- shift length (%d+):(%d+)$", function(hours, minutes)
	return "ĐÃ TAN CA - thời gian ca " .. hours .. ":" .. minutes
end)

addPattern("^SALARY %+%$(%d+)$", function(amount)
	return "LƯƠNG +$" .. amount
end)

addPattern("^MISSION ACCEPTED %- (.+)$", function(title)
	return "ĐÃ NHẬN NHIỆM VỤ - " .. Locale.tr(title)
end)

addPattern("^MISSION COMPLETE %- (.+)$", function(title)
	return "HOÀN THÀNH NHIỆM VỤ - " .. Locale.tr(title)
end)

addPattern("^(.+) READY TO CLAIM %- open the Missions app%.$", function(title)
	return Locale.tr(title) .. " SẴN SÀNG NHẬN - mở ứng dụng Nhiệm vụ."
end)

addPattern("^LEVEL (%d+) REACHED %- (.+)$", function(level, title)
	return "ĐẠT CẤP " .. level .. " - " .. Locale.tr(title)
end)

addPattern("^COMPANY FOUNDED %- (.+)$", function(name)
	return "THÀNH LẬP CÔNG TY - " .. name
end)

addPattern("^JOINED (.+)$", function(name)
	return "ĐÃ THAM GIA " .. name
end)

addPattern("^CONTRIBUTED %$(%d+) to the company treasury%.$", function(amount)
	return "ĐÃ GÓP $" .. amount .. " VÀO QUỸ CÔNG TY."
end)

addPattern("^COMPANY PROJECT COMPLETE %- (.+)$", function(name)
	return "DỰ ÁN CÔNG TY HOÀN THÀNH - " .. Locale.tr(name)
end)

addPattern("^ADMIN GRANT %- (.+)$", function(summary)
	return "QUẢN TRỊ CẤP - " .. summary
end)

addPattern("^GIFTCODE (.+) REDEEMED %- (.+)$", function(code, rewards)
	return "MÃ QUÀ TẶNG " .. code .. " ĐÃ DÙNG - " .. rewards
end)

addPattern("^ANNOUNCEMENT // (.+)$", function(message)
	return "THÔNG BÁO // " .. message
end)

addPattern("^(.+) DEPLOYED %- sit in the driver seat to drive%.$", function(vehicleName)
	return Locale.tr(vehicleName) .. " ĐÃ TRIỂN KHAI - ngồi vào ghế lái để điều khiển."
end)

addPattern("^(.+) set as active vehicle%.$", function(vehicleName)
	return "Đã đặt " .. Locale.tr(vehicleName) .. " làm xe chính."
end)

addPattern("^(.+) requires level (%d+)%.$", function(name, level)
	return Locale.tr(name) .. " cần cấp " .. level .. "."
end)

addPattern("^You already own the (.+)%.$", function(name)
	return "Bạn đã sở hữu " .. Locale.tr(name) .. "."
end)

addPattern("^You already own (.+)%.$", function(name)
	return "Bạn đã sở hữu " .. Locale.tr(name) .. "."
end)

addPattern("^Not enough cash for the (.+)%.$", function(name)
	return "Không đủ tiền mua " .. Locale.tr(name) .. "."
end)

addPattern("^Not enough cash for (.+)%.$", function(name)
	return "Không đủ tiền mua " .. Locale.tr(name) .. "."
end)

addPattern("^PURCHASED (.+) for %$(%d+)$", function(name, price)
	return "ĐÃ MUA " .. Locale.tr(name) .. " VỚI $" .. price
end)

addPattern("^(.+) is equipped automatically%.$", function(name)
	return Locale.tr(name) .. " được tự động trang bị."
end)

addPattern("^You do not have (.+)%.$", function(name)
	return "Bạn không có " .. Locale.tr(name) .. "."
end)

addPattern("^Mission cooldown: (.+)$", function(time)
	return "Hồi chiêu nhiệm vụ: " .. time
end)

addPattern("^Mission log full %((%d+)/(%d+)%)%.$", function(current, max)
	return "Nhật ký nhiệm vụ đầy (" .. current .. "/" .. max .. ")."
end)

addPattern("^Requires level (%d+)%.$", function(level)
	return "Cần cấp " .. level .. "."
end)

addPattern("^Requires the (.+)%.$", function(name)
	return "Cần " .. Locale.tr(name) .. "."
end)

addPattern("^TRANSFORMER (.+) REPAIRED %- grid capacity restored%.$", function(transformerId)
	return "ĐÃ SỬA MÁY BIẾN ÁP " .. transformerId .. " - khôi phục công suất lưới."
end)

addPattern("^TOWER #(%d+) INSPECTED %- (.+)$", function(towerId, detail)
	return "ĐÃ KIỂM TRA CỘT #" .. towerId .. " - " .. detail
end)

addPattern("^TOTAL UPGRADE LEVELS (%d+) / (%d+)$", function(level, maxLevel)
	return "TỔNG CẤP NÂNG CẤP " .. level .. " / " .. maxLevel
end)

addPattern("^LV (%d+) / (%d+)$", function(level, maxLevel)
	return "CẤP " .. level .. " / " .. maxLevel
end)

addPattern("^%+(%d+)%% SALARY$", function(percent)
	return "+" .. percent .. "% LƯƠNG"
end)

addPattern("^%+(%d+)%% XP$", function(percent)
	return "+" .. percent .. "% KINH NGHIỆM"
end)

addPattern("^%+(%d+)%% MISSION CASH$", function(percent)
	return "+" .. percent .. "% TIỀN NHIỆM VỤ"
end)

addPattern("^%+(%d+%.?%d*) WALK SPEED$", function(speed)
	return "+" .. speed .. " TỐC ĐỘ DI CHUYỂN"
end)

addPattern("^%+(%d+) MISSION SLOTS?$", function(count)
	return "+" .. count .. " VỊ TRÍ NHIỆM VỤ"
end)

addPattern("^NEXT: (.+)$", function(text)
	return "TIẾP THEO: " .. Locale.tr(text)
end)

addPattern("^UPGRADED (.+) TO LEVEL (%d+)$", function(name, level)
	return "ĐÃ NÂNG CẤP " .. Locale.tr(name) .. " LÊN CẤP " .. level
end)

addPattern("^(.+) is already at max level%.$", function(name)
	return Locale.tr(name) .. " đã đạt cấp tối đa."
end)

currentLanguage = resolveLanguage("auto")

return Locale
