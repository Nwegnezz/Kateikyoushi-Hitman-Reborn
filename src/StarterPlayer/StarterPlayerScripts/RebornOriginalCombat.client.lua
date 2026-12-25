--!strict
-- Reborn Fan Reboot | Original-Style Combat Alpha 0.2
-- Solo, client-side playtest. The Roblox avatar is hidden and used only as a native
-- movement/jump input proxy. Exactly one custom team-fighter model is rendered.
-- Do not use this client-owned combat simulation for public multiplayer or PvP.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- The default Roblox PlayerList can overlap the custom Enemy/Boss HP panel.
-- Hide only PlayerList; leave the Roblox top bar and mobile navigation untouched.
task.spawn(function()
    for _ = 1, 12 do
        local ok = pcall(function()
            StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
        end)
        if ok then break end
        task.wait(0.25)
    end
end)

local C = {
    SwitchCooldown = 4,
    ManaMax = 100, ManaRegen = 5, ManaPerHit = 3,
    StaminaMax = 100, StaminaRegen = 15, DashCost = 25,
    DashDuration = 0.38, PerfectWindow = 0.35,
    AttackInterval = 0.34, ComboWindow = 1.0,
    AttackRange = 17, DepthLimit = 10,
}
local DEFINITIONS = {
    {
        Name="Flame Striker", Short="FS", Color=Color3.fromRGB(195,77,47), Accent=Color3.fromRGB(255,177,91),
        MaxHP=1000, UltimateDamage=280,
        Skills={
            {Name="Blaze Cut",Cost=25,Cooldown=4,Damage=88,Kind="Single"},
            {Name="Flame Burst",Cost=30,Cooldown=8,Damage=112,Kind="AoE"},
            {Name="Rising Inferno",Cost=40,Cooldown=12,Damage=155,Kind="Launch"},
        },
    },
    {
        Name="Volt Assault", Short="VA", Color=Color3.fromRGB(54,123,174), Accent=Color3.fromRGB(125,219,255),
        MaxHP=1000, UltimateDamage=265,
        Skills={
            {Name="Volt Jab",Cost=25,Cooldown=4,Damage=92,Kind="Single"},
            {Name="Recovery Spark",Cost=30,Cooldown=10,Heal=270,Kind="Heal"},
            {Name="Thunder Field",Cost=40,Cooldown=12,Damage=148,Kind="AoE"},
        },
    },
    {
        Name="Earth Guardian", Short="EG", Color=Color3.fromRGB(74,125,85), Accent=Color3.fromRGB(180,220,145),
        MaxHP=1000, UltimateDamage=255,
        Skills={
            {Name="Guard Break",Cost=25,Cooldown=5,Damage=90,Kind="Single",Stagger=1.1},
            {Name="Guardian Pulse",Cost=30,Cooldown=11,Heal=240,Kind="Heal"},
            {Name="Quake",Cost=40,Cooldown=13,Damage=150,Kind="Launch"},
        },
    },
}

local worldOld=workspace:FindFirstChild("RebornOriginalAlphaWorld")
if worldOld then worldOld:Destroy() end
local world=Instance.new("Folder")
world.Name="RebornOriginalAlphaWorld"
world.Parent=workspace

local function part(parent,name,size,cf,color,material,shape,transparency)
    local p=Instance.new("Part")
    p.Name=name; p.Size=size; p.CFrame=cf; p.Color=color
    p.Material=material or Enum.Material.SmoothPlastic
    p.Shape=shape or Enum.PartType.Block
    p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false
    p.CastShadow=true; p.Transparency=transparency or 0
    p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
    p.Parent=parent
    return p
end
local function billboard(parent,value,color,width)
    local gui=Instance.new("BillboardGui")
    gui.Size=UDim2.fromOffset(width or 170,30)
    gui.StudsOffset=Vector3.new(0,5.1,0)
    gui.AlwaysOnTop=true
    gui.Parent=parent
    local label=Instance.new("TextLabel")
    label.Size=UDim2.fromScale(1,1); label.BackgroundTransparency=1
    label.Text=value; label.TextColor3=color; label.TextStrokeTransparency=0.2
    label.Font=Enum.Font.GothamBold; label.TextSize=13; label.Parent=gui
    return label
end
local function fx(position,color,size)
    local orb=part(world,"CombatEffect",Vector3.new(1,1,1)*(size or 1.8),CFrame.new(position),color,Enum.Material.Neon,Enum.PartType.Ball,0.15)
    TweenService:Create(orb,TweenInfo.new(0.27,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=orb.Size*3,Transparency=1}):Play()
    task.delay(0.3,function() if orb.Parent then orb:Destroy() end end)
end

-- Side-scrolling course: Zone 1, Zone 2, then Boss Room.
local floor=part(world,"ArenaFloor",Vector3.new(330,1,30),CFrame.new(92,-0.5,0),Color3.fromRGB(42,48,55),Enum.Material.Slate)
floor.CanCollide=true
local rear=part(world,"RearBoundary",Vector3.new(330,22,1),CFrame.new(92,10,-15),Color3.fromRGB(28,37,47),Enum.Material.Concrete)
local front=part(world,"FrontBoundary",Vector3.new(330,22,1),CFrame.new(92,10,15),Color3.fromRGB(28,37,47),Enum.Material.Concrete,Enum.PartType.Block,1)
rear.CanCollide=true
front.CanCollide=true
front.CanTouch=false
front.CanQuery=false
front.CastShadow=false
for i=0,2 do
    local center=-5+i*90
    part(world,"ZoneFloorAccent"..i,Vector3.new(82,0.08,0.3),CFrame.new(center,0.03,0),Color3.fromRGB(166,125,73),Enum.Material.Neon)
    local p1=part(world,"ZonePillarA"..i,Vector3.new(1.2,15,1.2),CFrame.new(center-42,7.5,-12.7),Color3.fromRGB(47,60,72),Enum.Material.Concrete)
    local p2=part(world,"ZonePillarB"..i,Vector3.new(1.2,15,1.2),CFrame.new(center+42,7.5,-12.7),Color3.fromRGB(47,60,72),Enum.Material.Concrete)
    p1.CanCollide=true; p2.CanCollide=true
end

local state={
    Zone=1, Wave=1, GateOpen=false, GateX=34, ZoneMinX=-48, ZoneMaxX=34, ZoneStartX=-40,
    Active=1, LastFacing=1, SwitchCD=0, Combo=0, ComboUntil=0, ComboMastery=0,
    AttackHeld=false, AttackTimer=0, DashUntil=0, PerfectTarget=nil,
    Stamina=C.StaminaMax, Potions=3, Enemies={}, ActiveVisual=nil,
    Proxy=nil, Humanoid=nil, Root=nil, GroundY=3, Facing=1,
    Transitioning=false, Won=false, Lost=false, Objective="", Message="", MessageUntil=0, Difficulty="NORMAL",
}
local members={}
for i,definition in ipairs(DEFINITIONS) do
    members[i]={Definition=definition,HP=definition.MaxHP,Mana=C.ManaMax,Ultimate=0,SkillCD={0,0,0}}
end

local function showMessage(value,duration)
    state.Message=value
    state.MessageUntil=os.clock()+(duration or 1.5)
end

-- The player-controlled Roblox Character IS the active Reborn fighter.
-- No hidden proxy and no detached display model are used in this version.
-- Switching updates the appearance on the same Humanoid character that receives input,
-- movement, jump, physics, and animation. Character details are welded directly to body parts.

local function removeAvatarExtras(character)
    local oldDetails=character:FindFirstChild("RebornFighterDetails")
    if oldDetails then oldDetails:Destroy() end
    for _,child in ipairs(character:GetChildren()) do
        if child:IsA("Accessory") or child:IsA("Shirt") or child:IsA("Pants") or child:IsA("ShirtGraphic") then
            child:Destroy()
        end
    end
end

local function addWeldedDetail(character,folder,basePart,name,size,offset,color,material)
    if not basePart then return nil end
    local detail=Instance.new("Part")
    detail.Name=name
    detail.Size=size
    detail.CFrame=basePart.CFrame*CFrame.new(offset)
    detail.Color=color
    detail.Material=material or Enum.Material.SmoothPlastic
    detail.Anchored=false
    detail.CanCollide=false
    detail.CanTouch=false
    detail.CanQuery=false
    detail.Massless=true
    detail.CastShadow=false
    detail.Parent=folder
    local weld=Instance.new("WeldConstraint")
    weld.Part0=basePart
    weld.Part1=detail
    weld.Parent=detail
    return detail
