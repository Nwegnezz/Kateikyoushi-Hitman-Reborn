--!strict
-- Reborn Fan Reboot | Roblox Combat Alpha 0.1
-- Local single-player Studio prototype. Move combat authority server-side before public multiplayer/PvP.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local guiParent = player:WaitForChild("PlayerGui")

local CFG = {SwitchCD=4, DodgeCost=30, StaminaRegen=18, MoveSpeed=22, AttackRange=19, ComboWindow=1.1}
local TACTICS = {"Balanced", "Aggressive", "Defensive", "Support", "Focus Target"}
local DEFS = {
    {Name="Flame Striker",Role="Striker",Element="Fire",Color=Color3.fromRGB(232,126,65),Skills={{"Blaze Cut",4,82},{"Flame Burst",8,125,"AoE"},{"Phoenix Rise",12,150,"Launch"}}},
    {Name="Volt Assault",Role="Assault",Element="Lightning",Color=Color3.fromRGB(87,190,226),Skills={{"Volt Jab",4,88},{"Recovery Spark",10,300,"Heal"},{"Thunder Field",12,132,"AoE"}}},
    {Name="Earth Guardian",Role="Guardian",Element="Earth",Color=Color3.fromRGB(125,185,132),Skills={{"Guard Break",5,82,"Break"},{"Guardian Pulse",11,145,"HealAll"},{"Quake",13,135,"AoE"}}},
}
local old = workspace:FindFirstChild("RebornLocalPrototype")
if old then old:Destroy() end
local world = Instance.new("Folder")
world.Name = "RebornLocalPrototype"
world.Parent = workspace

local function part(parent,name,size,pos,color,material,shape)
    local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Position=pos; p.Color=color
    p.Material=material or Enum.Material.SmoothPlastic; p.Shape=shape or Enum.PartType.Block
    p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth; p.Parent=parent
    return p
end
local floor=part(world,"ArenaFloor",Vector3.new(130,1,40),Vector3.new(0,-.6,0),Color3.fromRGB(39,50,59),Enum.Material.Slate); floor.CanCollide=true
part(world,"RearWall",Vector3.new(130,22,1),Vector3.new(0,10,-19),Color3.fromRGB(29,42,54),Enum.Material.Concrete)
part(world,"ArenaLine",Vector3.new(130,.15,.25),Vector3.new(0,.02,0),Color3.fromRGB(179,139,82),Enum.Material.Neon)

local function buildFighter(def,index,pos)
    local m=Instance.new("Model"); m.Name="Character0"..index; m.Parent=world
    local root=part(m,"Root",Vector3.new(1,1,1),pos,def.Color); root.Transparency=1; m.PrimaryPart=root
    part(m,"Body",Vector3.new(3.3,4.1,2),pos+Vector3.new(0,2.8,0),def.Color)
    part(m,"Head",Vector3.new(2,2,2),pos+Vector3.new(0,5.8,0),Color3.fromRGB(238,205,177),nil,Enum.PartType.Ball)
    part(m,"Hair",Vector3.new(2.2,.8,2.2),pos+Vector3.new(0,6.75,0),def.Color,Enum.Material.Neon)
    part(m,"LeftArm",Vector3.new(.9,3.4,1),pos+Vector3.new(-2,2.9,0),def.Color)
    part(m,"RightArm",Vector3.new(.9,3.4,1),pos+Vector3.new(2,2.9,0),def.Color)
    part(m,"LeftLeg",Vector3.new(1.1,2.1,1.2),pos+Vector3.new(-.85,.9,0),Color3.fromRGB(35,39,45))
    part(m,"RightLeg",Vector3.new(1.1,2.1,1.2),pos+Vector3.new(.85,.9,0),Color3.fromRGB(35,39,45))
    local aura=part(m,"ActiveAura",Vector3.new(.25,.25,5.6),pos+Vector3.new(0,.18,0),def.Color,Enum.Material.Neon,Enum.PartType.Cylinder); aura.Transparency=.5
    local tag=Instance.new("BillboardGui"); tag.Name="NameTag"; tag.Size=UDim2.fromOffset(150,28); tag.StudsOffset=Vector3.new(0,8.2,0); tag.AlwaysOnTop=true; tag.Parent=root
    local label=Instance.new("TextLabel"); label.Size=UDim2.fromScale(1,1); label.BackgroundTransparency=1; label.Text=def.Name; label.TextColor3=Color3.new(1,1,1); label.TextStrokeTransparency=.3; label.Font=Enum.Font.GothamBold; label.TextSize=13; label.Parent=tag
    return m
