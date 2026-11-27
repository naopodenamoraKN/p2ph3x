-- H3X P2P — Sistema de Comandos via Board
-- Rode em qualquer cliente que deve OBEDECER aos comandos do H3X Admin
-- Comunicação via texto do quadro do colégio (Brookhaven RP)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local Workspace = workspace
local LocalPlayer = Players.LocalPlayer

print("[H3X P2P] Iniciando...")

-- ================================
-- PERSONAGEM (sem travar)
-- ================================
if not LocalPlayer.Character then
    print("[H3X P2P] Aguardando personagem...")
    local ok = pcall(function() LocalPlayer.CharacterAdded:Wait() end)
    if not ok then warn("[H3X P2P] Personagem não spawnou"); return end
end
print("[H3X P2P] Personagem OK")

-- ================================
-- SETUP DO BOARD
-- ================================
print("[H3X P2P] Procurando quadro...")

local WC = workspace:FindFirstChild("WorkspaceCom")
if not WC then warn("[H3X P2P] ❌ WorkspaceCom não existe — não está no Brookhaven"); return end

local School = WC:FindFirstChild("001_School")
if not School then warn("[H3X P2P] ❌ 001_School não existe"); return end

local DryBoard = School:FindFirstChild("SchoolDryBoard")
if not DryBoard then warn("[H3X P2P] ❌ SchoolDryBoard não existe"); return end

local Words = DryBoard:FindFirstChild("Words")
if not Words then warn("[H3X P2P] ❌ Words não existe"); return end

local BoardCount = Words:FindFirstChild("Count")
if not BoardCount then warn("[H3X P2P] ❌ Count não existe"); return end

local BoardLabel = Words:FindFirstChildWhichIsA("TextLabel", true)
if not BoardLabel then warn("[H3X P2P] ❌ TextLabel não existe"); return end

local RE = ReplicatedStorage:FindFirstChild("RE")
if not RE then warn("[H3X P2P] ❌ RE não existe"); return end

local BoardRemote = RE:FindFirstChild("1Schoo1lDr1yBoard1s")
if not BoardRemote then warn("[H3X P2P] ❌ BoardRemote não existe"); return end

print("[H3X P2P] Quadro OK")

-- ================================
-- ESTADO
-- ================================
local LOOP_KILL = {}
local LOOP_SIT = {}
local LOOP_FIRE = {}
local JAILS = {}
local CASTIGO = {}
local ORIG_SPEED = {}

-- ================================
-- FUNÇÕES
-- ================================
local function KillP(p)
    if not p or not p.Character then return end
    local h = p.Character:FindFirstChildOfClass("Humanoid")
    if h then h.Health = 0 end
end

local function LoopKill(p)
    LOOP_KILL[p.Name] = true
    task.spawn(function()
        while LOOP_KILL[p.Name] do
            if p.Character then KillP(p) end
            task.wait(1)
        end
    end)
end

local function JailP(p)
    if not p or not p.Character then return end
    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local pos = hrp.Position
    local s = 8
    local m = Instance.new("Model", Workspace)
    local parts = {}
    local function P(sz, cf)
        local x = Instance.new("Part", m)
        x.Size = sz; x.CFrame = cf
        x.Anchored = true; x.CanCollide = true; x.Transparency = 1
        table.insert(parts, x)
        return x
    end
    local base = P(Vector3.new(s, 0.5, s), CFrame.new(pos - Vector3.new(0, 3, 0)))
    P(Vector3.new(s, 0.5, s), CFrame.new(pos + Vector3.new(0, s - 3, 0)))
    P(Vector3.new(0.5, s, s), CFrame.new(pos + Vector3.new(s/2, s/2 - 3, 0)))
    P(Vector3.new(0.5, s, s), CFrame.new(pos + Vector3.new(-s/2, s/2 - 3, 0)))
    P(Vector3.new(s, s, 0.5), CFrame.new(pos + Vector3.new(0, s/2 - 3, s/2)))
    P(Vector3.new(s, s, 0.5), CFrame.new(pos + Vector3.new(0, s/2 - 3, -s/2)))
    local center = base.Position + Vector3.new(0, s/2, 0)
    hrp.CFrame = CFrame.new(center)
    JAILS[p.Name] = { model = m, loop = task.spawn(function()
        while JAILS[p.Name] do
            local c = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if c and (c.Position - center).Magnitude > (s/2) - 1 then
                c.CFrame = CFrame.new(center)
            end
            task.wait(0.2)
        end
    end) }
end