end

local function applyFighterAppearance(character,index)
    local definition=DEFINITIONS[index]
    removeAvatarExtras(character)

    local bodyColors=character:FindFirstChildOfClass("BodyColors")
    if not bodyColors then
        bodyColors=Instance.new("BodyColors")
        bodyColors.Parent=character
    end
    local skin=Color3.fromRGB(232,190,158)
    local dark=Color3.fromRGB(29,34,42)
    bodyColors.HeadColor3=skin
    bodyColors.TorsoColor3=definition.Color
    bodyColors.LeftArmColor3=definition.Color
    bodyColors.RightArmColor3=definition.Color
    bodyColors.LeftLegColor3=dark
    bodyColors.RightLegColor3=dark

    -- Apply color directly as a fallback for custom avatar bodies without BodyColors support.
    for _,object in ipairs(character:GetChildren()) do
        if object:IsA("BasePart") then
            if object.Name=="Head" then object.Color=skin
            elseif string.find(object.Name,"Torso") or object.Name=="Torso" then object.Color=definition.Color
            elseif string.find(object.Name,"Arm") then object.Color=definition.Color
            elseif string.find(object.Name,"Leg") then object.Color=dark end
        end
    end

    local details=Instance.new("Folder")
    details.Name="RebornFighterDetails"
    details.Parent=character
    local head=character:FindFirstChild("Head")
    local torso=character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
    local lowerTorso=character:FindFirstChild("LowerTorso") or torso

    -- Original placeholder styling: these parts are welded to the real avatar rig,
    -- so they animate and move with the player instead of being a separate model.
    if head then
        addWeldedDetail(character,details,head,"FighterHairBase",Vector3.new(1.65,0.48,1.45),Vector3.new(0,0.7,0),definition.Accent,Enum.Material.SmoothPlastic)
        addWeldedDetail(character,details,head,"FighterHairSpikeL",Vector3.new(0.52,0.85,0.65),Vector3.new(-0.48,1.0,0.05),definition.Accent,Enum.Material.Neon)
        addWeldedDetail(character,details,head,"FighterHairSpikeR",Vector3.new(0.52,0.85,0.65),Vector3.new(0.48,1.0,0.05),definition.Accent,Enum.Material.Neon)
        local nameTag=Instance.new("BillboardGui")
        nameTag.Name="ActiveFighterName"
        nameTag.Size=UDim2.fromOffset(190,28)
        nameTag.StudsOffset=Vector3.new(0,2.1,0)
        nameTag.AlwaysOnTop=true
        nameTag.Adornee=head
        nameTag.Parent=details
        local nameLabel=Instance.new("TextLabel")
        nameLabel.Size=UDim2.fromScale(1,1)
        nameLabel.BackgroundTransparency=1
        nameLabel.Text=definition.Name
        nameLabel.TextColor3=Color3.new(1,1,1)
        nameLabel.TextStrokeColor3=Color3.new(0,0,0)
        nameLabel.TextStrokeTransparency=0.18
        nameLabel.Font=Enum.Font.GothamBold
        nameLabel.TextSize=13
        nameLabel.Parent=nameTag
    end

    if torso then
        addWeldedDetail(character,details,torso,"FighterChestPlate",Vector3.new(1.05,1.0,0.16),Vector3.new(0,0.05,-torso.Size.Z/2-0.07),definition.Accent,Enum.Material.Metal)
        addWeldedDetail(character,details,torso,"FighterShoulderL",Vector3.new(0.68,0.5,1.05),Vector3.new(-0.72,0.52,0),definition.Color,Enum.Material.Metal)
        addWeldedDetail(character,details,torso,"FighterShoulderR",Vector3.new(0.68,0.5,1.05),Vector3.new(0.72,0.52,0),definition.Color,Enum.Material.Metal)
    end
    if lowerTorso then
        addWeldedDetail(character,details,lowerTorso,"FighterBelt",Vector3.new(1.9,0.22,1.05),Vector3.new(0,-0.46,0),definition.Accent,Enum.Material.Metal)
    end
end

local function setupPlayableCharacter(character)
    state.Proxy=character
    local humanoid=character:WaitForChild("Humanoid")
    local root=character:WaitForChild("HumanoidRootPart")
    state.Humanoid=humanoid
    state.Root=root
    humanoid.WalkSpeed=19
    humanoid.UseJumpPower=true
    humanoid.JumpPower=48
    humanoid.AutoRotate=false
    humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
    humanoid.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff
    humanoid.BreakJointsOnDeath=false
    humanoid.NameDisplayDistance=0
    root.CFrame=CFrame.lookAt(
        Vector3.new(state.ZoneStartX,math.max(root.Position.Y,3.1),0),
        Vector3.new(state.ZoneStartX+1,math.max(root.Position.Y,3.1),0)
    )
    state.LastFacing=1
    state.GroundY=root.Position.Y
    state.ActiveVisual=character
    applyFighterAppearance(character,state.Active)
end

local firstCharacter=player.Character or player.CharacterAdded:Wait()
setupPlayableCharacter(firstCharacter)
player.CharacterAdded:Connect(function(character)
    task.wait(0.15)
    setupPlayableCharacter(character)
end)
player.CharacterAppearanceLoaded:Connect(function(character)
    if character==player.Character then
        task.wait(0.05)
        applyFighterAppearance(character,state.Active)
    end
end)
if UIS.TouchEnabled then
    pcall(function() playerGui.ScreenOrientation=Enum.ScreenOrientation.LandscapeSensor end)
end

local function setVisibleFighter(index)
    -- This is now a real character switch in the player's controlled Character,
    -- not the creation/destruction of an unconnected visual Model.
    if not state.Proxy or not state.Humanoid or not state.Root then
        state.Active=index
        return
    end
    state.Active=index
    state.ActiveVisual=state.Proxy
    applyFighterAppearance(state.Proxy,index)
    fx(state.Root.Position+Vector3.new(0,2,0),DEFINITIONS[index].Accent,3)
end

local function placeCharacter(x,y,z)
    if not state.Root then return end
    local position=Vector3.new(x,y,z)
    state.Root.CFrame=CFrame.lookAt(position,position+Vector3.new(state.Facing,0,0))
    state.LastFacing=state.Facing
end

local function updateVisibleFighter()
    if not state.Proxy or not state.Root then return end
    local closest,bestDistance
    for _,enemy in ipairs(state.Enemies) do
        if enemy.HP>0 and enemy.Model and enemy.Model.Parent then
            local p=enemy.Model:GetPivot().Position
            local dist=(Vector2.new(p.X,p.Z)-Vector2.new(state.Root.Position.X,state.Root.Position.Z)).Magnitude
            if not bestDistance or dist<bestDistance then
                closest=enemy
                bestDistance=dist
            end
        end
    end
    if closest then
        local targetX=closest.Model:GetPivot().Position.X
        state.Facing=targetX>=state.Root.Position.X and 1 or -1
    end
    -- Rotate the actual player character root. All rig parts and welded details follow it.
    if state.LastFacing~=state.Facing then
        state.Root.CFrame=CFrame.lookAt(
            state.Root.Position,
            state.Root.Position+Vector3.new(state.Facing,0,0)
        )
        state.LastFacing=state.Facing
    end
end