end
local function buildEnemy(name,pos,hp,color,boss,element,weakElement)
    local m=Instance.new("Model"); m.Name=name; m.Parent=world
    local root=part(m,"Root",Vector3.new(1,1,1),pos,color); root.Transparency=1; m.PrimaryPart=root
    part(m,"Body",boss and Vector3.new(5,6,3) or Vector3.new(3.4,4.4,2.2),pos+Vector3.new(0,boss and 3.5 or 2.9,0),color,Enum.Material.Metal)
    part(m,"Head",boss and Vector3.new(2.7,2.7,2.7) or Vector3.new(2,2,2),pos+Vector3.new(0,boss and 7.5 or 5.8,0),Color3.fromRGB(196,174,159),Enum.Material.Metal,Enum.PartType.Ball)
    part(m,"Core",Vector3.new(1.2,1.2,.4),pos+Vector3.new(0,3.2,1.3),Color3.fromRGB(255,215,112),Enum.Material.Neon)
    return {Model=m,Name=name,HP=hp,Max=hp,Break=0,NextAttack=3.5,Telegraph=0,Stagger=0,Weak=0,Element=element,WeakElement=weakElement,Boss=boss,Phase=1,WeakCycle=8}
end
local team={}
for i,d in ipairs(DEFS) do team[i]={Def=d,Model=buildFighter(d,i,Vector3.new(-24-(i-1)*3,0,(i-2)*2.5)),HP=1000,Energy=0,CD={0,0,0},Tactic="Balanced",UltMode=i==1 and "Manual" or "Auto",AI=.9+i*.3} end
local enemies={
    buildEnemy("Training Bot",Vector3.new(9,0,-1),420,Color3.fromRGB(167,103,78),false,"Fire","Lightning"),
    buildEnemy("Volt Drone",Vector3.new(19,0,2.5),480,Color3.fromRGB(75,123,163),false,"Lightning","Earth"),
    buildEnemy("Arena Boss",Vector3.new(32,0,0),1800,Color3.fromRGB(132,76,83),true,"Earth","Fire"),
}
local S={Active=1,X=-24,Z=0,Move=Vector2.zero,Stamina=100,Potions=3,SwitchCD=0,Combo=0,ComboUntil=0,Hits=0,Pair=false,Invul=0,Perfect=0,Mode="NORMAL",Lock=nil,Won=false,Lost=false}
local logData={}
local logLabel
local function log(s)
    table.insert(logData,1,s); while #logData>6 do table.remove(logData) end
    if logLabel then logLabel.Text=table.concat(logData,"\n") end
end
local function alive()
    local t={}; for _,e in ipairs(enemies) do if e.HP>0 and e.Model.Parent then table.insert(t,e) end end; return t
end
local function target()
    if S.Lock and S.Lock.HP>0 then return S.Lock end
    local best,dist
    for _,e in ipairs(alive()) do local p=e.Model:GetPivot().Position; local d=math.abs(p.X-S.X)+math.abs(p.Z-S.Z)*1.2; if not dist or d<dist then best,dist=e,d end end
    return best
end
local function effect(pos,color)
    local p=part(world,"CombatFX",Vector3.new(1.2,1.2,1.2),pos,color,Enum.Material.Neon,Enum.PartType.Ball); p.Transparency=.12
    TweenService:Create(p,TweenInfo.new(.26,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=Vector3.new(5,5,5),Transparency=1}):Play()
    task.delay(.3,function() if p.Parent then p:Destroy() end end)
