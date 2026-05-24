local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local WindUI

-- Cargar WindUI
do
    local ok, result = pcall(function()
        return require("./src/Init")
    end)
    if ok then
        WindUI = result
    else
        WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))()
    end
end

-- Ventana principal
local Window = WindUI:CreateWindow({
    Title = "Water Hub | BlockSpin",
    Author = "By: AdamABJ",
    Folder = "WaterHub_BlockSpin",
    Icon = "solar:water-drops-bold-duotone",
    NewElements = true,
    HideSearchBar = false,
    OpenButton = {
        Title = "Open Water Hub",
        CornerRadius = UDim.new(1, 0),
        StrokeThickness = 2,
        Enabled = true,
        Draggable = true,
        OnlyMobile = false,
        Scale = 0.5,
        Color = ColorSequence.new(
            Color3.fromHex("#00F2FE"),
            Color3.fromHex("#4FACFE")
        ),
    },
    Topbar = {
        Height = 44,
        ButtonsType = "Mac",
    },
})

Window:Tag({
    Title = "v" .. (WindUI.Version or "1.0"),
    Icon = "github",
    Color = Color3.fromHex("#1c1c1c"),
    Border = true,
})

-- ============================================
-- FUNCIONES REALES PARA BLOCKSPIN
-- ============================================

-- Obtener dinero REAL del juego
local function GetRealMoney()
    local cash = 0
    local bank = 0
    
    -- Método 1: Atributos del jugador
    cash = LocalPlayer:GetAttribute("Cash") or 0
    bank = LocalPlayer:GetAttribute("Bank") or 0
    
    -- Método 2: Leaderstats
    if cash == 0 then
        local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
        if leaderstats then
            local cashStat = leaderstats:FindFirstChild("Cash") or leaderstats:FindFirstChild("Money")
            local bankStat = leaderstats:FindFirstChild("Bank") or leaderstats:FindFirstChild("BankMoney")
            cash = cashStat and cashStat.Value or 0
            bank = bankStat and bankStat.Value or 0
        end
    end
    
    -- Método 3: DataStore
    if cash == 0 then
        local dataStore = LocalPlayer:FindFirstChild("DataStore")
        if dataStore then
            cash = dataStore:GetAttribute("Cash") or 0
            bank = dataStore:GetAttribute("Bank") or 0
        end
    end
    
    return cash, bank
end

-- Obtener enemigo más cercano
local function GetClosestEnemy()
    local character = LocalPlayer.Character
    if not character then return nil end
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return nil end
    
    local closest = nil
    local shortestDist = 200
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local enemyRoot = player.Character.HumanoidRootPart
            local dist = (rootPart.Position - enemyRoot.Position).Magnitude
            if dist < shortestDist then
                shortestDist = dist
                closest = player
            end
        end
    end
    return closest
end

-- Variables globales
local infiniteJump = false
local speedAmount = 50
local originalSpeed = 16
local silentAimActive = false
local fovRadius = 200
local autoHealActive = false
local autoHealHP = 70
local autoHitActive = false
local triggerBotActive = false
local antiAimActive = false
local noRecoilActive = false
local noSpreadActive = false
local nameEspActive = false
local healthEspActive = false
local weaponEspActive = false
local itemEspActive = false
local freecamActive = false
local freecamPart = nil
local originalCameraCFrame = nil

-- ============================================
-- PESTAÑA: GENERAL
-- ============================================
local GeneralTab = Window:Tab({ Title = "General", Icon = "solar:user-bold-duotone", Border = true })
local GeneralSection = GeneralTab:Section({ Title = "Player Options", Box = true, BoxBorder = true, Opened = true })
local GeneralGroup = GeneralTab:Group()

GeneralGroup:Toggle({
    Flag = "Invisible", Title = "Invisible", Value = false,
    Callback = function(v)
        local character = LocalPlayer.Character
        if character then
            character:SetAttribute("Invisible", v)
        end
    end
})

GeneralGroup:Space()

GeneralGroup:Toggle({
    Flag = "EnableJump", Title = "Enable Jump", Value = false,
    Callback = function(v)
        local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, v)
        end
    end
})

GeneralGroup:Space()

GeneralGroup:Dropdown({
    Flag = "JumpMode", Title = "Jump Mode", Values = { "Fly Jump", "Normal Jump", "Infinite Jump" }, Value = "Infinite Jump",
    Callback = function(v)
        if v == "Infinite Jump" then
            infiniteJump = true
        else
            infiniteJump = false
        end
    end
})