local WAVE_DATA={
    [1]={
        {
            {Name="Cinder Mob",HP=250,Color=Color3.fromRGB(154,90,68),X=-9,Z=-2,Damage=52},
            {Name="Cinder Mob",HP=250,Color=Color3.fromRGB(154,90,68),X=2,Z=2,Damage=52},
            {Name="Guard Mob",HP=340,Color=Color3.fromRGB(103,91,80),X=13,Z=0,Damage=60},
        },
        {
            {Name="Cinder Mob",HP=290,Color=Color3.fromRGB(154,90,68),X=3,Z=-3,Damage=55},
            {Name="Guard Mob",HP=380,Color=Color3.fromRGB(103,91,80),X=14,Z=3,Damage=62},
            {Name="Volt Mob",HP=315,Color=Color3.fromRGB(72,116,151),X=24,Z=0,Damage=57},
        },
    },
    [2]={
        {
            {Name="Volt Mob",HP=330,Color=Color3.fromRGB(72,116,151),X=55,Z=-3,Damage=60},
            {Name="Guard Mob",HP=400,Color=Color3.fromRGB(103,91,80),X=67,Z=3,Damage=65},
            {Name="Cinder Mob",HP=330,Color=Color3.fromRGB(154,90,68),X=78,Z=0,Damage=60},
        },
        {
            {Name="Volt Mob",HP=370,Color=Color3.fromRGB(72,116,151),X=80,Z=-3,Damage=65},
            {Name="Guard Mob",HP=440,Color=Color3.fromRGB(103,91,80),X=91,Z=3,Damage=68},
            {Name="Cinder Mob",HP=370,Color=Color3.fromRGB(154,90,68),X=103,Z=0,Damage=65},
            {Name="Guard Mob",HP=420,Color=Color3.fromRGB(103,91,80),X=113,Z=-2,Damage=70},
        },
    },
}

local function makeEnemy(definition,boss)
    local model=Instance.new("Model")
    model.Name=definition.Name
    model.Parent=world
    local pivot=part(model,"Pivot",Vector3.new(0.2,0.2,0.2),CFrame.new(definition.X,3,definition.Z),definition.Color,nil,nil,1)
    model.PrimaryPart=pivot
    part(model,"Body",boss and Vector3.new(5.2,6.3,3) or Vector3.new(3.2,4.2,2.5),CFrame.new(definition.X,3,definition.Z),definition.Color,Enum.Material.Metal)
    part(model,"Head",boss and Vector3.new(2.7,2.7,2.7) or Vector3.new(1.9,1.9,1.9),CFrame.new(definition.X,boss and 6.5 or 5.6,definition.Z),Color3.fromRGB(193,166,150),Enum.Material.Metal,Enum.PartType.Ball)
    part(model,"Core",boss and Vector3.new(1.5,1.5,0.5) or Vector3.new(0.8,0.8,0.35),CFrame.new(definition.X,3.4,definition.Z+1.4),Color3.fromRGB(255,190,93),Enum.Material.Neon)
    if boss then
        part(model,"ShoulderL",Vector3.new(1.8,1.6,3.4),CFrame.new(definition.X-3.1,4.6,definition.Z),definition.Color,Enum.Material.Metal)
        part(model,"ShoulderR",Vector3.new(1.8,1.6,3.4),CFrame.new(definition.X+3.1,4.6,definition.Z),definition.Color,Enum.Material.Metal)
    end
    billboard(pivot,definition.Name,boss and Color3.fromRGB(255,205,160) or Color3.new(1,1,1),boss and 220 or 160)
    return {
        Model=model,Name=definition.Name,HP=definition.HP,MaxHP=definition.HP,Boss=boss or false,
        Phase=1,Stagger=0,Telegraph=0,TelegraphMax=0.9,NextAttack=(state.Difficulty=="CHALLENGE" and 1.4 or 2)+math.random()*1.2,
        AttackType="Strike",AttackDamage=definition.Damage or 55,WeakCycle=8,Defeated=false,
    }
end

local function liveEnemies()
    local list={}
    for _,enemy in ipairs(state.Enemies) do
        if enemy.HP>0 and enemy.Model and enemy.Model.Parent then table.insert(list,enemy) end
    end
    return list
end

local function nearestEnemy()
    if not state.Root then return nil,math.huge end
    local best,distance
    for _,enemy in ipairs(liveEnemies()) do
        local p=enemy.Model:GetPivot().Position
        local d=(Vector2.new(p.X,p.Z)-Vector2.new(state.Root.Position.X,state.Root.Position.Z)).Magnitude
        if not distance or d<distance then best=enemy; distance=d end
    end
    return best,distance or math.huge
end

local function updateObjective()
    if state.Zone==1 then
        state.Objective=state.GateOpen and "AREA CLEAR  ·  FOLLOW THE ARROW" or ("ZONE 1  ·  WAVE "..state.Wave.."/2  ·  DEFEAT ALL ENEMIES")
    elseif state.Zone==2 then
        state.Objective=state.GateOpen and "AREA CLEAR  ·  FOLLOW THE ARROW" or ("ZONE 2  ·  WAVE "..state.Wave.."/2  ·  DEFEAT ALL ENEMIES")
    else
        state.Objective="BOSS ROOM  ·  DEFEAT THE BOSS"
    end
end

local gateMarker=nil
local function createGateArrow(x)
    local marker=Instance.new("Model"); marker.Name="NextAreaArrow"; marker.Parent=world
    local post=part(marker,"ArrowPost",Vector3.new(0.35,5,0.35),CFrame.new(x,2.5,0),Color3.fromRGB(223,184,111),Enum.Material.Neon)
    part(marker,"ArrowHead",Vector3.new(2.5,0.45,0.55),CFrame.new(x+1,5,0),Color3.fromRGB(255,220,145),Enum.Material.Neon)
    part(marker,"ArrowLeft",Vector3.new(1.5,0.4,0.45),CFrame.new(x+0.7,5.5,0)*CFrame.Angles(0,0,math.rad(35)),Color3.fromRGB(255,220,145),Enum.Material.Neon)
    part(marker,"ArrowRight",Vector3.new(1.5,0.4,0.45),CFrame.new(x+0.7,4.5,0)*CFrame.Angles(0,0,math.rad(-35)),Color3.fromRGB(255,220,145),Enum.Material.Neon)
    billboard(post,"NEXT AREA  →",Color3.fromRGB(255,230,175),150)
    return marker
end

local function spawnWave(zone,wave)
    state.Enemies={}
    for _,definition in ipairs(WAVE_DATA[zone][wave]) do
        table.insert(state.Enemies,makeEnemy(definition,false))
    end
    state.Wave=wave; state.GateOpen=false; state.Transitioning=false
    updateObjective()
    showMessage("ZONE "..zone.."  ·  WAVE "..wave,1.5)
end

local function spawnBoss()
    state.Enemies={}
    table.insert(state.Enemies,makeEnemy({
        Name="Arena Guardian",HP=2400,Damage=105,Color=Color3.fromRGB(120,64,76),X=177,Z=0,
    },true))
    state.GateOpen=false; state.Transitioning=false
    updateObjective()
    showMessage("BOSS ROOM  ·  PREPARE FOR BATTLE",2)
end

local function transitionZone()
    if state.Transitioning then return end
    state.Transitioning=true
    if gateMarker then gateMarker:Destroy(); gateMarker=nil end
    if state.Zone==1 then
        state.Zone=2; state.ZoneStartX=43; state.ZoneMinX=38; state.ZoneMaxX=124; state.GateX=122
        placeCharacter(43,state.Root.Position.Y,0)
        spawnWave(2,1)
    elseif state.Zone==2 then
        state.Zone=3; state.ZoneStartX=131; state.ZoneMinX=126; state.ZoneMaxX=204; state.GateX=204
        placeCharacter(131,state.Root.Position.Y,0)
        spawnBoss()
    end
    state.Transitioning=false
end

local function openNextGate()
    if state.Transitioning or state.GateOpen or state.Zone==3 then return end
    state.Transitioning=true
    task.delay(1.25,function()
        if state.Won or state.Lost then return end
        if state.Wave<2 then
            spawnWave(state.Zone,state.Wave+1)
        else
            state.GateOpen=true
            state.ZoneMaxX=state.GateX+12
            if gateMarker then gateMarker:Destroy() end
            gateMarker=createGateArrow(state.GateX)
            updateObjective()
            showMessage("AREA CLEAR  ·  MOVE TO THE ARROW",2.6)
            state.Transitioning=false
        end
    end)
end

local function updateBossPhase(enemy)
    if not enemy.Boss then return end
    local ratio=enemy.HP/enemy.MaxHP
    local newPhase=ratio<=0.32 and 3 or ratio<=0.68 and 2 or 1
    if newPhase~=enemy.Phase then
        enemy.Phase=newPhase
        local color=newPhase==2 and Color3.fromRGB(167,83,57) or Color3.fromRGB(184,58,73)
        for _,object in ipairs(enemy.Model:GetChildren()) do
            if object:IsA("BasePart") and (object.Name=="Body" or object.Name=="ShoulderL" or object.Name=="ShoulderR") then object.Color=color end
        end
        fx(enemy.Model:GetPivot().Position+Vector3.new(0,4,0),Color3.fromRGB(255,102,77),5)
        showMessage("BOSS PHASE "..newPhase,2)
    end
