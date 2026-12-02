if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local LIBRARY_FILE = "Fobiah_SavedLibrary_V2.json"

local function GetSafeGuiParent()
    local okGethui, hui = pcall(function()
        return typeof(gethui) == "function" and gethui() or nil
    end)
    if okGethui and typeof(hui) == "Instance" then
        return hui
    end

    local okCore, _ = pcall(function()
        local test = Instance.new("Folder")
        test.Parent = CoreGui
        test:Destroy()
    end)
    if okCore then
        return CoreGui
    end

    return LocalPlayer:WaitForChild("PlayerGui")
end

local GuiParent = GetSafeGuiParent()
local OldGui = GuiParent:FindFirstChild("FobiahEdgyUI")
if OldGui then OldGui:Destroy() end

local OldVisualRig = workspace.CurrentCamera and workspace.CurrentCamera:FindFirstChild("VisualAvatarRig")
if OldVisualRig then OldVisualRig:Destroy() end

local NativeIcons = {
    ["users"]    = "rbxassetid://10747373176",
    ["bookmark"] = "rbxassetid://10709782497",
    ["layers"]   = "rbxassetid://10723434711",
    ["crown"]    = "rbxassetid://10709818626",
    ["shirt"]    = "rbxassetid://10734950309",
    ["user"]     = "rbxassetid://10747373176",
    ["sparkles"] = "rbxassetid://10734964441",
    ["eye"]      = "rbxassetid://10723346959",
    ["copy"]     = "rbxassetid://10709812159",
    ["search"]   = "rbxassetid://10734943674",
    ["x"]        = "rbxassetid://10747384394",
    ["minus"]    = "rbxassetid://10734896206",
    ["info"]     = "rbxassetid://10723415903",
    ["keyboard"] = "rbxassetid://10723416765"
}

local function ApplyModernIcon(imgLabel, iconName)
    if not imgLabel then return end
    imgLabel.Image = NativeIcons[iconName] or "rbxassetid://10734964441"
    imgLabel.ImageRectOffset = Vector2.zero
    imgLabel.ImageRectSize = Vector2.zero
end

local SavedLibrary = {}

local function LoadLibraryFromDisk()
    pcall(function()
        if typeof(isfile) == "function" and typeof(readfile) == "function" and isfile(LIBRARY_FILE) then
            local decoded = HttpService:JSONDecode(readfile(LIBRARY_FILE))
            if type(decoded) == "table" then
                SavedLibrary = decoded
            end
        end
    end)
end

local function SaveLibraryToDisk()
    pcall(function()
        if typeof(writefile) == "function" then
            writefile(LIBRARY_FILE, HttpService:JSONEncode(SavedLibrary))
        end
    end)
end

LoadLibraryFromDisk()

local function SerializeDescription(desc, extraAccessoryIds)
    local accList = {}
    for _, acc in ipairs(desc:GetAccessories(true)) do
        if acc.AssetId and acc.AssetId ~= 0 then
            table.insert(accList, acc.AssetId)
        end
    end
    if extraAccessoryIds then
        for _, id in ipairs(extraAccessoryIds) do
            if not table.find(accList, id) then
                table.insert(accList, id)
            end
        end
    end
    return {
        Head = desc.Head,
        Torso = desc.Torso,
        LeftArm = desc.LeftArm,
        RightArm = desc.RightArm,
        LeftLeg = desc.LeftLeg,
        RightLeg = desc.RightLeg,
        Shirt = desc.Shirt,
        Pants = desc.Pants,
        GraphicTShirt = desc.GraphicTShirt,
        Face = desc.Face,
        HeadColor = { desc.HeadColor.R, desc.HeadColor.G, desc.HeadColor.B },
        TorsoColor = { desc.TorsoColor.R, desc.TorsoColor.G, desc.TorsoColor.B },
        LeftArmColor = { desc.LeftArmColor.R, desc.LeftArmColor.G, desc.LeftArmColor.B },
        RightArmColor = { desc.RightArmColor.R, desc.RightArmColor.G, desc.RightArmColor.B },
        LeftLegColor = { desc.LeftLegColor.R, desc.LeftLegColor.G, desc.LeftLegColor.B },
        RightLegColor = { desc.RightLegColor.R, desc.RightLegColor.G, desc.RightLegColor.B },
        HeightScale = desc.HeightScale,
        WidthScale = desc.WidthScale,
        DepthScale = desc.DepthScale,
        HeadScale = desc.HeadScale,
        BodyTypeScale = desc.BodyTypeScale,
        ProportionScale = desc.ProportionScale,
        IdleAnimation = desc.IdleAnimation,
        WalkAnimation = desc.WalkAnimation,
        RunAnimation = desc.RunAnimation,
        JumpAnimation = desc.JumpAnimation,
        FallAnimation = desc.FallAnimation,
        Accessories = accList
    }
end

local function DeserializeToDescription(data)
    local desc = Instance.new("HumanoidDescription")
    desc.Head = data.Head or 0
    desc.Torso = data.Torso or 0
    desc.LeftArm = data.LeftArm or 0
    desc.RightArm = data.RightArm or 0
    desc.LeftLeg = data.LeftLeg or 0
    desc.RightLeg = data.RightLeg or 0
    desc.Shirt = data.Shirt or 0
    desc.Pants = data.Pants or 0
    desc.GraphicTShirt = data.GraphicTShirt or 0
    desc.Face = data.Face or 0

    local function toCol(arr, fallback)
        if type(arr) == "table" and #arr == 3 then
            return Color3.new(arr[1], arr[2], arr[3])
        end
        return fallback
    end

    local defaultSkin = Color3.fromRGB(255, 224, 208)
    desc.HeadColor = toCol(data.HeadColor, defaultSkin)
    desc.TorsoColor = toCol(data.TorsoColor, defaultSkin)
    desc.LeftArmColor = toCol(data.LeftArmColor, defaultSkin)
    desc.RightArmColor = toCol(data.RightArmColor, defaultSkin)
    desc.LeftLegColor = toCol(data.LeftLegColor, defaultSkin)
    desc.RightLegColor = toCol(data.RightLegColor, defaultSkin)

    desc.HeightScale = data.HeightScale or 1
    desc.WidthScale = data.WidthScale or 1
    desc.DepthScale = data.DepthScale or 1
    desc.HeadScale = data.HeadScale or 1
    desc.BodyTypeScale = data.BodyTypeScale or 0
    desc.ProportionScale = data.ProportionScale or 0

    desc.IdleAnimation = data.IdleAnimation or 0
    desc.WalkAnimation = data.WalkAnimation or 0
    desc.RunAnimation = data.RunAnimation or 0
    desc.JumpAnimation = data.JumpAnimation or 0
    desc.FallAnimation = data.FallAnimation or 0

    return desc, (data.Accessories or {})
end

local SavedState = {
    ToggleKey = Enum.KeyCode.RightShift,
    KeepOnRespawn = true,
    CopyTargetRig = true,
    ActiveRigType = nil,
    ClonedUserId = nil,
    ActiveLibraryIndex = nil,
    CustomAnimIds = nil,
    AddedAccessories = {},
    RemovedAccessoryNames = {},
    ShirtId = nil,
    PantsId = nil,
    TShirtId = nil,
    FaceId = nil,
    LimbColors = nil,
    Headless = false,
    UIEffects = {
        Animations = true,
        AmbientGlow = true,
        GlassMode = false
    },
    Chams = {
        Enabled = false,
        Material = Enum.Material.ForceField,
        Color = Color3.fromRGB(115, 210, 255),
        OutlineColor = Color3.fromRGB(205, 240, 255),
        FillTransparency = 0.30
    },
    Scales = {
        Height = 1,
        Width = 1,
        Depth = 1,
        Head = 1
    }
}

local VisualRig = nil
local VisualSyncConnection = nil
local VisualNoClipConnection = nil
local ActiveAnimTracks = {}
local CurrentAnimState = ""
local RefreshAllEquippedUI
local RefreshLibraryUI

local DefaultAnimIds = {
    R6 = {
        Idle = "rbxassetid://180435571",
        Walk = "rbxassetid://180426354",
        Run = "rbxassetid://180426354",
        Jump = "rbxassetid://125750702",
        Fall = "rbxassetid://180436148",
        Climb = "rbxassetid://180436334",
        Swim = "rbxassetid://180436148",
        Sit = "rbxassetid://178130996"
    },
    R15 = {
        Idle = "rbxassetid://507766666",
        Walk = "rbxassetid://507777826",
        Run = "rbxassetid://507767714",
        Jump = "rbxassetid://507765000",
        Fall = "rbxassetid://507767968",
        Climb = "rbxassetid://507765644",
        Swim = "rbxassetid://507784897",
        Sit = "rbxassetid://2506281703"
    }
}

local AnimPackPresets = {
    {
        Name = "Levitation",
        Ids = { Idle = 616006778, Walk = 616013216, Run = 616010382, Jump = 616008936, Fall = 616005863, Climb = 616003713, Swim = 616011509 }
    },
    {
        Name = "Stylish",
        Ids = { Idle = 616136790, Walk = 616146177, Run = 616140816, Jump = 616139451, Fall = 616134815, Climb = 616133594, Swim = 616143378 }
    },
    {
        Name = "Ninja",
        Ids = { Idle = 656117400, Walk = 656121766, Run = 656118852, Jump = 656117878, Fall = 656115606, Climb = 656114359, Swim = 656119721 }
    },
    {
        Name = "Cartoony",
        Ids = { Idle = 742637544, Walk = 742640026, Run = 742638842, Jump = 742637942, Fall = 742637151, Climb = 742636889, Swim = 742639220 }
    }
}

local function GetAssetThumbnail(assetId)
    local num = tostring(assetId or ""):match("%d+")
    if not num or tonumber(num) == 0 then
        return "rbxasset://textures/ui/GuiImagePlaceholder.png"
    end
    return "rbxthumb://type=Asset&id=" .. num .. "&w=150&h=150"
end

local function FormatAssetId(id)
    local num = tostring(id):match("%d+")
    if not num or tonumber(num) == 0 then return nil end
    return "rbxassetid://" .. num, tonumber(num)
end

local function LoadAssetLocal(assetId)
    local rbxId = FormatAssetId(assetId)
    if not rbxId then return nil end
    local success, objects = pcall(function()
        return game:GetObjects(rbxId)
    end)
    if success and objects and #objects > 0 then
        return objects[1]
    end
    return nil
end

local function ResolveAnimationIdFromCatalog(catalogAssetId, fallbackRbxId)
    if not catalogAssetId or catalogAssetId == 0 then
        return fallbackRbxId
    end
    local loaded = LoadAssetLocal(catalogAssetId)
    if not loaded then
        return "rbxassetid://" .. tostring(catalogAssetId)
    end
    if loaded:IsA("Animation") and loaded.AnimationId ~= "" then
        local resolved = loaded.AnimationId
        loaded:Destroy()
        return resolved
    end
    local bestAnimId = nil
    local highestWeight = -1
    for _, desc in ipairs(loaded:GetDescendants()) do
        if desc:IsA("Animation") and desc.AnimationId ~= "" then
            local weightVal = desc:FindFirstChild("Weight")
            local weight = (weightVal and weightVal:IsA("NumberValue")) and weightVal.Value or 1
            if weight > highestWeight then
                highestWeight = weight
                bestAnimId = desc.AnimationId
            end
        end
    end
    loaded:Destroy()
    return bestAnimId or ("rbxassetid://" .. tostring(catalogAssetId))
end

local function ExtractPlayerAnimations(desc, rigType)
    local baseDefaults = (rigType == Enum.HumanoidRigType.R6) and DefaultAnimIds.R6 or DefaultAnimIds.R15
    local result = {
        Idle = baseDefaults.Idle,
        Walk = baseDefaults.Walk,
        Run = baseDefaults.Run,
        Jump = baseDefaults.Jump,
        Fall = baseDefaults.Fall,
        Climb = baseDefaults.Climb,
        Swim = baseDefaults.Swim,
        Sit = baseDefaults.Sit
    }
    if rigType == Enum.HumanoidRigType.R15 and desc then
        result.Idle = ResolveAnimationIdFromCatalog(desc.IdleAnimation, baseDefaults.Idle)
        result.Walk = ResolveAnimationIdFromCatalog(desc.WalkAnimation, baseDefaults.Walk)
        result.Run = ResolveAnimationIdFromCatalog(desc.RunAnimation, baseDefaults.Run)
        result.Jump = ResolveAnimationIdFromCatalog(desc.JumpAnimation, baseDefaults.Jump)
        result.Fall = ResolveAnimationIdFromCatalog(desc.FallAnimation, baseDefaults.Fall)
        result.Climb = ResolveAnimationIdFromCatalog(desc.ClimbAnimation, baseDefaults.Climb)
        result.Swim = ResolveAnimationIdFromCatalog(desc.SwimAnimation, baseDefaults.Swim)
    end
    return result
end

local function SetRealCharacterHidden(realChar, hidden)
    if not realChar then return end
    local modifier = hidden and 1 or 0
    for _, desc in ipairs(realChar:GetDescendants()) do
        if desc:IsA("BasePart") or desc:IsA("Decal") then
            pcall(function()
                desc.LocalTransparencyModifier = modifier
            end)
        end
    end
end

local function GetTargetCharacter()
    if VisualRig and VisualRig.Parent then
        return VisualRig
    end
    return LocalPlayer.Character
end

local function ApplyChamsVisualEffect(char)
    if not char then return end

    local existingHighlight = char:FindFirstChild("FobiahChamsHighlight")
    if existingHighlight then
        existingHighlight:Destroy()
    end

    if not SavedState.Chams.Enabled then
        for _, desc in ipairs(char:GetDescendants()) do
            if desc:IsA("BasePart") and desc.Name ~= "HumanoidRootPart" then
                local origMat = desc:GetAttribute("OrigMaterial")
                local origCol = desc:GetAttribute("OrigColor")
                local origTrans = desc:GetAttribute("OrigTransparency")
                if origMat then desc.Material = Enum.Material[origMat] end
                if origCol then desc.Color = origCol end
                if origTrans ~= nil then desc.Transparency = origTrans end
            end
        end
        return
    end

    local hl = Instance.new("Highlight")
    hl.Name = "FobiahChamsHighlight"
    hl.FillColor = SavedState.Chams.Color
    hl.OutlineColor = SavedState.Chams.OutlineColor
    hl.FillTransparency = SavedState.Chams.FillTransparency
    hl.OutlineTransparency = 0.05
    hl.DepthMode = Enum.HighlightDepthMode.Occluded
    hl.Adornee = char
    hl.Parent = char

    for _, desc in ipairs(char:GetDescendants()) do
        if desc:IsA("BasePart") and desc.Name ~= "HumanoidRootPart" then
            if not desc:GetAttribute("OrigMaterial") then
                desc:SetAttribute("OrigMaterial", desc.Material.Name)
                desc:SetAttribute("OrigColor", desc.Color)
                desc:SetAttribute("OrigTransparency", desc.Transparency)
            end
            desc.Material = SavedState.Chams.Material
            desc.Color = SavedState.Chams.Color
            if desc.Transparency < 0.9 then
                desc.Transparency = 0.22
            end
        end
    end
end