GeneralGroup:Space()

GeneralGroup:Toggle({
    Flag = "InfinityStamina", Title = "Infinity Stamina", Value = false,
    Callback = function(v)
        local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid:SetAttribute("Stamina", v and math.huge or 100)
        end
    end
})

GeneralGroup:Space()

GeneralGroup:Toggle({
    Flag = "SpeedHack", Title = "Speed Hack", Value = false,
    Callback = function(v)
        local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
        if humanoid then
            if v then
                originalSpeed = humanoid.WalkSpeed
                humanoid.WalkSpeed = speedAmount
            else
                humanoid.WalkSpeed = originalSpeed
            end
        end
    end
})

GeneralGroup:Space()

GeneralGroup:Slider({
    Flag = "SpeedAmount", Title = "Speed Amount", IsTooltip = true, Step = 1, Value = { Min = 16, Max = 300, Default = 50 },
    Callback = function(v)
        speedAmount = v
        if GeneralGroup:GetValue("SpeedHack") then
            local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.WalkSpeed = v
            end
        end
    end
})

GeneralGroup:Space()

GeneralGroup:Toggle({
    Flag = "HideName", Title = "Hide Name", Value = false,
    Callback = function(v)
        LocalPlayer:SetAttribute("HideName", v)
    end
})

GeneralGroup:Space()

GeneralGroup:Toggle({
    Flag = "PickupItems", Title = "Pickup Items", Value = false,
    Callback = function(v)
        LocalPlayer:SetAttribute("AutoPickup", v)
    end
})

-- ============================================
-- PESTAÑA: COMBAT
-- ============================================
local CombatTab = Window:Tab({ Title = "Combat", Icon = "solar:swords-bold-duotone", Border = true })
local CombatSec = CombatTab:Section({ Title = "Combat:", Box = true, BoxBorder = true, Opened = true })
local CombatGroup = CombatTab:Group()

CombatGroup:Toggle({
    Flag = "SilentAim", Title = "Silent Aim", Value = false,
    Callback = function(v)
        silentAimActive = v
        if v then
            local connection
            connection = RunService.RenderStepped:Connect(function()
                if not silentAimActive then connection:Disconnect() return end
                local enemy = GetClosestEnemy()
                if enemy and enemy.Character then
                    local aimPart = enemy.Character:FindFirstChild(CombatGroup:GetValue("AimPart") or "Head")
                    if aimPart then
                        LocalPlayer:SetAttribute("AimTarget", enemy)
                    end
                end
            end)
        end
    end
})

CombatGroup:Space()

CombatGroup:Toggle({
    Flag = "ShowFOV", Title = "Show FOV", Value = false,
    Callback = function(v)
        if v then
            -- Crear círculo FOV en pantalla
            local fovCircle = Instance.new("Frame")
            fovCircle.Name = "FOVCircle"
            fovCircle.Size = UDim2.new(0, fovRadius * 2, 0, fovRadius * 2)
            fovCircle.Position = UDim2.new(0.5, -fovRadius, 0.5, -fovRadius)
            fovCircle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            fovCircle.BackgroundTransparency = 0.9
            fovCircle.BorderSizePixel = 2
            fovCircle.BorderColor3 = Color3.fromRGB(255, 0, 0)
            fovCircle.Parent = CoreGui
        else
            local fovCircle = CoreGui:FindFirstChild("FOVCircle")
            if fovCircle then fovCircle:Destroy() end
        end
    end
})

CombatGroup:Space()

CombatGroup:Slider({
    Flag = "FOV", Title = "FOV:", IsTooltip = true, Step = 1, Value = { Min = 0, Max = 500, Default = 200 },
    Callback = function(v)
        fovRadius = v
        local fovCircle = CoreGui:FindFirstChild("FOVCircle")
        if fovCircle then
            fovCircle.Size = UDim2.new(0, v * 2, 0, v * 2)
            fovCircle.Position = UDim2.new(0.5, -v, 0.5, -v)
        end
    end
})

CombatGroup:Space()

CombatGroup:Slider({
    Flag = "ShootingDistance", Title = "Shooting Distance", IsTooltip = true, Step = 1, Value = { Min = 0, Max = 3000, Default = 1500 },
    Callback = function(v)
        LocalPlayer:SetAttribute("ShootingDistance", v)
    end
})