end

local function damageEnemy(enemy,amount,label,options)
    if not enemy or enemy.HP<=0 then return end
    options=options or {}
    local member=members[state.Active]
    local damage=math.floor(amount*(enemy.Stagger>0 and 1.2 or 1))
    enemy.HP=math.max(0,enemy.HP-damage)
    if options.Stagger then
        enemy.Stagger=math.max(enemy.Stagger,options.Stagger)
        enemy.Telegraph=0
        if enemy.Warning then enemy.Warning:Destroy(); enemy.Warning=nil end
    end
    if options.Launch then
        enemy.Model:PivotTo(enemy.Model:GetPivot()+Vector3.new(0,2,0))
        task.delay(0.18,function()
            if enemy.Model and enemy.Model.Parent and enemy.HP>0 then enemy.Model:PivotTo(enemy.Model:GetPivot()-Vector3.new(0,2,0)) end
        end)
    end
    if options.Knockback then
        local sign=enemy.Model:GetPivot().Position.X>=state.Root.Position.X and 1 or -1
        enemy.Model:PivotTo(enemy.Model:GetPivot()+Vector3.new(sign*2,0,0))
    end
    member.Ultimate=math.min(100,member.Ultimate+(options.UltimateGain==nil and 4 or options.UltimateGain))
    member.Mana=math.min(C.ManaMax,member.Mana+(options.ManaGain or 0))
    fx(enemy.Model:GetPivot().Position+Vector3.new(0,3,0),DEFINITIONS[state.Active].Accent,1.7)
    updateBossPhase(enemy)
    if enemy.HP<=0 then
        enemy.Defeated=true
        enemy.Model:Destroy()
        showMessage(enemy.Name.." DEFEATED",1)
        if #liveEnemies()==0 then
            if state.Zone<3 then openNextGate()
            else state.Won=true; showMessage("STAGE CLEAR",100) end
        end
    end
end

local function damageAll(amount,label)
    local targets=liveEnemies()
    for _,enemy in ipairs(targets) do damageEnemy(enemy,amount,label,{Stagger=0.8,Launch=true,UltimateGain=0}) end
end

local function normalAttack()
    if state.Won or state.Lost then return end
    local enemy,distance=nearestEnemy()
    if not enemy or distance>C.AttackRange then return end
    local now=os.clock()
    if now>state.ComboUntil then state.Combo=0 end
    state.Combo+=1
    if state.Combo>4 then state.Combo=1 end
    state.ComboUntil=now+C.ComboWindow
    state.ComboMastery+=1
    local stage=state.ComboMastery>=24 and 3 or state.ComboMastery>=10 and 2 or 1
    local damage=({34,43,57,79})[state.Combo]*(stage==1 and 1 or stage==2 and 1.12 or 1.27)
    local finisher=state.Combo==4
    damageEnemy(enemy,damage,"NORMAL ATTACK",{Knockback=finisher and stage>=2,Launch=finisher and stage>=3,ManaGain=C.ManaPerHit,UltimateGain=4})
    state.AttackTimer=C.AttackInterval
    showMessage("COMBO  "..state.Combo.."  ·  STAGE "..stage,0.5)
end

local function skill(index)
    if state.Won or state.Lost then return end
    local member=members[state.Active]
    local ability=DEFINITIONS[state.Active].Skills[index]
    if not ability then return end
    if member.SkillCD[index]>0 then showMessage("SKILL RECHARGING",0.7); return end
    if member.Mana<ability.Cost then showMessage("NOT ENOUGH MANA",0.8); return end
    member.Mana-=ability.Cost
    member.SkillCD[index]=ability.Cooldown
    member.Ultimate=math.min(100,member.Ultimate+9)
    if ability.Kind=="Heal" then
        local before=member.HP
        member.HP=math.min(DEFINITIONS[state.Active].MaxHP,member.HP+ability.Heal)
        showMessage(ability.Name.."  ·  +"..math.floor(member.HP-before).." HP",1)
        fx(state.Root.Position+Vector3.new(0,3,0),Color3.fromRGB(115,232,151),2.3)
    elseif ability.Kind=="AoE" then
        damageAll(ability.Damage,ability.Name)
        showMessage(ability.Name,0.8)
    else
        local enemy,distance=nearestEnemy()
        if enemy and distance<=C.AttackRange+5 then
            damageEnemy(enemy,ability.Damage,ability.Name,{Stagger=ability.Stagger,Launch=ability.Kind=="Launch",Knockback=true,UltimateGain=0})
        else
            showMessage("NO ENEMY IN RANGE",0.8)
        end
    end
end

local function ultimate()
    if state.Won or state.Lost then return end
    local member=members[state.Active]
    if member.Ultimate<100 then showMessage("ULTIMATE GAUGE NOT FULL",0.8); return end
    member.Ultimate=0
    damageAll(DEFINITIONS[state.Active].UltimateDamage,DEFINITIONS[state.Active].Name.." ULTIMATE")
    fx(state.Root.Position+Vector3.new(0,3,0),DEFINITIONS[state.Active].Accent,4)
    showMessage(DEFINITIONS[state.Active].Name.."  ·  ULTIMATE",1.4)
end

local function potion()
    if state.Potions<=0 or state.Won or state.Lost then return end
    local member=members[state.Active]
    if member.HP<=0 or member.HP>=DEFINITIONS[state.Active].MaxHP then return end
    local before=member.HP
    member.HP=math.min(DEFINITIONS[state.Active].MaxHP,member.HP+350)
    state.Potions-=1
    showMessage("RECOVERY ITEM  ·  +"..math.floor(member.HP-before).." HP",1)
end

local function switchCharacter(index,emergency)
    if index==state.Active or index<1 or index>3 or state.Won or state.Lost then return end
    if not emergency and state.SwitchCD>0 then return end
    if members[index].HP<=0 then showMessage("CHARACTER KNOCKED OUT",0.8); return end
    local previous=state.Active
    state.SwitchCD=emergency and 0 or C.SwitchCooldown
    setVisibleFighter(index)
    local enemy,distance=nearestEnemy()
    if enemy and distance<=C.AttackRange+6 then
        damageEnemy(enemy,({78,84,90})[index],"UNIQUE SWITCH ATTACK",{Stagger=0.35,Knockback=true,UltimateGain=8,ManaGain=4})
    end
    showMessage(DEFINITIONS[previous].Short.."  →  "..DEFINITIONS[index].Short.."  ·  SWITCH ATTACK",1.1)
end

local function dash()
    if state.Won or state.Lost or state.Stamina<C.DashCost or not state.Root then return end
    state.Stamina-=C.DashCost
    state.DashUntil=os.clock()+C.DashDuration
    state.PerfectTarget=nil
    for _,enemy in ipairs(liveEnemies()) do
        if enemy.Telegraph>0 and enemy.Telegraph<=C.PerfectWindow and enemy.Telegraph>=0.08 then
            state.PerfectTarget=enemy
            break
        end
    end
    local velocity=state.Root.AssemblyLinearVelocity
    state.Root.AssemblyLinearVelocity=Vector3.new(state.Facing*48,velocity.Y,velocity.Z)
    if state.PerfectTarget then
        members[state.Active].Ultimate=math.min(100,members[state.Active].Ultimate+20)
        showMessage("PERFECT DODGE",1)
    end
end

local function jumpAvoids()
    if not state.Humanoid or not state.Root then return false end
    local s=state.Humanoid:GetState()
    return s==Enum.HumanoidStateType.Jumping or s==Enum.HumanoidStateType.Freefall or state.Root.Position.Y>state.GroundY+1.4
end