local function DestroyVisualRig()
    if VisualSyncConnection then
        VisualSyncConnection:Disconnect()
        VisualSyncConnection = nil
    end
    if VisualNoClipConnection then
        VisualNoClipConnection:Disconnect()
        VisualNoClipConnection = nil
    end
    for _, track in pairs(ActiveAnimTracks) do
        pcall(function() track:Stop() end)
    end
    ActiveAnimTracks = {}
    CurrentAnimState = ""

    if VisualRig then
        VisualRig:Destroy()
        VisualRig = nil
    end

    if LocalPlayer.Character then
        SetRealCharacterHidden(LocalPlayer.Character, false)
        ApplyChamsVisualEffect(LocalPlayer.Character)
    end
end

local function SetupVisualAnimations(visHum, rigType, customAnimSet)
    local animator = visHum:FindFirstChildOfClass("Animator")
    if not animator then
        animator = Instance.new("Animator")
        animator.Parent = visHum
    end

    for _, track in pairs(ActiveAnimTracks) do
        pcall(function() track:Stop() end)
    end
    ActiveAnimTracks = {}
    CurrentAnimState = ""

    local set = customAnimSet or ((rigType == Enum.HumanoidRigType.R6) and DefaultAnimIds.R6 or DefaultAnimIds.R15)

    for stateName, animId in pairs(set) do
        local anim = Instance.new("Animation")
        anim.AnimationId = animId
        local ok, track = pcall(function()
            return animator:LoadAnimation(anim)
        end)
        if ok and track then
            track.Priority = (stateName == "Idle") and Enum.AnimationPriority.Idle or Enum.AnimationPriority.Movement
            track.Looped = (stateName ~= "Jump")
            ActiveAnimTracks[stateName] = track
        end
    end
end

local function PlayVisualAnim(stateName)
    if CurrentAnimState == stateName then return end
    CurrentAnimState = stateName

    for name, track in pairs(ActiveAnimTracks) do
        if name == stateName then
            if not track.IsPlaying then
                track:Play(0.15)
            end
        else
            if track.IsPlaying then
                track:Stop(0.15)
            end
        end
    end
end

local function BuildVisualRigFromDescription(desc, targetRigType, resolvedAnims)
    local realChar = LocalPlayer.Character
    if not realChar then return false, "Character not found." end
    local realHum = realChar:FindFirstChildOfClass("Humanoid")
    local realRoot = realChar:FindFirstChild("HumanoidRootPart")
    if not realHum or not realRoot then return false, "Invalid Humanoid." end

    DestroyVisualRig()

    local ok, model = pcall(function()
        return Players:CreateHumanoidModelFromDescription(desc, targetRigType)
    end)

    if not ok or not model then
        return false, "Failed to generate 3D model."
    end

    model.Name = "VisualAvatarRig"

    local visHum = model:FindFirstChildOfClass("Humanoid")
    local visRoot = model:FindFirstChild("HumanoidRootPart")
    if not visHum or not visRoot then
        model:Destroy()
        return false, "Model missing HumanoidRootPart."
    end

    for _, child in ipairs(model:GetDescendants()) do
        if child:IsA("Script") or child:IsA("LocalScript") then
            child:Destroy()
        elseif child:IsA("BasePart") then
            child.CanCollide = false
            child.CanTouch = false
            child.CanQuery = false
            child.Massless = true
            child.Anchored = (child == visRoot)
        end
    end

    visHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    visHum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
    visHum:ChangeState(Enum.HumanoidStateType.Physics)

    model.Parent = workspace.CurrentCamera
    VisualRig = model
    SavedState.ActiveRigType = targetRigType

    local animSet = resolvedAnims or ExtractPlayerAnimations(desc, targetRigType)
    SavedState.CustomAnimIds = animSet
    SetupVisualAnimations(visHum, targetRigType, animSet)
    PlayVisualAnim("Idle")

    if SavedState.Chams.Enabled then
        ApplyChamsVisualEffect(VisualRig)
    end

    VisualNoClipConnection = RunService.Stepped:Connect(function()
        if not VisualRig or not VisualRig.Parent then return end
        for _, part in ipairs(VisualRig:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end)

    VisualSyncConnection = RunService.RenderStepped:Connect(function()
        if not VisualRig or not VisualRig.Parent or not realChar or not realChar.Parent then
            DestroyVisualRig()
            return
        end

        SetRealCharacterHidden(realChar, true)

        local realFootOffset = (realRoot.Size.Y * 0.5) + realHum.HipHeight
        local visFootOffset = (visRoot.Size.Y * 0.5) + visHum.HipHeight
        local heightDiff = visFootOffset - realFootOffset

        visRoot.CFrame = realRoot.CFrame * CFrame.new(0, heightDiff, 0)

        local state = realHum:GetState()
        local vel = realRoot.AssemblyLinearVelocity
        local horizontalSpeed = Vector3.new(vel.X, 0, vel.Z).Magnitude

        if realHum.Sit then
            PlayVisualAnim("Sit")
        elseif state == Enum.HumanoidStateType.Climbing then
            PlayVisualAnim("Climb")
        elseif state == Enum.HumanoidStateType.Swimming then
            PlayVisualAnim("Swim")
        elseif state == Enum.HumanoidStateType.Jumping then
            PlayVisualAnim("Jump")
        elseif state == Enum.HumanoidStateType.Freefall then
            PlayVisualAnim("Fall")
        elseif horizontalSpeed > 1.5 then
            if targetRigType == Enum.HumanoidRigType.R15 and horizontalSpeed > 11 and ActiveAnimTracks["Run"] then
                PlayVisualAnim("Run")
            else
                PlayVisualAnim("Walk")
            end
        else
            PlayVisualAnim("Idle")
        end
    end)

    return true, "Applied!"
end

local function FindMatchingAttachment(character, attachmentName)
    for _, descendant in ipairs(character:GetDescendants()) do
        if descendant:IsA("Attachment") and descendant.Name == attachmentName then
            return descendant
        end
    end
    return nil
end

local function EquipAccessoryById(assetId, saveToState)
    local char = GetTargetCharacter()
    if not char then return false, "Character not found." end

    local _, numId = FormatAssetId(assetId)
    if not numId then return false, "Invalid ID." end

    local asset = LoadAssetLocal(numId)
    if not asset then
        return false, "Failed to load asset."
    end

    local accessory = asset:IsA("Accessory") and asset or asset:FindFirstChildWhichIsA("Accessory", true)
    if not accessory then
        asset:Destroy()
        return false, "ID is not an Accessory."
    end

    local handle = accessory:FindFirstChild("Handle")
    if not handle or not handle:IsA("BasePart") then
        accessory:Destroy()
        return false, "Accessory missing valid Handle."
    end

    handle.Anchored = false
    handle.CanCollide = false
    handle.CanTouch = false
    handle.CanQuery = false
    handle.Massless = true

    for _, oldWeld in ipairs(handle:GetChildren()) do
        if oldWeld:IsA("Weld") or oldWeld:IsA("WeldConstraint") then
            oldWeld:Destroy()
        end
    end

    accessory:SetAttribute("CustomSkinId", numId)
    accessory.Parent = char

    local welded = false
    for _, child in ipairs(handle:GetChildren()) do
        if child:IsA("Attachment") then
            local charAttachment = FindMatchingAttachment(char, child.Name)
            if charAttachment and charAttachment.Parent and charAttachment.Parent:IsA("BasePart") then
                local weld = Instance.new("Weld")
                weld.Name = "AccessoryWeld"
                weld.Part0 = handle
                weld.Part1 = charAttachment.Parent
                weld.C0 = child.CFrame
                weld.C1 = charAttachment.CFrame
                weld.Parent = handle
                welded = true
                break
            end
        end
    end

    if not welded then
        local head = char:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
            local weld = Instance.new("Weld")
            weld.Name = "AccessoryWeld"
            weld.Part0 = handle
            weld.Part1 = head
            weld.C0 = accessory.AttachmentPoint
            weld.C1 = CFrame.new(0, 0.5, 0)
            weld.Parent = handle
        end
    end

    if SavedState.Chams.Enabled then
        ApplyChamsVisualEffect(char)
    end

    if saveToState ~= false and not table.find(SavedState.AddedAccessories, numId) then
        table.insert(SavedState.AddedAccessories, numId)
    end

    if RefreshAllEquippedUI then RefreshAllEquippedUI() end
    return true, "Equipped: " .. accessory.Name
end

local function SetClothing(clothingType, assetId, saveToState)
    local char = GetTargetCharacter()
    if not char then return false, "Character not found." end

    local _, numId = FormatAssetId(assetId)
    if not numId then return false, "Invalid ID." end

    local loaded = LoadAssetLocal(numId)
    local finalTemplate = "rbxassetid://" .. numId

    if clothingType == "Shirt" then
        local shirt = char:FindFirstChildOfClass("Shirt") or Instance.new("Shirt", char)
        if loaded and loaded:IsA("Shirt") then
            finalTemplate = loaded.ShirtTemplate
        elseif loaded and loaded:FindFirstChildOfClass("Shirt") then
            finalTemplate = loaded:FindFirstChildOfClass("Shirt").ShirtTemplate
        end
        shirt.ShirtTemplate = finalTemplate
        shirt:SetAttribute("CustomAssetId", numId)
        if saveToState ~= false then SavedState.ShirtId = numId end

    elseif clothingType == "Pants" then
        local pants = char:FindFirstChildOfClass("Pants") or Instance.new("Pants", char)
        if loaded and loaded:IsA("Pants") then
            finalTemplate = loaded.PantsTemplate
        elseif loaded and loaded:FindFirstChildOfClass("Pants") then
            finalTemplate = loaded:FindFirstChildOfClass("Pants").PantsTemplate
        end
        pants.PantsTemplate = finalTemplate
        pants:SetAttribute("CustomAssetId", numId)
        if saveToState ~= false then SavedState.PantsId = numId end

    elseif clothingType == "TShirt" then
        local tshirt = char:FindFirstChildOfClass("ShirtGraphic") or Instance.new("ShirtGraphic", char)
        if loaded and loaded:IsA("ShirtGraphic") then
            finalTemplate = loaded.Graphic
        elseif loaded and loaded:FindFirstChildOfClass("ShirtGraphic") then
            finalTemplate = loaded:FindFirstChildOfClass("ShirtGraphic").Graphic
        end
        tshirt.Graphic = finalTemplate
        tshirt:SetAttribute("CustomAssetId", numId)
        if saveToState ~= false then SavedState.TShirtId = numId end
    end

    if loaded then loaded:Destroy() end
    if RefreshAllEquippedUI then RefreshAllEquippedUI() end
    return true, clothingType .. " updated!"
end

local function SetFace(assetId, saveToState)
    local char = GetTargetCharacter()
    if not char then return false, "Character not found." end
    local head = char:FindFirstChild("Head")
    if not head then return false, "Head not found." end

    local _, numId = FormatAssetId(assetId)
    if not numId then return false, "Invalid ID." end

    local face = head:FindFirstChildOfClass("Decal")
    if not face then
        face = Instance.new("Decal")
        face.Name = "face"
        face.Face = Enum.NormalId.Front
        face.Parent = head
    end

    local loaded = LoadAssetLocal(numId)
    if loaded and loaded:IsA("Decal") then
        face.Texture = loaded.Texture
    elseif loaded and loaded:FindFirstChildOfClass("Decal") then
        face.Texture = loaded:FindFirstChildOfClass("Decal").Texture
    else
        face.Texture = "rbxassetid://" .. numId
    end

    face:SetAttribute("CustomAssetId", numId)
    if loaded then loaded:Destroy() end
    if saveToState ~= false then SavedState.FaceId = numId end
    if RefreshAllEquippedUI then RefreshAllEquippedUI() end
    return true, "Face updated!"
end

local function SetUniformSkinColor(color3, saveToState)
    local char = GetTargetCharacter()
    if not char then return end

    local bodyColors = char:FindFirstChildOfClass("BodyColors") or Instance.new("BodyColors", char)
    bodyColors.HeadColor3 = color3
    bodyColors.TorsoColor3 = color3
    bodyColors.LeftArmColor3 = color3
    bodyColors.RightArmColor3 = color3
    bodyColors.LeftLegColor3 = color3
    bodyColors.RightLegColor3 = color3

    for _, part in ipairs(char:GetChildren()) do
        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
            part.Color = color3
            part:SetAttribute("OrigColor", color3)
        end
    end

    if saveToState ~= false then SavedState.LimbColors = color3 end
    if RefreshAllEquippedUI then RefreshAllEquippedUI() end
end

local function SetHeadless(enabled, saveToState)
    local char = GetTargetCharacter()
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end

    head.Transparency = enabled and 1 or 0
    local face = head:FindFirstChildOfClass("Decal")
    if face then
        face.Transparency = enabled and 1 or 0
    end

    if saveToState ~= false then SavedState.Headless = enabled end
    if RefreshAllEquippedUI then RefreshAllEquippedUI() end
end

local function ApplyR15Scales(scales, saveToState)
    local char = GetTargetCharacter()
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.RigType ~= Enum.HumanoidRigType.R15 then return end

    local map = {
        BodyHeightScale = scales.Height,
        BodyWidthScale = scales.Width,
        BodyDepthScale = scales.Depth or scales.Width,
        HeadScale = scales.Head
    }

    for scaleName, value in pairs(map) do
        local numVal = hum:FindFirstChild(scaleName)
        if numVal and numVal:IsA("NumberValue") and value then
            numVal.Value = value
        end
    end

    if saveToState ~= false then SavedState.Scales = scales end
end

local function SwitchRigManual(targetRigType)
    local currentChar = GetTargetCharacter()
    if not currentChar then return false, "Character not found." end
    local currentHum = currentChar:FindFirstChildOfClass("Humanoid")
    if not currentHum then return false, "Humanoid not found." end

    local desc = Instance.new("HumanoidDescription")
    pcall(function()
        desc = currentHum:GetAppliedDescription()
    end)

    if SavedState.ShirtId then desc.Shirt = SavedState.ShirtId end
    if SavedState.PantsId then desc.Pants = SavedState.PantsId end
    if SavedState.TShirtId then desc.GraphicTShirt = SavedState.TShirtId end
    if SavedState.FaceId then desc.Face = SavedState.FaceId end

    local ok, msg = BuildVisualRigFromDescription(desc, targetRigType, nil)
    if ok then
        for _, id in ipairs(SavedState.AddedAccessories) do
            EquipAccessoryById(id, false)
        end
        if SavedState.LimbColors then SetUniformSkinColor(SavedState.LimbColors, false) end
        if SavedState.Headless then SetHeadless(true, false) end
        if RefreshAllEquippedUI then RefreshAllEquippedUI() end
    end
    return ok, msg
end

local function SaveCurrentAvatarToLibrary(avatarName)
    local cleanName = tostring(avatarName or ""):match("^%s*(.-)%s*$")
    if cleanName == "" then
        return false, "Enter a name for your avatar!"
    end
    if #SavedLibrary >= 100 then
        return false, "100 saved avatars limit reached!"
    end

    local char = GetTargetCharacter()
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then
        return false, "Character not found."
    end

    local ok, desc = pcall(function()
        return hum:GetAppliedDescription()
    end)
    if not ok or not desc then
        return false, "Failed to read current appearance."
    end

    if SavedState.ShirtId then desc.Shirt = SavedState.ShirtId end
    if SavedState.PantsId then desc.Pants = SavedState.PantsId end
    if SavedState.TShirtId then desc.GraphicTShirt = SavedState.TShirtId end
    if SavedState.FaceId then desc.Face = SavedState.FaceId end

    local extraIds = {}
    for _, acc in ipairs(char:GetChildren()) do
        if acc:IsA("Accessory") then
            local cid = acc:GetAttribute("CustomSkinId")
            if cid then table.insert(extraIds, cid) end
        end
    end

    local rigStr = (hum.RigType == Enum.HumanoidRigType.R6) and "R6" or "R15"
    local dateStr = os.date("%b %d, %Y")

    local entry = {
        Name = cleanName,
        Rig = rigStr,
        Date = dateStr,
        Source = (VisualRig and VisualRig.Parent) and "Custom Outfit" or "My character",
        Data = SerializeDescription(desc, extraIds)
    }

    table.insert(SavedLibrary, 1, entry)
    SaveLibraryToDisk()
    SavedState.ActiveLibraryIndex = 1
    if RefreshLibraryUI then RefreshLibraryUI() end
    return true, "Avatar '" .. cleanName .. "' saved to My Library!"
end

local function EquipSavedLibraryEntry(index)
    local entry = SavedLibrary[index]
    if not entry or not entry.Data then
        return false, "Saved avatar not found."
    end

    local desc, extraAccessories = DeserializeToDescription(entry.Data)
    local rigType = (entry.Rig == "R6") and Enum.HumanoidRigType.R6 or Enum.HumanoidRigType.R15
    local resolvedAnims = ExtractPlayerAnimations(desc, rigType)

    local ok, msg = BuildVisualRigFromDescription(desc, rigType, resolvedAnims)
    if not ok then
        return false, msg
    end

    SavedState.AddedAccessories = {}
    for _, accId in ipairs(extraAccessories) do
        if accId and accId ~= 0 then
            EquipAccessoryById(accId, true)
        end
    end

    SavedState.ActiveLibraryIndex = index
    SavedState.ClonedUserId = nil
    SavedState.ShirtId = (desc.Shirt ~= 0) and desc.Shirt or nil
    SavedState.PantsId = (desc.Pants ~= 0) and desc.Pants or nil
    SavedState.TShirtId = (desc.GraphicTShirt ~= 0) and desc.GraphicTShirt or nil
    SavedState.FaceId = (desc.Face ~= 0) and desc.Face or nil
    SavedState.LimbColors = nil

    if RefreshAllEquippedUI then RefreshAllEquippedUI() end
    if RefreshLibraryUI then RefreshLibraryUI() end
    return true, "Equipped '" .. entry.Name .. "'!"
end

local function ImportShareCodeToLibrary(rawCode, customName)
    local code = tostring(rawCode or ""):match("^%s*(.-)%s*$")
    if code == "" then return false, "Paste a valid code." end

    if code:match("^%d+$") and tonumber(code) and tonumber(code) > 100000 then
        local okOutfit, outfitDesc = pcall(function()
            return Players:GetHumanoidDescriptionFromOutfitId(tonumber(code))
        end)
        if okOutfit and outfitDesc then
            local name = (customName and customName ~= "") and customName or ("Outfit #" .. code)
            table.insert(SavedLibrary, 1, {
                Name = name,
                Rig = "R15",
                Date = os.date("%b %d, %Y"),
                Source = "Outfit ID",
                Data = SerializeDescription(outfitDesc, nil)
            })
            SaveLibraryToDisk()
            if RefreshLibraryUI then RefreshLibraryUI() end
            return EquipSavedLibraryEntry(1)
        end
    end

    code = code:gsub("^FOBIAH:", "")
    local ok, decoded = pcall(function()
        return HttpService:JSONDecode(code)
    end)
    if not ok or type(decoded) ~= "table" or type(decoded.Data) ~= "table" then
        return false, "Invalid or corrupted share code."
    end

    local name = (customName and customName ~= "") and customName or (decoded.Name or "Imported Skin")
    table.insert(SavedLibrary, 1, {
        Name = name,
        Rig = decoded.Rig or "R15",
        Date = os.date("%b %d, %Y"),
        Source = "Shared Code",
        Data = decoded.Data
    })
    SaveLibraryToDisk()
    if RefreshLibraryUI then RefreshLibraryUI() end
    return EquipSavedLibraryEntry(1)
end

local function ApplyAnimPackPreset(preset)
    local currentChar = GetTargetCharacter()
    if not currentChar then return false, "Character not found." end
    local currentHum = currentChar:FindFirstChildOfClass("Humanoid")
    if not currentHum then return false, "Humanoid not found." end

    if not VisualRig or currentHum.RigType ~= Enum.HumanoidRigType.R15 then
        local ok, msg = SwitchRigManual(Enum.HumanoidRigType.R15)
        if not ok then return false, msg end
        currentChar = VisualRig
        currentHum = currentChar:FindFirstChildOfClass("Humanoid")
    end

    local resolved = {
        Idle = ResolveAnimationIdFromCatalog(preset.Ids.Idle, DefaultAnimIds.R15.Idle),
        Walk = ResolveAnimationIdFromCatalog(preset.Ids.Walk, DefaultAnimIds.R15.Walk),
        Run = ResolveAnimationIdFromCatalog(preset.Ids.Run, DefaultAnimIds.R15.Run),
        Jump = ResolveAnimationIdFromCatalog(preset.Ids.Jump, DefaultAnimIds.R15.Jump),
        Fall = ResolveAnimationIdFromCatalog(preset.Ids.Fall, DefaultAnimIds.R15.Fall),
        Climb = ResolveAnimationIdFromCatalog(preset.Ids.Climb, DefaultAnimIds.R15.Climb),
        Swim = ResolveAnimationIdFromCatalog(preset.Ids.Swim, DefaultAnimIds.R15.Swim),
        Sit = DefaultAnimIds.R15.Sit
    }

    SavedState.CustomAnimIds = resolved
    SetupVisualAnimations(currentHum, Enum.HumanoidRigType.R15, resolved)
    PlayVisualAnim("Idle")
    return true, preset.Name .. " animation applied!"
end

local function FetchPlayerProfile1to1(username)
    local success, userId = pcall(function()
        return Players:GetUserIdFromNameAsync(username)
    end)
    if not success or not userId then
        return false, "Player not found."
    end

    local descSuccess, desc = pcall(function()
        return Players:GetHumanoidDescriptionFromUserId(userId)
    end)
    if not descSuccess or not desc then
        return false, "Failed to fetch player profile."
    end

    local targetRig = Enum.HumanoidRigType.R15
    local infoOk, info = pcall(function()
        return Players:GetCharacterAppearanceInfoAsync(userId)
    end)
    if infoOk and info and info.playerAvatarType == "R6" then
        targetRig = Enum.HumanoidRigType.R6
    end

    return true, {
        UserId = userId,
        Username = username,
        Description = desc,
        RigType = targetRig
    }
end

local function CopyPlayerOutfit1to1(username)
    local okFetch, profile = FetchPlayerProfile1to1(username)
    if not okFetch then
        return false, profile
    end

    local targetRig = profile.RigType
    if SavedState.CopyTargetRig then
        local currentChar = GetTargetCharacter()
        local currentHum = currentChar and currentChar:FindFirstChildOfClass("Humanoid")
        if currentHum then
            targetRig = currentHum.RigType
        end
    end

    local resolvedAnims = ExtractPlayerAnimations(profile.Description, targetRig)

    local ok, msg = BuildVisualRigFromDescription(profile.Description, targetRig, resolvedAnims)
    if not ok then
        return false, msg
    end

    SavedState.ClonedUserId = profile.UserId
    SavedState.ActiveLibraryIndex = nil
    SavedState.AddedAccessories = {}
    SavedState.ShirtId = (profile.Description.Shirt ~= 0) and profile.Description.Shirt or nil
    SavedState.PantsId = (profile.Description.Pants ~= 0) and profile.Description.Pants or nil
    SavedState.TShirtId = (profile.Description.GraphicTShirt ~= 0) and profile.Description.GraphicTShirt or nil
    SavedState.FaceId = (profile.Description.Face ~= 0) and profile.Description.Face or nil
    SavedState.LimbColors = nil

    if RefreshAllEquippedUI then RefreshAllEquippedUI() end
    return true, "Cloned 1:1 avatar from " .. username .. "!", profile
end

local function ReapplySavedState()
    task.wait(0.6)
    if SavedState.ActiveLibraryIndex and SavedLibrary[SavedState.ActiveLibraryIndex] then
        EquipSavedLibraryEntry(SavedState.ActiveLibraryIndex)
        return
    elseif SavedState.ClonedUserId then
        local descOk, desc = pcall(function()
            return Players:GetHumanoidDescriptionFromUserId(SavedState.ClonedUserId)
        end)
        if descOk and desc then
            local rig = SavedState.ActiveRigType or Enum.HumanoidRigType.R15
            BuildVisualRigFromDescription(desc, rig, SavedState.CustomAnimIds)
        end
    elseif SavedState.ActiveRigType then
        SwitchRigManual(SavedState.ActiveRigType)
        if SavedState.CustomAnimIds and VisualRig then
            local hum = VisualRig:FindFirstChildOfClass("Humanoid")
            if hum then SetupVisualAnimations(hum, SavedState.ActiveRigType, SavedState.CustomAnimIds) end
        end
    end

    local char = GetTargetCharacter()
    if not char then return end

    for _, acc in ipairs(char:GetChildren()) do
        if acc:IsA("Accessory") and table.find(SavedState.RemovedAccessoryNames, acc.Name) then
            acc:Destroy()
        end
    end

    for _, id in ipairs(SavedState.AddedAccessories) do
        EquipAccessoryById(id, false)
    end

    if SavedState.ShirtId then SetClothing("Shirt", SavedState.ShirtId, false) end
    if SavedState.PantsId then SetClothing("Pants", SavedState.PantsId, false) end
    if SavedState.TShirtId then SetClothing("TShirt", SavedState.TShirtId, false) end
    if SavedState.FaceId then SetFace(SavedState.FaceId, false) end
    if SavedState.LimbColors then SetUniformSkinColor(SavedState.LimbColors, false) end
    if SavedState.Headless then SetHeadless(true, false) end
    ApplyR15Scales(SavedState.Scales, false)
    if RefreshAllEquippedUI then RefreshAllEquippedUI() end
end

LocalPlayer.CharacterAdded:Connect(function()
    if SavedState.KeepOnRespawn then
        ReapplySavedState()
    else
        DestroyVisualRig()
    end
end)

local Theme = {
    BgMain = Color3.fromRGB(11, 15, 23),
    BgSidebar = Color3.fromRGB(14, 19, 30),
    BgCard = Color3.fromRGB(19, 26, 40),
    BgCardElevated = Color3.fromRGB(24, 33, 50),
    BgInput = Color3.fromRGB(12, 16, 25),
    Accent = Color3.fromRGB(115, 210, 255),
    AccentBright = Color3.fromRGB(165, 230, 255),
    AccentDark = Color3.fromRGB(10, 22, 36),
    Danger = Color3.fromRGB(244, 63, 94),
    Success = Color3.fromRGB(56, 189, 248),
    TextPrimary = Color3.fromRGB(238, 246, 255),
    TextSecondary = Color3.fromRGB(130, 158, 188),
    Stroke = Color3.fromRGB(36, 54, 80),
    StrokeGlow = Color3.fromRGB(115, 210, 255)
}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FobiahEdgyUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 9999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

local function AnimTween(obj, props, duration)
    if not SavedState.UIEffects.Animations then
        for k, v in pairs(props) do obj[k] = v end
        return
    end
    TweenService:Create(obj, TweenInfo.new(duration or 0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props):Play()
end

local function AddCorner(parent, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 8)
    corner.Parent = parent
    return corner
end

local function AddStroke(parent, color, thickness, transparency)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color or Theme.Stroke
    stroke.Thickness = thickness or 1
    stroke.Transparency = transparency or 0
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = parent
    return stroke
end

local OuterGlow = Instance.new("ImageLabel")
OuterGlow.Name = "OuterGlow"
OuterGlow.AnchorPoint = Vector2.new(0.5, 0.5)
OuterGlow.Position = UDim2.new(0.5, 0, 0.5, 0)
OuterGlow.Size = UDim2.new(0, 746, 0, 536)
OuterGlow.BackgroundTransparency = 1
OuterGlow.Image = "rbxassetid://6014261993"
OuterGlow.ImageColor3 = Theme.Accent
OuterGlow.ImageTransparency = 0.72
OuterGlow.ScaleType = Enum.ScaleType.Slice
OuterGlow.SliceCenter = Rect.new(49, 49, 450, 450)
OuterGlow.Parent = ScreenGui

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 690, 0, 480)
MainFrame.Position = UDim2.new(0.5, -345, 0.5, -240)
MainFrame.BackgroundColor3 = Theme.BgMain
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
AddCorner(MainFrame, 12)
local MainStroke = AddStroke(MainFrame, Theme.StrokeGlow, 1.4, 0.35)

local TopAccentLine = Instance.new("Frame")
TopAccentLine.Size = UDim2.new(1, 0, 0, 2)
TopAccentLine.BackgroundColor3 = Color3.new(1, 1, 1)
TopAccentLine.BorderSizePixel = 0
TopAccentLine.ZIndex = 10
TopAccentLine.Parent = MainFrame

local TopLineGrad = Instance.new("UIGradient")
TopLineGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 45, 75)),
    ColorSequenceKeypoint.new(0.5, Theme.AccentBright),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(25, 45, 75))
})
TopLineGrad.Parent = TopAccentLine

