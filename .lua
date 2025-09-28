if getgenv().Watermark then
    getgenv().Watermark:Destroy()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local UIS = game:GetService("UserInputService")

local executorName =
    (type(identifyexecutor) == "function" and identifyexecutor():match("^[^%s]+")) or "Unknown Executor"

local gui = Instance.new("ScreenGui", game:GetService("CoreGui"))
gui.Name = "DraggableWatermark"
gui.ResetOnSpawn = false

local label = Instance.new("TextLabel", gui)
label.Name, label.BackgroundColor3, label.BorderSizePixel = "Watermark", Color3.fromRGB(30, 30, 30), 0
label.Position, label.AnchorPoint, label.Font, label.TextSize, label.RichText =
    UDim2.new(0.5, 0, 0, 10),
    Vector2.new(0.5, 0),
    Enum.Font.Code,
    14,
    true
label.TextColor3, label.TextStrokeTransparency, label.ZIndex = Color3.fromRGB(255, 255, 255), 0, 2

Instance.new("UIPadding", label).PaddingBottom = UDim.new(0, 2)

local outline = Instance.new("Frame", label)
outline.Name, outline.Size, outline.Position, outline.BackgroundColor3, outline.BorderSizePixel, outline.ZIndex =
    "Outline",
    UDim2.new(1, 2, 1, 4),
    UDim2.new(0, -1, 0, -1),
    Color3.fromRGB(255, 255, 255),
    0,
    1
local bg = Instance.new("Frame", outline)
bg.Name, bg.Size, bg.Position, bg.BackgroundColor3, bg.BorderSizePixel, bg.ZIndex =
    "OutlineBackground",
    UDim2.new(1, 2, 1, 2),
    UDim2.new(0, -1, 0, -1),
    Color3.fromRGB(45, 45, 45),
    0,
    0

local gradient = Instance.new("UIGradient", outline)
gradient.Color = ColorSequence.new(Color3.fromRGB(255, 145, 232), Color3.fromRGB(120, 0, 200))

local dragging, dragInput, dragStart, startPos = false
local function updateInput(input)
    local delta = input.Position - dragStart
    label.Position =
        UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

label.InputBegan:Connect(
    function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging, dragStart, startPos = true, input.Position, label.Position
            input.Changed:Connect(
                function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end
            )
        end
    end
)

label.InputChanged:Connect(
    function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end
)
UIS.InputChanged:Connect(
    function(input)
        if input == dragInput and dragging then
            updateInput(input)
        end
    end
)

task.spawn(
    function()
        while label.Parent do
            local lp, pc, mp, t, d, fps, ping =
                Players.LocalPlayer.Name,
                #Players:GetPlayers(),
                Players.MaxPlayers,
                os.date("%H:%M:%S"),
                os.date("%b %d"),
                math.floor(1 / RunService.RenderStepped:Wait()),
                math.floor(Players.LocalPlayer:GetNetworkPing() * 1000)
            local txt =
                string.format(
                "%s | %s | %d/%d players | %s | %s | FPS: %d | %dms",
                lp,
                executorName,
                pc,
                mp,
                t,
                d,
                fps,
                ping
            )
            label.Text = txt
            label.Size =
                UDim2.new(0, TextService:GetTextSize(txt, 14, Enum.Font.Code, Vector2.new(1000, 1000)).X + 16, 0, 20)
            task.wait(1)
        end
    end
)

task.spawn(
    function()
        local rot = 0
        while label.Parent do
            rot = (rot + 1) % 360
            gradient.Rotation = rot
            task.wait(0.03)
        end
    end
)

getgenv().Watermark = gui