CombatGroup:Space()

CombatGroup:Dropdown({
    Flag = "AimPart", Title = "Aim Part", Values = { "Head", "HumanoidRootPart", "Torso" }, Value = "Head",
    Callback = function(v) end
})

CombatGroup:Space()

CombatGroup:Dropdown({
    Flag = "IgnorePlayer", Title = "Ignore player", Values = { "--", "Friends", "Team" }, Value = "--",
    Callback = function(v) end
})

CombatTab:Space({ Columns = 2 })

local AutoSec = CombatTab:Section({ Title = "Auto", Box = true, BoxBorder = true, Opened = true })
local AutoGroup = CombatTab:Group()

AutoGroup:Toggle({
    Flag = "AutoHeal", Title = "Auto Heal", Value = false,
    Callback = function(v)
        autoHealActive = v
        if v then
            task.spawn(function()
                while autoHealActive do
                    local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
                    if humanoid and (humanoid.Health / humanoid.MaxHealth) * 100 < autoHealHP then
                        -- Buscar objeto de curación
                        local backpack = LocalPlayer.Backpack
                        for _, tool in ipairs(backpack:GetChildren()) do
                            if tool:IsA("Tool") and (tool.Name:lower():find("med") or tool.Name:lower():find("heal") or tool.Name:lower():find("bandage")) then
                                tool.Parent = LocalPlayer.Character
                                tool:Activate()
                                break
                            end
                        end
                    end
                    task.wait(0.5)
                end
            end)
        end
    end
})

AutoGroup:Space()

AutoGroup:Slider({
    Flag = "HealHP", Title = "Heal HP %", IsTooltip = true, Step = 1, Value = { Min = 0, Max = 100, Default = 70 },
    Callback = function(v)
        autoHealHP = v
    end
})

AutoGroup:Space()

AutoGroup:Toggle({
    Flag = "AutoHit", Title = "Auto Hit", Value = false,
    Callback = function(v)
        autoHitActive = v
        if v then
            task.spawn(function()
                while autoHitActive do
                    local enemy = GetClosestEnemy()
                    if enemy and enemy.Character then
                        local remote = ReplicatedStorage:FindFirstChild("DamageRemote") or ReplicatedStorage:FindFirstChild("HitRemote")
                        if remote then
                            remote:FireServer(enemy, 10)
                        end
                    end
                    task.wait(0.1)
                end
            end)
        end
    end
})

CombatTab:Space({ Columns = 2 })

local AntiSec = CombatTab:Section({ Title = "Anti", Box = true, BoxBorder = true, Opened = true })
local AntiGroup = CombatTab:Group()

AntiGroup:Toggle({
    Flag = "AntiAim", Title = "Anti Aim", Desc = "only works when you run", Value = false,
    Callback = function(v)
        antiAimActive = v
        if v then
            local connection
            connection = RunService.RenderStepped:Connect(function()
                if not antiAimActive then connection:Disconnect() return end
                local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
                if humanoid and humanoid.MoveDirection.Magnitude > 0 then
                    humanoid.AutoRotate = false
                    humanoid:SetAttribute("CustomRotation", true)
                else
                    humanoid.AutoRotate = true
                end
            end)
        end
    end
})

AntiGroup:Space()

AntiGroup:Toggle({
    Flag = "AntiKill", Title = "Anti-Kill", Value = false,
    Callback = function(v)
        LocalPlayer:SetAttribute("AntiKill", v)
        if v then
            LocalPlayer.Character:SetAttribute("GodMode", true)
        else
            LocalPlayer.Character:SetAttribute("GodMode", false)
        end
    end
})

AntiGroup:Space()

AntiGroup:Toggle({
    Flag = "AntiRagdoll", Title = "Anti Ragdoll", Value = false,
    Callback = function(v)
        local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, not v)
        end
    end
})

-- ============================================
-- PESTAÑA: WEAPON MOD
-- ============================================
local WeaponModTab = Window:Tab({ Title = "Weapon Mod", Icon = "solar:tuning-bold-duotone", Border = true })
local GunSec = WeaponModTab:Section({ Title = "Gun:", Box = true, BoxBorder = true, Opened = true })
local GunGroup = WeaponModTab:Group()

