local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local function GetRGB()
    return Color3.fromHSV(tick() % 5 / 5, 1, 1)
end

local function CreateESP(TargetPlayer)
    local Box = Drawing.new("Square")
    Box.Visible = false
    Box.Thickness = 1
    Box.Filled = false
    
    local Name = Drawing.new("Text")
    Name.Visible = false
    Name.Size = 16
    Name.Center = true
    Name.Outline = true
    Name.Font = 2 

    local function Update()
        local Connection
        Connection = RS.RenderStepped:Connect(function()
            if TargetPlayer.Character and TargetPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local Root = TargetPlayer.Character.HumanoidRootPart
                local Head = TargetPlayer.Character:FindFirstChild("Head")
                
                local RootPos, OnScreen = Camera:WorldToViewportPoint(Root.Position)
                
                if OnScreen then
    
                    local Color = GetRGB()

                    local Distance = (Camera.CFrame.p - Root.Position).Magnitude
                    local Scale = (1 / Distance) * 1000
                    
                    Box.Visible = true
                    Box.Size = Vector2.new(2500 / Distance, 3500 / Distance) 
                    Box.Position = Vector2.new(RootPos.X - Box.Size.X / 2, RootPos.Y - Box.Size.Y / 2)
                    Box.Color = Color
                    
                    if Head then
                        local HeadPos = Camera:WorldToViewportPoint(Head.Position)
                        Name.Visible = true
                        Name.Text = TargetPlayer.Name
                        Name.Position = Vector2.new(HeadPos.X, HeadPos.Y - (Box.Size.Y / 2) - 20)
                        Name.Color = Color
                    end
                else
                    Box.Visible = false
                    Name.Visible = false
                end
            else
                Box.Visible = false
                Name.Visible = false
                if not TargetPlayer.Parent then
                    Box:Remove()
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