RunService.RenderStepped:Connect(function()
    if MainFrame and MainFrame.Parent and OuterGlow and OuterGlow.Parent then
        OuterGlow.Visible = MainFrame.Visible and SavedState.UIEffects.AmbientGlow
        OuterGlow.Position = UDim2.fromOffset(
            MainFrame.AbsolutePosition.X + MainFrame.AbsoluteSize.X * 0.5,
            MainFrame.AbsolutePosition.Y + MainFrame.AbsoluteSize.Y * 0.5
        )
        OuterGlow.Size = UDim2.fromOffset(MainFrame.AbsoluteSize.X + 56, MainFrame.AbsoluteSize.Y + 56)
    end
end)

local dragging, dragInput, dragStart, startPos
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 48)
TopBar.BackgroundColor3 = Theme.BgSidebar
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

TopBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local LogoBadge = Instance.new("Frame")
LogoBadge.Size = UDim2.new(0, 28, 0, 28)
LogoBadge.Position = UDim2.new(0, 14, 0.5, -14)
LogoBadge.BackgroundColor3 = Theme.Accent
LogoBadge.Parent = TopBar
AddCorner(LogoBadge, 7)

local LogoIcon = Instance.new("TextLabel")
LogoIcon.Size = UDim2.fromScale(1, 1)
LogoIcon.BackgroundTransparency = 1
LogoIcon.Text = "F"
LogoIcon.Font = Enum.Font.GothamBold
LogoIcon.TextSize = 16
LogoIcon.TextColor3 = Theme.AccentDark
LogoIcon.Parent = LogoBadge

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0, 120, 1, 0)
TitleLabel.Position = UDim2.new(0, 50, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "FOBIAH"
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 16
TitleLabel.TextColor3 = Theme.TextPrimary
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

local VersionPill = Instance.new("TextLabel")
VersionPill.Size = UDim2.new(0, 74, 0, 20)
VersionPill.Position = UDim2.new(0, 122, 0.5, -10)
VersionPill.BackgroundColor3 = Theme.BgCardElevated
VersionPill.Text = "ICE EDITION"
VersionPill.Font = Enum.Font.GothamBold
VersionPill.TextSize = 9
VersionPill.TextColor3 = Theme.Accent
VersionPill.Parent = TopBar
AddCorner(VersionPill, 5)
AddStroke(VersionPill, Theme.Accent, 1, 0.55)

local ToastLabel = Instance.new("TextLabel")
ToastLabel.Size = UDim2.new(0, 260, 0, 28)
ToastLabel.Position = UDim2.new(1, -342, 0.5, -14)
ToastLabel.BackgroundColor3 = Theme.BgCard
ToastLabel.Text = "Ready • Press " .. SavedState.ToggleKey.Name .. " to toggle"
ToastLabel.Font = Enum.Font.GothamMedium
ToastLabel.TextSize = 11
ToastLabel.TextColor3 = Theme.TextSecondary
ToastLabel.Parent = TopBar
AddCorner(ToastLabel, 6)
AddStroke(ToastLabel, Theme.Stroke, 1)

local function Notify(msg, isError)
    ToastLabel.Text = msg
    ToastLabel.TextColor3 = isError and Theme.Danger or Theme.AccentBright
    task.delay(3.5, function()
        if ToastLabel.Text == msg then
            ToastLabel.TextColor3 = Theme.TextSecondary
        end
    end)
end

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -38, 0.5, -14)
CloseBtn.BackgroundColor3 = Theme.BgCard
CloseBtn.Text = ""
CloseBtn.Parent = TopBar
AddCorner(CloseBtn, 6)