GunGroup:Toggle({
    Flag = "Automatic", Title = "Automatic", Value = false,
    Callback = function(v)
        LocalPlayer:SetAttribute("AutomaticFire", v)
    end
})

GunGroup:Space()

GunGroup:Slider({
    Flag = "FireRate", Title = "Fire Rate", IsTooltip = true, Step = 1, Value = { Min = 0, Max = 2000, Default = 1000 },
    Callback = function(v)
        LocalPlayer:SetAttribute("FireRate", v)
    end
})

GunGroup:Space()

GunGroup:Toggle({
    Flag = "NoRecoil", Title = "No Recoil", Value = false,
    Callback = function(v)
        noRecoilActive = v
        if v then
            local connection
            connection = RunService.RenderStepped:Connect(function()
                if not noRecoilActive then connection:Disconnect() return end
                local camera = Workspace.CurrentCamera
                if camera then
                    camera.CameraType = Enum.CameraType.Custom
                end
            end)
        end
    end
})

GunGroup:Space()

GunGroup:Toggle({
    Flag = "NoSpread", Title = "No Spread", Value = false,
    Callback = function(v)
        noSpreadActive = v
        LocalPlayer:SetAttribute("NoSpread", v)
    end
})

-- ============================================
-- PESTAÑA: COSMETIC
-- ============================================
local CosmeticTab = Window:Tab({ Title = "Cosmetic", Icon = "solar:shirt-bold-duotone", Border = true })
local CosmeticSec = CosmeticTab:Section({ Title = "Skins & Visuals", Box = true, BoxBorder = true, Opened = true })
CosmeticSec:Paragraph({
    Title = "Próximamente",
    Desc = "Modifica los aspectos visuales aquí.",
    Image = "solar:info-circle-bold-duotone"
})

-- ============================================
-- PESTAÑA: ESP
-- ============================================
local EspTab = Window:Tab({ Title = "Esp", Icon = "solar:eye-bold-duotone", Border = true })
local EspSec1 = EspTab:Section({ Title = "Visuals:", Box = true, BoxBorder = true, Opened = true })
local EspGroup1 = EspTab:Group()

EspGroup1:Toggle({
    Flag = "NameESP", Title = "Name ESP", Value = false,
    Callback = function(v)
        nameEspActive = v
        if v then
            task.spawn(function()
                while nameEspActive do
                    for _, player in ipairs(Players:GetPlayers()) do
                        if player ~= LocalPlayer and player.Character then
                            local head = player.Character:FindFirstChild("Head")
                            if head then
                                local billboard = head:FindFirstChild("NameESP")
                                if not billboard then
                                    billboard = Instance.new("BillboardGui")
                                    billboard.Name = "NameESP"
                                    billboard.Size = UDim2.new(0, 200, 0, 50)
                                    billboard.StudsOffset = Vector3.new(0, 2, 0)
                                    billboard.Parent = head
                                    
                                    local text = Instance.new("TextLabel")
                                    text.Size = UDim2.new(1, 0, 1, 0)
                                    text.BackgroundTransparency = 1
                                    text.Text = player.Name
                                    text.TextColor3 = Color3.fromRGB(255, 255, 255)
                                    text.TextStrokeTransparency = 0.5
                                    text.Parent = billboard
                                end
                            end
                        end
                    end
                    task.wait(0.5)
                end
                -- Limpiar al desactivar
                for _, player in ipairs(Players:GetPlayers()) do
                    if player.Character then
                        local head = player.Character:FindFirstChild("Head")
                        if head then
                            local billboard = head:FindFirstChild("NameESP")
                            if billboard then billboard:Destroy() end
                        end
                    end
                end
            end)
        end
    end
})

EspGroup1:Space()