local function playerHit(amount)
    local member=members[state.Active]
    if member.HP<=0 then return end
    member.HP=math.max(0,member.HP-amount)
    member.Ultimate=math.min(100,member.Ultimate+12)
    showMessage("-"..math.floor(amount).." HP",0.8)
    if member.HP<=0 then
        local nextIndex=nil
        for offset=1,3 do
            local candidate=((state.Active+offset-1)%3)+1
            if members[candidate].HP>0 then nextIndex=candidate; break end
        end
        if nextIndex then
            showMessage(DEFINITIONS[state.Active].Name.." KO",0.7)
            switchCharacter(nextIndex,true)
        else
            state.Lost=true
            showMessage("GAME OVER",100)
        end
    end
end

local function updateEnemies(dt)
    for _,enemy in ipairs(liveEnemies()) do
        enemy.Stagger=math.max(0,enemy.Stagger-dt)
        if not enemy.Boss and enemy.Stagger<=0 and enemy.Telegraph<=0 then
            local p=enemy.Model:GetPivot().Position
            local direction=Vector3.new(state.Root.Position.X-p.X,0,state.Root.Position.Z-p.Z)
            if direction.Magnitude>7.5 then enemy.Model:PivotTo(enemy.Model:GetPivot()+direction.Unit*(3.6*dt)) end
        end
        if enemy.Stagger<=0 then
            if enemy.Telegraph<=0 then
                enemy.NextAttack-=dt
                if enemy.NextAttack<=0 then
                    enemy.TelegraphMax=enemy.Boss and (enemy.Phase==3 and 0.68 or 0.88) or 0.95
                    enemy.Telegraph=enemy.TelegraphMax
                    enemy.AttackType=(enemy.Boss and enemy.Phase>=2 and math.random()<0.55) and "Sweep" or "Strike"
                    enemy.NextAttack=(enemy.Boss and (enemy.Phase==3 and 2.7 or enemy.Phase==2 and 3.5 or 4.5) or 4.4+math.random())*(state.Difficulty=="CHALLENGE" and 0.78 or 1)
                    fx(enemy.Model:GetPivot().Position+Vector3.new(0,5,0),Color3.fromRGB(225,75,65),enemy.Boss and 2.8 or 1.7)
                    showMessage(enemy.AttackType=="Sweep" and "BOSS SWEEP INCOMING  ·  JUMP" or "ATTACK INCOMING  ·  DASH",0.65)
                end
            else
                enemy.Telegraph-=dt
                if enemy.Telegraph<=0 then
                    if enemy.Warning then enemy.Warning:Destroy(); enemy.Warning=nil end
                    local p=enemy.Model:GetPivot().Position
                    local close=math.abs(p.X-state.Root.Position.X)<=18 and math.abs(p.Z-state.Root.Position.Z)<=8
                    if close then
                        local now=os.clock()
                        if now<state.DashUntil then
                            if state.PerfectTarget==enemy then
                                state.PerfectTarget=nil
                                members[state.Active].Ultimate=math.min(100,members[state.Active].Ultimate+12)
                                damageEnemy(enemy,72,"PERFECT DODGE COUNTER",{Stagger=0.45,UltimateGain=0})
                                showMessage("PERFECT DODGE  ·  COUNTER",1)
                            else
                                showMessage("DODGE",0.5)
                            end
                        elseif enemy.AttackType=="Sweep" and jumpAvoids() then
                            showMessage("JUMP EVADE",0.6)
                        else
                            local damage=enemy.Boss and (enemy.Phase==3 and 145 or enemy.Phase==2 and 120 or 100) or enemy.AttackDamage
                            if state.Difficulty=="CHALLENGE" then damage*=1.35 end
                            playerHit(damage)
                        end
                    end
                end
            end
        end
    end
end

local function createGate()
    if gateMarker then gateMarker:Destroy() end
    local x=state.GateX
    local marker=Instance.new("Model"); marker.Name="NextAreaArrow"; marker.Parent=world
    local post=part(marker,"ArrowPost",Vector3.new(0.35,5,0.35),CFrame.new(x,2.5,0),Color3.fromRGB(223,184,111),Enum.Material.Neon)
    part(marker,"ArrowHead",Vector3.new(2.5,0.45,0.55),CFrame.new(x+1,5,0),Color3.fromRGB(255,220,145),Enum.Material.Neon)
    part(marker,"ArrowLeft",Vector3.new(1.5,0.4,0.45),CFrame.new(x+0.7,5.5,0)*CFrame.Angles(0,0,math.rad(35)),Color3.fromRGB(255,220,145),Enum.Material.Neon)
    part(marker,"ArrowRight",Vector3.new(1.5,0.4,0.45),CFrame.new(x+0.7,4.5,0)*CFrame.Angles(0,0,math.rad(-35)),Color3.fromRGB(255,220,145),Enum.Material.Neon)
    billboard(post,"NEXT AREA  →",Color3.fromRGB(255,230,175),150)
    gateMarker=marker
end

local function progressWave()
    if state.Zone==3 or state.GateOpen or state.Transitioning or #liveEnemies()>0 then return end
    state.Transitioning=true
    task.delay(1.25,function()
        if state.Won or state.Lost then return end
        if state.Wave<2 then
            state.Enemies={}
            for _,definition in ipairs(WAVE_DATA[state.Zone][state.Wave+1]) do table.insert(state.Enemies,makeEnemy(definition,false)) end
            state.Wave+=1
            state.Transitioning=false
            state.Objective="ZONE "..state.Zone.."  ·  WAVE "..state.Wave.."/2  ·  DEFEAT ALL ENEMIES"
            showMessage("WAVE "..state.Wave,1.5)
        else
            state.GateOpen=true
            state.ZoneMaxX=state.GateX+12
            createGate()
            state.Transitioning=false
            updateObjective()
            showMessage("AREA CLEAR  ·  MOVE TO THE ARROW",2.6)
        end
    end)
end

local function advanceArea()
    if not state.GateOpen or state.Transitioning or not state.Root then return end
    if state.Root.Position.X>=state.GateX then
        state.Transitioning=true
        if gateMarker then gateMarker:Destroy(); gateMarker=nil end
        if state.Zone==1 then
            state.Zone=2; state.ZoneMinX=38; state.ZoneMaxX=124; state.ZoneStartX=43; state.GateX=122
            placeCharacter(43,state.Root.Position.Y,0)
            state.Enemies={}
            for _,definition in ipairs(WAVE_DATA[2][1]) do table.insert(state.Enemies,makeEnemy(definition,false)) end
            state.Wave=1; state.GateOpen=false; state.Transitioning=false
            updateObjective(); showMessage("ZONE 2  ·  WAVE 1",1.5)
        elseif state.Zone==2 then
            state.Zone=3; state.ZoneMinX=126; state.ZoneMaxX=204; state.ZoneStartX=131; state.GateX=204
            placeCharacter(131,state.Root.Position.Y,0)
            state.Enemies={makeEnemy({Name="Arena Guardian",HP=2400,Damage=105,Color=Color3.fromRGB(120,64,76),X=177,Z=0},true)}
            state.GateOpen=false; state.Transitioning=false
            updateObjective(); showMessage("BOSS ROOM  ·  PREPARE FOR BATTLE",2)
        end
    end
end

-- HUD: restrained Original Style layout. PC shows key hints; mobile retains native
-- Roblox thumbstick/jump and displays action touch buttons plus party portraits.
local screen=Instance.new("ScreenGui")
screen.Name="RebornOriginalCombatHUD"; screen.IgnoreGuiInset=false; screen.ResetOnSpawn=false; screen.DisplayOrder=20; screen.Parent=playerGui
local uiScale=Instance.new("UIScale"); uiScale.Parent=screen
local touchMode=UIS.TouchEnabled
local function scaleUI()
    local viewport=workspace.CurrentCamera.ViewportSize
    uiScale.Scale=math.clamp(math.min(viewport.X/1100,viewport.Y/690),0.62,1)
end
scaleUI()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(scaleUI)

local function round(object,radius)
    local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,radius or 9); c.Parent=object
end
local function makePanel(parent,size,position,transparency)
    local f=Instance.new("Frame"); f.Size=size; f.Position=position; f.BackgroundColor3=Color3.fromRGB(19,25,34); f.BackgroundTransparency=transparency or 0.12; f.BorderSizePixel=0; f.Parent=parent; round(f,10); return f