end
local function setHP(m,n)
    if m.HP<=0 then return end
    m.HP=math.clamp(n,0,1000)
    if m.HP<=0 then
        for _,p in ipairs(m.Model:GetDescendants()) do if p:IsA("BasePart") then p.Transparency=math.max(p.Transparency,.55) end end
        log(m.Def.Name.." KO — unavailable until encounter ends.")
    end
end
local function heal(m,n)
    if m.HP<=0 then return end
    local before=m.HP; m.HP=math.min(1000,m.HP+n)
    if m.HP>before then effect(m.Model:GetPivot().Position+Vector3.new(0,5,0),Color3.fromRGB(120,238,153)) end
end
local function hit(e,amount,label,brk,launch)
    if not e or e.HP<=0 then return end
    local c=team[S.Active]; local d=amount
    if e.Weak>0 then d*=1.65 end
    if c.Def.Element==e.WeakElement then d*=1.35 end
    if e.Stagger>0 then d*=1.2 end
    d=math.floor(d); e.HP=math.max(0,e.HP-d); e.Break=math.min(100,e.Break+(brk or 10)); c.Energy=math.min(100,c.Energy+8)
    effect(e.Model:GetPivot().Position+Vector3.new(0,4,0),c.Def.Color)
    if launch then e.Model:PivotTo(e.Model:GetPivot()+Vector3.new(0,2,0)) end
    if string.find(label,"COMBO 4") or string.find(label,"CHAIN SWITCH") then e.Model:PivotTo(e.Model:GetPivot()+Vector3.new(2,0,0)) end
    if e.Break>=100 then e.Stagger=2; e.Break=35; log(e.Name.." GUARD BREAK — STAGGER!") end
    if e.Boss then local r=e.HP/e.Max; e.Phase=r<.25 and 3 or r<.6 and 2 or 1 end
    log(c.Def.Name.." · "..label.." · -"..d.." → "..e.Name)
    if e.HP<=0 then e.Model:Destroy(); log(e.Name.." defeated."); if #alive()==0 then S.Won=true; log("ENCOUNTER CLEAR!") end end
end
local function hitAll(n,label)
    for _,e in ipairs(alive()) do hit(e,n,label,35,true) end
end
local function switchTo(i,forced)
    if i==S.Active or i<1 or i>3 or (S.SwitchCD>0 and not forced) or S.Won or S.Lost then return end
    if team[i].HP<=0 then log("That character is KO."); return end
    local previous=team[S.Active]; local chain=os.clock()<S.ComboUntil and S.Combo>0
    S.Active=i; S.SwitchCD=forced and S.SwitchCD or CFG.SwitchCD; S.Combo=chain and S.Combo+1 or 0
    effect(team[i].Model:GetPivot().Position+Vector3.new(0,4,0),team[i].Def.Color)
    local e=target(); if e then hit(e,chain and 112 or 68,chain and "CHAIN SWITCH ATTACK" or "UNIQUE SWITCH ATTACK",23,chain) end
    if chain then S.ComboUntil=os.clock()+CFG.ComboWindow; log("ANIMATION CANCEL · CHAIN COMBO!") end
    log(previous.Def.Name.." → "..team[i].Def.Name.." · ACTION SWITCH")
