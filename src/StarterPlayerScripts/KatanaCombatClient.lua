--!strict
--[[
  KatanaCombatClient
  Local combat controller for ZEN – Duel de Samouraïs.
  Place this LocalScript inside StarterPlayerScripts.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local StarterPlayer = game:GetService("StarterPlayer")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local root = character:WaitForChild("HumanoidRootPart")
local camera = workspace.CurrentCamera
local baseWalkSpeed = humanoid.WalkSpeed

local Config = require(ReplicatedStorage:WaitForChild("ZenConfig"))
local Remotes = ReplicatedStorage:WaitForChild("ZenRemotes")

local AttackRemote = Remotes:WaitForChild("Attack")
local BlockRemote = Remotes:WaitForChild("Block")
local KickRemote = Remotes:WaitForChild("Kick")
local DashRemote = Remotes:WaitForChild("Dash")
local SprintRemote = Remotes:WaitForChild("Sprint")
local LockOnRemote = Remotes:WaitForChild("LockOn")
local TauntRemote = Remotes:WaitForChild("Taunt")
local EmoteRemote = Remotes:WaitForChild("Emote")
local PurchaseRemote = Remotes:WaitForChild("Purchase")

local blockAnimation: AnimationTrack? = nil
local dashAnimation: AnimationTrack? = nil
local attackAnimations: {AnimationTrack} = {}
local kickAnimation: AnimationTrack? = nil

local isBlocking = false
local isSprinting = false
local lockOnTarget: Model? = nil
local lockOnActive = false
local lastDashTime = 0

StarterPlayer.EnableMouseLockOption = false
UserInputService.MouseBehavior = Enum.MouseBehavior.Default

local function loadAnimation(animationId: string): AnimationTrack
  local animation = Instance.new("Animation")
  animation.AnimationId = animationId
  return humanoid:LoadAnimation(animation)
end

local function loadAnimations()
  attackAnimations = {}
  for _, animationId in ipairs(Config.Animations.Attack) do
    table.insert(attackAnimations, loadAnimation(animationId))
  end
  blockAnimation = loadAnimation(Config.Animations.Block)
  dashAnimation = loadAnimation(Config.Animations.Dash)
  kickAnimation = loadAnimation(Config.Animations.Kick)
end

local function getPlayerGui(): PlayerGui
  local gui = player:FindFirstChildOfClass("PlayerGui")
  if gui then
    return gui
  end
  return player:WaitForChild("PlayerGui")
end

local gui = getPlayerGui()

local interface = Instance.new("ScreenGui")
interface.Name = "ZenInterface"
interface.ResetOnSpawn = false
interface.Parent = gui

local staminaBar = Instance.new("Frame")
staminaBar.Name = "StaminaBar"
staminaBar.AnchorPoint = Vector2.new(0.5, 1)
staminaBar.Size = UDim2.fromScale(0.3, 0.035)
staminaBar.Position = UDim2.new(0.5, 0, 1, -40)
staminaBar.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
staminaBar.BorderSizePixel = 0
staminaBar.Parent = interface

local staminaFill = Instance.new("Frame")
staminaFill.Name = "Fill"
staminaFill.Size = UDim2.fromScale(1, 1)
staminaFill.BackgroundColor3 = Color3.fromRGB(71, 204, 255)
staminaFill.BorderSizePixel = 0
staminaFill.Parent = staminaBar

local staminaLabel = Instance.new("TextLabel")
staminaLabel.Name = "Label"
staminaLabel.AnchorPoint = Vector2.new(0.5, 0.5)
staminaLabel.Size = UDim2.fromScale(1, 1)
staminaLabel.Position = UDim2.fromScale(0.5, 0.5)
staminaLabel.BackgroundTransparency = 1
staminaLabel.Font = Enum.Font.GothamBold
staminaLabel.TextScaled = true
staminaLabel.TextColor3 = Color3.new(1, 1, 1)
staminaLabel.Parent = staminaBar

local lockOnIndicator = Instance.new("BillboardGui")
lockOnIndicator.Name = "LockOnIndicator"
lockOnIndicator.AlwaysOnTop = true
lockOnIndicator.Size = UDim2.fromOffset(120, 40)
lockOnIndicator.StudsOffset = Vector3.new(0, 4, 0)
lockOnIndicator.Enabled = false

local indicatorText = Instance.new("TextLabel")
indicatorText.Size = UDim2.fromScale(1, 1)
indicatorText.BackgroundTransparency = 1
indicatorText.Text = "LOCKED"
indicatorText.Font = Enum.Font.GothamBold
indicatorText.TextScaled = true
indicatorText.TextColor3 = Color3.fromRGB(255, 87, 34)
indicatorText.Parent = lockOnIndicator

local emoteMenu = Instance.new("Frame")
emoteMenu.Name = "EmoteMenu"
emoteMenu.Visible = false
emoteMenu.AnchorPoint = Vector2.new(0, 1)
emoteMenu.Position = UDim2.new(0.05, 0, 0.95, 0)
emoteMenu.Size = UDim2.fromScale(0.2, 0.18)
emoteMenu.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
emoteMenu.BackgroundTransparency = 0.2
emoteMenu.Parent = interface

local emoteTitle = Instance.new("TextLabel")
emoteTitle.Size = UDim2.new(1, 0, 0.2, 0)
emoteTitle.BackgroundTransparency = 1
emoteTitle.Text = "Emotes"
emoteTitle.Font = Enum.Font.GothamBold
emoteTitle.TextScaled = true
emoteTitle.TextColor3 = Color3.new(1, 1, 1)
emoteTitle.Parent = emoteMenu

local emoteList = Instance.new("TextLabel")
emoteList.Size = UDim2.new(1, -10, 0.8, -5)
emoteList.Position = UDim2.new(0, 5, 0.2, 5)
emoteList.BackgroundTransparency = 1
emoteList.TextXAlignment = Enum.TextXAlignment.Left
emoteList.TextYAlignment = Enum.TextYAlignment.Top
emoteList.Font = Enum.Font.Gotham
emoteList.TextColor3 = Color3.fromRGB(200, 200, 200)
emoteList.TextScaled = false
emoteList.TextWrapped = true
emoteList.Text = "1 - Wave\n2 - Bow\n3 - Meditate"
emoteList.Parent = emoteMenu

local shopFrame = Instance.new("Frame")
shopFrame.Name = "Shop"
shopFrame.Visible = false
shopFrame.AnchorPoint = Vector2.new(0.5, 0.5)
shopFrame.Position = UDim2.fromScale(0.5, 0.5)
shopFrame.Size = UDim2.fromScale(0.4, 0.5)
shopFrame.BackgroundColor3 = Color3.fromRGB(25, 20, 20)
shopFrame.BackgroundTransparency = 0.1
shopFrame.Parent = interface

local shopTitle = Instance.new("TextLabel")
shopTitle.Size = UDim2.new(1, 0, 0.15, 0)
shopTitle.BackgroundTransparency = 1
shopTitle.Text = "Boutique"
shopTitle.Font = Enum.Font.GothamBold
shopTitle.TextScaled = true
shopTitle.TextColor3 = Color3.new(1, 1, 1)
shopTitle.Parent = shopFrame

local shopInfo = Instance.new("TextLabel")
shopInfo.Size = UDim2.new(1, -20, 0.85, -20)
shopInfo.Position = UDim2.new(0, 10, 0.15, 10)
shopInfo.BackgroundTransparency = 1
shopInfo.TextXAlignment = Enum.TextXAlignment.Left
shopInfo.TextYAlignment = Enum.TextYAlignment.Top
shopInfo.Font = Enum.Font.Gotham
shopInfo.TextColor3 = Color3.fromRGB(220, 220, 220)
shopInfo.TextWrapped = true
shopInfo.Text = "Sélectionnez un objet :\n- Katana Écarlate (50 pièces)\n- Aura Shogun (120 pièces)\n- Effet Vent (80 pièces)\n\nAppuyez sur 1/2/3 pour acheter."
shopInfo.Parent = shopFrame

local shopHint = Instance.new("TextLabel")
shopHint.Size = UDim2.new(1, 0, 0.1, 0)
shopHint.Position = UDim2.new(0, 0, 0.9, 0)
shopHint.BackgroundTransparency = 1
shopHint.Text = "Appuyez sur B pour fermer"
shopHint.Font = Enum.Font.Gotham
shopHint.TextScaled = true
shopHint.TextColor3 = Color3.fromRGB(255, 180, 90)
shopHint.Parent = shopFrame

local staminaValue = player:WaitForChild("BlockStamina") :: NumberValue

local function updateStamina()
  local ratio = staminaValue.Value / Config.Combat.StaminaMax
  TweenService:Create(staminaFill, TweenInfo.new(0.1), {Size = UDim2.fromScale(math.clamp(ratio, 0, 1), 1)}):Play()
  staminaLabel.Text = string.format("Stamina %d%%", math.floor(ratio * 100))

  if staminaValue.Value <= 0 and isBlocking then
    isBlocking = false
    playBlockAnimation(false)
  end
end

local function playAttackAnimation()
  for _, track in ipairs(attackAnimations) do
    if track.IsPlaying then
      track:Stop()
    end
  end
  local animation = attackAnimations[1]
  table.insert(attackAnimations, table.remove(attackAnimations, 1))
  animation:Play()
end

local function playBlockAnimation(enabled: boolean)
  if not blockAnimation then
    return
  end
  if enabled then
    blockAnimation:Play()
  else
    blockAnimation:Stop()
  end
end

local function playDashAnimation()
  if dashAnimation then
    dashAnimation:Play()
  end
end

local function playKickAnimation()
  if kickAnimation then
    kickAnimation:Play()
  end
end

local function toggleLockOn()
  if lockOnActive then
    lockOnActive = false
    lockOnTarget = nil
    lockOnIndicator.Enabled = false
    lockOnIndicator.Parent = nil
    camera.CameraSubject = humanoid
    UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    return
  end

  local nearestDistance = math.huge
  local nearestModel: Model? = nil
  for _, otherPlayer in ipairs(Players:GetPlayers()) do
    if otherPlayer ~= player and otherPlayer.Character then
      local otherHumanoid = otherPlayer.Character:FindFirstChildOfClass("Humanoid")
      local otherRoot = otherPlayer.Character:FindFirstChild("HumanoidRootPart")
      if otherHumanoid and otherHumanoid.Health > 0 and otherRoot then
        local distance = (otherRoot.Position - root.Position).Magnitude
        if distance < nearestDistance and distance <= 80 then
          nearestDistance = distance
          nearestModel = otherPlayer.Character
        end
      end
    end
  end

  if nearestModel then
    lockOnActive = true
    lockOnTarget = nearestModel
    local targetRoot = nearestModel:FindFirstChild("HumanoidRootPart")
    if targetRoot then
      lockOnIndicator.Parent = targetRoot
      lockOnIndicator.Enabled = true
      camera.CameraSubject = targetRoot
      UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
      LockOnRemote:FireServer(nearestModel)
    end
  end
end

local function handleDash()
  if os.clock() - lastDashTime < Config.Combat.DashCooldown then
    return
  end
  lastDashTime = os.clock()
  local direction = humanoid.MoveDirection
  DashRemote:FireServer(direction)
  playDashAnimation()
end

local function handleSprint(start: boolean)
  if isSprinting == start then
    return
  end
  isSprinting = start
  SprintRemote:FireServer(start)
  if start then
    humanoid.WalkSpeed = baseWalkSpeed * Config.Combat.SprintSpeedMultiplier
  else
    humanoid.WalkSpeed = baseWalkSpeed
  end
end

local function handleBlock(start: boolean)
  if isBlocking == start then
    return
  end
  isBlocking = start
  BlockRemote:FireServer(start)
  playBlockAnimation(start)
end

local function handleTaunt()
  TauntRemote:FireServer()
end

local function handleEmote(emoteName: string)
  EmoteRemote:FireServer(emoteName)
end

local function toggleShop()
  shopFrame.Visible = not shopFrame.Visible
end

local function handleShopPurchase(index: number)
  local mapping = {"KatanaEcarlate", "AuraShogun", "EffetVent"}
  local product = mapping[index]
  if product then
    PurchaseRemote:FireServer(product)
  end
end

local function bindInputs()
  UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then
      return
    end

    if input.UserInputType == Enum.UserInputType.MouseButton1 then
      AttackRemote:FireServer()
      playAttackAnimation()
    elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
      handleBlock(true)
    elseif input.KeyCode == Enum.KeyCode.F then
      KickRemote:FireServer()
      playKickAnimation()
    elseif input.KeyCode == Enum.KeyCode.R then
      handleDash()
    elseif input.KeyCode == Enum.KeyCode.LeftShift then
      handleSprint(true)
    elseif input.KeyCode == Enum.KeyCode.LeftControl then
      toggleLockOn()
    elseif input.KeyCode == Enum.KeyCode.T then
      handleTaunt()
    elseif input.KeyCode == Enum.KeyCode.B then
      toggleShop()
    elseif input.KeyCode == Enum.KeyCode.Q then
      emoteMenu.Visible = true
    elseif shopFrame.Visible and input.KeyCode == Enum.KeyCode.One then
      handleShopPurchase(1)
    elseif shopFrame.Visible and input.KeyCode == Enum.KeyCode.Two then
      handleShopPurchase(2)
    elseif shopFrame.Visible and input.KeyCode == Enum.KeyCode.Three then
      handleShopPurchase(3)
    elseif emoteMenu.Visible and input.KeyCode == Enum.KeyCode.One then
      handleEmote("Wave")
    elseif emoteMenu.Visible and input.KeyCode == Enum.KeyCode.Two then
      handleEmote("Bow")
    elseif emoteMenu.Visible and input.KeyCode == Enum.KeyCode.Three then
      handleEmote("Meditate")
    end
  end)

  UserInputService.InputEnded:Connect(function(input, gameProcessed)
    if gameProcessed then
      return
    end

    if input.UserInputType == Enum.UserInputType.MouseButton2 then
      handleBlock(false)
    elseif input.KeyCode == Enum.KeyCode.LeftShift then
      handleSprint(false)
    elseif input.KeyCode == Enum.KeyCode.Q then
      emoteMenu.Visible = false
    end
  end)

  RunService.RenderStepped:Connect(function()
    if lockOnActive and lockOnTarget and lockOnTarget.Parent then
      local targetRoot = lockOnTarget:FindFirstChild("HumanoidRootPart")
      if targetRoot then
        local offset = targetRoot.Position - root.Position
        if offset.Magnitude > 90 then
          toggleLockOn()
          return
        end

        local direction = offset.Unit
        root.CFrame = CFrame.lookAt(root.Position, root.Position + Vector3.new(direction.X, 0, direction.Z))
      else
        toggleLockOn()
      end
    end
  end)
end

local function onCharacterAdded(newCharacter: Model)
  character = newCharacter
  humanoid = character:WaitForChild("Humanoid")
  root = character:WaitForChild("HumanoidRootPart")
  baseWalkSpeed = humanoid.WalkSpeed
  loadAnimations()
  lockOnActive = false
  lockOnTarget = nil
  lockOnIndicator.Enabled = false
  lockOnIndicator.Parent = nil
  isBlocking = false
  isSprinting = false
  lastDashTime = 0
  camera.CameraSubject = humanoid
  UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end

local function setup()
  loadAnimations()
  bindInputs()
  updateStamina()

  staminaValue.Changed:Connect(updateStamina)
  player.CharacterAdded:Connect(onCharacterAdded)
  humanoid.Died:Connect(function()
    if lockOnActive then
      toggleLockOn()
    end
  end)
end

setup()