local CloseIcon = Instance.new("ImageLabel")
CloseIcon.AnchorPoint = Vector2.new(0.5, 0.5)
CloseIcon.Position = UDim2.fromScale(0.5, 0.5)
CloseIcon.Size = UDim2.fromOffset(14, 14)
CloseIcon.BackgroundTransparency = 1
CloseIcon.ImageColor3 = Theme.TextSecondary
CloseIcon.Parent = CloseBtn
ApplyModernIcon(CloseIcon, "x")

CloseBtn.MouseButton1Click:Connect(function()
    DestroyVisualRig()
    ScreenGui:Destroy()
end)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -72, 0.5, -14)
MinBtn.BackgroundColor3 = Theme.BgCard
MinBtn.Text = ""
MinBtn.Parent = TopBar
AddCorner(MinBtn, 6)

local MinIcon = Instance.new("ImageLabel")
MinIcon.AnchorPoint = Vector2.new(0.5, 0.5)
MinIcon.Position = UDim2.fromScale(0.5, 0.5)
MinIcon.Size = UDim2.fromOffset(14, 14)
MinIcon.BackgroundTransparency = 1
MinIcon.ImageColor3 = Theme.TextSecondary
MinIcon.Parent = MinBtn
ApplyModernIcon(MinIcon, "minus")

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    local targetSize = minimized and UDim2.new(0, 690, 0, 48) or UDim2.new(0, 690, 0, 480)
    AnimTween(MainFrame, { Size = targetSize }, 0.25)
end)

local listeningBind = false
UserInputService.InputBegan:Connect(function(input, gp)
    if listeningBind then return end
    if not gp and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == SavedState.ToggleKey and ScreenGui.Parent then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Size = UDim2.new(0, 175, 1, -48)
Sidebar.Position = UDim2.new(0, 0, 0, 48)
Sidebar.BackgroundColor3 = Theme.BgSidebar
Sidebar.BorderSizePixel = 0
Sidebar.ScrollBarThickness = 2
Sidebar.ScrollBarImageColor3 = Theme.Accent
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
Sidebar.Parent = MainFrame

local SidebarDivider = Instance.new("Frame")
SidebarDivider.Size = UDim2.new(0, 1, 1, -48)
SidebarDivider.Position = UDim2.new(0, 174, 0, 48)
SidebarDivider.BackgroundColor3 = Theme.Stroke
SidebarDivider.BorderSizePixel = 0
SidebarDivider.ZIndex = 5
SidebarDivider.Parent = MainFrame

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding = UDim.new(0, 6)
SidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
SidebarLayout.Parent = Sidebar

local SidebarPad = Instance.new("UIPadding")
SidebarPad.PaddingTop = UDim.new(0, 14)
SidebarPad.PaddingBottom = UDim.new(0, 14)
SidebarPad.Parent = Sidebar

local PagesContainer = Instance.new("Frame")
PagesContainer.Size = UDim2.new(1, -175, 1, -48)
PagesContainer.Position = UDim2.new(0, 175, 0, 48)
PagesContainer.BackgroundTransparency = 1
PagesContainer.Parent = MainFrame

local Tabs = {}
local Pages = {}

local function CreateTab(name, iconName)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 152, 0, 38)
    btn.BackgroundColor3 = Theme.BgSidebar
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = Sidebar
    AddCorner(btn, 8)
    local btnStroke = AddStroke(btn, Theme.Accent, 1, 1)

    local iconImg = Instance.new("ImageLabel")
    iconImg.AnchorPoint = Vector2.new(0, 0.5)
    iconImg.Position = UDim2.new(0, 12, 0.5, 0)
    iconImg.Size = UDim2.fromOffset(16, 16)
    iconImg.BackgroundTransparency = 1
    iconImg.ImageColor3 = Theme.TextSecondary
    iconImg.ScaleType = Enum.ScaleType.Fit
    iconImg.Parent = btn
    ApplyModernIcon(iconImg, iconName)

    local textLbl = Instance.new("TextLabel")
    textLbl.Position = UDim2.new(0, 36, 0, 0)
    textLbl.Size = UDim2.new(1, -42, 1, 0)
    textLbl.BackgroundTransparency = 1
    textLbl.Text = name
    textLbl.Font = Enum.Font.GothamMedium
    textLbl.TextSize = 13
    textLbl.TextColor3 = Theme.TextSecondary
    textLbl.TextXAlignment = Enum.TextXAlignment.Left
    textLbl.Parent = btn

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = Theme.Accent
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = PagesContainer

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 10)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.Parent = page

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 14)
    pad.PaddingBottom = UDim.new(0, 14)
    pad.Parent = page

    btn.MouseEnter:Connect(function()
        if not page.Visible then
            AnimTween(btn, { BackgroundColor3 = Theme.BgCard }, 0.15)
            AnimTween(textLbl, { TextColor3 = Theme.TextPrimary }, 0.15)
            AnimTween(iconImg, { ImageColor3 = Theme.Accent }, 0.15)
        end
    end)
    btn.MouseLeave:Connect(function()
        if not page.Visible then
            AnimTween(btn, { BackgroundColor3 = Theme.BgSidebar }, 0.15)
            AnimTween(textLbl, { TextColor3 = Theme.TextSecondary }, 0.15)
            AnimTween(iconImg, { ImageColor3 = Theme.TextSecondary }, 0.15)
        end
    end)

    btn.MouseButton1Click:Connect(function()
        for _, entry in ipairs(Tabs) do
            AnimTween(entry.Btn, { BackgroundColor3 = Theme.BgSidebar }, 0.18)
            AnimTween(entry.Text, { TextColor3 = Theme.TextSecondary }, 0.18)
            AnimTween(entry.Icon, { ImageColor3 = Theme.TextSecondary }, 0.18)
            AnimTween(entry.Stroke, { Transparency = 1 }, 0.18)
        end
        for _, p in ipairs(Pages) do
            p.Visible = false
        end
        AnimTween(btn, { BackgroundColor3 = Theme.BgCardElevated }, 0.18)
        AnimTween(textLbl, { TextColor3 = Theme.AccentBright }, 0.18)
        AnimTween(iconImg, { ImageColor3 = Theme.AccentBright }, 0.18)
        AnimTween(btnStroke, { Transparency = 0.35 }, 0.18)
        page.Visible = true
        if RefreshAllEquippedUI then RefreshAllEquippedUI() end
        if RefreshLibraryUI then RefreshLibraryUI() end
    end)

    table.insert(Tabs, { Btn = btn, Text = textLbl, Icon = iconImg, Stroke = btnStroke })
    table.insert(Pages, page)
    return page, btn, textLbl, iconImg, btnStroke
end

local function CreateInputCard(parent, title, placeholder, buttonText, callback)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, 480, 0, 76)
    card.BackgroundColor3 = Theme.BgCard
    card.Parent = parent
    AddCorner(card, 8)
    local cStroke = AddStroke(card, Theme.Stroke, 1)

    card.MouseEnter:Connect(function() AnimTween(cStroke, { Color = Theme.Accent, Transparency = 0.45 }, 0.15) end)
    card.MouseLeave:Connect(function() AnimTween(cStroke, { Color = Theme.Stroke, Transparency = 0 }, 0.2) end)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -24, 0, 22)
    lbl.Position = UDim2.new(0, 12, 0, 6)
    lbl.BackgroundTransparency = 1
    lbl.Text = title
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 12
    lbl.TextColor3 = Theme.TextPrimary
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = card

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0, 342, 0, 34)
    box.Position = UDim2.new(0, 12, 0, 32)
    box.BackgroundColor3 = Theme.BgInput
    box.PlaceholderText = placeholder
    box.PlaceholderColor3 = Theme.TextSecondary
    box.Text = ""
    box.Font = Enum.Font.Gotham
    box.TextSize = 12
    box.TextColor3 = Theme.TextPrimary
    box.ClearTextOnFocus = false
    box.Parent = card
    AddCorner(box, 6)
    AddStroke(box, Theme.Stroke, 1)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 104, 0, 34)
    btn.Position = UDim2.new(1, -116, 0, 32)
    btn.BackgroundColor3 = Theme.Accent
    btn.Text = buttonText
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.TextColor3 = Theme.AccentDark
    btn.Parent = card
    AddCorner(btn, 6)

    btn.MouseButton1Click:Connect(function()
        callback(box.Text, box)
    end)

    return card
end

local PageClone, FirstTabBtn, FirstTabText, FirstTabIcon, FirstTabStroke = CreateTab("Clone Avatar", "users")

local CloneStudioCard = Instance.new("Frame")
CloneStudioCard.Size = UDim2.new(0, 480, 0, 256)
CloneStudioCard.BackgroundColor3 = Theme.BgCard
CloneStudioCard.Parent = PageClone
AddCorner(CloneStudioCard, 10)
AddStroke(CloneStudioCard, Theme.Accent, 1.2, 0.4)

local ViewportBox = Instance.new("Frame")
ViewportBox.Size = UDim2.new(0, 180, 0, 232)
ViewportBox.Position = UDim2.new(0, 12, 0, 12)
ViewportBox.BackgroundColor3 = Theme.BgInput
ViewportBox.Parent = CloneStudioCard
AddCorner(ViewportBox, 8)
AddStroke(ViewportBox, Theme.Stroke, 1)

local Viewport = Instance.new("ViewportFrame")
Viewport.Size = UDim2.fromScale(1, 1)
Viewport.BackgroundTransparency = 1
Viewport.Ambient = Color3.fromRGB(195, 220, 250)
Viewport.LightColor = Color3.fromRGB(255, 255, 255)
Viewport.LightDirection = Vector3.new(-1, -1, -1)
Viewport.Parent = ViewportBox

local WorldModel = Instance.new("WorldModel")
WorldModel.Parent = Viewport

local VpCamera = Instance.new("Camera")
VpCamera.FieldOfView = 42
VpCamera.Parent = Viewport
Viewport.CurrentCamera = VpCamera

local VpHint = Instance.new("TextLabel")
VpHint.Size = UDim2.new(1, 0, 0, 20)
VpHint.Position = UDim2.new(0, 0, 1, -22)
VpHint.BackgroundTransparency = 1
VpHint.Text = "Drag: Rotate • Scroll: Zoom"
VpHint.Font = Enum.Font.GothamMedium
VpHint.TextSize = 9
VpHint.TextColor3 = Theme.TextSecondary
VpHint.Parent = ViewportBox

local vpYaw = math.rad(20)
local vpDistance = 9.8
local vpDragging = false
local vpLastX = 0
local PreviewRigModel = nil

ViewportBox.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        vpDragging = true
        vpLastX = input.Position.X
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        vpDragging = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if vpDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local dx = input.Position.X - vpLastX
        vpLastX = input.Position.X
        vpYaw = vpYaw + (dx * 0.015)
    end
end)
ViewportBox.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseWheel then
        vpDistance = math.clamp(vpDistance - (input.Position.Z * 0.8), 5.5, 15.0)
    end
end)

RunService.RenderStepped:Connect(function(dt)
    if PreviewRigModel and PreviewRigModel.Parent and PageClone.Visible then
        if not vpDragging then
            vpYaw = (vpYaw + dt * 0.5) % (math.pi * 2)
        end
        local root = PreviewRigModel:FindFirstChild("HumanoidRootPart") or PreviewRigModel.PrimaryPart
        if root then
            local center = root.Position + Vector3.new(0, 0.1, 0)
            local camOffset = CFrame.Angles(0, vpYaw, 0) * Vector3.new(0, 0.7, -vpDistance)
            VpCamera.CFrame = CFrame.lookAt(center + camOffset, center)
        end
    end
end)

local function Render3DAvatarPreview(desc, rigType)
    if PreviewRigModel then
        PreviewRigModel:Destroy()
        PreviewRigModel = nil
    end

    local ok, model = pcall(function()
        return Players:CreateHumanoidModelFromDescription(desc, rigType or Enum.HumanoidRigType.R15)
    end)
    if not ok or not model then return end

    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("Script") or d:IsA("LocalScript") then
            d:Destroy()
        end
    end

    local root = model:FindFirstChild("HumanoidRootPart")
    if root then
        model.PrimaryPart = root
        model:PivotTo(CFrame.new(0, 0, 0))
    end
    model.Parent = WorldModel
    PreviewRigModel = model
end

task.spawn(function()
    local ok, desc = pcall(function()
        return Players:GetHumanoidDescriptionFromUserId(LocalPlayer.UserId)
    end)
    if ok and desc then
        Render3DAvatarPreview(desc, Enum.HumanoidRigType.R15)
    end
end)

local CloneRightPanel = Instance.new("Frame")
CloneRightPanel.Size = UDim2.new(0, 264, 0, 232)
CloneRightPanel.Position = UDim2.new(0, 204, 0, 12)
CloneRightPanel.BackgroundTransparency = 1
CloneRightPanel.Parent = CloneStudioCard

local CloneHeader = Instance.new("TextLabel")
CloneHeader.Size = UDim2.new(1, 0, 0, 22)
CloneHeader.BackgroundTransparency = 1
CloneHeader.Text = "Clone 1:1 Avatar + 3D Preview"
CloneHeader.Font = Enum.Font.GothamBold
CloneHeader.TextSize = 14
CloneHeader.TextColor3 = Theme.TextPrimary
CloneHeader.TextXAlignment = Enum.TextXAlignment.Left
CloneHeader.Parent = CloneRightPanel

local CloneSub = Instance.new("TextLabel")
CloneSub.Size = UDim2.new(1, 0, 0, 34)
CloneSub.Position = UDim2.new(0, 0, 0, 24)
CloneSub.BackgroundTransparency = 1
CloneSub.Text = "Enter a username to preview the full 3D character and clone clothes, bundles, accessories and animations."
CloneSub.Font = Enum.Font.Gotham
CloneSub.TextSize = 11
CloneSub.TextColor3 = Theme.TextSecondary
CloneSub.TextWrapped = true
CloneSub.TextXAlignment = Enum.TextXAlignment.Left
CloneSub.Parent = CloneRightPanel