end
local function attack()
    if S.Won or S.Lost then return end
    local e=target(); if not e then return end
    if (e.Model:GetPivot().Position-Vector3.new(S.X,0,S.Z)).Magnitude>CFG.AttackRange then log("Too far — move closer."); return end
    if os.clock()>S.ComboUntil then S.Combo=0 end
    S.Combo+=1; S.ComboUntil=os.clock()+CFG.ComboWindow; S.Hits+=1
    local step=((S.Combo-1)%4)+1; local stage=S.Hits>=16 and 3 or S.Hits>=7 and 2 or 1
    local damage=({34,42,54,78})[step]*(stage==1 and 1 or stage==2 and 1.14 or 1.3)
    hit(e,damage,"TAP COMBO "..step.." · STAGE "..stage,step==4 and 23 or 10,step==4 and stage>=2)
    if S.Combo>=3 then S.Pair=true; log("CONTEXTUAL PAIR COMBO READY · press P") end
    if S.Combo>=4 then S.Combo=0 end
end
local function skill(i)
    local c=team[S.Active]; local sk=c.Def.Skills[i]
    if not sk or c.CD[i]>0 or S.Won or S.Lost then return end
    c.CD[i]=sk[2]; local e=target()
    if sk[4]=="Heal" then
        local lowest; for _,m in ipairs(team) do if m.HP>0 and (not lowest or m.HP<lowest.HP) then lowest=m end end
        if lowest then heal(lowest,sk[3]); log(sk[1].." · HEAL") end
    elseif sk[4]=="HealAll" then for _,m in ipairs(team) do heal(m,sk[3]) end; log(sk[1].." · TEAM HEAL")
    elseif sk[4]=="AoE" then hitAll(sk[3],sk[1])
    elseif e then hit(e,sk[3],sk[1],sk[4]=="Break" and 48 or 18,sk[4]=="Launch") end
end
local function ultimate()
    local c=team[S.Active]; if c.Energy<100 or S.Won or S.Lost then return end
    c.Energy=0; hitAll(S.Active==1 and 245 or S.Active==2 and 230 or 220,c.Def.Element.." UNIQUE ULTIMATE"); log("UNIQUE ULTIMATE · "..c.Def.Name)
end
local function pair()
    if not S.Pair or S.Won or S.Lost then return end
    S.Pair=false; hitAll(180,"PAIR COMBINATION"); S.Combo=0
end
local function dodge()
    if S.Stamina<CFG.DodgeCost or S.Won or S.Lost then return end
    S.Stamina-=CFG.DodgeCost; S.Invul=os.clock()+.55
    local threat,perfectWindow=false,false
    for _,e in ipairs(alive()) do if e.Telegraph>0 then threat=true; if e.Telegraph<=.45 then perfectWindow=true end end end
    if perfectWindow then S.Perfect=os.clock()+.45; local c=team[S.Active]; c.Energy=math.min(100,c.Energy+18); log("PERFECT DODGE! +18 ULTIMATE ENERGY")
    elseif threat then log("TIMED DODGE · ATTACK TELEGRAPH READ")
    else log("DODGE · STAMINA -30") end
    S.X=math.max(-52,S.X-3)
end
local function potion()
    local c=team[S.Active]; if S.Potions<=0 or c.HP>=1000 or c.HP<=0 then return end
    heal(c,350); S.Potions-=1; log("POTION USED · +350 HP")
end
local function lockTarget()
    local list=alive(); if #list==0 then return end
    if not S.Lock then S.Lock=list[1] else local ix=table.find(list,S.Lock) or 0; S.Lock=list[ix%#list+1] end
    log("MANUAL LOCK-ON · "..S.Lock.Name)
end

-- HUD
local gui=Instance.new("ScreenGui"); gui.Name="RebornCombatHUD"; gui.IgnoreGuiInset=true; gui.ResetOnSpawn=false; gui.DisplayOrder=20; gui.Parent=guiParent
local scale=Instance.new("UIScale"); scale.Scale=math.clamp(math.min(workspace.CurrentCamera.ViewportSize.X/900,workspace.CurrentCamera.ViewportSize.Y/650),.58,1); scale.Parent=gui
local function corner(o,r) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 9); c.Parent=o end
local function frame(parent,size,pos)
    local f=Instance.new("Frame"); f.Size=size; f.Position=pos; f.BackgroundColor3=Color3.fromRGB(18,25,33); f.BackgroundTransparency=.12; f.BorderSizePixel=0; f.Parent=parent; corner(f,10); return f