local function UnjailP(p)
    if JAILS[p.Name] then
        if JAILS[p.Name].model then JAILS[p.Name].model:Destroy() end
        if JAILS[p.Name].loop then task.cancel(JAILS[p.Name].loop) end
        JAILS[p.Name] = nil
    end
end

local function ExplodeP(p)
    if not p or not p.Character then return end
    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local ex = Instance.new("Explosion")
    ex.Position = hrp.Position
    ex.BlastPressure = 500000
    ex.BlastRadius = 10
    ex.Parent = Workspace
    KillP(p)
end

local function FloatP(p)
    if not p or not p.Character then return end
    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
    local h = p.Character:FindFirstChildOfClass("Humanoid")
    if not hrp or not h then return end
    h.WalkSpeed = 0
    local bv = Instance.new("BodyVelocity", hrp)
    bv.MaxForce = Vector3.new(0, math.huge, 0)
    bv.Velocity = Vector3.new(0, 10, 0)
    task.delay(3, function()
        if bv and bv.Parent then bv:Destroy() end
        if h and h.Parent then h.Health = 0 end
    end)
end

local function LagP(p)
    if not p or not p.Character then return end
    for i = 1, 20 do
        task.spawn(function()
            pcall(function()
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local ex = Instance.new("Explosion")
                    ex.Position = hrp.Position
                    ex.BlastPressure = 1000000
                    ex.BlastRadius = 20
                    ex.Parent = Workspace
                end
            end)
        end)
    end
end

local function CastigoP(p)
    if not p or not p.Character then return end
    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    CASTIGO[p.Name] = hrp.Position
    hrp.CFrame = CFrame.new(1159, 1727, 421)
end

local function DescastigoP(p)
    if CASTIGO[p.Name] and p.Character then
        local hrp = p.Character:FindFirstChild("HumanoidRootPart")
        if hrp then hrp.CFrame = CFrame.new(CASTIGO[p.Name]) end
        CASTIGO[p.Name] = nil
    end
end

local function FireP(p)
    if not p or not p.Character then return end
    local h = p.Character:FindFirstChildOfClass("Humanoid")
    if h then
        Instance.new("Fire", p.Character:FindFirstChild("HumanoidRootPart") or p.Character:FindFirstChildWhichIsA("BasePart"))
        h:TakeDamage(100)
    end
end

local function JumpscareP(img, snd)
    local g = Instance.new("ScreenGui")
    g.Name = "H3XJump"
    g.DisplayOrder = 2147483647
    g.IgnoreGuiInset = true
    g.Parent = CoreGui
    local f = Instance.new("Frame", g)
    f.Size = UDim2.fromScale(1, 1)
    f.BackgroundColor3 = Color3.new(0, 0, 0)
    f.BorderSizePixel = 0
    local i = Instance.new("ImageLabel", f)
    i.Size = UDim2.fromScale(1, 1)
    i.BackgroundTransparency = 1
    i.Image = img
    local s = Instance.new("Sound", f)
    s.SoundId = snd
    s.Volume = 2
    s:Play()
    task.delay(4, function() g:Destroy() end)
end

