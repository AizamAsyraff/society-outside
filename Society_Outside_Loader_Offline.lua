--[[
    SOCIETY // OUTSIDE LOADER
    Keyless build. Embedded core.
    Core: recovered Noic Outside (Silent Aim / Aimbot / ESP).
    Execute while in the Outside game. Right Shift opens the menu.
]]

local CONFIG = {
    -- Optional raw URL to an Outside_Society_Edition.lua build.
    -- Leave empty to use the embedded build below.
    RemoteSource = "",
}

local EMBEDDED_SOURCE = [====[
--[[
    Outside — Society Edition
    Recovered from the protected Noic Outside build (LuaGuard / NyxFuscate).
    Keyless. LuaGuard live registration and external tracking removed.
    Original core: Silent Aim / Aimbot / ESP by Noic.
]]

-- https://lua.expert

local __G = _G
local v15 = __G
local _getgenv = getgenv
local v16 = __G

if type(_getgenv) == "function" then
    local v17

    v17, v16 = pcall(getgenv)

    if v17 and type(v16) == "table" then
        v15 = v16
    else
        v16 = __G
    end
end

if type(v16) ~= "table" then
    error("[Society] executor environment unavailable", 0)
end

-- LuaGuard delivery grant requirement removed in Society edition
-- LuaGuard live-registration transport removed in Society edition
print("[Society] core: booting")

if game.GameId ~= 10772655994 then
    warn("[Society] This version is for Outside.")

    return
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local v62 = type(getgenv) == "function" and getgenv() or _G
local __NoicOutside = v62.__NoicOutside
local v63 = __NoicOutside

if __NoicOutside then
    v63 = __NoicOutside.Settings and table.clone(__NoicOutside.Settings)

    if type(__NoicOutside.Unload) == "function" then
        pcall(__NoicOutside.Unload, __NoicOutside)
    end
end

local t9 = {
    Running = true,
    Version = "1.4",
    Status = "Loading",
    Objects = {},
    Connections = {},
    Players = {},
    Modified = {},
    Hooks = {},
    Stats = {
        Inputs = 0,
        Adjusted = 0,
        Errors = 0
    }
}
local t10 = {
    SilentAim = false,
    Aimbot = false,
    Activation = "While aiming",
    Smooth = 0.12,
    TurnSpeed = 240,
    AimPart = "Head",
    FOV = 160,
    Range = 1500,
    VisibleCheck = true,
    TeamCheck = true,
    IgnoreProtected = true,
    ShowFOV = true,
    HighlightTarget = true,
    KeepTarget = true,
    BodyFallback = true,
    AutoFire = false,
    AutoReload = false,
    ReloadAt = 3,
    NoRecoil = false,
    NoSpread = false,
    NoScopeShake = false,
    ESP = true,
    Boxes = true,
    CornerBoxes = false,
    Skeleton = true,
    SkeletonThickness = 1,
    Names = true,
    Health = true,
    Distance = true,
    Chams = false,
    Tracers = false,
    Offscreen = false,
    EnemyOnly = true,
    ESPDistance = 2000,
    ESPHz = 30,
    EnemyColor = Color3.fromRGB(255, 100, 115),
    TeamColor = Color3.fromRGB(100, 180, 255),
    TargetColor = Color3.fromRGB(140, 255, 160),
    BoxColor = Color3.new(0, 0, 0),
    SkeletonColor = Color3.new(0, 0, 0),
    NameColor = Color3.fromRGB(235, 235, 235),
    Crosshair = false,
    CrosshairSize = 6,
    CrosshairColor = Color3.new(1, 1, 1)
}

if v63 then
    for v64, v65 in pairs(v63) do
        if t10[v64] ~= nil and typeof(v65) == typeof(t10[v64]) then
            t10[v64] = v65
        end
    end
end

t10.ESP = true

if __NoicOutside and __NoicOutside.Version ~= "1.2" and __NoicOutside.Version ~= "1.3" and __NoicOutside.Version ~= "1.4" then
    t10.AimPart = "Head"
    t10.Skeleton = true
end

t9.Settings = t10
v62.__NoicOutside = t9

local Alive, Create, Connect, Report, RestoreMods

function t9.Stop(p10) -- line: 296
    -- upvalues: t10 (copy), RestoreMods (ref)
    for _, v68 in ipairs({ "SilentAim", "Aimbot", "AutoFire", "AutoReload", "NoRecoil", "NoSpread", "NoScopeShake" }) do
        t10[v68] = false

        if p10.Window and not p10.Window.unloaded then
            pcall(p10.Window.Set, p10.Window, v68, false)
        end
    end

    RestoreMods()
end

function t9.Unload(p11) -- line: 303
    -- upvalues: RunService (copy), v62 (copy), RestoreMods (ref)
    if p11.Cleaned then
        return
    end

    p11.Cleaned = true
    p11.Running = false

    if p11.RestoreCursor then
        pcall(p11.RestoreCursor, p11)
    end

    RunService:UnbindFromRenderStep("NoicOutsideAim")
    RunService:UnbindFromRenderStep("NoicOutsideVisuals")

    if RestoreMods then
        RestoreMods()
    end

    for _, v69 in ipairs(p11.Hooks) do
        pcall(function() -- (??) | line: 310
            -- upvalues: v69 (copy)
            if v69.object[v69.key] == v69.wrapper then
                v69.object[v69.key] = v69.original
            end
        end)
    end

    for _, v70 in ipairs(p11.Connections) do
        pcall(function() -- (??) | line: 311
            -- upvalues: v70 (copy)
            v70:Disconnect()
        end)
    end

    for v71 in pairs(p11.Objects) do
        pcall(function() -- (??) | line: 312
            -- upvalues: v71 (copy)
            v71:Destroy()
        end)
    end

    if p11.Window and not p11.Window.unloaded then
        pcall(p11.Window.Unload, p11.Window)
    end

    if v62.__NoicOutside == p11 then
        v62.__NoicOutside = nil
    end
end

local v72, v73 = xpcall(function() -- (??) | line: 316
    -- upvalues: Players (copy), ReplicatedStorage (copy), RunService (copy), UserInputService (copy), LocalPlayer (copy), v62 (copy), t9 (copy), t10 (copy), Alive (ref), Create (ref), Connect (ref), Report (ref), RestoreMods (ref)
    local NoicOutsideRuntime, NoicOutsideRuntime2 = function()
return function(Players,RS,RunService,UIS,LP,ENV,KEY,Hub,Settings)
local function alive()return Hub.Running and ENV[KEY]==Hub end
local function create(class,props,parent)
    local ok,obj=pcall(Instance.new,class);if not ok then return nil end
    local applied=pcall(function()for key,value in pairs(props or {})do obj[key]=value end;if parent then obj.Parent=parent end end)
    if not applied then obj:Destroy()return nil end
    Hub.Objects[obj]=true;return obj
end
local function connect(signal,callback)
    local link=signal:Connect(callback);table.insert(Hub.Connections,link);return link
end
local function report(where,err)
    Hub.Stats.Errors+=1;Hub.LastError=where..": "..tostring(err)
    if os.clock()-(Hub.WarnAt or -10)>5 then Hub.WarnAt=os.clock();warn("[Society] "..Hub.LastError)end
end
local function restoreMods()
    for object,fields in pairs(Hub.Modified)do
        for key,entry in pairs(fields)do pcall(function()if object[key]==entry.applied then object[key]=entry.original end end)end
    end
    table.clear(Hub.Modified)
end
print("[Society] core: waiting for game modules")
local sharedFolder=assert(RS:WaitForChild("Shared",15),"Outside modules unavailable")
local CoreWeapons=require(assert(sharedFolder:WaitForChild("CoreWeapons",15),"Weapon module unavailable"))
local Clans=require(assert(sharedFolder:WaitForChild("Clans",15),"Clan module unavailable"))
local State,Callbacks,NativeShotParams
local function scanBinding()
    if State and Callbacks and State.character==LP.Character and type(Callbacks.weapon)=="function"then return true end
    if type(filtergc)~="function"then Hub.Status="Executor needs filtered table scanning";return false end
    local ok,states=pcall(filtergc,"table",{Keys={"slots","predicted","camDist","recoilErr"}},false)
    if ok and type(states)=="table"then for _,item in pairs(states)do if type(item)=="table"and item.character==LP.Character then State=item;break end end end
    local found,callbacks=pcall(filtergc,"table",{Keys={"shotCast","muzzleOf","aimPoint","screenDir","weapon","fire"}},false)
    if found and type(callbacks)=="table"then
        if #callbacks==1 then Callbacks=callbacks[1]
        elseif State then
            local getter=type(getupvalues)=="function"and getupvalues or (debug and debug.getupvalues)
            if type(getter)=="function"then for _,item in pairs(callbacks)do
                local read,values=pcall(getter,item.weapon)
                if read and type(values)=="table"then for _,value in pairs(values)do if value==State then Callbacks=item;break end end end
                if Callbacks==item then break end
            end end
        end
    end
    if Callbacks then
        local getter=type(getupvalues)=="function"and getupvalues or (debug and debug.getupvalues)
        if type(getter)=="function"then
            local ok,values=pcall(getter,Callbacks.shotCast)
            if ok and type(values)=="table"then for _,value in pairs(values)do if typeof(value)=="RaycastParams"then NativeShotParams=value;break end end end
        end
    end
    Hub.State=State;Hub.Callbacks=Callbacks
    Hub.Status=State and Callbacks and "Weapon controls ready"or "Waiting for character controls"
    return State~=nil and Callbacks~=nil
end
local function config()
    if not Callbacks then return nil end
    local ok,value=pcall(Callbacks.weapon)
    return ok and type(value)=="table"and value or nil
end
local function friendly(player)
    if player==LP then return true end
    if player.Team and LP.Team and player.Team==LP.Team then return true end
    local ok,same=pcall(Clans.sameClan,LP,player)
    return ok and same==true
end
local function body(character)
    return character and character:FindFirstChildOfClass("Humanoid"),character and character:FindFirstChild("HumanoidRootPart")
end
local function aimPart(character)
    local part=character and (character:FindFirstChild(Settings.AimPart)or character:FindFirstChild("UpperTorso")or character:FindFirstChild("Torso")or character:FindFirstChild("Head"))
    return part and part:IsA("BasePart")and part or nil
end
local function protected(character)
    return not character or character:FindFirstChildOfClass("ForceField")~=nil
        or character:GetAttribute("Zone")=="Safe"or character:GetAttribute("SpawnProtected")==true
        or character:GetAttribute("SpawnShield")==true or character:GetAttribute("Passive")==true
end
local function eligible(player)
    if player==LP or Settings.TeamCheck and friendly(player)then return false end
    local character=player.Character
    local humanoid=body(character)
    if not humanoid or humanoid.Health<=0 or not aimPart(character)then return false end
    if Settings.IgnoreProtected and protected(character)then return false end
    return true
end
Hub.IsProtected=protected;Hub.Eligible=eligible
local function weaponRange(profile)
    local weapon=not profile and config()
    profile=profile or weapon and weapon.Gta
    return type(profile)=="table"and tonumber(profile.Range)and math.max(0,profile.Range*(CoreWeapons.Scale or 2.9))or nil
end
local visibilityParams=RaycastParams.new()
visibilityParams.FilterType=Enum.RaycastFilterType.Exclude;visibilityParams.IgnoreWater=true
local visibilityIgnore={}
local function visible(origin,point,character)
    local ignore=visibilityIgnore;table.clear(ignore)
    if LP.Character then table.insert(ignore,LP.Character)end
    if workspace.CurrentCamera then table.insert(ignore,workspace.CurrentCamera)end
    if NativeShotParams then for _,obj in ipairs(NativeShotParams.FilterDescendantsInstances)do if obj~=character then table.insert(ignore,obj)end end end
    visibilityParams.FilterDescendantsInstances=ignore
    local hit=workspace:Raycast(origin,point-origin,visibilityParams)
    return not hit or hit.Instance:IsDescendantOf(character)
end
local fallbackParts={"UpperTorso","Torso","LowerTorso"}
local function pickTarget(origin,maxRange,allowed,requireVisible)
    local camera=workspace.CurrentCamera
    if not camera then return nil end
    origin=origin or camera.CFrame.Position
    local center=camera.ViewportSize/2
    local range=math.min(Settings.Range,maxRange or math.huge)
    local candidates={}
    local held=Settings.KeepTarget and Hub.Target and Hub.Target.Player
    for _,player in ipairs(Players:GetPlayers())do if (not allowed or allowed[player.Character])and eligible(player)then
        local character=player.Character
        local primary=aimPart(character)
        local parts={primary}
        if Settings.BodyFallback then
            for _,name in ipairs(fallbackParts)do
                local part=character:FindFirstChild(name)
                if part and part:IsA("BasePart")and not table.find(parts,part)then table.insert(parts,part)end
            end
        end
        local choices={}
        local score=math.huge
        for _,part in ipairs(parts)do
            local screen,on=camera:WorldToViewportPoint(part.Position)
            local radius=(Vector2.new(screen.X,screen.Y)-center).Magnitude
            local distance=(part.Position-origin).Magnitude
            if on and screen.Z>0 and radius<=Settings.FOV and distance<=range then
                table.insert(choices,{Player=player,Character=character,Part=part,Radius=radius,Distance=distance})
                score=math.min(score,radius)
            end
        end
        if #choices>0 then
            table.insert(candidates,{Choices=choices,Score=score-(player==held and 12 or 0)})
        end
    end end
    table.sort(candidates,function(left,right)return left.Score<right.Score end)
    for _,candidate in ipairs(candidates)do
        for _,choice in ipairs(candidate.Choices)do
            if not requireVisible or visible(origin,choice.Part.Position,choice.Character)then return choice end
        end
    end
end
Hub.PickTarget=pickTarget
local function hook(object,key,wrapperFactory)
    local original=object[key];assert(type(original)=="function","Missing weapon function: "..key)
    local wrapper=wrapperFactory(original)
    object[key]=wrapper;table.insert(Hub.Hooks,{object=object,key=key,original=original,wrapper=wrapper})
end
hook(CoreWeapons,"bendTarget",function(original)
    return function(profile,origin,direction,zoomed,characters,maxRange)
        if not alive()or not Settings.SilentAim or Hub.MenuOpen then return original(profile,origin,direction,zoomed,characters,maxRange)end
        Hub.Stats.Inputs+=1
        local filtered,allowed={},{}
        for _,character in pairs(characters or {})do
            local player=Players:GetPlayerFromCharacter(character)
            if (not player or eligible(player))and(not Settings.IgnoreProtected or not protected(character))then
                table.insert(filtered,character);allowed[character]=true
            end
        end
        local range=weaponRange(profile)or maxRange
        local ok,target=pcall(pickTarget,origin,range,allowed,true)
        if not ok then report("Silent aim",target)
        elseif target then
            Hub.Stats.Adjusted+=1;Hub.LastAim={player=target.Player.Name,part=target.Part.Name,time=os.clock()}
            local delta=target.Part.Position-origin
            local distance=(delta-direction*delta:Dot(direction)).Magnitude
            return target.Part.Position,target.Character,distance,target.Part
        end
        return original(profile,origin,direction,zoomed,filtered,maxRange)
    end
end)
local function patchNumber(object,key,enabled,value)
    if type(object)~="table"or type(object[key])~="number"then return end
    local fields=Hub.Modified[object]
    local entry=fields and fields[key]
    if enabled then
        if not entry then
            fields=fields or {};Hub.Modified[object]=fields
            entry={original=object[key],applied=value};fields[key]=entry
        end
        if object[key]~=value then object[key]=value end
    elseif entry then
        if object[key]==entry.applied then object[key]=entry.original end
        fields[key]=nil;if not next(fields)then Hub.Modified[object]=nil end
    end
end
hook(CoreWeapons,"kick",function(original)return function(...)
    if alive()and Settings.NoRecoil then return 0 end
    return original(...)
end end)
local function applyWeapon()
    local weapon=config()
    if not weapon then return end
    patchNumber(weapon,"Recoil",Settings.NoRecoil,0)
    patchNumber(weapon,"AimSpread",Settings.NoSpread,0)
    patchNumber(weapon,"HipSpread",Settings.NoSpread,0)
    if type(weapon.Gta)=="table"then patchNumber(weapon.Gta,"BatchSpread",Settings.NoSpread,0)end
    if type(weapon.Projectile)=="table"then patchNumber(weapon.Projectile,"HipSpread",Settings.NoSpread,0)end
    Hub.Weapon=State and State.slot
end
local function aimStep(dt)
    Hub.AimbotStatus="Off"
    if not(Settings.Aimbot or Settings.NoRecoil or Settings.NoScopeShake)then return end
    if not alive()or not State or State.dead or State.character~=LP.Character then Hub.AimbotStatus="Waiting for character";return end
    Hub.MenuOpen=Hub.Window and Hub.Window.visible==true or false
    if Settings.NoRecoil then State.recoilErr=0;State.climbUp=0;State.climbBack=0;State.climbSide=0 end
    if Settings.NoRecoil or Settings.NoScopeShake then
        State.shake=0
        if type(State.recoilShakes)=="table"then table.clear(State.recoilShakes)end
    end
    if not Settings.Aimbot then return end
    if Hub.MenuOpen or UIS:GetFocusedTextBox()then Hub.AimbotStatus="Menu open";return end
    local active=Settings.Activation=="Always"or State.aimHold==true or UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    local target=Hub.Target
    if not active then Hub.AimbotStatus="Hold right click";return end
    if not target or target.Player.Character~=target.Character or not eligible(target.Player)then Hub.AimbotStatus="No target";return end
    local camera=workspace.CurrentCamera
    if not camera or not target.Part.Parent then return end
    if Settings.VisibleCheck and not visible(camera.CFrame.Position,target.Part.Position,target.Character)then Hub.AimbotStatus="Target behind cover";return end
    local pitch,yaw=CFrame.lookAt(camera.CFrame.Position,target.Part.Position):ToEulerAnglesYXZ()
    local currentPitch,currentYaw=camera.CFrame:ToEulerAnglesYXZ()
    local yawDelta=(yaw-currentYaw+math.pi)%(math.pi*2)-math.pi
    local pitchDelta=pitch-currentPitch
    local alpha=1-math.exp(-dt/math.max(Settings.Smooth,.01))
    local limit=math.rad(Settings.TurnSpeed)*math.min(dt,.05)
    State.yaw+=math.clamp(yawDelta*alpha,-limit,limit)
    State.pitch=math.clamp(State.pitch+math.clamp(pitchDelta*alpha,-limit,limit),-1.35,1.35)
    Hub.AimbotStatus="Tracking";Hub.AimbotFrames=(Hub.AimbotFrames or 0)+1
end
Hub.AimStep=aimStep
local pg=LP:WaitForChild("PlayerGui")
local overlay=create("ScreenGui",{Name="NoicOutsideOverlay",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=200,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},pg)
assert(overlay,"Overlay unavailable")
local highlightFolder=create("Folder",{Name="NoicOutsideHighlights"},workspace)
local function line(parent)
    return create("Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Visible=false},parent)
end
local function show(object,value)
    if object.Visible~=value then object.Visible=value end
end
local lineColors=setmetatable({},{__mode="k"})
local function drawLine(object,first,last,color,width)
    local delta=last-first
    object.Position=UDim2.fromOffset((first.X+last.X)/2,(first.Y+last.Y)/2)
    object.Size=UDim2.fromOffset(delta.Magnitude,width or 1)
    object.Rotation=math.deg(math.atan2(delta.Y,delta.X))
    if lineColors[object]~=color then object.BackgroundColor3=color;lineColors[object]=color end
    show(object,true)
end
local skeletonPairs={
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},{"LowerTorso","LeftUpperLeg"},
    {"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
    {"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}
}
local function removeESP(player)
    local row=Hub.Players[player];if not row then return end
    if row.CharacterLinks then for _,link in ipairs(row.CharacterLinks)do
        link:Disconnect();local index=table.find(Hub.Connections,link);if index then table.remove(Hub.Connections,index)end
    end end
    for _,descendant in ipairs(row.Group:GetDescendants())do Hub.Objects[descendant]=nil end
    Hub.Objects[row.Group]=nil;Hub.Objects[row.Highlight]=nil
    row.Group:Destroy();row.Highlight:Destroy();Hub.Players[player]=nil
end
local function espRow(player)
    local row=Hub.Players[player];if row then return row end
    local group=create("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0},overlay)
    local box=create("Frame",{BackgroundTransparency=1,BorderSizePixel=0},group)
    local stroke=create("UIStroke",{Thickness=1},box)
    local name=create("TextLabel",{Size=UDim2.new(1,100,0,18),Position=UDim2.new(0,-50,0,-20),BackgroundTransparency=1,Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=Color3.fromRGB(235,235,235),TextStrokeColor3=Color3.new(0,0,0),TextStrokeTransparency=.15},box)
    local health=create("Frame",{Size=UDim2.new(0,3,1,0),Position=UDim2.fromOffset(-6,0),BackgroundColor3=Color3.fromRGB(40,40,40),BorderSizePixel=0},box)
    local fill=create("Frame",{AnchorPoint=Vector2.new(0,1),Position=UDim2.fromScale(0,1),Size=UDim2.fromScale(1,1),BorderSizePixel=0,BackgroundColor3=Color3.new(1,1,1)},health)
    local arrow=create("TextLabel",{Text="▲",Size=UDim2.fromOffset(20,20),AnchorPoint=Vector2.new(.5,.5),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=18,Visible=false},group)
    local highlight=create("Highlight",{Enabled=false,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,FillTransparency=1,OutlineTransparency=0},highlightFolder)
    row={Group=group,Box=box,Stroke=stroke,Name=name,Health=health,Fill=fill,Arrow=arrow,Highlight=highlight,Trace=line(group),Skeleton={},Corners={}}
    for index=1,#skeletonPairs do row.Skeleton[index]=line(group)end
    for index=1,8 do row.Corners[index]=line(group)end
    Hub.Players[player]=row;return row
end
local fov=create("Frame",{Name="FOV",AnchorPoint=Vector2.new(.5,.5),BackgroundTransparency=1,Visible=false},overlay)
create("UICorner",{CornerRadius=UDim.new(1,0)},fov)
local fovStroke=create("UIStroke",{Thickness=1.2,Transparency=.25},fov)
local targetHighlight=create("Highlight",{Enabled=false,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,FillTransparency=1,OutlineTransparency=0},highlightFolder)
local crossHorizontal,crossVertical=line(overlay),line(overlay)
local boxOffsets={
    Vector3.new(-1,-1,-1),Vector3.new(1,-1,-1),Vector3.new(-1,1,-1),Vector3.new(1,1,-1),
    Vector3.new(-1,-1,1),Vector3.new(1,-1,1),Vector3.new(-1,1,1),Vector3.new(1,1,1)
}
local boxEdges={{1,2},{1,3},{1,5},{2,4},{2,6},{3,4},{3,7},{4,8},{5,6},{5,7},{6,8},{7,8}}
local cornerPoints={{0,0,1,1},{1,0,-1,1},{0,1,1,-1},{1,1,-1,-1}}
local projection={}
local function includePoint(view,point,left,top,right,bottom)
    local scale=view.Focal/math.max(-point.Z,view.Near)
    local screenX=view.Center.X+point.X*scale
    local screenY=view.Center.Y-point.Y*scale
    return math.min(left,screenX),math.min(top,screenY),math.max(right,screenX),math.max(bottom,screenY)
end
local function projectBox(view,frame,size,points)
    local half=size*.5
    local inside=frame:PointToObjectSpace(view.Frame.Position)
    if math.abs(inside.X)<half.X and math.abs(inside.Y)<half.Y and math.abs(inside.Z)<half.Z then return nil,nil,nil,nil,true end
    local relative=view.Frame:ToObjectSpace(frame)
    local left,top,right,bottom=math.huge,math.huge,-math.huge,-math.huge
    local front=0
    for index,offset in ipairs(boxOffsets)do
        local point=relative*(offset*half);points[index]=point
        if -point.Z>=view.Near then
            front+=1;left,top,right,bottom=includePoint(view,point,left,top,right,bottom)
        end
    end
    if front==0 then return nil end
    if front<8 then for _,edge in ipairs(boxEdges)do
        local first,last=points[edge[1]],points[edge[2]]
        local firstDepth,lastDepth=-first.Z,-last.Z
        if (firstDepth>=view.Near)~=(lastDepth>=view.Near)then
            local point=first:Lerp(last,(view.Near-firstDepth)/(lastDepth-firstDepth))
            left,top,right,bottom=includePoint(view,point,left,top,right,bottom)
        end
    end end
    if right<0 or left>view.Size.X or bottom<0 or top>view.Size.Y then return nil end
    left=math.max(left,0);right=math.min(right,view.Size.X-1)
    top=math.max(top,0);bottom=math.min(bottom,view.Size.Y-1)
    if right<=left or bottom<=top then return nil end
    return left,top,math.max(1,right-left),math.max(1,bottom-top)
end
local function clipEdge(slope,distance,enter,exit)
    if math.abs(slope)<1e-8 then if distance<0 then return nil end
    elseif slope<0 then enter=math.max(enter,distance/slope)
    else exit=math.min(exit,distance/slope)end
    if enter>exit then return nil end
    return enter,exit
end
local function projectSegment(view,first,last)
    first=view.Frame:PointToObjectSpace(first);last=view.Frame:PointToObjectSpace(last)
    local firstDepth,lastDepth=-first.Z,-last.Z
    if firstDepth<view.Near and lastDepth<view.Near then return nil end
    if firstDepth<view.Near then first=first:Lerp(last,(view.Near-firstDepth)/(lastDepth-firstDepth))
    elseif lastDepth<view.Near then last=last:Lerp(first,(view.Near-lastDepth)/(firstDepth-lastDepth))end
    local firstX,firstY=view.Center.X+first.X*view.Focal/-first.Z,view.Center.Y-first.Y*view.Focal/-first.Z
    local lastX,lastY=view.Center.X+last.X*view.Focal/-last.Z,view.Center.Y-last.Y*view.Focal/-last.Z
    local deltaX,deltaY=lastX-firstX,lastY-firstY
    local enter,exit=0,1
    enter,exit=clipEdge(-deltaX,firstX,enter,exit);if not enter then return nil end
    enter,exit=clipEdge(deltaX,view.Size.X-firstX,enter,exit);if not enter then return nil end
    enter,exit=clipEdge(-deltaY,firstY,enter,exit);if not enter then return nil end
    enter,exit=clipEdge(deltaY,view.Size.Y-firstY,enter,exit);if not enter then return nil end
    return Vector2.new(firstX+deltaX*enter,firstY+deltaY*enter),Vector2.new(firstX+deltaX*exit,firstY+deltaY*exit)
end
local styleKeys={"Boxes","CornerBoxes","Names","Distance","Health","Chams","BoxColor","NameColor","SkeletonColor","SkeletonThickness"}
local espStyle,styleRevision={},0
local function refreshESP()
    local camera=workspace.CurrentCamera
    local now=os.clock()
    for _,player in ipairs(Players:GetPlayers())do if player~=LP then
        local character=player.Character
        local humanoid,root=body(character)
        local isFriendly=friendly(player)
        local allowed=Settings.ESP and camera and humanoid and humanoid.Health>0 and root
            and (root.Position-camera.CFrame.Position).Magnitude<=Settings.ESPDistance and(not Settings.EnemyOnly or not isFriendly)
        local row=Hub.Players[player]
        if allowed then
            row=row or espRow(player)
            if row.Character~=character then
                if row.CharacterLinks then for _,link in ipairs(row.CharacterLinks)do
                    link:Disconnect();local index=table.find(Hub.Connections,link);if index then table.remove(Hub.Connections,index)end
                end end
                row.Character=character;row.PartsDirty=true
                local function changed()row.PartsDirty=true end
                row.CharacterLinks={connect(character.ChildAdded,changed),connect(character.ChildRemoved,changed)}
            end
            if row.PartsDirty then
                row.PartsDirty=false;row.BodyParts={};row.BoundsAt=0;row.BoundsSize=nil
                for _,part in ipairs(character:GetChildren())do if part:IsA("BasePart")and part.Name~="HumanoidRootPart"then table.insert(row.BodyParts,part)end end
                for _,lineObject in ipairs(row.Skeleton)do show(lineObject,false)end
                row.Bones={};row.BoneNodes={};local nodes={}
                local function node(part)
                    local entry=nodes[part]
                    if not entry then entry={Part=part};nodes[part]=entry;table.insert(row.BoneNodes,entry)end
                    return entry
                end
                for index,pair in ipairs(skeletonPairs)do
                    local first,last=character:FindFirstChild(pair[1]),character:FindFirstChild(pair[2])
                    if first and last and first:IsA("BasePart")and last:IsA("BasePart")then
                        table.insert(row.Bones,{node(first),node(last),row.Skeleton[index]})
                    end
                end
            end
            if now-(row.BoundsAt or 0)>=.15 or not row.BoundsSize then
                local low=Vector3.new(math.huge,math.huge,math.huge);local high=-low;local count=0
                local abs=math.abs
                for _,part in ipairs(row.BodyParts)do if part.Parent==character and(part.Position-root.Position).Magnitude<15 then
                    local relative=root.CFrame:ToObjectSpace(part.CFrame);local half=part.Size*.5
                    local x,y,z,a,b,c,d,e,f,g,h,i=relative:GetComponents()
                    local extent=Vector3.new(abs(a)*half.X+abs(b)*half.Y+abs(c)*half.Z,
                        abs(d)*half.X+abs(e)*half.Y+abs(f)*half.Z,abs(g)*half.X+abs(h)*half.Y+abs(i)*half.Z)
                    local center=Vector3.new(x,y,z)
                    low=low:Min(center-extent);high=high:Max(center+extent);count+=1
                end end
                row.BoundsCenter=count>0 and(low+high)*.5 or Vector3.new(0,0,0)
                row.BoundsSize=count>0 and(high-low)or Vector3.new(3,6,2);row.BoundsAt=now
            end
            row.Root,row.Humanoid,row.Friendly=root,humanoid,isFriendly
            row.ProjectPoints=row.ProjectPoints or {};row.NameText=player.DisplayName
        end
        if row then row.Allowed=allowed==true end
    end end
end
local function renderESP()
    local camera=workspace.CurrentCamera;if not camera then return end
    local now=os.clock();local restyle=false
    for _,key in ipairs(styleKeys)do if espStyle[key]~=Settings[key]then espStyle[key]=Settings[key];restyle=true end end
    if restyle then styleRevision+=1 end
    projection.Frame=camera.CFrame;projection.Size=camera.ViewportSize;projection.Center=projection.Size/2
    projection.Focal=projection.Size.Y*.5/math.tan(math.rad(camera.FieldOfView)*.5);projection.Near=.05
    local center=projection.Center
    for player,row in pairs(Hub.Players)do
        local character,root,humanoid=row.Character,row.Root,row.Humanoid
        local allowed=Settings.ESP and row.Allowed and character==player.Character and root and root.Parent and humanoid and humanoid.Health>0
        local distance=allowed and (root.Position-projection.Frame.Position).Magnitude or math.huge
        allowed=allowed and distance<=Settings.ESPDistance
        show(row.Group,allowed==true)
        if allowed then
            local color=row.Friendly and Settings.TeamColor or Settings.EnemyColor
            if Hub.Target and Hub.Target.Player==player then color=Settings.TargetColor end
            local rootPosition=root.Position
            local left,upper,width,height,inside=projectBox(projection,root.CFrame*CFrame.new(row.BoundsCenter),row.BoundsSize,row.ProjectPoints)
            local shown=left~=nil
            show(row.Box,shown)
            if row.StyleRevision~=styleRevision then
                row.StyleRevision=styleRevision
                row.Stroke.Enabled=Settings.Boxes and not Settings.CornerBoxes;row.Stroke.Color=Settings.BoxColor
                row.Name.Visible=Settings.Names or Settings.Distance;row.Name.TextColor3=Settings.NameColor;row.Health.Visible=Settings.Health
                row.TextAt=0
            end
            if shown then
                row.Box.Position=UDim2.fromOffset(left,upper);row.Box.Size=UDim2.fromOffset(width,height)
                if now-(row.TextAt or 0)>=.15 then
                    row.TextAt=now;row.Name.Text=(Settings.Names and row.NameText or "")..(Settings.Distance and "  "..math.floor(distance).." studs"or "")
                end
                local ratio=math.clamp(humanoid.Health/math.max(humanoid.MaxHealth,1),0,1)
                if row.HealthRatio~=ratio then row.HealthRatio=ratio;row.Fill.Size=UDim2.fromScale(1,ratio)end
                if Settings.Boxes and Settings.CornerBoxes then
                    local length=math.clamp(math.min(width,height)*.28,3,16)
                    for index,corner in ipairs(cornerPoints)do
                        local point=Vector2.new(left+width*corner[1],upper+height*corner[2])
                        drawLine(row.Corners[index*2-1],point,point+Vector2.new(length*corner[3],0),Settings.BoxColor,2)
                        drawLine(row.Corners[index*2],point,point+Vector2.new(0,length*corner[4]),Settings.BoxColor,2)
                    end
                    row.CornersOn=true
                end
                if Settings.Tracers then
                    local endpoint=Vector2.new(math.clamp(left+width*.5,0,projection.Size.X),math.clamp(upper+height,0,projection.Size.Y))
                    drawLine(row.Trace,Vector2.new(center.X,projection.Size.Y-4),endpoint,Settings.BoxColor)
                end
                if Settings.Skeleton then
                    for _,node in ipairs(row.BoneNodes)do
                        local part=node.Part;node.Valid=part.Parent==character
                        if node.Valid then
                            node.World=part.Position;local point=camera:WorldToViewportPoint(node.World)
                            node.Screen=Vector2.new(point.X,point.Y)
                            node.OnScreen=point.Z>=projection.Near and point.X>=0 and point.X<=projection.Size.X and point.Y>=0 and point.Y<=projection.Size.Y
                        end
                    end
                    for _,bones in ipairs(row.Bones)do
                        local first,last,lineObject=bones[1],bones[2],bones[3]
                        if first.Valid and last.Valid then
                            local a,b
                            if first.OnScreen and last.OnScreen then a,b=first.Screen,last.Screen
                            else a,b=projectSegment(projection,first.World,last.World)end
                            if a then drawLine(lineObject,a,b,Settings.SkeletonColor,Settings.SkeletonThickness)else show(lineObject,false)end
                        else show(lineObject,false)end
                    end
                    row.SkeletonOn=true
                end
            end
            if row.CornersOn and not(shown and Settings.Boxes and Settings.CornerBoxes)then
                for _,object in ipairs(row.Corners)do show(object,false)end;row.CornersOn=false
            end
            if row.SkeletonOn and not(shown and Settings.Skeleton)then
                for _,object in ipairs(row.Skeleton)do show(object,false)end;row.SkeletonOn=false
            end
            if not(shown and Settings.Tracers)then show(row.Trace,false)end
            local arrow=false
            if not shown and Settings.Offscreen and not inside then
                local screen=camera:WorldToViewportPoint(rootPosition)
                local direction=Vector2.new(screen.X,screen.Y)-center
                if screen.Z<0 then direction=-direction end
                if direction.Magnitude>.01 then
                    direction=direction.Unit
                    local marginX,marginY=math.max(center.X-30,1),math.max(center.Y-30,1)
                    local scale=1/math.max(math.abs(direction.X)/marginX,math.abs(direction.Y)/marginY)
                    row.Arrow.Position=UDim2.fromOffset(center.X+direction.X*scale,center.Y+direction.Y*scale)
                    row.Arrow.Rotation=math.deg(math.atan2(direction.X,-direction.Y));row.Arrow.TextColor3=color;arrow=true
                end
            end
            show(row.Arrow,arrow)
            if Settings.Chams then
                if row.StyledCharacter~=character then row.Highlight.Adornee=character;row.StyledCharacter=character end
                if row.StyledColor~=color then row.Highlight.FillColor=color;row.Highlight.OutlineColor=color;row.StyledColor=color end
            end
            if row.Highlight.Enabled~=Settings.Chams then row.Highlight.Enabled=Settings.Chams end
        elseif row.Highlight.Enabled then row.Highlight.Enabled=false end
    end
    local fovOn=Settings.ShowFOV and(Settings.SilentAim or Settings.Aimbot)
    show(fov,fovOn)
    if fovOn then
        fov.Position=UDim2.fromOffset(center.X,center.Y)
        if Hub.FOVSize~=Settings.FOV then fov.Size=UDim2.fromOffset(Settings.FOV*2,Settings.FOV*2);Hub.FOVSize=Settings.FOV end
        if Hub.FOVColor~=Settings.TargetColor then fovStroke.Color=Settings.TargetColor;Hub.FOVColor=Settings.TargetColor end
    end
    local target=Settings.HighlightTarget and Hub.Target or nil
    local targetCharacter=target and target.Character or nil
    if targetHighlight.Adornee~=targetCharacter then targetHighlight.Adornee=targetCharacter end
    if targetHighlight.Enabled~=(target~=nil)then targetHighlight.Enabled=target~=nil end
    if Hub.HighlightColor~=Settings.TargetColor then
        targetHighlight.FillColor=Settings.TargetColor;targetHighlight.OutlineColor=Settings.TargetColor;Hub.HighlightColor=Settings.TargetColor
    end
    if Settings.Crosshair then
        drawLine(crossHorizontal,center-Vector2.new(Settings.CrosshairSize,0),center+Vector2.new(Settings.CrosshairSize,0),Settings.CrosshairColor)
        drawLine(crossVertical,center-Vector2.new(0,Settings.CrosshairSize),center+Vector2.new(0,Settings.CrosshairSize),Settings.CrosshairColor)
    else show(crossHorizontal,false);show(crossVertical,false)end
end
Hub.RenderESP=renderESP;Hub.RefreshESP=refreshESP;Hub.ProjectBox=projectBox

local function start(window)
    if Hub.RuntimeStarted then return end
    Hub.RuntimeStarted=true
local modal=create("TextButton",{Name="MenuCursor",Size=UDim2.fromOffset(1,1),BackgroundTransparency=1,
    Text="",AutoButtonColor=false,Active=false,Selectable=false,Modal=false,Visible=false},overlay)
local cursor={Open=false}
Hub.CursorState=cursor
local function syncCursor()
    local open=Hub.Running and not window.unloaded and window.visible==true and window._gui.Enabled
    if open then
        if not cursor.Open then
            cursor.Behavior=UIS.MouseBehavior
            cursor.Icon=UIS.MouseIconEnabled
            cursor.Open=true
            if modal then modal.Visible=true;modal.Modal=true end
        end
        if UIS.MouseBehavior~=Enum.MouseBehavior.Default then UIS.MouseBehavior=Enum.MouseBehavior.Default end
        if not UIS.MouseIconEnabled then UIS.MouseIconEnabled=true end
    elseif cursor.Open then
        cursor.Open=false
        if modal then modal.Modal=false;modal.Visible=false end
        UIS.MouseBehavior=cursor.Behavior
        UIS.MouseIconEnabled=cursor.Icon
    end
end
Hub.UpdateCursor=syncCursor
local show,hide=window.Show,window.Hide
local showWrapper=function(self,...)
    local result=table.pack(show(self,...));syncCursor();return table.unpack(result,1,result.n)
end
local hideWrapper=function(self,...)
    local result=table.pack(hide(self,...));syncCursor();return table.unpack(result,1,result.n)
end
window.Show,window.Hide=showWrapper,hideWrapper
local cursorStep="NoicOutsideMenuCursor"
RunService:BindToRenderStep(cursorStep,Enum.RenderPriority.Last.Value+1,syncCursor)
function Hub:RestoreCursor()
    RunService:UnbindFromRenderStep(cursorStep)
    local running=self.Running
    self.Running=false;syncCursor();self.Running=running
    if window.Show==showWrapper then window.Show=show end
    if window.Hide==hideWrapper then window.Hide=hide end
end
syncCursor()

connect(Players.PlayerRemoving,removeESP)
connect(LP.CharacterAdded,function()Hub.Target=nil;State=nil end)
RunService:BindToRenderStep("NoicOutsideAim",Enum.RenderPriority.Camera.Value-1,function(dt)
    local ok,err=pcall(aimStep,dt);if not ok then report("Camera",err)end
end)
RunService:BindToRenderStep("NoicOutsideVisuals",Enum.RenderPriority.Last.Value+2,function()
    if not alive()then return end
    local started=os.clock()
    local ok,err=pcall(renderESP);if not ok then report("ESP",err)end
    Hub.ESPFrameMs=(Hub.ESPFrameMs or 0)*.9+(os.clock()-started)*1000*.1
    Hub.ESPFrames=(Hub.ESPFrames or 0)+1
end)
local targetClock,visualClock,bindingClock,statusClock=0,0,2,0
local nextFire,nextReload=0,0
connect(RunService.Heartbeat,function(dt)
    if not alive()then return end
    if window.unloaded then Hub:Unload()return end
    Hub.MenuOpen=window.visible==true
    targetClock+=dt;visualClock+=dt;bindingClock+=dt;statusClock+=dt
    if bindingClock>=2 then
        bindingClock=0;local ok,err=pcall(scanBinding);if not ok then report("Binding",err)end
    end
    if targetClock>=1/30 then
        targetClock=0
        if Settings.SilentAim or Settings.Aimbot or Settings.AutoFire then
            local ok,target=pcall(pickTarget,nil,nil,nil,Settings.VisibleCheck)
            Hub.Target=ok and target or nil;if not ok then report("Targeting",target)end
        else Hub.Target=nil end
    end
    if visualClock>=1/math.clamp(Settings.ESPHz,10,60)then
        visualClock=0;local ok,err=pcall(refreshESP);if not ok then report("ESP data",err)end
    end
    if statusClock>=.3 then
        statusClock=0;local ok,err=pcall(applyWeapon);if not ok then report("Gun mods",err)end
        if window.visible then
        local weapon=config()
        local ammo=State and State.predicted and State.predicted[State.slot]
        local native=weapon and not weapon.Projectile and weapon.Gta and CoreWeapons.Data.Targeting.EnableBulletBending
        pcall(Hub.StatusLabel.Set,Hub.StatusLabel,"Status: "..Hub.Status)
        pcall(Hub.AimLabel.Set,Hub.AimLabel,"Target: "..(Hub.Target and Hub.Target.Player.DisplayName or "none")..(Settings.Aimbot and " | "..(Hub.AimbotStatus or "Off")or "")..(Settings.SilentAim and (native and ""or " | Aimbot for projectiles")or ""))
        pcall(Hub.WeaponLabel.Set,Hub.WeaponLabel,"Weapon: "..tostring(State and State.slot or "waiting"))
        pcall(Hub.AmmoLabel.Set,Hub.AmmoLabel,ammo and ("Ammo: "..tostring(ammo.mag).." / "..tostring(ammo.reserve))or "Ammo: waiting")
        pcall(Hub.ShotLabel.Set,Hub.ShotLabel,"Aim selections: "..Hub.Stats.Adjusted)
        end
    end
    local now=os.clock()
    if (Settings.AutoFire or Settings.AutoReload)and State and Callbacks and not Hub.MenuOpen and not State.dead and State.character==LP.Character and State.character:GetAttribute("Zone")~="Safe"then
        local ammo=State.predicted and State.predicted[State.slot]
        if Settings.AutoReload and ammo and tonumber(ammo.mag)and ammo.mag<=Settings.ReloadAt and (tonumber(ammo.reserve)or 0)>0 and now>=nextReload then
            nextReload=now+1;local ok,err=pcall(Callbacks.reload);if not ok then report("Auto reload",err)end
        end
        if Settings.AutoFire and Hub.Target and eligible(Hub.Target.Player)and Hub.Target.Distance<=math.min(Settings.Range,weaponRange()or Settings.Range)and now>=nextFire and (Settings.SilentAim or Settings.Aimbot and Hub.Target.Radius<8)then
            if visible(workspace.CurrentCamera.CFrame.Position,Hub.Target.Part.Position,Hub.Target.Character)then
                nextFire=now+.08
                -- Native fire/reload callbacks own ReplicatedStorage.Net.Fire and Reload.
                local ok,err=pcall(Callbacks.fire);if not ok then report("Auto fire",err)end
            end
        end
    end
end)
function Hub:Diagnostics()
    return {running=alive(),version=self.Version,status=self.Status,error=self.LastError,menuOpen=self.MenuOpen,
        settings=table.clone(Settings),stats=table.clone(self.Stats),weapon=State and State.slot,target=self.Target and self.Target.Player.Name,
        espFrameMs=self.ESPFrameMs,espFrames=self.ESPFrames,aimbotStatus=self.AimbotStatus,aimbotFrames=self.AimbotFrames,shotRange=weaponRange(),runtime=self.RuntimeMode}
end
end
return {Alive=alive,Create=create,Connect=connect,Report=report,RestoreMods=restoreMods,
    PlayerGui=pg,Overlay=overlay,ApplyWeapon=applyWeapon,Bind=scanBinding,Refresh=refreshESP,Start=start}
end

end, nil

    assert(NoicOutsideRuntime, NoicOutsideRuntime2)

    local v74 = NoicOutsideRuntime()(Players, ReplicatedStorage, RunService, UserInputService, LocalPlayer, v62, "__NoicOutside", t9, t10)

    t9.Runtime = v74
    t9.RuntimeMode = "Compiled frame routines"

    local Alive2, Create2, Connect2, Report2 = v74.Alive, v74.Create, v74.Connect, v74.Report
    local RestoreMods2 = v74.RestoreMods

    Alive = Alive2
    Create = Create2
    Connect = Connect2
    Report = Report2
    RestoreMods = RestoreMods2

    local PlayerGui, _, ApplyWeapon = v74.PlayerGui, v74.Overlay, v74.ApplyWeapon
        print("[Society] core: loading UI")
    local ok, result = pcall(function() -- (??) | line: 966
        local okInjected, injected = pcall(function()
            local env = _G
            local okEnv, genv = pcall(function()
                return type(getgenv) == "function" and getgenv() or nil
            end)
            if okEnv and type(genv) == "table" then
                env = genv
            end
            return rawget(env, "__SocietyOnyxSource")
        end)
        if okInjected and type(injected) == "string" and #injected > 1000 then
            return injected
        end
        return game:HttpGet("https://raw.githubusercontent.com/onyxuilibrary/onyx-ui/905701f15df28efbab9119c282894f29acfd0a01/source.lua")
    end)
    local v77 = if ok and type(result) == "string" then loadstring(result) else nil

    if not v77 and type(readfile) == "function" then
        local ok, result2 = pcall(readfile, "NoicOutside_onyx_905701f1.lua")

        if ok then
            result = result2
            v77 = loadstring(result2)
        end
    end

    assert(v77, "Couldn't load Onyx UI")

    if ok and type(writefile) == "function" then
        pcall(writefile, "NoicOutside_onyx_905701f1.lua", result)
    end

    if not Alive() then
        return
    end

    local function applyGlass(window)
        local gui = window._gui
        if not gui then
            return
        end

        window:SetAccent(Color3.fromRGB(168, 85, 247))

        for inst, entry in pairs(window._themed) do
            local token = entry.BackgroundColor3
            if type(token) == "string" and inst.BackgroundTransparency < 0.9 then
                if token == "Background" then
                    inst.BackgroundTransparency = 0.22
                elseif token == "Header" then
                    inst.BackgroundTransparency = 0.26
                elseif token == "Panel" then
                    inst.BackgroundTransparency = 0.28
                elseif token == "Element" then
                    inst.BackgroundTransparency = 0.16
                elseif token == "ElementHover" then
                    inst.BackgroundTransparency = 0.1
                end
            end
        end

        local main = window._main
        if main then
            local stroke = Instance.new("UIStroke")
            stroke.Color = Color3.fromRGB(255, 255, 255)
            stroke.Transparency = 0.82
            stroke.Thickness = 1
            stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            stroke.Parent = main
        end

        local body = window._body
        if body then
            local sheen = Instance.new("Frame")
            sheen.Name = "GlassSheen"
            sheen.Size = UDim2.fromScale(1, 1)
            sheen.BackgroundColor3 = Color3.fromRGB(120, 80, 255)
            sheen.BackgroundTransparency = 0.93
            sheen.BorderSizePixel = 0
            sheen.ZIndex = 0
            sheen.Parent = body
        end

        local backdrop = Instance.new("Frame")
        backdrop.Name = "GlassBackdrop"
        backdrop.Size = UDim2.fromScale(1, 1)
        backdrop.BackgroundColor3 = Color3.fromRGB(8, 6, 15)
        backdrop.BackgroundTransparency = 0.45
        backdrop.BorderSizePixel = 0
        backdrop.ZIndex = 0
        backdrop.Active = false
        backdrop.Parent = gui

        local Lighting = game:GetService("Lighting")
        local blur = Lighting:FindFirstChild("SocietyGlassBlur")
        if not blur then
            blur = Instance.new("BlurEffect")
            blur.Name = "SocietyGlassBlur"
            blur.Size = 12
            blur.Parent = Lighting
        end

        task.spawn(function()
            while gui.Parent do
                local on = window.visible == true and window.minimised ~= true
                blur.Enabled = on
                backdrop.Visible = on
                task.wait(0.1)
            end
            blur.Enabled = false
        end)
    end

    local v80 = v77():CreateWindow({
        name = "Society",
        subtitle = "Outside",
        theme = {
            Accent = Color3.fromRGB(168, 85, 247),
            Rainbow = false,
            Font = Enum.Font.GothamMedium,
            Background = Color3.fromRGB(11, 9, 20),
            Header = Color3.fromRGB(15, 12, 26),
            Panel = Color3.fromRGB(19, 15, 32),
            Element = Color3.fromRGB(28, 22, 44),
            ElementHover = Color3.fromRGB(40, 31, 62),
            Border = Color3.fromRGB(48, 38, 72),
            BorderLight = Color3.fromRGB(70, 55, 104),
            Text = Color3.fromRGB(238, 234, 250),
            TextDim = Color3.fromRGB(160, 152, 182),
            Placeholder = Color3.fromRGB(112, 104, 134),
        },
        sidebarLayout = true,
        discord = "https://discord.gg/UBeRG8Qp2f",
        size = Vector2.new(800, 570),
        toggleKey = Enum.KeyCode.RightShift,
        configuration = {
            fileName = "NoicOutside",
            autoSave = true,
            autoLoad = false
        }
    })

        print("[Society] core: window created")

    t9.Window = v80

    if not Alive() then
        pcall(v80.Unload, v80)

        return
    end

    v80._gui.Parent = PlayerGui
    v80._gui.ResetOnSpawn = false
    v80._gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    applyGlass(v80)

    local function v81(p12, p13, p14) -- line: 981
        if p12.Discord then
            return p12.Discord
        end

        local HttpService = game:GetService("HttpService")

        local function v82(p15) -- line: 988
            if type(p15) ~= "table" or p15.version ~= 1 or p15.invite ~= "UBeRG8Qp2f" then
                return false
            end

            return type(p15.hideDiscordPopup) == "boolean"
        end

        local function v83(p16, p17, p18) -- line: 992
            -- upvalues: HttpService (copy), v82 (copy)
            local __NoicOutsideDiscordPreference = p17.__NoicOutsideDiscordPreference
            local v84 = __NoicOutsideDiscordPreference

            if not v82(__NoicOutsideDiscordPreference) then
                local t11 = {
                    version = 1,
                    invite = "UBeRG8Qp2f",
                    hideDiscordPopup = false
                }

                v84 = t11

                local read = p16.read
                local v85 = t11

                if type(read) == "function" then
                    local ok, result = pcall(p16.read, p18)

                    if ok and type(result) == "string" then
                        local v88

                        v88, v85 = pcall(HttpService.JSONDecode, HttpService, result)

                        if v88 and v82(v85) then
                            v84 = v85
                        else
                            v85 = t11
                        end
                    end
                end

                p17.__NoicOutsideDiscordPreference = v85
            end

            local t12 = {
                Path = p18
            }

            function t12.Get(_) -- line: 1006
                -- upvalues: v84 (ref)
                return v84.hideDiscordPopup
            end

            function t12.Set(_, p21) -- line: 1007
                -- upvalues: p16 (copy), p17 (copy), p18 (copy), v84 (ref), HttpService (copy)
                v84.hideDiscordPopup = p21 == true
                p17.__NoicOutsideDiscordPreference = v84

                if type(p16.write) ~= "function" then
                    return false, "File saving unavailable"
                end

                local ok, result = pcall(function() -- (??) | line: 1011
                    -- upvalues: p16 (copy), p18 (copy), v84 (ref), HttpService (copy)
                    p16.write(p18, HttpService:JSONEncode(v84))
                end)

                return ok, not ok and tostring(result) or nil
            end

            return t12
        end

        local t14 = {
            Invite = "https://discord.gg/UBeRG8Qp2f",
            Code = "UBeRG8Qp2f",
            NewPreferences = v83,
            Prefs = v83({
                read = type(readfile) == "function" and readfile or nil,
                write = type(writefile) == "function" and writefile or nil
            }, p14, "NoicHub_Outside_preferences.json")
        }

        p12.Discord = t14

        local function v92(p22) -- line: 1024
            -- upvalues: p12 (copy), p13 (copy)
            if p12.Running and not p13.unloaded then
                pcall(p13.Notify, p13, {
                    title = "Discord",
                    duration = 4,
                    content = p22
                })
            end
        end

        local function v93() -- line: 1029
            if type(request) == "function" then
                return request
            end

            if type(http_request) == "function" then
                return http_request
            end

            local v94 = type(syn) == "table"
            local v95 = if v94 then type(syn.request) == "function" else nil

            if v94 and v95 then
                return syn.request
            end

            local v96 = type(http) == "table"
            local v97 = if v96 then type(http.request) == "function" else nil

            if v96 and v97 then
                return http.request
            end

            local v98 = type(fluxus) == "table"
            local v99 = if v98 then type(fluxus.request) == "function" else nil

            if v98 and v99 then
                return fluxus.request
            end
        end

        function t14.BuildRPC(_, p24) -- line: 1036
            -- upvalues: HttpService (copy)
            assert(type(p24) == "number" and p24 >= 6463 and p24 <= 6472, "Invalid Discord RPC port")

            return {
                Method = "POST",
                Timeout = 1,
                Url = "http://127.0.0.1:" .. p24 .. "/rpc?v=1",
                Headers = {
                    ["Content-Type"] = "application/json",
                    Origin = "https://discord.com"
                },
                Body = HttpService:JSONEncode({
                    cmd = "INVITE_BROWSER",
                    nonce = HttpService:GenerateGUID(false),
                    args = {
                        code = "UBeRG8Qp2f"
                    }
                })
            }
        end

        function t14.TryRPC(p25, p26) -- line: 1045
            -- upvalues: p12 (copy), HttpService (copy)
            if type(p26) ~= "function" then
                return false, "RPC unavailable"
            end

            for i = 6463, 6472 do
                if not p12.Running then
                    return false, "Hub unloaded"
                end

                local ok, result = pcall(p26, p25:BuildRPC(i))

                if ok and type(result) == "table" then
                    local v101 = tonumber(result.StatusCode or result.Status or result.status_code)

                    if v101 and v101 >= 200 and v101 < 300 then
                        local v102 = result.Body or result.body
                        local v103, v104

                        if type(v102) ~= "string" or v102 == "" then
                            v104 = false
                        else
                            local v105

                            v103, v105 = pcall(HttpService.JSONDecode, HttpService, v102)

                            if v103 then
                                v103 = type(v105) == "table" and (v105.evt == "ERROR" or v105.error ~= nil)
                            end

                            v104 = v103
                        end

                        if not v104 then
                            return true, i
                        end
                    end
                end
            end

            return false, "Discord unavailable"
        end

        function t14.Open(p27, p28, p29) -- line: 1065
            -- upvalues: v92 (copy), v93 (copy)
            if p27.Opening then
                return false
            end

            p27.Opening = true

            local v106 = false

            if p29 ~= false and type(setclipboard) == "function" then
                v106 = pcall(setclipboard, "https://discord.gg/UBeRG8Qp2f")
            end

            task.spawn(function() -- (??) | line: 1070
                -- upvalues: p27 (copy), p28 (copy), v106 (ref), v92 (copy), v93 (copy)
                local v107, v108 = p27:TryRPC(v93())

                p27.Opening = false
                p27.LastOpen = {
                    opened = v107,
                    result = v108,
                    copied = v106
                }

                if p28 then
                    return
                end

                if v107 then
                    v92("Invite opened in Discord.")
                elseif v106 then
                    v92("Discord unavailable. Invite copied.")
                else
                    v92("https://discord.gg/UBeRG8Qp2f")
                end
            end)

            return true
        end

        function t14.HideOnStartup(p30) -- line: 1082
            -- upvalues: v92 (copy)
            local v109, v110 = p30.Prefs:Set(true)

            p30.LastSave = {
                persistent = v109,
                error = v110
            }

            if v109 then
                v92("Popup preference saved.")
            else
                v92("Popup hidden for this session.")
            end

            return v109
        end

        function p12.ShowDiscordPopup(p31, p32) -- line: 1089
            -- upvalues: p13 (copy), t14 (copy)
            if not p31.Running or p13.unloaded or not p32 and t14.Prefs:Get() then
                return nil
            end

            if p31.DiscordPopup then
                return p31.DiscordPopup
            end

            p13:Show()

            local v111 = p13:Popup({
                title = "Join the Noic Hub Discord",
                content = "https://discord.gg/UBeRG8Qp2f",
                dismissable = false,
                options = {
                    {
                        text = "Join Discord",
                        style = "primary",
                        callback = function() -- (??) | line: 1098
                            -- upvalues: t14 (copy)
                            t14:Open()
                        end
                    },
                    {
                        text = "Continue"
                    },
                    {
                        text = "Don't show again",
                        callback = function() -- (??) | line: 1100
                            -- upvalues: t14 (copy)
                            t14:HideOnStartup()
                        end
                    }
                }
            })

            p31.DiscordPopup = v111

            local Close = v111.Close

            function v111.Close(p33) -- line: 1105
                -- upvalues: p31 (copy), Close (copy)
                if p31.DiscordPopup == p33 then
                    p31.DiscordPopup = nil
                end

                Close(p33)
            end

            return v111
        end

        local OpenDiscord = p13.OpenDiscord

        function p13.OpenDiscord(p34, p35, p36) -- line: 1113
            -- upvalues: t14 (copy), OpenDiscord (copy)
            if p35 and p35 ~= "https://discord.gg/UBeRG8Qp2f" and p35 ~= "UBeRG8Qp2f" then
                return OpenDiscord(p34, p35, p36)
            end

            return t14:Open(p36)
        end

        return t14
    end

    v81(t9, v80, v62)

    local function v112(p37, p38, p39) -- line: 1122
        -- upvalues: ApplyWeapon (copy), t10 (copy), Report (ref)
        p37:CreateToggle({
            name = p38,
            flag = p39,
            value = t10[p39],
            callback = function(p40) -- (??) | line: 1123
                -- upvalues: p39 (copy), ApplyWeapon (copy), t10 (copy), Report (ref)
                t10[p39] = p40 == true

                if p39 == "NoSpread" or p39 == "NoRecoil" then
                    local ok, result = pcall(ApplyWeapon)

                    if not ok then
                        Report("Weapon settings", result)
                    end
                end
            end
        })
    end

    local function v115(p41, p42, p43, p44, p45, p46, p47) -- line: 1130
        -- upvalues: t10 (copy)
        p41:CreateSlider({
            name = p42,
            flag = p43,
            value = t10[p43],
            range = { p44, p45 },
            increment = p46,
            suffix = p47 or "",
            callback = function(p48) -- (??) | line: 1131
                -- upvalues: p43 (copy), t10 (copy)
                t10[p43] = p48
            end
        })
    end

    local v116 = v80:CreateTab({
        name = "Aim"
    })
    local v117 = v116:CreateSection({
        name = "Silent Aim",
        side = "left"
    })

    v112(v117, "Silent Aim", "SilentAim")
    v112(v117, "Visible check", "VisibleCheck")
    v112(v117, "Team / clan check", "TeamCheck")
    v112(v117, "Ignore protected players", "IgnoreProtected")
    v112(v117, "FOV circle", "ShowFOV")
    v112(v117, "Highlight target", "HighlightTarget")
    v112(v117, "Keep target", "KeepTarget")
    v112(v117, "Visible body fallback", "BodyFallback")
    v117:CreateDropdown({
        name = "Target part",
        flag = "AimPart",
        value = t10.AimPart,
        options = { "Head", "UpperTorso", "LowerTorso" },
        callback = function(p49) -- (??) | line: 1143
            -- upvalues: t10 (copy)
            t10.AimPart = p49
        end
    })
    v115(v117, "FOV radius", "FOV", 20, 500, 5, " px")
    v115(v117, "Max distance", "Range", 50, 3000, 50, " studs")

    local v118 = v116:CreateSection({
        name = "Aimbot",
        side = "right"
    })

    v112(v118, "Aimbot", "Aimbot")
    v118:CreateDropdown({
        name = "Activation",
        flag = "Activation",
        value = t10.Activation,
        options = { "While aiming", "Always" },
        callback = function(p50) -- (??) | line: 1148
            -- upvalues: t10 (copy)
            t10.Activation = p50
        end
    })
    v115(v118, "Smoothness", "Smooth", 0.03, 0.8, 0.01, " s")
    v115(v118, "Turn speed", "TurnSpeed", 30, 720, 10, " deg/s")
    t9.AimLabel = v118:CreateLabel("Target: none")

    local v119 = v80:CreateTab({
        name = "Weapon"
    })
    local v120 = v119:CreateSection({
        name = "Gun Mods",
        side = "left"
    })

    v112(v120, "No recoil", "NoRecoil")
    v112(v120, "No spread", "NoSpread")
    v112(v120, "No scope shake", "NoScopeShake")
    t9.WeaponLabel = v120:CreateLabel("Weapon: waiting")

    local v121 = v119:CreateSection({
        name = "Automation",
        side = "right"
    })

    v112(v121, "Auto fire", "AutoFire")
    v112(v121, "Auto reload", "AutoReload")
    v115(v121, "Reload at", "ReloadAt", 0, 30, 1, " rounds")
    t9.AmmoLabel = v121:CreateLabel("Ammo: waiting")

    local v122 = v80:CreateTab({
        name = "ESP"
    })
    local v123 = v122:CreateSection({
        name = "Players",
        side = "left"
    })

    for _, v124 in ipairs({
            { "ESP", "ESP" },
            { "Enemies only", "EnemyOnly" },
            { "Boxes", "Boxes" },
            { "Corner boxes", "CornerBoxes" },
            { "Skeleton", "Skeleton" },
            { "Names", "Names" },
            { "Distance", "Distance" },
            { "Health bars", "Health" },
            { "Highlights", "Chams" },
            { "Tracers", "Tracers" },
            { "Off-screen arrows", "Offscreen" }
        }) do
        v112(v123, v124[1], v124[2])
    end

    local v125 = v122:CreateSection({
        name = "Appearance",
        side = "right"
    })

    for _, v126 in ipairs({
            { "Skeleton color", "SkeletonColor" },
            { "Box color", "BoxColor" },
            { "Name color", "NameColor" },
            { "Enemy color", "EnemyColor" },
            { "Team color", "TeamColor" },
            { "Target color", "TargetColor" },
            { "Crosshair color", "CrosshairColor" }
        }) do
        local v127 = v126[2]

        v125:CreateColorPicker({
            name = v126[1],
            flag = v127,
            color = t10[v127],
            callback = function(p51) -- (??) | line: 1170
                -- upvalues: v127 (copy), t10 (copy)
                t10[v127] = p51
            end
        })
    end

    v115(v125, "ESP distance", "ESPDistance", 100, 4000, 100, " studs")
    v115(v125, "Skeleton thickness", "SkeletonThickness", 1, 4, 1, " px")
    v115(v125, "Player data updates", "ESPHz", 10, 60, 5, " Hz")
    v125:CreateLabel("ESP follows every frame")
    v112(v125, "Crosshair", "Crosshair")
    v115(v125, "Crosshair size", "CrosshairSize", 2, 18, 1, " px")

    local v128 = v80:CreateTab({
        name = "Hub"
    })
    local v129 = v128:CreateSection({
        name = "Society",
        side = "left"
    })

    t9.StatusLabel = v129:CreateLabel("Status: loading")
    t9.ShotLabel = v129:CreateLabel("Aim selections: 0")
    v129:CreateLabel("Menu: Right Shift")

    local _identifyexecutor = identifyexecutor
    local v130

    if type(_identifyexecutor) == "function" then
        local ok, result = pcall(identifyexecutor)

        v130 = if ok then tostring(result) else "Unknown"
    else
        v130 = "Unknown"
    end

    v129:CreateLabel("Executor: " .. v130)
    v129:CreateDiscord({
        invite = "https://discord.gg/UBeRG8Qp2f"
    })
    v129:CreateButton({
        name = "Show Discord popup",
        callback = function() -- (??) | line: 1187
            -- upvalues: t9 (copy)
            t9:ShowDiscordPopup(true)
        end
    })
    v129:CreateButton({
        name = "Stop assists",
        callback = function() -- (??) | line: 1188
            -- upvalues: t9 (copy)
            t9:Stop()
        end
    })
    v129:CreateButton({
        name = "Unload",
        callback = function() -- (??) | line: 1189
            -- upvalues: t9 (copy)
            t9:Unload()
        end
    })

    local v133 = v128:CreateSection({
        name = "Configs",
        side = "right"
    })

    v133:CreateButton({
        name = "Save config",
        callback = function() -- (??) | line: 1191
            -- upvalues: v80 (copy)
            v80:Save("default")
        end
    })
    v133:CreateButton({
        name = "Load config",
        callback = function() -- (??) | line: 1192
            -- upvalues: v80 (copy)
            v80:Load("default")
        end
    })

    local Unload = v80.Unload

    function v80.Unload(p52) -- line: 1194
        -- upvalues: Unload (copy), t9 (copy)
        if t9.Running then
            t9:Unload()
        else
            Unload(p52)
        end
    end

    v80.Destroy = v80.Unload
    v74.Start(v80)
    v74.Bind()
    v74.Refresh()
    t9.Ready = true
    v80:Navigate("Aim")
    -- external tracking disabled in Society edition
    -- auto Discord popup disabled in Society edition
    print("[Society] Outside ready. Right Shift: menu.")
end, debug.traceback)

if not v72 then
    warn("[Society] " .. tostring(v73))
    t9.LastError = tostring(v73)
    t9:Unload()
end

]====]
local ONYX_SOURCE = [====[
--[[
	Onyx UI
	cheat-menu style ui library for roblox

	local Onyx = loadstring(game:HttpGet("https://raw.githubusercontent.com/onyxuilibrary/onyx-ui/main/source.lua"))()
]]

local Onyx = {
	Version = "1.7.0",
	Windows = {},
}

--------------------------------------------------------------------------------
-- Services
--------------------------------------------------------------------------------

local cloneref = cloneref or function(object)
	return object
end

local function Service(name)
	return cloneref(game:GetService(name))
end

local Players = Service("Players")
local UserInputService = Service("UserInputService")
local TweenService = Service("TweenService")
local RunService = Service("RunService")
local HttpService = Service("HttpService")
local GuiService = Service("GuiService")
local CoreGui = Service("CoreGui")

local LocalPlayer = Players.LocalPlayer

--------------------------------------------------------------------------------
-- Utilities
--------------------------------------------------------------------------------

local AUTO_X = Enum.AutomaticSize.X
local AUTO_Y = Enum.AutomaticSize.Y
local AUTO_XY = Enum.AutomaticSize.XY

local function LowerKeys(props)
	local out = {}
	if type(props) == "table" then
		for key, value in pairs(props) do
			if type(key) == "string" then
				out[string.lower(key)] = value
			else
				out[key] = value
			end
		end
	end
	return out
end

-- first non-nil value out of a list of option names (keys are lowercased)
local function Pick(p, default, ...)
	for i = 1, select("#", ...) do
		local value = p[select(i, ...)]
		if value ~= nil then
			return value
		end
	end
	return default
end

local ApplyImage -- defined in the Images section

local function Create(className, props, children)
	local instance = Instance.new(className)
	local parent, image
	for key, value in pairs(props or {}) do
		if key == "Parent" then
			parent = value
		elseif key == "Image" and type(value) == "string" and value ~= "" and not string.match(value, "^rbx") then
			-- web link or file: downloaded and filled in once it's ready
			image = value
		else
			instance[key] = value
		end
	end
	if image then
		ApplyImage(instance, image)
	end
	for _, child in ipairs(children or {}) do
		child.Parent = instance
	end
	if parent then
		instance.Parent = parent
	end
	return instance
end

local function Padding(parent, top, right, bottom, left)
	return Create("UIPadding", {
		PaddingTop = UDim.new(0, top),
		PaddingRight = UDim.new(0, right or top),
		PaddingBottom = UDim.new(0, bottom or top),
		PaddingLeft = UDim.new(0, left or right or top),
		Parent = parent,
	})
end

local function List(parent, padding, direction, props)
	local layout = Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, padding or 0),
		FillDirection = direction or Enum.FillDirection.Vertical,
		Parent = parent,
	})
	for key, value in pairs(props or {}) do
		pcall(function()
			layout[key] = value
		end)
	end
	return layout
end

local function Tween(instance, goals, duration, style, direction)
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(duration or 0.15, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out),
		goals
	)
	tween:Play()
	return tween
end

local function Call(callback, ...)
	if type(callback) ~= "function" then
		return
	end
	local ok, err = pcall(callback, ...)
	if not ok then
		warn("[Onyx] callback error: " .. tostring(err))
	end
end

local function Decimals(step)
	local text = tostring(step)
	local dot = string.find(text, ".", 1, true)
	if not dot or string.find(text, "e", 1, true) then
		return 0
	end
	local decimals = #text - dot
	if string.sub(text, dot + 1) == "0" then
		return 0
	end
	return decimals
end

local function FormatNumber(value)
	if value == math.floor(value) and math.abs(value) < 1e15 then
		if value == 0 then
			return "0"
		end
		return string.format("%.0f", value)
	end
	local text = string.format("%.3f", value)
	text = (string.gsub(text, "0+$", ""))
	text = (string.gsub(text, "%.$", ""))
	return text
end

local function Snap(value, min, max, step)
	if step and step > 0 then
		value = min + math.floor((value - min) / step + 0.5) * step
	end
	value = math.clamp(value, min, max)
	return tonumber(string.format("%." .. Decimals(step or 1) .. "f", value))
end

local function CopyList(list)
	local out = {}
	for i, value in ipairs(list or {}) do
		out[i] = value
	end
	return out
end

local function IndexOf(list, value)
	for i, item in ipairs(list) do
		if item == value then
			return i
		end
	end
	return nil
end

local function ToColor3(value, fallback)
	local kind = typeof(value)
	if kind == "Color3" then
		return value
	elseif kind == "ColorSequence" then
		return value.Keypoints[1].Value
	elseif kind == "string" then
		local ok, color = pcall(Color3.fromHex, value)
		if ok and color then
			return color
		end
	elseif kind == "table" and value[1] then
		return Color3.fromRGB(value[1], value[2] or 0, value[3] or 0)
	end
	return fallback
end

local function ContrastText(color)
	local luminance = 0.299 * color.R + 0.587 * color.G + 0.114 * color.B
	if luminance > 0.6 then
		return Color3.fromRGB(14, 14, 14)
	end
	return Color3.fromRGB(255, 255, 255)
end

local function IconImage(icon)
	if icon == nil or icon == 0 or icon == "" then
		return nil
	end
	if type(icon) == "number" then
		return "rbxassetid://" .. string.format("%.0f", icon)
	end
	if type(icon) == "string" then
		if string.match(icon, "^%d+$") then
			return "rbxassetid://" .. icon
		end
		if string.match(icon, "^rbx") or string.match(icon, "^https?://") then
			return icon
		end
		-- a file in the executor's workspace, like "MyHub/skins/ak.png"
		if string.match(string.lower(icon), "%.png$") or string.match(string.lower(icon), "%.jpe?g$") then
			return icon
		end
	end
	return nil
end

-- Pointer position in the same space as AbsolutePosition (below the top bar).
-- GetMouseLocation counts the top bar, touch positions already don't.
local function PointerPosition(input)
	if input and input.UserInputType == Enum.UserInputType.Touch then
		return Vector2.new(input.Position.X, input.Position.Y)
	end
	return UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
end

-- AbsolutePosition doesn't include the top bar but our ScreenGui ignores it, so
-- anything positioned from AbsolutePosition has to go through this first
local function LocalPosition(guiObject, root)
	return guiObject.AbsolutePosition - root.AbsolutePosition
end

local function IsTouchDevice()
	return UserInputService.TouchEnabled and not UserInputService.MouseEnabled
end

local function IsPointerDown(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function Inside(guiObject, point)
	if not guiObject or not guiObject.Parent then
		return false
	end
	local position, size = guiObject.AbsolutePosition, guiObject.AbsoluteSize
	return point.X >= position.X and point.X <= position.X + size.X and point.Y >= position.Y and point.Y <= position.Y + size.Y
end

local function SetClipboard(text)
	local setter = setclipboard or toclipboard or (Clipboard and Clipboard.set)
	if type(setter) ~= "function" then
		return false
	end
	return (pcall(setter, text))
end

local function SafeName(name)
	return (string.gsub(tostring(name), "[\\/:*?\"<>|]", "_"))
end

local function ExecutorName()
	if type(identifyexecutor) == "function" then
		local ok, name = pcall(identifyexecutor)
		if ok and name then
			return tostring(name)
		end
	end
	return "Unknown"
end

-- round trip ping in ms, or nil if the game won't tell us
local function GetPing()
	local ok, value = pcall(function()
		return Service("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	if ok and type(value) == "number" then
		return value
	end
	ok, value = pcall(function()
		return LocalPlayer:GetNetworkPing() * 2000
	end)
	if ok and type(value) == "number" then
		return value
	end
	return nil
end

local function ClockText()
	local t = os.date("*t")
	return string.format("%02d:%02d:%02d", t.hour, t.min, t.sec)
end

-- accepts "https://discord.gg/abc", "discord.com/invite/abc" or just "abc"
local function DiscordCode(invite)
	invite = tostring(invite or "")
	return string.match(invite, "invite/([%w%-_]+)") or string.match(invite, "%.gg/([%w%-_]+)") or string.match(invite, "^([%w%-_]+)$")
end

local DISCORD_BLURPLE = Color3.fromRGB(88, 101, 242)

-- the discord logo drawn with frames, so there's no image asset to break
local function DiscordIcon(size, parent)
	local badge = Create("Frame", {
		Name = "DiscordIcon",
		BackgroundColor3 = DISCORD_BLURPLE,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(size, size),
		Parent = parent,
	})
	Create("UICorner", { CornerRadius = UDim.new(0.25, 0), Parent = badge })
	local face = Create("Frame", {
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.54),
		Size = UDim2.fromScale(0.66, 0.46),
		Parent = badge,
	})
	Create("UICorner", { CornerRadius = UDim.new(0.45, 0), Parent = face })
	for _, x in ipairs({ 0.32, 0.68 }) do
		local eye = Create("Frame", {
			BackgroundColor3 = DISCORD_BLURPLE,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(x, 0.5),
			Size = UDim2.fromScale(0.2, 0.36),
			Parent = face,
		})
		Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = eye })
	end
	return badge
end

--------------------------------------------------------------------------------
-- Key names
--------------------------------------------------------------------------------

local ShortKeyNames = {
	LeftShift = "LSHIFT",
	RightShift = "RSHIFT",
	LeftControl = "LCTRL",
	RightControl = "RCTRL",
	LeftAlt = "LALT",
	RightAlt = "RALT",
	LeftSuper = "LWIN",
	RightSuper = "RWIN",
	Return = "ENTER",
	Backspace = "BACK",
	CapsLock = "CAPS",
	PageUp = "PGUP",
	PageDown = "PGDN",
	Insert = "INS",
	Delete = "DEL",
	MouseButton1 = "MB1",
	MouseButton2 = "MB2",
	MouseButton3 = "MB3",
	One = "1", Two = "2", Three = "3", Four = "4", Five = "5",
	Six = "6", Seven = "7", Eight = "8", Nine = "9", Zero = "0",
}

local MouseAliases = { MB1 = "MouseButton1", MB2 = "MouseButton2", MB3 = "MouseButton3" }

local function ParseKey(value)
	if value == nil or value == "" or value == "None" or value == "NONE" then
		return nil
	end
	if typeof(value) == "EnumItem" then
		if value == Enum.KeyCode.Unknown then
			return nil
		end
		return value
	end
	if type(value) == "string" then
		local enumType, name = string.match(value, "^Enum%.(%w+)%.(%w+)$")
		if not enumType then
			enumType, name = string.match(value, "^(%w+)%.(%w+)$")
		end
		name = name or value
		name = MouseAliases[string.upper(name)] or name
		if enumType ~= "UserInputType" then
			local ok, key = pcall(function()
				return Enum.KeyCode[name]
			end)
			if ok and key then
				return key
			end
			ok, key = pcall(function()
				return Enum.KeyCode[string.upper(string.sub(name, 1, 1)) .. string.sub(name, 2)]
			end)
			if ok and key then
				return key
			end
		end
		local ok, inputType = pcall(function()
			return Enum.UserInputType[name]
		end)
		if ok and inputType then
			return inputType
		end
	end
	return nil
end

local function KeyName(key)
	if key == nil then
		return "NONE"
	end
	return ShortKeyNames[key.Name] or string.upper(key.Name)
end

local function KeyMatches(key, input)
	if key == nil then
		return false
	end
	if key.EnumType == Enum.KeyCode then
		return input.KeyCode == key
	end
	return input.UserInputType == key
end

--------------------------------------------------------------------------------
-- Themes
--------------------------------------------------------------------------------

local function RGB(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local BaseTheme = {
	Accent = RGB(150, 196, 60),
	Background = RGB(14, 14, 14),
	Header = RGB(18, 18, 18),
	Panel = RGB(21, 21, 21),
	Element = RGB(33, 33, 33),
	ElementHover = RGB(44, 44, 44),
	Border = RGB(42, 42, 42),
	BorderLight = RGB(58, 58, 58),
	Outline = RGB(0, 0, 0),
	Text = RGB(225, 225, 225),
	TextDim = RGB(140, 140, 140),
	Placeholder = RGB(86, 86, 86),
	Error = RGB(226, 72, 72),
	Success = RGB(112, 208, 92),
	Shadow = RGB(0, 0, 0),
	Font = Font.fromEnum(Enum.Font.Code),
	Rainbow = true,
	LiveAnimation = true,
}

local Themes = {
	default = {},
	cobalt = { Accent = RGB(76, 132, 255), Rainbow = false },
	ember = { Accent = RGB(255, 124, 50), Rainbow = false },
	amethyst = { Accent = RGB(164, 108, 255), Rainbow = false },
	frost = {
		Accent = RGB(104, 210, 255),
		Rainbow = false,
		Background = RGB(12, 14, 17),
		Header = RGB(15, 18, 22),
		Panel = RGB(18, 21, 26),
		Element = RGB(29, 34, 41),
		ElementHover = RGB(39, 45, 54),
		Border = RGB(37, 43, 51),
		BorderLight = RGB(52, 60, 71),
	},
	rose = { Accent = RGB(255, 94, 144), Rainbow = false },
}

local ThemeNames = { "default", "cobalt", "ember", "amethyst", "frost", "rose" }

-- alternate theme key names people tend to use
local ThemeAliases = {
	accentcolor = "Accent",
	accentstroke = "Accent",
	sliderprogress = "Accent",
	dropdownhighlight = "Accent",
	windowcolor = "Background",
	contentcolor = "Text",
	titlingcolor = "Text",
	elementtexthovercolor = "Text",
	actioncolor = "TextDim",
	tabcolor = "TextDim",
	elementstroke = "Border",
	surfacestroke = "Border",
	sliderstroke = "Border",
	elementstrokehover = "BorderLight",
	elementgradient = "Element",
	sliderbackground = "Element",
	toggletrack = "Element",
	fieldbackground = "Element",
	neutralbutton = "Element",
	sliderbackgroundhover = "ElementHover",
	neutralbuttonhover = "ElementHover",
	statbackground = "Panel",
	placeholdercolor = "Placeholder",
	errorcolor = "Error",
	shadowcolor = "Shadow",
	font = "Font",
	titlefont = "Font",
	liveanimation = "LiveAnimation",
}

local function ResolveThemeKey(key)
	if BaseTheme[key] ~= nil then
		return key
	end
	return ThemeAliases[string.lower(key)]
end

local function BuildTheme(spec, current)
	local theme = {}
	if type(spec) == "table" then
		for key, value in pairs(current or BaseTheme) do
			theme[key] = value
		end
		theme.Name = (current and current.Name) or "custom"
		local accentChanged, rainbowSet = false, false
		for key, value in pairs(spec) do
			local token = type(key) == "string" and ResolveThemeKey(key)
			if token then
				local expected = typeof(BaseTheme[token])
				if expected == "Color3" then
					value = ToColor3(value, theme[token])
				elseif token == "Font" and typeof(value) == "EnumItem" then
					value = Font.fromEnum(value)
				end
				if typeof(value) == expected then
					theme[token] = value
					accentChanged = accentChanged or token == "Accent"
					rainbowSet = rainbowSet or token == "Rainbow"
				end
			end
		end
		if accentChanged and not rainbowSet then
			theme.Rainbow = false
		end
		return theme
	end

	local name = type(spec) == "string" and string.lower(spec) or "default"
	local preset = Themes[name]
	if not preset then
		warn("[Onyx] unknown theme '" .. tostring(spec) .. "', using default")
		name, preset = "default", Themes.default
	end
	for key, value in pairs(BaseTheme) do
		theme[key] = value
	end
	for key, value in pairs(preset) do
		theme[key] = value
	end
	theme.Name = name
	return theme
end

local RainbowPalette = { RGB(55, 177, 218), RGB(201, 72, 205), RGB(204, 227, 53) }

local HueSequence = (function()
	local points = {}
	for i = 0, 6 do
		table.insert(points, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i / 6) % 1, 1, 1)))
	end
	return ColorSequence.new(points)
end)()

local Shine = ColorSequence.new(Color3.new(1, 1, 1), RGB(196, 196, 196))

--------------------------------------------------------------------------------
-- Configuration files
--------------------------------------------------------------------------------

local FileSystem = {}

function FileSystem.Available()
	return type(writefile) == "function"
		and type(readfile) == "function"
		and type(isfile) == "function"
		and type(isfolder) == "function"
		and type(makefolder) == "function"
end

function FileSystem.EnsureFolder(path)
	local built = ""
	for part in string.gmatch(path, "[^/]+") do
		built = built == "" and part or (built .. "/" .. part)
		if not isfolder(built) then
			makefolder(built)
		end
	end
end

--------------------------------------------------------------------------------
-- Images
--------------------------------------------------------------------------------

-- Roblox only draws rbxassetid / rbxasset / rbxthumb images itself. web links are
-- downloaded into the executor's workspace once (Onyx/Images, so the next run is
-- instant) and shown through getcustomasset, which Delta, Wave, Volt and co. have

local ImageCache = {} -- source -> content id, "" if it failed
local ImageWaiting = {} -- source -> callbacks waiting on a download
local ImageQueue = {}
local imageWorkers = 0
local MAX_IMAGE_DOWNLOADS = 3 -- a few at a time so phones don't hitch
local warnedImages = false

-- file name for a link. two small hashes so the numbers stay exact everywhere
local function HashText(text)
	local a, b = 5381, 7919
	for i = 1, #text do
		local byte = string.byte(text, i)
		a = (a * 33 + byte) % 16777213
		b = (b * 31 + byte) % 16777199
	end
	return string.format("%06x%06x", math.floor(a), math.floor(b))
end

local function CustomAsset(path)
	local loader = getcustomasset or getsynasset
	if type(loader) ~= "function" then
		return nil
	end
	local ok, id = pcall(loader, path)
	if ok and type(id) == "string" and id ~= "" then
		return id
	end
	return nil
end

local function ImagePath(url)
	local clean = string.lower((string.gsub(url, "[?#].*$", "")))
	local ext = string.match(clean, "%.(%a+)$")
	if ext ~= "png" and ext ~= "jpg" and ext ~= "jpeg" then
		ext = "png"
	end
	return "Onyx/Images/" .. HashText(url) .. "." .. ext
end

local function FinishImage(src, id)
	ImageCache[src] = id or ""
	local waiting = ImageWaiting[src]
	ImageWaiting[src] = nil
	for _, callback in ipairs(waiting or {}) do
		task.spawn(callback, id)
	end
end

local function PumpImages()
	while imageWorkers < MAX_IMAGE_DOWNLOADS and #ImageQueue > 0 do
		local src = table.remove(ImageQueue, 1)
		imageWorkers = imageWorkers + 1
		task.spawn(function()
			local path = ImagePath(src)
			local ok, body = pcall(function()
				return game:HttpGet(src)
			end)
			local id
			if ok and type(body) == "string" and #body > 0 then
				pcall(function()
					FileSystem.EnsureFolder("Onyx/Images")
					writefile(path, body)
				end)
				id = CustomAsset(path)
			end
			if not id then
				warn("[Onyx] couldn't load image " .. src)
			end
			imageWorkers = imageWorkers - 1
			FinishImage(src, id)
			PumpImages()
		end)
	end
end

-- calls back with something you can put in .Image, or nil if it can't be shown
local function ResolveImage(src, callback)
	src = IconImage(src)
	if not src then
		callback(nil)
		return
	end
	if string.match(src, "^rbx") then
		callback(src)
		return
	end
	local cached = ImageCache[src]
	if cached then
		callback(cached ~= "" and cached or nil)
		return
	end
	if ImageWaiting[src] then
		table.insert(ImageWaiting[src], callback)
		return
	end
	if type(getcustomasset or getsynasset) ~= "function" or not FileSystem.Available() then
		if not warnedImages then
			warnedImages = true
			warn("[Onyx] this executor can't show downloaded images (it needs getcustomasset and writefile)")
		end
		ImageCache[src] = ""
		callback(nil)
		return
	end
	if not string.match(src, "^https?://") then
		local id = isfile(src) and CustomAsset(src) or nil
		ImageCache[src] = id
		callback(id)
		return
	end
	local path = ImagePath(src)
	if isfile(path) then
		local id = CustomAsset(path)
		if id then
			ImageCache[src] = id
			callback(id)
			return
		end
	end
	ImageWaiting[src] = { callback }
	table.insert(ImageQueue, src)
	PumpImages()
end

-- puts any image source on an ImageLabel/ImageButton once it's ready. if the image
-- is changed again before a download finishes, the old one is ignored
local ImageTargets = setmetatable({}, { __mode = "k" })
ApplyImage = function(target, src, onDone)
	ImageTargets[target] = src or false
	ResolveImage(src, function(id)
		if ImageTargets[target] ~= (src or false) then
			return
		end
		pcall(function()
			target.Image = id or ""
		end)
		if onDone then
			onDone(id)
		end
	end)
end

local function Serialize(value)
	local kind = typeof(value)
	if kind == "Color3" then
		return { __type = "Color3", hex = value:ToHex() }
	elseif kind == "EnumItem" then
		return { __type = "EnumItem", value = tostring(value) }
	end
	return value
end

local function Deserialize(value)
	if type(value) == "table" then
		if value.__type == "Color3" then
			return Color3.fromHex(value.hex)
		elseif value.__type == "EnumItem" then
			return ParseKey(value.value)
		end
	end
	return value
end

--------------------------------------------------------------------------------
-- Element base
--------------------------------------------------------------------------------

local GUTTER = 18

local Element = {}
Element.__index = Element

local function ElementClass()
	local class = {}
	class.__index = class
	setmetatable(class, { __index = Element })
	return class
end

function Element:_connect(signal, callback)
	local connection = signal:Connect(callback)
	table.insert(self._connections, connection)
	return connection
end

function Element:_setDescription(text)
	local label = self._desc
	if not label then
		return
	end
	if text and text ~= "" then
		self.window:_text(label, text)
		label.Visible = true
	else
		label.Text = ""
		label.Visible = false
	end
end

function Element:_reserve(pixels)
	if self._label then
		self._label.Size = UDim2.new(1, -(self._inset + pixels), 1, 0)
	end
end

function Element:_slot(height, order)
	return self.window:_frame({
		Name = "Slot",
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
		LayoutOrder = order or 3,
		Parent = self.stack,
	})
end

function Element:_changed()
	self.window:_valueChanged(self)
end

function Element:Lock(reason)
	self._locked = true
	if self._lockCover then
		self._lockCover.Visible = true
	end
	if self._desc then
		self:_setDescription(reason or "Locked")
		self.window:_paint(self._desc, { TextColor3 = "Placeholder" })
	end
end

function Element:Unlock()
	self._locked = false
	if self._lockCover then
		self._lockCover.Visible = false
	end
	if self._desc then
		self:_setDescription(self.description)
		self.window:_paint(self._desc, { TextColor3 = "TextDim" })
	end
end

function Element:IsLocked()
	return self._locked == true
end

function Element:MoveTo(index)
	local siblings = self.holder.children
	local current = IndexOf(siblings, self)
	if not current then
		return
	end
	table.remove(siblings, current)
	index = math.clamp(math.floor(index), 1, #siblings + 1)
	table.insert(siblings, index, self)
	for i, sibling in ipairs(siblings) do
		sibling.root.LayoutOrder = i
	end
end

function Element:MoveToTop()
	self:MoveTo(1)
end

function Element:MoveToBottom()
	self:MoveTo(#self.holder.children)
end

function Element:MoveUp()
	local index = IndexOf(self.holder.children, self)
	if index then
		self:MoveTo(index - 1)
	end
end

function Element:MoveDown()
	local index = IndexOf(self.holder.children, self)
	if index then
		self:MoveTo(index + 1)
	end
end

function Element:Remove()
	if self._removed then
		return
	end
	self._removed = true
	for _, connection in ipairs(self._connections) do
		connection:Disconnect()
	end
	if self._onRemove then
		self._onRemove()
	end
	local siblings = self.holder.children
	local index = IndexOf(siblings, self)
	if index then
		table.remove(siblings, index)
	end
	if self.flag and self.window._elements[self.flag] == self then
		self.window._elements[self.flag] = nil
	end
	if self.holder._childRemoved then
		self.holder:_childRemoved(self)
	end
	self.root:Destroy()
end

Element.Destroy = Element.Remove

-- root frame, label row, icon + description
local function NewElement(class, holder, p, kind, rowHeight, labelInset)
	local window = holder.window
	local self = setmetatable({
		window = window,
		holder = holder,
		kind = kind,
		name = Pick(p, nil, "name", "title"),
		description = Pick(p, nil, "description", "desc", "info"),
		_connections = {},
		_inset = labelInset or 0,
	}, class)

	local root = window:_frame({
		Name = kind,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
	})
	self.root = root

	-- separate stack so the lock cover can sit on top
	local stack = window:_frame({
		Name = "Stack",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		Parent = root,
	})
	List(stack, 2)
	self.stack = stack

	-- indent so labels line up with toggle text. buttons and plain text stay full
	-- width, otherwise they sit lopsided in the section
	local flush = { Divider = true, SubHeader = true, Button = true, Text = true, StatusRow = true, Image = true, ImageGallery = true }
	if (labelInset or 0) == 0 and holder.kind ~= "row" and not flush[kind] then
		Padding(stack, 0, 0, 0, GUTTER)
	end

	if rowHeight and rowHeight > 0 then
		local row = window:_frame({
			Name = "Row",
			Size = UDim2.new(1, 0, 0, rowHeight),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Parent = stack,
		})
		self.row = row

		local inset = self._inset
		local image = IconImage(Pick(p, nil, "icon", "image"))
		if image then
			local icon = Create("ImageLabel", {
				Name = "Icon",
				Image = image,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(13, 13),
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, inset, 0.5, 0),
				Parent = row,
			})
			window:_paint(icon, { ImageColor3 = "TextDim" })
			inset = inset + 18
			self._icon = icon
		end
		self._inset = inset

		self._label = window:_label({
			Name = "Label",
			Size = UDim2.new(1, -inset, 1, 0),
			Position = UDim2.fromOffset(inset, 0),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = row,
		}, "Text")
		window:_text(self._label, self.name or "")
	end

	self._desc = window:_label({
		Name = "Description",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		TextSize = 12,
		TextWrapped = true,
		LayoutOrder = 2,
		Visible = false,
		Parent = stack,
	}, "TextDim")
	Padding(self._desc, 0, 0, 1, labelInset or 0)
	self:_setDescription(self.description)

	self._lockCover = window:_frame({
		Name = "Lock",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 0.45,
		ZIndex = 8,
		Active = true,
		Visible = false,
		Parent = root,
	}, { BackgroundColor3 = "Panel" })

	return self
end

local function Mount(self, estimate)
	self.holder:_add(self, estimate or 20)
	return self
end

local function Register(self, p)
	local window = self.window
	local flag = Pick(p, nil, "flag")
	if flag == nil or flag == "" then
		local base = tostring(self.name or self.kind)
		flag = base
		local n = 2
		while window._elements[flag] do
			flag = base .. " (" .. n .. ")"
			n = n + 1
		end
	elseif window._elements[flag] then
		warn("[Onyx] duplicate flag '" .. tostring(flag) .. "', the newer element replaces the older one")
	end
	self.flag = flag
	self.forgetState = Pick(p, false, "forgetstate") == true
	window._elements[flag] = self

	local pending = window._pending[flag]
	if pending ~= nil and not self.forgetState then
		window._pending[flag] = nil
		task.defer(function()
			if not self._removed then
				window._loading = true
				self:_load(pending)
				window._loading = false
			end
		end)
	end
end

local function Hover(window, target, onEnter, onLeave, owner)
	local enter = target.MouseEnter:Connect(onEnter)
	local leave = target.MouseLeave:Connect(onLeave)
	if owner then
		table.insert(owner._connections, enter)
		table.insert(owner._connections, leave)
	end
end

--------------------------------------------------------------------------------
-- Elements
--------------------------------------------------------------------------------

local Elements = {}

-- Button ----------------------------------------------------------------------

local Button = ElementClass()

function Elements.Button(holder, p)
	local self = NewElement(Button, holder, p, "Button", 0)
	local window = self.window
	self.callback = Pick(p, nil, "callback")

	local outer, inner = window:_box(self:_slot(22, 1), UDim2.fromScale(1, 1), nil, "Element")
	self._fill = inner
	local label = window:_label({
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = inner,
	}, "Text")
	window:_text(label, self.name or "Button")
	self._label = label

	local image = IconImage(Pick(p, nil, "icon", "image"))
	if image then
		Create("ImageLabel", {
			Image = image,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(13, 13),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 6, 0.5, 0),
			Parent = inner,
		})
	end

	local hitbox = window:_hitbox(outer)
	Hover(window, hitbox, function()
		if not self._locked then
			window:_paint(outer, { BackgroundColor3 = "BorderLight" })
			window:_paint(inner, { BackgroundColor3 = "ElementHover" })
		end
	end, function()
		window:_paint(outer, { BackgroundColor3 = "Outline" })
		window:_paint(inner, { BackgroundColor3 = "Element" })
	end, self)

	self:_connect(hitbox.Activated, function()
		if self._locked then
			return
		end
		inner.BackgroundColor3 = window.Theme.Accent
		Tween(inner, { BackgroundColor3 = window.Theme.ElementHover }, 0.3)
		Call(self.callback)
	end)

	return Mount(self, 26)
end

function Button:Set(name)
	self.name = name
	self.window:_text(self._label, name)
end

function Button:Fire()
	Call(self.callback)
end

-- Toggle ----------------------------------------------------------------------

local Toggle = ElementClass()

function Elements.Toggle(holder, p)
	-- "checkbox" (default) or "switch", per toggle or for the whole window with toggleStyle
	local style = string.lower(tostring(Pick(p, holder.window._toggleStyle or "checkbox", "style")))
	local switch = style == "switch"
	local self = NewElement(Toggle, holder, p, "Toggle", 18, switch and 28 or GUTTER)
	local window = self.window
	self.callback = Pick(p, nil, "callback")
	self.value = Pick(p, false, "value", "currentvalue", "default") == true
	self.style = switch and "switch" or "checkbox"

	local outer, inner = window:_box(self.row, switch and UDim2.fromOffset(22, 10) or UDim2.fromOffset(10, 10), UDim2.new(0, 0, 0.5, -5), function(theme)
		return self.value and theme.Accent or theme.Element
	end)
	self._outer, self._fill = outer, inner
	self._pop = Create("UIScale", { Scale = 1, Parent = outer })
	if switch then
		self._knob = window:_frame({ Name = "Knob", Size = UDim2.fromOffset(6, 6), Position = UDim2.fromOffset(self.value and 13 or 1, 1), Parent = inner }, { BackgroundColor3 = "Text" })
	end

	local hitbox = window:_hitbox(self.row, 3)
	Hover(window, hitbox, function()
		if not self._locked then
			window:_paint(self._label, { TextColor3 = "Text" })
			window:_paint(outer, { BackgroundColor3 = "BorderLight" })
		end
	end, function()
		self:_paintLabel()
		window:_paint(outer, { BackgroundColor3 = "Outline" })
	end, self)

	self:_connect(hitbox.Activated, function()
		if not self._locked then
			self:Set(not self.value)
		end
	end)

	self:_paintLabel()
	Register(self, p)
	return Mount(self, 20)
end

function Toggle:_paintLabel()
	self.window:_paint(self._label, { TextColor3 = self.value and "Text" or "TextDim" })
end

function Toggle:Set(value, skipCallback)
	value = value == true
	local changed = value ~= self.value
	self.value = value
	self.CurrentValue = value
	self.window:_paint(self._fill, {
		BackgroundColor3 = function(theme)
			return self.value and theme.Accent or theme.Element
		end,
	}, true)
	if self._knob then
		Tween(self._knob, { Position = UDim2.fromOffset(value and 13 or 1, 1) }, 0.16, Enum.EasingStyle.Quint)
	end
	if changed and self.window._animate then
		-- quick pop so the click feels like it landed
		self._pop.Scale = 1.25
		Tween(self._pop, { Scale = 1 }, 0.2, Enum.EasingStyle.Quint)
	end
	self:_paintLabel()
	if not skipCallback then
		Call(self.callback, value)
	end
	if changed then
		self:_changed()
	end
end

function Toggle:_save()
	return self.value
end

function Toggle:_load(value)
	self:Set(value == true)
end

-- Slider ----------------------------------------------------------------------

local Slider = ElementClass()

function Elements.Slider(holder, p)
	local minimal = Pick(p, false, "minimal") == true
	local self = NewElement(Slider, holder, p, "Slider", minimal and 0 or 15)
	local window = self.window
	local range = Pick(p, nil, "range") or { 0, 100 }
	self.min = tonumber(range[1]) or 0
	self.max = tonumber(range[2]) or 100
	if self.max < self.min then
		self.min, self.max = self.max, self.min
	end
	self.increment = tonumber(Pick(p, 1, "increment", "step")) or 1
	self.suffix = Pick(p, "", "suffix")
	self.callback = Pick(p, nil, "callback")
	self.value = self:_clamp(tonumber(Pick(p, nil, "value", "currentvalue", "default")) or self.min)

	if not minimal then
		self._valueLabel = window:_label({
			Name = "Value",
			Size = UDim2.new(0, 80, 1, 0),
			Position = UDim2.new(1, -80, 0, 0),
			TextXAlignment = Enum.TextXAlignment.Right,
			TextSize = 12,
			Parent = self.row,
		}, "Text")
		self:_reserve(84)
	end

	local slot = self:_slot(10, 3)
	local outer, inner = window:_box(slot, UDim2.new(1, 0, 0, 10), nil, "Element")
	inner.ClipsDescendants = true
	self._bar = outer
	self._fill = window:_frame({
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		Parent = inner,
	}, { BackgroundColor3 = "Accent" })
	Create("UIGradient", { Rotation = 90, Color = Shine, Parent = self._fill })
	-- small bright notch where the fill ends
	window:_frame({ Name = "Notch", Size = UDim2.new(0, 2, 1, 0), Position = UDim2.new(1, -2, 0, 0), BackgroundTransparency = 0.25 }, { BackgroundColor3 = "Text" }).Parent = self._fill

	local hitbox = window:_hitbox(outer, 6)
	Hover(window, hitbox, function()
		if not self._locked then
			window:_paint(outer, { BackgroundColor3 = "BorderLight" })
		end
	end, function()
		window:_paint(outer, { BackgroundColor3 = "Outline" })
	end, self)

	window:_draggable(self, hitbox, function(position)
		local size = outer.AbsoluteSize.X
		local alpha = size > 0 and math.clamp((position.X - outer.AbsolutePosition.X) / size, 0, 1) or 0
		local value = alpha >= 1 and self.max or self:_clamp(self.min + (self.max - self.min) * alpha)
		if not self._dragging and self._valueLabel then
			window:_paint(self._valueLabel, { TextColor3 = "Accent" })
		end
		self._dragging = true
		if value ~= self.value then
			self:_apply(value)
			Call(self.callback, value, true)
		end
	end, function()
		self._dragging = false
		if self._valueLabel then
			window:_paint(self._valueLabel, { TextColor3 = "Text" }, true)
		end
		Call(self.callback, self.value, false)
		self:_changed()
	end)

	self:_render(false)
	Register(self, p)
	return Mount(self, minimal and 14 or 32)
end

function Slider:_clamp(value)
	if value >= self.max then
		return self.max
	end
	return Snap(value, self.min, self.max, self.increment)
end

function Slider:_render(animate)
	local span = self.max - self.min
	local alpha = span > 0 and (self.value - self.min) / span or 0
	local goal = UDim2.fromScale(alpha, 1)
	if animate then
		Tween(self._fill, { Size = goal }, 0.08)
	else
		self._fill.Size = goal
	end
	if self._valueLabel then
		self._valueLabel.Text = FormatNumber(self.value) .. tostring(self.suffix or "")
	end
end

function Slider:_apply(value)
	self.value = value
	self.CurrentValue = value
	self:_render(true)
end

function Slider:Set(value, skipCallback)
	value = self:_clamp(tonumber(value) or self.min)
	local changed = value ~= self.value
	self:_apply(value)
	if not skipCallback then
		Call(self.callback, value, false)
	end
	if changed then
		self:_changed()
	end
end

function Slider:SetRange(min, max)
	self.min, self.max = math.min(min, max), math.max(min, max)
	self:Set(self.value, true)
end

function Slider:_save()
	return self.value
end

function Slider:_load(value)
	if type(value) == "number" then
		self:Set(value)
	end
end

-- Dropdown --------------------------------------------------------------------

local Dropdown = ElementClass()

function Elements.Dropdown(holder, p)
	local hasName = Pick(p, nil, "name", "title") ~= nil
	local self = NewElement(Dropdown, holder, p, "Dropdown", hasName and 15 or 0)
	local window = self.window
	self.options = {}
	for _, option in ipairs(Pick(p, {}, "options") or {}) do
		table.insert(self.options, tostring(option))
	end
	self.multi = Pick(p, false, "multiselect", "multipleoptions", "multi") == true
	self.placeholder = Pick(p, nil, "placeholder")
	self.callback = Pick(p, nil, "callback")
	self.value = self:_normalize(Pick(p, nil, "value", "currentoption", "default"))
	self.CurrentOption = self.value

	local slot = self:_slot(20, 3)
	local outer, inner = window:_box(slot, UDim2.fromScale(1, 1), nil, "Element")
	self._box = outer
	self._display = window:_label({
		Size = UDim2.new(1, -24, 1, 0),
		Position = UDim2.fromOffset(6, 0),
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = inner,
	}, "Text")
	self._arrow = window:_label({
		Text = "+",
		Size = UDim2.new(0, 16, 1, 0),
		Position = UDim2.new(1, -18, 0, 0),
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = inner,
	}, "TextDim")

	local hitbox = window:_hitbox(outer)
	Hover(window, hitbox, function()
		if not self._locked then
			window:_paint(outer, { BackgroundColor3 = "BorderLight" })
		end
	end, function()
		window:_paint(outer, { BackgroundColor3 = "Outline" })
	end, self)
	self:_connect(hitbox.Activated, function()
		if self._locked then
			return
		end
		if self._open then
			window:_closePopover()
		else
			self:_openList()
		end
	end)

	self._onRemove = function()
		if self._open then
			window:_closePopover()
		end
	end

	self:_renderDisplay()
	Register(self, p)
	return Mount(self, hasName and 40 or 24)
end

function Dropdown:_normalize(value)
	local list = {}
	if type(value) == "table" then
		for _, item in ipairs(value) do
			table.insert(list, tostring(item))
		end
	elseif value ~= nil then
		table.insert(list, tostring(value))
	end
	local out = {}
	for _, item in ipairs(list) do
		if IndexOf(self.options, item) and not IndexOf(out, item) then
			table.insert(out, item)
		end
	end
	if not self.multi and #out > 1 then
		out = { out[1] }
	end
	return out
end

function Dropdown:_renderDisplay()
	local window = self.window
	if #self.value == 0 then
		self._display.Text = window:_t(self.placeholder or "None")
		window:_paint(self._display, { TextColor3 = "Placeholder" })
	else
		self._display.Text = table.concat(self.value, ", ")
		window:_paint(self._display, { TextColor3 = "Text" })
	end
	self._arrow.Rotation = self._open and 45 or 0
	if self._open and self._renderList then
		self._renderList()
	end
end

function Dropdown:_emit(skipCallback)
	self.CurrentOption = self.value
	self:_renderDisplay()
	if not skipCallback then
		if self.multi then
			Call(self.callback, CopyList(self.value))
		else
			Call(self.callback, self.value[1])
		end
	end
	self:_changed()
end

function Dropdown:_openList()
	local window = self.window
	local theme = window.Theme
	local rowHeight, maxRows = window._mobile and 26 or 18, 8
	local searchable = #self.options > maxRows

	local outer, fill = window:_rim({
		Name = "DropdownList",
		Size = UDim2.fromOffset(self._box.AbsoluteSize.X / window._scale, 0),
		ZIndex = 2,
	}, "Panel")

	local search
	if searchable then
		local boxOuter, boxInner = window:_box(fill, UDim2.new(1, 0, 0, 20), nil, "Element")
		boxOuter.LayoutOrder = 1
		search = window:_textbox({
			Size = UDim2.new(1, -12, 1, 0),
			Position = UDim2.fromOffset(6, 0),
			PlaceholderText = window:_t("Search..."),
			Text = "",
			TextSize = 12,
			Parent = boxInner,
		})
	end
	List(fill, 2)
	Padding(fill, 2)

	local scroller = Create("ScrollingFrame", {
		Name = "Options",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, rowHeight),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = AUTO_Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = theme.Accent,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		LayoutOrder = 2,
		Parent = fill,
	})
	List(scroller, 0)

	local function render()
		for _, child in ipairs(scroller:GetChildren()) do
			if child:IsA("GuiButton") or child:IsA("TextLabel") then
				child:Destroy()
			end
		end
		local query = search and string.lower(search.Text) or ""
		local shown = 0
		for index, option in ipairs(self.options) do
			if query == "" or string.find(string.lower(option), query, 1, true) then
				shown = shown + 1
				local selected = IndexOf(self.value, option) ~= nil
				local button = Create("TextButton", {
					Name = option,
					Text = "",
					AutoButtonColor = false,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, rowHeight),
					LayoutOrder = index,
					Parent = scroller,
				})
				window:_paint(button, { BackgroundColor3 = "ElementHover" })
				local label = window:_label({
					Text = option,
					Size = UDim2.new(1, -12, 1, 0),
					Position = UDim2.fromOffset(6, 0),
					TextSize = 12,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Parent = button,
				}, selected and "Accent" or "TextDim")
				button.MouseEnter:Connect(function()
					button.BackgroundTransparency = 0
					if not selected then
						window:_paint(label, { TextColor3 = "Text" })
					end
				end)
				button.MouseLeave:Connect(function()
					button.BackgroundTransparency = 1
					window:_paint(label, { TextColor3 = selected and "Accent" or "TextDim" })
				end)
				button.Activated:Connect(function()
					self:_choose(option)
				end)
			end
		end
		if shown == 0 then
			window:_label({
				Text = window:_t("No results"),
				Size = UDim2.new(1, -12, 0, rowHeight),
				Position = UDim2.fromOffset(6, 0),
				TextSize = 12,
				Parent = scroller,
			}, "Placeholder")
			shown = 1
		end
		scroller.Size = UDim2.new(1, 0, 0, math.min(shown, maxRows) * rowHeight)
	end

	self._renderList = render
	render()
	if search then
		search:GetPropertyChangedSignal("Text"):Connect(render)
	end

	self._open = true
	Tween(self._arrow, { Rotation = 45 }, 0.15, Enum.EasingStyle.Quint)
	window:_paint(self._arrow, { TextColor3 = "Accent" })
	window:_openPopover(outer, self._box, function()
		self._open = false
		self._renderList = nil
		Tween(self._arrow, { Rotation = 0 }, 0.15, Enum.EasingStyle.Quint)
		window:_paint(self._arrow, { TextColor3 = "TextDim" })
	end)
end

function Dropdown:_choose(option)
	if self._locked then
		return
	end
	if self.multi then
		local index = IndexOf(self.value, option)
		if index then
			table.remove(self.value, index)
		else
			table.insert(self.value, option)
			local ordered = {}
			for _, item in ipairs(self.options) do
				if IndexOf(self.value, item) then
					table.insert(ordered, item)
				end
			end
			self.value = ordered
		end
		self:_emit(false)
	else
		self.value = { option }
		self.window:_closePopover()
		self:_emit(false)
	end
end

function Dropdown:Set(value, skipCallback)
	self.value = self:_normalize(value)
	self:_emit(skipCallback)
end

function Dropdown:Refresh(options, keepSelection)
	self.options = {}
	for _, option in ipairs(options or {}) do
		table.insert(self.options, tostring(option))
	end
	local before = table.concat(self.value, "\0")
	self.value = self:_normalize(self.value)
	local changed = table.concat(self.value, "\0") ~= before
	self.CurrentOption = self.value
	self:_renderDisplay()
	if changed and keepSelection ~= false then
		self:_emit(false)
	end
end

function Dropdown:Add(option)
	option = tostring(option)
	if not IndexOf(self.options, option) then
		table.insert(self.options, option)
		self:_renderDisplay()
	end
end

function Dropdown:Remove(option)
	if option == nil then
		return Element.Remove(self)
	end
	option = tostring(option)
	local index = IndexOf(self.options, option)
	if not index then
		return
	end
	table.remove(self.options, index)
	local selected = IndexOf(self.value, option)
	if selected then
		table.remove(self.value, selected)
		self:_emit(false)
	else
		self:_renderDisplay()
	end
end

function Dropdown:_save()
	return CopyList(self.value)
end

function Dropdown:_load(value)
	self:Set(value)
end

-- Input -----------------------------------------------------------------------

local Input = ElementClass()

function Elements.Input(holder, p)
	local hasName = Pick(p, nil, "name", "title") ~= nil
	local self = NewElement(Input, holder, p, "Input", hasName and 15 or 0)
	local window = self.window
	self.numeric = Pick(p, false, "numeric", "numbersonly") == true
	self.clearOnFocus = Pick(p, false, "clearonfocus") == true
	self.clearAfter = Pick(p, false, "removetextafterfocuslost") == true
	self.callback = Pick(p, nil, "callback")
	self.value = tostring(Pick(p, "", "value", "currentvalue", "default", "text"))

	local slot = self:_slot(20, 3)
	local outer, inner = window:_box(slot, UDim2.fromScale(1, 1), nil, "Element")
	self._outer = outer
	local box = window:_textbox({
		Size = UDim2.new(1, -12, 1, 0),
		Position = UDim2.fromOffset(6, 0),
		Text = self.value,
		TextSize = 12,
		Parent = inner,
	})
	window:_text(box, Pick(p, "", "placeholder", "placeholdertext"), "PlaceholderText")
	self._box = box

	self:_connect(box.Focused, function()
		if self._locked then
			box:ReleaseFocus()
			return
		end
		window:_paint(outer, { BackgroundColor3 = "Accent" })
		if self.clearOnFocus then
			box.Text = ""
		end
	end)

	self:_connect(box.FocusLost, function()
		window:_paint(outer, { BackgroundColor3 = "Outline" })
		if self._locked then
			box.Text = self.value
			return
		end
		local text = box.Text
		if self.numeric and tonumber(text) == nil then
			box.Text = self.value
			outer.BackgroundColor3 = window.Theme.Error
			Tween(outer, { BackgroundColor3 = window.Theme.Outline }, 0.6)
			return
		end
		self:Set(text)
		if self.clearAfter then
			box.Text = ""
		end
	end)

	Register(self, p)
	return Mount(self, hasName and 40 or 24)
end

function Input:Set(value, skipCallback)
	value = tostring(value == nil and "" or value)
	local changed = value ~= self.value
	self.value = value
	self.CurrentValue = value
	self._box.Text = value
	if not skipCallback then
		Call(self.callback, value)
	end
	if changed then
		self:_changed()
	end
end

function Input:_save()
	return self.value
end

function Input:_load(value)
	if value ~= nil then
		self:Set(value)
	end
end

-- Keybind ---------------------------------------------------------------------

local Keybind = ElementClass()

function Elements.Keybind(holder, p)
	local self = NewElement(Keybind, holder, p, "Keybind", 18)
	local window = self.window
	self.hold = Pick(p, false, "hold", "holdtointeract") == true
	self.holdThreshold = tonumber(Pick(p, 0.2, "holdthreshold")) or 0.2
	self.callback = Pick(p, nil, "callback")
	self.onChanged = Pick(p, nil, "onchanged", "changedcallback")
	self._isMenuKey = Pick(p, false, "_menukey") == true
	self.value = ParseKey(Pick(p, nil, "value", "currentkeybind", "default", "key"))
	if not self._isMenuKey and self.value and self.value == window.toggleKey then
		warn("[Onyx] keybind '" .. tostring(self.name) .. "' cannot use the menu key")
		self.value = nil
	end
	self.CurrentKeybind = self.value and self.value.Name or "None"

	local button = Create("TextButton", {
		Name = "Bind",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		AutomaticSize = AUTO_X,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(0, 1),
		Parent = self.row,
	})
	window:_paint(button, { TextColor3 = "TextDim", FontFace = "Font" })
	button.TextSize = 12
	self._button = button
	self:_reserve(72)
	self:_renderKey()

	Hover(window, button, function()
		if not self._listening then
			window:_paint(button, { TextColor3 = "Text" })
		end
	end, function()
		if not self._listening then
			window:_paint(button, { TextColor3 = "TextDim" })
		end
	end, self)

	self:_connect(button.Activated, function()
		if self._locked or self._listening then
			return
		end
		self._listening = true
		window._listening = self
		button.Text = "[...]"
		window:_paint(button, { TextColor3 = "Accent" })
	end)

	self:_connect(UserInputService.InputBegan, function(input)
		if self._listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				if input.KeyCode == Enum.KeyCode.Escape then
					self:_stopListening()
				elseif input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then
					self:_stopListening()
					self:Set(nil)
				else
					self:_stopListening()
					self:Set(input.KeyCode)
				end
			elseif input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.MouseButton3 then
				self:_stopListening()
				self:Set(input.UserInputType)
			elseif IsPointerDown(input) and not Inside(button, PointerPosition(input)) then
				self:_stopListening()
			end
			return
		end
		if self._locked or self._isMenuKey or not KeyMatches(self.value, input) then
			return
		end
		if UserInputService:GetFocusedTextBox() or window._listening then
			return
		end
		if self.hold then
			local token = {}
			self._holdToken = token
			task.delay(self.holdThreshold, function()
				if self._holdToken == token then
					self._held = true
					self.Holding = true
					Call(self.callback, true)
				end
			end)
		else
			Call(self.callback, self.value)
		end
	end)

	self:_connect(UserInputService.InputEnded, function(input)
		if not self.hold or not KeyMatches(self.value, input) then
			return
		end
		self._holdToken = nil
		if self._held then
			self._held = false
			self.Holding = false
			Call(self.callback, false)
		end
	end)

	self._onRemove = function()
		if window._listening == self then
			window._listening = nil
		end
	end

	Register(self, p)
	return Mount(self, 20)
end

function Keybind:_renderKey()
	self._button.Text = "[" .. KeyName(self.value) .. "]"
end

function Keybind:_stopListening()
	self._listening = false
	task.defer(function()
		if self.window._listening == self then
			self.window._listening = nil
		end
	end)
	self.window:_paint(self._button, { TextColor3 = "TextDim" })
	self:_renderKey()
end

function Keybind:Set(value, skipChanged)
	local key = ParseKey(value)
	if key and not self._isMenuKey and key == self.window.toggleKey then
		warn("[Onyx] " .. KeyName(key) .. " is the menu key and cannot be bound")
		self.window:Toast({ title = "Key in use", subtitle = self.window:_tf("{key} toggles the menu", { key = KeyName(key) }), duration = 3 })
		self:_renderKey()
		return
	end
	local changed = key ~= self.value
	self.value = key
	self.CurrentKeybind = key and key.Name or "None"
	self._held = false
	self._holdToken = nil
	self:_renderKey()
	if not skipChanged then
		Call(self.onChanged, key)
	end
	if changed then
		self:_changed()
	end
end

function Keybind:_save()
	return self.value and Serialize(self.value) or "None"
end

function Keybind:_load(value)
	self:Set(Deserialize(value))
end

-- Color picker ----------------------------------------------------------------

local ColorPicker = ElementClass()

function Elements.ColorPicker(holder, p)
	local self = NewElement(ColorPicker, holder, p, "ColorPicker", 18)
	local window = self.window
	self.callback = Pick(p, nil, "callback")
	self.value = ToColor3(Pick(p, nil, "color", "value", "default"), Color3.new(1, 1, 1))
	self.alpha = math.clamp(tonumber(Pick(p, 1, "alpha", "transparency")) or 1, 0, 1)
	self.h, self.s, self.v = self.value:ToHSV()
	self.Color = self.value

	local outer, inner = window:_box(self.row, UDim2.fromOffset(24, 12), UDim2.new(1, -24, 0.5, -6), "Element")
	self._swatchOuter = outer
	Create("UIGradient", { Rotation = 90, Color = ColorSequence.new(RGB(70, 70, 70), RGB(40, 40, 40)), Parent = inner })
	self._swatch = window:_frame({ Size = UDim2.fromScale(1, 1), Parent = inner })
	self:_reserve(30)

	local hitbox = window:_hitbox(self.row, 3)
	Hover(window, hitbox, function()
		if not self._locked then
			window:_paint(outer, { BackgroundColor3 = "BorderLight" })
		end
	end, function()
		window:_paint(outer, { BackgroundColor3 = "Outline" })
	end, self)
	self:_connect(hitbox.Activated, function()
		if self._locked then
			return
		end
		if self._open then
			window:_closePopover()
		else
			self:_openPicker()
		end
	end)

	self._onRemove = function()
		if self._open then
			window:_closePopover()
		end
	end

	self:_renderSwatch()
	Register(self, p)
	return Mount(self, 20)
end

function ColorPicker:_renderSwatch()
	self._swatch.BackgroundColor3 = self.value
	self._swatch.BackgroundTransparency = 1 - self.alpha
	if self._renderPicker then
		self._renderPicker()
	end
end

function ColorPicker:_emit(skipCallback, quiet)
	self.Color = self.value
	self:_renderSwatch()
	if not skipCallback then
		Call(self.callback, self.value, self.alpha)
	end
	if not quiet then
		self:_changed()
	end
end

function ColorPicker:_openPicker()
	local window = self.window
	local outer, fill = window:_rim({ Name = "ColorPicker", Size = UDim2.fromOffset(196, 0), ZIndex = 2 }, "Panel")
	local canvas = window:_frame({ Size = UDim2.fromOffset(194, 196), BackgroundTransparency = 1, Parent = fill })

	-- Saturation / value square
	local svOuter = window:_frame({ Size = UDim2.fromOffset(152, 152), Position = UDim2.fromOffset(6, 6), Parent = canvas }, { BackgroundColor3 = "Outline" })
	local sv = window:_frame({ Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1), Parent = svOuter })
	local white = window:_frame({ Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = sv })
	Create("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = white })
	local black = window:_frame({ Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), Parent = sv })
	Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = black })
	local svCursor = window:_frame({ Size = UDim2.fromOffset(4, 4), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3, Parent = sv })
	Create("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1, Parent = svCursor })

	-- Hue bar
	local hueOuter = window:_frame({ Size = UDim2.fromOffset(14, 152), Position = UDim2.fromOffset(166, 6), Parent = canvas }, { BackgroundColor3 = "Outline" })
	local hue = window:_frame({ Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = hueOuter })
	Create("UIGradient", { Rotation = 90, Color = HueSequence, Parent = hue })
	local hueCursor = window:_frame({ Size = UDim2.new(1, 2, 0, 2), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(-1, 0), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3, Parent = hue })
	Create("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1, Parent = hueCursor })

	-- Alpha bar
	local alphaOuter = window:_frame({ Size = UDim2.fromOffset(174, 10), Position = UDim2.fromOffset(6, 164), Parent = canvas }, { BackgroundColor3 = "Outline" })
	local alphaBack = window:_frame({ Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1), BackgroundColor3 = RGB(60, 60, 60), Parent = alphaOuter })
	local alphaFill = window:_frame({ Size = UDim2.fromScale(1, 1), Parent = alphaBack })
	Create("UIGradient", { Transparency = NumberSequence.new(1, 0), Parent = alphaFill })
	local alphaCursor = window:_frame({ Size = UDim2.new(0, 2, 1, 2), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(0, -1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3, Parent = alphaBack })
	Create("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1, Parent = alphaCursor })

	-- Hex and RGB readouts
	local hexOuter, hexInner = window:_box(canvas, UDim2.fromOffset(78, 18), UDim2.fromOffset(6, 178), "Element")
	local hexBox = window:_textbox({ Size = UDim2.new(1, -8, 1, 0), Position = UDim2.fromOffset(4, 0), TextSize = 12, Parent = hexInner })
	local rgbLabel = window:_label({ Size = UDim2.fromOffset(94, 18), Position = UDim2.fromOffset(88, 178), TextSize = 12, Parent = canvas }, "TextDim")

	local function render()
		sv.BackgroundColor3 = Color3.fromHSV(self.h, 1, 1)
		svCursor.Position = UDim2.fromScale(self.s, 1 - self.v)
		hueCursor.Position = UDim2.new(0, -1, self.h, 0)
		alphaFill.BackgroundColor3 = self.value
		alphaCursor.Position = UDim2.fromScale(self.alpha, 0)
		if not hexBox:IsFocused() then
			hexBox.Text = "#" .. self.value:ToHex()
		end
		rgbLabel.Text = string.format("%d, %d, %d", math.floor(self.value.R * 255 + 0.5), math.floor(self.value.G * 255 + 0.5), math.floor(self.value.B * 255 + 0.5))
	end

	local function relative(frame, position)
		local size = frame.AbsoluteSize
		local x = size.X > 0 and math.clamp((position.X - frame.AbsolutePosition.X) / size.X, 0, 1) or 0
		local y = size.Y > 0 and math.clamp((position.Y - frame.AbsolutePosition.Y) / size.Y, 0, 1) or 0
		return x, y
	end

	local function commit()
		self:_changed()
	end

	window:_draggable(self, window:_hitbox(sv), function(position)
		self.s, self.v = relative(sv, position)
		self.v = 1 - self.v
		self.value = Color3.fromHSV(self.h, self.s, self.v)
		self:_emit(false, true)
	end, commit)

	window:_draggable(self, window:_hitbox(hue), function(position)
		local _, y = relative(hue, position)
		self.h = math.min(y, 0.9999)
		self.value = Color3.fromHSV(self.h, self.s, self.v)
		self:_emit(false, true)
	end, commit)

	window:_draggable(self, window:_hitbox(alphaBack), function(position)
		local x = relative(alphaBack, position)
		self.alpha = math.floor(x * 100 + 0.5) / 100
		self:_emit(false, true)
	end, commit)

	hexBox.FocusLost:Connect(function()
		local color = ToColor3(hexBox.Text)
		if color then
			self:Set(color)
		else
			render()
		end
	end)

	self._renderPicker = render
	render()
	self._open = true
	window:_openPopover(outer, self._swatchOuter, function()
		self._open = false
		self._renderPicker = nil
	end, true)
end

function ColorPicker:Set(color, skipCallback)
	color = ToColor3(color, self.value)
	local changed = color ~= self.value
	self.value = color
	local h, s, v = color:ToHSV()
	if s > 0 and v > 0 then
		self.h = h
	end
	self.s, self.v = s, v
	self:_emit(skipCallback, not changed)
end

function ColorPicker:SetAlpha(alpha, skipCallback)
	alpha = math.clamp(tonumber(alpha) or 1, 0, 1)
	local changed = alpha ~= self.alpha
	self.alpha = alpha
	self:_emit(skipCallback, not changed)
end

function ColorPicker:_save()
	return { __type = "Color3", hex = self.value:ToHex(), alpha = self.alpha }
end

function ColorPicker:_load(value)
	if type(value) == "table" and value.hex then
		self.alpha = math.clamp(tonumber(value.alpha) or 1, 0, 1)
		self:Set(Color3.fromHex(value.hex))
	elseif typeof(value) == "Color3" then
		self:Set(value)
	end
end

-- Stat ------------------------------------------------------------------------

local Stat = ElementClass()

function Elements.Stat(holder, p)
	local compact = Pick(p, false, "compact") == true or holder.kind == "row"
	if compact and Pick(p, nil, "description", "desc") then
		warn("[Onyx] descriptions are dropped on compact stats")
		p.description, p.desc = nil, nil
	end
	local self = NewElement(Stat, holder, p, "Stat", compact and 18 or 15)
	local window = self.window
	self.compact = compact
	self.prefix = tostring(Pick(p, "", "prefix"))
	self.suffix = tostring(Pick(p, "", "suffix"))
	self.display = Pick(p, "value", "display")
	self.changeMode = Pick(p, "percentage", "changemode")
	self.changeBaseline = Pick(p, "previous", "changebaseline")
	self.easing = Pick(p, true, "numbereasing") ~= false
	self.value = tonumber(Pick(p, 0, "value", "default")) or 0
	self._baseline = self.value
	self._shown = self.value

	self._change = window:_label({
		Name = "Change",
		Size = UDim2.new(0, 70, 1, 0),
		Position = UDim2.new(1, -70, 0, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextSize = 12,
		Parent = self.row,
	}, "TextDim")

	if compact then
		self._number = self._change
		self:_reserve(74)
	else
		self:_reserve(74)
		local slot = self:_slot(20, 3)
		self._number = window:_label({
			Name = "Number",
			Size = UDim2.fromScale(1, 1),
			TextSize = 18,
			Position = UDim2.fromOffset(self._inset, 0),
			Parent = slot,
		}, "Text")
	end

	self._easer = Instance.new("NumberValue")
	self._easer.Value = self.value
	self:_connect(self._easer.Changed, function(value)
		self._shown = value
		self:_render()
	end)

	self:_render()
	return Mount(self, compact and 20 or 40)
end

function Stat:_formatValue(value)
	if self.value == math.floor(self.value) then
		value = math.floor(value + 0.5)
	else
		value = math.floor(value * 100 + 0.5) / 100
	end
	return self.prefix .. FormatNumber(value) .. self.suffix
end

function Stat:_formatChange()
	local delta = self.value - self._baseline
	if delta == 0 then
		return "0" .. (self.changeMode == "percentage" and "%" or ""), "TextDim"
	end
	local sign = delta > 0 and "+" or "-"
	local token = delta > 0 and "Success" or "Error"
	if self.changeMode == "absolute" or self._baseline == 0 then
		return sign .. FormatNumber(math.abs(delta)), token
	end
	local percent = math.abs(delta) / math.abs(self._baseline) * 100
	return sign .. FormatNumber(math.floor(percent * 10 + 0.5) / 10) .. "%", token
end

function Stat:_render()
	local window = self.window
	local changeText, changeToken = self:_formatChange()
	if self.compact then
		if self.display == "change" then
			self._number.Text = changeText
			window:_paint(self._number, { TextColor3 = changeToken })
		else
			self._number.Text = self:_formatValue(self._shown)
			window:_paint(self._number, { TextColor3 = "Text" })
		end
	else
		self._number.Text = self:_formatValue(self._shown)
		self._change.Text = changeText
		window:_paint(self._change, { TextColor3 = changeToken })
	end
end

function Stat:Set(value)
	value = tonumber(value) or 0
	if self.changeBaseline ~= "initial" then
		self._baseline = self.value
	end
	self.value = value
	if self.easing then
		Tween(self._easer, { Value = value }, 0.45, Enum.EasingStyle.Quart)
	else
		self._easer.Value = value
	end
	self:_render()
end

function Stat:ResetBaseline(value)
	self._baseline = tonumber(value) or self.value
	self:_render()
end

-- Progress --------------------------------------------------------------------

local Progress = ElementClass()

function Elements.Progress(holder, p)
	local self = NewElement(Progress, holder, p, "Progress", 15)
	local window = self.window
	local steps = tonumber(Pick(p, nil, "steps"))
	if steps and steps < 2 then
		steps = nil
	end
	self.steps = steps and math.floor(steps)
	local range = Pick(p, nil, "range") or (self.steps and { 0, self.steps }) or { 0, 1 }
	self.min, self.max = tonumber(range[1]) or 0, tonumber(range[2]) or 1
	self.text = Pick(p, nil, "text")
	self.format = Pick(p, nil, "format")
	self.showValue = Pick(p, true, "showvalue") ~= false
	self.value = math.clamp(tonumber(Pick(p, nil, "value", "default")) or self.min, self.min, self.max)

	self._readout = window:_label({
		Size = UDim2.new(0, 120, 1, 0),
		Position = UDim2.new(1, -120, 0, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextSize = 12,
		Parent = self.row,
	}, "TextDim")
	self:_reserve(124)

	local slot = self:_slot(6, 3)
	if self.steps then
		local track = window:_frame({ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = slot })
		List(track, 2, Enum.FillDirection.Horizontal)
		self._segments = {}
		for i = 1, self.steps do
			local outer, inner = window:_box(track, UDim2.new(1 / self.steps, -2 + 2 / self.steps, 1, 0), nil, "Element")
			outer.LayoutOrder = i
			self._segments[i] = inner
		end
	else
		local outer, inner = window:_box(slot, UDim2.fromScale(1, 1), nil, "Element")
		inner.ClipsDescendants = true
		self._track = inner
		self._fill = window:_frame({ Size = UDim2.fromScale(0, 1), Parent = inner }, { BackgroundColor3 = "Accent" })
		Create("UIGradient", { Rotation = 90, Color = Shine, Parent = self._fill })
	end

	self._onRemove = function()
		self:_stopSweep()
	end

	self:_render()
	if Pick(p, false, "indeterminate") == true then
		self:SetIndeterminate(true)
	end
	return Mount(self, 26)
end

function Progress:GetPercentage()
	local span = self.max - self.min
	if span <= 0 then
		return 0
	end
	return math.clamp((self.value - self.min) / span, 0, 1)
end

function Progress:Get()
	return self.value
end

function Progress:_render()
	local window = self.window
	local alpha = self:GetPercentage()
	if self._segments then
		local filled = math.floor(alpha * self.steps + 0.5)
		for i, segment in ipairs(self._segments) do
			window:_paint(segment, { BackgroundColor3 = (i <= filled and not self.indeterminate) and "Accent" or "Element" })
		end
	elseif not self.indeterminate then
		Tween(self._fill, { Size = UDim2.fromScale(alpha, 1), Position = UDim2.fromScale(0, 0) }, 0.2)
	end

	local readout = ""
	if self.text then
		readout = window:_t(self.text)
	elseif self.indeterminate then
		readout = "..."
	elseif type(self.format) == "function" then
		local ok, result = pcall(self.format, self.value, self.min, self.max)
		readout = ok and tostring(result) or "?"
	else
		readout = FormatNumber(math.floor(alpha * 100 + 0.5)) .. "%"
	end
	self._readout.Text = readout
	self._readout.Visible = self.showValue
end

function Progress:_stopSweep()
	if self._sweep then
		self._sweep:Disconnect()
		self._sweep = nil
	end
end

function Progress:SetIndeterminate(state)
	self.indeterminate = state == true
	self:_stopSweep()
	if self.indeterminate then
		if self._fill then
			self._fill.Size = UDim2.fromScale(0.3, 1)
			local started = os.clock()
			self._sweep = RunService.RenderStepped:Connect(function()
				local t = ((os.clock() - started) * 0.9) % 1.3
				self._fill.Position = UDim2.fromScale(t - 0.3, 0)
			end)
		elseif self._segments then
			local started = os.clock()
			self._sweep = RunService.RenderStepped:Connect(function()
				local active = math.floor((os.clock() - started) * 8) % #self._segments + 1
				for i, segment in ipairs(self._segments) do
					segment.BackgroundColor3 = i == active and self.window.Theme.Accent or self.window.Theme.Element
				end
			end)
		end
	end
	self:_render()
end

function Progress:Set(value)
	self.value = math.clamp(tonumber(value) or self.min, self.min, self.max)
	if self.indeterminate then
		self:SetIndeterminate(false)
	else
		self:_render()
	end
end

function Progress:SetRange(min, max)
	self.min, self.max = math.min(min, max), math.max(min, max)
	self.value = math.clamp(self.value, self.min, self.max)
	self:_render()
end

function Progress:SetText(text)
	self.text = text
	self:_render()
end

-- Console ---------------------------------------------------------------------

local Console = ElementClass()

function Elements.Console(holder, p)
	local hasName = Pick(p, nil, "name", "title") ~= nil
	local self = NewElement(Console, holder, p, "Console", hasName and 15 or 0)
	local window = self.window
	self.follow = Pick(p, false, "follow") == true
	self.maxLines = math.max(1, tonumber(Pick(p, 200, "maxlines")) or 200)
	self.height = math.max(48, tonumber(Pick(p, 120, "height")) or 120)
	self.lines = {}

	self._slotFrame = self:_slot(self.height, 3)
	local outer, inner = window:_box(self._slotFrame, UDim2.fromScale(1, 1), nil, "Background")
	inner:FindFirstChildOfClass("UIGradient"):Destroy()

	self._scroller = Create("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -8, 1, -8),
		Position = UDim2.fromOffset(4, 4),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = AUTO_Y,
		ScrollBarThickness = 2,
		Parent = inner,
	})
	window:_paint(self._scroller, { ScrollBarImageColor3 = "Accent" })
	self._body = window:_label({
		Size = UDim2.new(1, -4, 0, 0),
		AutomaticSize = AUTO_Y,
		TextSize = 12,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = self._scroller,
	}, "Text")
	self._body.RichText = false

	local copy = Create("TextButton", {
		Text = "copy",
		TextSize = 11,
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(32, 14),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -6, 0, 3),
		ZIndex = 3,
		Parent = inner,
	})
	window:_paint(copy, { TextColor3 = "Placeholder", FontFace = "Font" })
	self:_connect(copy.Activated, function()
		local ok = self:Copy()
		copy.Text = ok and "copied" or "n/a"
		task.delay(1.2, function()
			copy.Text = "copy"
		end)
	end)

	self:Set(tostring(Pick(p, "", "text", "code", "value")))
	return Mount(self, self.height + (hasName and 18 or 2))
end

function Console:_render()
	self._body.Text = table.concat(self.lines, "\n")
	if self.follow then
		task.defer(function()
			local scroller = self._scroller
			local maxY = math.max(0, scroller.AbsoluteCanvasSize.Y - scroller.AbsoluteWindowSize.Y)
			scroller.CanvasPosition = Vector2.new(0, maxY)
		end)
	end
end

function Console:_push(text)
	for line in string.gmatch(tostring(text) .. "\n", "(.-)\r?\n") do
		table.insert(self.lines, line)
	end
	while #self.lines > self.maxLines do
		table.remove(self.lines, 1)
	end
end

function Console:Set(text)
	self.lines = {}
	if text ~= nil and text ~= "" then
		self:_push(text)
	end
	self:_render()
end

function Console:Append(line)
	self:_push(line == nil and "" or line)
	self:_render()
end

function Console:Clear()
	self.lines = {}
	self:_render()
end

function Console:Get()
	return table.concat(self.lines, "\n")
end

function Console:Copy()
	return SetClipboard(self:Get())
end

function Console:SetHeight(height)
	self.height = math.max(48, tonumber(height) or self.height)
	self._slotFrame.Size = UDim2.new(1, 0, 0, self.height)
end

-- Text ------------------------------------------------------------------------

local Text = ElementClass()

function Elements.Text(holder, p)
	local self = NewElement(Text, holder, p, "Text", 0)
	local window = self.window
	self.name = Pick(p, "", "name", "title")
	self.text = Pick(p, "", "text", "content", "body")

	local stack = window:_frame({
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = self.stack,
	})
	List(stack, 2)

	self._title, self._titleRow = window:_iconText(stack, {
		image = IconImage(Pick(p, nil, "icon", "image")),
		order = 1,
	})
	self._body = window:_label({
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		TextSize = 12,
		TextWrapped = true,
		LayoutOrder = 2,
		Parent = stack,
	}, "TextDim")

	self:_render()
	local estimate = 16 + math.ceil(#tostring(self.text) / 38) * 14
	return Mount(self, estimate)
end

function Text:_render()
	local window = self.window
	self._titleRow.Visible = self.name ~= nil and self.name ~= ""
	self._body.Visible = self.text ~= nil and self.text ~= ""
	window:_text(self._title, tostring(self.name or ""))
	window:_text(self._body, tostring(self.text or ""))
end

function Text:Set(text)
	if type(text) == "table" then
		local p = LowerKeys(text)
		self.name = Pick(p, self.name, "title", "name")
		self.text = Pick(p, self.text, "content", "text")
	else
		self.text = text == nil and "" or tostring(text)
	end
	self:_render()
end

function Text:SetTitle(title)
	self.name = title == nil and "" or tostring(title)
	self:_render()
end

-- Divider ---------------------------------------------------------------------

local Divider = ElementClass()

function Elements.Divider(holder, p)
	local self = NewElement(Divider, holder, p, "Divider", 0)
	local window = self.window
	self.spacing = tonumber(Pick(p, 12, "spacing")) or 12
	self.line = Pick(p, true, "line") ~= false
	self.text = tostring(Pick(p, "", "text", "name") or "")

	local slot = self:_slot(14 + self.spacing, 1)
	self._slotFrame = slot
	local middle = window:_frame({
		Size = UDim2.new(1, 0, 0, 14),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		BackgroundTransparency = 1,
		Parent = slot,
	})
	self._left = window:_frame({ AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Parent = middle }, { BackgroundColor3 = "Border" })
	self._right = window:_frame({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Parent = middle }, { BackgroundColor3 = "Border" })
	self._word = window:_label({
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextSize = 12,
		Parent = middle,
	}, "Placeholder")
	self:_connect(self._word:GetPropertyChangedSignal("TextBounds"), function()
		self:_layout()
	end)
	self:_render()
	return Mount(self, 14 + self.spacing)
end

function Divider:_layout()
	local hasText = self.text ~= ""
	local gap = hasText and (self._word.TextBounds.X / 2 + 8) or 0
	local size = UDim2.new(0.5, -gap, 0, 1)
	self._left.Size = size
	self._right.Size = size
	self._left.Visible = self.line
	self._right.Visible = self.line
end

function Divider:_render()
	self._word.Text = self.window:_t(self.text)
	self._word.Visible = self.text ~= ""
	self._slotFrame.Size = UDim2.new(1, 0, 0, self.spacing + (self.text ~= "" and 14 or 1))
	self:_layout()
end

function Divider:Set(text)
	self.text = text == nil and "" or tostring(text)
	self:_render()
end

-- Sub header ------------------------------------------------------------------

local SubHeader = ElementClass()

function Elements.SubHeader(holder, p)
	local self = NewElement(SubHeader, holder, p, "SubHeader", 18)
	self.window:_paint(self._label, { TextColor3 = "TextDim" })
	self._label.TextSize = 12
	return Mount(self, 20)
end

function SubHeader:Set(name)
	self.name = name
	self.window:_text(self._label, name)
end

-- Status row (settings tab) ------------------------------------------------------

local StatusRow = ElementClass()

function Elements.StatusRow(holder, p)
	local self = NewElement(StatusRow, holder, p, "StatusRow", 18)
	local window = self.window
	self._badge = window:_statusBadge(self.row, true)
	self._badge.frame.AnchorPoint = Vector2.new(1, 0.5)
	self._badge.frame.Position = UDim2.new(1, 0, 0.5, 0)
	self._value = self._badge.label
	self:_reserve(130)
	return Mount(self, 20)
end

function StatusRow:Set(status)
	if not status and self._public then
		status = { text = "Unknown", color = RGB(140, 140, 140) }
	end
	self.root.Visible = status ~= nil
	if not status then
		return
	end
	self._badge:Set(status)
	self.description = status.note
	self:_setDescription(status.note)
end

-- section:CreateStatus() - the live status row, anywhere you want it. pass a state to set it too
function Elements.Status(holder, p)
	local window = holder.window
	local self = Elements.StatusRow(holder, { name = Pick(p, "Status", "name", "title") })
	self._public = true
	window._statusRows = window._statusRows or {}
	table.insert(window._statusRows, self)
	local state = Pick(p, nil, "state", "status", "value")
	if state ~= nil then
		window:SetStatus(state, Pick(p, nil, "note", "description"))
	else
		self:Set(window.status)
	end
	return self
end

-- Image -----------------------------------------------------------------------

-- section:CreateImage({ image = 123 / "rbxassetid://" / "https://..." / "folder/file.png" })
local ImageElement = ElementClass()

local function ScaleTypeOf(name, default)
	local ok, value = pcall(function()
		return Enum.ScaleType[name]
	end)
	return ok and value or default
end

function Elements.Image(holder, p)
	local hasName = Pick(p, nil, "name", "title") ~= nil
	local self = NewElement(ImageElement, holder, p, "Image", hasName and 15 or 0)
	local window = self.window
	self.height = tonumber(Pick(p, 120, "height")) or 120
	local slot = self:_slot(self.height, 3)
	local _, inner = window:_box(slot, UDim2.fromScale(1, 1), nil, "Background")
	self._picture = Create("ImageLabel", {
		Name = "Picture",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -8, 1, -8),
		Position = UDim2.fromOffset(4, 4),
		ScaleType = ScaleTypeOf(tostring(Pick(p, "Fit", "scaletype", "fit")), Enum.ScaleType.Fit),
		Parent = inner,
	})
	self._state = window:_label({ Size = UDim2.fromScale(1, 1), TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center, Parent = inner }, "Placeholder")
	self:Set(Pick(p, nil, "image", "src", "url", "asset"))
	return Mount(self, self.height + (hasName and 22 or 6))
end

function ImageElement:Set(src)
	self.image = src
	local window = self.window
	self._state.Text = src and window:_t("Loading...") or ""
	ApplyImage(self._picture, src, function(id)
		self._state.Text = (id or not src) and "" or "x"
	end)
end

-- Image gallery -----------------------------------------------------------------

-- a grid of picture tiles you pick from, made for skin changers.
-- items: { "Name", { name = "Dragon Lore", image = "https://...", color = Color3 }, ... }
local Gallery = ElementClass()

local function GalleryItem(item)
	if type(item) ~= "table" then
		return { name = tostring(item) }
	end
	local i = LowerKeys(item)
	return {
		name = tostring(Pick(i, "?", "name", "title", "text")),
		image = Pick(i, nil, "image", "icon", "src", "url"),
		color = ToColor3(Pick(i, nil, "color", "rarity")),
		raw = item,
	}
end

function Elements.ImageGallery(holder, p)
	local hasName = Pick(p, nil, "name", "title") ~= nil
	local self = NewElement(Gallery, holder, p, "ImageGallery", hasName and 15 or 0)
	local window = self.window
	self.callback = Pick(p, nil, "callback")
	self.multi = Pick(p, false, "multi", "multiselect", "multipleoptions") == true
	self.columns = math.clamp(math.floor(tonumber(Pick(p, window._mobile and 2 or 3, "columns")) or 3), 1, 8)
	self.tileHeight = tonumber(Pick(p, window._mobile and 92 or 76, "tileheight")) or 76
	self.gap = 6
	self.value = {}
	self.items = {}
	self._tiles = {}
	self._filter = ""

	local items = Pick(p, {}, "items", "options", "images", "skins") or {}
	local search = Pick(p, nil, "search")
	if search == nil then
		search = #items > 12
	end
	if search then
		local boxOuter, boxInner = window:_box(self:_slot(22, 3), UDim2.fromScale(1, 1), nil, "Element")
		local box = window:_textbox({ Text = "", Size = UDim2.new(1, -12, 1, 0), Position = UDim2.fromOffset(6, 0), TextSize = 12, Parent = boxInner })
		window:_text(box, "Search...", "PlaceholderText")
		self:_connect(box:GetPropertyChangedSignal("Text"), function()
			self._filter = string.lower(box.Text)
			self:_layout()
		end)
		self._search = box
		boxOuter.Name = "Search"
	end
	self._grid = window:_frame({ Name = "Grid", Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, LayoutOrder = 4, Parent = self.stack })

	self:Refresh(items)
	local start = Pick(p, nil, "value", "default", "selected", "currentoption")
	if start ~= nil then
		self:Set(start, true)
	end
	Register(self, p)
	return Mount(self, self._grid.Size.Y.Offset + (hasName and 22 or 6) + (search and 26 or 0))
end

function Gallery:_paintTiles()
	local window = self.window
	for _, tile in ipairs(self._tiles) do
		local selected = IndexOf(self.value, tile.item.name) ~= nil
		tile.selected = selected
		window:_paint(tile.outer, { BackgroundColor3 = selected and "Accent" or (tile.hovered and "BorderLight" or "Outline") }, true)
		window:_paint(tile.label, { TextColor3 = selected and "Text" or "TextDim" })
	end
end

-- places the tiles that match the search in rows
function Gallery:_layout()
	local columns, gap, height = self.columns, self.gap, self.tileHeight
	local shown = 0
	for _, tile in ipairs(self._tiles) do
		local match = self._filter == "" or string.find(string.lower(tile.item.name), self._filter, 1, true) ~= nil
		tile.outer.Visible = match
		if match then
			local column = shown % columns
			local row = math.floor(shown / columns)
			tile.outer.Size = UDim2.new(1 / columns, -gap * (columns - 1) / columns, 0, height)
			tile.outer.Position = UDim2.new(column / columns, gap * column / columns, 0, row * (height + gap))
			shown = shown + 1
		end
	end
	local rows = math.ceil(shown / columns)
	self._grid.Size = UDim2.new(1, 0, 0, rows > 0 and (rows * height + (rows - 1) * gap) or 0)
	self.shown = shown
end

function Gallery:Refresh(items, keepSelection)
	local window = self.window
	for _, tile in ipairs(self._tiles) do
		tile.outer:Destroy()
	end
	self._tiles = {}
	self.items = {}
	for _, raw in ipairs(items or {}) do
		local item = GalleryItem(raw)
		table.insert(self.items, item)
		local outer, inner = window:_box(self._grid, UDim2.fromOffset(0, self.tileHeight), nil, "Background")
		outer.Name = item.name
		local picture = Create("ImageLabel", {
			Name = "Picture",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -8, 1, -26),
			Position = UDim2.fromOffset(4, 4),
			ScaleType = Enum.ScaleType.Fit,
			Parent = inner,
		})
		local state = window:_label({ Size = UDim2.new(1, 0, 1, -22), TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center, Parent = inner }, "Placeholder")
		local label = window:_label({
			Text = item.name,
			Size = UDim2.new(1, -8, 0, 16),
			Position = UDim2.new(0, 4, 1, -20),
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = inner,
		}, "TextDim")
		if item.color then
			window:_frame({ Name = "Rarity", Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2), BackgroundColor3 = item.color, Parent = inner })
		end
		if item.image then
			state.Text = window:_t("Loading...")
			ApplyImage(picture, item.image, function(id)
				state.Text = id and "" or "x"
			end)
		end
		local tile = { item = item, outer = outer, label = label, picture = picture }
		local hitbox = window:_hitbox(outer)
		Hover(window, hitbox, function()
			tile.hovered = true
			if not tile.selected then
				window:_paint(outer, { BackgroundColor3 = "BorderLight" })
			end
		end, function()
			tile.hovered = false
			if not tile.selected then
				window:_paint(outer, { BackgroundColor3 = "Outline" })
			end
		end, self)
		self:_connect(hitbox.Activated, function()
			if not self._locked then
				self:_pick(item.name)
			end
		end)
		table.insert(self._tiles, tile)
	end
	if not keepSelection then
		self.value = {}
	else
		local kept = {}
		for _, name in ipairs(self.value) do
			if self:GetItem(name) then
				table.insert(kept, name)
			end
		end
		self.value = kept
	end
	self:_layout()
	self:_paintTiles()
end

function Gallery:_pick(name)
	local list = CopyList(self.value)
	local index = IndexOf(list, name)
	if self.multi then
		if index then
			table.remove(list, index)
		else
			table.insert(list, name)
		end
	else
		list = index and {} or { name }
	end
	self:Set(list)
end

function Gallery:GetItem(name)
	for _, item in ipairs(self.items) do
		if item.name == name then
			return item.raw or item
		end
	end
	return nil
end

function Gallery:Set(value, skipCallback)
	local list = {}
	if type(value) == "table" then
		for _, name in ipairs(value) do
			table.insert(list, tostring(name))
		end
	elseif value ~= nil then
		list = { tostring(value) }
	end
	if not self.multi and #list > 1 then
		list = { list[1] }
	end
	local before = table.concat(self.value, "\0")
	self.value = list
	self.CurrentOption = list
	self:_paintTiles()
	if not skipCallback then
		if self.multi then
			Call(self.callback, CopyList(list))
		else
			Call(self.callback, list[1], list[1] and self:GetItem(list[1]) or nil)
		end
	end
	if table.concat(list, "\0") ~= before then
		self:_changed()
	end
end

function Gallery:_save()
	if self.multi then
		return CopyList(self.value)
	end
	return self.value[1]
end

function Gallery:_load(value)
	self:Set(value)
end

-- Link ------------------------------------------------------------------------

-- section:CreateLink({ name = "Our website", url = "https://..." })
-- underlined accent text with the site on the right. Roblox can't open a browser,
-- so clicking copies the link and says so
local LinkElement = ElementClass()

local function LinkHost(url)
	local host = string.match(tostring(url), "^%a+://([^/?#]+)") or tostring(url)
	return (string.gsub(host, "^www%.", ""))
end

function Elements.Link(holder, p)
	local self = NewElement(LinkElement, holder, p, "Link", 18)
	local window = self.window
	self.url = tostring(Pick(p, "", "url", "link", "href"))
	self.callback = Pick(p, nil, "callback", "onclick")
	if not self.name or self.name == "" then
		self.name = self.url
		window:_text(self._label, self.name)
	end
	window:_paint(self._label, { TextColor3 = "Accent" })
	self._underline = window:_frame({ Name = "Underline", Size = UDim2.fromOffset(0, 1), Position = UDim2.new(0, self._inset, 1, -2), BackgroundTransparency = 0.5, Parent = self.row }, { BackgroundColor3 = "Accent" })
	self._host = window:_label({ Text = LinkHost(self.url), Size = UDim2.new(0, 120, 1, 0), Position = UDim2.new(1, -120, 0, 0), TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Parent = self.row }, "Placeholder")
	self:_reserve(126)
	local function fitLine()
		self._underline.Size = UDim2.fromOffset(math.min(self._label.TextBounds.X, self._label.AbsoluteSize.X), 1)
	end
	self:_connect(self._label:GetPropertyChangedSignal("TextBounds"), fitLine)
	fitLine()

	local hitbox = window:_hitbox(self.row, 2)
	Hover(window, hitbox, function()
		if not self._locked then
			window:_paint(self._label, { TextColor3 = "Text" })
			self._underline.BackgroundTransparency = 0
		end
	end, function()
		window:_paint(self._label, { TextColor3 = "Accent" })
		self._underline.BackgroundTransparency = 0.5
	end, self)
	self:_connect(hitbox.Activated, function()
		if not self._locked then
			self:Open()
		end
	end)
	return Mount(self, 20)
end

function LinkElement:Open()
	local window = self.window
	local copied = SetClipboard(self.url)
	window:Toast({ title = copied and "Link copied" or "Copy this link", subtitle = self.url, duration = 2.5 })
	Call(self.callback, self.url)
	return copied
end

function LinkElement:Set(url, name)
	self.url = tostring(url or self.url)
	self._host.Text = LinkHost(self.url)
	if name then
		self.name = name
		self.window:_text(self._label, name)
	end
end

-- section:CreateDiscord({ invite = "discord.gg/abc" }) - button with the discord logo
function Elements.Discord(holder, p)
	local window = holder.window
	local invite = Pick(p, window.discord, "invite", "link", "url", "code")
	local self = Elements.Button(holder, {
		name = Pick(p, "Join our Discord", "name", "title"),
		callback = function()
			window:OpenDiscord(invite)
		end,
	})
	DiscordIcon(14, self._fill).Position = UDim2.new(0, 5, 0.5, -7)
	self.invite = invite
	return self
end

--------------------------------------------------------------------------------
-- Holders: sections (group boxes) and groups
--------------------------------------------------------------------------------

local Holder = {}
Holder.__index = Holder

local RowForbidden = {
	Input = true, Keybind = true, ColorPicker = true, Dropdown = true,
	Text = true, Divider = true, Console = true, Progress = true, SubHeader = true,
	Image = true, ImageGallery = true,
}

local function DefineCreators(target, resolve)
	local function creator(kind)
		return function(self, props)
			if type(props) == "string" then
				props = { name = props }
			end
			local holder = resolve(self)
			local p = LowerKeys(props)
			if holder.kind == "row" and RowForbidden[kind] then
				warn("[Onyx] " .. kind .. " cannot be placed in a row group")
				return nil
			end
			return Elements[kind](holder, p)
		end
	end
	target.CreateButton = creator("Button")
	target.CreateToggle = creator("Toggle")
	target.CreateSwitch = target.CreateToggle
	target.CreateSlider = creator("Slider")
	target.CreateDropdown = creator("Dropdown")
	target.CreateInput = creator("Input")
	target.CreateKeybind = creator("Keybind")
	target.CreateColorPicker = creator("ColorPicker")
	target.CreateStat = creator("Stat")
	target.CreateProgress = creator("Progress")
	target.CreateConsole = creator("Console")
	target.CreateText = creator("Text")
	target.CreateDivider = creator("Divider")
	target.CreateStatus = creator("Status")
	target.CreateDiscord = creator("Discord")
	target.CreateImage = creator("Image")
	target.CreateLink = creator("Link")
	target.CreateHyperlink = target.CreateLink
	target.CreateImageGallery = creator("ImageGallery")
	target.CreateImagePicker = target.CreateImageGallery
	target.CreateParagraph = function(self, props)
		local p = LowerKeys(props)
		return target.CreateText(self, { name = Pick(p, nil, "title", "name"), text = Pick(p, nil, "content", "text") })
	end
	target.CreateLabel = function(self, text, icon)
		if type(text) == "table" then
			return target.CreateText(self, text)
		end
		return target.CreateText(self, { text = text, icon = icon })
	end
end

DefineCreators(Holder, function(self)
	return self
end)

function Holder:_add(element, estimate)
	table.insert(self.children, element)
	element.root.LayoutOrder = #self.children
	element.root.Parent = self.content
	if self.kind == "row" then
		self:_layoutRow()
		if (#self.children - 1) % self.perRow == 0 then
			self:_grow(estimate)
		end
	else
		self:_grow(estimate + 4)
	end
end

function Holder:_grow(amount)
	self.estimate = (self.estimate or 0) + amount
	if self.parentHolder then
		self.parentHolder:_grow(amount)
	elseif self.column then
		self.column.estimate = self.column.estimate + amount
	end
end

function Holder:_layoutRow()
	local count = math.max(1, math.min(#self.children, self.perRow))
	local gap = 6
	-- -1 so rounding doesn't wrap the last cell
	for _, child in ipairs(self.children) do
		child.root.Size = UDim2.new(1 / count, -gap * (count - 1) / count - 1, 0, 0)
	end
end

function Holder:_childRemoved()
	if self.kind == "row" then
		self:_layoutRow()
	end
end

function Holder:CreateSection(props)
	local p = type(props) == "string" and { name = props } or LowerKeys(props)
	return Elements.SubHeader(self, p)
end

function Holder:CreateGroup(props)
	local p = LowerKeys(props)
	local direction = string.lower(tostring(Pick(p, "row", "direction")))
	local kind = (direction == "column" or direction == "vertical") and "column" or "row"
	local window = self.window

	local group = setmetatable({
		window = window,
		kind = kind,
		children = {},
		perRow = math.max(1, tonumber(Pick(p, 3, "perrow", "columns")) or 3),
		parentHolder = self,
		_connections = {},
	}, Holder)

	local frame = window:_frame({
		Name = "Group",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
	})
	group.root = frame
	group.content = frame
	group.holder = self
	group._onRemove = function()
		for _, child in ipairs(CopyList(group.children)) do
			child:Remove()
		end
	end
	if kind == "row" then
		List(frame, 6, Enum.FillDirection.Horizontal, { Wraps = true, VerticalAlignment = Enum.VerticalAlignment.Top })
	else
		List(frame, 6)
	end
	setmetatable(group, {
		__index = function(_, key)
			return Holder[key] or Element[key]
		end,
	})

	if self.kind == "row" then
		table.insert(self.children, group)
		frame.LayoutOrder = #self.children
		frame.Parent = self.content
		self:_layoutRow()
	else
		table.insert(self.children, group)
		frame.LayoutOrder = #self.children
		frame.Parent = self.content
	end
	return group
end

-- Section (group box) ---------------------------------------------------------

local Section = setmetatable({}, { __index = Holder })
Section.__index = Section

function Section.new(tab, column, p)
	local window = tab.window
	local self = setmetatable({
		window = window,
		tab = tab,
		kind = "box",
		children = {},
		column = column,
		holder = column,
		name = Pick(p, "", "name", "title"),
		estimate = 0,
		_connections = {},
	}, Section)

	local outer, fill = window:_rim({ Name = "Section", Size = UDim2.new(1, 0, 0, 0) }, "Panel")
	self.root = outer
	List(fill, 0)

	local header = window:_frame({ Name = "Header", Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = 1, Parent = fill })
	local inset = 8
	local image = IconImage(Pick(p, nil, "icon", "image"))
	if image then
		local icon = Create("ImageLabel", {
			Image = image,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(12, 12),
			Position = UDim2.new(0, 8, 0.5, -6),
			Parent = header,
		})
		window:_paint(icon, { ImageColor3 = "Accent" })
		inset = 24
	end
	if not image then
		-- little accent tick in front of the title
		window:_frame({ Name = "Tick", Size = UDim2.fromOffset(2, 10), Position = UDim2.new(0, 8, 0.5, -5), Parent = header }, { BackgroundColor3 = "Accent" })
		inset = 15
	end
	self._title = window:_label({ Size = UDim2.new(1, -inset, 1, 0), Position = UDim2.fromOffset(inset, 0), Parent = header }, "Text")
	window:_text(self._title, self.name)
	self._header = header

	local divider = window:_frame({ Size = UDim2.new(1, -16, 0, 1), Position = UDim2.new(0, 8, 1, -1), Parent = header }, { BackgroundColor3 = "Border" })
	window:_frame({ Name = "Underline", Size = UDim2.new(0, 28, 1, 0), Parent = divider }, { BackgroundColor3 = "Accent" })
	self._divider = divider

	local content = window:_frame({
		Name = "Content",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = fill,
	})
	Padding(content, 8, 8, 8, 8)
	List(content, 6)
	self.content = content

	if self.name == "" then
		header.Visible = false
	end

	table.insert(column.children, self)
	outer.LayoutOrder = #column.children
	outer.Parent = column.frame
	column.estimate = column.estimate + 30
	tab:_layoutColumns()
	return self
end

function Section:Set(name)
	self.name = name or ""
	self.window:_text(self._title, self.name)
	self._header.Visible = self.name ~= ""
end

function Section:Remove()
	for _, child in ipairs(CopyList(self.children)) do
		if child.Remove then
			child:Remove()
		end
	end
	local index = IndexOf(self.column.children, self)
	if index then
		table.remove(self.column.children, index)
	end
	if self.tab._current == self then
		self.tab._current = nil
	end
	self.column.estimate = math.max(0, self.column.estimate - self.estimate - 30)
	self.root:Destroy()
	self.tab:_layoutColumns()
end

Section.Destroy = Section.Remove
Section.MoveTo = Element.MoveTo
Section.MoveToTop = Element.MoveToTop
Section.MoveToBottom = Element.MoveToBottom
Section.MoveUp = Element.MoveUp
Section.MoveDown = Element.MoveDown

--------------------------------------------------------------------------------
-- Tabs
--------------------------------------------------------------------------------

local Tab = {}
Tab.__index = Tab

DefineCreators(Tab, function(self)
	return self:_holder()
end)

function Tab:_holder()
	if not self._current then
		self._current = Section.new(self, self.columns[1], { name = "" })
	end
	return self._current
end

function Tab:_layoutColumns()
	local visible = {}
	for _, column in ipairs(self.columns) do
		local used = #column.children > 0
		column.frame.Visible = used
		if used then
			table.insert(visible, column)
		end
	end
	local count = math.max(1, #visible)
	for _, column in ipairs(visible) do
		column.frame.Size = UDim2.new(1 / count, -8 * (count - 1) / count, 0, 0)
	end
end

function Tab:CreateSection(props)
	local p = type(props) == "string" and { name = props } or LowerKeys(props)
	local side = Pick(p, nil, "side", "column")
	local column
	if side ~= nil then
		local index = side
		if type(side) == "string" then
			index = string.lower(side) == "right" and 2 or 1
		end
		column = self.columns[math.clamp(tonumber(index) or 1, 1, #self.columns)]
	else
		column = self.columns[1]
		for _, candidate in ipairs(self.columns) do
			if candidate.estimate < column.estimate - 1 then
				column = candidate
			end
		end
	end
	local section = Section.new(self, column, p)
	self._current = section
	return section
end

function Tab:CreateGroup(props)
	return self:_holder():CreateGroup(props)
end

function Tab:Select(noAnimation)
	local window = self.window
	if window._activeTab and window._activeTab ~= self then
		window._activeTab:Deselect(true)
	end
	window._activeTab = self
	window:_closePopover()
	self.page.Visible = true
	self:_paintButton(true, noAnimation)
	window:_revealTab(self)
	if not noAnimation then
		self.page.Position = UDim2.fromOffset(0, 6)
		Tween(self.page, { Position = UDim2.new() }, 0.18)
	else
		self.page.Position = UDim2.new()
	end
end

function Tab:Deselect(noAnimation)
	self.page.Visible = false
	self:_paintButton(false, noAnimation)
	if self.window._activeTab == self then
		self.window._activeTab = nil
	end
end

function Tab:_paintButton(active, instant)
	local window = self.window
	window:_paint(self._buttonLabel, { TextColor3 = active and "Text" or "TextDim" }, not instant)
	if self._buttonIcon then
		window:_paint(self._buttonIcon, { ImageColor3 = active and "Accent" or "TextDim" }, not instant)
	end
	self._indicator.Visible = active
	if self._buttonBack then
		self._buttonBack.BackgroundTransparency = active and 0 or 1
	end
end

function Tab:Remove()
	local window = self.window
	local index = IndexOf(window._tabs, self)
	if index then
		table.remove(window._tabs, index)
	end
	self.button:Destroy()
	self.page:Destroy()
	window:_layoutTabs()
	if window._activeTab == self then
		window._activeTab = nil
		local nextTab = window:_firstTab()
		if nextTab then
			nextTab:Select(true)
		end
	end
end

Tab.Destroy = Tab.Remove

--------------------------------------------------------------------------------
-- Window
--------------------------------------------------------------------------------

-- Languages ---------------------------------------------------------------------

-- shown in the settings dropdown. add your own with RegisterTranslations
local Languages = {
	{ code = "en", name = "English" },
	{ code = "es", name = "Español" },
	{ code = "pt", name = "Português" },
	{ code = "fr", name = "Français" },
	{ code = "de", name = "Deutsch" },
	{ code = "ru", name = "Русский" },
	{ code = "tr", name = "Türkçe" },
	{ code = "vi", name = "Tiếng Việt" },
	{ code = "id", name = "Bahasa Indonesia" },
	{ code = "pl", name = "Polski" },
}

-- the library's own text. your translations win over these
local BuiltinTranslations = {
	es = {
		["Settings"] = "Ajustes",
		["Menu"] = "Menú",
		["Menu key"] = "Tecla del menú",
		["Theme"] = "Tema",
		["Language"] = "Idioma",
		["Info bar"] = "Barra de info",
		["FPS, ping, executor and time"] = "FPS, ping, ejecutor y hora",
		["Unload"] = "Descargar",
		["Unload interface?"] = "¿Descargar la interfaz?",
		["The menu and all of its keybinds will be removed."] = "Se quitarán el menú y todas sus teclas.",
		["Cancel"] = "Cancelar",
		["Configurations"] = "Configuraciones",
		["Name"] = "Nombre",
		["config name"] = "nombre de config",
		["Saved"] = "Guardadas",
		["Save"] = "Guardar",
		["Load"] = "Cargar",
		["Delete"] = "Borrar",
		["Refresh"] = "Actualizar",
		["Delete '{name}'?"] = "¿Borrar '{name}'?",
		["This configuration file will be removed."] = "Se borrará este archivo de configuración.",
		["Your executor does not support file functions."] = "Tu ejecutor no soporta funciones de archivos.",
		["About"] = "Info",
		["Status"] = "Estado",
		["Executor"] = "Ejecutor",
		["Enter a config name"] = "Escribe un nombre de config",
		["Save failed"] = "No se pudo guardar",
		["Loaded"] = "Cargada",
		["Nothing to load"] = "Nada que cargar",
		["Working"] = "Funciona",
		["Updating"] = "Actualizando",
		["Patched"] = "Parcheado",
		["Unknown"] = "Desconocido",
		["Interface hidden"] = "Interfaz oculta",
		["Press {key} to open it again."] = "Pulsa {key} para abrirla otra vez.",
		["Tap the {name} button to open it again."] = "Toca el botón {name} para abrirla otra vez.",
		["Key in use"] = "Tecla en uso",
		["{key} toggles the menu"] = "{key} abre y cierra el menú",
		["None"] = "Ninguno",
		["Search..."] = "Buscar...",
		["No results"] = "Sin resultados",
		["Close"] = "Cerrar",
		["OK"] = "OK",
		["Got it"] = "Entendido",
		["What's new"] = "Novedades",
		["Latest: {version}"] = "Última: {version}",
		["Notice"] = "Aviso",
		["Join our Discord"] = "Únete a nuestro Discord",
		["Join Discord"] = "Unirse a Discord",
		["Continue"] = "Continuar",
		["Invite copied"] = "Invitación copiada",
		["copied to clipboard"] = "copiado al portapapeles",
		["Join the {name} Discord"] = "Únete al Discord de {name}",
		["Get updates, presets and support. Join Discord copies the invite to your clipboard."] = "Novedades, presets y soporte. Unirse a Discord copia la invitación al portapapeles.",
		["Invite copied: {link}"] = "Invitación copiada: {link}",
		["key system"] = "sistema de claves",
		["enter key"] = "escribe la clave",
		["checking..."] = "comprobando...",
		["key accepted"] = "clave aceptada",
		["enter a key first"] = "escribe una clave primero",
		["invalid key"] = "clave no válida",
		["get key"] = "obtener clave",
		["check key"] = "comprobar clave",
		["link copied to clipboard"] = "enlace copiado al portapapeles",
		["Loading..."] = "Cargando...",
		["Ready"] = "Listo",
		["Loading images {done}/{total}"] = "Cargando imágenes {done}/{total}",
		["Authenticating..."] = "Autenticando...",
		["Loading features..."] = "Cargando funciones...",
		["ESP preview"] = "Vista previa ESP",
		["Accent colour"] = "Color de acento",
		["Link copied"] = "Enlace copiado",
		["Copy this link"] = "Copia este enlace",
		["Appearance"] = "Apariencia",
		["Interface"] = "Interfaz",
		["Rainbow top bar"] = "Barra arcoíris",
		["UI scale"] = "Escala de la interfaz",
		["Animations"] = "Animaciones",
		["Keep on screen"] = "Mantener en pantalla",
		["The menu can't be dragged off the edge"] = "El menú no se puede arrastrar fuera del borde",
		["Lock position"] = "Bloquear posición",
		["Notifications"] = "Notificaciones",
		["Center window"] = "Centrar ventana",
	},
	pt = {
		["Settings"] = "Configurações",
		["Menu"] = "Menu",
		["Menu key"] = "Tecla do menu",
		["Theme"] = "Tema",
		["Language"] = "Idioma",
		["Info bar"] = "Barra de info",
		["FPS, ping, executor and time"] = "FPS, ping, executor e hora",
		["Unload"] = "Descarregar",
		["Unload interface?"] = "Descarregar a interface?",
		["The menu and all of its keybinds will be removed."] = "O menu e todos os atalhos serão removidos.",
		["Cancel"] = "Cancelar",
		["Configurations"] = "Configs",
		["Name"] = "Nome",
		["config name"] = "nome da config",
		["Saved"] = "Salvas",
		["Save"] = "Salvar",
		["Load"] = "Carregar",
		["Delete"] = "Apagar",
		["Refresh"] = "Atualizar",
		["Delete '{name}'?"] = "Apagar '{name}'?",
		["This configuration file will be removed."] = "Este arquivo de config será apagado.",
		["Your executor does not support file functions."] = "Seu executor não suporta funções de arquivo.",
		["About"] = "Sobre",
		["Status"] = "Status",
		["Executor"] = "Executor",
		["Enter a config name"] = "Digite um nome de config",
		["Save failed"] = "Falha ao salvar",
		["Loaded"] = "Carregada",
		["Nothing to load"] = "Nada para carregar",
		["Working"] = "Funcionando",
		["Updating"] = "Atualizando",
		["Patched"] = "Patcheado",
		["Unknown"] = "Desconhecido",
		["Interface hidden"] = "Interface oculta",
		["Press {key} to open it again."] = "Aperte {key} para abrir de novo.",
		["Tap the {name} button to open it again."] = "Toque no botão {name} para abrir de novo.",
		["Key in use"] = "Tecla em uso",
		["{key} toggles the menu"] = "{key} abre e fecha o menu",
		["None"] = "Nenhum",
		["Search..."] = "Pesquisar...",
		["No results"] = "Sem resultados",
		["Close"] = "Fechar",
		["OK"] = "OK",
		["Got it"] = "Entendi",
		["What's new"] = "Novidades",
		["Latest: {version}"] = "Última: {version}",
		["Notice"] = "Aviso",
		["Join our Discord"] = "Entre no nosso Discord",
		["Join Discord"] = "Entrar no Discord",
		["Continue"] = "Continuar",
		["Invite copied"] = "Convite copiado",
		["copied to clipboard"] = "copiado para a área de transferência",
		["Join the {name} Discord"] = "Entre no Discord do {name}",
		["Get updates, presets and support. Join Discord copies the invite to your clipboard."] = "Novidades, presets e suporte. Entrar no Discord copia o convite.",
		["Invite copied: {link}"] = "Convite copiado: {link}",
		["key system"] = "sistema de key",
		["enter key"] = "digite a key",
		["checking..."] = "verificando...",
		["key accepted"] = "key aceita",
		["enter a key first"] = "digite uma key primeiro",
		["invalid key"] = "key inválida",
		["get key"] = "pegar key",
		["check key"] = "verificar key",
		["link copied to clipboard"] = "link copiado",
		["Loading..."] = "Carregando...",
		["Ready"] = "Pronto",
		["Loading images {done}/{total}"] = "Carregando imagens {done}/{total}",
		["Authenticating..."] = "Autenticando...",
		["Loading features..."] = "Carregando funções...",
		["ESP preview"] = "Prévia do ESP",
		["Accent colour"] = "Cor de destaque",
		["Link copied"] = "Link copiado",
		["Copy this link"] = "Copie este link",
		["Appearance"] = "Aparência",
		["Interface"] = "Interface",
		["Rainbow top bar"] = "Barra arco-íris",
		["UI scale"] = "Escala da interface",
		["Animations"] = "Animações",
		["Keep on screen"] = "Manter na tela",
		["The menu can't be dragged off the edge"] = "O menu não pode ser arrastado para fora da borda",
		["Lock position"] = "Travar posição",
		["Notifications"] = "Notificações",
		["Center window"] = "Centralizar janela",
	},
	fr = {
		["Settings"] = "Paramètres",
		["Menu"] = "Menu",
		["Menu key"] = "Touche du menu",
		["Theme"] = "Thème",
		["Language"] = "Langue",
		["Info bar"] = "Barre d'infos",
		["FPS, ping, executor and time"] = "FPS, ping, exécuteur et heure",
		["Unload"] = "Décharger",
		["Unload interface?"] = "Décharger l'interface ?",
		["The menu and all of its keybinds will be removed."] = "Le menu et tous ses raccourcis seront supprimés.",
		["Cancel"] = "Annuler",
		["Configurations"] = "Configurations",
		["Name"] = "Nom",
		["config name"] = "nom de la config",
		["Saved"] = "Enregistrées",
		["Save"] = "Enregistrer",
		["Load"] = "Charger",
		["Delete"] = "Supprimer",
		["Refresh"] = "Actualiser",
		["Delete '{name}'?"] = "Supprimer '{name}' ?",
		["This configuration file will be removed."] = "Ce fichier de configuration sera supprimé.",
		["Your executor does not support file functions."] = "Ton exécuteur ne gère pas les fichiers.",
		["About"] = "À propos",
		["Status"] = "Statut",
		["Executor"] = "Exécuteur",
		["Enter a config name"] = "Entre un nom de config",
		["Save failed"] = "Échec de l'enregistrement",
		["Loaded"] = "Chargée",
		["Nothing to load"] = "Rien à charger",
		["Working"] = "Fonctionne",
		["Updating"] = "Mise à jour",
		["Patched"] = "Patché",
		["Unknown"] = "Inconnu",
		["Interface hidden"] = "Interface masquée",
		["Press {key} to open it again."] = "Appuie sur {key} pour la rouvrir.",
		["Tap the {name} button to open it again."] = "Touche le bouton {name} pour la rouvrir.",
		["Key in use"] = "Touche déjà utilisée",
		["{key} toggles the menu"] = "{key} ouvre et ferme le menu",
		["None"] = "Aucun",
		["Search..."] = "Rechercher...",
		["No results"] = "Aucun résultat",
		["Close"] = "Fermer",
		["OK"] = "OK",
		["Got it"] = "Compris",
		["What's new"] = "Nouveautés",
		["Latest: {version}"] = "Dernière : {version}",
		["Notice"] = "Info",
		["Join our Discord"] = "Rejoins notre Discord",
		["Join Discord"] = "Rejoindre Discord",
		["Continue"] = "Continuer",
		["Invite copied"] = "Invitation copiée",
		["copied to clipboard"] = "copié dans le presse-papiers",
		["Join the {name} Discord"] = "Rejoins le Discord de {name}",
		["Get updates, presets and support. Join Discord copies the invite to your clipboard."] = "Mises à jour, presets et support. Rejoindre Discord copie l'invitation.",
		["Invite copied: {link}"] = "Invitation copiée : {link}",
		["key system"] = "système de clé",
		["enter key"] = "entre la clé",
		["checking..."] = "vérification...",
		["key accepted"] = "clé acceptée",
		["enter a key first"] = "entre d'abord une clé",
		["invalid key"] = "clé invalide",
		["get key"] = "obtenir une clé",
		["check key"] = "vérifier la clé",
		["link copied to clipboard"] = "lien copié",
		["Loading..."] = "Chargement...",
		["Ready"] = "Prêt",
		["Loading images {done}/{total}"] = "Chargement des images {done}/{total}",
		["Authenticating..."] = "Authentification...",
		["Loading features..."] = "Chargement des fonctions...",
		["ESP preview"] = "Aperçu ESP",
		["Accent colour"] = "Couleur d'accent",
		["Link copied"] = "Lien copié",
		["Copy this link"] = "Copie ce lien",
		["Appearance"] = "Apparence",
		["Interface"] = "Interface",
		["Rainbow top bar"] = "Barre arc-en-ciel",
		["UI scale"] = "Taille de l'interface",
		["Animations"] = "Animations",
		["Keep on screen"] = "Garder à l'écran",
		["The menu can't be dragged off the edge"] = "Le menu ne peut pas sortir de l'écran",
		["Lock position"] = "Verrouiller la position",
		["Notifications"] = "Notifications",
		["Center window"] = "Centrer la fenêtre",
	},
	de = {
		["Settings"] = "Einstellungen",
		["Menu"] = "Menü",
		["Menu key"] = "Menütaste",
		["Theme"] = "Design",
		["Language"] = "Sprache",
		["Info bar"] = "Infoleiste",
		["FPS, ping, executor and time"] = "FPS, Ping, Executor und Uhrzeit",
		["Unload"] = "Entladen",
		["Unload interface?"] = "Oberfläche entladen?",
		["The menu and all of its keybinds will be removed."] = "Das Menü und alle Tastenbelegungen werden entfernt.",
		["Cancel"] = "Abbrechen",
		["Configurations"] = "Konfigurationen",
		["Name"] = "Name",
		["config name"] = "Config-Name",
		["Saved"] = "Gespeichert",
		["Save"] = "Speichern",
		["Load"] = "Laden",
		["Delete"] = "Löschen",
		["Refresh"] = "Aktualisieren",
		["Delete '{name}'?"] = "'{name}' löschen?",
		["This configuration file will be removed."] = "Diese Konfigurationsdatei wird gelöscht.",
		["Your executor does not support file functions."] = "Dein Executor unterstützt keine Dateifunktionen.",
		["About"] = "Info",
		["Status"] = "Status",
		["Executor"] = "Executor",
		["Enter a config name"] = "Gib einen Config-Namen ein",
		["Save failed"] = "Speichern fehlgeschlagen",
		["Loaded"] = "Geladen",
		["Nothing to load"] = "Nichts zu laden",
		["Working"] = "Funktioniert",
		["Updating"] = "Wird aktualisiert",
		["Patched"] = "Gepatcht",
		["Unknown"] = "Unbekannt",
		["Interface hidden"] = "Oberfläche versteckt",
		["Press {key} to open it again."] = "Drücke {key}, um sie wieder zu öffnen.",
		["Tap the {name} button to open it again."] = "Tippe auf {name}, um sie wieder zu öffnen.",
		["Key in use"] = "Taste belegt",
		["{key} toggles the menu"] = "{key} öffnet und schließt das Menü",
		["None"] = "Keine",
		["Search..."] = "Suchen...",
		["No results"] = "Keine Ergebnisse",
		["Close"] = "Schließen",
		["OK"] = "OK",
		["Got it"] = "Verstanden",
		["What's new"] = "Neuigkeiten",
		["Latest: {version}"] = "Neueste: {version}",
		["Notice"] = "Hinweis",
		["Join our Discord"] = "Tritt unserem Discord bei",
		["Join Discord"] = "Discord beitreten",
		["Continue"] = "Weiter",
		["Invite copied"] = "Einladung kopiert",
		["copied to clipboard"] = "in die Zwischenablage kopiert",
		["Join the {name} Discord"] = "Tritt dem {name} Discord bei",
		["Get updates, presets and support. Join Discord copies the invite to your clipboard."] = "Updates, Presets und Support. Discord beitreten kopiert die Einladung.",
		["Invite copied: {link}"] = "Einladung kopiert: {link}",
		["key system"] = "Key-System",
		["enter key"] = "Key eingeben",
		["checking..."] = "prüfe...",
		["key accepted"] = "Key akzeptiert",
		["enter a key first"] = "gib zuerst einen Key ein",
		["invalid key"] = "ungültiger Key",
		["get key"] = "Key holen",
		["check key"] = "Key prüfen",
		["link copied to clipboard"] = "Link kopiert",
		["Loading..."] = "Lädt...",
		["Ready"] = "Fertig",
		["Loading images {done}/{total}"] = "Lade Bilder {done}/{total}",
		["Authenticating..."] = "Authentifiziere...",
		["Loading features..."] = "Lade Funktionen...",
		["ESP preview"] = "ESP-Vorschau",
		["Accent colour"] = "Akzentfarbe",
		["Link copied"] = "Link kopiert",
		["Copy this link"] = "Kopier diesen Link",
		["Appearance"] = "Aussehen",
		["Interface"] = "Oberfläche",
		["Rainbow top bar"] = "Regenbogen-Leiste",
		["UI scale"] = "UI-Größe",
		["Animations"] = "Animationen",
		["Keep on screen"] = "Im Bildschirm halten",
		["The menu can't be dragged off the edge"] = "Das Menü kann nicht aus dem Bild gezogen werden",
		["Lock position"] = "Position sperren",
		["Notifications"] = "Benachrichtigungen",
		["Center window"] = "Fenster zentrieren",
	},
	ru = {
		["Settings"] = "Настройки",
		["Menu"] = "Меню",
		["Menu key"] = "Клавиша меню",
		["Theme"] = "Тема",
		["Language"] = "Язык",
		["Info bar"] = "Инфо-панель",
		["FPS, ping, executor and time"] = "FPS, пинг, экзекутор и время",
		["Unload"] = "Выгрузить",
		["Unload interface?"] = "Выгрузить интерфейс?",
		["The menu and all of its keybinds will be removed."] = "Меню и все его бинды будут удалены.",
		["Cancel"] = "Отмена",
		["Configurations"] = "Конфиги",
		["Name"] = "Название",
		["config name"] = "название конфига",
		["Saved"] = "Сохранённые",
		["Save"] = "Сохранить",
		["Load"] = "Загрузить",
		["Delete"] = "Удалить",
		["Refresh"] = "Обновить",
		["Delete '{name}'?"] = "Удалить '{name}'?",
		["This configuration file will be removed."] = "Этот файл конфига будет удалён.",
		["Your executor does not support file functions."] = "Твой экзекутор не поддерживает работу с файлами.",
		["About"] = "О скрипте",
		["Status"] = "Статус",
		["Executor"] = "Экзекутор",
		["Enter a config name"] = "Введи название конфига",
		["Save failed"] = "Не удалось сохранить",
		["Loaded"] = "Загружено",
		["Nothing to load"] = "Нечего загружать",
		["Working"] = "Работает",
		["Updating"] = "Обновляется",
		["Patched"] = "Пофикшен",
		["Unknown"] = "Неизвестно",
		["Interface hidden"] = "Интерфейс скрыт",
		["Press {key} to open it again."] = "Нажми {key}, чтобы открыть снова.",
		["Tap the {name} button to open it again."] = "Нажми кнопку {name}, чтобы открыть снова.",
		["Key in use"] = "Клавиша занята",
		["{key} toggles the menu"] = "{key} открывает и закрывает меню",
		["None"] = "Нет",
		["Search..."] = "Поиск...",
		["No results"] = "Ничего не найдено",
		["Close"] = "Закрыть",
		["OK"] = "ОК",
		["Got it"] = "Понятно",
		["What's new"] = "Что нового",
		["Latest: {version}"] = "Последняя: {version}",
		["Notice"] = "Уведомление",
		["Join our Discord"] = "Наш Discord",
		["Join Discord"] = "Зайти в Discord",
		["Continue"] = "Продолжить",
		["Invite copied"] = "Приглашение скопировано",
		["copied to clipboard"] = "скопировано в буфер обмена",
		["Join the {name} Discord"] = "Заходи в Discord {name}",
		["Get updates, presets and support. Join Discord copies the invite to your clipboard."] = "Обновления, пресеты и поддержка. Кнопка «Зайти в Discord» копирует приглашение.",
		["Invite copied: {link}"] = "Приглашение скопировано: {link}",
		["key system"] = "система ключей",
		["enter key"] = "введи ключ",
		["checking..."] = "проверка...",
		["key accepted"] = "ключ принят",
		["enter a key first"] = "сначала введи ключ",
		["invalid key"] = "неверный ключ",
		["get key"] = "получить ключ",
		["check key"] = "проверить ключ",
		["link copied to clipboard"] = "ссылка скопирована",
		["Loading..."] = "Загрузка...",
		["Ready"] = "Готово",
		["Loading images {done}/{total}"] = "Загрузка картинок {done}/{total}",
		["Authenticating..."] = "Аутентификация...",
		["Loading features..."] = "Загрузка функций...",
		["ESP preview"] = "Превью ESP",
		["Accent colour"] = "Цвет акцента",
		["Link copied"] = "Ссылка скопирована",
		["Copy this link"] = "Скопируй эту ссылку",
		["Appearance"] = "Внешний вид",
		["Interface"] = "Интерфейс",
		["Rainbow top bar"] = "Радужная полоса",
		["UI scale"] = "Масштаб интерфейса",
		["Animations"] = "Анимации",
		["Keep on screen"] = "Не выходить за экран",
		["The menu can't be dragged off the edge"] = "Меню нельзя утащить за край экрана",
		["Lock position"] = "Закрепить позицию",
		["Notifications"] = "Уведомления",
		["Center window"] = "По центру",
	},
	tr = {
		["Settings"] = "Ayarlar",
		["Menu"] = "Menü",
		["Menu key"] = "Menü tuşu",
		["Theme"] = "Tema",
		["Language"] = "Dil",
		["Info bar"] = "Bilgi çubuğu",
		["FPS, ping, executor and time"] = "FPS, ping, executor ve saat",
		["Unload"] = "Kaldır",
		["Unload interface?"] = "Arayüz kaldırılsın mı?",
		["The menu and all of its keybinds will be removed."] = "Menü ve tüm tuş atamaları kaldırılacak.",
		["Cancel"] = "İptal",
		["Configurations"] = "Ayar dosyaları",
		["Name"] = "Ad",
		["config name"] = "config adı",
		["Saved"] = "Kayıtlı",
		["Save"] = "Kaydet",
		["Load"] = "Yükle",
		["Delete"] = "Sil",
		["Refresh"] = "Yenile",
		["Delete '{name}'?"] = "'{name}' silinsin mi?",
		["This configuration file will be removed."] = "Bu config dosyası silinecek.",
		["Your executor does not support file functions."] = "Executor'ın dosya fonksiyonlarını desteklemiyor.",
		["About"] = "Hakkında",
		["Status"] = "Durum",
		["Executor"] = "Executor",
		["Enter a config name"] = "Bir config adı gir",
		["Save failed"] = "Kaydedilemedi",
		["Loaded"] = "Yüklendi",
		["Nothing to load"] = "Yüklenecek bir şey yok",
		["Working"] = "Çalışıyor",
		["Updating"] = "Güncelleniyor",
		["Patched"] = "Patchlendi",
		["Unknown"] = "Bilinmiyor",
		["Interface hidden"] = "Arayüz gizlendi",
		["Press {key} to open it again."] = "Tekrar açmak için {key} tuşuna bas.",
		["Tap the {name} button to open it again."] = "Tekrar açmak için {name} butonuna dokun.",
		["Key in use"] = "Tuş kullanımda",
		["{key} toggles the menu"] = "{key} menüyü açıp kapatır",
		["None"] = "Yok",
		["Search..."] = "Ara...",
		["No results"] = "Sonuç yok",
		["Close"] = "Kapat",
		["OK"] = "Tamam",
		["Got it"] = "Anladım",
		["What's new"] = "Yenilikler",
		["Latest: {version}"] = "Son sürüm: {version}",
		["Notice"] = "Duyuru",
		["Join our Discord"] = "Discord'umuza katıl",
		["Join Discord"] = "Discord'a katıl",
		["Continue"] = "Devam",
		["Invite copied"] = "Davet kopyalandı",
		["copied to clipboard"] = "panoya kopyalandı",
		["Join the {name} Discord"] = "{name} Discord'una katıl",
		["Get updates, presets and support. Join Discord copies the invite to your clipboard."] = "Güncellemeler, presetler ve destek. Discord'a katıl butonu daveti panoya kopyalar.",
		["Invite copied: {link}"] = "Davet kopyalandı: {link}",
		["key system"] = "key sistemi",
		["enter key"] = "key gir",
		["checking..."] = "kontrol ediliyor...",
		["key accepted"] = "key kabul edildi",
		["enter a key first"] = "önce bir key gir",
		["invalid key"] = "geçersiz key",
		["get key"] = "key al",
		["check key"] = "key kontrol et",
		["link copied to clipboard"] = "link kopyalandı",
		["Loading..."] = "Yükleniyor...",
		["Ready"] = "Hazır",
		["Loading images {done}/{total}"] = "Resimler yükleniyor {done}/{total}",
		["Authenticating..."] = "Doğrulanıyor...",
		["Loading features..."] = "Özellikler yükleniyor...",
		["ESP preview"] = "ESP önizleme",
		["Accent colour"] = "Vurgu rengi",
		["Link copied"] = "Link kopyalandı",
		["Copy this link"] = "Bu linki kopyala",
		["Appearance"] = "Görünüm",
		["Interface"] = "Arayüz",
		["Rainbow top bar"] = "Gökkuşağı çubuğu",
		["UI scale"] = "Arayüz boyutu",
		["Animations"] = "Animasyonlar",
		["Keep on screen"] = "Ekranda tut",
		["The menu can't be dragged off the edge"] = "Menü ekranın dışına sürüklenemez",
		["Lock position"] = "Konumu kilitle",
		["Notifications"] = "Bildirimler",
		["Center window"] = "Pencereyi ortala",
	},
	vi = {
		["Settings"] = "Cài đặt",
		["Menu"] = "Menu",
		["Menu key"] = "Phím menu",
		["Theme"] = "Giao diện",
		["Language"] = "Ngôn ngữ",
		["Info bar"] = "Thanh thông tin",
		["FPS, ping, executor and time"] = "FPS, ping, executor và giờ",
		["Unload"] = "Gỡ",
		["Unload interface?"] = "Gỡ giao diện?",
		["The menu and all of its keybinds will be removed."] = "Menu và tất cả phím tắt sẽ bị xóa.",
		["Cancel"] = "Hủy",
		["Configurations"] = "Cấu hình",
		["Name"] = "Tên",
		["config name"] = "tên cấu hình",
		["Saved"] = "Đã lưu",
		["Save"] = "Lưu",
		["Load"] = "Tải",
		["Delete"] = "Xóa",
		["Refresh"] = "Làm mới",
		["Delete '{name}'?"] = "Xóa '{name}'?",
		["This configuration file will be removed."] = "Tệp cấu hình này sẽ bị xóa.",
		["Your executor does not support file functions."] = "Executor của bạn không hỗ trợ hàm tệp.",
		["About"] = "Thông tin",
		["Status"] = "Trạng thái",
		["Executor"] = "Executor",
		["Enter a config name"] = "Nhập tên cấu hình",
		["Save failed"] = "Lưu thất bại",
		["Loaded"] = "Đã tải",
		["Nothing to load"] = "Không có gì để tải",
		["Working"] = "Hoạt động",
		["Updating"] = "Đang cập nhật",
		["Patched"] = "Đã bị vá",
		["Unknown"] = "Không rõ",
		["Interface hidden"] = "Đã ẩn giao diện",
		["Press {key} to open it again."] = "Nhấn {key} để mở lại.",
		["Tap the {name} button to open it again."] = "Chạm nút {name} để mở lại.",
		["Key in use"] = "Phím đã dùng",
		["{key} toggles the menu"] = "{key} bật/tắt menu",
		["None"] = "Không",
		["Search..."] = "Tìm...",
		["No results"] = "Không có kết quả",
		["Close"] = "Đóng",
		["OK"] = "OK",
		["Got it"] = "Đã hiểu",
		["What's new"] = "Có gì mới",
		["Latest: {version}"] = "Mới nhất: {version}",
		["Notice"] = "Thông báo",
		["Join our Discord"] = "Vào Discord của chúng tôi",
		["Join Discord"] = "Vào Discord",
		["Continue"] = "Tiếp tục",
		["Invite copied"] = "Đã sao chép lời mời",
		["copied to clipboard"] = "đã sao chép",
		["Join the {name} Discord"] = "Vào Discord {name}",
		["Get updates, presets and support. Join Discord copies the invite to your clipboard."] = "Cập nhật, preset và hỗ trợ. Nút Vào Discord sẽ sao chép lời mời.",
		["Invite copied: {link}"] = "Đã sao chép lời mời: {link}",
		["key system"] = "hệ thống key",
		["enter key"] = "nhập key",
		["checking..."] = "đang kiểm tra...",
		["key accepted"] = "key hợp lệ",
		["enter a key first"] = "hãy nhập key trước",
		["invalid key"] = "key không hợp lệ",
		["get key"] = "lấy key",
		["check key"] = "kiểm tra key",
		["link copied to clipboard"] = "đã sao chép link",
		["Loading..."] = "Đang tải...",
		["Ready"] = "Xong",
		["Loading images {done}/{total}"] = "Đang tải ảnh {done}/{total}",
		["Authenticating..."] = "Đang xác thực...",
		["Loading features..."] = "Đang tải tính năng...",
		["ESP preview"] = "Xem trước ESP",
		["Accent colour"] = "Màu nhấn",
		["Link copied"] = "Đã sao chép link",
		["Copy this link"] = "Sao chép link này",
		["Appearance"] = "Giao diện",
		["Interface"] = "Tương tác",
		["Rainbow top bar"] = "Thanh cầu vồng",
		["UI scale"] = "Tỉ lệ giao diện",
		["Animations"] = "Hiệu ứng",
		["Keep on screen"] = "Giữ trong màn hình",
		["The menu can't be dragged off the edge"] = "Không thể kéo menu ra khỏi màn hình",
		["Lock position"] = "Khóa vị trí",
		["Notifications"] = "Thông báo",
		["Center window"] = "Căn giữa cửa sổ",
	},
	id = {
		["Settings"] = "Pengaturan",
		["Menu"] = "Menu",
		["Menu key"] = "Tombol menu",
		["Theme"] = "Tema",
		["Language"] = "Bahasa",
		["Info bar"] = "Bar info",
		["FPS, ping, executor and time"] = "FPS, ping, executor dan waktu",
		["Unload"] = "Unload",
		["Unload interface?"] = "Unload antarmuka?",
		["The menu and all of its keybinds will be removed."] = "Menu dan semua keybind-nya akan dihapus.",
		["Cancel"] = "Batal",
		["Configurations"] = "Konfigurasi",
		["Name"] = "Nama",
		["config name"] = "nama config",
		["Saved"] = "Tersimpan",
		["Save"] = "Simpan",
		["Load"] = "Muat",
		["Delete"] = "Hapus",
		["Refresh"] = "Segarkan",
		["Delete '{name}'?"] = "Hapus '{name}'?",
		["This configuration file will be removed."] = "File konfigurasi ini akan dihapus.",
		["Your executor does not support file functions."] = "Executor kamu tidak mendukung fungsi file.",
		["About"] = "Tentang",
		["Status"] = "Status",
		["Executor"] = "Executor",
		["Enter a config name"] = "Masukkan nama config",
		["Save failed"] = "Gagal menyimpan",
		["Loaded"] = "Dimuat",
		["Nothing to load"] = "Tidak ada yang dimuat",
		["Working"] = "Berfungsi",
		["Updating"] = "Sedang diperbarui",
		["Patched"] = "Kena patch",
		["Unknown"] = "Tidak diketahui",
		["Interface hidden"] = "Antarmuka disembunyikan",
		["Press {key} to open it again."] = "Tekan {key} untuk membukanya lagi.",
		["Tap the {name} button to open it again."] = "Ketuk tombol {name} untuk membukanya lagi.",
		["Key in use"] = "Tombol sudah dipakai",
		["{key} toggles the menu"] = "{key} membuka dan menutup menu",
		["None"] = "Tidak ada",
		["Search..."] = "Cari...",
		["No results"] = "Tidak ada hasil",
		["Close"] = "Tutup",
		["OK"] = "OK",
		["Got it"] = "Oke",
		["What's new"] = "Yang baru",
		["Latest: {version}"] = "Terbaru: {version}",
		["Notice"] = "Pemberitahuan",
		["Join our Discord"] = "Gabung Discord kami",
		["Join Discord"] = "Gabung Discord",
		["Continue"] = "Lanjut",
		["Invite copied"] = "Undangan disalin",
		["copied to clipboard"] = "disalin ke clipboard",
		["Join the {name} Discord"] = "Gabung Discord {name}",
		["Get updates, presets and support. Join Discord copies the invite to your clipboard."] = "Update, preset dan bantuan. Tombol Gabung Discord menyalin undangan.",
		["Invite copied: {link}"] = "Undangan disalin: {link}",
		["key system"] = "sistem key",
		["enter key"] = "masukkan key",
		["checking..."] = "memeriksa...",
		["key accepted"] = "key diterima",
		["enter a key first"] = "masukkan key dulu",
		["invalid key"] = "key tidak valid",
		["get key"] = "ambil key",
		["check key"] = "cek key",
		["link copied to clipboard"] = "link disalin",
		["Loading..."] = "Memuat...",
		["Ready"] = "Siap",
		["Loading images {done}/{total}"] = "Memuat gambar {done}/{total}",
		["Authenticating..."] = "Mengautentikasi...",
		["Loading features..."] = "Memuat fitur...",
		["ESP preview"] = "Pratinjau ESP",
		["Accent colour"] = "Warna aksen",
		["Link copied"] = "Link disalin",
		["Copy this link"] = "Salin link ini",
		["Appearance"] = "Tampilan",
		["Interface"] = "Antarmuka",
		["Rainbow top bar"] = "Bar pelangi",
		["UI scale"] = "Skala UI",
		["Animations"] = "Animasi",
		["Keep on screen"] = "Tetap di layar",
		["The menu can't be dragged off the edge"] = "Menu tidak bisa diseret keluar layar",
		["Lock position"] = "Kunci posisi",
		["Notifications"] = "Notifikasi",
		["Center window"] = "Tengahkan jendela",
	},
	pl = {
		["Settings"] = "Ustawienia",
		["Menu"] = "Menu",
		["Menu key"] = "Klawisz menu",
		["Theme"] = "Motyw",
		["Language"] = "Język",
		["Info bar"] = "Pasek info",
		["FPS, ping, executor and time"] = "FPS, ping, executor i godzina",
		["Unload"] = "Wyładuj",
		["Unload interface?"] = "Wyładować interfejs?",
		["The menu and all of its keybinds will be removed."] = "Menu i wszystkie jego skróty zostaną usunięte.",
		["Cancel"] = "Anuluj",
		["Configurations"] = "Konfiguracje",
		["Name"] = "Nazwa",
		["config name"] = "nazwa configu",
		["Saved"] = "Zapisane",
		["Save"] = "Zapisz",
		["Load"] = "Wczytaj",
		["Delete"] = "Usuń",
		["Refresh"] = "Odśwież",
		["Delete '{name}'?"] = "Usunąć '{name}'?",
		["This configuration file will be removed."] = "Ten plik konfiguracji zostanie usunięty.",
		["Your executor does not support file functions."] = "Twój executor nie obsługuje funkcji plików.",
		["About"] = "Informacje",
		["Status"] = "Status",
		["Executor"] = "Executor",
		["Enter a config name"] = "Wpisz nazwę configu",
		["Save failed"] = "Nie udało się zapisać",
		["Loaded"] = "Wczytano",
		["Nothing to load"] = "Nie ma czego wczytać",
		["Working"] = "Działa",
		["Updating"] = "Aktualizacja",
		["Patched"] = "Spatchowany",
		["Unknown"] = "Nieznany",
		["Interface hidden"] = "Interfejs ukryty",
		["Press {key} to open it again."] = "Naciśnij {key}, aby otworzyć ponownie.",
		["Tap the {name} button to open it again."] = "Dotknij przycisku {name}, aby otworzyć ponownie.",
		["Key in use"] = "Klawisz zajęty",
		["{key} toggles the menu"] = "{key} otwiera i zamyka menu",
		["None"] = "Brak",
		["Search..."] = "Szukaj...",
		["No results"] = "Brak wyników",
		["Close"] = "Zamknij",
		["OK"] = "OK",
		["Got it"] = "Rozumiem",
		["What's new"] = "Co nowego",
		["Latest: {version}"] = "Najnowsza: {version}",
		["Notice"] = "Ogłoszenie",
		["Join our Discord"] = "Dołącz do naszego Discorda",
		["Join Discord"] = "Dołącz do Discorda",
		["Continue"] = "Dalej",
		["Invite copied"] = "Skopiowano zaproszenie",
		["copied to clipboard"] = "skopiowano do schowka",
		["Join the {name} Discord"] = "Dołącz do Discorda {name}",
		["Get updates, presets and support. Join Discord copies the invite to your clipboard."] = "Aktualizacje, presety i pomoc. Przycisk Dołącz kopiuje zaproszenie.",
		["Invite copied: {link}"] = "Skopiowano zaproszenie: {link}",
		["key system"] = "system kluczy",
		["enter key"] = "wpisz klucz",
		["checking..."] = "sprawdzanie...",
		["key accepted"] = "klucz zaakceptowany",
		["enter a key first"] = "najpierw wpisz klucz",
		["invalid key"] = "nieprawidłowy klucz",
		["get key"] = "zdobądź klucz",
		["check key"] = "sprawdź klucz",
		["link copied to clipboard"] = "skopiowano link",
		["Loading..."] = "Ładowanie...",
		["Ready"] = "Gotowe",
		["Loading images {done}/{total}"] = "Ładowanie obrazków {done}/{total}",
		["Authenticating..."] = "Uwierzytelnianie...",
		["Loading features..."] = "Ładowanie funkcji...",
		["ESP preview"] = "Podgląd ESP",
		["Accent colour"] = "Kolor akcentu",
		["Link copied"] = "Skopiowano link",
		["Copy this link"] = "Skopiuj ten link",
		["Appearance"] = "Wygląd",
		["Interface"] = "Interfejs",
		["Rainbow top bar"] = "Tęczowy pasek",
		["UI scale"] = "Skala interfejsu",
		["Animations"] = "Animacje",
		["Keep on screen"] = "Trzymaj na ekranie",
		["The menu can't be dragged off the edge"] = "Menu nie wyjedzie poza ekran",
		["Lock position"] = "Zablokuj pozycję",
		["Notifications"] = "Powiadomienia",
		["Center window"] = "Wyśrodkuj okno",
	},
}





local Window = {}
Window.__index = Window

local HEADER_HEIGHT = 30
local TABSTRIP_HEIGHT = 24
local RAIL_WIDTH = 150

-- Theme painting ---------------------------------------------------------------

function Window:_resolve(token)
	if type(token) == "function" then
		return token(self.Theme)
	end
	return self.Theme[token]
end

function Window:_paint(instance, map, animate)
	local entry = self._themed[instance]
	if not entry then
		entry = {}
		self._themed[instance] = entry
	end
	local goals
	for property, token in pairs(map) do
		entry[property] = token
		local value = self:_resolve(token)
		if animate and typeof(value) == "Color3" then
			goals = goals or {}
			goals[property] = value
		else
			instance[property] = value
		end
	end
	if goals then
		Tween(instance, goals, 0.15)
	end
	return instance
end

function Window:_t(raw)
	if raw == nil then
		return ""
	end
	raw = tostring(raw)
	if type(self._translator) == "function" then
		local ok, result = pcall(self._translator, raw, self.locale)
		if ok and type(result) == "string" then
			return result
		end
	end
	local locale = string.lower(tostring(self.locale or ""))
	local tables = self._translations
	local exact = tables[locale]
	if exact and exact[raw] then
		return exact[raw]
	end
	local baseCode = string.match(locale, "^(%a+)") or ""
	local base = tables[baseCode]
	if base and base[raw] then
		return base[raw]
	end
	local builtin = BuiltinTranslations[locale] or BuiltinTranslations[baseCode]
	if builtin and builtin[raw] then
		return builtin[raw]
	end
	return raw
end

-- translate, then fill in {name} style blanks
function Window:_tf(raw, vars)
	local text = self:_t(raw)
	for key, value in pairs(vars or {}) do
		text = string.gsub(text, "{" .. key .. "}", (string.gsub(tostring(value), "%%", "%%%%")))
	end
	return text
end

function Window:_text(instance, raw, property)
	property = property or "Text"
	local entry = self._texts[instance]
	if not entry then
		entry = {}
		self._texts[instance] = entry
	end
	entry[property] = raw
	instance[property] = self:_t(raw)
end

-- Instance builders -------------------------------------------------------------

function Window:_frame(props, map)
	local frame = Create("Frame", props)
	frame.BorderSizePixel = 0
	if map then
		self:_paint(frame, map)
	end
	return frame
end

function Window:_label(props, colorToken)
	local label = Create("TextLabel", props)
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	if props.TextXAlignment == nil then
		label.TextXAlignment = Enum.TextXAlignment.Left
	end
	if props.TextSize == nil then
		label.TextSize = 13
	end
	if props.Text == nil then
		label.Text = ""
	end
	self:_paint(label, { TextColor3 = colorToken or "Text", FontFace = "Font" })
	return label
end

function Window:_textbox(props)
	local box = Create("TextBox", props)
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	box.ClearTextOnFocus = false
	box.TextXAlignment = Enum.TextXAlignment.Left
	if props.TextSize == nil then
		box.TextSize = 13
	end
	self:_paint(box, { TextColor3 = "Text", PlaceholderColor3 = "Placeholder", FontFace = "Font" })
	return box
end

function Window:_iconText(parent, options)
	local row = self:_frame({
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		LayoutOrder = options.order or 0,
		Parent = parent,
	})
	local inset = 0
	if options.image then
		Create("ImageLabel", {
			Image = options.image,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(13, 13),
			Position = UDim2.fromOffset(0, 1),
			Parent = row,
		})
		inset = 18
	end
	local label = self:_label({
		Text = options.text,
		Size = UDim2.new(1, -inset, 0, 0),
		Position = UDim2.fromOffset(inset, 0),
		AutomaticSize = AUTO_Y,
		TextSize = options.size or 13,
		TextWrapped = true,
		Parent = row,
	}, options.token or "Text")
	return label, row
end

-- invisible click area, grow = extra px top/bottom (thin stuff like slider bars)
function Window:_hitbox(parent, grow)
	grow = grow or 0
	return Create("TextButton", {
		Name = "Hitbox",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, grow * 2),
		Position = UDim2.fromOffset(0, -grow),
		ZIndex = 4,
		Parent = parent,
	})
end

-- 1px black outline + shaded fill
function Window:_box(parent, size, position, fillToken)
	local outer = self:_frame({ Size = size, Position = position or UDim2.new(), Parent = parent }, { BackgroundColor3 = "Outline" })
	local inner = self:_frame({ Name = "Fill", Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1), Parent = outer }, { BackgroundColor3 = fillToken or "Element" })
	Create("UIGradient", { Rotation = 90, Color = Shine, Parent = inner })
	return outer, inner
end

-- auto height panel, black outline + grey rim
function Window:_rim(props, fillToken)
	props.AutomaticSize = AUTO_Y
	local outer = self:_frame(props, { BackgroundColor3 = "Outline" })
	Padding(outer, 1)
	local rim = self:_frame({ Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, Parent = outer }, { BackgroundColor3 = "Border" })
	Padding(rim, 1)
	local fill = self:_frame({ Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, Parent = rim }, { BackgroundColor3 = fillToken or "Panel" })
	return outer, fill
end

-- small floating box (info bar, launcher, toasts): rim, accent line on top, then a
-- content frame that sizes to whatever is inside it. the box is sized by hand from
-- the content because in Roblox an AutomaticSize box holding a full-width line
-- stretches across the whole screen
function Window:_floatingBox(props)
	local outer, fill = self:_rim(props, "Panel")
	local rim = fill.Parent
	outer.AutomaticSize = Enum.AutomaticSize.None
	rim.AutomaticSize = Enum.AutomaticSize.None
	rim.Size = UDim2.fromScale(1, 1)
	fill.AutomaticSize = Enum.AutomaticSize.None
	fill.Size = UDim2.fromScale(1, 1)
	local accent = self:_frame({ Name = "Accent", Size = UDim2.new(1, 0, 0, 1), Parent = fill }, { BackgroundColor3 = "Accent" })
	local content = self:_frame({ Name = "Content", Size = UDim2.new(), AutomaticSize = AUTO_XY, Position = UDim2.fromOffset(0, 1), BackgroundTransparency = 1, Parent = fill })
	local function fit()
		local size = content.AbsoluteSize
		outer.Size = UDim2.fromOffset(size.X + 4, size.Y + 5)
	end
	self:_connect(content:GetPropertyChangedSignal("AbsoluteSize"), fit)
	fit()
	return outer, content, fit, accent
end

function Window:_connect(signal, callback)
	local connection = signal:Connect(callback)
	table.insert(self._connections, connection)
	return connection
end

-- drags go through one set of listeners per window. touch drags stick to the finger
-- that started them so the joystick thumb can't grab a slider
function Window:_draggable(owner, target, onMove, onEnd)
	local connection = target.InputBegan:Connect(function(input)
		if owner and owner._locked then
			return
		end
		if IsPointerDown(input) and not self._drag then
			local page = owner and self._activeTab and self._activeTab.page
			if page then
				page.ScrollingEnabled = false
			end
			self._drag = { move = onMove, finish = onEnd, input = input, page = page }
			onMove(PointerPosition(input))
		end
	end)
	if owner and owner._connections then
		table.insert(owner._connections, connection)
	else
		table.insert(self._connections, connection)
	end
end

-- Popovers (dropdown lists, colour pickers) ------------------------------------

function Window:_openPopover(frame, anchor, onClose, alignRight)
	self:_closePopover()
	if self._scale ~= 1 then
		Create("UIScale", { Scale = self._scale, Parent = frame })
	end
	frame.Parent = self._overlay
	local position, size = LocalPosition(anchor, self._overlay), anchor.AbsoluteSize
	local viewport = self._gui.AbsoluteSize
	local x = alignRight and (position.X + size.X - frame.AbsoluteSize.X) or position.X
	local y = position.Y + size.Y + 3
	frame.Position = UDim2.fromOffset(x, y)
	task.defer(function()
		if self._popover and self._popover.frame == frame then
			local height = frame.AbsoluteSize.Y
			local width = frame.AbsoluteSize.X
			local finalX = alignRight and (position.X + size.X - width) or position.X
			local finalY = y
			if viewport.Y > 0 and finalY + height > viewport.Y - 4 then
				finalY = position.Y - height - 3
			end
			if viewport.X > 0 then
				finalX = math.clamp(finalX, 4, math.max(4, viewport.X - width - 4))
			end
			frame.Position = UDim2.fromOffset(finalX, math.max(4, finalY))
		end
	end)
	self._popover = { frame = frame, anchor = anchor, onClose = onClose }
end

function Window:_closePopover()
	local popover = self._popover
	if not popover then
		return
	end
	self._popover = nil
	if popover.onClose then
		popover.onClose()
	end
	popover.frame:Destroy()
end

-- Flags and saving -------------------------------------------------------------

function Window:_valueChanged(element)
	for _, preview in ipairs(self._previews or {}) do
		if element.flag then
			preview:_sync(element.flag)
		end
	end
	if self._loading or not self._config or not self._config.autoSave or element.forgetState then
		return
	end
	local token = {}
	self._saveToken = token
	task.delay(0.75, function()
		if self._saveToken == token and not self.unloaded then
			self:Save()
		end
	end)
end

function Window:Get(flag)
	local element = self._elements[flag]
	if not element then
		return self._pending[flag] and Deserialize(self._pending[flag]) or nil
	end
	if element.kind == "Dropdown" then
		return CopyList(element.value)
	end
	return element.value
end

function Window:Set(flag, value)
	local element = self._elements[flag]
	if not element then
		return false
	end
	element:Set(value)
	return true
end

function Window:GetPath()
	local folder = "Onyx/Configurations"
	if self._config and self._config.customFolder then
		folder = folder .. "/" .. self._config.customFolder
	end
	local name = (self._config and self._config.fileName) or "config"
	return folder, folder .. "/" .. name .. ".json"
end

function Window:_configPath(name)
	local folder, default = self:GetPath()
	if name == nil or name == "" then
		return folder, default
	end
	name = string.gsub(tostring(name), "[\\/:*?\"<>|]", "_")
	return folder, folder .. "/" .. name .. ".json"
end

function Window:Save(name)
	if not FileSystem.Available() then
		return false
	end
	local folder, path = self:_configPath(name)
	local data = { version = 1, flags = {} }
	for flag, value in pairs(self._pending) do
		data.flags[flag] = value
	end
	for flag, element in pairs(self._elements) do
		if not element.forgetState and element._save then
			data.flags[flag] = element:_save()
		end
	end
	local ok, err = pcall(function()
		FileSystem.EnsureFolder(folder)
		writefile(path, HttpService:JSONEncode(data))
	end)
	if not ok then
		warn("[Onyx] could not save configuration: " .. tostring(err))
	end
	return ok
end

function Window:Load(name)
	if not FileSystem.Available() then
		return false
	end
	local _, path = self:_configPath(name)
	if not isfile(path) then
		return false
	end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(readfile(path))
	end)
	if not ok or type(data) ~= "table" or type(data.flags) ~= "table" then
		warn("[Onyx] configuration '" .. path .. "' is unreadable")
		return false
	end
	self._loading = true
	for flag, value in pairs(data.flags) do
		local element = self._elements[flag]
		if element and not element.forgetState then
			local success, err = pcall(element._load, element, value)
			if not success then
				warn("[Onyx] failed to load flag '" .. tostring(flag) .. "': " .. tostring(err))
			end
		elseif not element then
			self._pending[flag] = value
		end
	end
	self._loading = false
	return true
end

function Window:ListConfigs()
	local names = {}
	if not FileSystem.Available() or type(listfiles) ~= "function" then
		return names
	end
	local folder = self:GetPath()
	if not isfolder(folder) then
		return names
	end
	local ok, files = pcall(listfiles, folder)
	if not ok then
		return names
	end
	for _, file in ipairs(files) do
		local base = string.match(file, "([^/\\]+)%.json$")
		if base then
			table.insert(names, base)
		end
	end
	table.sort(names)
	return names
end

function Window:DeleteConfig(name)
	if not FileSystem.Available() or type(delfile) ~= "function" then
		return false
	end
	local _, path = self:_configPath(name)
	if not isfile(path) then
		return false
	end
	return (pcall(delfile, path))
end

-- Tabs ---------------------------------------------------------------------------

function Window:_firstTab()
	local best
	for _, tab in ipairs(self._tabs) do
		if not best or tab.order < best.order then
			best = tab
		end
	end
	return best
end

-- Top tabs share the strip evenly when they fit, otherwise each one gets its own
-- text width and the strip scrolls sideways.
function Window:_layoutTabs()
	if self.sidebar then
		return
	end
	local list = self._tabList
	local count = math.max(1, #self._tabs)
	local abs = list.AbsoluteSize
	if abs.X <= 0 or abs.Y <= 0 then
		list.CanvasSize = UDim2.new()
		for _, tab in ipairs(self._tabs) do
			tab.button.Size = UDim2.new(1 / count, 0, 1, 0)
		end
		return
	end
	-- AbsoluteSize and TextBounds include any UIScale, so work back to offsets
	local factor = abs.Y / (TABSTRIP_HEIGHT - 1)
	local available = abs.X / factor
	local widths, total = {}, 0
	for i, tab in ipairs(self._tabs) do
		local width = 24
		if tab._buttonLabel.Visible then
			width = width + tab._buttonLabel.TextBounds.X / factor
		end
		if tab._buttonIcon then
			width = width + 14 + (tab._buttonLabel.Visible and 6 or 0)
		end
		widths[i] = math.ceil(width)
		total = total + widths[i]
	end
	local extra = 0
	if total <= available then
		extra = (available - total) / count
		list.CanvasSize = UDim2.new()
	else
		list.CanvasSize = UDim2.fromOffset(total, 0)
	end
	for i, tab in ipairs(self._tabs) do
		tab.button.Size = UDim2.new(0, widths[i] + extra, 1, 0)
	end
	if self._activeTab then
		self:_revealTab(self._activeTab)
	end
	self:_updateTabArrows()
end

function Window:_tabScrollRange()
	local list = self._tabList
	local abs = list.AbsoluteSize
	if abs.Y <= 0 then
		return 0
	end
	local factor = abs.Y / (TABSTRIP_HEIGHT - 1)
	return math.max(0, list.CanvasSize.X.Offset - abs.X / factor)
end

function Window:_scrollTabs(delta)
	local list = self._tabList
	if self.sidebar or not list then
		return
	end
	local x = math.clamp(list.CanvasPosition.X + delta, 0, self:_tabScrollRange())
	Tween(list, { CanvasPosition = Vector2.new(x, 0) }, 0.15)
end

function Window:_updateTabArrows()
	if self.sidebar or not self._tabLeft then
		return
	end
	local range = self:_tabScrollRange()
	local x = self._tabList.CanvasPosition.X
	self._tabLeft.Visible = range > 0 and x > 1
	self._tabRight.Visible = range > 0 and x < range - 1
end

function Window:_revealTab(tab)
	local list = self._tabList
	if self.sidebar or list.CanvasSize.X.Offset <= 0 then
		return
	end
	local left = tab.button.AbsolutePosition.X - list.AbsolutePosition.X
	local right = left + tab.button.AbsoluteSize.X
	local view = list.AbsoluteSize.X
	local factor = list.AbsoluteSize.Y / (TABSTRIP_HEIGHT - 1)
	local x = list.CanvasPosition.X
	local margin = 18 * factor
	if left < margin then
		x = x + (left - margin) / factor
	elseif right > view - margin then
		x = x + (right - view + margin) / factor
	end
	list.CanvasPosition = Vector2.new(math.clamp(x, 0, self:_tabScrollRange()), 0)
end

function Window:CreateTab(props, icon)
	local p = type(props) == "table" and LowerKeys(props) or { name = props, icon = icon }
	local name = Pick(p, nil, "name", "title")
	local image = IconImage(Pick(p, nil, "icon", "image"))
	if name == nil and image == nil then
		name = "Tab"
	end

	self._tabCounter = self._tabCounter + 1
	local tab = setmetatable({
		window = self,
		name = name,
		order = Pick(p, nil, "_order") or self._tabCounter,
		columns = {},
	}, Tab)

	-- Button
	local button = Create("TextButton", {
		Name = tostring(name or "Tab"),
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = tab.order,
		Parent = self._tabList,
	})
	tab.button = button

	if self.sidebar then
		button.Size = UDim2.new(1, 0, 0, 24)
		tab._buttonBack = self:_frame({ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = button }, { BackgroundColor3 = "Element" })
		Create("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), RGB(150, 150, 150)), Parent = tab._buttonBack })
		tab._indicator = self:_frame({ Size = UDim2.new(0, 2, 1, 0), Visible = false, Parent = button }, { BackgroundColor3 = "Accent" })
		local inset = 12
		if image then
			tab._buttonIcon = Create("ImageLabel", {
				Image = image,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(14, 14),
				Position = UDim2.new(0, 12, 0.5, -7),
				Parent = button,
			})
			inset = 32
		end
		tab._buttonLabel = self:_label({ Size = UDim2.new(1, -inset - 4, 1, 0), Position = UDim2.fromOffset(inset, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = button }, "TextDim")
	else
		local inner = self:_frame({ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = button })
		List(inner, 6, Enum.FillDirection.Horizontal, { HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center })
		if image then
			tab._buttonIcon = Create("ImageLabel", {
				Image = image,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(14, 14),
				LayoutOrder = 1,
				Parent = inner,
			})
		end
		tab._buttonLabel = self:_label({ Size = UDim2.fromScale(0, 1), AutomaticSize = AUTO_X, LayoutOrder = 2, Parent = inner }, "TextDim")
		tab._indicator = self:_frame({ Size = UDim2.new(1, -16, 0, 2), Position = UDim2.new(0, 8, 1, -2), Visible = false, Parent = button }, { BackgroundColor3 = "Accent" })
	end
	self:_text(tab._buttonLabel, name or "")
	tab._buttonLabel.Visible = name ~= nil and name ~= ""
	if not self.sidebar then
		self:_connect(tab._buttonLabel:GetPropertyChangedSignal("TextBounds"), function()
			self:_layoutTabs()
		end)
	end

	Hover(self, button, function()
		if self._activeTab ~= tab then
			self:_paint(tab._buttonLabel, { TextColor3 = "Text" }, true)
		end
	end, function()
		if self._activeTab ~= tab then
			self:_paint(tab._buttonLabel, { TextColor3 = "TextDim" }, true)
		end
	end)
	self:_connect(button.Activated, function()
		if self._activeTab ~= tab then
			tab:Select()
		end
	end)

	-- Page
	local page = Create("ScrollingFrame", {
		Name = tostring(name or "Page"),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = AUTO_Y,
		ScrollBarThickness = 2,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		VerticalScrollBarInset = Enum.ScrollBarInset.None,
		Visible = false,
		Parent = self._pages,
	})
	self:_paint(page, { ScrollBarImageColor3 = "Accent" })
	-- padding lives on a plain frame: UIPadding on a ScrollingFrame doesn't
	-- reliably apply the right side, which pushed the right column off the edge
	local pageContent = self:_frame({ Name = "Content", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, BackgroundTransparency = 1, Parent = page })
	Padding(pageContent, 8)
	self:_connect(page:GetPropertyChangedSignal("CanvasPosition"), function()
		self:_closePopover()
	end)
	tab.page = page

	local columnHolder = self:_frame({ Name = "Columns", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, BackgroundTransparency = 1, Parent = pageContent })
	List(columnHolder, 8, Enum.FillDirection.Horizontal)
	local columnCount = math.clamp(tonumber(Pick(p, 2, "columns")) or 2, 1, 3)
	for i = 1, columnCount do
		local frame = self:_frame({
			Name = "Column" .. i,
			Size = UDim2.new(1 / columnCount, 0, 0, 0),
			AutomaticSize = AUTO_Y,
			BackgroundTransparency = 1,
			LayoutOrder = i,
			Visible = false,
			Parent = columnHolder,
		})
		List(frame, 8)
		tab.columns[i] = { frame = frame, children = {}, estimate = 0 }
	end

	table.insert(self._tabs, tab)
	self:_layoutTabs()
	tab:_paintButton(false, true)

	if not Pick(p, false, "_system") and not self._userTabSelected then
		self._userTabSelected = true
		tab:Select(true)
	end
	return tab
end

function Window:CreateSection(props)
	local p = type(props) == "string" and { name = props } or LowerKeys(props)
	local handle = { Remove = function() end }
	handle.Destroy = handle.Remove
	if not self.sidebar then
		return handle
	end
	self._tabCounter = self._tabCounter + 1
	local header = self:_label({
		Size = UDim2.new(1, 0, 0, 22),
		TextSize = 11,
		LayoutOrder = self._tabCounter,
		Parent = self._tabList,
	}, "Placeholder")
	Padding(header, 6, 0, 0, 8)
	self:_text(header, Pick(p, "", "name", "title"))
	handle.Remove = function()
		header:Destroy()
	end
	handle.Destroy = handle.Remove
	handle.Set = function(_, name)
		self:_text(header, name)
	end
	return handle
end

function Window:Navigate(target)
	if type(target) == "string" then
		for _, tab in ipairs(self._tabs) do
			if tab.name == target then
				target = tab
				break
			end
		end
	end
	if type(target) == "table" and target.Select then
		target:Select()
		return true
	end
	return false
end

-- Tags ---------------------------------------------------------------------------

function Window:CreateTag(props)
	local p = LowerKeys(props)
	local window = self
	local tag = { color = ToColor3(Pick(p, nil, "color"), RGB(255, 175, 15)) }

	local frame = self:_frame({
		Name = "Tag",
		Size = UDim2.fromOffset(0, 16),
		AutomaticSize = AUTO_X,
		LayoutOrder = 100 + (tonumber(Pick(p, 0, "order")) or 0),
		Parent = self._tagList,
	})
	Padding(frame, 0, 5, 0, 5)
	List(frame, 4, Enum.FillDirection.Horizontal, { VerticalAlignment = Enum.VerticalAlignment.Center })
	local icon = Create("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromOffset(10, 10), LayoutOrder = 1, Visible = false, Parent = frame })
	local label = self:_label({ Size = UDim2.fromScale(0, 1), AutomaticSize = AUTO_X, TextSize = 11, LayoutOrder = 2, Parent = frame }, "Text")
	tag.frame = frame

	function tag:SetColor(color)
		self.color = ToColor3(color, self.color)
		frame.BackgroundColor3 = self.color
		label.TextColor3 = ContrastText(self.color)
		window._themed[label] = nil
		icon.ImageColor3 = label.TextColor3
	end

	function tag:SetText(text)
		label.Text = text and window:_t(text) or ""
		label.Visible = text ~= nil and text ~= ""
	end

	function tag:SetIcon(value)
		local image = IconImage(value)
		icon.Image = image or ""
		icon.Visible = image ~= nil
	end

	function tag:Set(update)
		local u = LowerKeys(update)
		if Pick(u, nil, "color") ~= nil then
			self:SetColor(Pick(u, nil, "color"))
		end
		if Pick(u, nil, "text", "title") ~= nil then
			self:SetText(Pick(u, nil, "text", "title"))
		end
		if Pick(u, nil, "icon") ~= nil then
			self:SetIcon(Pick(u, nil, "icon"))
		end
		if Pick(u, nil, "order") ~= nil then
			frame.LayoutOrder = 100 + (tonumber(Pick(u, 0, "order")) or 0)
		end
	end

	function tag:Remove()
		frame:Destroy()
	end
	tag.Destroy = tag.Remove

	tag:SetColor(tag.color)
	tag:SetText(Pick(p, nil, "text", "title"))
	tag:SetIcon(Pick(p, nil, "icon"))
	return tag
end

-- Status badge ----------------------------------------------------------------------

-- the working / updating / patched badge: tinted box with a coloured edge, a dot with
-- a ring that softly pings out of it, and the word
local PulseSpeed = { working = 0.7, updating = 1.5 }

function Window:_statusBadge(parent, upper)
	local window = self
	local current
	local badge = self:_frame({ Name = "StatusBadge", Size = UDim2.fromOffset(0, 16), AutomaticSize = AUTO_X, Parent = parent }, {
		BackgroundColor3 = function(theme)
			return theme.Element:Lerp(current and current.color or theme.Element, 0.16)
		end,
	})
	local stroke = Create("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.35, Parent = badge })
	Padding(badge, 0, 6, 0, 5)
	List(badge, 5, Enum.FillDirection.Horizontal, { VerticalAlignment = Enum.VerticalAlignment.Center })
	local holder = self:_frame({ Size = UDim2.fromOffset(6, 6), BackgroundTransparency = 1, LayoutOrder = 1, Parent = badge })
	local ring = self:_frame({ Name = "Ring", Size = UDim2.fromOffset(6, 6), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Parent = holder })
	local dot = self:_frame({ Name = "Dot", Size = UDim2.fromOffset(6, 6), Parent = holder })
	local label = self:_label({ Size = UDim2.fromScale(0, 1), AutomaticSize = AUTO_X, TextSize = 11, LayoutOrder = 2, Parent = badge }, "Text")
	local pulse = { ring = ring, speed = 0 }
	table.insert(self._pulses, pulse)

	local object = { frame = badge, label = label, dot = dot }
	function object:Set(status)
		current = status
		local color = status.color
		local text = window:_t(status.text)
		label.Text = upper and string.upper(text) or string.lower(text)
		window:_paint(label, { TextColor3 = function()
			return color
		end })
		window:_paint(dot, { BackgroundColor3 = function()
			return color
		end })
		window:_paint(badge, { BackgroundColor3 = function(theme)
			return theme.Element:Lerp(color, 0.16)
		end })
		stroke.Color = color
		ring.BackgroundColor3 = color
		pulse.speed = PulseSpeed[status.state] or 0
		if pulse.speed == 0 then
			ring.BackgroundTransparency = 1
		end
	end
	function object:Remove()
		badge:Destroy()
	end
	object.Destroy = object.Remove
	return object
end

function Window:_tickPulses(now)
	for i = #self._pulses, 1, -1 do
		local pulse = self._pulses[i]
		if not pulse.ring.Parent then
			table.remove(self._pulses, i)
		elseif pulse.speed > 0 then
			-- ring grows out of the dot and fades
			local t = (now * pulse.speed) % 1
			local size = 6 + 8 * t
			pulse.ring.Size = UDim2.fromOffset(size, size)
			pulse.ring.BackgroundTransparency = 0.35 + 0.65 * t
		end
	end
end

-- Notifications ------------------------------------------------------------------

local function AutoDuration(...)
	local length = 0
	for i = 1, select("#", ...) do
		local text = select(i, ...)
		length = length + #tostring(text or "")
	end
	return math.clamp(3 + length / 28, 3, 9)
end

function Window:Notify(props)
	if self._notificationsOff then
		-- turned off in settings: hand back something that behaves like a notification
		return { close = function() end, slot = nil }
	end
	local p = LowerKeys(props)
	local title = self:_t(Pick(p, "Notification", "title"))
	local content = Pick(p, nil, "content", "text", "description")
	content = content and self:_t(content) or nil
	local duration = tonumber(Pick(p, nil, "duration", "time")) or AutoDuration(title, content)
	local image = IconImage(Pick(p, nil, "icon", "image"))

	local slot = self:_frame({ Name = "Notification", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, BackgroundTransparency = 1, Parent = self._notifyList })
	local card, fill = self:_rim({ Size = UDim2.new(1, 0, 0, 0), Position = UDim2.fromOffset(300, 0), Parent = slot }, "Panel")
	-- the card's height is set by hand from its content. letting it AutomaticSize
	-- with the full-height strip and click area inside can stretch it down the screen
	card.AutomaticSize = Enum.AutomaticSize.None
	local rim = fill.Parent
	local function fitCard()
		card.Size = UDim2.new(1, 0, 0, rim.AbsoluteSize.Y + 2)
	end
	self:_connect(rim:GetPropertyChangedSignal("AbsoluteSize"), fitCard)
	List(fill, 0)
	self:_frame({ Name = "Strip", Size = UDim2.new(0, 2, 1, 0), ZIndex = 2, Parent = card }, { BackgroundColor3 = "Accent" })

	local body = self:_frame({ Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = fill })
	Padding(body, 7, 10, 8, 12)
	List(body, 3)
	self:_iconText(body, { text = title, image = image, order = 1 })
	if content and content ~= "" then
		self:_label({ Text = content, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, TextSize = 12, TextWrapped = true, LayoutOrder = 2, Parent = body }, "TextDim")
	end
	local timerTrack = self:_frame({ Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 1, LayoutOrder = 2, Parent = fill })
	local timerBar = self:_frame({ Size = UDim2.fromScale(1, 1), Parent = timerTrack }, { BackgroundColor3 = "Accent" })

	fitCard()
	local hitbox = self:_hitbox(card)
	local notification = { slot = slot }
	local hovered, closed = false, false
	local remaining = duration
	local heartbeat

	local function close()
		if closed then
			return
		end
		closed = true
		if heartbeat then
			heartbeat:Disconnect()
		end
		local index = IndexOf(self._notifications, notification)
		if index then
			table.remove(self._notifications, index)
		end
		local tween = Tween(card, { Position = UDim2.fromOffset(300, 0) }, 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween.Completed:Connect(function()
			slot:Destroy()
		end)
	end
	notification.close = close

	hitbox.MouseEnter:Connect(function()
		hovered = true
	end)
	hitbox.MouseLeave:Connect(function()
		hovered = false
	end)
	hitbox.Activated:Connect(close)

	heartbeat = RunService.Heartbeat:Connect(function(dt)
		if not hovered then
			remaining = remaining - dt
		end
		timerBar.Size = UDim2.fromScale(math.clamp(remaining / duration, 0, 1), 1)
		if remaining <= 0 then
			close()
		end
	end)
	table.insert(self._connections, heartbeat)

	table.insert(self._notifications, notification)
	while #self._notifications > 6 do
		self._notifications[1].close()
	end
	Tween(card, { Position = UDim2.new() }, 0.3, Enum.EasingStyle.Quart)
	return notification
end

function Window:Toast(props)
	local p = LowerKeys(props)
	local title = self:_t(Pick(p, "", "title", "text"))
	local subtitle = Pick(p, nil, "subtitle", "content")
	subtitle = subtitle and self:_t(subtitle) or nil
	local above = Pick(p, false, "subtitleabove") == true
	local bottom = string.lower(tostring(Pick(p, "Top", "position"))) == "bottom"
	local duration = tonumber(Pick(p, nil, "duration")) or AutoDuration(title, subtitle)
	local image = IconImage(Pick(p, nil, "icon", "image"))
	local avatar = tonumber(Pick(p, nil, "avatar"))

	local list = bottom and self._toastBottom or self._toastTop
	local slot = self:_frame({ Name = "Toast", Size = UDim2.fromOffset(0, 0), AutomaticSize = AUTO_XY, BackgroundTransparency = 1, Parent = list })
	local card, content, fitToast = self:_floatingBox({ Size = UDim2.fromOffset(0, 0), Parent = slot })
	Create("UISizeConstraint", { MinSize = Vector2.new(math.min(tonumber(Pick(p, 0, "minwidth")) or 0, 320), 0), MaxSize = Vector2.new(320, math.huge), Parent = card })
	Padding(content, 6, 12, 6, 10)
	List(content, 8, Enum.FillDirection.Horizontal, { VerticalAlignment = Enum.VerticalAlignment.Center })

	if avatar or image then
		local picture = Create("ImageLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(20, 20),
			Image = image or "",
			LayoutOrder = 1,
			Parent = content,
		})
		if avatar then
			task.spawn(function()
				local ok, url = pcall(function()
					return Players:GetUserThumbnailAsync(avatar, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
				end)
				if ok and picture.Parent then
					picture.Image = url
				end
			end)
		end
	end

	local stack = self:_frame({ Size = UDim2.new(), AutomaticSize = AUTO_XY, BackgroundTransparency = 1, LayoutOrder = 2, Parent = content })
	List(stack, 1)
	self:_label({ Text = title, Size = UDim2.new(), AutomaticSize = AUTO_XY, LayoutOrder = above and 2 or 1, Parent = stack }, "Text")
	if subtitle and subtitle ~= "" then
		self:_label({ Text = subtitle, Size = UDim2.new(), AutomaticSize = AUTO_XY, TextSize = 12, LayoutOrder = above and 1 or 2, Parent = stack }, "TextDim")
	end

	fitToast()
	card.Position = UDim2.fromOffset(0, bottom and 40 or -40)
	Tween(card, { Position = UDim2.new() }, 0.3, Enum.EasingStyle.Quart)

	local toast = {}
	local closed = false
	function toast.close()
		if closed then
			return
		end
		closed = true
		local tween = Tween(card, { Position = UDim2.fromOffset(0, bottom and 40 or -40) }, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween.Completed:Connect(function()
			slot:Destroy()
		end)
	end
	toast.Close = toast.close
	task.delay(duration, toast.close)
	return toast
end

-- Popups ---------------------------------------------------------------------------

-- footer style button. style is "neutral", "primary" (accent) or "danger"
function Window:_button(parent, text, style, order, callback)
	style = string.lower(tostring(style or "neutral"))
	local fillToken = style == "primary" and "Accent" or style == "danger" and "Error" or "Element"
	local outer, inner = self:_box(parent, UDim2.fromOffset(0, 22), nil, fillToken)
	outer.AutomaticSize = AUTO_X
	outer.LayoutOrder = order or 0
	inner.Size = UDim2.new(0, 0, 1, -2)
	inner.AutomaticSize = AUTO_X
	local label = self:_label({ Text = self:_t(text), Size = UDim2.fromScale(0, 1), AutomaticSize = AUTO_X, TextSize = 12, Parent = inner }, "Text")
	self:_paint(label, {
		TextColor3 = function(theme)
			if fillToken == "Element" then
				return theme.Text
			end
			return ContrastText(theme[fillToken])
		end,
	})
	Padding(label, 0, 12, 0, 12)
	Padding(outer, 0, 1, 0, 0)
	local hitbox = self:_hitbox(outer)
	hitbox.MouseEnter:Connect(function()
		self:_paint(outer, { BackgroundColor3 = "BorderLight" })
	end)
	hitbox.MouseLeave:Connect(function()
		self:_paint(outer, { BackgroundColor3 = "Outline" })
	end)
	hitbox.Activated:Connect(callback)
	return outer, label
end

-- keep fixed-width cards (popups, key prompt) inside small screens
function Window:_fitCard(card, width)
	local screen = self._gui.AbsoluteSize
	if screen.X > 0 and screen.X - 16 < width then
		Create("UIScale", { Scale = (screen.X - 16) / width, Parent = card })
	end
end

function Window:Popup(props)
	local p = LowerKeys(props)
	local dismissable = Pick(p, true, "dismissable", "dismissible") ~= false
	local options = Pick(p, nil, "options", "buttons") or { { text = "Close" } }
	local popup = {}
	local closed = false

	local backdrop = Create("TextButton", {
		Name = "Popup",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Parent = self._popupLayer,
	})
	Tween(backdrop, { BackgroundTransparency = 0.45 }, 0.2)

	local card, fill = self:_rim({ Size = UDim2.fromOffset(340, 0), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = backdrop }, "Panel")
	self:_frame({ Size = UDim2.new(1, 0, 0, 2), Parent = fill, LayoutOrder = 0 }, { BackgroundColor3 = "Accent" })
	List(fill, 0)
	local body = self:_frame({ Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = fill })
	Padding(body, 12, 14, 12, 14)
	List(body, 8)

	-- Header
	local header = self:_frame({ Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = body })
	List(header, 2)
	self:_iconText(header, { text = self:_t(Pick(p, "Popup", "title")), image = IconImage(Pick(p, nil, "icon")), size = 14, order = 1 })
	local subtitle = Pick(p, nil, "subtitle")
	if subtitle then
		self:_label({ Text = self:_t(subtitle), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, TextSize = 12, TextWrapped = true, LayoutOrder = 2, Parent = header }, "TextDim")
	end

	-- Body
	local scroller = Create("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = AUTO_Y,
		ScrollBarThickness = 2,
		LayoutOrder = 2,
		Parent = body,
	})
	self:_paint(scroller, { ScrollBarImageColor3 = "Accent" })
	Create("UISizeConstraint", { MaxSize = Vector2.new(math.huge, 260), Parent = scroller })
	List(scroller, 6)

	local content = Pick(p, nil, "content", "text")
	if content then
		self:_label({ Text = self:_t(content), Size = UDim2.new(1, -4, 0, 0), AutomaticSize = AUTO_Y, TextSize = 12, TextWrapped = true, LayoutOrder = 1, Parent = scroller }, "TextDim")
	end
	for index, box in ipairs(Pick(p, {}, "boxes") or {}) do
		local b = LowerKeys(box)
		local boxOuter, boxFill = self:_rim({ Size = UDim2.new(1, -4, 0, 0), LayoutOrder = 10 + index, Parent = scroller }, "Element")
		Padding(boxFill, 6, 8, 6, 8)
		List(boxFill, 2)
		self:_iconText(boxFill, {
			text = self:_t(Pick(b, "", "title")),
			image = IconImage(Pick(b, nil, "icon")),
			token = Pick(b, false, "accent") and "Accent" or "Text",
			order = 1,
		})
		local description = Pick(b, nil, "description", "content")
		if description then
			self:_label({ Text = self:_t(description), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, TextSize = 12, TextWrapped = true, LayoutOrder = 2, Parent = boxFill }, "TextDim")
		end
	end

	-- Footer
	local footer = self:_frame({ Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = 3, Parent = body })
	List(footer, 6, Enum.FillDirection.Horizontal, { HorizontalAlignment = Enum.HorizontalAlignment.Right })

	function popup:Close()
		if closed then
			return
		end
		closed = true
		local window = popup._window
		local index = IndexOf(window._popups, popup)
		if index then
			table.remove(window._popups, index)
		end
		local tween = Tween(backdrop, { BackgroundTransparency = 1 }, 0.15)
		card.Visible = false
		tween.Completed:Connect(function()
			backdrop:Destroy()
		end)
	end
	popup._window = self
	popup.dismissable = dismissable

	for index, option in ipairs(options) do
		local o = LowerKeys(option)
		self:_button(footer, Pick(o, "OK", "text", "title", "name"), Pick(o, "neutral", "style"), index, function()
			Call(Pick(o, nil, "callback"))
			popup:Close()
		end)
	end

	backdrop.Activated:Connect(function(input)
		if dismissable and not Inside(card, PointerPosition(input)) then
			popup:Close()
		end
	end)
	self:_fitCard(card, 340)

	table.insert(self._popups, popup)
	return popup
end

-- Visibility -------------------------------------------------------------------------

function Window:Show()
	if self.unloaded or self._keyLocked or self._loadingScreen then
		return
	end
	local wasHidden = not self._main.Visible
	self.visible = true
	self._animation = (self._animation or 0) + 1
	self._main.Visible = true
	if wasHidden and self._animate then
		-- small pop in, content fades up behind it
		self._uiScale.Scale = self._scale * 0.92
		Tween(self._uiScale, { Scale = self._scale }, 0.22, Enum.EasingStyle.Quint)
		self:_fadeContent(0.05, 0.22)
	else
		self._uiScale.Scale = self._scale
	end
	self:_refreshPill()
end

function Window:Hide()
	if self.unloaded then
		return
	end
	self.visible = false
	self:_closePopover()
	self._animation = (self._animation or 0) + 1
	local animation = self._animation
	if self._animate and self._main.Visible then
		local tween = Tween(self._uiScale, { Scale = self._scale * 0.92 }, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween.Completed:Connect(function()
			if self._animation == animation and not self.visible and not self.unloaded then
				self._main.Visible = false
				self._uiScale.Scale = self._scale
			end
		end)
	else
		self._main.Visible = false
	end
	self:_refreshPill()
end

function Window:ToggleHide()
	if self.visible then
		self:Hide()
	else
		self:Show()
	end
end

function Window:ToggleMinimise()
	self.minimised = not self.minimised
	self:_closePopover()
	local goal = self.minimised and UDim2.fromOffset(self._size.X, HEADER_HEIGHT + 2) or UDim2.fromOffset(self._size.X, self._size.Y)
	Tween(self._main, { Size = goal }, 0.25, Enum.EasingStyle.Quint)
	self._minimiseButton.Text = self.minimised and "+" or "-"
end

Window.ToggleMinimize = Window.ToggleMinimise

function Window:SetProfile(text)
	if self._profileLabel then
		self._profileLabel.Text = text and self:_t(text) or ""
		self._profileLabel.Visible = text ~= nil and text ~= ""
	end
end

function Window:IsVisible()
	return self.visible == true
end

-- Theme and language ------------------------------------------------------------------

function Window:ChangeTheme(spec)
	self.Theme = BuildTheme(spec, type(spec) == "table" and self.Theme or nil)
	for instance, properties in pairs(self._themed) do
		if instance.Parent == nil and instance ~= self._gui then
			self._themed[instance] = nil
		else
			local goals
			for property, token in pairs(properties) do
				local value = self:_resolve(token)
				if typeof(value) == "Color3" then
					goals = goals or {}
					goals[property] = value
				elseif value ~= nil then
					instance[property] = value
				end
			end
			if goals then
				Tween(instance, goals, 0.25)
			end
		end
	end
	self:_refreshAccentBar()
	local dropdown = self._themeDropdown
	if dropdown and not dropdown._removed and dropdown.value[1] ~= self.Theme.Name and IndexOf(dropdown.options, self.Theme.Name) then
		dropdown:Set(self.Theme.Name, true)
	end
end

-- just the accent colour, everything else about the theme stays
function Window:SetAccent(color)
	color = ToColor3(color)
	if not color then
		return
	end
	local name = self.Theme.Name
	self:ChangeTheme({ Accent = color, Rainbow = self.Theme.Rainbow })
	self.Theme.Name = name
	if self._accentPicker and not self._accentPicker._removed and self._accentPicker.value ~= color then
		self._accentPicker:Set(color, true)
	end
end

function Window:SetLocale(locale)
	self.locale = tostring(locale or "en")
	self:_retranslate()
	-- bits that are built from several strings get redone by hand
	if self.status then
		self:SetStatus(self.status)
	end
	if self._aboutText and not self._aboutText._removed then
		self._aboutText:Set(self:_aboutLine())
	end
	self:_syncLanguageDropdown()
end

function Window:GetLocale()
	return self.locale
end

function Window:_aboutLine()
	return "Onyx " .. Onyx.Version .. "\n" .. self:_t("Executor") .. ": " .. ExecutorName()
end

-- languages for the settings dropdown: built-in ones plus any you registered
function Window:_languageList()
	local list, seen = {}, {}
	local allowed
	if self._languageCodes then
		allowed = {}
		for _, code in ipairs(self._languageCodes) do
			allowed[string.lower(tostring(code))] = true
		end
	end
	local function add(code, name)
		code = string.lower(code)
		if seen[code] or (allowed and not allowed[code]) then
			return
		end
		seen[code] = true
		table.insert(list, { code = code, name = (self._languageNames and self._languageNames[code]) or name or code })
	end
	for _, language in ipairs(Languages) do
		add(language.code, language.name)
	end
	local extra = {}
	for code in pairs(self._translations) do
		table.insert(extra, code)
	end
	table.sort(extra)
	for _, code in ipairs(extra) do
		local base = string.match(code, "^(%a+)")
		if not seen[code] and not (base == code and seen[base]) then
			add(code)
		end
	end
	return list
end

-- the language entry that matches the current locale ("pt-br" falls back to "pt")
function Window:_currentLanguage()
	local locale = string.lower(tostring(self.locale or "en"))
	local base = string.match(locale, "^(%a+)") or locale
	local fallback
	for _, language in ipairs(self:_languageList()) do
		if language.code == locale then
			return language
		elseif language.code == base then
			fallback = language
		end
	end
	return fallback
end

function Window:_syncLanguageDropdown()
	local dropdown = self._languageDropdown
	if not dropdown or dropdown._removed then
		return
	end
	local names = {}
	for _, language in ipairs(self:_languageList()) do
		table.insert(names, language.name)
	end
	local current = self:_currentLanguage()
	if #names ~= #dropdown.options then
		dropdown:Refresh(names)
	end
	if current and dropdown.value[1] ~= current.name then
		dropdown:Set(current.name, true)
	end
end

function Window:SetTranslator(translator)
	self._translator = translator
	self:_retranslate()
end

function Window:RegisterTranslations(tables)
	for locale, strings in pairs(tables or {}) do
		local key = string.lower(locale)
		self._translations[key] = self._translations[key] or {}
		for raw, translated in pairs(strings) do
			self._translations[key][raw] = translated
		end
	end
	self:_retranslate()
	self:_syncLanguageDropdown()
end

function Window:_retranslate()
	for instance, properties in pairs(self._texts) do
		if instance.Parent == nil then
			self._texts[instance] = nil
		else
			for property, raw in pairs(properties) do
				instance[property] = self:_t(raw)
			end
		end
	end
end

-- loops the palette so the scrolling bar has no seam
function Window:_refreshAccentBar(phase)
	local palette
	if self.Theme.Rainbow then
		palette = RainbowPalette
	else
		local accent = self.Theme.Accent
		local h, s, v = accent:ToHSV()
		palette = { accent, Color3.fromHSV(h, s, v * 0.45) }
	end
	phase = phase or 0
	local count = #palette
	local points = {}
	for i = 0, 8 do
		local t = i / 8
		local u = ((t * 0.5 + phase) % 1) * count
		local index = math.floor(u)
		local a = palette[index % count + 1]
		local b = palette[(index + 1) % count + 1]
		points[i + 1] = ColorSequenceKeypoint.new(t, a:Lerp(b, u - index))
	end
	self._accentGradient.Color = ColorSequence.new(points)
end

-- Lifecycle --------------------------------------------------------------------------

function Window:Unload()
	if self.unloaded then
		return
	end
	self.unloaded = true
	self._closePopoverSafe = nil
	for _, connection in ipairs(self._connections) do
		connection:Disconnect()
	end
	for _, element in pairs(self._elements) do
		for _, connection in ipairs(element._connections or {}) do
			connection:Disconnect()
		end
		if element._stopSweep then
			element:_stopSweep()
		end
	end
	self._gui:Destroy()
	local index = IndexOf(Onyx.Windows, self)
	if index then
		table.remove(Onyx.Windows, index)
	end
end

Window.Destroy = Window.Unload

-- Settings tab ------------------------------------------------------------------------

function Window:_buildSettings()
	local tab = self:CreateTab({ name = "Settings", _system = true, _order = 1e6 })
	self._settingsTab = tab

	-- left: how it looks, how it behaves. right: menu, configs, about
	local look = tab:CreateSection({ name = "Appearance", side = "left" })
	local themeOptions = CopyList(ThemeNames)
	if self._customTheme then
		table.insert(themeOptions, 1, "custom")
	end
	self._themeDropdown = look:CreateDropdown({
		name = "Theme",
		flag = "OnyxTheme",
		options = themeOptions,
		value = self.Theme.Name,
		callback = function(name)
			if name == nil or name == self.Theme.Name then
				return
			end
			if name == "custom" and self._customTheme then
				self:ChangeTheme(self._customTheme)
				self.Theme.Name = "custom"
			elseif Themes[name] then
				self:ChangeTheme(name)
			end
			-- a new theme brings its own accent and top bar, show them
			if self._accentPicker and not self._accentPicker._removed then
				self._accentPicker:Set(self.Theme.Accent, true)
			end
			if self._rainbowToggle and not self._rainbowToggle._removed then
				self._rainbowToggle:Set(self.Theme.Rainbow == true, true)
			end
		end,
	})
	if self._accentSetting then
		self._accentPicker = look:CreateColorPicker({
			name = "Accent colour",
			flag = "OnyxAccent",
			color = self.Theme.Accent,
			callback = function(color)
				self:SetAccent(color)
			end,
		})
	end
	self._rainbowToggle = look:CreateToggle({
		name = "Rainbow top bar",
		flag = "OnyxRainbow",
		value = self.Theme.Rainbow == true,
		callback = function(on)
			if on ~= (self.Theme.Rainbow == true) then
				self:SetRainbow(on)
			end
		end,
	})
	if self._languageSetting then
		local names = {}
		for _, language in ipairs(self:_languageList()) do
			table.insert(names, language.name)
		end
		local current = self:_currentLanguage()
		self._languageDropdown = look:CreateDropdown({
			name = "Language",
			flag = "OnyxLanguage",
			options = names,
			value = current and current.name or "English",
			callback = function(name)
				for _, language in ipairs(self:_languageList()) do
					if language.name == name then
						local active = self:_currentLanguage()
						if not active or active.code ~= language.code then
							self:SetLocale(language.code)
						end
						return
					end
				end
			end,
		})
	end
	self._scaleSlider = look:CreateSlider({
		name = "UI scale",
		flag = "OnyxScale",
		range = { 50, 150 },
		increment = 5,
		value = 100,
		suffix = "%",
		callback = function(value, dragging)
			if not dragging then
				self:SetUIScale(value / 100)
			end
		end,
	})
	self._animationToggle = look:CreateToggle({
		name = "Animations",
		flag = "OnyxAnimations",
		value = self._animate,
		callback = function(on)
			self:SetAnimations(on)
		end,
	})

	local behaviour = tab:CreateSection({ name = "Interface", side = "left" })
	self._keepToggle = behaviour:CreateToggle({
		name = "Keep on screen",
		description = "The menu can't be dragged off the edge",
		flag = "OnyxKeepOnScreen",
		value = self._keepOnScreen,
		callback = function(on)
			self:SetKeepOnScreen(on)
		end,
	})
	self._lockToggle = behaviour:CreateToggle({
		name = "Lock position",
		flag = "OnyxLockPosition",
		value = self._lockPosition,
		callback = function(on)
			self:SetLockPosition(on)
		end,
	})
	self._notifyToggle = behaviour:CreateToggle({
		name = "Notifications",
		flag = "OnyxNotifications",
		value = true,
		callback = function(on)
			self:SetNotifications(on)
		end,
	})
	self._infoToggle = behaviour:CreateToggle({
		name = "Info bar",
		description = "FPS, ping, executor and time",
		flag = "OnyxInfoBar",
		value = self._infoBarSpec ~= nil and self._infoBarSpec ~= false,
		callback = function(on)
			if on ~= (self.infoBarVisible == true) then
				self:SetInfoBar(on)
			end
		end,
	})
	behaviour:CreateButton({
		name = "Center window",
		callback = function()
			self:CenterWindow()
		end,
	})

	local menu = tab:CreateSection({ name = "Menu", side = "right" })
	menu:CreateKeybind({
		name = "Menu key",
		flag = "OnyxMenuKey",
		value = self.toggleKey,
		_menuKey = true,
		onChanged = function(key)
			if key then
				self.toggleKey = key
				self:_refreshPill()
			end
		end,
	})
	menu:CreateButton({
		name = "Unload",
		callback = function()
			self:Popup({
				title = "Unload interface?",
				content = "The menu and all of its keybinds will be removed.",
				options = {
					{ text = "Cancel" },
					{ text = "Unload", style = "danger", callback = function()
						self:Unload()
					end },
				},
			})
		end,
	})

	if self._config then
		local configs = tab:CreateSection({ name = "Configurations", side = "right" })
		local nameInput = configs:CreateInput({ name = "Name", placeholder = "config name", forgetState = true })
		local list = configs:CreateDropdown({ name = "Saved", options = self:ListConfigs(), forgetState = true })

		local function selected()
			local typed = nameInput.value
			if typed ~= nil and typed ~= "" then
				return typed
			end
			return list.value[1]
		end

		local function refresh()
			list:Refresh(self:ListConfigs())
		end

		local row = configs:CreateGroup({ direction = "row", perRow = 2 })
		row:CreateButton({
			name = "Save",
			callback = function()
				local name = selected()
				if not name then
					self:Toast({ title = "Enter a config name", duration = 2 })
					return
				end
				local ok = self:Save(name)
				refresh()
				self:Toast({ title = ok and "Saved" or "Save failed", subtitle = name, duration = 2 })
			end,
		})
		row:CreateButton({
			name = "Load",
			callback = function()
				local name = selected()
				local ok = name and self:Load(name)
				self:Toast({ title = ok and "Loaded" or "Nothing to load", subtitle = name, duration = 2 })
			end,
		})
		row:CreateButton({
			name = "Delete",
			callback = function()
				local name = selected()
				if not name then
					return
				end
				self:Popup({
					title = self:_tf("Delete '{name}'?", { name = name }),
					content = "This configuration file will be removed.",
					options = {
						{ text = "Cancel" },
						{ text = "Delete", style = "danger", callback = function()
							self:DeleteConfig(name)
							refresh()
						end },
					},
				})
			end,
		})
		row:CreateButton({ name = "Refresh", callback = refresh })
		if not FileSystem.Available() then
			configs:CreateText({ text = "Your executor does not support file functions." })
		end
	end

	local info = tab:CreateSection({ name = "About", side = "right" })
	self._statusRow = Elements.StatusRow(info, { name = "Status" })
	self._statusRow:Set(self.status)
	self._aboutText = info:CreateText({ text = self:_aboutLine() })
	if self.discord then
		info:CreateDiscord({ invite = self.discord })
	end
end

-- launcher: always visible on mobile, only while hidden on pc
function Window:_refreshPill()
	if self._pillLabel then
		if self._mobile then
			self._pillLabel.Text = self._showName
		else
			self._pillLabel.Text = self._showName .. "  [" .. KeyName(self.toggleKey) .. "]"
		end
	end
	if self._fitPill then
		self._fitPill()
	end
	if self._pill then
		self._pill.Visible = self._showPill and not self._keyLocked and not self._loadingScreen and (self._mobile or not self.visible)
		if self._pillAccent then
			self._pillAccent.Visible = self.visible
		end
	end
end

-- shrink to fit small screens
function Window:_fitToScreen()
	local screen = self._gui.AbsoluteSize
	if screen.X <= 0 or screen.Y <= 0 then
		return
	end
	local scale = self._userScale or math.min(1, (screen.X - 16) / self._size.X, (screen.Y - 16) / self._size.Y)
	scale = math.clamp(scale * (self._scaleMultiplier or 1), 0.45, 2)
	self._scale = scale
	self._uiScale.Scale = scale
	self:_pullOnScreen()
end

-- where the window may go. with keep on screen it stays fully inside, otherwise
-- at least the title bar stays grabbable
function Window:_clampPosition(x, y)
	local screen = self._gui.AbsoluteSize
	if screen.X <= 0 then
		return x, y
	end
	local size = self._main.AbsoluteSize
	if self._keepOnScreen then
		return math.clamp(x, 0, math.max(0, screen.X - size.X)), math.clamp(y, 0, math.max(0, screen.Y - size.Y))
	end
	return math.clamp(x, -size.X + 60, screen.X - 60), math.clamp(y, 0, screen.Y - 30)
end

-- slides the window back inside the screen if part of it is off the edge
function Window:_pullOnScreen(animate)
	local main = self._main
	if not main or main.AnchorPoint.X ~= 0 then
		return
	end
	local position = LocalPosition(main, self._gui)
	local x, y = self:_clampPosition(position.X, position.Y)
	if math.abs(x - position.X) > 0.5 or math.abs(y - position.Y) > 0.5 then
		if animate then
			Tween(main, { Position = UDim2.fromOffset(x, y) }, 0.25, Enum.EasingStyle.Quint)
		else
			main.Position = UDim2.fromOffset(x, y)
		end
	end
end

-- back to the middle of the screen
function Window:CenterWindow()
	local main = self._main
	if main.AnchorPoint.X == 0 then
		local position, size = LocalPosition(main, self._gui), main.AbsoluteSize
		main.AnchorPoint = Vector2.new(0.5, 0.5)
		main.Position = UDim2.fromOffset(position.X + size.X / 2, position.Y + size.Y / 2)
	end
	if self._animate then
		Tween(main, { Position = UDim2.fromScale(0.5, 0.5) }, 0.3, Enum.EasingStyle.Quint)
	else
		main.Position = UDim2.fromScale(0.5, 0.5)
	end
end

function Window:SetKeepOnScreen(on)
	self._keepOnScreen = on ~= false
	self:_pullOnScreen(true)
end

function Window:SetLockPosition(on)
	self._lockPosition = on == true
end

-- 1 = normal size. multiplies the automatic fit
function Window:SetUIScale(multiplier)
	self._scaleMultiplier = math.clamp(tonumber(multiplier) or 1, 0.5, 1.5)
	self:_fitToScreen()
end

function Window:SetAnimations(on)
	self._animate = on ~= false
end

function Window:SetNotifications(on)
	self._notificationsOff = on == false
end

function Window:SetRainbow(on)
	self.Theme.Rainbow = on == true
	self:_refreshAccentBar()
	if self._rainbowToggle and not self._rainbowToggle._removed and self._rainbowToggle.value ~= self.Theme.Rainbow then
		self._rainbowToggle:Set(self.Theme.Rainbow, true)
	end
end

-- Script status ------------------------------------------------------------------

local Statuses = {
	working = { text = "Working", color = RGB(112, 208, 92) },
	updating = { text = "Updating", color = RGB(255, 165, 40) },
	patched = { text = "Patched", color = RGB(226, 72, 72) },
}

local function ResolveStatus(state, note)
	local text, color
	if type(state) == "table" then
		local s = LowerKeys(state)
		note = Pick(s, note, "note", "description")
		text = Pick(s, nil, "text", "label")
		color = ToColor3(Pick(s, nil, "color"))
		state = Pick(s, nil, "state", "status")
	end
	local key = string.lower(tostring(state or ""))
	local preset = Statuses[key]
	if not preset and not text then
		warn("[Onyx] unknown status '" .. tostring(state) .. "' (use working, updating or patched)")
	end
	return {
		state = key,
		text = text or (preset and preset.text) or tostring(state),
		color = color or (preset and preset.color) or RGB(140, 140, 140),
		note = note,
	}
end

-- state: "working" | "updating" | "patched" | { text, color, note }. nil clears it.
function Window:SetStatus(state, note)
	if state == nil then
		self.status = nil
		if self._statusTag then
			self._statusTag:Remove()
			self._statusTag = nil
		end
		self:_eachStatusRow(function(row)
			row:Set(nil)
		end)
		return
	end
	local status = ResolveStatus(state, note)
	self.status = status
	if self._showStatusTag then
		if not self._statusTag then
			self._statusTag = self:_statusBadge(self._tagList, false)
			self._statusTag.frame.LayoutOrder = 99
		end
		self._statusTag:Set(status)
	end
	self:_eachStatusRow(function(row)
		row:Set(status)
	end)
	return status
end

function Window:_eachStatusRow(fn)
	if self._statusRow then
		fn(self._statusRow)
	end
	for i = #(self._statusRows or {}), 1, -1 do
		local row = self._statusRows[i]
		if row.root.Parent then
			fn(row)
		else
			table.remove(self._statusRows, i)
		end
	end
end

-- Discord -------------------------------------------------------------------------

-- copies the invite and, if the executor can, pops it open in the discord app
function Window:OpenDiscord(invite, quiet)
	local code = DiscordCode(invite or self.discord)
	if not code then
		warn("[Onyx] no discord invite set")
		return false
	end
	local link = "https://discord.gg/" .. code
	local copied = SetClipboard(link)
	local send = (syn and syn.request) or http_request or request or (fluxus and fluxus.request)
	if type(send) == "function" then
		task.spawn(pcall, send, {
			Url = "http://127.0.0.1:6463/rpc?v=1",
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json", Origin = "https://discord.com" },
			Body = HttpService:JSONEncode({ cmd = "INVITE_BROWSER", nonce = HttpService:GenerateGUID(false), args = { code = code } }),
		})
	end
	if not quiet then
		self:Notify({ title = "Discord", content = copied and self:_tf("Invite copied: {link}", { link = link }) or link, duration = 5 })
	end
	return copied
end

-- Discord prompt ------------------------------------------------------------------

-- "join our discord" card over the menu. both buttons can count down before they unlock
function Window:ShowDiscordPrompt(props)
	if type(props) == "string" then
		props = { invite = props }
	end
	local p = LowerKeys(type(props) == "table" and props or {})
	local code = DiscordCode(Pick(p, self.discord, "invite", "link", "url", "code"))
	if not code then
		warn("[Onyx] ShowDiscordPrompt needs an invite")
		return nil
	end
	local link = "https://discord.gg/" .. code
	local once = Pick(p, false, "once") == true
	local seenPath = "Onyx/Seen/discord-" .. SafeName(code) .. ".txt"
	if once and FileSystem.Available() and isfile(seenPath) then
		return nil
	end

	local joinText = self:_t(Pick(p, "Join Discord", "jointext", "joinbutton"))
	local continueText = self:_t(Pick(p, "Continue", "continuetext", "continuebutton"))
	local joinLeft = tonumber(Pick(p, 0, "joindelay")) or 0
	local continueLeft = tonumber(Pick(p, 3, "continuedelay", "delay")) or 0
	local closeOnJoin = Pick(p, false, "closeonjoin") == true
	local onJoin = Pick(p, nil, "onjoin")
	local onContinue = Pick(p, nil, "oncontinue", "callback")

	local prompt = { _window = self, dismissable = false, invite = link }
	local closed, waiting, copiedUntil = false, {}, 0

	local backdrop = Create("TextButton", {
		Name = "DiscordPrompt",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Parent = self._popupLayer,
	})
	Tween(backdrop, { BackgroundTransparency = 0.45 }, 0.2)

	local card, fill = self:_rim({ Size = UDim2.fromOffset(360, 0), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = backdrop }, "Panel")
	List(fill, 0)
	self:_frame({ Size = UDim2.new(1, 0, 0, 2), LayoutOrder = 0, Parent = fill }, { BackgroundColor3 = "Accent" })
	local body = self:_frame({ Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = fill })
	Padding(body, 16, 16, 16, 16)
	List(body, 12)

	-- logo + title
	local header = self:_frame({ Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = 1, Parent = body })
	List(header, 8, Enum.FillDirection.Horizontal, { VerticalAlignment = Enum.VerticalAlignment.Center })
	DiscordIcon(18, header).LayoutOrder = 1
	local title = self:_label({
		Text = Pick(p, nil, "title") and self:_t(Pick(p, nil, "title")) or self:_tf("Join the {name} Discord", { name = self.name }),
		Size = UDim2.new(1, -26, 1, 0),
		TextSize = 15,
		TextTruncate = Enum.TextTruncate.AtEnd,
		LayoutOrder = 2,
		Parent = header,
	}, "Text")
	prompt._title = title

	local description = Pick(p, "Get updates, presets and support. Join Discord copies the invite to your clipboard.", "content", "description", "text")
	if description ~= "" then
		self:_label({ Text = self:_t(description), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, TextSize = 12, TextWrapped = true, LayoutOrder = 2, Parent = body }, "TextDim")
	end

	-- the invite itself, click to copy
	local linkOuter, linkFill = self:_box(body, UDim2.new(1, 0, 0, 30), nil, "Background")
	linkOuter.LayoutOrder = 3
	local linkLabel = self:_label({ Text = link, Size = UDim2.fromScale(1, 1), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, Parent = linkFill }, "Accent")
	prompt._link = linkLabel
	local linkHit = self:_hitbox(linkOuter)
	Hover(self, linkHit, function()
		self:_paint(linkOuter, { BackgroundColor3 = "BorderLight" })
	end, function()
		self:_paint(linkOuter, { BackgroundColor3 = "Outline" })
	end)
	linkHit.Activated:Connect(function()
		if SetClipboard(link) then
			linkLabel.Text = self:_t("copied to clipboard")
			copiedUntil = os.clock() + 1.5
		end
	end)

	-- buttons
	local row = self:_frame({ Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = 4, Parent = body })
	local function promptButton(position, fillToken, textToken)
		local outer, inner = self:_box(row, UDim2.new(0.5, -4, 1, 0), position, fillToken)
		local label = self:_label({ Size = UDim2.fromScale(1, 1), TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, Parent = inner }, textToken)
		local hit = self:_hitbox(outer)
		Hover(self, hit, function()
			self:_paint(outer, { BackgroundColor3 = "BorderLight" })
		end, function()
			self:_paint(outer, { BackgroundColor3 = "Outline" })
		end)
		return hit, label, inner
	end
	local white = function()
		return Color3.new(1, 1, 1)
	end
	local joinHit, joinLabel, joinFill = promptButton(UDim2.new(), function()
		return DISCORD_BLURPLE
	end, white)
	local continueHit, continueLabel = promptButton(UDim2.new(0.5, 4, 0, 0), "Element", "Text")
	prompt._join, prompt._continue = joinLabel, continueLabel

	local function paintButtons()
		if os.clock() >= copiedUntil and linkLabel.Text ~= link then
			linkLabel.Text = link
		end
		local joinReady, continueReady = joinLeft <= 0, continueLeft <= 0
		if os.clock() < copiedUntil and joinReady then
			joinLabel.Text = self:_t("Invite copied")
		else
			joinLabel.Text = joinReady and joinText or (joinText .. " (" .. math.ceil(joinLeft) .. ")")
		end
		continueLabel.Text = continueReady and continueText or (continueText .. " (" .. math.ceil(continueLeft) .. ")")
		joinLabel.TextTransparency = joinReady and 0 or 0.45
		joinFill.BackgroundTransparency = joinReady and 0 or 0.35
		continueLabel.TextTransparency = continueReady and 0 or 0.55
	end
	paintButtons()

	local ticker = RunService.Heartbeat:Connect(function(dt)
		joinLeft = joinLeft - dt
		continueLeft = continueLeft - dt
		paintButtons()
	end)
	table.insert(self._connections, ticker)

	function prompt:Close()
		if closed then
			return
		end
		closed = true
		ticker:Disconnect()
		local window = prompt._window
		local index = IndexOf(window._popups, prompt)
		if index then
			table.remove(window._popups, index)
		end
		if once and FileSystem.Available() then
			pcall(function()
				FileSystem.EnsureFolder("Onyx/Seen")
				writefile(seenPath, link)
			end)
		end
		card.Visible = false
		local tween = Tween(backdrop, { BackgroundTransparency = 1 }, 0.15)
		tween.Completed:Connect(function()
			backdrop:Destroy()
		end)
		for _, thread in ipairs(waiting) do
			task.spawn(thread)
		end
		waiting = {}
	end

	-- yields until the prompt is closed, handy if you want your script to wait for Continue
	function prompt:Wait()
		if not closed then
			local thread = coroutine.running()
			table.insert(waiting, thread)
			coroutine.yield()
		end
	end

	function prompt:IsOpen()
		return not closed
	end

	joinHit.Activated:Connect(function()
		if closed or joinLeft > 0 then
			return
		end
		self:OpenDiscord(link, true)
		copiedUntil = os.clock() + 2
		paintButtons()
		Call(onJoin)
		if closeOnJoin then
			prompt:Close()
		end
	end)
	continueHit.Activated:Connect(function()
		if closed or continueLeft > 0 then
			return
		end
		prompt:Close()
		Call(onContinue)
	end)

	self:_fitCard(card, 360)
	table.insert(self._popups, prompt)
	return prompt
end

-- content fades in from the background colour
function Window:_fadeContent(delay, duration)
	local cover = self._cover
	if not cover then
		return
	end
	local animation = self._animation
	cover.BackgroundTransparency = 0
	cover.Visible = true
	task.delay(delay, function()
		if self._animation ~= animation or self.unloaded then
			return
		end
		local tween = Tween(cover, { BackgroundTransparency = 1 }, duration, Enum.EasingStyle.Quad)
		tween.Completed:Connect(function()
			if self._animation == animation then
				cover.Visible = false
			end
		end)
	end)
end

-- the big entrance after the loading screen: the window glides up while it grows,
-- the accent line sweeps across and the content fades in
function Window:_playIntro()
	if self.unloaded or self._keyLocked then
		return
	end
	local main = self._main
	self.visible = true
	self._animation = (self._animation or 0) + 1
	main.Visible = true
	self:_refreshPill()
	if not self._animate then
		self._uiScale.Scale = self._scale
		return
	end
	local home = main.Position
	main.Position = home + UDim2.fromOffset(0, 26)
	self._uiScale.Scale = self._scale * 0.86
	Tween(main, { Position = home }, 0.6, Enum.EasingStyle.Quint)
	Tween(self._uiScale, { Scale = self._scale }, 0.6, Enum.EasingStyle.Quint)
	if self._accentBar then
		self._accentBar.Size = UDim2.new(0, 0, 0, 2)
		Tween(self._accentBar, { Size = UDim2.new(1, 0, 0, 2) }, 0.7, Enum.EasingStyle.Quint)
	end
	self:_fadeContent(0.15, 0.45)
end

-- ESP preview -----------------------------------------------------------------------

-- a panel docked next to the window with a dummy player, showing what the ESP will
-- look like: box, name, health bar, distance, tracer and chams. it only draws a
-- picture, the real ESP is still your script's job.
-- bind = { box = "MyBoxToggleFlag", boxColor = "MyColourFlag", ... } keeps it in sync
-- with your own toggles and colour pickers.
local EspDefaults = {
	box = true, name = true, health = true, distance = true, tracer = false, chams = false,
	boxColor = Color3.fromRGB(255, 255, 255),
	nameColor = Color3.fromRGB(255, 255, 255),
	tracerColor = Color3.fromRGB(255, 255, 255),
	chamsColor = Color3.fromRGB(255, 60, 60),
	healthAmount = 72,
	playerName = "Enemy",
	distanceText = "34m",
}

-- option names people are likely to use, mapped onto ours
local EspAliases = {
	boxes = "box", names = "name", healthbar = "health", distances = "distance", tracers = "tracer",
	highlight = "chams", highlights = "chams", color = "boxColor", colour = "boxColor",
	boxcolour = "boxColor", namecolour = "nameColor", tracercolour = "tracerColor", chamscolour = "chamsColor",
	boxcolor = "boxColor", namecolor = "nameColor", tracercolor = "tracerColor", chamscolor = "chamsColor",
	healthamount = "healthAmount", playername = "playerName", distancetext = "distanceText",
}

local function EspKey(key)
	key = tostring(key)
	return EspAliases[string.lower(key)] or (EspDefaults[key] ~= nil and key) or (EspDefaults[string.lower(key)] ~= nil and string.lower(key)) or key
end

function Window:CreateESPPreview(props)
	local window = self
	local p = type(props) == "table" and props or {}
	local options = {}
	for key, value in pairs(EspDefaults) do
		options[key] = value
	end
	local bind = {}
	for key, value in pairs(p) do
		local lower = string.lower(tostring(key))
		if lower == "bind" or lower == "flags" then
			for option, flag in pairs(value) do
				bind[EspKey(option)] = flag
			end
		elseif lower ~= "title" and lower ~= "open" and lower ~= "visible" then
			options[EspKey(key)] = value
		end
	end
	local lp = LowerKeys(p)
	local preview = { options = options, bind = bind }
	local width, height = 180, 250

	local panel, fill = self:_rim({ Name = "ESPPreview", Size = UDim2.fromOffset(width, 0), ZIndex = 12, Visible = false, Parent = self._gui }, "Panel")
	local scaler = Create("UIScale", { Scale = self._scale, Parent = panel })
	List(fill, 0)
	self:_frame({ Size = UDim2.new(1, 0, 0, 2), LayoutOrder = 0, Parent = fill }, { BackgroundColor3 = "Accent" })
	local header = self:_frame({ Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = 1, Parent = fill })
	local title = self:_label({ Size = UDim2.new(1, -30, 1, 0), Position = UDim2.fromOffset(8, 0), Parent = header }, "Text")
	self:_text(title, Pick(lp, "ESP preview", "title"))
	local close = Create("TextButton", { Text = "x", TextSize = 13, AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -24, 0, 0), Parent = header })
	self:_paint(close, { TextColor3 = "TextDim", FontFace = "Font" })

	local stageBox = self:_frame({ Size = UDim2.new(1, 0, 0, height - 30), BackgroundTransparency = 1, LayoutOrder = 2, Parent = fill })
	Padding(stageBox, 0, 8, 8, 8)
	local _, stage = self:_box(stageBox, UDim2.fromScale(1, 1), nil, "Background")
	stage.ClipsDescendants = true

	-- dummy player, blocky R6 shape
	local figure = self:_frame({ Name = "Figure", Size = UDim2.fromOffset(60, 136), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 4), BackgroundTransparency = 1, Parent = stage })
	local parts = {}
	local function limb(x, y, w, h)
		local part = Create("Frame", { BorderSizePixel = 0, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Parent = figure })
		table.insert(parts, part)
		return part
	end
	limb(19, 0, 22, 22) -- head
	limb(12, 24, 36, 44) -- torso
	limb(0, 24, 11, 44) -- arms
	limb(49, 24, 11, 44)
	limb(12, 69, 17, 67) -- legs
	limb(31, 69, 17, 67)

	-- box: black edge with the colour inside, like most cheat esp
	local box = self:_frame({ Name = "Box", Size = UDim2.fromOffset(76, 150), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 4), BackgroundTransparency = 1, Parent = stage })
	local edges = {}
	for _, spec in ipairs({
		{ UDim2.new(1, 0, 0, 3), UDim2.new() },
		{ UDim2.new(1, 0, 0, 3), UDim2.new(0, 0, 1, -3) },
		{ UDim2.new(0, 3, 1, 0), UDim2.new() },
		{ UDim2.new(0, 3, 1, 0), UDim2.new(1, -3, 0, 0) },
	}) do
		local outer = Create("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.new(0, 0, 0), Size = spec[1], Position = spec[2], Parent = box })
		local inner = Create("Frame", { BorderSizePixel = 0, Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1), Parent = outer })
		table.insert(edges, inner)
	end
	local nameLabel = self:_label({ Size = UDim2.new(1, 40, 0, 14), Position = UDim2.new(0, -20, 0, -17), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.4, Parent = box })
	local distanceLabel = self:_label({ Size = UDim2.new(1, 40, 0, 14), Position = UDim2.new(0, -20, 1, 3), TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.4, Parent = box })
	local healthBack = Create("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.new(0, 0, 0), Size = UDim2.new(0, 4, 1, 0), Position = UDim2.fromOffset(-7, 0), Parent = box })
	local healthFill = Create("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 1, 1, -1), Parent = healthBack })
	local tracer = Create("Frame", { Name = "Tracer", BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.new(0, 1, 0, 40), Position = UDim2.new(0.5, 0, 1, 18), Parent = box })
	preview._figure, preview._box, preview._name, preview._distance, preview._health, preview._tracer = figure, box, nameLabel, distanceLabel, healthBack, tracer

	local function color(value, fallback)
		return ToColor3(value, fallback)
	end

	function preview:_render()
		local o = self.options
		box.Visible = o.box == true or o.name == true or o.distance == true or o.health == true or o.tracer == true
		for _, edge in ipairs(edges) do
			edge.Parent.Visible = o.box == true
			edge.BackgroundColor3 = color(o.boxColor, EspDefaults.boxColor)
		end
		nameLabel.Visible = o.name == true
		nameLabel.Text = tostring(o.playerName)
		nameLabel.TextColor3 = color(o.nameColor, EspDefaults.nameColor)
		window._themed[nameLabel] = { FontFace = "Font" }
		distanceLabel.Visible = o.distance == true
		distanceLabel.Text = tostring(o.distanceText)
		distanceLabel.TextColor3 = color(o.nameColor, EspDefaults.nameColor)
		window._themed[distanceLabel] = { FontFace = "Font" }
		healthBack.Visible = o.health == true
		local amount = math.clamp(tonumber(o.healthAmount) or 100, 0, 100) / 100
		healthFill.Size = UDim2.new(1, -2, amount, -2)
		healthFill.BackgroundColor3 = Color3.fromRGB(230, 60, 60):Lerp(Color3.fromRGB(90, 220, 90), amount)
		tracer.Visible = o.tracer == true
		tracer.BackgroundColor3 = color(o.tracerColor, EspDefaults.tracerColor)
		local chams = o.chams == true
		local chamsColor = color(o.chamsColor, EspDefaults.chamsColor)
		for _, part in ipairs(parts) do
			part.BackgroundColor3 = chams and chamsColor or Color3.fromRGB(78, 80, 88)
			part.BackgroundTransparency = chams and 0.25 or 0
		end
	end

	function preview:Set(key, value)
		if type(key) == "table" then
			for k, v in pairs(key) do
				self.options[EspKey(k)] = v
			end
		else
			self.options[EspKey(key)] = value
		end
		self:_render()
	end

	function preview:Get(key)
		return self.options[EspKey(key)]
	end

	-- sits next to the window: right side if there's room, otherwise left, otherwise inside
	function preview:_place()
		local main = window._main
		local screen = window._gui.AbsoluteSize
		local position, size = LocalPosition(main, window._gui), main.AbsoluteSize
		local scale = window._scale
		scaler.Scale = scale
		local w = width * scale
		local x = position.X + size.X + 8
		if screen.X > 0 and x + w > screen.X then
			x = position.X - w - 8
			if x < 0 then
				x = position.X + size.X - w - 8
			end
		end
		panel.Position = UDim2.fromOffset(x, position.Y)
	end

	function preview:Show()
		self.open = true
		self:_render()
		self:_place()
		panel.Visible = window.visible and not window._loadingScreen
	end

	function preview:Hide()
		self.open = false
		panel.Visible = false
	end

	function preview:Toggle()
		if self.open then
			self:Hide()
		else
			self:Show()
		end
	end

	function preview:IsOpen()
		return self.open == true
	end

	function preview:Destroy()
		self.open = false
		panel:Destroy()
		local index = IndexOf(window._previews, self)
		if index then
			table.remove(window._previews, index)
		end
	end
	preview.Remove = preview.Destroy
	preview.panel = panel

	-- pull bound values from flags that already exist
	function preview:_sync(flag)
		for option, boundFlag in pairs(self.bind) do
			if flag == nil or boundFlag == flag then
				local value = window:Get(boundFlag)
				if value ~= nil then
					if typeof(value) == "table" and value[1] ~= nil then
						value = value[1]
					end
					self.options[option] = value
				end
			end
		end
		self:_render()
	end

	close.Activated:Connect(function()
		preview:Hide()
	end)
	window:_connect(RunService.RenderStepped, function()
		if preview.open and panel.Parent then
			panel.Visible = window.visible and not window._loadingScreen
			if panel.Visible then
				preview:_place()
			end
		end
	end)
	table.insert(window._previews, preview)
	preview:_sync()
	if Pick(lp, false, "open", "visible") == true then
		preview:Show()
	end
	return preview
end

-- Loading screen --------------------------------------------------------------------

-- card with the hub name and a progress bar, shown before the menu opens.
-- automatic (fills over `duration`, or while `images` download) or driven by you
-- with SetLoading / FinishLoading
function Window:_showLoading(spec)
	local o = type(spec) == "table" and LowerKeys(spec) or {}
	local manual = Pick(o, false, "manual") == true
	self._loadingScreen = true
	self._afterLoading = self._afterLoading or {}
	self._main.Visible = false
	self:_refreshPill()
	if self._infoBar then
		self._infoBar.Visible = false
	end

	local layer = self:_frame({ Name = "Loading", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 40, Parent = self._gui })
	local card, fill = self:_rim({ Size = UDim2.fromOffset(300, 0), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 14), Parent = layer }, "Panel")
	if self._scale ~= 1 then
		Create("UIScale", { Scale = self._scale, Parent = card })
	end
	List(fill, 0)
	self:_frame({ Size = UDim2.new(1, 0, 0, 2), LayoutOrder = 0, Parent = fill }, { BackgroundColor3 = "Accent" })
	local body = self:_frame({ Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = fill })
	Padding(body, 14, 16, 14, 16)
	List(body, 8)

	local header = self:_frame({ Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = 1, Parent = body })
	List(header, 8, Enum.FillDirection.Horizontal, { VerticalAlignment = Enum.VerticalAlignment.Center })
	local logo = IconImage(Pick(o, nil, "logo", "icon", "image"))
	if logo then
		Create("ImageLabel", { Image = logo, BackgroundTransparency = 1, Size = UDim2.fromOffset(20, 20), LayoutOrder = 1, Parent = header })
	end
	self:_label({ Text = tostring(Pick(o, self.name, "title")), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AUTO_X, TextSize = 15, LayoutOrder = 2, Parent = header }, "Accent")
	local subtitle = Pick(o, self.subtitle, "subtitle")
	if subtitle then
		self:_label({ Text = self:_t(subtitle), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AUTO_X, TextSize = 12, LayoutOrder = 3, Parent = header }, "TextDim")
	end

	local _, track = self:_box(body, UDim2.new(1, 0, 0, 6), nil, "Background")
	track.Parent.LayoutOrder = 2
	local bar = self:_frame({ Name = "Bar", Size = UDim2.fromScale(0, 1), Parent = track }, { BackgroundColor3 = "Accent" })

	local footer = self:_frame({ Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, LayoutOrder = 3, Parent = body })
	local status = self:_label({ Text = self:_t(Pick(o, manual and "Loading..." or "Authenticating...", "text", "status")), Size = UDim2.new(1, -40, 1, 0), TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd, Parent = footer }, "TextDim")
	local percent = self:_label({ Text = "0%", Size = UDim2.new(0, 40, 1, 0), Position = UDim2.new(1, -40, 0, 0), TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, Parent = footer }, "Text")

	Tween(card, { Position = UDim2.fromScale(0.5, 0.5) }, 0.35, Enum.EasingStyle.Quint)
	self._loader = { layer = layer, card = card, bar = bar, status = status, percent = percent, progress = 0 }

	local duration = tonumber(Pick(o, 1.5, "duration", "time")) or 1.5
	local images = Pick(o, nil, "images", "preload")
	local timeout = tonumber(Pick(o, 30, "timeout")) or 30
	-- automatic mode walks through these, each gets an equal part of the bar
	local steps = Pick(o, { "Authenticating...", "Loading features..." }, "steps")
	if type(steps) ~= "table" then
		steps = { tostring(steps) }
	end
	task.spawn(function()
		if manual then
			if type(images) == "table" and #images > 0 then
				self:PreloadImages(images)
			end
		end
		if manual then
			-- you call FinishLoading. this is just so nobody gets stuck on it
			local started = os.clock()
			while self._loadingScreen and not self.unloaded and os.clock() - started < timeout do
				task.wait(0.1)
			end
		else
			local phases = {}
			for _, text in ipairs(steps) do
				table.insert(phases, { text = text })
			end
			if type(images) == "table" and #images > 0 then
				-- pictures download after the first step
				table.insert(phases, math.min(2, #phases + 1), { images = images })
			end
			if #phases == 0 then
				phases = { { text = "Loading..." } }
			end
			local timed = 0
			for _, phase in ipairs(phases) do
				if phase.text then
					timed = timed + 1
				end
			end
			local share = 1 / #phases
			for index, phase in ipairs(phases) do
				if not self._loadingScreen or self.unloaded then
					return
				end
				local from = (index - 1) * share
				if phase.images then
					Onyx:PreloadImages(phase.images, function(done, total)
						self:SetLoading(self:_tf("Loading images {done}/{total}", { done = done, total = total }), from + share * done / total)
					end)
				else
					self:SetLoading(phase.text, nil)
					local length = duration / math.max(1, timed)
					local ticks = math.max(1, math.floor(length / 0.05))
					for i = 1, ticks do
						if not self._loadingScreen or self.unloaded then
							return
						end
						self:SetLoading(nil, from + share * (i / ticks))
						task.wait(length / ticks)
					end
				end
			end
		end
		self:FinishLoading()
	end)
end

-- text and/or progress (0 to 1). nil leaves that part alone
function Window:SetLoading(text, progress)
	local loader = self._loader
	if not loader then
		return
	end
	if text ~= nil then
		loader.status.Text = self:_t(tostring(text))
	end
	if type(progress) == "number" then
		progress = math.clamp(progress, 0, 1)
		loader.progress = progress
		Tween(loader.bar, { Size = UDim2.fromScale(progress, 1) }, 0.12)
		loader.percent.Text = math.floor(progress * 100 + 0.5) .. "%"
	end
end

-- fades the loading card out and opens the menu
function Window:FinishLoading()
	local loader = self._loader
	if not loader or not self._loadingScreen then
		return
	end
	self._loader = nil
	loader.bar.Size = UDim2.fromScale(1, 1)
	loader.percent.Text = "100%"
	loader.status.Text = self:_t("Ready")
	local fade = 0.25
	for _, item in ipairs(loader.layer:GetDescendants()) do
		if item:IsA("GuiObject") then
			local goals = { BackgroundTransparency = 1 }
			if item:IsA("TextLabel") or item:IsA("TextButton") or item:IsA("TextBox") then
				goals.TextTransparency = 1
			elseif item:IsA("ImageLabel") or item:IsA("ImageButton") then
				goals.ImageTransparency = 1
			end
			Tween(item, goals, fade)
		end
	end
	Tween(loader.card, { Position = UDim2.new(0.5, 0, 0.5, -10) }, fade, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.delay(fade, function()
		loader.layer:Destroy()
	end)
	self._loadingScreen = false
	task.delay(fade * 0.6, function()
		-- start while the card is still fading so it flows into the menu
		if not self._loadingScreen and self.visible ~= false then
			self:_playIntro()
		end
	end)
	if self._infoBar then
		self:SetInfoBar(self.infoBarVisible)
	end
	local queue = self._afterLoading or {}
	self._afterLoading = {}
	for _, fn in ipairs(queue) do
		task.spawn(fn)
	end
end

function Window:IsLoading()
	return self._loadingScreen == true
end

-- runs fn now, or once the loading screen is gone
function Window:_whenLoaded(fn)
	if self._loadingScreen then
		table.insert(self._afterLoading, fn)
	else
		task.defer(fn)
	end
end

-- downloads/caches a list of images up front (yields until done). with the loading
-- screen up it shows the progress there. returns how many loaded and the total
function Window:PreloadImages(list, onProgress)
	return Onyx:PreloadImages(list, function(done, total, ...)
		if self._loadingScreen then
			self:SetLoading(self:_tf("Loading images {done}/{total}", { done = done, total = total }), done / total)
		end
		Call(onProgress, done, total, ...)
	end)
end

-- Info bar --------------------------------------------------------------------------

local InfoFields = { "fps", "ping", "executor", "time" }

function Window:_buildInfoBar(spec)
	local o = type(spec) == "table" and LowerKeys(spec) or {}
	local fields = Pick(o, InfoFields, "fields", "show")
	local corner = string.lower(tostring(Pick(o, "top-right", "position", "corner")))
	local right = string.find(corner, "right") ~= nil
	local bottom = string.find(corner, "bottom") ~= nil
	local topInset = GuiService:GetGuiInset().Y

	local bar, row, fitBar = self:_floatingBox({
		Name = "InfoBar",
		Size = UDim2.new(),
		AnchorPoint = Vector2.new(right and 1 or 0, bottom and 1 or 0),
		Position = UDim2.new(right and 1 or 0, right and -10 or 10, bottom and 1 or 0, bottom and -10 or topInset + 10),
		ZIndex = 14,
		Parent = self._gui,
	})
	Padding(row, 4, 8, 4, 8)
	List(row, 0, Enum.FillDirection.Horizontal, { VerticalAlignment = Enum.VerticalAlignment.Center })
	local title = self:_label({ Text = tostring(Pick(o, self.name, "title", "name")), Size = UDim2.new(), AutomaticSize = AUTO_XY, TextSize = 12, LayoutOrder = 1, Parent = row }, "Accent")
	local info = self:_label({ Size = UDim2.new(), AutomaticSize = AUTO_XY, TextSize = 12, LayoutOrder = 2, Parent = row }, "Text")
	self._infoBar, self._infoText, self._infoTitle = bar, info, title

	local executor = ExecutorName()
	-- Roblox doesn't let client scripts see where the server is, so region is
	-- whatever you pass in (a string, or a function that returns one)
	local regionOption = Pick(o, nil, "region")
	local frames, since = 0, os.clock()
	local fps = 0
	local function refresh()
		local parts = {}
		for _, field in ipairs(fields) do
			if type(field) == "function" then
				local ok, value = pcall(field)
				field = ""
				if ok and value ~= nil then
					table.insert(parts, tostring(value))
				end
			end
			field = string.lower(tostring(field))
			if field == "fps" then
				table.insert(parts, fps .. " fps")
			elseif field == "ping" then
				local ping = GetPing()
				table.insert(parts, ping and (math.floor(ping + 0.5) .. " ms") or "-- ms")
			elseif field == "region" then
				if type(regionOption) == "function" then
					local ok, value = pcall(regionOption)
					if ok and value ~= nil then
						table.insert(parts, tostring(value))
					end
				elseif regionOption ~= nil then
					table.insert(parts, tostring(regionOption))
				end
			elseif field == "executor" then
				table.insert(parts, executor)
			elseif field == "time" then
				table.insert(parts, ClockText())
			elseif field == "player" and LocalPlayer then
				table.insert(parts, LocalPlayer.DisplayName)
			end
		end
		info.Text = "  |  " .. table.concat(parts, "  |  ")
		fitBar()
	end
	refresh()
	self:_connect(RunService.RenderStepped, function()
		frames = frames + 1
		local now = os.clock()
		if now - since >= 0.5 then
			fps = math.floor(frames / (now - since) + 0.5)
			frames, since = 0, now
			if bar.Visible then
				refresh()
			end
		end
	end)

	-- drag it wherever
	local dragStart, dragOrigin
	self:_draggable(nil, self:_hitbox(bar), function(position)
		if not dragStart then
			dragStart, dragOrigin = position, LocalPosition(bar, self._gui)
			bar.AnchorPoint = Vector2.new(0, 0)
		end
		local delta = position - dragStart
		local screen, size = self._gui.AbsoluteSize, bar.AbsoluteSize
		local x, y = dragOrigin.X + delta.X, dragOrigin.Y + delta.Y
		if screen.X > 0 then
			x = math.clamp(x, 0, math.max(0, screen.X - size.X))
			y = math.clamp(y, 0, math.max(0, screen.Y - size.Y))
		end
		bar.Position = UDim2.fromOffset(x, y)
	end, function()
		dragStart = nil
	end)
end

function Window:SetInfoBar(visible)
	visible = visible ~= false
	if visible and not self._infoBar then
		self:_buildInfoBar(self._infoBarSpec)
	end
	if self._infoBar then
		self._infoBar.Visible = visible and not self._keyLocked and not self._loadingScreen
	end
	self.infoBarVisible = visible
	if self._infoToggle and self._infoToggle.value ~= visible then
		self._infoToggle:Set(visible)
	end
end

function Window:GetStatus()
	return self.status
end

-- reads a status file. accepts "patched", "updating: fixing esp" (note after a colon or on
-- the next lines) or json like {"status": "working", "note": "..."}
local function ParseStatus(body)
	body = string.gsub(tostring(body or ""), "^%s+", "")
	body = string.gsub(body, "%s+$", "")
	if body == "" then
		return nil
	end
	if string.sub(body, 1, 1) == "{" then
		local ok, data = pcall(function()
			return HttpService:JSONDecode(body)
		end)
		if ok and type(data) == "table" then
			local d = LowerKeys(data)
			return Pick(d, nil, "status", "state"), Pick(d, nil, "note", "description", "message")
		end
		return nil
	end
	local first, rest = string.match(body, "^([^\n]*)\n?(.*)$")
	local state, note = string.match(first, "^%s*([%w_]+)%s*[:%-|]%s*(.-)%s*$")
	if not state then
		state = string.match(first, "^%s*([%w_]+)")
	end
	rest = string.gsub(rest or "", "^%s+", "")
	if rest ~= "" then
		note = (note and note ~= "") and (note .. "\n" .. rest) or rest
	end
	if note == "" then
		note = nil
	end
	return state, note
end

-- pulls the status from a url (raw github file, pastebin, your api...) and optionally keeps polling
function Window:_watchStatus(url, every)
	task.spawn(function()
		local last
		while not self.unloaded do
			local ok, body = pcall(function()
				return game:HttpGet(url)
			end)
			if ok then
				local state, note = ParseStatus(body)
				local key = tostring(state) .. "\0" .. tostring(note)
				if state and key ~= last then
					last = key
					self:SetStatus(string.lower(state), note)
				end
			else
				warn("[Onyx] couldn't fetch status from " .. tostring(url))
			end
			if not every or every <= 0 then
				break
			end
			task.wait(math.max(every, 10))
		end
	end)
end

-- Notice / changelog -------------------------------------------------------------

function Window:ShowNotice(props)
	if type(props) == "string" then
		props = { content = props }
	end
	local p = LowerKeys(props)
	return self:Popup({
		title = Pick(p, "Notice", "title"),
		subtitle = Pick(p, nil, "subtitle"),
		icon = Pick(p, nil, "icon"),
		content = Pick(p, "", "content", "text"),
		dismissable = Pick(p, true, "dismissable"),
		options = { { text = Pick(p, "OK", "button"), style = "primary", callback = Pick(p, nil, "callback") } },
	})
end

-- entries: { { version = "1.1", date = "...", changes = { "..." } }, ... } newest first
function Window:ShowChangelog(props)
	local p = LowerKeys(props)
	local entries = Pick(p, nil, "entries", "changes", "versions")
	if not entries and type(props) == "table" and props[1] then
		entries = props
	end
	entries = entries or {}

	local latest = entries[1] and tostring(LowerKeys(entries[1]).version or "") or ""
	local once = Pick(p, false, "once") == true
	local seenPath = "Onyx/Seen/" .. SafeName(Pick(p, self.name, "filename")) .. ".txt"
	if once and FileSystem.Available() and isfile(seenPath) then
		local ok, seen = pcall(readfile, seenPath)
		if ok and seen == latest then
			return nil
		end
	end

	local boxes = {}
	for i, entry in ipairs(entries) do
		local e = LowerKeys(entry)
		local version = tostring(e.version or "")
		if string.match(version, "^%d") then
			version = "v" .. version
		end
		local title = version
		if e.date then
			title = title .. "  " .. tostring(e.date)
		end
		local lines = {}
		for _, change in ipairs(e.changes or {}) do
			table.insert(lines, "- " .. tostring(change))
		end
		boxes[i] = {
			title = title,
			description = #lines > 0 and table.concat(lines, "\n") or e.description,
			accent = i == 1,
		}
	end

	local popup = self:Popup({
		title = Pick(p, "What's new", "title"),
		subtitle = Pick(p, latest ~= "" and self:_tf("Latest: {version}", { version = (string.match(latest, "^%d") and "v" or "") .. latest }) or nil, "subtitle"),
		content = Pick(p, nil, "content", "text"),
		boxes = boxes,
		options = { { text = Pick(p, "Got it", "button"), style = "primary" } },
	})

	if once and FileSystem.Available() then
		pcall(function()
			FileSystem.EnsureFolder("Onyx/Seen")
			writefile(seenPath, latest)
		end)
	end
	return popup
end

-- Key system ---------------------------------------------------------------------

local function Trim(text)
	return (string.gsub(tostring(text or ""), "^%s*(.-)%s*$", "%1"))
end

-- Blocks until a valid key is entered. Returns false if the prompt was closed.
function Window:_runKeySystem(options)
	local o = LowerKeys(options)
	local keys = Pick(o, {}, "keys", "key")
	if type(keys) ~= "table" then
		keys = { keys }
	end
	local fromSite = Pick(o, false, "grabkeyfromsite") == true
	local validate = Pick(o, nil, "validate", "check")
	local link = Pick(o, nil, "url", "link", "keylink", "getkeylink")
	local saveKey = Pick(o, true, "savekey", "remember") ~= false
	local keyPath = "Onyx/Keys/" .. SafeName(Pick(o, self.name, "filename")) .. ".txt"

	local cached
	local function validKeys()
		if not cached then
			cached = {}
			for _, key in ipairs(keys) do
				if fromSite then
					local ok, body = pcall(function()
						return game:HttpGet(key)
					end)
					if ok and body then
						table.insert(cached, Trim(body))
					end
				else
					table.insert(cached, Trim(key))
				end
			end
		end
		return cached
	end

	local function isValid(key)
		key = Trim(key)
		if key == "" then
			return false
		end
		if type(validate) == "function" then
			local ok, result = pcall(validate, key)
			if not ok then
				warn("[Onyx] key check errored: " .. tostring(result))
			elseif result then
				return true
			end
		end
		for _, valid in ipairs(validKeys()) do
			if valid == key then
				return true
			end
		end
		return false
	end

	if saveKey and FileSystem.Available() and isfile(keyPath) then
		local ok, saved = pcall(readfile, keyPath)
		if ok and isValid(saved) then
			return true
		end
	end

	local result
	local layer = self:_frame({
		Name = "KeySystem",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.35,
		Active = true,
		ZIndex = 40,
		Parent = self._gui,
	})
	local card, fill = self:_rim({ Size = UDim2.fromOffset(340, 0), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = layer }, "Panel")
	self:_fitCard(card, 340)
	List(fill, 0)
	self:_frame({ Size = UDim2.new(1, 0, 0, 2), LayoutOrder = 0, Parent = fill }, { BackgroundColor3 = "Accent" })
	local body = self:_frame({ Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = fill })
	Padding(body, 12, 14, 12, 14)
	List(body, 8)

	local header = self:_frame({ Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = 1, Parent = body })
	local titleRow = self:_frame({ Size = UDim2.new(1, -24, 1, 0), BackgroundTransparency = 1, Parent = header })
	List(titleRow, 6, Enum.FillDirection.Horizontal, { VerticalAlignment = Enum.VerticalAlignment.Center })
	self:_label({ Text = self:_t(Pick(o, self.name, "title")), Size = UDim2.fromScale(0, 1), AutomaticSize = AUTO_X, TextSize = 14, LayoutOrder = 1, Parent = titleRow }, "Accent")
	self:_label({ Text = self:_t(Pick(o, "key system", "subtitle")), Size = UDim2.fromScale(0, 1), AutomaticSize = AUTO_X, TextSize = 12, LayoutOrder = 2, Parent = titleRow }, "TextDim")
	local close = Create("TextButton", {
		Name = "Close",
		Text = "x",
		TextSize = 14,
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(20, 18),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Parent = header,
	})
	self:_paint(close, { TextColor3 = "TextDim", FontFace = "Font" })

	local note = Pick(o, nil, "note", "description")
	if note then
		self:_label({ Text = self:_t(note), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, TextSize = 12, TextWrapped = true, LayoutOrder = 2, Parent = body }, "TextDim")
	end

	local inputOuter, inputInner = self:_box(body, UDim2.new(1, 0, 0, 26), nil, "Element")
	inputOuter.LayoutOrder = 3
	local input = self:_textbox({
		Name = "Key",
		Text = "",
		PlaceholderText = self:_t(Pick(o, "enter key", "placeholder")),
		Size = UDim2.new(1, -16, 1, 0),
		Position = UDim2.fromOffset(8, 0),
		Parent = inputInner,
	})

	local message = self:_label({ Name = "Message", Size = UDim2.new(1, 0, 0, 14), TextSize = 12, LayoutOrder = 4, Parent = body }, "TextDim")
	local function say(text, token)
		message.Text = self:_t(text)
		self:_paint(message, { TextColor3 = token or "TextDim" })
	end

	local buttons = self:_frame({ Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = 5, Parent = body })
	List(buttons, 6, Enum.FillDirection.Horizontal, { HorizontalAlignment = Enum.HorizontalAlignment.Right })

	local checking = false
	local function submit()
		if checking or result ~= nil then
			return
		end
		checking = true
		say("checking...")
		local key = Trim(input.Text)
		local ok = isValid(key)
		checking = false
		if ok then
			say("key accepted", "Success")
			if saveKey and FileSystem.Available() then
				pcall(function()
					FileSystem.EnsureFolder("Onyx/Keys")
					writefile(keyPath, key)
				end)
			end
			result = true
		else
			say(key == "" and "enter a key first" or "invalid key", "Error")
			inputOuter.BackgroundColor3 = self.Theme.Error
			Tween(inputOuter, { BackgroundColor3 = self.Theme.Outline }, 0.6)
		end
	end

	if link then
		self:_button(buttons, "get key", "neutral", 1, function()
			if SetClipboard(link) then
				say("link copied to clipboard", "Success")
			else
				say(tostring(link))
			end
		end)
	end
	self:_button(buttons, "check key", "primary", 2, submit)

	input.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			submit()
		end
	end)
	close.Activated:Connect(function()
		result = false
	end)

	while result == nil and not self.unloaded do
		task.wait(0.05)
	end
	layer:Destroy()
	return result == true
end

--------------------------------------------------------------------------------
-- Window construction
--------------------------------------------------------------------------------

local function MountGui(gui)
	local mounted = false
	if type(gethui) == "function" then
		mounted = pcall(function()
			gui.Parent = gethui()
		end) and gui.Parent ~= nil
	end
	if not mounted then
		if syn and type(syn.protect_gui) == "function" then
			pcall(syn.protect_gui, gui)
		end
		mounted = pcall(function()
			gui.Parent = CoreGui
		end) and gui.Parent ~= nil
	end
	if not mounted then
		gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end
end

function Onyx:CreateWindow(props)
	local p = LowerKeys(props)
	local window = setmetatable({}, Window)
	-- not weak tables on purpose, dead instances get cleaned up in ChangeTheme/SetLocale
	window._themed = {}
	window._texts = {}
	window._connections = {}
	window._elements = {}
	window._pending = {}
	window._tabs = {}
	window._notifications = {}
	window._popups = {}
	window._tabCounter = 0
	window.unloaded = false
	window.visible = true
	window.minimised = false

	window.name = Pick(p, "Onyx", "name", "title")
	window.subtitle = Pick(p, nil, "subtitle", "loadingsubtitle")
	window.sidebar = Pick(p, false, "sidebarlayout", "sidebar") == true
	local themeSpec = Pick(p, "default", "theme")
	window.Theme = BuildTheme(themeSpec)
	if type(themeSpec) == "table" then
		window._customTheme = themeSpec
	end
	window.toggleKey = ParseKey(Pick(p, nil, "togglekey", "toggleuikeybind", "keybind")) or Enum.KeyCode.RightShift
	window.locale = Pick(p, nil, "language", "locale") or (LocalPlayer and LocalPlayer.LocaleId) or "en-us"
	window._languageSetting = Pick(p, true, "languagesetting") ~= false
	window._accentSetting = Pick(p, true, "accentsetting") ~= false
	window._keepOnScreen = Pick(p, true, "keeponscreen") ~= false
	window._lockPosition = Pick(p, false, "lockposition") == true
	window._scaleMultiplier = 1
	window._toggleStyle = Pick(p, nil, "togglestyle")
	window._languageCodes = Pick(p, nil, "languages")
	local languageNames = Pick(p, nil, "languagenames")
	if type(languageNames) == "table" then
		window._languageNames = {}
		for code, name in pairs(languageNames) do
			window._languageNames[string.lower(code)] = name
		end
	end
	window._translator = Pick(p, nil, "translator")
	window._translations = {}
	for locale, strings in pairs(Pick(p, {}, "translations") or {}) do
		window._translations[string.lower(locale)] = strings
	end
	window._showName = tostring(Pick(p, window.name, "showname"))
	window._showPill = Pick(p, true, "showpill") ~= false
	local mobile = Pick(p, nil, "mobile")
	if mobile == nil then
		mobile = IsTouchDevice()
	end
	window._mobile = mobile == true
	window._userScale = tonumber(Pick(p, nil, "scale"))
	window._scale = 1
	window._showStatusTag = Pick(p, true, "statustag") ~= false
	window._animate = Pick(p, true, "animations", "animation") ~= false
	window._afterLoading = {}
	window._pulses = {}
	window._previews = {}
	local discord = Pick(p, nil, "discord", "discordinvite")
	if type(discord) == "table" then
		discord = Pick(LowerKeys(discord), nil, "invite", "link", "url", "code")
	end
	window.discord = discord
	window._infoBarSpec = Pick(p, nil, "infobar", "watermark")

	local keyOptions = Pick(p, nil, "keysystem")
	if keyOptions == true then
		keyOptions = Pick(p, {}, "keysettings")
	end
	if type(keyOptions) ~= "table" then
		keyOptions = nil
	end

	-- config saving
	local config = Pick(p, nil, "configuration", "configurationsaving")
	if type(config) == "table" then
		local c = LowerKeys(config)
		if Pick(c, true, "enabled") ~= false then
			-- old style tables (with Enabled) wait for LoadConfiguration() instead of autoloading
			local oldStyle = c.enabled ~= nil
			window._config = {
				autoSave = Pick(c, true, "autosave") ~= false,
				autoLoad = Pick(c, not oldStyle, "autoload") == true,
				fileName = tostring(Pick(c, window.name, "filename")),
				customFolder = Pick(c, nil, "customfolder", "foldername"),
			}
		end
	end

	-- size is in unscaled pixels, UIScale handles small screens
	local size = Pick(p, nil, "size")
	local width = (typeof(size) == "UDim2" and size.X.Offset) or (typeof(size) == "Vector2" and size.X) or (window.sidebar and 660 or 580)
	local height = (typeof(size) == "UDim2" and size.Y.Offset) or (typeof(size) == "Vector2" and size.Y) or 440
	window._size = Vector2.new(width, height)

	-- Root
	local gui = Create("ScreenGui", {
		Name = "Onyx",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
		DisplayOrder = 999,
	})
	pcall(function()
		gui.ScreenInsets = Enum.ScreenInsets.None
	end)
	window._gui = gui

	local main = window:_frame({
		Name = "Main",
		Size = UDim2.fromOffset(width, height),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Active = true,
		Parent = gui,
	}, { BackgroundColor3 = "Outline" })
	window._main = main
	window._uiScale = Create("UIScale", { Scale = 1, Parent = main })

	local edge = window:_frame({ Name = "Edge", Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1), Parent = main }, { BackgroundColor3 = "BorderLight" })
	local body = window:_frame({ Name = "Body", Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1), ClipsDescendants = true, Parent = edge }, { BackgroundColor3 = "Background" })

	-- Accent bar
	local accent = window:_frame({ Name = "Accent", Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), Parent = body })
	window._accentBar = accent
	window._body = body
	window._accentGradient = Create("UIGradient", { Parent = accent })
	window:_refreshAccentBar()
	local lastFrame = 0
	window:_connect(RunService.RenderStepped, function()
		local now = os.clock()
		if window.visible and now - lastFrame >= 1 / 30 then
			lastFrame = now
			if window.Theme.LiveAnimation then
				window:_refreshAccentBar(now * 0.08)
			end
			window:_tickPulses(now)
		end
	end)

	-- Header
	local header = window:_frame({ Name = "Header", Size = UDim2.new(1, 0, 0, HEADER_HEIGHT - 2), Position = UDim2.fromOffset(0, 2), Parent = body }, { BackgroundColor3 = "Header" })
	window:_frame({ Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), Parent = header }, { BackgroundColor3 = "Border" })

	local headerButtons = window.discord and 3 or 2
	local titleRow = window:_frame({ Size = UDim2.new(1, -headerButtons * (window._mobile and 30 or 22) - 16, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1, Parent = header })
	List(titleRow, 6, Enum.FillDirection.Horizontal, { VerticalAlignment = Enum.VerticalAlignment.Center })
	local windowIcon = IconImage(Pick(p, nil, "icon"))
	if windowIcon then
		local icon = Create("ImageLabel", { Image = windowIcon, BackgroundTransparency = 1, Size = UDim2.fromOffset(16, 16), LayoutOrder = 1, Parent = titleRow })
		window:_paint(icon, { ImageColor3 = "Accent" })
	end
	local titleLabel = window:_label({ Size = UDim2.fromScale(0, 1), AutomaticSize = AUTO_X, TextSize = 14, LayoutOrder = 2, Parent = titleRow }, "Accent")
	window:_text(titleLabel, window.name)
	if window.subtitle then
		local subtitleLabel = window:_label({ Size = UDim2.fromScale(0, 1), AutomaticSize = AUTO_X, TextSize = 12, LayoutOrder = 3, Parent = titleRow }, "TextDim")
		window:_text(subtitleLabel, window.subtitle)
	end
	window._tagList = window:_frame({ Size = UDim2.fromScale(0, 1), AutomaticSize = AUTO_X, BackgroundTransparency = 1, LayoutOrder = 4, Parent = titleRow })
	List(window._tagList, 4, Enum.FillDirection.Horizontal, { VerticalAlignment = Enum.VerticalAlignment.Center })

	local buttonSize = window._mobile and 28 or 20
	local function headerButton(text, order)
		local button = Create("TextButton", {
			Text = text,
			TextSize = window._mobile and 16 or 14,
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(buttonSize, buttonSize),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -4 - (order - 1) * (buttonSize + 2), 0.5, 0),
			ZIndex = 5,
			Parent = header,
		})
		window:_paint(button, { TextColor3 = "TextDim", FontFace = "Font" })
		Hover(window, button, function()
			window:_paint(button, { TextColor3 = "Text" }, true)
		end, function()
			window:_paint(button, { TextColor3 = "TextDim" }, true)
		end)
		return button
	end
	local closeButton = headerButton("x", 1)
	window._minimiseButton = headerButton("-", 2)
	window:_connect(closeButton.Activated, function()
		window:Hide()
		local hint
		if window._mobile then
			hint = window:_tf("Tap the {name} button to open it again.", { name = window._showName })
		else
			hint = window:_tf("Press {key} to open it again.", { key = KeyName(window.toggleKey) })
		end
		window:Notify({ title = "Interface hidden", content = hint, duration = 4 })
	end)
	window:_connect(window._minimiseButton.Activated, function()
		window:ToggleMinimise()
	end)
	if window.discord then
		local discordButton = headerButton("", 3)
		local iconSize = window._mobile and 16 or 13
		local icon = DiscordIcon(iconSize, discordButton)
		icon.Position = UDim2.new(0.5, -iconSize / 2, 0.5, -iconSize / 2)
		icon.ZIndex = 5
		for _, d in ipairs(icon:GetDescendants()) do
			if d:IsA("GuiObject") then
				d.ZIndex = 5
			end
		end
		window._discordButton = discordButton
		window:_connect(discordButton.Activated, function()
			window:OpenDiscord()
		end)
	end

	-- Navigation and pages
	local contentTop = HEADER_HEIGHT
	if window.sidebar then
		local rail = window:_frame({ Name = "Rail", Size = UDim2.new(0, RAIL_WIDTH, 1, -HEADER_HEIGHT), Position = UDim2.fromOffset(0, HEADER_HEIGHT), Parent = body }, { BackgroundColor3 = "Header" })
		window:_frame({ Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), Parent = rail }, { BackgroundColor3 = "Border" })
		local tabList = Create("ScrollingFrame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -1, 1, -48),
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = AUTO_Y,
			ScrollBarThickness = 0,
			Parent = rail,
		})
		Padding(tabList, 6, 0, 6, 0)
		List(tabList, 2)
		window._tabList = tabList

		-- Profile
		local profile = window:_frame({ Size = UDim2.new(1, -1, 0, 48), Position = UDim2.new(0, 0, 1, -48), BackgroundTransparency = 1, Parent = rail })
		window:_frame({ Size = UDim2.new(1, -16, 0, 1), Position = UDim2.fromOffset(8, 0), Parent = profile }, { BackgroundColor3 = "Border" })
		local avatarOuter = window:_frame({ Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(10, 9), Parent = profile }, { BackgroundColor3 = "Outline" })
		local avatar = Create("ImageLabel", { Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1), BorderSizePixel = 0, Parent = avatarOuter })
		window:_paint(avatar, { BackgroundColor3 = "Element" })
		if LocalPlayer then
			task.spawn(function()
				local ok, url = pcall(function()
					return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
				end)
				if ok and avatar.Parent then
					avatar.Image = url
				end
			end)
		end
		local nameLabel = window:_label({
			Text = LocalPlayer and LocalPlayer.DisplayName or "Player",
			Size = UDim2.new(1, -52, 0, 14),
			Position = UDim2.fromOffset(46, 10),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = profile,
		}, "Text")
		nameLabel.TextSize = 12
		window._profileLabel = window:_label({ Size = UDim2.new(1, -52, 0, 12), Position = UDim2.fromOffset(46, 25), TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd, Parent = profile }, "TextDim")
		window:SetProfile(Pick(p, nil, "profile"))

		window._pages = window:_frame({ Name = "Pages", Size = UDim2.new(1, -RAIL_WIDTH, 1, -HEADER_HEIGHT), Position = UDim2.fromOffset(RAIL_WIDTH, HEADER_HEIGHT), BackgroundTransparency = 1, Parent = body })
	else
		local strip = window:_frame({ Name = "Tabs", Size = UDim2.new(1, 0, 0, TABSTRIP_HEIGHT), Position = UDim2.fromOffset(0, HEADER_HEIGHT), Parent = body }, { BackgroundColor3 = "Header" })
		window:_frame({ Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), Parent = strip }, { BackgroundColor3 = "Border" })
		window._tabList = Create("ScrollingFrame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, -1),
			CanvasSize = UDim2.new(),
			ScrollingDirection = Enum.ScrollingDirection.X,
			ScrollBarThickness = 0,
			Parent = strip,
		})
		List(window._tabList, 0, Enum.FillDirection.Horizontal)
		window:_connect(window._tabList:GetPropertyChangedSignal("AbsoluteSize"), function()
			window:_layoutTabs()
		end)
		window:_connect(window._tabList:GetPropertyChangedSignal("CanvasPosition"), function()
			window:_updateTabArrows()
		end)
		window:_connect(window._tabList.InputChanged, function(input)
			if input.UserInputType == Enum.UserInputType.MouseWheel then
				window:_scrollTabs(-input.Position.Z * 60)
			end
		end)
		-- little arrows that show up when the tabs don't all fit
		local function tabArrow(text, side, step)
			local arrow = Create("TextButton", {
				Text = text,
				TextSize = 14,
				AutoButtonColor = false,
				BorderSizePixel = 0,
				Size = UDim2.new(0, 18, 1, -1),
				AnchorPoint = Vector2.new(side, 0),
				Position = UDim2.fromScale(side, 0),
				ZIndex = 3,
				Visible = false,
				Parent = strip,
			})
			window:_paint(arrow, { BackgroundColor3 = "Header", TextColor3 = "TextDim", FontFace = "Font" })
			Hover(window, arrow, function()
				window:_paint(arrow, { TextColor3 = "Accent" }, true)
			end, function()
				window:_paint(arrow, { TextColor3 = "TextDim" }, true)
			end)
			window:_connect(arrow.Activated, function()
				window:_scrollTabs(step)
			end)
			return arrow
		end
		window._tabLeft = tabArrow("<", 0, -140)
		window._tabRight = tabArrow(">", 1, 140)
		contentTop = HEADER_HEIGHT + TABSTRIP_HEIGHT
		window._pages = window:_frame({ Name = "Pages", Size = UDim2.new(1, 0, 1, -contentTop), Position = UDim2.fromOffset(0, contentTop), BackgroundTransparency = 1, Parent = body })
	end

	-- covers the content while it fades in on open
	window._cover = window:_frame({
		Name = "Cover",
		Size = UDim2.new(1, 0, 1, -HEADER_HEIGHT),
		Position = UDim2.fromOffset(0, HEADER_HEIGHT),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 8,
		Parent = body,
	}, { BackgroundColor3 = "Background" })

	-- Resize grip
	local grip = Create("TextButton", {
		Name = "Resize",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(12, 12),
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		ZIndex = 6,
		Parent = body,
	})
	for i = 0, 2 do
		for j = 0, i do
			window:_frame({ Size = UDim2.fromOffset(2, 2), Position = UDim2.fromOffset(9 - (i - j) * 3 - 1, 9 - j * 3 - 1 + 0), ZIndex = 6, Parent = grip }, { BackgroundColor3 = "Placeholder" })
		end
	end
	local resizeStart, resizeOrigin
	window:_draggable(nil, grip, function(position)
		if window.minimised then
			return
		end
		if not resizeStart then
			resizeStart, resizeOrigin = position, window._size
		end
		local delta = (position - resizeStart) * (1 / window._scale)
		local w = math.max(460, resizeOrigin.X + delta.X)
		local h = math.max(300, resizeOrigin.Y + delta.Y)
		window._size = Vector2.new(w, h)
		main.Size = UDim2.fromOffset(w, h)
		window:_closePopover()
	end, function()
		resizeStart = nil
		window:_pullOnScreen(true)
	end)

	-- Window dragging
	local dragStart, dragOrigin
	window:_draggable(nil, header, function(position)
		if window._lockPosition then
			return
		end
		if not dragStart then
			dragStart, dragOrigin = position, LocalPosition(main, gui)
			-- swap the centre anchor for top-left before moving
			main.AnchorPoint = Vector2.new(0, 0)
			main.Position = UDim2.fromOffset(dragOrigin.X, dragOrigin.Y)
			window:_closePopover()
		end
		local delta = position - dragStart
		local screen = gui.AbsoluteSize
		local x, y = window:_clampPosition(dragOrigin.X + delta.X, dragOrigin.Y + delta.Y)
		main.Position = UDim2.fromOffset(x, y)
	end, function()
		dragStart = nil
	end)

	-- Overlay layers
	window._overlay = window:_frame({ Name = "Overlay", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 10, Parent = gui })

	local notifyArea = window:_frame({ Name = "Notifications", Size = UDim2.new(0, 270, 1, -24), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -12), BackgroundTransparency = 1, ZIndex = 20, Parent = gui })
	List(notifyArea, 6, nil, { VerticalAlignment = Enum.VerticalAlignment.Bottom })
	window._notifyList = notifyArea

	window._toastTop = window:_frame({ Name = "ToastsTop", Size = UDim2.new(0, 340, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), BackgroundTransparency = 1, ZIndex = 20, Parent = gui })
	List(window._toastTop, 6, nil, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	window._toastBottom = window:_frame({ Name = "ToastsBottom", Size = UDim2.new(0, 340, 0.5, 0), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), BackgroundTransparency = 1, ZIndex = 20, Parent = gui })
	List(window._toastBottom, 6, nil, { HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Bottom })

	window._popupLayer = window:_frame({ Name = "Popups", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 30, Parent = gui })

	-- launcher: tap to toggle, drag to move
	local showIcon = IconImage(Pick(p, nil, "showicon"))
	local iconOnly = Pick(p, false, "showicononly") == true
	local topInset = GuiService:GetGuiInset().Y
	-- pc: top centre (only shows while hidden). mobile: left edge, clear of the window and the thumbstick
	local pill, pillRow, fitPill, pillAccent = window:_floatingBox({
		Name = "Launcher",
		Size = UDim2.fromOffset(0, 0),
		AnchorPoint = window._mobile and Vector2.new(0, 0.5) or Vector2.new(0.5, 0),
		Position = window._mobile and UDim2.new(0, 10, 0.35, 0) or UDim2.new(0.5, 0, 0, topInset + 8),
		ZIndex = 15,
		Visible = false,
		Parent = gui,
	})
	window._pillAccent = pillAccent
	window._fitPill = fitPill
	local compact = window._mobile and string.lower(tostring(Pick(p, "compact", "launcherstyle", "mobilebutton"))) ~= "text"
	if compact then
		-- phones: a small square you can drag anywhere, tap to open/close
		local square = window:_frame({ Name = "Button", Size = UDim2.fromOffset(40, 40), BackgroundTransparency = 1, Parent = pillRow })
		if showIcon then
			local icon = Create("ImageLabel", { Image = showIcon, BackgroundTransparency = 1, Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(9, 9), Parent = square })
			window:_paint(icon, { ImageColor3 = "Accent" })
		else
			local letter = string.upper(string.sub(tostring(window._showName), 1, 1))
			window:_label({ Text = letter ~= "" and letter or "+", Size = UDim2.fromScale(1, 1), TextSize = 18, TextXAlignment = Enum.TextXAlignment.Center, Parent = square }, "Accent")
		end
		window._pillCompact = true
	else
		if window._mobile then
			Padding(pillRow, 8, 14, 8, 14)
		else
			Padding(pillRow, 5, 10, 5, 10)
		end
		List(pillRow, 6, Enum.FillDirection.Horizontal, { VerticalAlignment = Enum.VerticalAlignment.Center })
		if showIcon then
			local icon = Create("ImageLabel", { Image = showIcon, BackgroundTransparency = 1, Size = UDim2.fromOffset(16, 16), Parent = pillRow })
			window:_paint(icon, { ImageColor3 = "Accent" })
		end
		if not (iconOnly and showIcon) then
			window._pillLabel = window:_label({ Size = UDim2.new(), AutomaticSize = AUTO_XY, TextSize = window._mobile and 14 or 12, LayoutOrder = 2, Parent = pillRow }, "Text")
		end
	end
	window._pill = pill

	local pressStart, pressOrigin, pressMoved
	window:_draggable(nil, window:_hitbox(pill), function(position)
		if not pressStart then
			pressStart, pressOrigin, pressMoved = position, LocalPosition(pill, gui), false
		end
		local delta = position - pressStart
		if not pressMoved and delta.Magnitude > 6 then
			pressMoved = true
			pill.AnchorPoint = Vector2.new(0, 0)
		end
		if pressMoved then
			local screen, size = gui.AbsoluteSize, pill.AbsoluteSize
			local x, y = pressOrigin.X + delta.X, pressOrigin.Y + delta.Y
			if screen.X > 0 then
				x = math.clamp(x, 0, math.max(0, screen.X - size.X))
				y = math.clamp(y, 0, math.max(0, screen.Y - size.Y))
			end
			pill.Position = UDim2.fromOffset(x, y)
		end
	end, function()
		local tapped = pressStart ~= nil and not pressMoved
		local moved = pressStart ~= nil and pressMoved
		pressStart = nil
		if tapped then
			window:ToggleHide()
		elseif moved and window._pillCompact then
			-- snap to the nearest side so it stays out of the way
			local screen, size = gui.AbsoluteSize, pill.AbsoluteSize
			local position = LocalPosition(pill, gui)
			if screen.X > 0 then
				local x = (position.X + size.X / 2 < screen.X / 2) and 8 or (screen.X - size.X - 8)
				Tween(pill, { Position = UDim2.fromOffset(x, position.Y) }, 0.25, Enum.EasingStyle.Quint)
			end
		end
	end)
	window:_refreshPill()

	-- Global input
	window:_connect(UserInputService.InputBegan, function(input)
		if IsPointerDown(input) and window._popover then
			local point = PointerPosition(input)
			if not Inside(window._popover.frame, point) and not Inside(window._popover.anchor, point) then
				window:_closePopover()
			end
		end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			if input.KeyCode == Enum.KeyCode.Escape and #window._popups > 0 then
				local top = window._popups[#window._popups]
				if top.dismissable then
					top:Close()
				end
				return
			end
			if UserInputService:GetFocusedTextBox() or window._listening then
				return
			end
			if KeyMatches(window.toggleKey, input) then
				window:ToggleHide()
			end
		elseif KeyMatches(window.toggleKey, input) and not window._listening and not UserInputService:GetFocusedTextBox() then
			window:ToggleHide()
		end
	end)
	local function belongsToDrag(drag, input, mouseType)
		if drag.input.UserInputType == Enum.UserInputType.Touch then
			return input == drag.input
		end
		return input.UserInputType == mouseType
	end
	window:_connect(UserInputService.InputChanged, function(input)
		local drag = window._drag
		if drag and belongsToDrag(drag, input, Enum.UserInputType.MouseMovement) then
			drag.move(PointerPosition(input))
		end
	end)
	window:_connect(UserInputService.InputEnded, function(input)
		local drag = window._drag
		if drag and belongsToDrag(drag, input, Enum.UserInputType.MouseButton1) then
			window._drag = nil
			if drag.page then
				drag.page.ScrollingEnabled = true
			end
			if drag.finish then
				drag.finish()
			end
		end
	end)

	-- window.Flags.X reads, window.Flags.X = v sets (and fires the callback)
	local function snapshot()
		local values = {}
		for flag in pairs(window._pending) do
			values[flag] = window:Get(flag)
		end
		for flag in pairs(window._elements) do
			values[flag] = window:Get(flag)
		end
		return values
	end
	window.Flags = setmetatable({}, {
		__index = function(_, flag)
			return window:Get(flag)
		end,
		__newindex = function(_, flag, value)
			if not window:Set(flag, value) then
				warn("[Onyx] unknown flag '" .. tostring(flag) .. "'")
			end
		end,
		__iter = function()
			return next, snapshot()
		end,
		__pairs = function()
			return next, snapshot(), nil
		end,
	})

	-- autoload: values get applied as each element is created
	if window._config and window._config.autoLoad and FileSystem.Available() then
		local _, path = window:GetPath()
		if isfile(path) then
			local ok, data = pcall(function()
				return HttpService:JSONDecode(readfile(path))
			end)
			if ok and type(data) == "table" and type(data.flags) == "table" then
				for flag, value in pairs(data.flags) do
					window._pending[flag] = value
				end
			end
		end
	end

	if Pick(p, true, "settingstab", "settings") ~= false then
		window:_buildSettings()
	end
	task.defer(function()
		if not window._activeTab and not window.unloaded then
			local first = window:_firstTab()
			if first then
				first:Select(true)
			end
		end
	end)

	MountGui(gui)
	-- refit on rotate/resize. deferred call is for screens that report size late
	window:_connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
		window:_closePopover()
		window:_fitToScreen()
	end)
	window:_fitToScreen()
	task.defer(function()
		if not window.unloaded then
			window:_fitToScreen()
		end
	end)
	table.insert(Onyx.Windows, window)
	Onyx.Flags = window.Flags

	local status = Pick(p, nil, "status")
	if status ~= nil then
		window:SetStatus(status, Pick(p, nil, "statusnote"))
	end
	local statusUrl = Pick(p, nil, "statusurl")
	if statusUrl then
		window:_watchStatus(statusUrl, tonumber(Pick(p, nil, "statusrefresh")))
	end

	local loadingSpec = Pick(p, nil, "loadingscreen", "loading")
	if keyOptions then
		window._keyLocked = true
		window.visible = false
		main.Visible = false
		window:_refreshPill()
		if not window:_runKeySystem(keyOptions) then
			-- prompt closed: tear down and park the calling script so nothing else runs
			window:Unload()
			coroutine.yield()
			return nil
		end
		window._keyLocked = false
		if not loadingSpec then
			window:Show()
		end
	end

	if loadingSpec then
		window:_showLoading(loadingSpec)
	end

	if window._infoBarSpec or window.infoBarVisible then
		window:SetInfoBar(true)
	end

	local changelog = Pick(p, nil, "changelog")
	local notice = Pick(p, nil, "notice")
	local discordPrompt = Pick(p, nil, "discordprompt")
	if changelog or notice or discordPrompt then
		window:_whenLoaded(function()
			if window.unloaded then
				return
			end
			if changelog then
				window:ShowChangelog(changelog)
			end
			if notice then
				window:ShowNotice(notice)
			end
			if discordPrompt then
				window:ShowDiscordPrompt(discordPrompt == true and {} or discordPrompt)
			end
		end)
	end
	return window
end

--------------------------------------------------------------------------------
-- Library level helpers
--------------------------------------------------------------------------------

local function LastWindow()
	return Onyx.Windows[#Onyx.Windows]
end

function Onyx:Notify(props)
	local window = LastWindow()
	if window then
		return window:Notify(props)
	end
	warn("[Onyx] Notify called before CreateWindow")
end

function Onyx:LoadConfiguration()
	local window = LastWindow()
	if not window then
		return false
	end
	window._loading = true
	local ok = window:Load()
	window._loading = false
	if window._config then
		window._config.autoLoad = true
	end
	return ok
end

function Onyx:SetVisibility(visible)
	for _, window in ipairs(Onyx.Windows) do
		if visible then
			window:Show()
		else
			window:Hide()
		end
	end
end

function Onyx:IsVisible()
	local window = LastWindow()
	return window ~= nil and window.visible
end

function Onyx:Destroy()
	for _, window in ipairs(CopyList(Onyx.Windows)) do
		window:Unload()
	end
end

Onyx.Themes = ThemeNames

-- so status = Onyx.Status.Patched autocompletes and can't be misspelled
-- images outside the window: same downloading and caching the elements use

-- yields until all of them are ready. onProgress(done, total, source, contentId)
function Onyx:PreloadImages(list, onProgress)
	list = type(list) == "table" and list or { list }
	local total, done, loaded = #list, 0, 0
	for _, src in ipairs(list) do
		ResolveImage(src, function(id)
			done = done + 1
			if id then
				loaded = loaded + 1
			end
			Call(onProgress, done, total, src, id)
		end)
	end
	while done < total do
		task.wait(0.03)
	end
	return loaded, total
end

-- content id for any image source (yields while it downloads), nil if it can't load
function Onyx:GetImage(src)
	local result, finished = nil, false
	ResolveImage(src, function(id)
		result, finished = id, true
	end)
	while not finished do
		task.wait(0.03)
	end
	return result
end

-- put any image source on your own ImageLabel / ImageButton
function Onyx:SetImage(target, src, onDone)
	ApplyImage(target, src, onDone)
end

-- forget downloaded images (deleteFiles also removes Onyx/Images from disk)
function Onyx:ClearImageCache(deleteFiles)
	table.clear(ImageCache)
	if deleteFiles and type(delfolder) == "function" then
		pcall(delfolder, "Onyx/Images")
	end
end

Onyx.Status = { Working = "working", Updating = "updating", Patched = "patched" }

return Onyx

]====]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local function getEnv()
    local ok, env = pcall(function()
        return type(getgenv) == "function" and getgenv() or _G
    end)
    if ok and type(env) == "table" then
        return env
    end
    return _G
end

local ENV = getEnv()

local function setOnyxSource(value)
    if type(ENV) == "table" then
        rawset(ENV, "__SocietyOnyxSource", value)
    end
    if ENV ~= _G then
        pcall(function()
            rawset(_G, "__SocietyOnyxSource", value)
        end)
    end
end

if ENV.__SocietyLoader then
    pcall(function()
        ENV.__SocietyLoader:Destroy()
    end)
end

local function guiParent()
    local ok, hui = pcall(function()
        return type(gethui) == "function" and gethui() or nil
    end)
    if ok and hui then
        return hui
    end
    local player = Players.LocalPlayer
    if player then
        local ok2, pg = pcall(function()
            return player:WaitForChild("PlayerGui", 10)
        end)
        if ok2 and pg then
            return pg
        end
    end
    return nil
end

local parent = guiParent()
if not parent then
    warn("[Society] PlayerGui unavailable; cannot draw loader.")
    return
end

local gui = Instance.new("ScreenGui")
gui.Name = "SocietyOutsideLoader"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 2147483647
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent

local root = Instance.new("Frame")
root.Size = UDim2.fromScale(1, 1)
root.BackgroundColor3 = Color3.fromRGB(6, 7, 11)
root.BorderSizePixel = 0
root.Parent = gui

local card = Instance.new("Frame")
card.AnchorPoint = Vector2.new(0.5, 0.5)
card.Position = UDim2.fromScale(0.5, 0.5)
card.Size = UDim2.fromOffset(440, 214)
card.BackgroundColor3 = Color3.fromRGB(13, 15, 21)
card.BackgroundTransparency = 0.03
card.BorderSizePixel = 0
card.ClipsDescendants = true
card.Parent = root

local cardCorner = Instance.new("UICorner")
cardCorner.CornerRadius = UDim.new(0, 16)
cardCorner.Parent = card

local cardStroke = Instance.new("UIStroke")
cardStroke.Color = Color3.fromRGB(70, 55, 104)
cardStroke.Thickness = 1
cardStroke.Transparency = 0.25
cardStroke.Parent = card

local accent = Instance.new("Frame")
accent.Size = UDim2.new(1, 0, 0, 3)
accent.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
accent.BorderSizePixel = 0
accent.Parent = card

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(30, 28)
title.Size = UDim2.new(1, -60, 0, 50)
title.Font = Enum.Font.GothamBlack
title.Text = "SOCIETY"
title.TextColor3 = Color3.fromRGB(240, 244, 255)
title.TextSize = 44
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = card

local subtitle = Instance.new("TextLabel")
subtitle.BackgroundTransparency = 1
subtitle.Position = UDim2.fromOffset(32, 78)
subtitle.Size = UDim2.new(1, -60, 0, 20)
subtitle.Font = Enum.Font.GothamBold
subtitle.Text = "OUTSIDE  //  KEYLESS LOADER"
subtitle.TextColor3 = Color3.fromRGB(196, 155, 255)
subtitle.TextSize = 12
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = card

local version = Instance.new("TextLabel")
version.AnchorPoint = Vector2.new(1, 0)
version.Position = UDim2.new(1, -30, 0, 32)
version.Size = UDim2.fromOffset(80, 20)
version.BackgroundTransparency = 1
version.Font = Enum.Font.GothamMedium
version.Text = "v1.0"
version.TextColor3 = Color3.fromRGB(120, 126, 142)
version.TextSize = 12
version.TextXAlignment = Enum.TextXAlignment.Right
version.Parent = card

local status = Instance.new("TextLabel")
status.BackgroundTransparency = 1
status.Position = UDim2.fromOffset(32, 120)
status.Size = UDim2.new(1, -64, 0, 20)
status.Font = Enum.Font.GothamMedium
status.Text = "initializing..."
status.TextColor3 = Color3.fromRGB(150, 156, 172)
status.TextSize = 13
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = card

local barTrack = Instance.new("Frame")
barTrack.Position = UDim2.fromOffset(32, 154)
barTrack.Size = UDim2.new(1, -64, 0, 6)
barTrack.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
barTrack.BorderSizePixel = 0
barTrack.Parent = card

local barTrackCorner = Instance.new("UICorner")
barTrackCorner.CornerRadius = UDim.new(1, 0)
barTrackCorner.Parent = barTrack

local barFill = Instance.new("Frame")
barFill.Size = UDim2.fromScale(0, 1)
barFill.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
barFill.BorderSizePixel = 0
barFill.Parent = barTrack

local barFillCorner = Instance.new("UICorner")
barFillCorner.CornerRadius = UDim.new(1, 0)
barFillCorner.Parent = barFill

local footer = Instance.new("TextLabel")
footer.BackgroundTransparency = 1
footer.Position = UDim2.fromOffset(32, 174)
footer.Size = UDim2.new(1, -64, 0, 18)
footer.Font = Enum.Font.GothamMedium
footer.Text = "no keys  //  no ads  //  right shift"
footer.TextColor3 = Color3.fromRGB(92, 98, 114)
footer.TextSize = 11
footer.TextXAlignment = Enum.TextXAlignment.Left
footer.Parent = card

local splash = { gui = gui }

function splash:Destroy()
    if self.gui then
        self.gui:Destroy()
        self.gui = nil
    end
    if ENV.__SocietyLoader == self then
        ENV.__SocietyLoader = nil
    end
end

ENV.__SocietyLoader = splash

local function setStatus(text, progress)
    if status and status.Parent then
        status.Text = text
    end
    if barFill and barFill.Parent then
        local goal = UDim2.fromScale(math.clamp(progress or 0, 0, 1), 1)
        TweenService:Create(
            barFill,
            TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { Size = goal }
        ):Play()
    end
end

local function fail(text, err)
    setStatus(text, 0.15)
    if status then
        status.TextColor3 = Color3.fromRGB(255, 110, 120)
    end
    warn("[Society] " .. tostring(err))
    task.wait(4)
    splash:Destroy()
end

task.spawn(function()
    setStatus("checking environment...", 0.12)
    task.wait(0.25)

    if game.GameId ~= 10772655994 then
        fail("wrong game - Outside required", "join the Outside game first")
        return
    end

    local source = EMBEDDED_SOURCE

    if CONFIG.RemoteSource ~= "" then
        setStatus("fetching remote build...", 0.3)
        local ok, body = pcall(function()
            return game:HttpGet(CONFIG.RemoteSource)
        end)
        if ok and type(body) == "string" and #body > 1000 then
            source = body
        else
            setStatus("remote unavailable - using embedded", 0.36)
            task.wait(0.45)
        end
    end

    setStatus("compiling module...", 0.58)
    task.wait(0.2)

    local chunk, err = loadstring(source, "@SocietyOutside")
    if not chunk then
        fail("compile failed", err)
        return
    end

    setStatus("injecting...", 0.82)
    task.wait(0.2)

    if ONYX_SOURCE ~= "" then
        setOnyxSource(ONYX_SOURCE)
    end

    print("[Society] loader: injecting core")

    -- Do not wait for the core to return. The hub runs its menu and event
    -- loops on this thread, so waiting on it leaves the splash frozen.
    task.spawn(chunk)

    -- Wait until the hub marks itself ready, but never hold the splash
    -- hostage if the game modules are slow to load.
    local deadline = os.clock() + 4
    while os.clock() < deadline do
        local hub = ENV.__NoicOutside
        if type(hub) == "table" and hub.Ready then
            break
        end
        task.wait(0.1)
    end

    if ONYX_SOURCE ~= "" then
        task.delay(30, function()
            setOnyxSource(nil)
        end)
    end

    local hub = ENV.__NoicOutside
    if type(hub) == "table" and hub.Ready then
        setStatus("ready - right shift for menu", 1)
    else
        setStatus("injected - check console if no menu", 1)
    end

    task.wait(0.5)
    splash:Destroy()
end)