end
local function label(parent,text,size,pos,color,fontsize)
    local t=Instance.new("TextLabel"); t.BackgroundTransparency=1; t.Text=text; t.Size=size; t.Position=pos; t.TextColor3=color or Color3.new(1,1,1); t.Font=Enum.Font.GothamSemibold; t.TextSize=fontsize or 12; t.TextXAlignment=Enum.TextXAlignment.Left; t.Parent=parent; return t
end
local function button(parent,text,size,pos,callback,color)
    local b=Instance.new("TextButton"); b.Size=size; b.Position=pos; b.Text=text; b.TextColor3=Color3.new(1,1,1); b.Font=Enum.Font.GothamBold; b.TextSize=11; b.BackgroundColor3=color or Color3.fromRGB(47,62,75); b.BorderSizePixel=0; b.Parent=parent; corner(b,8); b.Activated:Connect(callback); return b
end
local top=frame(gui,UDim2.new(0,350,0,116),UDim2.new(0,10,0,10))
label(top,"REBORN FAN REBOOT · ROBLOX ALPHA 0.1",UDim2.new(1,-14,0,21),UDim2.new(0,8,0,5),Color3.fromRGB(234,194,132),11)
local teamInfo=label(top,"",UDim2.new(1,-14,0,82),UDim2.new(0,8,0,29),Color3.new(1,1,1),11); teamInfo.TextYAlignment=Enum.TextYAlignment.Top
local enemyPanel=frame(gui,UDim2.new(0,235,0,77),UDim2.new(1,-245,0,10))
local enemyName=label(enemyPanel,"TARGET",UDim2.new(1,-12,0,20),UDim2.new(0,7,0,4),Color3.fromRGB(255,210,165),11)
local enemyInfo=label(enemyPanel,"",UDim2.new(1,-12,0,18),UDim2.new(0,7,0,28),Color3.new(1,1,1),10)
local logPanel=frame(gui,UDim2.new(0,285,0,82),UDim2.new(0,10,0,135))
logLabel=label(logPanel,"Arena ready.",UDim2.new(1,-12,1,-8),UDim2.new(0,7,0,4),Color3.fromRGB(218,225,231),10); logLabel.TextYAlignment=Enum.TextYAlignment.Top
local controls=frame(gui,UDim2.new(0,420,0,150),UDim2.new(1,-430,1,-160))
label(controls,"COMBAT ACTIONS",UDim2.new(1,-12,0,18),UDim2.new(0,7,0,3),Color3.fromRGB(234,194,132),10)
local actions={
    {"ATTACK [J]",function() attack() end},{"SKILL 1 [K]",function() skill(1) end},{"SKILL 2 [L]",function() skill(2) end},
    {"SKILL 3 [O]",function() skill(3) end},{"DODGE [R]",dodge},{"ULTIMATE [U]",ultimate},
    {"PAIR [P]",pair},{"LOCK [T]",lockTarget},{"POTION [H]",potion},
}
for i,a in ipairs(actions) do local col=(i-1)%3; local row=math.floor((i-1)/3); button(controls,a[1],UDim2.new(0,130,0,34),UDim2.new(0,6+col*138,0,25+row*38),a[2],i==1 and Color3.fromRGB(151,78,50) or nil) end
local movePanel=frame(gui,UDim2.new(0,190,0,118),UDim2.new(0,10,1,-128))
label(movePanel,"MOVE",UDim2.new(1,-10,0,17),UDim2.new(0,7,0,3),Color3.fromRGB(234,194,132),10)
local moving=Vector2.zero
local function hold(text,x,y,vec)
    local b=button(movePanel,text,UDim2.new(0,49,0,36),UDim2.new(0,x,0,y),function() end)
    b.InputBegan:Connect(function(inp) if inp.UserInputType==Enum.UserInputType.Touch or inp.UserInputType==Enum.UserInputType.MouseButton1 then moving=vec end end)
    b.InputEnded:Connect(function(inp) if inp.UserInputType==Enum.UserInputType.Touch or inp.UserInputType==Enum.UserInputType.MouseButton1 then if moving==vec then moving=Vector2.zero end end end)