-- ================================
-- PROCESSADOR
-- ================================
local function Processar(txt)
    if not txt or txt == "" then return end
    local cmd = txt:lower()
    local alvo = LocalPlayer.Name:lower()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    -- Aviso global
    local rem, msg = txt:match(";aviso%s+([^|]+)|(.+)$")
    if rem and msg then
        msg = msg:gsub("||", "|")
        local g = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
        g.Name = "H3XAnnounce"
        local f = Instance.new("Frame", g)
        f.Size = UDim2.new(0, 600, 0, 200)
        f.Position = UDim2.new(0.5, -300, 0.5, -100)
        f.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
        f.BorderSizePixel = 0
        Instance.new("UICorner", f).CornerRadius = UDim.new(0, 20)
        local t = Instance.new("TextLabel", f)
        t.Size = UDim2.new(1, -40, 0, 40)
        t.Position = UDim2.fromOffset(20, 20)
        t.BackgroundTransparency = 1
        t.Text = "📢 AVISO DE " .. rem:upper()
        t.Font = Enum.Font.GothamBold
        t.TextSize = 22
        t.TextColor3 = Color3.new(1, 1, 1)
        t.TextXAlignment = Enum.TextXAlignment.Left
        local c = Instance.new("TextLabel", f)
        c.Size = UDim2.new(1, -40, 1, -80)
        c.Position = UDim2.fromOffset(20, 70)
        c.BackgroundTransparency = 1
        c.Text = msg
        c.Font = Enum.Font.Gotham
        c.TextSize = 18
        c.TextColor3 = Color3.new(1, 1, 1)
        c.TextXAlignment = Enum.TextXAlignment.Left
        c.TextYAlignment = Enum.TextYAlignment.Top
        c.TextWrapped = true
        task.delay(6, function() g:Destroy() end)
        return
    end

    -- Chat forçado
    local ca, cm = txt:match(";ch%s+(.-)%s+(.+)$")
    if ca and cm and string.lower(ca) == alvo then
        pcall(function()
            local TCS = game:GetService("TextChatService")
            local ch = TCS.TextChannels:FindFirstChild("RBXGeneral") or TCS.TextChannels:GetChildren()[1]
            if ch then ch:SendAsync(cm) end
        end)
        return
    end

    -- Comandos
    if cmd:match(";kick%s+" .. alvo) then LocalPlayer:Kick("Expulso.") end
    if cmd:match(";kill%s+" .. alvo) and char then char:BreakJoints() end
    if cmd:match(";loopkill%s+" .. alvo) then LoopKill(LocalPlayer) end
    if cmd:match(";unloopkill%s+" .. alvo) then LOOP_KILL[alvo] = nil end
    if cmd:match(";fling%s+" .. alvo) and char then
        local r = char:FindFirstChild("HumanoidRootPart")
        if r then TweenService:Create(r, TweenInfo.new(1), {CFrame = CFrame.new(0, 100000, 0)}):Play() end
    end
    if cmd:match(";freeze%s+" .. alvo) and hum then ORIG_SPEED[alvo] = hum.WalkSpeed; hum.WalkSpeed = 0 end
    if cmd:match(";unfreeze%s+" .. alvo) and hum then hum.WalkSpeed = ORIG_SPEED[alvo] or 16 end
    if cmd:match(";jail invisible%s+" .. alvo) then JailP(LocalPlayer) end
    if cmd:match(";unjail invisible%s+" .. alvo) then UnjailP(LocalPlayer) end
    if cmd:match(";explode%s+" .. alvo) then ExplodeP(LocalPlayer) end
    if cmd:match(";float%s+" .. alvo) then FloatP(LocalPlayer) end
    if cmd:match(";lag%s+" .. alvo) then LagP(LocalPlayer) end
    if cmd:match(";castigo%s+" .. alvo) then CastigoP(LocalPlayer) end
    if cmd:match(";descastigo%s+" .. alvo) then DescastigoP(LocalPlayer) end
    if cmd:match(";jumps1%s+" .. alvo) then JumpscareP("rbxassetid://126754882337711", "rbxassetid://138873214826309") end
    if cmd:match(";jumps2%s+" .. alvo) then JumpscareP("rbxassetid://86379969987314", "rbxassetid://143942090") end
    if cmd:match(";jumps3%s+" .. alvo) then JumpscareP("rbxassetid://127382022168206", "rbxassetid://143942090") end
    if cmd:match(";jumps4%s+" .. alvo) then JumpscareP("rbxassetid://95973611964555", "rbxassetid://138873214826309") end
    if cmd:match(";sit%s+" .. alvo) and hum then hum.Sit = true end
    if cmd:match(";loopsit%s+" .. alvo) then
        LOOP_SIT[alvo] = true
        task.spawn(function()
            while LOOP_SIT[alvo] do
                if hum then hum.Sit = true end
                task.wait(0.5)
            end
        end)
    end
    if cmd:match(";unloopsit%s+" .. alvo) then LOOP_SIT[alvo] = nil end
    if cmd:match(";fire%s+" .. alvo) then FireP(LocalPlayer) end
    if cmd:match(";loopfire%s+" .. alvo) then
        LOOP_FIRE[alvo] = true
        task.spawn(function()
            while LOOP_FIRE[alvo] do
                FireP(LocalPlayer)
                task.wait(1)
            end
        end)
    end
    if cmd:match(";unloopfire%s+" .. alvo) then LOOP_FIRE[alvo] = nil end
end

-- ================================
-- ESCUTA O BOARD
-- ================================
BoardLabel:GetPropertyChangedSignal("Text"):Connect(function()
    local raw = BoardLabel.Text
    if raw and raw ~= "" and raw ~= " " then
        Processar(raw)
    end
end)

-- Processa texto que já estava no quadro ao iniciar
task.spawn(function()
    task.wait(0.5)
    local raw = BoardLabel.Text
    if raw and raw ~= "" and raw ~= " " then
        Processar(raw)
    end
end)
