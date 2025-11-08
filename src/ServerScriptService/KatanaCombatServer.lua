--!strict
--[[
  KatanaCombatServer
  Server-side authority for the ZEN – Duel de Samouraïs experience.
  Place this Script inside ServerScriptService.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PhysicsService = game:GetService("PhysicsService")

local Config = require(ReplicatedStorage:WaitForChild("ZenConfig"))

local REMOTES_FOLDER_NAME = "ZenRemotes"
local KATANA_HITBOX_SIZE = Vector3.new(4, 4, 6)
local DASH_BODY_VELOCITY_NAME = "ZenDashVelocity"

local collisionGroups = PhysicsService:GetCollisionGroups()
local hasPlayersGroup = false
for _, group in ipairs(collisionGroups) do
  if group.name == "Players" then
    hasPlayersGroup = true
    break
  end
end

if not hasPlayersGroup then
  pcall(function()
    PhysicsService:CreateCollisionGroup("Players")
  end)
end

pcall(function()
  PhysicsService:CollisionGroupSetCollidable("Players", "Players", true)
end)

-- Utility to fetch or create RemoteEvents
local function getRemote(eventName: string): RemoteEvent
  local remotesFolder = ReplicatedStorage:FindFirstChild(REMOTES_FOLDER_NAME)
  if not remotesFolder then
    remotesFolder = Instance.new("Folder")
    remotesFolder.Name = REMOTES_FOLDER_NAME
    remotesFolder.Parent = ReplicatedStorage
  end

  local remote = remotesFolder:FindFirstChild(eventName)
  if not remote then
    remote = Instance.new("RemoteEvent")
    remote.Name = eventName
    remote.Parent = remotesFolder
  end

  return remote :: RemoteEvent
end

local AttackRemote = getRemote("Attack")
local BlockRemote = getRemote("Block")
local KickRemote = getRemote("Kick")
local DashRemote = getRemote("Dash")
local SprintRemote = getRemote("Sprint")
local LockOnRemote = getRemote("LockOn")
local TauntRemote = getRemote("Taunt")
local EmoteRemote = getRemote("Emote")
local PurchaseRemote = getRemote("Purchase")

-- Track player combat state
export type CombatState = {
  LastAttack: number,
  ComboStep: number,
  IsBlocking: boolean,
  BlockStamina: number,
  LastKick: number,
  LastDash: number,
  IsSprinting: boolean,
}

local playerStates: {[Player]: CombatState} = {}

local function initializeLeaderstats(player: Player)
  local leaderstats = Instance.new("Folder")
  leaderstats.Name = "leaderstats"
  leaderstats.Parent = player

  local kos = Instance.new("IntValue")
  kos.Name = "KO"
  kos.Parent = leaderstats

  local currency = Instance.new("IntValue")
  currency.Name = "Coins"
  currency.Value = 0
  currency.Parent = leaderstats
end

local function initPlayerState(player: Player)
  playerStates[player] = {
    LastAttack = 0,
    ComboStep = 0,
    IsBlocking = false,
    BlockStamina = Config.Combat.StaminaMax,
    LastKick = 0,
    LastDash = 0,
    IsSprinting = false,
  }

  local staminaValue = Instance.new("NumberValue")
  staminaValue.Name = "BlockStamina"
  staminaValue.Value = Config.Combat.StaminaMax
  staminaValue.Parent = player
end

local function getHumanoid(character: Model?): Humanoid?
  if not character then
    return nil
  end
  return character:FindFirstChildOfClass("Humanoid")
end

local function getRootPart(character: Model?): BasePart?
  if not character then
    return nil
  end
  return character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function applyDamage(attacker: Player, targetHumanoid: Humanoid, amount: number)
  local targetPlayer = Players:GetPlayerFromCharacter(targetHumanoid.Parent)
  if targetPlayer == attacker then
    return
  end

  targetHumanoid:TakeDamage(amount)

  if targetHumanoid.Health <= 0 then
    local attackerStats = attacker:FindFirstChild("leaderstats")
    if attackerStats then
      local koStat = attackerStats:FindFirstChild("KO")
      local coinStat = attackerStats:FindFirstChild("Coins")
      if koStat then
        koStat.Value += 1
      end
      if coinStat then
        coinStat.Value += Config.Rewards.KOReward
      end
    end
  end
end

local function getHitTargets(attacker: Player): {Humanoid}
  local character = attacker.Character
  if not character then
    return {}
  end

  local root = getRootPart(character)
  if not root then
    return {}
  end

  local cframe = root.CFrame * CFrame.new(0, 0, -KATANA_HITBOX_SIZE.Z / 2)
  local overlapParams = OverlapParams.new()
  overlapParams.FilterType = Enum.RaycastFilterType.Exclude
  overlapParams.FilterDescendantsInstances = {character}
  local parts = workspace:GetPartBoundsInBox(cframe, KATANA_HITBOX_SIZE, overlapParams)

  local humanoids = {}
  for _, part in ipairs(parts) do
    local potentialHumanoid = part.Parent and part.Parent:FindFirstChildOfClass("Humanoid")
    if potentialHumanoid and potentialHumanoid.Health > 0 then
      table.insert(humanoids, potentialHumanoid)
    end
  end

  return humanoids
end

local function handleAttack(player: Player)
  local state = playerStates[player]
  if not state then
    return
  end

  local now = os.clock()
  if now - state.LastAttack < Config.Combat.AttackCooldown then
    return
  end

  if now - state.LastAttack > Config.Combat.ComboResetTime then
    state.ComboStep = 0
  end

  state.LastAttack = now
  state.ComboStep = (state.ComboStep % #Config.Animations.Attack) + 1

  for _, humanoid in ipairs(getHitTargets(player)) do
    local damage = Config.Damage.LightAttack
    if state.ComboStep == #Config.Animations.Attack then
      damage += 5
    end
    applyDamage(player, humanoid, damage)
  end
end

local function handleBlock(player: Player, isBlocking: boolean)
  local state = playerStates[player]
  if not state then
    return
  end
  state.IsBlocking = isBlocking

  if not isBlocking then
    state.BlockStamina = math.min(state.BlockStamina + Config.Combat.StaminaRegenRate, Config.Combat.StaminaMax)
  end

  updateStaminaValue(player, state.BlockStamina)
end

local function handleKick(player: Player)
  local state = playerStates[player]
  if not state then
    return
  end

  local now = os.clock()
  if now - state.LastKick < Config.Combat.KickCooldown then
    return
  end
  state.LastKick = now

  for _, humanoid in ipairs(getHitTargets(player)) do
    local targetPlayer = Players:GetPlayerFromCharacter(humanoid.Parent)
    if targetPlayer then
      local targetState = playerStates[targetPlayer]
      if targetState and targetState.IsBlocking then
        targetState.BlockStamina -= Config.Damage.GuardBreakBonus
        if targetState.BlockStamina <= 0 then
          targetState.IsBlocking = false
          targetState.BlockStamina = 0
          humanoid:TakeDamage(5)
        end
        updateStaminaValue(targetPlayer, targetState.BlockStamina)
      else
        applyDamage(player, humanoid, Config.Damage.LightAttack)
      end
    else
      applyDamage(player, humanoid, Config.Damage.LightAttack)
    end
  end
end

local function handleDash(player: Player, direction: Vector3)
  local state = playerStates[player]
  if not state then
    return
  end

  local now = os.clock()
  if now - state.LastDash < Config.Combat.DashCooldown then
    return
  end
  state.LastDash = now

  local character = player.Character
  local humanoid = getHumanoid(character)
  local root = getRootPart(character)
  if not character or not humanoid or not root then
    return
  end

  local bodyVelocity = root:FindFirstChild(DASH_BODY_VELOCITY_NAME) :: BodyVelocity?
  if not bodyVelocity then
    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.Name = DASH_BODY_VELOCITY_NAME
    bodyVelocity.MaxForce = Vector3.new(1e5, 0, 1e5)
    bodyVelocity.Parent = root
  end

  direction = Vector3.new(direction.X, 0, direction.Z)
  if direction.Magnitude <= 0 then
    direction = root.CFrame.LookVector
  end

  bodyVelocity.Velocity = direction.Unit * Config.Combat.DashForce
  task.delay(Config.Combat.DashDuration, function()
    if bodyVelocity then
      bodyVelocity:Destroy()
    end
  end)
end

local function updateStaminaValue(player: Player, value: number)
  local staminaValue = player:FindFirstChild("BlockStamina")
  if staminaValue and staminaValue:IsA("NumberValue") then
    staminaValue.Value = math.clamp(value, 0, Config.Combat.StaminaMax)
  end
end

local function drainBlockStamina()
  while true do
    task.wait(0.1)
    for player, state in pairs(playerStates) do
      if state.IsBlocking then
        state.BlockStamina -= Config.Combat.BlockStaminaDrainPerSecond * 0.1
        if state.BlockStamina <= 0 then
          state.IsBlocking = false
          state.BlockStamina = 0
        end
      else
        state.BlockStamina = math.min(state.BlockStamina + Config.Combat.StaminaRegenRate * 0.1, Config.Combat.StaminaMax)
      end

      updateStaminaValue(player, state.BlockStamina)
    end
  end
end

local function handleSprint(player: Player, isSprinting: boolean)
  local state = playerStates[player]
  if not state then
    return
  end
  state.IsSprinting = isSprinting
end

local function removePlayerState(player: Player)
  playerStates[player] = nil
  local staminaValue = player:FindFirstChild("BlockStamina")
  if staminaValue then
    staminaValue:Destroy()
  end
end

Players.PlayerAdded:Connect(function(player)
  initializeLeaderstats(player)
  initPlayerState(player)

  player.CharacterAdded:Connect(function(character)
    -- ensure katana parts don't collide with other katanas
    for _, descendant in ipairs(character:GetDescendants()) do
      if descendant:IsA("BasePart") then
        PhysicsService:SetPartCollisionGroup(descendant, "Players")
      end
    end

    local state = playerStates[player]
    if state then
      state.BlockStamina = Config.Combat.StaminaMax
      updateStaminaValue(player, state.BlockStamina)
    end
  end)
end)

Players.PlayerRemoving:Connect(removePlayerState)

AttackRemote.OnServerEvent:Connect(function(player)
  handleAttack(player)
end)

BlockRemote.OnServerEvent:Connect(function(player, isBlocking)
  handleBlock(player, isBlocking)
end)

KickRemote.OnServerEvent:Connect(function(player)
  handleKick(player)
end)

DashRemote.OnServerEvent:Connect(function(player, direction)
  handleDash(player, direction)
end)

SprintRemote.OnServerEvent:Connect(function(player, isSprinting)
  handleSprint(player, isSprinting)
end)

LockOnRemote.OnServerEvent:Connect(function(player, _target)
  -- Lock-on is client authoritative; server may validate if needed later.
end)

TauntRemote.OnServerEvent:Connect(function(player)
  local character = player.Character
  local humanoid = getHumanoid(character)
  if humanoid then
    local animation = Instance.new("Animation")
    animation.AnimationId = Config.Animations.Taunt
    humanoid:LoadAnimation(animation):Play()
  end
end)

EmoteRemote.OnServerEvent:Connect(function(player, emoteName)
  local character = player.Character
  local humanoid = getHumanoid(character)
  if humanoid then
    local animationId = Config.Animations.Emotes[emoteName]
    if animationId then
      local animation = Instance.new("Animation")
      animation.AnimationId = animationId
      humanoid:LoadAnimation(animation):Play()
    end
  end
end)

PurchaseRemote.OnServerEvent:Connect(function(player, productId)
  -- Hook into MarketplaceService if premium monetisation is added.
  warn(`Purchase requested for {player.Name} and product {productId}`)
end)

coroutine.wrap(drainBlockStamina)()
