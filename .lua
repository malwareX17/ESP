local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Custom Theme Color
local THEME_COLOR = Color3.fromRGB(255, 105, 180) 

local function CreateESP(TargetPlayer)
    -- Main Box
    local Box = Drawing.new("Square")
    Box.Visible = false
    Box.Thickness = 1
    Box.Filled = false
    Box.Color = THEME_COLOR
    
    -- Health Bar Background
    local HealthBarBG = Drawing.new("Square")
    HealthBarBG.Visible = false
    HealthBarBG.Thickness = 1
    HealthBarBG.Filled = true
    HealthBarBG.Color = Color3.fromRGB(0, 0, 0)
    HealthBarBG.Transparency = 0.5

    -- Dynamic Health Bar
    local HealthBar = Drawing.new("Square")
    HealthBar.Visible = false
    HealthBar.Thickness = 1
    HealthBar.Filled = true

    -- Name Label
    local Name = Drawing.new("Text")
    Name.Visible = false
    Name.Size = 16
    Name.Center = true
    Name.Outline = true
    Name.Font = 2
    Name.Color = THEME_COLOR

    local function Update()
        local Connection
        Connection = RS.RenderStepped:Connect(function()
            local Char = TargetPlayer.Character
            local Hum = Char and Char:FindFirstChild("Humanoid")
            local Root = Char and Char:FindFirstChild("HumanoidRootPart")
            
            if Char and Hum and Root then
                local RootPos, OnScreen = Camera:WorldToViewportPoint(Root.Position)
                
                if OnScreen then
                    local Distance = (Camera.CFrame.Position - Root.Position).Magnitude
                    local BoxWidth = 2500 / Distance
                    local BoxHeight = 3500 / Distance
                    local BoxPos = Vector2.new(RootPos.X - BoxWidth / 2, RootPos.Y - BoxHeight / 2)
                    
                    -- Update Main Box
                    Box.Visible = true
                    Box.Size = Vector2.new(BoxWidth, BoxHeight)
                    Box.Position = BoxPos
                    
                    -- Health Calculation
                    local HealthPercent = math.clamp(Hum.Health / Hum.MaxHealth, 0, 1)
                    -- Color Interpolation (Red at 0, Green at 1)
                    local HealthColor = Color3.fromHSV(HealthPercent * 0.3, 1, 1) 
                    
                    -- Update Health Bar
                    local BarWidth = 2
                    local BarOffset = 5
                    
                    HealthBarBG.Visible = true
                    HealthBarBG.Size = Vector2.new(BarWidth, BoxHeight)
                    HealthBarBG.Position = Vector2.new(BoxPos.X - BarOffset, BoxPos.Y)
                    
                    HealthBar.Visible = true
                    HealthBar.Color = HealthColor
                    HealthBar.Size = Vector2.new(BarWidth, BoxHeight * HealthPercent)
                    HealthBar.Position = Vector2.new(BoxPos.X - BarOffset, BoxPos.Y + (BoxHeight * (1 - HealthPercent)))
                    
                    -- Update Name
                    Name.Visible = true
                    Name.Text = TargetPlayer.Name
                    Name.Position = Vector2.new(RootPos.X, BoxPos.Y - 20)
                else
                    Box.Visible = false
                    HealthBar.Visible = false
                    HealthBarBG.Visible = false
                    Name.Visible = false
                end
            else
                Box.Visible = false
                HealthBar.Visible = false
                HealthBarBG.Visible = false
                Name.Visible = false
                
                if not TargetPlayer.Parent then
                    Box:Remove()
                    HealthBar:Remove()
                    HealthBarBG:Remove()
                    Name:Remove()
                    Connection:Disconnect()
                end
            end
        end)
    end
    coroutine.wrap(Update)()
end

for _, p in pairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then CreateESP(p) end
end

Players.PlayerAdded:Connect(function(p)
    CreateESP(p)
end)