local CloneUserBox = Instance.new("TextBox")
CloneUserBox.Size = UDim2.new(1, 0, 0, 36)
CloneUserBox.Position = UDim2.new(0, 0, 0, 66)
CloneUserBox.BackgroundColor3 = Theme.BgInput
CloneUserBox.PlaceholderText = "Player username (e.g. Roblox)"
CloneUserBox.PlaceholderColor3 = Theme.TextSecondary
CloneUserBox.Text = ""
CloneUserBox.Font = Enum.Font.GothamMedium
CloneUserBox.TextSize = 12
CloneUserBox.TextColor3 = Theme.TextPrimary
CloneUserBox.ClearTextOnFocus = false
CloneUserBox.Parent = CloneRightPanel
AddCorner(CloneUserBox, 7)
AddStroke(CloneUserBox, Theme.Stroke, 1)

local TargetInfoLbl = Instance.new("TextLabel")
TargetInfoLbl.Size = UDim2.new(1, 0, 0, 20)
TargetInfoLbl.Position = UDim2.new(0, 0, 0, 108)
TargetInfoLbl.BackgroundTransparency = 1
TargetInfoLbl.Text = "3D Preview: " .. LocalPlayer.Name
TargetInfoLbl.Font = Enum.Font.GothamMedium
TargetInfoLbl.TextSize = 11
TargetInfoLbl.TextColor3 = Theme.Accent
TargetInfoLbl.TextXAlignment = Enum.TextXAlignment.Left
TargetInfoLbl.Parent = CloneRightPanel

local PreviewOnlyBtn = Instance.new("TextButton")
PreviewOnlyBtn.Size = UDim2.new(1, 0, 0, 36)
PreviewOnlyBtn.Position = UDim2.new(0, 0, 0, 136)
PreviewOnlyBtn.BackgroundColor3 = Theme.BgCardElevated
PreviewOnlyBtn.Text = ""
PreviewOnlyBtn.Parent = CloneRightPanel
AddCorner(PreviewOnlyBtn, 7)
AddStroke(PreviewOnlyBtn, Theme.Accent, 1, 0.45)

local PrevIcon = Instance.new("ImageLabel")
PrevIcon.AnchorPoint = Vector2.new(0.5, 0.5)
PrevIcon.Position = UDim2.new(0.5, -52, 0.5, 0)
PrevIcon.Size = UDim2.fromOffset(15, 15)
PrevIcon.BackgroundTransparency = 1
PrevIcon.ImageColor3 = Theme.Accent
PrevIcon.Parent = PreviewOnlyBtn
ApplyModernIcon(PrevIcon, "eye")

local PrevText = Instance.new("TextLabel")
PrevText.Size = UDim2.fromScale(1, 1)
PrevText.Position = UDim2.fromOffset(10, 0)
PrevText.BackgroundTransparency = 1
PrevText.Text = "Preview in 3D"
PrevText.Font = Enum.Font.GothamBold
PrevText.TextSize = 12
PrevText.TextColor3 = Theme.TextPrimary
PrevText.Parent = PreviewOnlyBtn

local CloneNowBtn = Instance.new("TextButton")
CloneNowBtn.Size = UDim2.new(1, 0, 0, 42)
CloneNowBtn.Position = UDim2.new(0, 0, 1, -42)
CloneNowBtn.BackgroundColor3 = Theme.Accent
CloneNowBtn.Text = ""
CloneNowBtn.Parent = CloneRightPanel
AddCorner(CloneNowBtn, 8)

local CloneBtnIcon = Instance.new("ImageLabel")
CloneBtnIcon.AnchorPoint = Vector2.new(0.5, 0.5)
CloneBtnIcon.Position = UDim2.new(0.5, -58, 0.5, 0)
CloneBtnIcon.Size = UDim2.fromOffset(16, 16)
CloneBtnIcon.BackgroundTransparency = 1
CloneBtnIcon.ImageColor3 = Theme.AccentDark
CloneBtnIcon.Parent = CloneNowBtn
ApplyModernIcon(CloneBtnIcon, "copy")

local CloneBtnText = Instance.new("TextLabel")
CloneBtnText.Size = UDim2.fromScale(1, 1)
CloneBtnText.Position = UDim2.fromOffset(10, 0)
CloneBtnText.BackgroundTransparency = 1
CloneBtnText.Text = "CLONE AVATAR"
CloneBtnText.Font = Enum.Font.GothamBold
CloneBtnText.TextSize = 13
CloneBtnText.TextColor3 = Theme.AccentDark
CloneBtnText.Parent = CloneNowBtn

PreviewOnlyBtn.MouseButton1Click:Connect(function()
    local target = CloneUserBox.Text
    if target == "" then return end
    Notify("Loading 3D model for " .. target .. "...", false)
    task.spawn(function()
        local ok, profile = FetchPlayerProfile1to1(target)
        if ok then
            Render3DAvatarPreview(profile.Description, profile.RigType)
            TargetInfoLbl.Text = "3D Preview: " .. profile.Username .. " (" .. profile.RigType.Name .. ")"
            Notify("3D Preview loaded!", false)
        else
            Notify(profile, true)
        end
    end)
end)

CloneNowBtn.MouseButton1Click:Connect(function()
    local target = CloneUserBox.Text
    if target == "" then return end
    Notify("Cloning 3D avatar from " .. target .. "...", false)
    task.spawn(function()
        local ok, msg, profile = CopyPlayerOutfit1to1(target)
        Notify(msg, not ok)
        if ok and profile then
            Render3DAvatarPreview(profile.Description, profile.RigType)
            TargetInfoLbl.Text = "Equipped 3D: " .. profile.Username .. " (" .. profile.RigType.Name .. ")"
        end
    end)
end)

local CopyRigCard = Instance.new("Frame")
CopyRigCard.Size = UDim2.new(0, 480, 0, 52)
CopyRigCard.BackgroundColor3 = Theme.BgCard
CopyRigCard.Parent = PageClone
AddCorner(CopyRigCard, 8)
AddStroke(CopyRigCard, Theme.Stroke, 1)

local CopyRigLbl = Instance.new("TextLabel")
CopyRigLbl.Size = UDim2.new(0, 310, 1, 0)
CopyRigLbl.Position = UDim2.new(0, 12, 0, 0)
CopyRigLbl.BackgroundTransparency = 1
CopyRigLbl.Text = "Also copy Target Player's R6 / R15 Rig"
CopyRigLbl.Font = Enum.Font.GothamMedium
CopyRigLbl.TextSize = 12
CopyRigLbl.TextColor3 = Theme.TextPrimary
CopyRigLbl.TextXAlignment = Enum.TextXAlignment.Left
CopyRigLbl.Parent = CopyRigCard

local CopyRigBtn = Instance.new("TextButton")
CopyRigBtn.Size = UDim2.new(0, 100, 0, 30)
CopyRigBtn.Position = UDim2.new(1, -112, 0.5, -15)
CopyRigBtn.BackgroundColor3 = Theme.Accent
CopyRigBtn.Text = "ENABLED"
CopyRigBtn.Font = Enum.Font.GothamBold
CopyRigBtn.TextSize = 11
CopyRigBtn.TextColor3 = Theme.AccentDark
CopyRigBtn.Parent = CopyRigCard
AddCorner(CopyRigBtn, 6)

CopyRigBtn.MouseButton1Click:Connect(function()
    SavedState.CopyTargetRig = not SavedState.CopyTargetRig
    CopyRigBtn.Text = SavedState.CopyTargetRig and "ENABLED" or "DISABLED"
    CopyRigBtn.BackgroundColor3 = SavedState.CopyTargetRig and Theme.Accent or Theme.BgInput
    CopyRigBtn.TextColor3 = SavedState.CopyTargetRig and Theme.AccentDark or Theme.TextSecondary
end)

local PageLibrary = CreateTab("My Library", "bookmark")

local HowCard = Instance.new("Frame")
HowCard.Size = UDim2.new(0, 480, 0, 174)
HowCard.BackgroundColor3 = Theme.BgCard
HowCard.Parent = PageLibrary
AddCorner(HowCard, 10)
AddStroke(HowCard, Theme.Stroke, 1)

local HowHeader = Instance.new("TextLabel")
HowHeader.Size = UDim2.new(1, -28, 0, 20)
HowHeader.Position = UDim2.new(0, 16, 0, 12)
HowHeader.BackgroundTransparency = 1
HowHeader.Text = "HOW IT WORKS"
HowHeader.Font = Enum.Font.GothamBold
HowHeader.TextSize = 11
HowHeader.TextColor3 = Theme.Accent
HowHeader.TextXAlignment = Enum.TextXAlignment.Left
HowHeader.Parent = HowCard

local HowSteps = {
    "Join a Catalog Creator game and build the skin you want (clothes, accessories and body).",
    "Come back here, type a name below and tap \"Save my avatar\" while you are wearing that skin.",
    "Your skin appears in My library. Preview it, apply it, rename it or share it with a code."
}

for idx, stepText in ipairs(HowSteps) do
    local yPos = 38 + ((idx - 1) * 34)
    local badge = Instance.new("Frame")
    badge.Size = UDim2.new(0, 24, 0, 24)
    badge.Position = UDim2.new(0, 16, 0, yPos)
    badge.BackgroundColor3 = Theme.Accent
    badge.Parent = HowCard
    AddCorner(badge, 12)

    local numLbl = Instance.new("TextLabel")
    numLbl.Size = UDim2.fromScale(1, 1)
    numLbl.BackgroundTransparency = 1
    numLbl.Text = tostring(idx)
    numLbl.Font = Enum.Font.GothamBold
    numLbl.TextSize = 12
    numLbl.TextColor3 = Theme.AccentDark
    numLbl.Parent = badge

    local txtLbl = Instance.new("TextLabel")
    txtLbl.Size = UDim2.new(1, -64, 0, 26)
    txtLbl.Position = UDim2.new(0, 50, 0, yPos - 1)
    txtLbl.BackgroundTransparency = 1
    txtLbl.Text = stepText
    txtLbl.Font = Enum.Font.GothamMedium
    txtLbl.TextSize = 11
    txtLbl.TextColor3 = Theme.TextPrimary
    txtLbl.TextWrapped = true
    txtLbl.TextXAlignment = Enum.TextXAlignment.Left
    txtLbl.Parent = HowCard
end

local HowFooter = Instance.new("TextLabel")
HowFooter.Size = UDim2.new(1, -32, 0, 18)
HowFooter.Position = UDim2.new(0, 16, 1, -24)
HowFooter.BackgroundTransparency = 1
HowFooter.Text = "Saved skins stay on this device (Fobiah_SavedLibrary_V2.json) and work in any game."
HowFooter.Font = Enum.Font.Gotham
HowFooter.TextSize = 10
HowFooter.TextColor3 = Theme.TextSecondary
HowFooter.TextXAlignment = Enum.TextXAlignment.Left
HowFooter.Parent = HowCard

local SaveAvatarCard = Instance.new("Frame")
SaveAvatarCard.Size = UDim2.new(0, 480, 0, 112)
SaveAvatarCard.BackgroundColor3 = Theme.BgCard
SaveAvatarCard.Parent = PageLibrary
AddCorner(SaveAvatarCard, 10)
AddStroke(SaveAvatarCard, Theme.Accent, 1, 0.5)

local SaveTitle = Instance.new("TextLabel")
SaveTitle.Size = UDim2.new(1, -24, 0, 20)
SaveTitle.Position = UDim2.new(0, 14, 0, 10)
SaveTitle.BackgroundTransparency = 1
SaveTitle.Text = "Save Current Skin or Import Share Code / Outfit ID"
SaveTitle.Font = Enum.Font.GothamBold
SaveTitle.TextSize = 12
SaveTitle.TextColor3 = Theme.TextPrimary
SaveTitle.TextXAlignment = Enum.TextXAlignment.Left
SaveTitle.Parent = SaveAvatarCard

local SaveNameBox = Instance.new("TextBox")
SaveNameBox.Size = UDim2.new(0, 305, 0, 34)
SaveNameBox.Position = UDim2.new(0, 14, 0, 34)
SaveNameBox.BackgroundColor3 = Theme.BgInput
SaveNameBox.PlaceholderText = "Type a name for your avatar (e.g. Main Tryhard)..."
SaveNameBox.PlaceholderColor3 = Theme.TextSecondary
SaveNameBox.Text = ""
SaveNameBox.Font = Enum.Font.GothamMedium
SaveNameBox.TextSize = 12
SaveNameBox.TextColor3 = Theme.TextPrimary
SaveNameBox.ClearTextOnFocus = false
SaveNameBox.Parent = SaveAvatarCard
AddCorner(SaveNameBox, 6)
AddStroke(SaveNameBox, Theme.Stroke, 1)

local SaveMyAvatarBtn = Instance.new("TextButton")
SaveMyAvatarBtn.Size = UDim2.new(0, 140, 0, 34)
SaveMyAvatarBtn.Position = UDim2.new(1, -154, 0, 34)
SaveMyAvatarBtn.BackgroundColor3 = Theme.Accent
SaveMyAvatarBtn.Text = "Save my avatar"
SaveMyAvatarBtn.Font = Enum.Font.GothamBold
SaveMyAvatarBtn.TextSize = 12
SaveMyAvatarBtn.TextColor3 = Theme.AccentDark
SaveMyAvatarBtn.Parent = SaveAvatarCard
AddCorner(SaveMyAvatarBtn, 6)

local ImportCodeBox = Instance.new("TextBox")
ImportCodeBox.Size = UDim2.new(0, 305, 0, 28)
ImportCodeBox.Position = UDim2.new(0, 14, 0, 74)
ImportCodeBox.BackgroundColor3 = Theme.BgInput
ImportCodeBox.PlaceholderText = "Paste FOBIAH:... share code or Roblox Outfit ID"
ImportCodeBox.PlaceholderColor3 = Theme.TextSecondary
ImportCodeBox.Text = ""
ImportCodeBox.Font = Enum.Font.Gotham
ImportCodeBox.TextSize = 11
ImportCodeBox.TextColor3 = Theme.TextPrimary
ImportCodeBox.ClearTextOnFocus = false
ImportCodeBox.Parent = SaveAvatarCard
AddCorner(ImportCodeBox, 6)
AddStroke(ImportCodeBox, Theme.Stroke, 1)

local ImportCodeBtn = Instance.new("TextButton")
ImportCodeBtn.Size = UDim2.new(0, 140, 0, 28)
ImportCodeBtn.Position = UDim2.new(1, -154, 0, 74)
ImportCodeBtn.BackgroundColor3 = Theme.BgCardElevated
ImportCodeBtn.Text = "Import & Equip"
ImportCodeBtn.Font = Enum.Font.GothamBold
ImportCodeBtn.TextSize = 11
ImportCodeBtn.TextColor3 = Theme.Accent
ImportCodeBtn.Parent = SaveAvatarCard
AddCorner(ImportCodeBtn, 6)
AddStroke(ImportCodeBtn, Theme.Accent, 1, 0.5)

SaveMyAvatarBtn.MouseButton1Click:Connect(function()
    local ok, msg = SaveCurrentAvatarToLibrary(SaveNameBox.Text)
    Notify(msg, not ok)
    if ok then SaveNameBox.Text = "" end
end)

ImportCodeBtn.MouseButton1Click:Connect(function()
    local ok, msg = ImportShareCodeToLibrary(ImportCodeBox.Text, SaveNameBox.Text)
    Notify(msg, not ok)
    if ok then ImportCodeBox.Text = "" end
end)

local SearchLibCard = Instance.new("Frame")
SearchLibCard.Size = UDim2.new(0, 480, 0, 40)
SearchLibCard.BackgroundColor3 = Theme.BgInput
SearchLibCard.Parent = PageLibrary
AddCorner(SearchLibCard, 8)
AddStroke(SearchLibCard, Theme.Stroke, 1)