EspGroup1:Toggle({
    Flag = "HealthESP", Title = "Health ESP", Value = false,
    Callback = function(v)
        healthEspActive = v
        if v then
            task.spawn(function()
                while healthEspActive do
                    for _, player in ipairs(Players:GetPlayers()) do
                        if player ~= LocalPlayer and player.Character then
                            local humanoid = player.Character:FindFirstChild("Humanoid")
                            if humanoid then
                                local head = player.Character:FindFirstChild("Head")
                                if head then
                                    local billboard = head:FindFirstChild("HealthESP")
                                    if not billboard then
                                        billboard = Instance.new("BillboardGui")
                                        billboard.Name = "HealthESP"
                                        billboard.Size = UDim2.new(0, 100, 0, 30)
                                        billboard.StudsOffset = Vector3.new(0, 2.5, 0)
                                        billboard.Parent = head
                                        
                                        local healthBar = Instance.new("Frame")
                                        healthBar.Size = UDim2.new(1, 0, 0.5, 0)
                                        healthBar.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                                        healthBar.Parent = billboard
                                    end
                                    
                                    local healthBar = billboard:FindFirstChildOfClass("Frame")
                                    if healthBar then
                                        healthBar.Size = UDim2.new(humanoid.Health / humanoid.MaxHealth, 0, 0.5, 0)
                                        local color = Color3.fromRGB(255 - (255 * (humanoid.Health / humanoid.MaxHealth)), 255 * (humanoid.Health / humanoid.MaxHealth), 0)
                                        healthBar.BackgroundColor3 = color
                                    end
                                end
                            end
                        end
                    end
                    task.wait(0.1)
                end
            end)
        end
    end
})

EspGroup1:Space()

EspGroup1:Toggle({
    Flag = "HackerESP", Title = "Hacker ESP [Anti Aim]", Value = false,
    Callback = function(v) end
})

EspTab:Space({ Columns = 2 })

local ItemSec = EspTab:Section({ Title = "Item", Box = true, BoxBorder = true, Opened = true })
local EspGroup2 = EspTab:Group()

EspGroup2:Toggle({
    Flag = "WeaponEsp", Title = "Weapon Esp", Value = false,
    Callback = function(v)
        weaponEspActive = v
        if v then
            task.spawn(function()
                while weaponEspActive do
                    for _, item in ipairs(Workspace:GetDescendants()) do
                        if item:IsA("Tool") and not item:FindFirstChild("WeaponESP") then
                            local billboard = Instance.new("BillboardGui")
                            billboard.Name = "WeaponESP"
                            billboard.Size = UDim2.new(0, 100, 0, 30)
                            billboard.Parent = item
                            
                            local text = Instance.new("TextLabel")
                            text.Size = UDim2.new(1, 0, 1, 0)
                            text.BackgroundTransparency = 1
                            text.Text = item.Name
                            text.TextColor3 = Color3.fromRGB(255, 255, 0)
                            text.Parent = billboard
                        end
                    end
                    task.wait(0.5)
                end
            end)
        end
    end
})

EspGroup2:Space()

EspGroup2:Toggle({
    Flag = "ItemESP", Title = "Item ESP", Value = false,
    Callback = function(v)
        itemEspActive = v
        if v then
            task.spawn(function()
                while itemEspActive do
                    for _, item in ipairs(Workspace:GetDescendants()) do
                        if item:IsA("BasePart") and item:GetAttribute("Item") and not item:FindFirstChild("ItemESP") then
                            local billboard = Instance.new("BillboardGui")
                            billboard.Name = "ItemESP"
                            billboard.Size = UDim2.new(0, 100, 0, 30)
                            billboard.Parent = item
                            
                            local text = Instance.new("TextLabel")
                            text.Size = UDim2.new(1, 0, 1, 0)
                            text.BackgroundTransparency = 1
                            text.Text = "💰 Item"
                            text.TextColor3 = Color3.fromRGB(0, 255, 0)
                            text.Parent = billboard
                        end
                    end
                    task.wait(0.5)
                end
            end)
        end
    end
})

EspGroup2:Space()

EspGroup2:Dropdown({
    Flag = "SelectRarity", Title = "Select Rarity", Values = { "Uncommon", "Common", "Rare", "Epic", "Legendary" }, Value = "Uncommon",
    Callback = function(v) end
})

-- ============================================
-- PESTAÑA: VEHICLE
-- ============================================
local VehicleTab = Window:Tab({ Title = "Vehicle", Icon = "solar:bus-bold-duotone", Border = true })
local VehicleSec = VehicleTab:Section({ Title = "Vehicle Mods", Box = true, BoxBorder = true, Opened = true })
VehicleSec:Paragraph({
    Title = "Opciones de Vehículos",
    Desc = "Configuraciones destinadas al control y velocidad de transportes.",
    Image = "solar:info-circle-bold-duotone"
})

