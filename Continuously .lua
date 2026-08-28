local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local FILE_NAME = "Continuously_MacroData.json"
local macroData = {}
local isRecording = false
local startTime = 0

-- ฟังก์ชันบันทึกและโหลดข้อมูลลงเครื่อง (ใช้ระบบไฟล์ของ Delta)
local function saveMacro()
    if writefile then
        writefile(FILE_NAME, HttpService:JSONEncode(macroData))
    end
end

local function loadMacro()
    if readfile and isfile and isfile(FILE_NAME) then
        local success, result = pcall(function()
            return HttpService:JSONDecode(readfile(FILE_NAME))
        end)
        if success and result then
            macroData = result
        end
    end
end

loadMacro()

-- สร้าง UI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ContinuouslyMenu"
ScreenGui.Parent = game.CoreGui

-- ปุ่ม Toggle เปิด/ปิด (สีดำ ขอบสว่าง)
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Parent = ScreenGui
ToggleBtn.Position = UDim2.new(0.05, 0, 0.15, 0)
ToggleBtn.Size = UDim2.new(0, 130, 0, 40)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.Text = "Continuously"
ToggleBtn.Font = Enum.Font.SourceSansBold
ToggleBtn.TextSize = 16
ToggleBtn.Active = true
ToggleBtn.Draggable = true

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 8)
ToggleCorner.Parent = ToggleBtn

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = Color3.fromRGB(60, 60, 60)
ToggleStroke.Thickness = 1.5
ToggleStroke.Parent = ToggleBtn

-- กรอบเมนูหลัก (สีดำ อ่านง่าย)
local MainFrame = Instance.new("Frame")
MainFrame.Parent = ScreenGui
MainFrame.Position = UDim2.new(0.3, 0, 0.25, 0)
MainFrame.Size = UDim2.new(0, 240, 0, 210)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.Active = true
MainFrame.Draggable = true

local FrameCorner = Instance.new("UICorner")
FrameCorner.CornerRadius = UDim.new(0, 10)
FrameCorner.Parent = MainFrame

local FrameStroke = Instance.new("UIStroke")
FrameStroke.Color = Color3.fromRGB(50, 50, 50)
FrameStroke.Thickness = 2
FrameStroke.Parent = MainFrame

-- หัวข้อ
Title = Instance.new("TextLabel")
Title.Parent = MainFrame
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Text = "Continuously Hub"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 18
Title.BackgroundTransparency = 1

-- ปุ่มโหมด 1: อัด / หยุดอัด มาโคร
local RecordBtn = Instance.new("TextButton")
RecordBtn.Parent = MainFrame
RecordBtn.Position = UDim2.new(0.1, 0, 0.25, 0)
RecordBtn.Size = UDim2.new(0.8, 0, 0, 35)
RecordBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
RecordBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
RecordBtn.Text = "Record Macro: OFF"
RecordBtn.Font = Enum.Font.SourceSansSemibold
RecordBtn.TextSize = 14

local RecCorner = Instance.new("UICorner")
RecCorner.CornerRadius = UDim.new(0, 6)
RecCorner.Parent = RecordBtn

-- ปุ่มเล่นมาโครที่บันทึกไว้
local PlayBtn = Instance.new("TextButton")
PlayBtn.Parent = MainFrame
PlayBtn.Position = UDim2.new(0.1, 0, 0.45, 0)
PlayBtn.Size = UDim2.new(0.8, 0, 0, 35)
PlayBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
PlayBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
PlayBtn.Text = "Play Macro (" .. #macroData .. " keys)"
PlayBtn.Font = Enum.Font.SourceSansSemibold
PlayBtn.TextSize = 14

local PlayCorner = Instance.new("UICorner")
PlayCorner.CornerRadius = UDim.new(0, 6)
PlayCorner.Parent = PlayBtn

-- ปุ่มโหมด 2: ลบมาโครที่จำไว้
local ClearBtn = Instance.new("TextButton")
ClearBtn.Parent = MainFrame
ClearBtn.Position = UDim2.new(0.1, 0, 0.65, 0)
ClearBtn.Size = UDim2.new(0.8, 0, 0, 35)
ClearBtn.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
ClearBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ClearBtn.Text = "Clear Saved Macro"
ClearBtn.Font = Enum.Font.SourceSansSemibold
ClearBtn.TextSize = 14

local ClearCorner = Instance.new("UICorner")
ClearCorner.CornerRadius = UDim.new(0, 6)
ClearCorner.Parent = ClearBtn

-- เปิด/ปิด หน้าต่างเมนู
ToggleBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

-- ระบบบันทึกการกดคีย์บอร์ด
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if isRecording and not gameProcessed and input.UserInputType == Enum.UserInputType.Keyboard then
        local delayTime = tick() - startTime
        table.insert(macroData, {key = input.KeyCode.Name, delay = delayTime})
        startTime = tick()
        PlayBtn.Text = "Play Macro (" .. #macroData .. " keys)"
    end
end)

-- สวิตช์ปุ่มอัดมาโคร (โหมด 1)
RecordBtn.MouseButton1Click:Connect(function()
    isRecording = not isRecording
    if isRecording then
        macroData = {} -- ล้างค่าเก่าเพื่อเริ่มอัดใหม่
        startTime = tick()
        RecordBtn.Text = "Recording... (Click to Stop)"
        RecordBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
    else
        saveMacro()
        RecordBtn.Text = "Record Macro: OFF"
        RecordBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        PlayBtn.Text = "Play Macro (" .. #macroData .. " keys)"
    end
end)

-- ระบบเล่นมาโครซ้ำ
PlayBtn.MouseButton1Click:Connect(function()
    if #macroData == 0 then return end
    task.spawn(function()
        for _, action in ipairs(macroData) do
            task.wait(action.delay)
            local keyCode = Enum.KeyCode[action.key]
            if keyCode then
                game:GetService("VirtualInputManager"):SendKeyEvent(true, keyCode, false, game)
                task.wait(0.05)
                game:GetService("VirtualInputManager"):SendKeyEvent(false, keyCode, false, game)
            end
        end
    end)
end)

-- ระบบลบข้อมูลมาโคร (โหมด 2)
ClearBtn.MouseButton1Click:Connect(function()
    macroData = {}
    saveMacro()
    PlayBtn.Text = "Play Macro (0 keys)"
    ClearBtn.Text = "Macro Cleared!"
    task.wait(1)
    ClearBtn.Text = "Clear Saved Macro"
end)