local SearchLibIcon = Instance.new("ImageLabel")
SearchLibIcon.AnchorPoint = Vector2.new(0, 0.5)
SearchLibIcon.Position = UDim2.new(0, 12, 0.5, 0)
SearchLibIcon.Size = UDim2.fromOffset(15, 15)
SearchLibIcon.BackgroundTransparency = 1
SearchLibIcon.ImageColor3 = Theme.TextSecondary
SearchLibIcon.Parent = SearchLibCard
ApplyModernIcon(SearchLibIcon, "search")

local SearchLibBox = Instance.new("TextBox")
SearchLibBox.Size = UDim2.new(1, -44, 1, 0)
SearchLibBox.Position = UDim2.new(0, 36, 0, 0)
SearchLibBox.BackgroundTransparency = 1
SearchLibBox.PlaceholderText = "Search your saved skins"
SearchLibBox.PlaceholderColor3 = Theme.TextSecondary
SearchLibBox.Text = ""
SearchLibBox.Font = Enum.Font.Gotham
SearchLibBox.TextSize = 12
SearchLibBox.TextColor3 = Theme.TextPrimary
SearchLibBox.TextXAlignment = Enum.TextXAlignment.Left
SearchLibBox.ClearTextOnFocus = false
SearchLibBox.Parent = SearchLibCard

local LibCounterLabel = Instance.new("TextLabel")
LibCounterLabel.Size = UDim2.new(0, 480, 0, 18)
LibCounterLabel.BackgroundTransparency = 1
LibCounterLabel.Text = "0 shown • 0/100 saved"
LibCounterLabel.Font = Enum.Font.GothamMedium
LibCounterLabel.TextSize = 11
LibCounterLabel.TextColor3 = Theme.TextSecondary
LibCounterLabel.TextXAlignment = Enum.TextXAlignment.Left
LibCounterLabel.Parent = PageLibrary

local LibraryListContainer = Instance.new("Frame")
LibraryListContainer.Size = UDim2.new(0, 480, 0, 10)
LibraryListContainer.AutomaticSize = Enum.AutomaticSize.Y
LibraryListContainer.BackgroundTransparency = 1
LibraryListContainer.Parent = PageLibrary

local LibListLayout = Instance.new("UIListLayout")
LibListLayout.Padding = UDim.new(0, 8)
LibListLayout.Parent = LibraryListContainer

local SelectedLibraryIndex = nil

