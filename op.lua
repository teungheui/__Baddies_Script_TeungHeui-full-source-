local TH = getgenv().TeungHeui
assert(TH and TH.MainGui, "TeungHeui chưa init")

local Player = TH.Player
local Themes = TH.Themes
local tween = TH.tween
local addCorner = TH.addCorner
local addStroke = TH.addStroke

local OpPage = TH.CreatePage("Op")
local tOp = Themes[TH.currentTheme]

local OpHeader = Instance.new("TextLabel")
OpHeader.Size = UDim2.new(1, 0, 0, 20)
OpHeader.BackgroundTransparency = 1
OpHeader.Text = "💎  OP"
OpHeader.TextColor3 = tOp.accent
OpHeader.Font = Enum.Font.GothamBold
OpHeader.TextSize = 12
OpHeader.TextXAlignment = Enum.TextXAlignment.Left
OpHeader.ZIndex = 5
OpHeader.Parent = OpPage
OpHeader.LayoutOrder = 1

local OpStatus = Instance.new("TextLabel")
OpStatus.Name = "OpStatus"
OpStatus.Size = UDim2.new(1, 0, 0, 16)
OpStatus.BackgroundTransparency = 1
OpStatus.Text = ""
OpStatus.TextColor3 = tOp.subText or Color3.fromRGB(180,180,180)
OpStatus.Font = Enum.Font.Gotham
OpStatus.TextSize = 10
OpStatus.TextXAlignment = Enum.TextXAlignment.Left
OpStatus.ZIndex = 5
OpStatus.Parent = OpPage
OpStatus.LayoutOrder = 2

local OpLoveRow = Instance.new("Frame")
OpLoveRow.Size = UDim2.new(1, 0, 0, 34)
OpLoveRow.BackgroundColor3 = tOp.elementBackground
OpLoveRow.BackgroundTransparency = 0.3
OpLoveRow.BorderSizePixel = 0
OpLoveRow.ZIndex = 5
OpLoveRow.Parent = OpPage
OpLoveRow.LayoutOrder = 3
addCorner(OpLoveRow, 6)
local OpLoveStroke = addStroke(OpLoveRow, tOp.elementStroke, 1, 0.4)

local OpLoveBtn = Instance.new("TextButton")
OpLoveBtn.Size = UDim2.new(1, 0, 1, 0)
OpLoveBtn.BackgroundTransparency = 1
OpLoveBtn.Text = ""
OpLoveBtn.TextColor3 = tOp.accent
OpLoveBtn.Font = Enum.Font.GothamBold
OpLoveBtn.TextSize = 11
OpLoveBtn.BorderSizePixel = 0
OpLoveBtn.AutoButtonColor = false
OpLoveBtn.Active = true
OpLoveBtn.ZIndex = 6
OpLoveBtn.Parent = OpLoveRow

local OpLoveContent = Instance.new("Frame")
OpLoveContent.Size = UDim2.new(0, 0, 1, 0)
OpLoveContent.Position = UDim2.new(0.5, 0, 0, 0)
OpLoveContent.AnchorPoint = Vector2.new(0.5, 0)
OpLoveContent.BackgroundTransparency = 1
OpLoveContent.ZIndex = 7
OpLoveContent.Parent = OpLoveBtn

local OpLoveIcon = Instance.new("ImageLabel")
OpLoveIcon.Size = UDim2.new(0, 20, 0, 20)
OpLoveIcon.Position = UDim2.new(0, 0, 0.5, -10)
OpLoveIcon.BackgroundTransparency = 1
OpLoveIcon.Image = "rbxassetid://18208773981"
OpLoveIcon.ZIndex = 8
OpLoveIcon.Parent = OpLoveContent

local OpLoveText = Instance.new("TextLabel")
OpLoveText.Size = UDim2.new(0, 0, 1, 0)
OpLoveText.Position = UDim2.new(0, 24, 0, 0)
OpLoveText.BackgroundTransparency = 1
OpLoveText.Text = "Get Loveboard"
OpLoveText.TextColor3 = tOp.accent
OpLoveText.Font = Enum.Font.GothamBold
OpLoveText.TextSize = 11
OpLoveText.TextXAlignment = Enum.TextXAlignment.Left
OpLoveText.ZIndex = 8
OpLoveText.Parent = OpLoveContent

local function UpdateContentSize()
    OpLoveText.Size = UDim2.new(0, OpLoveText.TextBounds.X, 1, 0)
    OpLoveContent.Size = UDim2.new(0, 24 + OpLoveText.TextBounds.X, 1, 0)
end
UpdateContentSize()
OpLoveText:GetPropertyChangedSignal("TextBounds"):Connect(UpdateContentSize)

local shimmerConn
local function StartShimmer()
    if shimmerConn then shimmerConn:Disconnect() end
    local base = 0.5
    local t0 = os.clock()
    local angle = 0
    local rotating = false
    local nextShimmer = os.clock() + math.random(2, 5)
    shimmerConn = game:GetService("RunService").RenderStepped:Connect(function()
        local now = os.clock()
        if now >= nextShimmer then
            rotating = true
            nextShimmer = now + math.random(2, 5)
        end
        if rotating then
            angle = angle + 0.15
            local s = (math.sin(angle) + 1) * 0.5
            OpLoveContent.Rotation = math.sin(angle * 2) * 8
            if angle > math.pi * 2 then
                angle = 0
                rotating = false
                OpLoveContent.Rotation = 0
            end
        else
            OpLoveContent.Rotation = 0
        end
    end)
end
StartShimmer()