end
local function makeText(parent,value,size,position,fontSize,color)
    local t=Instance.new("TextLabel"); t.BackgroundTransparency=1; t.Size=size; t.Position=position; t.Text=value; t.Font=Enum.Font.GothamSemibold; t.TextSize=fontSize or 12; t.TextColor3=color or Color3.new(1,1,1); t.TextXAlignment=Enum.TextXAlignment.Left; t.Parent=parent; return t
end
local function makeButton(parent,value,size,position,callback,color)
    local b=Instance.new("TextButton"); b.Size=size; b.Position=position; b.Text=value; b.Font=Enum.Font.GothamBold; b.TextSize=11; b.TextColor3=Color3.new(1,1,1); b.BackgroundColor3=color or Color3.fromRGB(49,61,75); b.BorderSizePixel=0; b.AutoButtonColor=true; b.Parent=parent; round(b,10); b.Activated:Connect(callback); return b
end

local party=makePanel(screen,UDim2.new(0,294,0,91),UDim2.new(0,12,0,12))
makeText(party,"REBORN  ·  PARTY",UDim2.new(1,-16,0,18),UDim2.new(0,9,0,4),11,Color3.fromRGB(240,205,151))
local portraitButtons,portraitHP,portraitMana={},{},{}
for i,d in ipairs(DEFINITIONS) do
    local x=8+(i-1)*94
    portraitButtons[i]=makeButton(party,d.Short.."  "..i,UDim2.new(0,86,0,40),UDim2.new(0,x,0,24),function() switchCharacter(i,false) end,d.Color)
    portraitButtons[i].TextSize=12
    portraitHP[i]=makeText(party,"1000 HP",UDim2.new(0,86,0,12),UDim2.new(0,x,0,66),10,Color3.fromRGB(218,229,237))
    portraitMana[i]=makeText(party,"MP 100",UDim2.new(0,86,0,12),UDim2.new(0,x,0,77),9,Color3.fromRGB(114,205,246))
end
local objectivePanel=makePanel(screen,UDim2.new(0,340,0,48),UDim2.new(0.5,-170,0,12))
local objectiveLabel=makeText(objectivePanel,"ZONE 1  ·  WAVE 1/2",UDim2.new(1,-92,0,21),UDim2.new(0,9,0,4),12,Color3.fromRGB(255,226,180))
local difficultyButton
difficultyButton=makeButton(objectivePanel,"NORMAL",UDim2.new(0,68,0,27),UDim2.new(1,-76,0,8),function()
    state.Difficulty=state.Difficulty=="NORMAL" and "CHALLENGE" or "NORMAL"
    if difficultyButton then difficultyButton.Text=state.Difficulty end
    showMessage(state.Difficulty.." MODE",1)
end,Color3.fromRGB(76,83,94))
difficultyButton.TextSize=9
local messageLabel=makeText(screen,"",UDim2.new(0,520,0,34),UDim2.new(0.5,-260,0.2,0),16,Color3.fromRGB(255,235,198))
messageLabel.TextXAlignment=Enum.TextXAlignment.Center

local enemyPanel=makePanel(screen,UDim2.new(0,250,0,65),UDim2.new(1,-262,0,12))
local enemyName=makeText(enemyPanel,"ENEMY",UDim2.new(1,-16,0,18),UDim2.new(0,8,0,4),11,Color3.fromRGB(255,211,164))
local enemyHPText=makeText(enemyPanel,"",UDim2.new(1,-16,0,15),UDim2.new(0,8,0,25),10,Color3.new(1,1,1))
local hpBack=makePanel(enemyPanel,UDim2.new(1,-16,0,8),UDim2.new(0,8,0,47),0); hpBack.BackgroundColor3=Color3.fromRGB(78,45,46)
local hpBar=Instance.new("Frame"); hpBar.Size=UDim2.fromScale(1,1); hpBar.BackgroundColor3=Color3.fromRGB(223,91,78); hpBar.BorderSizePixel=0; hpBar.Parent=hpBack; round(hpBar,5)

local actions=makePanel(screen,UDim2.new(0,305,0,116),UDim2.new(1,-317,1,-128),0.22)
local actionTitle=makeText(actions,touchMode and "COMBAT" or "COMBAT  ·  LMB / Q / E / R / SHIFT / F",UDim2.new(1,-12,0,15),UDim2.new(0,7,0,2),9,Color3.fromRGB(236,203,155))
local function action(value,key,caption,x,width,height,callback,color)
    local label=touchMode and caption or (caption.."  "..key)
    local b=makeButton(actions,label,UDim2.new(0,width,0,height),UDim2.new(0,x,0,24),callback,color)
    b.TextSize=touchMode and 10 or 10
    return b
end
local skill1=action("","Q","SKILL 1",6,57,37,function() skill(1) end,DEFINITIONS[1].Color)
local skill2=action("","E","SKILL 2",67,57,37,function() skill(2) end,Color3.fromRGB(55,118,159))
local skill3=action("","R","SKILL 3",128,57,37,function() skill(3) end,Color3.fromRGB(78,123,88))
local dashButton=action("","SHIFT","DASH",189,51,37,dash,Color3.fromRGB(62,111,111))
local ultimateButton=action("","F","ULT",244,55,37,ultimate,Color3.fromRGB(146,101,54))
local attackButton=makeButton(actions,touchMode and "ATTACK" or "ATTACK  LMB",UDim2.new(0,112,0,40),UDim2.new(0,185,0,68),function() end,Color3.fromRGB(166,83,52))
local itemButton=makeButton(actions,touchMode and "ITEM  x3" or "ITEM  H",UDim2.new(0,74,0,29),UDim2.new(0,6,0,75),potion,Color3.fromRGB(64,111,82))
local manaLabel=makeText(actions,"MP 100/100",UDim2.new(0,100,0,15),UDim2.new(0,87,0,82),10,Color3.fromRGB(125,207,246))
local ultimateText=makeText(actions,"ULT  0%",UDim2.new(0,90,0,15),UDim2.new(0,87,0,99),9,Color3.fromRGB(255,214,148))

local resourcePanel=makePanel(screen,UDim2.new(0,192,0,84),UDim2.new(0,8,1,-128),0.4)
resourcePanel.BackgroundColor3=Color3.fromRGB(12,18,25)
local resourceStroke=Instance.new("UIStroke")
resourceStroke.Color=Color3.fromRGB(92,109,124)
resourceStroke.Transparency=0.45
resourceStroke.Thickness=1
resourceStroke.Parent=resourcePanel
local switchText=makeText(screen,"SWITCH READY",UDim2.new(0,190,0,18),UDim2.new(0,14,1,-112),10,Color3.fromRGB(255,226,180))
switchText.TextStrokeColor3=Color3.new(0,0,0)
switchText.TextStrokeTransparency=0.15
local switchBack=makePanel(screen,UDim2.new(0,176,0,6),UDim2.new(0,14,1,-91),0)
local switchBar=Instance.new("Frame"); switchBar.Size=UDim2.fromScale(1,1); switchBar.BackgroundColor3=Color3.fromRGB(228,177,104); switchBar.BorderSizePixel=0; switchBar.Parent=switchBack; round(switchBar,5)
local staminaText=makeText(screen,"STAMINA  100",UDim2.new(0,190,0,16),UDim2.new(0,14,1,-72),10,Color3.fromRGB(148,222,205))
staminaText.TextStrokeColor3=Color3.new(0,0,0)
staminaText.TextStrokeTransparency=0.15
local staminaBack=makePanel(screen,UDim2.new(0,176,0,6),UDim2.new(0,14,1,-52),0)
local staminaBar=Instance.new("Frame"); staminaBar.Size=UDim2.fromScale(1,1); staminaBar.BackgroundColor3=Color3.fromRGB(96,190,164); staminaBar.BorderSizePixel=0; staminaBar.Parent=staminaBack; round(staminaBar,5)

local function applyDeviceLayout()
    if touchMode then
        actions.Position=UDim2.new(1,-317,1,-250)
        resourcePanel.Position=UDim2.new(0,8,0,96)
        switchText.Position=UDim2.new(0,14,0,105)
        switchBack.Position=UDim2.new(0,14,0,124)
        staminaText.Position=UDim2.new(0,14,0,141)
        staminaBack.Position=UDim2.new(0,14,0,160)
        actionTitle.Text="COMBAT"
    else
        actions.Position=UDim2.new(1,-317,1,-128)
        resourcePanel.Position=UDim2.new(0,8,1,-128)
        switchText.Position=UDim2.new(0,14,1,-112)
        switchBack.Position=UDim2.new(0,14,1,-91)
        staminaText.Position=UDim2.new(0,14,1,-72)
        staminaBack.Position=UDim2.new(0,14,1,-52)
        actionTitle.Text="COMBAT  ·  LMB / Q / E / R / SHIFT / F"
    end