RefreshLibraryUI = function()
    for _, child in ipairs(LibraryListContainer:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end

    local query = SearchLibBox.Text:lower()
    local shownCount = 0

    for idx, entry in ipairs(SavedLibrary) do
        if query == "" or entry.Name:lower():find(query, 1, true) then
            shownCount += 1
            local isSelected = (SelectedLibraryIndex == idx)

            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, 0, 0, isSelected and 104 or 58)
            card.BackgroundColor3 = isSelected and Theme.BgCardElevated or Theme.BgCard
            card.Parent = LibraryListContainer
            AddCorner(card, 8)
            AddStroke(card, isSelected and Theme.Accent or Theme.Stroke, isSelected and 1.3 or 1)

            local titleLbl = Instance.new("TextLabel")
            titleLbl.Size = UDim2.new(1, -110, 0, 20)
            titleLbl.Position = UDim2.new(0, 14, 0, 9)
            titleLbl.BackgroundTransparency = 1
            titleLbl.Text = entry.Name
            titleLbl.Font = Enum.Font.GothamBold
            titleLbl.TextSize = 13
            titleLbl.TextColor3 = isSelected and Theme.AccentBright or Theme.TextPrimary
            titleLbl.TextXAlignment = Enum.TextXAlignment.Left
            titleLbl.Parent = card

            local metaLbl = Instance.new("TextLabel")
            metaLbl.Size = UDim2.new(1, -110, 0, 18)
            metaLbl.Position = UDim2.new(0, 14, 0, 30)
            metaLbl.BackgroundTransparency = 1
            metaLbl.Text = string.format("%s • %s • %s", entry.Source or "My character", entry.Rig or "R15", entry.Date or "")
            metaLbl.Font = Enum.Font.Gotham
            metaLbl.TextSize = 11
            metaLbl.TextColor3 = Theme.TextSecondary
            metaLbl.TextXAlignment = Enum.TextXAlignment.Left
            metaLbl.Parent = card

            local selectBtn = Instance.new("TextButton")
            selectBtn.Size = UDim2.new(0, 82, 0, 32)
            selectBtn.Position = UDim2.new(1, -94, 0, 13)
            selectBtn.BackgroundColor3 = isSelected and Theme.Accent or Theme.BgInput
            selectBtn.Text = isSelected and "Selected" or "Select"
            selectBtn.Font = Enum.Font.GothamBold
            selectBtn.TextSize = 11
            selectBtn.TextColor3 = isSelected and Theme.AccentDark or Theme.TextPrimary
            selectBtn.Parent = card
            AddCorner(selectBtn, 6)
            AddStroke(selectBtn, Theme.Stroke, 1)

            selectBtn.MouseButton1Click:Connect(function()
                SelectedLibraryIndex = isSelected and nil or idx
                RefreshLibraryUI()
            end)

            if isSelected then
                local actionRow = Instance.new("Frame")
                actionRow.Size = UDim2.new(1, -28, 0, 32)
                actionRow.Position = UDim2.new(0, 14, 0, 60)
                actionRow.BackgroundTransparency = 1
                actionRow.Parent = card

                local applyBtn = Instance.new("TextButton")
                applyBtn.Size = UDim2.new(0, 96, 1, 0)
                applyBtn.Position = UDim2.new(0, 0, 0, 0)
                applyBtn.BackgroundColor3 = Theme.Accent
                applyBtn.Text = "Equip"
                applyBtn.Font = Enum.Font.GothamBold
                applyBtn.TextSize = 11
                applyBtn.TextColor3 = Theme.AccentDark
                applyBtn.Parent = actionRow
                AddCorner(applyBtn, 6)

                applyBtn.MouseButton1Click:Connect(function()
                    local ok, msg = EquipSavedLibraryEntry(idx)
                    Notify(msg, not ok)
                end)

                local prevBtn = Instance.new("TextButton")
                prevBtn.Size = UDim2.new(0, 86, 1, 0)
                prevBtn.Position = UDim2.new(0, 102, 0, 0)
                prevBtn.BackgroundColor3 = Theme.BgInput
                prevBtn.Text = "3D Preview"
                prevBtn.Font = Enum.Font.GothamMedium
                prevBtn.TextSize = 11
                prevBtn.TextColor3 = Theme.TextPrimary
                prevBtn.Parent = actionRow
                AddCorner(prevBtn, 6)
                AddStroke(prevBtn, Theme.Stroke, 1)

                prevBtn.MouseButton1Click:Connect(function()
                    local desc = DeserializeToDescription(entry.Data)
                    local rig = (entry.Rig == "R6") and Enum.HumanoidRigType.R6 or Enum.HumanoidRigType.R15
                    Render3DAvatarPreview(desc, rig)
                    TargetInfoLbl.Text = "3D Preview: " .. entry.Name
                    Notify("3D Preview updated (check Clone Avatar)!", false)
                end)

                local shareBtn = Instance.new("TextButton")
                shareBtn.Size = UDim2.new(0, 86, 1, 0)
                shareBtn.Position = UDim2.new(0, 194, 0, 0)
                shareBtn.BackgroundColor3 = Theme.BgInput
                shareBtn.Text = "Share Code"
                shareBtn.Font = Enum.Font.GothamMedium
                shareBtn.TextSize = 11
                shareBtn.TextColor3 = Theme.Accent
                shareBtn.Parent = actionRow
                AddCorner(shareBtn, 6)
                AddStroke(shareBtn, Theme.Stroke, 1)

                shareBtn.MouseButton1Click:Connect(function()
                    local payload = "FOBIAH:" .. HttpService:JSONEncode(entry)
                    if typeof(setclipboard) == "function" then
                        setclipboard(payload)
                        Notify("Share code copied to clipboard!", false)
                    else
                        ImportCodeBox.Text = payload
                        Notify("Share code placed in input box!", false)
                    end
                end)

                local renameBtn = Instance.new("TextButton")
                renameBtn.Size = UDim2.new(0, 76, 1, 0)
                renameBtn.Position = UDim2.new(0, 286, 0, 0)
                renameBtn.BackgroundColor3 = Theme.BgInput
                renameBtn.Text = "Rename"
                renameBtn.Font = Enum.Font.GothamMedium
                renameBtn.TextSize = 11
                renameBtn.TextColor3 = Theme.TextPrimary
                renameBtn.Parent = actionRow
                AddCorner(renameBtn, 6)
                AddStroke(renameBtn, Theme.Stroke, 1)

                renameBtn.MouseButton1Click:Connect(function()
                    local newName = SaveNameBox.Text:match("^%s*(.-)%s*$")
                    if newName == "" then
                        Notify("Type the new name in the 'Type a name' box above!", true)
                        return
                    end
                    entry.Name = newName
                    SaveLibraryToDisk()
                    SaveNameBox.Text = ""
                    RefreshLibraryUI()
                    Notify("Renamed to: " .. newName, false)
                end)

                local delBtn = Instance.new("TextButton")
                delBtn.Size = UDim2.new(0, 74, 1, 0)
                delBtn.Position = UDim2.new(1, -74, 0, 0)
                delBtn.BackgroundColor3 = Theme.Danger
                delBtn.Text = "Delete"
                delBtn.Font = Enum.Font.GothamBold
                delBtn.TextSize = 11
                delBtn.TextColor3 = Theme.TextPrimary
                delBtn.Parent = actionRow
                AddCorner(delBtn, 6)

                delBtn.MouseButton1Click:Connect(function()
                    table.remove(SavedLibrary, idx)
                    SaveLibraryToDisk()
                    SelectedLibraryIndex = nil
                    RefreshLibraryUI()
                    Notify("Avatar deleted from library.", false)
                end)
            end
        end
    end

    LibCounterLabel.Text = string.format("%d shown • %d/100 saved", shownCount, #SavedLibrary)
end

SearchLibBox:GetPropertyChangedSignal("Text"):Connect(RefreshLibraryUI)
RefreshLibraryUI()

local PageEquipped = CreateTab("Equipped (All)", "layers")

local EqTopInfo = Instance.new("TextLabel")
EqTopInfo.Size = UDim2.new(0, 480, 0, 22)
EqTopInfo.BackgroundTransparency = 1
EqTopInfo.Text = "All Active Skin Layers (Model, Face, Clothing, Skin Tone & Accessories):"
EqTopInfo.Font = Enum.Font.GothamMedium
EqTopInfo.TextSize = 12
EqTopInfo.TextColor3 = Theme.TextSecondary
EqTopInfo.TextXAlignment = Enum.TextXAlignment.Left
EqTopInfo.Parent = PageEquipped

local FullEquippedContainer = Instance.new("Frame")
FullEquippedContainer.Size = UDim2.new(0, 480, 0, 10)
FullEquippedContainer.AutomaticSize = Enum.AutomaticSize.Y
FullEquippedContainer.BackgroundTransparency = 1
FullEquippedContainer.Parent = PageEquipped

local FullEqLayout = Instance.new("UIListLayout")
FullEqLayout.Padding = UDim.new(0, 8)
FullEqLayout.Parent = FullEquippedContainer

local function AddEquippedItemRow(categoryTag, itemName, iconUrl, colorPreview, onRemoveCallback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 52)
    row.BackgroundColor3 = Theme.BgCard
    row.Parent = FullEquippedContainer
    AddCorner(row, 8)
    AddStroke(row, Theme.Stroke, 1)

    local thumbFrame = Instance.new("Frame")
    thumbFrame.Size = UDim2.new(0, 38, 0, 38)
    thumbFrame.Position = UDim2.new(0, 8, 0.5, -19)
    thumbFrame.BackgroundColor3 = colorPreview or Theme.BgInput
    thumbFrame.Parent = row
    AddCorner(thumbFrame, 6)
    AddStroke(thumbFrame, Theme.Stroke, 1)

    if iconUrl then
        local img = Instance.new("ImageLabel")
        img.Size = UDim2.new(1, -4, 1, -4)
        img.Position = UDim2.new(0, 2, 0, 2)
        img.BackgroundTransparency = 1
        img.Image = iconUrl
        img.ScaleType = Enum.ScaleType.Fit
        img.Parent = thumbFrame
    end

    local catLbl = Instance.new("TextLabel")
    catLbl.Size = UDim2.new(1, -145, 0, 16)
    catLbl.Position = UDim2.new(0, 56, 0, 7)
    catLbl.BackgroundTransparency = 1
    catLbl.Text = categoryTag:upper()
    catLbl.Font = Enum.Font.GothamBold
    catLbl.TextSize = 10
    catLbl.TextColor3 = Theme.Accent
    catLbl.TextXAlignment = Enum.TextXAlignment.Left
    catLbl.Parent = row

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(1, -145, 0, 20)
    nameLbl.Position = UDim2.new(0, 56, 0, 23)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = itemName
    nameLbl.Font = Enum.Font.GothamMedium
    nameLbl.TextSize = 12
    nameLbl.TextColor3 = Theme.TextPrimary
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
    nameLbl.Parent = row

    if onRemoveCallback then
        local remBtn = Instance.new("TextButton")
        remBtn.Size = UDim2.new(0, 76, 0, 28)
        remBtn.Position = UDim2.new(1, -86, 0.5, -14)
        remBtn.BackgroundColor3 = Theme.Danger
        remBtn.Text = "Remove"
        remBtn.Font = Enum.Font.GothamBold
        remBtn.TextSize = 11
        remBtn.TextColor3 = Theme.TextPrimary
        remBtn.Parent = row
        AddCorner(remBtn, 6)

        remBtn.MouseButton1Click:Connect(onRemoveCallback)
    end
end

RefreshAllEquippedUI = function()
    for _, child in ipairs(FullEquippedContainer:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end

    local char = GetTargetCharacter()
    if not char then return end

    local hum = char:FindFirstChildOfClass("Humanoid")
    local rigText = hum and (hum.RigType == Enum.HumanoidRigType.R6 and "R6" or "R15") or "Custom"
    local libEntry = SavedState.ActiveLibraryIndex and SavedLibrary[SavedState.ActiveLibraryIndex]
    local modelTitle = libEntry and ("My Library: " .. libEntry.Name) or ("Active Avatar (" .. rigText .. ")")
    local modelIcon = SavedState.ClonedUserId and ("rbxthumb://type=AvatarBust&id=" .. SavedState.ClonedUserId .. "&w=150&h=150")
        or ("rbxthumb://type=AvatarBust&id=" .. LocalPlayer.UserId .. "&w=150&h=150")

    AddEquippedItemRow("Avatar / Rig (" .. rigText .. ")", modelTitle, modelIcon, nil, (libEntry or VisualRig) and function()
        SavedState.ActiveLibraryIndex = nil
        SavedState.ClonedUserId = nil
        SavedState.ActiveRigType = nil
        DestroyVisualRig()
        RefreshAllEquippedUI()
        Notify("Avatar reset to default!", false)
    end or nil)

    local head = char:FindFirstChild("Head")
    local face = head and head:FindFirstChildOfClass("Decal")
    if face then
        local faceId = face:GetAttribute("CustomAssetId") or SavedState.FaceId or tostring(face.Texture):match("%d+")
        AddEquippedItemRow("Face", faceId and ("Face ID #" .. faceId) or "Default Face", GetAssetThumbnail(faceId), nil, function()
            face.Texture = "rbxasset://textures/face.png"
            face:SetAttribute("CustomAssetId", nil)
            SavedState.FaceId = nil
            RefreshAllEquippedUI()
            Notify("Face restored!", false)
        end)
    end

    local shirt = char:FindFirstChildOfClass("Shirt")
    if shirt and shirt.ShirtTemplate ~= "" then
        local sId = shirt:GetAttribute("CustomAssetId") or SavedState.ShirtId or tostring(shirt.ShirtTemplate):match("%d+")
        AddEquippedItemRow("Shirt", sId and ("Shirt ID #" .. sId) or "Equipped Shirt", GetAssetThumbnail(sId), nil, function()
            shirt:Destroy()
            SavedState.ShirtId = nil
            RefreshAllEquippedUI()
            Notify("Shirt removed!", false)
        end)
    end

    local pants = char:FindFirstChildOfClass("Pants")
    if pants and pants.PantsTemplate ~= "" then
        local pId = pants:GetAttribute("CustomAssetId") or SavedState.PantsId or tostring(pants.PantsTemplate):match("%d+")
        AddEquippedItemRow("Pants", pId and ("Pants ID #" .. pId) or "Equipped Pants", GetAssetThumbnail(pId), nil, function()
            pants:Destroy()
            SavedState.PantsId = nil
            RefreshAllEquippedUI()
            Notify("Pants removed!", false)
        end)
    end

    local tshirt = char:FindFirstChildOfClass("ShirtGraphic")
    if tshirt and tshirt.Graphic ~= "" then
        local tId = tshirt:GetAttribute("CustomAssetId") or SavedState.TShirtId or tostring(tshirt.Graphic):match("%d+")
        AddEquippedItemRow("Classic T-Shirt", tId and ("T-Shirt ID #" .. tId) or "Equipped T-Shirt", GetAssetThumbnail(tId), nil, function()
            tshirt:Destroy()
            SavedState.TShirtId = nil
            RefreshAllEquippedUI()
            Notify("T-Shirt removed!", false)
        end)
    end

    if head and head:IsA("BasePart") then
        AddEquippedItemRow("Skin Tone", string.format("RGB(%d, %d, %d)", math.floor(head.Color.R * 255), math.floor(head.Color.G * 255), math.floor(head.Color.B * 255)), nil, head.Color, nil)
    end

    for _, acc in ipairs(char:GetChildren()) do
        if acc:IsA("Accessory") then
            local customId = acc:GetAttribute("CustomSkinId")
            local accType = acc.AccessoryType and acc.AccessoryType.Name or "Accessory"
            AddEquippedItemRow("3D Item • " .. accType, acc.Name, GetAssetThumbnail(customId), nil, function()
                if customId then
                    local idx = table.find(SavedState.AddedAccessories, customId)
                    if idx then table.remove(SavedState.AddedAccessories, idx) end
                else
                    if not table.find(SavedState.RemovedAccessoryNames, acc.Name) then
                        table.insert(SavedState.RemovedAccessoryNames, acc.Name)
                    end
                end
                acc:Destroy()
                Notify("Removed: " .. acc.Name, false)
                RefreshAllEquippedUI()
            end)
        end
    end
end

local PageAccessories = CreateTab("Accessories", "crown")

CreateInputCard(PageAccessories, "Equip Hat / Accessory / 3D Clothing by ID", "e.g. 1029025 (Fedora) or 1365767 (Valkyrie)", "Equip", function(text, box)
    local ok, msg = EquipAccessoryById(text, true)
    Notify(msg, not ok)
    if ok then box.Text = "" end
end)

local PresetsCard = Instance.new("Frame")
PresetsCard.Size = UDim2.new(0, 480, 0, 82)
PresetsCard.BackgroundColor3 = Theme.BgCard
PresetsCard.Parent = PageAccessories
AddCorner(PresetsCard, 8)
AddStroke(PresetsCard, Theme.Stroke, 1)

local PresetsTitle = Instance.new("TextLabel")
PresetsTitle.Size = UDim2.new(1, -24, 0, 22)
PresetsTitle.Position = UDim2.new(0, 12, 0, 6)
PresetsTitle.BackgroundTransparency = 1
PresetsTitle.Text = "Quick Classics (1-Click Equip)"
PresetsTitle.Font = Enum.Font.GothamMedium
PresetsTitle.TextSize = 12
PresetsTitle.TextColor3 = Theme.TextPrimary
PresetsTitle.TextXAlignment = Enum.TextXAlignment.Left
PresetsTitle.Parent = PresetsCard

local PresetItems = {
    { Name = "Valkyrie Helm", Id = 1365767 },
    { Name = "Dominus Empyreus", Id = 21070012 },
    { Name = "Sparkle Fedora", Id = 1285307 },
    { Name = "Clockwork Shades", Id = 11748356 }
}

for i, item in ipairs(PresetItems) do
    local pBtn = Instance.new("TextButton")
    pBtn.Size = UDim2.new(0, 108, 0, 34)
    pBtn.Position = UDim2.new(0, 12 + ((i - 1) * 116), 0, 34)
    pBtn.BackgroundColor3 = Theme.BgInput
    pBtn.Text = item.Name
    pBtn.Font = Enum.Font.GothamMedium
    pBtn.TextSize = 10
    pBtn.TextColor3 = Theme.TextPrimary
    pBtn.TextWrapped = true
    pBtn.Parent = PresetsCard
    AddCorner(pBtn, 6)
    AddStroke(pBtn, Theme.Stroke, 1)

    pBtn.MouseButton1Click:Connect(function()
        local ok, msg = EquipAccessoryById(item.Id, true)
        Notify(msg, not ok)
    end)
end

local PageClothing = CreateTab("Clothing & Face", "shirt")

CreateInputCard(PageClothing, "Shirt ID", "Paste Shirt catalog ID...", "Apply", function(text)
    local ok, msg = SetClothing("Shirt", text, true)
    Notify(msg, not ok)
end)

CreateInputCard(PageClothing, "Pants ID", "Paste Pants catalog ID...", "Apply", function(text)
    local ok, msg = SetClothing("Pants", text, true)
    Notify(msg, not ok)
end)

CreateInputCard(PageClothing, "Classic T-Shirt ID", "Paste T-Shirt catalog ID...", "Apply", function(text)
    local ok, msg = SetClothing("TShirt", text, true)
    Notify(msg, not ok)
end)

CreateInputCard(PageClothing, "Face ID", "e.g. 7074764 (Super Super Happy Face)", "Apply", function(text)
    local ok, msg = SetFace(text, true)
    Notify(msg, not ok)
end)

local PageBody = CreateTab("Body & Anim", "user")

local RigCard = Instance.new("Frame")
RigCard.Size = UDim2.new(0, 480, 0, 56)
RigCard.BackgroundColor3 = Theme.BgCard
RigCard.Parent = PageBody
AddCorner(RigCard, 8)
AddStroke(RigCard, Theme.Stroke, 1)

local RigLbl = Instance.new("TextLabel")
RigLbl.Size = UDim2.new(0, 230, 1, 0)
RigLbl.Position = UDim2.new(0, 12, 0, 0)
RigLbl.BackgroundTransparency = 1
RigLbl.Text = "Character Rig Type (Local)"
RigLbl.Font = Enum.Font.GothamMedium
RigLbl.TextSize = 12
RigLbl.TextColor3 = Theme.TextPrimary
RigLbl.TextXAlignment = Enum.TextXAlignment.Left
RigLbl.Parent = RigCard

local BtnR6 = Instance.new("TextButton")
BtnR6.Size = UDim2.new(0, 96, 0, 32)
BtnR6.Position = UDim2.new(1, -208, 0.5, -16)
BtnR6.BackgroundColor3 = Theme.BgInput
BtnR6.Text = "Switch R6"
BtnR6.Font = Enum.Font.GothamBold
BtnR6.TextSize = 12
BtnR6.TextColor3 = Theme.TextPrimary
BtnR6.Parent = RigCard
AddCorner(BtnR6, 6)
AddStroke(BtnR6, Theme.Stroke, 1)

local BtnR15 = Instance.new("TextButton")
BtnR15.Size = UDim2.new(0, 96, 0, 32)
BtnR15.Position = UDim2.new(1, -106, 0.5, -16)
BtnR15.BackgroundColor3 = Theme.BgInput
BtnR15.Text = "Switch R15"
BtnR15.Font = Enum.Font.GothamBold
BtnR15.TextSize = 12
BtnR15.TextColor3 = Theme.TextPrimary
BtnR15.Parent = RigCard
AddCorner(BtnR15, 6)
AddStroke(BtnR15, Theme.Stroke, 1)

BtnR6.MouseButton1Click:Connect(function()
    local ok, msg = SwitchRigManual(Enum.HumanoidRigType.R6)
    Notify(msg, not ok)
end)

BtnR15.MouseButton1Click:Connect(function()
    local ok, msg = SwitchRigManual(Enum.HumanoidRigType.R15)
    Notify(msg, not ok)
end)

local AnimCard = Instance.new("Frame")
AnimCard.Size = UDim2.new(0, 480, 0, 82)
AnimCard.BackgroundColor3 = Theme.BgCard
AnimCard.Parent = PageBody
AddCorner(AnimCard, 8)
AddStroke(AnimCard, Theme.Stroke, 1)

local AnimTitle = Instance.new("TextLabel")
AnimTitle.Size = UDim2.new(1, -24, 0, 22)
AnimTitle.Position = UDim2.new(0, 12, 0, 6)
AnimTitle.BackgroundTransparency = 1
AnimTitle.Text = "R15 Animation Packs (1-Click)"
AnimTitle.Font = Enum.Font.GothamMedium
AnimTitle.TextSize = 12
AnimTitle.TextColor3 = Theme.TextPrimary
AnimTitle.TextXAlignment = Enum.TextXAlignment.Left
AnimTitle.Parent = AnimCard

for i, preset in ipairs(AnimPackPresets) do
    local aBtn = Instance.new("TextButton")
    aBtn.Size = UDim2.new(0, 108, 0, 34)
    aBtn.Position = UDim2.new(0, 12 + ((i - 1) * 116), 0, 34)
    aBtn.BackgroundColor3 = Theme.BgInput
    aBtn.Text = preset.Name
    aBtn.Font = Enum.Font.GothamMedium
    aBtn.TextSize = 11
    aBtn.TextColor3 = Theme.TextPrimary
    aBtn.Parent = AnimCard
    AddCorner(aBtn, 6)
    AddStroke(aBtn, Theme.Stroke, 1)

    aBtn.MouseButton1Click:Connect(function()
        Notify("Loading " .. preset.Name .. " pack...", false)
        task.spawn(function()
            local ok, msg = ApplyAnimPackPreset(preset)
            Notify(msg, not ok)
        end)
    end)
end

local ColorCard = Instance.new("Frame")
ColorCard.Size = UDim2.new(0, 480, 0, 82)
ColorCard.BackgroundColor3 = Theme.BgCard
ColorCard.Parent = PageBody
AddCorner(ColorCard, 8)
AddStroke(ColorCard, Theme.Stroke, 1)

local ColorTitle = Instance.new("TextLabel")
ColorTitle.Size = UDim2.new(1, -24, 0, 22)
ColorTitle.Position = UDim2.new(0, 12, 0, 6)
ColorTitle.BackgroundTransparency = 1
ColorTitle.Text = "Quick Skin Tones"
ColorTitle.Font = Enum.Font.GothamMedium
ColorTitle.TextSize = 12
ColorTitle.TextColor3 = Theme.TextPrimary
ColorTitle.TextXAlignment = Enum.TextXAlignment.Left
ColorTitle.Parent = ColorCard

local SkinTones = {
    Color3.fromRGB(255, 204, 153),
    Color3.fromRGB(234, 184, 146),
    Color3.fromRGB(198, 134, 66),
    Color3.fromRGB(141, 85, 36),
    Color3.fromRGB(89, 47, 42),
    Color3.fromRGB(245, 205, 48),
    Color3.fromRGB(163, 162, 165),
    Color3.fromRGB(255, 255, 255)
}

for i, col in ipairs(SkinTones) do
    local cBtn = Instance.new("TextButton")
    cBtn.Size = UDim2.new(0, 48, 0, 34)
    cBtn.Position = UDim2.new(0, 12 + ((i - 1) * 58), 0, 34)
    cBtn.BackgroundColor3 = col
    cBtn.Text = ""
    cBtn.Parent = ColorCard
    AddCorner(cBtn, 6)
    AddStroke(cBtn, Theme.Stroke, 1)

    cBtn.MouseButton1Click:Connect(function()
        SetUniformSkinColor(col, true)
        Notify("Skin tone updated!", false)
    end)
end

local HeadlessCard = Instance.new("Frame")
HeadlessCard.Size = UDim2.new(0, 480, 0, 52)
HeadlessCard.BackgroundColor3 = Theme.BgCard
HeadlessCard.Parent = PageBody
AddCorner(HeadlessCard, 8)
AddStroke(HeadlessCard, Theme.Stroke, 1)

local HeadlessLbl = Instance.new("TextLabel")
HeadlessLbl.Size = UDim2.new(0, 300, 1, 0)
HeadlessLbl.Position = UDim2.new(0, 12, 0, 0)
HeadlessLbl.BackgroundTransparency = 1
HeadlessLbl.Text = "Headless Mode (Client-Side Invisible Head)"
HeadlessLbl.Font = Enum.Font.GothamMedium
HeadlessLbl.TextSize = 12
HeadlessLbl.TextColor3 = Theme.TextPrimary
HeadlessLbl.TextXAlignment = Enum.TextXAlignment.Left
HeadlessLbl.Parent = HeadlessCard

local HeadlessBtn = Instance.new("TextButton")
HeadlessBtn.Size = UDim2.new(0, 100, 0, 30)
HeadlessBtn.Position = UDim2.new(1, -112, 0.5, -15)
HeadlessBtn.BackgroundColor3 = Theme.BgInput
HeadlessBtn.Text = "DISABLED"
HeadlessBtn.Font = Enum.Font.GothamBold
HeadlessBtn.TextSize = 11
HeadlessBtn.TextColor3 = Theme.TextSecondary
HeadlessBtn.Parent = HeadlessCard
AddCorner(HeadlessBtn, 6)

HeadlessBtn.MouseButton1Click:Connect(function()
    local newState = not SavedState.Headless
    SetHeadless(newState, true)
    HeadlessBtn.Text = newState and "ENABLED" or "DISABLED"
    HeadlessBtn.BackgroundColor3 = newState and Theme.Accent or Theme.BgInput
    HeadlessBtn.TextColor3 = newState and Theme.AccentDark or Theme.TextSecondary
    Notify(newState and "Headless enabled!" or "Headless disabled!", false)
end)

CreateInputCard(PageBody, "R15 Body Scales (Height, Width, Head)", "e.g. 1.2, 1.0, 0.8", "Apply", function(text)
    local h, w, hd = text:match("([%d%.]+)%s*,%s*([%d%.]+)%s*,%s*([%d%.]+)")
    if h and w and hd then
        ApplyR15Scales({
            Height = tonumber(h),
            Width = tonumber(w),
            Depth = tonumber(w),
            Head = tonumber(hd)
        }, true)
        Notify("R15 scales applied!", false)
    else
        Notify("Invalid format! Use: Height, Width, Head", true)
    end
end)

local PageFX = CreateTab("Shading & FX", "sparkles")

local ChamsCard = Instance.new("Frame")
ChamsCard.Size = UDim2.new(0, 480, 0, 96)
ChamsCard.BackgroundColor3 = Theme.BgCard
ChamsCard.Parent = PageFX
AddCorner(ChamsCard, 8)
AddStroke(ChamsCard, Theme.Stroke, 1)

local ChamsTitle = Instance.new("TextLabel")
ChamsTitle.Size = UDim2.new(1, -24, 0, 22)
ChamsTitle.Position = UDim2.new(0, 12, 0, 8)
ChamsTitle.BackgroundTransparency = 1
ChamsTitle.Text = "Character Chams / Translucent Shader"
ChamsTitle.Font = Enum.Font.GothamBold
ChamsTitle.TextSize = 12
ChamsTitle.TextColor3 = Theme.TextPrimary
ChamsTitle.TextXAlignment = Enum.TextXAlignment.Left
ChamsTitle.Parent = ChamsCard

local ChamsPresets = {
    { Name = "Ice Blue", Color = Color3.fromRGB(115, 210, 255), Outline = Color3.fromRGB(205, 240, 255), Enabled = true },
    { Name = "Frost Cyan", Color = Color3.fromRGB(56, 189, 248), Outline = Color3.fromRGB(186, 230, 253), Enabled = true },
    { Name = "Lilac Ghost", Color = Color3.fromRGB(168, 130, 255), Outline = Color3.fromRGB(220, 210, 255), Enabled = true },
    { Name = "Disable", Color = Color3.new(1, 1, 1), Outline = Color3.new(1, 1, 1), Enabled = false }
}

for i, preset in ipairs(ChamsPresets) do
    local cBtn = Instance.new("TextButton")
    cBtn.Size = UDim2.new(0, 108, 0, 38)
    cBtn.Position = UDim2.new(0, 12 + ((i - 1) * 116), 0, 42)
    cBtn.BackgroundColor3 = preset.Enabled and preset.Color or Theme.BgInput
    cBtn.Text = preset.Name
    cBtn.Font = Enum.Font.GothamBold
    cBtn.TextSize = 11
    cBtn.TextColor3 = preset.Enabled and Theme.AccentDark or Theme.TextSecondary
    cBtn.Parent = ChamsCard
    AddCorner(cBtn, 6)

    cBtn.MouseButton1Click:Connect(function()
        SavedState.Chams.Enabled = preset.Enabled
        SavedState.Chams.Color = preset.Color
        SavedState.Chams.OutlineColor = preset.Outline
        ApplyChamsVisualEffect(GetTargetCharacter())
        Notify(preset.Enabled and ("Shader " .. preset.Name .. " enabled!") or "Shader disabled!", false)
    end)
end

local BindCard = Instance.new("Frame")
BindCard.Size = UDim2.new(0, 480, 0, 56)
BindCard.BackgroundColor3 = Theme.BgCard
BindCard.Parent = PageFX
AddCorner(BindCard, 8)
AddStroke(BindCard, Theme.Stroke, 1)

local BindIcon = Instance.new("ImageLabel")
BindIcon.AnchorPoint = Vector2.new(0, 0.5)
BindIcon.Position = UDim2.new(0, 14, 0.5, 0)
BindIcon.Size = UDim2.fromOffset(16, 16)
BindIcon.BackgroundTransparency = 1
BindIcon.ImageColor3 = Theme.Accent
BindIcon.Parent = BindCard
ApplyModernIcon(BindIcon, "keyboard")

local BindLbl = Instance.new("TextLabel")
BindLbl.Size = UDim2.new(0, 290, 0, 20)
BindLbl.Position = UDim2.new(0, 38, 0, 9)
BindLbl.BackgroundTransparency = 1
BindLbl.Text = "Menu Toggle Keybind"
BindLbl.Font = Enum.Font.GothamBold
BindLbl.TextSize = 12
BindLbl.TextColor3 = Theme.TextPrimary
BindLbl.TextXAlignment = Enum.TextXAlignment.Left
BindLbl.Parent = BindCard

local BindSub = Instance.new("TextLabel")
BindSub.Size = UDim2.new(0, 290, 0, 16)
BindSub.Position = UDim2.new(0, 38, 0, 29)
BindSub.BackgroundTransparency = 1
BindSub.Text = "Default: RightShift (Click button to change)"
BindSub.Font = Enum.Font.Gotham
BindSub.TextSize = 10
BindSub.TextColor3 = Theme.TextSecondary
BindSub.TextXAlignment = Enum.TextXAlignment.Left
BindSub.Parent = BindCard

local BindBtn = Instance.new("TextButton")
BindBtn.Size = UDim2.new(0, 114, 0, 30)
BindBtn.Position = UDim2.new(1, -128, 0.5, -15)
BindBtn.BackgroundColor3 = Theme.BgInput
BindBtn.Text = SavedState.ToggleKey.Name
BindBtn.Font = Enum.Font.GothamBold
BindBtn.TextSize = 11
BindBtn.TextColor3 = Theme.Accent
BindBtn.Parent = BindCard
AddCorner(BindBtn, 6)
AddStroke(BindBtn, Theme.Accent, 1, 0.5)

BindBtn.MouseButton1Click:Connect(function()
    listeningBind = true
    BindBtn.Text = "Press a key..."
    BindBtn.TextColor3 = Theme.AccentBright
end)

UserInputService.InputBegan:Connect(function(input)
    if listeningBind and input.UserInputType == Enum.UserInputType.Keyboard then
        listeningBind = false
        if input.KeyCode ~= Enum.KeyCode.Escape then
            SavedState.ToggleKey = input.KeyCode
        end
        BindBtn.Text = SavedState.ToggleKey.Name
        BindBtn.TextColor3 = Theme.Accent
        ToastLabel.Text = "Ready • Press " .. SavedState.ToggleKey.Name .. " to toggle"
        Notify("Menu keybind set to: " .. SavedState.ToggleKey.Name, false)
    end
end)

local function CreateToggleRow(parent, labelText, initialState, onToggle)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(0, 480, 0, 50)
    row.BackgroundColor3 = Theme.BgCard
    row.Parent = parent
    AddCorner(row, 8)
    AddStroke(row, Theme.Stroke, 1)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 330, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 12
    lbl.TextColor3 = Theme.TextPrimary
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 96, 0, 28)
    btn.Position = UDim2.new(1, -110, 0.5, -14)
    btn.BackgroundColor3 = initialState and Theme.Accent or Theme.BgInput
    btn.Text = initialState and "ENABLED" or "DISABLED"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.TextColor3 = initialState and Theme.AccentDark or Theme.TextSecondary
    btn.Parent = row
    AddCorner(btn, 6)

    local state = initialState
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = state and "ENABLED" or "DISABLED"
        AnimTween(btn, {
            BackgroundColor3 = state and Theme.Accent or Theme.BgInput,
            TextColor3 = state and Theme.AccentDark or Theme.TextSecondary
        }, 0.18)
        onToggle(state)
    end)
    return row