-- ============================================
-- PESTAÑA: SHOP (CON DINERO REAL)
-- ============================================
local ShopTab = Window:Tab({ Title = "Shop", Icon = "solar:cart-large-4-bold-duotone", Border = true })
local AtmSec = ShopTab:Section({ Title = "ATM", Box = true, BoxBorder = true, Opened = true })

-- Crear labels de dinero que se actualizan en tiempo real
local cashButton = AtmSec:Button({
    Title = "Cash: Cargando...",
    Icon = "solar:wallet-money-bold-duotone",
    Callback = function() end
})

local bankButton = AtmSec:Button({
    Title = "Bank: Cargando...",
    Icon = "solar:bank-bold-duotone",
    Color = Color3.fromHex("#83889E"),
    Callback = function() end
})

-- Actualizar dinero cada segundo
task.spawn(function()
    while true do
        local cash, bank = GetRealMoney()
        cashButton:SetTitle("Cash: $" .. tostring(cash))
        bankButton:SetTitle("Bank: $" .. tostring(bank))
        task.wait(1)
    end
end)

ShopTab:Space({ Columns = 2 })

local RemoteSec = ShopTab:Section({ Title = "Remote Purchase", Box = true, BoxBorder = true, Opened = true })
local ShopGroup = ShopTab:Group()

ShopGroup:Dropdown({
    Flag = "AmmoType", Title = "Ammo", Values = { "Pistol", "Rifle", "Shotgun", "SMG" }, Value = "Pistol",
    Callback = function(v) end
})

ShopGroup:Space()

ShopGroup:Button({
    Title = "Buy Ammo", Icon = "solar:cursor-bold", Justify = "Left",
    Callback = function()
        local ammoType = ShopGroup:GetValue("AmmoType")
        local remote = ReplicatedStorage:FindFirstChild("BuyAmmo") or ReplicatedStorage:FindFirstChild("PurchaseAmmo")
        if remote then
            remote:FireServer(ammoType)
            WindUI:Notify({ Title = "Water Hub", Content = "Compraste " .. ammoType .. " Ammo", Icon = "check" })
        else
            WindUI:Notify({ Title = "Error", Content = "Remote no encontrado", Icon = "alert" })
        end
    end
})

ShopGroup:Space()

ShopGroup:Dropdown({
    Flag = "WeaponType", Title = "Weapon", Values = { "Basic", "Advanced", "Special" }, Value = "Basic",
    Callback = function(v) end
})

ShopGroup:Space()

ShopGroup:Button({
    Title = "Buy Weapon", Icon = "solar:cursor-bold", Justify = "Left",
    Callback = function()
        local weaponType = ShopGroup:GetValue("WeaponType")
        local remote = ReplicatedStorage:FindFirstChild("BuyWeapon") or ReplicatedStorage:FindFirstChild("PurchaseWeapon")
        if remote then
            remote:FireServer(weaponType)
            WindUI:Notify({ Title = "Water Hub", Content = "Compraste " .. weaponType .. " Weapon", Icon = "check" })
        else
            WindUI:Notify({ Title = "Error", Content = "Remote no encontrado", Icon = "alert" })
        end
    end
})

-- ============================================
-- PESTAÑA: MISC
-- ============================================
local MiscTab = Window:Tab({ Title = "Misc", Icon = "solar:slider-minimalistic-horizontal-bold-duotone", Border = true })
local MiscSec = MiscTab:Section({ Title = "Misc", Box = true, BoxBorder = true, Opened = true })
local MiscGroup = MiscTab:Group()

MiscGroup:Toggle({
    Flag = "Freecam", Title = "Freecam", Value = false,
    Callback = function(v)
        freecamActive = v
        local camera = Workspace.CurrentCamera
        if v then
            originalCameraCFrame = camera.CFrame
            if not freecamPart then
                freecamPart = Instance.new("Part")
                freecamPart.Size = Vector3.new(1, 1, 1)
                freecamPart.Transparency = 1
                freecamPart.CanCollide = false
                freecamPart.Parent = Workspace
                freecamPart.CFrame = camera.CFrame
            end
            camera.CameraType = Enum.CameraType.Scriptable
            camera.CFrame = freecamPart.CFrame
            
            -- Controles de freecam
            UserInputService.InputBegan:Connect(function(input)
                if not freecamActive then return end
                local speed = 10
                if input.KeyCode == Enum.KeyCode.W then
                    freecamPart.CFrame = freecamPart.CFrame + freecamPart.CFrame.LookVector * speed
                elseif input.KeyCode == Enum.KeyCode.S then
                    freecamPart.CFrame = freecamPart.CFrame - freecamPart.CFrame.LookVector * speed
                elseif input.KeyCode == Enum.KeyCode.A then
                    freecamPart.CFrame = freecamPart.CFrame - freecamPart.CFrame.RightVector * speed
                elseif input.KeyCode == Enum.KeyCode.D then
                    freecamPart.CFrame = freecamPart.CFrame + freecamPart.CFrame.RightVector * speed
                end
                camera.CFrame = freecamPart.CFrame
            end)
        else
            camera.CameraType = Enum.CameraType.Custom
            camera.CFrame = originalCameraCFrame
            if freecamPart then freecamPart:Destroy() end
            freecamPart = nil
        end
    end
})