local function RunLoveboard()
    local __Players = game:GetService("Players")
    local __RunService = game:GetService("RunService")
    local __UIS = game:GetService("UserInputService")
    local __LP = __Players.LocalPlayer

    local __ReplicatedStorage = game:GetService("ReplicatedStorage")
    local __CollectionService = game:GetService("CollectionService")
    local __HttpService = game:GetService("HttpService")
    local __TweenService = game:GetService("TweenService")

    local __PlayerModule = nil
    pcall(function()
        __PlayerModule = require(__LP.PlayerScripts:WaitForChild("PlayerModule", 5))
    end)

    local function __GetMoveVector()
        if __PlayerModule then
            local __ok, __controls = pcall(function() return __PlayerModule:GetControls() end)
            if __ok and __controls then
                local __ok2, __mv = pcall(function() return __controls:GetMoveVector() end)
                if __ok2 and __mv then return __mv end
            end
        end
        local __mv = Vector3.new()
        if __UIS:IsKeyDown(Enum.KeyCode.W) then __mv += Vector3.new(0, 0, -1) end
        if __UIS:IsKeyDown(Enum.KeyCode.S) then __mv += Vector3.new(0, 0, 1) end
        if __UIS:IsKeyDown(Enum.KeyCode.A) then __mv += Vector3.new(-1, 0, 0) end
        if __UIS:IsKeyDown(Enum.KeyCode.D) then __mv += Vector3.new(1, 0, 0) end
        if __mv.Magnitude > 1 then __mv = __mv.Unit end
        return __mv
    end

    local function __FindCharacterModel(__part)
        local __node = __part
        local __depth = 0
        while __node and __depth < 8 do
            if __node:IsA("Model") and __node:FindFirstChildOfClass("Humanoid") then
                return __node
            end
            __node = __node.Parent
            __depth = __depth + 1
        end
        return nil
    end

    local function __IsCharacterPart(__part)
        if not __part then return false end
        local __model = __FindCharacterModel(__part)
        if __model then return true end
        local __node = __part.Parent
        local __depth = 0
        while __node and __depth < 4 do
            if __node:IsA("Accessory") or __node:IsA("Tool") or __node:IsA("Backpack") then return true end
            __node = __node.Parent
            __depth = __depth + 1
        end
        return false
    end

    local function __PartIsOtherPlayer(__part)
        if not __part then return false end
        local __model = __FindCharacterModel(__part)
        if __model and __model ~= __LP.Character then return true end
        return false
    end

    local function __NameHas(__text, __key)
        return string.find(string.lower(tostring(__text)), __key, 1, true) ~= nil
    end

    local function __CarryState(__char)
        if not __char then return false, "nochar" end
        for __name, __value in pairs(__char:GetAttributes()) do
            local __ln = string.lower(__name)
            if __NameHas(__ln, "drag") or __NameHas(__ln, "carry") or __NameHas(__ln, "grab") or __NameHas(__ln, "pickup") then
                if __value == true then return true, "attr:" .. __name end
                if type(__value) == "string" and __value ~= "" and string.lower(__value) ~= "false" and __value ~= "0" then
                    return true, "attr:" .. __name
                end
                if type(__value) == "number" and __value > 0 then return true, "attr:" .. __name end
            end
        end
        for _, __child in ipairs(__char:GetChildren()) do
            local __ln = string.lower(__child.Name)
            if __NameHas(__ln, "dragging") or __NameHas(__ln, "carrying") or __NameHas(__ln, "dragtarget")
                or __NameHas(__ln, "carrytarget") then
                return true, "child:" .. __child.Name
            end
        end
        for _, __d in ipairs(__char:GetDescendants()) do
            local __p0, __p1 = nil, nil
            if __d:IsA("Weld") or __d:IsA("ManualWeld") or __d:IsA("WeldConstraint") or __d:IsA("Motor6D") then
                __p0, __p1 = __d.Part0, __d.Part1
            elseif __d:IsA("AlignPosition") or __d:IsA("AlignOrientation") then
                __p0 = __d.Attachment0 and __d.Attachment0.Parent
                __p1 = __d.Attachment1 and __d.Attachment1.Parent
            end
            if __p0 or __p1 then
                if __PartIsOtherPlayer(__p0) or __PartIsOtherPlayer(__p1) then
                    return true, "joint:" .. __d.ClassName
                end
            end
        end
        return false, ""
    end

    local __CFG = {
        hoverHeight = 5.0,
        hoverForce = 39,
        dampingFactor = 8.5,
        maxHeightVel = 60,
        springFreq = 4.5,
        springDamp = 0.8,
        jumpImpulse = 72,
        jumpRiseGravity = 150,
        jumpFallGravity = 42,
        jumpFallDrag = 0.6,
        jumpFallStartVel = -22,
        jumpDuration = 1.5,
        jumpCooldown = 1.6,
        thrusterMax = 40,
        thrusterMin = 35,
        thrusterGain = 5,
        thrusterDecay = 2,
        rayLength = 30,
        turnSpeed = 10,
        climbSpeed = 12,
        climbRange = 2.5,
        wallStickOn = true,
        wallProbeDist = 3.0,
        wallContactDist = 0.8,
        wallMaxNormalY = 0.5,
        wallMinHeight = 1.5,
        wallMinStickGap = 0.6,
        wallStickForce = 7,
        wallSlideSpeed = 26,
        wallSlideMin = 8,
        wallPressMin = 0.05,
        wallMemory = 0.45,
        wallClimbBoost = 1.0,
        boardMaterial = Enum.Material.Plastic,
        boardColor = Color3.fromRGB(163, 162, 165),
        boardOffsetY = -2.75,
        boardRotationY = math.rad(90),
        customBoardSize = Vector3.new(1.270, 0.930, 1.310),
        meshSize = Vector3.new(1.270, 0.930, 1.310),
        loveboardMeshUri = "rbxassetid://18184084442",
        loveboardTextureUri = "rbxassetid://18184084505",
        loveboardSoundId = "rbxassetid://9125986205",
        mountDelay = 0.2,
        toolOnHandOffset = CFrame.new(0.6, -0.4, -1.2),
        toolOnHandRotation = CFrame.Angles(math.rad(90), math.rad(90), 0),
        farBoardOffset = CFrame.new(0, -50, 0),
        carryCheckEvery = 0.15,
        filterRefreshEvery = 0.5,
        rotateDeadZone = 0.02,
        hoverMassFactor = 3000,
        handleOffsetPos = Vector3.new(0.1729, 0.1216, 0.0832),
        handleOffsetRot = Vector3.new(-89.65, 0.69, -92.42),
    }

    local __S = {
        active = false, lv = nil, att = nil, hrp = nil, hum = nil,
        thrusters = 0, heightVal = 0, heightVel = 0,
        grounded = false, jumpRequested = false,
        jumpActive = false,
        jumpCooldownUntil = 0,
        jumpVel = 0, jumpPhase = 0,
        rayParams = nil, jumpConn = nil, initialized = false,
        lastThrustDir = nil,
        currentYaw = 0,
        boardModel = nil,
        boardEffects = nil,
        loveSound = nil,
        climbing = false,
        climbVel = 0,
        wallNormal = nil,
        wallPart = nil,
        wallTopY = nil,
        wallGap = 0,
        wallStuck = false,
        wallLastTime = 0,
        wallStickSince = 0,
        wallSlideMag = 0,
        mounting = false,
        mountToken = 0,
        boardOnHand = true,
        boardFar = false,
        tool = nil,
        toolConn = nil,
        toolRemovedConn = nil,
        toolHandle = nil,
        toolOriginalTransparency = nil,
        carryActive = false,
        carryReason = "",
        carryNextCheck = 0,
        filterNextRefresh = 0,
        autoRotateOrig = true,
        applyHandleGrip = nil,
    }

    local function __SpringStep(__goal, __cur, __vel, __dt, __freq, __damp)
        local __k = __freq * __freq
        local __c = 2 * __damp * __freq
        local __force = __k * (__goal - __cur) - __c * __vel
        __vel = __vel + __force * __dt
        __cur = __cur + __vel * __dt
        return __cur, __vel
    end

    local function __IsValidGround(__part)
        if not __part then return false end
        if __IsCharacterPart(__part) then return false end
        if not __part.CanCollide then return false end
        if __part.Transparency >= 1 then return false end
        return true
    end

    local function __GroundRaycast(__origin, __dir, __params)
        local __currentOrigin = __origin
        local __remaining = __dir.Magnitude
        local __unitDir = __dir.Unit
        local __maxIter = 10
        for __i = 1, __maxIter do
            local __result = workspace:Raycast(__currentOrigin, __unitDir * __remaining, __params)
            if not __result then return nil end
            if __IsValidGround(__result.Instance) then
                return __result
            end
            local __skip = __result.Distance + 0.1
            __remaining = __remaining - __skip
            if __remaining <= 0 then return nil end
            __currentOrigin = __currentOrigin + __unitDir * __skip
        end
        return nil
    end

    local function __RotateCharacter(__hrp, __targetYaw, __dt, __speed)
        local _, __curYaw, _ = __hrp.CFrame:ToOrientation()
        local __diff = __targetYaw - __curYaw
        while __diff > math.pi do __diff -= math.pi * 2 end
        while __diff < -math.pi do __diff += math.pi * 2 end
        if math.abs(__diff) < __CFG.rotateDeadZone then return end
        local __step = __diff * math.min(__speed * __dt, 1)
        local __newYaw = __curYaw + __step
        local __pos = __hrp.Position
        __hrp.CFrame = CFrame.new(__pos) * CFrame.Angles(0, __newYaw, 0)
    end

    local function __RefreshFilter()
        local __list = {}
        local __ch = __LP.Character
        if __ch then table.insert(__list, __ch) end
        for _, __p in ipairs(__Players:GetPlayers()) do
            if __p ~= __LP and __p.Character then table.insert(__list, __p.Character) end
        end
        if __S.boardModel then table.insert(__list, __S.boardModel) end
        if __S.rayParams then
            __S.rayParams.FilterDescendantsInstances = __list
            __S.rayParams.FilterType = Enum.RaycastFilterType.Exclude
            __S.rayParams.RespectCanCollide = true
        end
    end

    local function __MakeNumberSeq(__points)
        local __kps = {}
        for _, __p in ipairs(__points) do
            table.insert(__kps, NumberSequenceKeypoint.new(__p[1], __p[2]))
        end
        return NumberSequence.new(__kps)
    end

    local function __MakeColorSeq(__r, __g, __b)
        return ColorSequence.new(Color3.fromRGB(__r, __g, __b))
    end

    local function __ProbeWall(__hrp, __moveDir)
        if not __CFG.wallStickOn then return nil end
        local __params = RaycastParams.new()
        __params.FilterType = Enum.RaycastFilterType.Exclude
        __params.FilterDescendantsInstances = __S.rayParams and __S.rayParams.FilterDescendantsInstances or {}
        __params.RespectCanCollide = true
        local __castSize = Vector3.new(__hrp.Size.X * 0.98, __hrp.Size.Y * 0.98, __hrp.Size.Z * 0.98)
        local __dirs = {}
        if __moveDir and __moveDir.Magnitude > 0.05 then
            table.insert(__dirs, __moveDir.Unit)
        end
        if __S.wallNormal and __S.wallNormal.Magnitude > 0.5 then
            table.insert(__dirs, -__S.wallNormal.Unit)
        end
        for _, __d in ipairs(__dirs) do
            local __hit = workspace:Blockcast(__hrp.CFrame, __castSize, __d * __CFG.wallProbeDist, __params)
            if __hit and __hit.Instance and __hit.Instance:IsA("BasePart") then
                local __part = __hit.Instance
                local __nY = math.abs(__hit.Normal.Y)
                local __n = Vector3.new(__hit.Normal.X, 0, __hit.Normal.Z)
                if __n.Magnitude > 0.05
                    and __nY <= __CFG.wallMaxNormalY
                    and __part.Transparency < 1
                    and __part.Size.Y >= __CFG.wallMinHeight
                    and not __IsCharacterPart(__part)
                then
                    return {
                        part = __part,
                        normal = __n.Unit,
                        topY = __part.Position.Y + __part.Size.Y * 0.5,
                        distance = __hit.Distance,
                    }
                end
            end
        end
        return nil
    end

    local function __MakeNumberRange(__min, __max)
        return NumberRange.new(__min, __max)
    end

    local function __CreateLoveboardEffects(__board)
        local __created = {}
        local function __track(__inst) table.insert(__created, __inst); return __inst end

        local __glow = __track(Instance.new("ParticleEmitter"))
        __glow.Name = "Glow"
        __glow.Texture = "rbxassetid://18189235524"
        __glow.Color = __MakeColorSeq(255, 143, 253)
        __glow.Size = __MakeNumberSeq({{0, 2.5}, {1, 2.5}})
        __glow.Transparency = __MakeNumberSeq({{0, 1.0}, {0.3, 0.694}, {1, 1.0}})
        __glow.Lifetime = __MakeNumberRange(0.5, 0.5)
        __glow.Rate = 15
        __glow.Speed = __MakeNumberRange(0.001, 0.001)
        __glow.SpreadAngle = Vector2.new(0, 0)
        __glow.Rotation = __MakeNumberRange(0, 0)
        __glow.RotSpeed = __MakeNumberRange(0, 0)
        __glow.Acceleration = Vector3.new(0, 0, 0)
        __glow.Drag = 0
        __glow.EmissionDirection = Enum.NormalId.Top
        __glow.LightEmission = 1
        __glow.LightInfluence = 0
        __glow.ZOffset = 0
        __glow.LockedToPart = true
        __glow.Orientation = Enum.ParticleOrientation.FacingCamera
        __glow.Enabled = false
        __glow.Parent = __board

        local __stars = __track(Instance.new("ParticleEmitter"))
        __stars.Name = "Stars"
        __stars.Texture = "rbxassetid://18189333367"
        __stars.Color = __MakeColorSeq(132, 70, 255)
        __stars.Size = __MakeNumberSeq({{0, 0}, {0.5, 0.25}, {1, 0}})
        __stars.Transparency = __MakeNumberSeq({{0, 0}, {1, 0}})
        __stars.Lifetime = __MakeNumberRange(0.5, 0.5)
        __stars.Rate = 10
        __stars.Speed = __MakeNumberRange(0.001, 0.001)
        __stars.SpreadAngle = Vector2.new(0, 0)
        __stars.Rotation = __MakeNumberRange(0, 0)
        __stars.RotSpeed = __MakeNumberRange(0, 0)
        __stars.Acceleration = Vector3.new(0, 0, 0)
        __stars.Drag = 0
        __stars.EmissionDirection = Enum.NormalId.Top
        __stars.LightEmission = 1
        __stars.LightInfluence = 0
        __stars.ZOffset = 1
        __stars.LockedToPart = true
        __stars.Orientation = Enum.ParticleOrientation.FacingCamera
        __stars.Enabled = false
        __stars.Parent = __board

        local __heartsMain = __track(Instance.new("ParticleEmitter"))
        __heartsMain.Name = "Hearts"
        __heartsMain.Texture = "rbxassetid://18189383435"
        __heartsMain.Color = __MakeColorSeq(255, 85, 238)
        __heartsMain.Size = __MakeNumberSeq({{0, 0}, {0.501, 0.2}, {0.699, 0}, {1, 0.5}})
        __heartsMain.Transparency = __MakeNumberSeq({{0, 0}, {0.414, 0.65}, {0.699, 0}, {1, 1}})
        __heartsMain.Lifetime = __MakeNumberRange(0.5, 0.5)
        __heartsMain.Rate = 20
        __heartsMain.Speed = __MakeNumberRange(0.001, 0.001)
        __heartsMain.SpreadAngle = Vector2.new(0, 0)
        __heartsMain.Rotation = __MakeNumberRange(0, 0)
        __heartsMain.RotSpeed = __MakeNumberRange(0, 0)
        __heartsMain.Acceleration = Vector3.new(0, 0, 0)
        __heartsMain.Drag = 0
        __heartsMain.EmissionDirection = Enum.NormalId.Top
        __heartsMain.LightEmission = 1
        __heartsMain.LightInfluence = 0
        __heartsMain.ZOffset = 1
        __heartsMain.LockedToPart = true
        __heartsMain.Orientation = Enum.ParticleOrientation.FacingCamera
        __heartsMain.Enabled = false
        __heartsMain.Parent = __board

        local __att0 = __track(Instance.new("Attachment"))
        __att0.Name = "HeartAttLeft"
        __att0.Position = Vector3.new(-1.150, -0.200, 0.025)
        __att0.Orientation = Vector3.new(0, 0, 0)
        __att0.Parent = __board

        local __heartsL = __track(Instance.new("ParticleEmitter"))
        __heartsL.Name = "Hearts"
        __heartsL.Texture = "rbxassetid://18189383435"
        __heartsL.Color = __MakeColorSeq(255, 85, 238)
        __heartsL.Size = __MakeNumberSeq({
            {0.0, 0.0}, {0.1, 0.171}, {0.2, 0.308}, {0.3, 0.426},
            {0.4, 0.532}, {0.5, 0.628}, {0.6, 0.717}, {0.7, 0.799},
            {0.8, 0.875}, {0.9, 0.945}, {1.0, 1.0}
        })
        __heartsL.Transparency = __MakeNumberSeq({{0, 0}, {1, 1}})
        __heartsL.Lifetime = __MakeNumberRange(0.25, 0.25)
        __heartsL.Rate = 20
        __heartsL.Speed = __MakeNumberRange(5, 5)
        __heartsL.SpreadAngle = Vector2.new(0, 0)
        __heartsL.Rotation = __MakeNumberRange(-360, 360)
        __heartsL.RotSpeed = __MakeNumberRange(0, 0)
        __heartsL.Acceleration = Vector3.new(0, 0, 0)
        __heartsL.Drag = 2
        __heartsL.EmissionDirection = Enum.NormalId.Bottom
        __heartsL.LightEmission = 1
        __heartsL.LightInfluence = 0
        __heartsL.ZOffset = 0
        __heartsL.LockedToPart = true
        __heartsL.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
        __heartsL.Enabled = false
        __heartsL.Parent = __att0

        local __att1 = __track(Instance.new("Attachment"))
        __att1.Name = "HeartAttRight"
        __att1.Position = Vector3.new(1.350, -0.200, 0.025)
        __att1.Orientation = Vector3.new(0, 0, 0)
        __att1.Parent = __board

        local __heartsR = __track(Instance.new("ParticleEmitter"))
        __heartsR.Name = "Hearts"
        __heartsR.Texture = "rbxassetid://18189383435"
        __heartsR.Color = __MakeColorSeq(255, 85, 238)
        __heartsR.Size = __heartsL.Size
        __heartsR.Transparency = __heartsL.Transparency
        __heartsR.Lifetime = __MakeNumberRange(0.25, 0.25)
        __heartsR.Rate = 20
        __heartsR.Speed = __MakeNumberRange(5, 5)
        __heartsR.SpreadAngle = Vector2.new(0, 0)
        __heartsR.Rotation = __MakeNumberRange(-360, 360)
        __heartsR.RotSpeed = __MakeNumberRange(0, 0)
        __heartsR.Acceleration = Vector3.new(0, 0, 0)
        __heartsR.Drag = 2
        __heartsR.EmissionDirection = Enum.NormalId.Bottom
        __heartsR.LightEmission = 1
        __heartsR.LightInfluence = 0
        __heartsR.ZOffset = 0
        __heartsR.LockedToPart = true
        __heartsR.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
        __heartsR.Enabled = false
        __heartsR.Parent = __att1

        local __attMid = __track(Instance.new("Attachment"))
        __attMid.Name = "Middle"
        __attMid.Position = Vector3.new(0, 0, 0)
        __attMid.Parent = __board

        local __light = __track(Instance.new("PointLight"))
        __light.Name = "Light"
        __light.Color = Color3.fromRGB(255, 180, 254)
        __light.Brightness = 1
        __light.Range = 5
        __light.Enabled = false
        __light.Parent = __attMid

        return __created
    end

    local function __SetEffectsEnabled(__enabled)
        if not __S.boardEffects then return end
        for _, __fx in ipairs(__S.boardEffects) do
            if __fx:IsA("ParticleEmitter") or __fx:IsA("PointLight") or __fx:IsA("SpotLight") or __fx:IsA("SurfaceLight") then
                pcall(function() __fx.Enabled = __enabled end)
            end
        end
    end

    local function __CreateBoardVisual()
        if __S.boardModel and __S.boardModel.Parent then return __S.boardModel end
        local __board = Instance.new("MeshPart")
        __board.Name = "HoverBoardVisual"
        __board.Material = __CFG.boardMaterial
        __board.Color = __CFG.boardColor
        __board.Size = __CFG.customBoardSize
        __board.CanCollide = false
        __board.CanTouch = false
        __board.CanQuery = false
        __board.CastShadow = false
        __board.Anchored = true
        __board.Massless = true
        __board.Transparency = 0
        __board.CFrame = CFrame.new(0, 0, 0)
        local __ok = pcall(function()
            __board.MeshContent = Content.fromUri(__CFG.loveboardMeshUri)
            __board.TextureContent = Content.fromUri(__CFG.loveboardTextureUri)
        end)
        if not __ok then
            __board.MeshId = __CFG.loveboardMeshUri
            __board.TextureID = __CFG.loveboardTextureUri
        end
        pcall(function() __board.MeshSize = __CFG.meshSize end)
        __board.Parent = workspace
        local __fxList = __CreateLoveboardEffects(__board)
        __S.boardEffects = __fxList
        __SetEffectsEnabled(false)
        __S.boardModel = __board
        __RefreshFilter()
        return __board
    end

    local function __DestroyBoardVisual()
        if __S.boardEffects then
            for _, __fx in ipairs(__S.boardEffects) do
                pcall(function() __fx:Destroy() end)
            end
            __S.boardEffects = nil
        end
        if __S.boardModel then
            pcall(function() __S.boardModel:Destroy() end)
            __S.boardModel = nil
        end
    end

    local function __SetupSound()
        local __char = __LP.Character
        if not __char then return end
        if not __S.loveSound or not __S.loveSound.Parent then
            local __sound = Instance.new("Sound")
            __sound.Name = "LoveboardSoundPersistent"
            __sound.SoundId = __CFG.loveboardSoundId
            __sound.Volume = 0
            __sound.Looped = true
            __sound.Parent = __char:FindFirstChild("HumanoidRootPart") or __char
            __S.loveSound = __sound
        end
    end

    local function __FadeSoundIn()
        if not __S.loveSound or not __S.loveSound.Parent then return end
        if not __S.loveSound.IsPlaying then
            __S.loveSound.TimePosition = 0
            __S.loveSound.Volume = 0
            __S.loveSound:Play()
        end
        local __tween = __TweenService:Create(
            __S.loveSound,
            TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
            { Volume = 0.5 }
        )
        __tween:Play()
    end

    local function __FadeSoundOut()
        if not __S.loveSound or not __S.loveSound.Parent then return end
        local __tween = __TweenService:Create(
            __S.loveSound,
            TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
            { Volume = 0 }
        )
        __tween:Play()
        task.delay(0.3, function()
            if __S.loveSound and __S.loveSound.Parent then
                pcall(function()
                    __S.loveSound:Stop()
                    __S.loveSound.TimePosition = 0
                    __S.loveSound.Volume = 0
                end)
            end
        end)
    end

    local function __FindLoveboardTool()
        local __char = __LP.Character
        if __char then
            for _, __c in ipairs(__char:GetChildren()) do
                if __c:IsA("Tool") and tostring(__c.Name):lower() == "loveboard" then
                    return __c
                end
            end
        end
        local __bp = __LP:FindFirstChild("Backpack")
        if __bp then
            for _, __c in ipairs(__bp:GetChildren()) do
                if __c:IsA("Tool") and tostring(__c.Name):lower() == "loveboard" then
                    return __c
                end
            end
        end
        return nil
    end

    local function __HasLoveboardToolNow()
        local __char = __LP.Character
        if __char then
            for _, __c in ipairs(__char:GetChildren()) do
                if __c:IsA("Tool") and tostring(__c.Name):lower() == "loveboard" then return true end
            end
        end
        local __bp = __LP:FindFirstChild("Backpack")
        if __bp then
            for _, __c in ipairs(__bp:GetChildren()) do
                if __c:IsA("Tool") and tostring(__c.Name):lower() == "loveboard" then return true end
            end
        end
        return false
    end

    local function __ShowToolOnHand()
        if not __S.tool then return end
        local __handle = __S.tool:FindFirstChild("Handle")
        if not __handle then return end
        if __S.toolOriginalTransparency == nil then
            __S.toolOriginalTransparency = __handle.Transparency
        end
        __handle.Transparency = 0
        __handle.CanCollide = false
        __handle.Massless = true
        __handle.Size = __CFG.customBoardSize
        pcall(function()
            if __handle:IsA("MeshPart") then
                __handle.MeshSize = __CFG.meshSize
            end
        end)
        __S.toolHandle = __handle
        local function __applyGrip()
            if not __S.tool then return end
            local __pos = __CFG.handleOffsetPos
            local __rot = __CFG.handleOffsetRot
            __S.tool.Grip = CFrame.new(__pos.X, __pos.Y, __pos.Z)
                * CFrame.Angles(math.rad(__rot.X), math.rad(__rot.Y), math.rad(__rot.Z))
        end
        __applyGrip()
        __S.applyHandleGrip = __applyGrip
    end

    local function __HideToolOnHand()
        if not __S.toolHandle then return end
        __S.toolHandle.Transparency = 1
    end

    local __Teardown

    local function __Setup()
        local __char = __LP.Character
        if not __char then return false end
        local __hrp = __char:FindFirstChild("HumanoidRootPart")
        local __hum = __char:FindFirstChildOfClass("Humanoid")
        if not __hrp or not __hum then return false end
        __S.hrp = __hrp; __S.hum = __hum
        if __S.att then __S.att:Destroy() end
        if __S.lv then __S.lv:Destroy() end
        local __att = Instance.new("Attachment")
        __att.Name = "HoverAtt"
        __att.Parent = __hrp
        local __lv = Instance.new("LinearVelocity")
        __lv.Name = "HoverLV"
        __lv.Attachment0 = __att
        __lv.RelativeTo = Enum.ActuatorRelativeTo.World
        __lv.ForceLimitMode = Enum.ForceLimitMode.Magnitude
        __lv.MaxForce = 100000
        __lv.VectorVelocity = Vector3.new(0, 0, 0)
        __lv.Enabled = false
        __lv.Parent = __hrp
        __S.att = __att
        __S.lv = __lv
        local __rp = RaycastParams.new()
        __rp.FilterType = Enum.RaycastFilterType.Exclude
        __rp.RespectCanCollide = true
        __S.rayParams = __rp
        __RefreshFilter()
        __S.autoRotateOrig = __hum.AutoRotate
        pcall(function() __hum.AutoRotate = false end)
        __S.active = true
        __S.thrusters = 0
        __S.heightVal = 0
        __S.heightVel = 0
        __S.grounded = false
        __S.jumpRequested = false
        __S.jumpActive = false
        __S.jumpCooldownUntil = 0
        __S.jumpVel = 0
        __S.jumpPhase = 0
        __S.initialized = false
        __S.lastThrustDir = nil
        __S.climbing = false
        __S.climbVel = 0
        __S.wallNormal = nil
        __S.wallPart = nil
        __S.wallTopY = nil
        __S.wallGap = 0
        __S.wallStuck = false
        __S.wallLastTime = 0
        __S.wallStickSince = 0
        __S.wallSlideMag = 0
        __S.boardOnHand = true
        __S.boardFar = false
        __S.mounting = false
        __S.carryActive = false
        __S.carryNextCheck = 0
        __S.filterNextRefresh = 0
        local _, __curYaw, _ = __hrp.CFrame:ToOrientation()
        __S.currentYaw = __curYaw
        __SetupSound()
        __S.jumpConn = __UIS.JumpRequest:Connect(function()
            if not __S.active then return end
            if __S.boardOnHand then return end
            if __S.boardFar then return end
            if __S.jumpRequested then return end
            if os.clock() < __S.jumpCooldownUntil then return end
            __S.jumpRequested = true
            __S.jumpActive = true
            __S.jumpCooldownUntil = os.clock() + __CFG.jumpCooldown
            __S.jumpPhase = 1
            __S.heightVal = __CFG.jumpImpulse
            __S.heightVel = 0
            __S.jumpVel = __CFG.jumpImpulse
        end)
        local __tool = __FindLoveboardTool()
        if __tool then
            __S.tool = __tool
            __ShowToolOnHand()
            __S.toolConn = __tool.Unequipped:Connect(function()
                if __S.active then __Teardown() end
            end)
            __S.toolRemovedConn = __char.ChildRemoved:Connect(function(__child)
                if __child == __tool and __S.active then __Teardown() end
            end)
        end
        return true
    end

    __Teardown = function()
        __S.active = false
        __S.mounting = false
        __S.boardOnHand = true
        __S.boardFar = false
        __S.mountToken = __S.mountToken + 1
        __S.carryActive = false
        __S.wallStuck = false
        __S.wallNormal = nil
        __S.wallPart = nil
        __S.wallTopY = nil
        __S.wallGap = 0
        __S.wallSlideMag = 0
        if __S.lv then __S.lv:Destroy(); __S.lv = nil end
        if __S.att then __S.att:Destroy(); __S.att = nil end
        if __S.jumpConn then pcall(function() __S.jumpConn:Disconnect() end); __S.jumpConn = nil end
        if __S.toolConn then pcall(function() __S.toolConn:Disconnect() end); __S.toolConn = nil end
        if __S.toolRemovedConn then pcall(function() __S.toolRemovedConn:Disconnect() end); __S.toolRemovedConn = nil end
        if __S.hum then pcall(function() __S.hum.AutoRotate = __S.autoRotateOrig end) end
        if __S.toolHandle then
            pcall(function()
                __S.toolHandle.Transparency = __S.toolOriginalTransparency or 0
            end)
        end
        __S.tool = nil
        __S.toolHandle = nil
        __S.toolOriginalTransparency = nil
        __S.applyHandleGrip = nil
        __FadeSoundOut()
        __DestroyBoardVisual()
        __S.initialized = false
    end

    local function __MountBoard()
        if not __S.active then return end
        if not __S.boardOnHand then return end
        if __S.mounting then return end
        __S.mounting = true
        local __token = __S.mountToken + 1
        __S.mountToken = __token
        __HideToolOnHand()
        __CreateBoardVisual()
        __SetEffectsEnabled(true)
        local __hrp = __S.hrp
        if __hrp then
            local __farCF = __hrp.CFrame * __CFG.farBoardOffset
            local __board = __S.boardModel
            if __board then __board.CFrame = __farCF end
        end
        task.delay(__CFG.mountDelay, function()
            if not __S.active then return end
            if __S.mountToken ~= __token then return end
            __S.mounting = false
            __S.boardOnHand = false
            __S.boardFar = false
            __SetEffectsEnabled(true)
            __FadeSoundIn()
        end)
    end

    local function __Update(__dt)
        if not __S.active then return end
        local __char = __LP.Character
        if not __char then __Teardown(); return end
        local __hrp = __char:FindFirstChild("HumanoidRootPart")
        if not __hrp then __Teardown(); return end
        __S.hrp = __hrp
        if not __S.hum or __S.hum.Parent ~= __char then
            __S.hum = __char:FindFirstChildOfClass("Humanoid")
            if __S.hum then pcall(function() __S.hum.AutoRotate = false end) end
        end
        if __S.tool then
            local __bp = __LP:FindFirstChild("Backpack")
            if __S.tool.Parent == __bp then __Teardown(); return end
        end
        if not __S.initialized then
            __S.initialized = true
            __S.heightVal = 0
            __S.heightVel = 0
            local _, __curYaw, _ = __hrp.CFrame:ToOrientation()
            __S.currentYaw = __curYaw
        end
        local __now = os.clock()
        if __now >= __S.filterNextRefresh then
            __S.filterNextRefresh = __now + __CFG.filterRefreshEvery
            __RefreshFilter()
        end
        if __now >= __S.carryNextCheck then
            __S.carryNextCheck = __now + __CFG.carryCheckEvery
            local __state, __reason = __CarryState(__char)
            if __state ~= __S.carryActive then
                __S.carryActive = __state
                __S.carryReason = __reason
            end
        end
        local __board = __S.boardModel
        if not __board or not __board.Parent then
            __board = __CreateBoardVisual()
        end
        local __mv = __GetMoveVector()
        if __S.thrusters > 0 or __mv.Magnitude > 0 then
            if __mv.Magnitude > 0 then
                __S.thrusters = math.clamp(__S.thrusters + __CFG.thrusterGain, __CFG.thrusterMin, __CFG.thrusterMax)
            else
                __S.thrusters = math.clamp(__S.thrusters - __CFG.thrusterDecay, 0, __CFG.thrusterMax)
            end
        end
        if __S.lv then
            local __mass = __hrp.AssemblyMass
            if __mass < 1 then __mass = 1 end
            local __need = math.max(100000, __mass * __CFG.hoverMassFactor)
            if math.abs(__S.lv.MaxForce - __need) > 1000 then
                __S.lv.MaxForce = __need
            end
        end
        local __origin = __hrp.Position
        local __dir = Vector3.new(0, -__CFG.rayLength, 0)
        local __result = __GroundRaycast(__origin, __dir, __S.rayParams)
        local __hoverGoal = 0
        __S.grounded = false
        if __result then
            local __dist = __result.Distance
            __S.grounded = true
            local __diff = __dist - __CFG.hoverHeight
            local __curVy = __S.lv and __S.lv.VectorVelocity.Y or 0
            local __raw = -__diff * __CFG.hoverForce - __curVy * __CFG.dampingFactor
            __hoverGoal = math.clamp(__raw, -__CFG.maxHeightVel, __CFG.maxHeightVel)
        else
            __hoverGoal = -__CFG.maxHeightVel
        end
        if __S.jumpRequested then
            if __S.jumpPhase == 1 then
                __S.jumpVel = __S.jumpVel - __CFG.jumpRiseGravity * __dt
                if __S.jumpVel < 0 then __S.jumpVel = 0 end
                __S.heightVal = __S.jumpVel
                __S.heightVel = __S.jumpVel
                if __S.jumpVel <= 0 then
                    __S.jumpPhase = 2
                    __S.jumpVel = __CFG.jumpFallStartVel
                end
            elseif __S.jumpPhase == 2 then
                __S.jumpVel = __S.jumpVel - __CFG.jumpFallGravity * __dt
                __S.jumpVel = __S.jumpVel * (1 - __CFG.jumpFallDrag * __dt)
                __S.heightVal = __S.jumpVel
                __S.heightVel = __S.jumpVel
                if __S.heightVal <= 0 then
                    __S.heightVel = __S.jumpVel
                    __S.heightVal = 0
                    __S.jumpVel = 0
                    __S.jumpRequested = false
                    __S.jumpActive = false
                    __S.jumpPhase = 0
                end
            end
        else
            __S.jumpPhase = 0
            __S.heightVal, __S.heightVel = __SpringStep(__hoverGoal, __S.heightVal, __S.heightVel, __dt, __CFG.springFreq, __CFG.springDamp)
            __S.heightVal = math.clamp(__S.heightVal, -50, 49.5)
        end
        local __cam = workspace.CurrentCamera
        local __lookFlat = Vector3.new(__cam.CFrame.LookVector.X, 0, __cam.CFrame.LookVector.Z).Unit
        local __rightFlat = Vector3.new(__cam.CFrame.RightVector.X, 0, __cam.CFrame.RightVector.Z).Unit
        local __thrustVec = __lookFlat * (-__mv.Z) + __rightFlat * __mv.X
        if __thrustVec.Magnitude > 1 then __thrustVec = __thrustVec.Unit end
        if __thrustVec.Magnitude > 0 then
            __S.lastThrustDir = __thrustVec
        else
            __thrustVec = __S.lastThrustDir or Vector3.new(0, 0, 0)
        end
        if not __S.boardOnHand and not __S.boardFar and __thrustVec.Magnitude > 0.01 then
            local __targetYaw = math.atan2(-__thrustVec.X, -__thrustVec.Z)
            __RotateCharacter(__hrp, __targetYaw, __dt, __CFG.turnSpeed)
        end
        if __board then
            if __S.boardOnHand then
                __board.CFrame = CFrame.new(0, -500, 0)
            elseif __S.boardFar then
                __board.CFrame = __hrp.CFrame * __CFG.farBoardOffset
            else
                local __offset = CFrame.new(0, __CFG.boardOffsetY, 0) * CFrame.Angles(0, __CFG.boardRotationY, 0)
                __board.CFrame = __hrp.CFrame * __offset
            end
            if __board.Size ~= __CFG.customBoardSize then
                pcall(function() __board.Size = __CFG.customBoardSize end)
            end
            pcall(function()
                if __board:IsA("MeshPart") and __board.MeshSize ~= __CFG.meshSize then
                    __board.MeshSize = __CFG.meshSize
                end
            end)
        end
        if __S.boardOnHand or __S.boardFar then
            if __S.lv then __S.lv.Enabled = false end
            return
        end
        local __horizontalVelocity = __thrustVec * __S.thrusters
        local __verticalExtra = 0
        __S.climbing = false
        local __hrpBottom = __hrp.Position.Y - __hrp.Size.Y * 0.5
        local __moveDir = nil
        if __thrustVec.Magnitude > 0.05 then
            __moveDir = __thrustVec.Unit
        end
        local __wall = __ProbeWall(__hrp, __moveDir)
        local __wallStuckNow = false
        if __wall then
            local __gap = __wall.topY - __hrpBottom
            __S.wallGap = __gap
            local __pressingAway = (__moveDir ~= nil) and (__moveDir:Dot(__wall.normal) > __CFG.wallPressMin)
            local __inContact = __wall.distance <= __CFG.wallContactDist
            if __pressingAway then __S.wallLastTime = 0 end
            __wallStuckNow = __CFG.wallStickOn
                and __inContact
                and __gap > __CFG.wallMinStickGap
                and __gap > __CFG.climbRange
                and not __pressingAway
            if __inContact then
                local __into = __horizontalVelocity:Dot(__wall.normal)
                if __into < 0 then
                    __horizontalVelocity -= __wall.normal * __into
                end
                if __wallStuckNow then
                    local __tang = __horizontalVelocity.Magnitude
                    if __tang > __CFG.wallSlideMin then
                        local __target = math.max(__tang, __CFG.wallSlideSpeed)
                        if __target > __CFG.thrusterMax then __target = __CFG.thrusterMax end
                        __horizontalVelocity = __horizontalVelocity.Unit * __target
                    end
                    __horizontalVelocity += __wall.normal * (-__CFG.wallStickForce)
                end
                if __gap > 0 and __gap <= __CFG.climbRange then
                    __S.climbing = true
                    __S.climbVel = math.min(__CFG.climbSpeed * __CFG.wallClimbBoost, __gap * 6)
                    __verticalExtra = __S.climbVel
                    __horizontalVelocity += __wall.normal * (-__CFG.wallStickForce * 0.6)
                end
            end
        end
        if __wallStuckNow then
            if not __S.wallStuck then __S.wallStickSince = __now end
            __S.wallStuck = true
            __S.wallNormal = __wall.normal
            __S.wallPart = __wall.part
            __S.wallTopY = __wall.topY
            __S.wallLastTime = __now
            if not __S.jumpActive then
                __S.heightVal = 0
                __S.heightVel = 0
            end
        else
            __S.wallStuck = false
            if not __wall then
                __S.wallNormal = nil
                __S.wallPart = nil
                __S.wallGap = 0
            end
        end
        local __finalVel = __horizontalVelocity + Vector3.new(0, __S.heightVal + __verticalExtra, 0)
        if __S.lv then
            __S.lv.Enabled = true
            __S.lv.VectorVelocity = __finalVel
        end
    end

    __RunService.RenderStepped:Connect(function(__dt)
        pcall(__Update, __dt)
    end)

    _G.HoverSim = {
        start = function() __Setup() end,
        stop = function() __Teardown() end,
        mount = __MountBoard,
        move = __GetMoveVector,
        cfg = __CFG,
        carrying = function() return __S.carryActive, __S.carryReason end,
        wall = function()
            return __S.wallStuck, __S.wallGap, (__S.wallPart and tostring(__S.wallPart.Name)) or "khong"
        end,
        hover = function()
            return __S.heightVal, __S.grounded, (__S.lv and __S.lv.VectorVelocity) or Vector3.new()
        end,
    }

    do
        local __Modules = __ReplicatedStorage:FindFirstChild("Modules")
        local __Replion = {}
        local __Client = nil
        pcall(function()
            local __m = __Modules and __Modules:FindFirstChild("Replion")
            if __m then __Replion = require(__m) end
            __Client = __Replion.Client
        end)

        local function __GenerateRealisticId()
            local __chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
            local __out = {}
            for __i = 1, 16 do
                local __idx = math.random(1, #__chars)
                __out[__i] = __chars:sub(__idx, __idx)
            end
            return table.concat(__out)
        end

        local function __AlreadyOwns(__weaponName)
            if not __Client then return false end
            local __ok, __data = pcall(function() return __Client:GetReplion("Data") end)
            if not __ok or not __data then return false end
            local __ok2, __inv = pcall(function() return __data:Get("NewInventory.Items") end)
            if not __ok2 or not __inv then return false end
            for _, __list in pairs(__inv) do
                for _, __item in pairs(__list) do
                    if __item and __item.Name == __weaponName then return true end
                end
            end
            return false
        end

        local function __AddWeaponTags(__tool, __weaponName, __weaponInfo)
            local __rawName = __weaponName
            local __toolName = __weaponInfo.ToolName or __weaponName
            local __variants = {
                __rawName, __rawName:lower(), __rawName:gsub("%s+", ""), __rawName:gsub("%s+", ""):lower(),
                __toolName, __toolName:lower(), __toolName:gsub("%s+", ""), __toolName:gsub("%s+", ""):lower(),
            }
            for _, __tag in ipairs(__variants) do
                if __tag ~= "" then pcall(function() __CollectionService:AddTag(__tool, __tag) end) end
            end
        end

        local function __GiveWeapon(__weaponName)
            if not __Client then return false end
            local __Shared = __ReplicatedStorage:FindFirstChild("Shared")
            local __WeaponsData = {}
            local __w = __Shared and __Shared:FindFirstChild("Weapons")
            if __w then
                local __ok, __res = pcall(require, __w)
                if __ok and type(__res) == "table" then __WeaponsData = __res end
            end
            local __weaponInfo = __WeaponsData[__weaponName]
            if not __weaponInfo then return false end
            if __HasLoveboardToolNow() then return true end
            local __ok2, __dataReplion = pcall(function() return __Client:GetReplion("Data") end)
            if not __ok2 or not __dataReplion then return false end
            local __owns = __AlreadyOwns(__weaponName)
            if not __owns then
                local __newId = __GenerateRealisticId()
                local __newItem = { Name = __weaponName, Id = __newId, Equipped = false }
                local __ok3 = pcall(function()
                    __dataReplion:_set("NewInventory.Items.Weapon." .. __newId, __newItem)
                end)
                if not __ok3 then return false end
            end
            local __backpack = __LP:FindFirstChild("Backpack")
            if not __backpack then return false end
            local __toolName = __weaponInfo.ToolName or __weaponName
            local __toolStorage = __ReplicatedStorage:FindFirstChild("exe_storage") and __ReplicatedStorage.exe_storage:FindFirstChild("tools")
            local __realTool = nil
            if __toolStorage then
                for _, __child in pairs(__toolStorage:GetChildren()) do
                    if __child:IsA("Tool") then
                        local __ctn = __child:GetAttribute("ToolName")
                        if __ctn == __toolName or __child.Name == __toolName or __child.Name:lower() == __toolName:lower() then
                            __realTool = __child; break
                        end
                    end
                end
                if not __realTool then
                    for _, __child in pairs(__toolStorage:GetChildren()) do
                        if __child:IsA("Tool") and __child.Name:lower() == __weaponName:lower() then __realTool = __child; break end
                    end
                end
            end
            local __tool
            if __realTool then
                __tool = __realTool:Clone()
                __tool.Parent = __backpack
            else
                __tool = Instance.new("Tool")
                __tool.Name = __weaponName
                __tool.TextureId = __weaponInfo.Icon or ""
                __tool.RequiresHandle = true
                __tool.Parent = __backpack
                __tool:SetAttribute("AdminTemp", true)
                __tool:SetAttribute("OriginalWeapon", __weaponName)
                __AddWeaponTags(__tool, __weaponName, __weaponInfo)
                local __handle = Instance.new("MeshPart")
                __handle.Name = "Handle"
                __handle.Size = __CFG.customBoardSize
                __handle.Transparency = 0
                __handle.CanCollide = false
                __handle.Material = Enum.Material.Plastic
                __handle.Color = Color3.fromRGB(163, 162, 165)
                local __ok = pcall(function()
                    __handle.MeshContent = Content.fromUri(__CFG.loveboardMeshUri)
                    __handle.TextureContent = Content.fromUri(__CFG.loveboardTextureUri)
                end)
                if not __ok then
                    __handle.MeshId = __CFG.loveboardMeshUri
                    __handle.TextureID = __CFG.loveboardTextureUri
                end
                pcall(function() __handle.MeshSize = __CFG.meshSize end)
                __handle.Parent = __tool
            end
            __AddWeaponTags(__tool, __weaponName, __weaponInfo)
            if not __tool:GetAttribute("AdminTemp") then __tool:SetAttribute("AdminTemp", true) end
            if not __tool:GetAttribute("OriginalWeapon") then __tool:SetAttribute("OriginalWeapon", __weaponName) end
            return true
        end

        local __wired = {}

        local function __IsLoveboard(__tool)
            if not __tool or not __tool:IsA("Tool") then return false end
            local __nm = tostring(__tool.Name):lower()
            if __nm == "loveboard" then return true end
            local __orig = __tool:GetAttribute("OriginalWeapon")
            if __orig and tostring(__orig):lower() == "loveboard" then return true end
            return false
        end

        local function __WireTool(__tool)
            if not __tool or __wired[__tool] then return end
            __wired[__tool] = true
            if not __S.tool then
                __S.tool = __tool
                __ShowToolOnHand()
            end
            pcall(function()
                __tool.Activated:Connect(function()
                    if __S.active and not __S.boardOnHand then
                        _G.HoverSim.stop()
                    else
                        if not __S.active then
                            _G.HoverSim.start()
                            task.wait(0.05)
                        end
                        _G.HoverSim.mount()
                    end
                end)
                __tool.Unequipped:Connect(function()
                    if __S.active then _G.HoverSim.stop() end
                end)
            end)
        end

        local function __Scan()
            pcall(function()
                local __char = __LP.Character
                if __char then
                    for _, __ch in ipairs(__char:GetChildren()) do
                        if __IsLoveboard(__ch) then
                            __WireTool(__ch)
                            if not __S.tool then
                                __S.tool = __ch
                                __ShowToolOnHand()
                            end
                        end
                    end
                end
                local __bp = __LP:FindFirstChild("Backpack")
                if __bp then
                    for _, __ch in ipairs(__bp:GetChildren()) do
                        if __IsLoveboard(__ch) then
                            __WireTool(__ch)
                            if not __S.tool then
                                __S.tool = __ch
                                __ShowToolOnHand()
                            end
                        end
                    end
                end
                if not __HasLoveboardToolNow() and __Client then
                    pcall(function() _G.HoverSim.giveLoveboard() end)
                end
            end)
        end

        task.spawn(function()
            while true do
                __Scan()
                task.wait(0.25)
            end
        end)

        __LP.CharacterAdded:Connect(function()
            __wired = {}
            task.wait(0.3)
            __Scan()
        end)

        _G.HoverSim.giveLoveboard = function()
            return __GiveWeapon("Loveboard")
        end
    end

    task.spawn(function()
        for __attempt = 1, 20 do
            pcall(function()
                _G.HoverSim.giveLoveboard()
            end)
            task.wait(0.25)
            if __HasLoveboardToolNow() then break end
        end
    end)
end

local loveboardLoaded = false

OpLoveBtn.MouseButton1Click:Connect(function()
    if loveboardLoaded then
        OpStatus.Text = "Đã nhận Loveboard"
        OpStatus.TextColor3 = tOp.accent
        return
    end
    loveboardLoaded = true
    tween(OpLoveRow, 0.15, {BackgroundTransparency = 0.1})
    tween(OpLoveStroke, 0.15, {Color = tOp.accent, Transparency = 0})
    OpStatus.Text = "Đang nhận Loveboard..."
    OpStatus.TextColor3 = tOp.accent
    task.spawn(function()
        local ok, err = pcall(RunLoveboard)
        if ok then
            OpStatus.Text = "Đã nhận Loveboard"
            OpStatus.TextColor3 = tOp.accent
        else
            loveboardLoaded = false
            OpStatus.Text = "Không nhận được Loveboard"
            OpStatus.TextColor3 = Color3.fromRGB(255, 120, 120)
            tween(OpLoveRow, 0.15, {BackgroundTransparency = 0.3})
            tween(OpLoveStroke, 0.15, {Color = tOp.elementStroke, Transparency = 0.4})
        end
    end)
end)

table.insert(TH.themeRefreshers, function(t)
    OpHeader.TextColor3 = t.accent
    if OpStatus then OpStatus.TextColor3 = t.subText or Color3.fromRGB(180,180,180) end
    OpLoveRow.BackgroundColor3 = t.elementBackground
    OpLoveBtn.TextColor3 = t.accent
    if not loveboardLoaded then
        OpLoveStroke.Color = t.elementStroke
        if OpStatus then OpStatus.TextColor3 = t.subText or Color3.fromRGB(180,180,180) end
    end
end)