end

CreateToggleRow(PageFX, "Ice Blue Outer Glow & Neon Border", SavedState.UIEffects.AmbientGlow, function(val)
    SavedState.UIEffects.AmbientGlow = val
    OuterGlow.Visible = val
    TopAccentLine.Visible = val
    MainStroke.Color = val and Theme.StrokeGlow or Theme.Stroke
    Notify(val and "Menu glow enabled!" or "Menu glow disabled!", false)
end)

CreateToggleRow(PageFX, "Smooth UI Animations (Tweens)", SavedState.UIEffects.Animations, function(val)
    SavedState.UIEffects.Animations = val
    Notify(val and "Animations enabled!" or "Animations disabled!", false)
end)

CreateToggleRow(PageFX, "Translucent Glass UI Mode", SavedState.UIEffects.GlassMode, function(val)
    SavedState.UIEffects.GlassMode = val
    AnimTween(MainFrame, { BackgroundTransparency = val and 0.16 or 0 }, 0.2)
    AnimTween(Sidebar, { BackgroundTransparency = val and 0.2 or 0 }, 0.2)
    Notify(val and "Glass mode enabled!" or "Solid mode enabled!", false)
end)

CreateToggleRow(PageFX, "Keep Skin & Library on Respawn", SavedState.KeepOnRespawn, function(val)
    SavedState.KeepOnRespawn = val
end)

local ResetBtn = Instance.new("TextButton")
ResetBtn.Size = UDim2.new(0, 480, 0, 40)
ResetBtn.BackgroundColor3 = Theme.Danger
ResetBtn.Text = "Reset Everything to Original Avatar"
ResetBtn.Font = Enum.Font.GothamBold
ResetBtn.TextSize = 13
ResetBtn.TextColor3 = Theme.TextPrimary
ResetBtn.Parent = PageFX
AddCorner(ResetBtn, 8)

ResetBtn.MouseButton1Click:Connect(function()
    SavedState.ClonedUserId = nil
    SavedState.ActiveLibraryIndex = nil
    SavedState.CustomAnimIds = nil
    SavedState.AddedAccessories = {}
    SavedState.RemovedAccessoryNames = {}
    SavedState.ShirtId = nil
    SavedState.PantsId = nil
    SavedState.TShirtId = nil
    SavedState.FaceId = nil
    SavedState.LimbColors = nil
    SavedState.Headless = false
    SavedState.ActiveRigType = nil
    SavedState.Chams.Enabled = false

    DestroyVisualRig()
    RefreshAllEquippedUI()
    RefreshLibraryUI()
    Notify("Original avatar restored!", false)
end)

local PageAbout = CreateTab("About", "info")

local AboutHeroCard = Instance.new("Frame")
AboutHeroCard.Size = UDim2.new(0, 480, 0, 148)
AboutHeroCard.BackgroundColor3 = Theme.BgCard
AboutHeroCard.Parent = PageAbout
AddCorner(AboutHeroCard, 10)
AddStroke(AboutHeroCard, Theme.Accent, 1.3, 0.35)

local AboutBadge = Instance.new("Frame")
AboutBadge.Size = UDim2.new(0, 56, 0, 56)
AboutBadge.Position = UDim2.new(0, 18, 0, 18)
AboutBadge.BackgroundColor3 = Theme.Accent
AboutBadge.Parent = AboutHeroCard
AddCorner(AboutBadge, 12)

local AboutBadgeLetter = Instance.new("TextLabel")
AboutBadgeLetter.Size = UDim2.fromScale(1, 1)
AboutBadgeLetter.BackgroundTransparency = 1
AboutBadgeLetter.Text = "F"
AboutBadgeLetter.Font = Enum.Font.GothamBold
AboutBadgeLetter.TextSize = 28
AboutBadgeLetter.TextColor3 = Theme.AccentDark
AboutBadgeLetter.Parent = AboutBadge

local AboutTitle = Instance.new("TextLabel")
AboutTitle.Size = UDim2.new(1, -100, 0, 24)
AboutTitle.Position = UDim2.new(0, 88, 0, 18)
AboutTitle.BackgroundTransparency = 1
AboutTitle.Text = "FOBIAH — Client Skin Changer"
AboutTitle.Font = Enum.Font.GothamBold
AboutTitle.TextSize = 16
AboutTitle.TextColor3 = Theme.TextPrimary
AboutTitle.TextXAlignment = Enum.TextXAlignment.Left
AboutTitle.Parent = AboutHeroCard

local AboutSub = Instance.new("TextLabel")
AboutSub.Size = UDim2.new(1, -100, 0, 18)
AboutSub.Position = UDim2.new(0, 88, 0, 44)
AboutSub.BackgroundTransparency = 1
AboutSub.Text = "Ice Edition • 1:1 Avatar Cloner, 3D Preview & Local Library"
AboutSub.Font = Enum.Font.GothamMedium
AboutSub.TextSize = 11
AboutSub.TextColor3 = Theme.Accent
AboutSub.TextXAlignment = Enum.TextXAlignment.Left
AboutSub.Parent = AboutHeroCard

local AboutDesc = Instance.new("TextLabel")
AboutDesc.Size = UDim2.new(1, -36, 0, 48)
AboutDesc.Position = UDim2.new(0, 18, 0, 86)
AboutDesc.BackgroundTransparency = 1
AboutDesc.Text = "Full client-side avatar customization suite with 3D viewport preview, R6/R15 rig conversion, animation packs, translucent shaders, and persistent local outfit library."
AboutDesc.Font = Enum.Font.Gotham
AboutDesc.TextSize = 11
AboutDesc.TextColor3 = Theme.TextSecondary
AboutDesc.TextWrapped = true
AboutDesc.TextXAlignment = Enum.TextXAlignment.Left
AboutDesc.Parent = AboutHeroCard

local function CreateCreditCard(roleTitle, handleText, copyValue)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, 480, 0, 64)
    card.BackgroundColor3 = Theme.BgCard
    card.Parent = PageAbout
    AddCorner(card, 8)
    local stroke = AddStroke(card, Theme.Stroke, 1)

    card.MouseEnter:Connect(function() AnimTween(stroke, { Color = Theme.Accent, Transparency = 0.4 }, 0.15) end)
    card.MouseLeave:Connect(function() AnimTween(stroke, { Color = Theme.Stroke, Transparency = 0 }, 0.2) end)

    local roleLbl = Instance.new("TextLabel")
    roleLbl.Size = UDim2.new(1, -130, 0, 16)
    roleLbl.Position = UDim2.new(0, 16, 0, 11)
    roleLbl.BackgroundTransparency = 1
    roleLbl.Text = roleTitle:upper()
    roleLbl.Font = Enum.Font.GothamBold
    roleLbl.TextSize = 10
    roleLbl.TextColor3 = Theme.Accent
    roleLbl.TextXAlignment = Enum.TextXAlignment.Left
    roleLbl.Parent = card

    local handleLbl = Instance.new("TextLabel")
    handleLbl.Size = UDim2.new(1, -130, 0, 22)
    handleLbl.Position = UDim2.new(0, 16, 0, 29)
    handleLbl.BackgroundTransparency = 1
    handleLbl.Text = handleText
    handleLbl.Font = Enum.Font.GothamBold
    handleLbl.TextSize = 14
    handleLbl.TextColor3 = Theme.TextPrimary
    handleLbl.TextXAlignment = Enum.TextXAlignment.Left
    handleLbl.Parent = card

    local copyBtn = Instance.new("TextButton")
    copyBtn.Size = UDim2.new(0, 96, 0, 32)
    copyBtn.Position = UDim2.new(1, -110, 0.5, -16)
    copyBtn.BackgroundColor3 = Theme.BgCardElevated
    copyBtn.Text = "Copy"
    copyBtn.Font = Enum.Font.GothamBold
    copyBtn.TextSize = 11
    copyBtn.TextColor3 = Theme.AccentBright
    copyBtn.Parent = card
    AddCorner(copyBtn, 6)
    AddStroke(copyBtn, Theme.Accent, 1, 0.5)

    copyBtn.MouseButton1Click:Connect(function()
        if typeof(setclipboard) == "function" then
            setclipboard(copyValue)
            Notify("Copied '" .. copyValue .. "' to clipboard!", false)
        else
            Notify("Handle: " .. copyValue, false)
        end
    end)
end

CreateCreditCard("Credits • Creator & Developer", "@shiinay1337", "@shiinay1337")
CreateCreditCard("Discord Contact", "zjft", "zjft")

FirstTabBtn.BackgroundColor3 = Theme.BgCardElevated
FirstTabText.TextColor3 = Theme.AccentBright
FirstTabIcon.ImageColor3 = Theme.AccentBright
FirstTabStroke.Transparency = 0.35
PageClone.Visible = true
print("Made by shiinay1337")
RefreshAllEquippedUI()