MiscGroup:Space()

MiscGroup:Toggle({
    Flag = "Snap", Title = "Snap", Value = false,
    Callback = function(v) end
})

MiscGroup:Space()

MiscGroup:Slider({
    Flag = "Depth", Title = "Depth", IsTooltip = true, Step = 1, Value = { Min = 0, Max = 50, Default = 8 },
    Callback = function(v) end
})

-- ============================================
-- PESTAÑA: SERVER
-- ============================================
local ServerTab = Window:Tab({ Title = "Server", Icon = "solar:server-square-bold-duotone", Border = true })
local ServerSec = ServerTab:Section({ Title = "Join Server", Box = true, BoxBorder = true, Opened = true })
local ServerGroup = ServerTab:Group()

ServerGroup:Input({
    Flag = "ServerID", Title = "Server ID", Placeholder = "Paste Job ID here...", Type = "Input", Icon = "solar:pen-bold-duotone",
    Callback = function(v)
        getgenv().TargetServerId = v
    end
})

ServerGroup:Space()

ServerGroup:Button({
    Title = "Join Server", Icon = "solar:cursor-bold", Justify = "Left",
    Callback = function()
        local jobId = getgenv().TargetServerId
        if jobId and jobId ~= "" then
            game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, jobId, LocalPlayer)
        end
    end
})

ServerGroup:Space()

ServerGroup:Button({
    Title = "Rejoin", Icon = "solar:cursor-bold", Justify = "Left",
    Callback = function()
        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end
})

ServerGroup:Space()

ServerGroup:Button({
    Title = "Server Hop", Icon = "solar:cursor-bold", Justify = "Left",
    Callback = function()
        local servers = {}
        local http = game:GetService("HttpService")
        local response = http:GetAsync("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?limit=100")
        local data = http:JSONDecode(response)
        for _, server in ipairs(data.data) do
            if server.playing < server.maxPlayers then
                table.insert(servers, server.id)
            end
        end
        if #servers > 0 then
            game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], LocalPlayer)
        end
    end
})

ServerGroup:Space()

ServerGroup:Button({
    Title = "Random server", Icon = "solar:cursor-bold", Justify = "Left",
    Callback = function()
        local http = game:GetService("HttpService")
        local response = http:GetAsync("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?limit=100")
        local data = http:JSONDecode(response)
        if #data.data > 0 then
            local randomServer = data.data[math.random(1, #data.data)]
            game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, randomServer.id, LocalPlayer)
        end
    end
})

-- ============================================
-- PESTAÑA: CONFIG
-- ============================================
local ConfigTab = Window:Tab({ Title = "Config", Icon = "solar:folder-with-files-bold-duotone", Border = true })
local SettingsSec = ConfigTab:Section({ Title = "Settings:", Box = true, BoxBorder = true, Opened = true })
local SettingsGroup = ConfigTab:Group()

SettingsGroup:Toggle({
    Flag = "ShowPing", Title = "Show Ping", Value = false,
    Callback = function(v)
        if v then
            local stats = game:GetService("Stats")
            local ping = stats.Network.ServerStatsItem["Data Ping"]:GetValue()
            SettingsGroup:SetAttribute("Ping", ping)
        end
    end
})

SettingsGroup:Space()

SettingsGroup:Button({
    Title = "Bring Car", Icon = "solar:cursor-bold", Justify = "Left",
    Callback = function()
        local vehicle = LocalPlayer:GetAttribute("LastVehicle")
        if vehicle then
            LocalPlayer.Character.HumanoidRoot