end
applyDeviceLayout()

local resultPanel=makePanel(screen,UDim2.new(0,360,0,145),UDim2.new(0.5,-180,0.5,-72),0.05)
resultPanel.Visible=false
local resultTitle=makeText(resultPanel,"STAGE CLEAR",UDim2.new(1,-20,0,34),UDim2.new(0,10,0,14),24,Color3.fromRGB(255,224,170)); resultTitle.TextXAlignment=Enum.TextXAlignment.Center
local resultSubtitle=makeText(resultPanel,"",UDim2.new(1,-20,0,22),UDim2.new(0,10,0,51),11,Color3.new(1,1,1)); resultSubtitle.TextXAlignment=Enum.TextXAlignment.Center
makeButton(resultPanel,"RESTART STAGE",UDim2.new(0,160,0,38),UDim2.new(0.5,-80,0,91),function()
    for _,enemy in ipairs(state.Enemies) do if enemy.Model and enemy.Model.Parent then enemy.Model:Destroy() end end
    for i,m in ipairs(members) do m.HP=DEFINITIONS[i].MaxHP; m.Mana=C.ManaMax; m.Ultimate=0; m.SkillCD={0,0,0} end
    state.Zone=1; state.Wave=1; state.GateOpen=false; state.ZoneMinX=-48; state.ZoneMaxX=34; state.ZoneStartX=-40; state.GateX=34
    state.SwitchCD=0; state.Combo=0; state.ComboUntil=0; state.ComboMastery=0; state.AttackHeld=false; state.AttackTimer=0; state.DashUntil=0; state.PerfectTarget=nil; state.Stamina=C.StaminaMax; state.Potions=3; state.Won=false; state.Lost=false; state.Transitioning=false
    placeCharacter(-40,state.Root.Position.Y,0)
    if gateMarker then gateMarker:Destroy(); gateMarker=nil end
    setVisibleFighter(1)
    spawnWave(1,1)
    resultPanel.Visible=false
end,Color3.fromRGB(155,87,53))

-- Attack tap is one hit; holding repeats at the attack cadence.
attackButton.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
        state.AttackHeld=true
        normalAttack()
    end
end)
attackButton.InputEnded:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then state.AttackHeld=false end
end)

UIS.InputBegan:Connect(function(input,processed)
    if processed then return end
    if input.UserInputType==Enum.UserInputType.MouseButton1 then
        state.AttackHeld=true; normalAttack(); return
    end
    if input.KeyCode==Enum.KeyCode.Q then skill(1)
    elseif input.KeyCode==Enum.KeyCode.E then skill(2)
    elseif input.KeyCode==Enum.KeyCode.R then skill(3)
    elseif input.KeyCode==Enum.KeyCode.LeftShift or input.KeyCode==Enum.KeyCode.RightShift then dash()
    elseif input.KeyCode==Enum.KeyCode.F then ultimate()
    elseif input.KeyCode==Enum.KeyCode.H then potion()
    elseif input.KeyCode==Enum.KeyCode.One then switchCharacter(1,false)
    elseif input.KeyCode==Enum.KeyCode.Two then switchCharacter(2,false)
    elseif input.KeyCode==Enum.KeyCode.Three then switchCharacter(3,false)
    elseif input.KeyCode==Enum.KeyCode.ButtonR2 then state.AttackHeld=true; normalAttack()
    elseif input.KeyCode==Enum.KeyCode.ButtonX then skill(1)
    elseif input.KeyCode==Enum.KeyCode.ButtonY then skill(2)
    elseif input.KeyCode==Enum.KeyCode.ButtonB then skill(3)
    elseif input.KeyCode==Enum.KeyCode.ButtonL2 then dash()
    elseif input.KeyCode==Enum.KeyCode.ButtonR1 then ultimate()
    elseif input.KeyCode==Enum.KeyCode.DPadLeft then switchCharacter(1,false)
    elseif input.KeyCode==Enum.KeyCode.DPadUp then switchCharacter(2,false)
    elseif input.KeyCode==Enum.KeyCode.DPadRight then switchCharacter(3,false) end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.KeyCode==Enum.KeyCode.ButtonR2 then state.AttackHeld=false end
end)

local function constrainProxy()
    if not state.Root then return end
    local root=state.Root
    local old=root.Position
    local x=math.clamp(old.X,state.ZoneMinX,state.ZoneMaxX)
    local z=math.clamp(old.Z,-C.DepthLimit,C.DepthLimit)
    if x~=old.X or z~=old.Z then
        root.CFrame=CFrame.new(x,old.Y,z)*(root.CFrame-root.Position)
        local v=root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity=Vector3.new(x~=old.X and 0 or v.X,v.Y,z~=old.Z and 0 or v.Z)
    end
end

local function jumpAvoids()
    if not state.Humanoid or not state.Root then return false end
    local value=state.Humanoid:GetState()
    return value==Enum.HumanoidStateType.Jumping or value==Enum.HumanoidStateType.Freefall or state.Root.Position.Y>state.GroundY+1.4
end

local function takeDamage(amount)
    local member=members[state.Active]
    if member.HP<=0 then return end
    member.HP=math.max(0,member.HP-amount)
    member.Ultimate=math.min(100,member.Ultimate+12)
    showMessage("-"..math.floor(amount).." HP",0.8)
    if member.HP<=0 then
        local nextIndex
        for offset=1,3 do
            local candidate=((state.Active+offset-1)%3)+1
            if members[candidate].HP>0 then nextIndex=candidate; break end
        end
        if nextIndex then
            showMessage(DEFINITIONS[state.Active].Name.." KO",0.65)
            switchCharacter(nextIndex,true)
        else
            state.Lost=true; resultPanel.Visible=true; resultTitle.Text="GAME OVER"; resultSubtitle.Text="All three characters have been knocked out."
        end
    end
end

local function updateEnemies(dt)
    for _,enemy in ipairs(liveEnemies()) do
        enemy.Stagger=math.max(0,enemy.Stagger-dt)
        if enemy.Stagger<=0 then
            if enemy.Telegraph<=0 then
                enemy.NextAttack-=dt
                if enemy.NextAttack<=0 then
                    enemy.TelegraphMax=enemy.Boss and (enemy.Phase==3 and 0.68 or 0.88) or 0.95
                    enemy.Telegraph=enemy.TelegraphMax
                    enemy.AttackType=(enemy.Boss and enemy.Phase>=2 and math.random()<0.55) and "Sweep" or "Strike"
                    enemy.NextAttack=enemy.Boss and (enemy.Phase==3 and 2.7 or enemy.Phase==2 and 3.5 or 4.5) or 4.4+math.random()
                    enemy.Warning=Instance.new("Highlight")
                    enemy.Warning.Adornee=enemy.Model
                    enemy.Warning.FillColor=Color3.fromRGB(235,76,66)
                    enemy.Warning.OutlineColor=Color3.fromRGB(255,170,130)
                    enemy.Warning.FillTransparency=0.82
                    enemy.Warning.OutlineTransparency=0.08
                    enemy.Warning.Parent=enemy.Model
                    fx(enemy.Model:GetPivot().Position+Vector3.new(0,5,0),Color3.fromRGB(225,75,65),enemy.Boss and 2.8 or 1.7)
                    showMessage(enemy.AttackType=="Sweep" and "BOSS SWEEP  ·  JUMP" or "ATTACK INCOMING  ·  DASH",enemy.TelegraphMax)
                end
            else
                enemy.Telegraph-=dt
                if enemy.Telegraph<=0 then
                    local p=enemy.Model:GetPivot().Position
                    local close=math.abs(p.X-state.Root.Position.X)<=18 and math.abs(p.Z-state.Root.Position.Z)<=8
                    if close then
                        local now=os.clock()
                        if now<state.DashUntil then
                            if state.PerfectTarget==enemy then
                                state.PerfectTarget=nil
                                members[state.Active].Ultimate=math.min(100,members[state.Active].Ultimate+12)
                                damageEnemy(enemy,72,"PERFECT DODGE COUNTER",{Stagger=0.45,UltimateGain=0})
                                showMessage("PERFECT DODGE  ·  COUNTER",1)
                            else showMessage("DODGE",0.45) end
                        elseif enemy.AttackType=="Sweep" and jumpAvoids() then
                            showMessage("JUMP EVADE",0.6)
                        else
                            local damage=enemy.Boss and (enemy.Phase==3 and 145 or enemy.Phase==2 and 120 or 100) or enemy.AttackDamage
                            if state.Difficulty=="CHALLENGE" then damage*=1.35 end
                            takeDamage(damage)
                        end
                    end
                end
            end
        end
    end