end
hold("◀",7,44,Vector2.new(-1,0)); hold("▶",121,44,Vector2.new(1,0)); hold("▲",64,24,Vector2.new(0,-1)); hold("▼",64,64,Vector2.new(0,1))
local aiPanel=frame(gui,UDim2.new(0,320,0,126),UDim2.new(0,10,0,225))
label(aiPanel,"TACTICAL AI · INDIVIDUAL SETTINGS",UDim2.new(1,-12,0,18),UDim2.new(0,7,0,3),Color3.fromRGB(234,194,132),10)
local tacticButtons,ultButtons={},{}
for i=1,3 do
    tacticButtons[i]=button(aiPanel,"C"..i.." · "..team[i].Tactic,UDim2.new(0,190,0,27),UDim2.new(0,6,0,23+(i-1)*32),function()
        local current=table.find(TACTICS,team[i].Tactic) or 1
        team[i].Tactic=TACTICS[current%#TACTICS+1]
        tacticButtons[i].Text="C"..i.." · "..team[i].Tactic
        log(team[i].Def.Name.." AI tactic: "..team[i].Tactic)
    end)
    ultButtons[i]=button(aiPanel,"ULT: "..team[i].UltMode,UDim2.new(0,110,0,27),UDim2.new(0,202,0,23+(i-1)*32),function()
        team[i].UltMode=team[i].UltMode=="Auto" and "Manual" or "Auto"
        ultButtons[i].Text="ULT: "..team[i].UltMode
        log(team[i].Def.Name.." Ultimate: "..team[i].UltMode)
    end)
end
local switches=frame(gui,UDim2.new(0,260,0,55),UDim2.new(0,210,1,-65))
local switchBtns={}
for i=1,3 do switchBtns[i]=button(switches,"SWITCH "..i,UDim2.new(0,80,0,38),UDim2.new(0,5+(i-1)*85,0,8),function() switchTo(i) end,DEFS[i].Color) end
local status=frame(gui,UDim2.new(0,310,0,40),UDim2.new(.5,-155,1,-49))
local statusText=label(status,"",UDim2.new(1,-10,1,0),UDim2.new(0,5,0,0),Color3.new(1,1,1),10); statusText.TextXAlignment=Enum.TextXAlignment.Center
local modeBtn
modeBtn=button(gui,"MODE: NORMAL",UDim2.new(0,125,0,32),UDim2.new(1,-137,0,95),function()
    S.Mode=S.Mode=="NORMAL" and "CHALLENGE" or "NORMAL"; modeBtn.Text="MODE: "..S.Mode; log("Difficulty: "..S.Mode)
end,Color3.fromRGB(73,77,91))

local function refresh()
    local lines={}
    for i,m in ipairs(team) do
        table.insert(lines,(i==S.Active and "▶ " or "  ")..i..". "..m.Def.Name.."  "..(m.HP<=0 and "KO" or math.floor(m.HP).." HP").."  ULT "..math.floor(m.Energy).."%")
        switchBtns[i].Text=i==S.Active and "ACTIVE "..i or (m.HP<=0 and "KO "..i or "SWITCH "..i)
        switchBtns[i].BackgroundTransparency=(i==S.Active or m.HP<=0 or S.SwitchCD>0) and .42 or 0
    end
    teamInfo.Text=table.concat(lines,"\n")
    local e=target()
    enemyName.Text=e and (e.Name..(e.Boss and " · PHASE "..e.Phase or "")) or "ENCOUNTER CLEAR"
    enemyInfo.Text=e and (math.floor(e.HP).."/"..e.Max.." HP  ·  BREAK "..math.floor(e.Break).."%") or "All enemies defeated"
    statusText.Text=string.format("Switch %s  ·  Stamina %d  ·  Combo %d%s  ·  Potion %d",S.SwitchCD>0 and string.format("%.1fs",S.SwitchCD) or "READY",math.floor(S.Stamina),S.Combo,S.Pair and " · PAIR READY" or "",S.Potions)
end

local function hideAvatar(char)
    for _,d in ipairs(char:GetDescendants()) do if d:IsA("BasePart") then d.LocalTransparencyModifier=1 elseif d:IsA("Decal") then d.Transparency=1 end end
end
if player.Character then hideAvatar(player.Character) end
player.CharacterAdded:Connect(hideAvatar)

local cam=workspace.CurrentCamera; cam.CameraType=Enum.CameraType.Scriptable; cam.FieldOfView=48
local keyActions={
    [Enum.KeyCode.J]=attack,[Enum.KeyCode.K]=function() skill(1) end,[Enum.KeyCode.L]=function() skill(2) end,
    [Enum.KeyCode.O]=function() skill(3) end,[Enum.KeyCode.R]=dodge,[Enum.KeyCode.U]=ultimate,[Enum.KeyCode.P]=pair,
    [Enum.KeyCode.T]=lockTarget,[Enum.KeyCode.H]=potion,[Enum.KeyCode.One]=function() switchTo(1) end,
    [Enum.KeyCode.Two]=function() switchTo(2) end,[Enum.KeyCode.Three]=function() switchTo(3) end,
}
UIS.InputBegan:Connect(function(input,processed)
    if processed then return end
    local fn=keyActions[input.KeyCode]; if fn then fn() end
    if input.KeyCode==Enum.KeyCode.A or input.KeyCode==Enum.KeyCode.Left then moving=Vector2.new(-1,moving.Y) end
    if input.KeyCode==Enum.KeyCode.D or input.KeyCode==Enum.KeyCode.Right then moving=Vector2.new(1,moving.Y) end
    if input.KeyCode==Enum.KeyCode.W or input.KeyCode==Enum.KeyCode.Up then moving=Vector2.new(moving.X,-1) end
    if input.KeyCode==Enum.KeyCode.S or input.KeyCode==Enum.KeyCode.Down then moving=Vector2.new(moving.X,1) end
end)
UIS.InputEnded:Connect(function(input)
    if input.KeyCode==Enum.KeyCode.A or input.KeyCode==Enum.KeyCode.Left or input.KeyCode==Enum.KeyCode.D or input.KeyCode==Enum.KeyCode.Right then moving=Vector2.new(0,moving.Y) end
    if input.KeyCode==Enum.KeyCode.W or input.KeyCode==Enum.KeyCode.Up or input.KeyCode==Enum.KeyCode.S or input.KeyCode==Enum.KeyCode.Down then moving=Vector2.new(moving.X,0) end
end)

local function moveModels()
    for i,m in ipairs(team) do
        local dx,dz=0,0
        if i~=S.Active then local n=i<S.Active and i or i-1; dx=n==1 and -7 or -10; dz=n==1 and 3.2 or -3.2 end
        m.Model:PivotTo(CFrame.new(S.X+dx,0,S.Z+dz))
        local aura=m.Model:FindFirstChild("ActiveAura"); if aura then aura.Transparency=i==S.Active and .32 or 1 end
        local root=m.Model:FindFirstChild("Root"); local tag=root and root:FindFirstChild("NameTag"); local t=tag and tag:FindFirstChildOfClass("TextLabel")
        if t then t.Text=m.Def.Name..(i==S.Active and " · PLAYER" or " · AI") end
    end
end
local function updateEnemies(dt)
    for _,e in ipairs(alive()) do
        e.Stagger=math.max(0,e.Stagger-dt); e.Weak=math.max(0,e.Weak-dt)
        if e.Boss then e.WeakCycle-=dt; if e.WeakCycle<=0 then e.Weak=2.4; e.WeakCycle=8; log("BOSS WEAK POINT EXPOSED!") end end
        e.NextAttack-=dt
        if e.NextAttack<=0 and e.Telegraph<=0 then
            e.Telegraph=.82; e.NextAttack=S.Mode=="CHALLENGE" and 3.1 or (e.Boss and (e.Phase>=3 and 3.1 or e.Phase==2 and 4 or 5) or 6.2)
            effect(e.Model:GetPivot().Position+Vector3.new(0,4,0),Color3.fromRGB(232,95,83)); log(e.Name.." is preparing an attack!")
        elseif e.Telegraph>0 then
            e.Telegraph-=dt
            if e.Telegraph<=0 then
                local c=team[S.Active]
                if os.clock()<S.Invul then if os.clock()<S.Perfect then log("PERFECT DODGE · COUNTER WINDOW!") end
                elseif c.HP>0 then local base=e.Boss and (e.Phase>=3 and 150 or e.Phase==2 and 125 or 105) or 52; local n=base*(S.Mode=="CHALLENGE" and 1.5 or 1); setHP(c,c.HP-n); log(e.Name.." hit "..c.Def.Name.." for "..math.floor(n)) end
            end
        end
    end
end
local function updateAI(dt)
    for i,m in ipairs(team) do
        if i~=S.Active and m.HP>0 then
            m.AI-=dt
            if m.AI<=0 then
                m.AI=m.Tactic=="Aggressive" and .72 or m.Tactic=="Defensive" and 1.9 or m.Tactic=="Support" and 1.55 or 1.15
                if m.Tactic=="Support" then
                    local lowest; for _,ally in ipairs(team) do if ally.HP>0 and (not lowest or ally.HP<lowest.HP) then lowest=ally end end
                    if lowest and lowest.HP<850 then local before=lowest.HP; lowest.HP=math.min(1000,lowest.HP+55); log(m.Def.Name.." AI SUPPORT · +"..math.floor(lowest.HP-before).." HP") end
                else
                    local e=target(); if e then local old=S.Active; S.Active=i; hit(e,m.Tactic=="Aggressive" and 29 or m.Tactic=="Defensive" and 12 or 18,"TACTICAL AI",7,false); S.Active=old end
                end
                if m.UltMode=="Auto" and m.Energy>=100 then local old=S.Active; S.Active=i; ultimate(); S.Active=old end
            end
        end
    end
end
local last=os.clock(); local timer=0
RunService.RenderStepped:Connect(function()
    local now=os.clock(); local dt=math.min(now-last,.05); last=now
    if not S.Won and not S.Lost then
        S.X=math.clamp(S.X+moving.X*CFG.MoveSpeed*dt,-52,43); S.Z=math.clamp(S.Z+moving.Y*CFG.MoveSpeed*dt*.55,-10,10)
        S.SwitchCD=math.max(0,S.SwitchCD-dt); S.Stamina=math.min(100,S.Stamina+CFG.StaminaRegen*dt)
        for _,m in ipairs(team) do for j=1,3 do m.CD[j]=math.max(0,m.CD[j]-dt) end end
        if now>S.ComboUntil then S.Combo=0 end
        if team[S.Active].HP<=0 then
            for i,m in ipairs(team) do if m.HP>0 then switchTo(i,true); break end end
            if team[1].HP<=0 and team[2].HP<=0 and team[3].HP<=0 then S.Lost=true; log("TEAM KO — RESTART THE EXPERIENCE TO RETRY") end
        end
        moveModels(); updateEnemies(dt); updateAI(dt)
    end
    local focus=Vector3.new(S.X+3,3.5,0); cam.CFrame=CFrame.lookAt(focus+Vector3.new(0,15,56),focus)
    timer+=dt; if timer>.12 then timer=0; refresh() end
end)
log("ROBLOX COMBAT ALPHA READY · A/D move · J attack · K/L/O skills")
refresh()