end

local function updateHUD()
    local active=members[state.Active]
    for i,d in ipairs(DEFINITIONS) do
        portraitButtons[i].BackgroundColor3=i==state.Active and d.Accent or d.Color
        portraitButtons[i].TextColor3=i==state.Active and Color3.fromRGB(28,31,35) or Color3.new(1,1,1)
        portraitHP[i].Text=math.floor(members[i].HP).." HP"
        portraitMana[i].Text="MP "..math.floor(members[i].Mana)
    end
    objectiveLabel.Text=state.Objective
    difficultyButton.Text=state.Difficulty
    local enemy=nearestEnemy()
    if enemy then
        enemyName.Text=enemy.Name..(enemy.Boss and ("  ·  PHASE "..enemy.Phase) or "")
        enemyHPText.Text=math.floor(enemy.HP).." / "..enemy.MaxHP.." HP"
        hpBar.Size=UDim2.new(math.clamp(enemy.HP/enemy.MaxHP,0,1),0,1,0)
    else
        enemyName.Text=state.GateOpen and "AREA CLEAR" or "NO TARGET"
        enemyHPText.Text=""; hpBar.Size=UDim2.new(0,0,1,0)
    end
    manaLabel.Text="MP "..math.floor(active.Mana).."/"..C.ManaMax
    ultimateText.Text="ULT  "..math.floor(active.Ultimate).."%"
    switchText.Text=state.SwitchCD>0 and ("SWITCH  "..string.format("%.1f",state.SwitchCD).."s") or "SWITCH READY"
    switchBar.Size=UDim2.new(math.clamp(1-state.SwitchCD/C.SwitchCooldown,0,1),0,1,0)
    staminaText.Text="STAMINA  "..math.floor(state.Stamina).."/"..C.StaminaMax
    staminaBar.Size=UDim2.new(math.clamp(state.Stamina/C.StaminaMax,0,1),0,1,0)
    messageLabel.Text=os.clock()<state.MessageUntil and state.Message or ""
    skill1.Text=touchMode and "SKILL 1" or ("SKILL 1  Q\n"..(active.SkillCD[1]>0 and string.format("%.1fs",active.SkillCD[1]) or "READY"))
    skill2.Text=touchMode and "SKILL 2" or ("SKILL 2  E\n"..(active.SkillCD[2]>0 and string.format("%.1fs",active.SkillCD[2]) or "READY"))
    skill3.Text=touchMode and "SKILL 3" or ("SKILL 3  R\n"..(active.SkillCD[3]>0 and string.format("%.1fs",active.SkillCD[3]) or "READY"))
    ultimateButton.Text=touchMode and "ULT" or ("ULT  F\n"..math.floor(active.Ultimate).."%")
    dashButton.Text=touchMode and "DASH" or "DASH  SHIFT"
    itemButton.Text=touchMode and ("ITEM x"..state.Potions) or ("ITEM  H x"..state.Potions)
    skill1.BackgroundTransparency=(active.SkillCD[1]>0 or active.Mana<DEFINITIONS[state.Active].Skills[1].Cost) and 0.42 or 0
    skill2.BackgroundTransparency=(active.SkillCD[2]>0 or active.Mana<DEFINITIONS[state.Active].Skills[2].Cost) and 0.42 or 0
    skill3.BackgroundTransparency=(active.SkillCD[3]>0 or active.Mana<DEFINITIONS[state.Active].Skills[3].Cost) and 0.42 or 0
    ultimateButton.BackgroundTransparency=active.Ultimate<100 and 0.42 or 0
    dashButton.BackgroundTransparency=state.Stamina<C.DashCost and 0.42 or 0
end

local function enterGate()
    if not state.GateOpen or state.Transitioning or not state.Root then return end
    if state.Root.Position.X<state.GateX then return end
    state.Transitioning=true
    if gateMarker then gateMarker:Destroy(); gateMarker=nil end
    if state.Zone==1 then
        state.Zone=2; state.ZoneMinX=38; state.ZoneMaxX=124; state.ZoneStartX=43; state.GateX=122
        placeCharacter(43,state.Root.Position.Y,0)
        state.Enemies={}
        for _,d in ipairs(WAVE_DATA[2][1]) do table.insert(state.Enemies,makeEnemy(d,false)) end
        state.Wave=1; state.GateOpen=false; state.Transitioning=false
        updateObjective(); showMessage("ZONE 2  ·  WAVE 1",1.5)
    elseif state.Zone==2 then
        state.Zone=3; state.ZoneMinX=126; state.ZoneMaxX=204; state.ZoneStartX=131; state.GateX=204
        placeCharacter(131,state.Root.Position.Y,0)
        state.Enemies={makeEnemy({Name="Arena Guardian",HP=2400,Damage=105,Color=Color3.fromRGB(120,64,76),X=177,Z=0},true)}
        state.GateOpen=false; state.Transitioning=false
        updateObjective(); showMessage("BOSS ROOM  ·  PREPARE FOR BATTLE",2)
    end
end

-- Build current fighter, position proxy and start Wave 1 immediately (no menu).
setVisibleFighter(1)
placeCharacter(state.ZoneStartX,state.Root.Position.Y,0)
for _,d in ipairs(WAVE_DATA[1][1]) do table.insert(state.Enemies,makeEnemy(d,false)) end
updateObjective()
showMessage("ZONE 1  ·  START",1.5)

-- TouchEnabled is available in older Studio runtimes and on mobile clients.
-- PreferredInput is intentionally avoided because it is unavailable in some Studio builds.

-- Contextual actions: keyboard/mouse and gamepad; touch uses the styled buttons above.
local last=os.clock()
local hudTimer=0
RunService.RenderStepped:Connect(function()
    local now=os.clock()
    local dt=math.min(now-last,0.05); last=now
    if not state.Won and not state.Lost and state.Root and state.Humanoid then
        constrainProxy()
        state.SwitchCD=math.max(0,state.SwitchCD-dt)
        state.Stamina=math.min(C.StaminaMax,state.Stamina+C.StaminaRegen*dt)
        local active=members[state.Active]
        active.Mana=math.min(C.ManaMax,active.Mana+C.ManaRegen*dt)
        for _,member in ipairs(members) do
            for index=1,3 do member.SkillCD[index]=math.max(0,member.SkillCD[index]-dt) end
        end
        if now>state.ComboUntil then state.Combo=0 end
        if state.AttackHeld then
            state.AttackTimer-=dt
            if state.AttackTimer<=0 then normalAttack() end
        else
            state.AttackTimer=0
        end
        if state.ActiveVisual~=state.Proxy then setVisibleFighter(state.Active) end
        updateVisibleFighter()
        updateEnemies(dt)
        if #liveEnemies()==0 and state.Zone<3 then progressWave() end
        enterGate()
        local focus=Vector3.new(state.Root.Position.X,4,0)
        local camera=workspace.CurrentCamera
        camera.CameraType=Enum.CameraType.Scriptable
        camera.FieldOfView=48
        camera.CFrame=CFrame.lookAt(focus+Vector3.new(0,9,64),focus)
        hudTimer+=dt
        if hudTimer>=0.12 then
            hudTimer=0
            updateHUD()
            if state.Won then resultPanel.Visible=true; resultTitle.Text="STAGE CLEAR"; resultSubtitle.Text="All battle zones completed."
            elseif state.Lost then resultPanel.Visible=true; resultTitle.Text="GAME OVER"; resultSubtitle.Text="All three characters have been knocked out." end
        end
    end
end)
