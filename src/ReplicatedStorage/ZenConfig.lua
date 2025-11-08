--!strict
--[[
  ZenConfig
  Shared configuration for the ZEN – Duel de Samouraïs experience.
  Place this ModuleScript inside ReplicatedStorage.
]]

local Config = {
  Damage = {
    LightAttack = 25,
    HeavyAttack = 35,
    GuardBreakBonus = 10,
  },
  Combat = {
    AttackCooldown = 0.6,
    ComboResetTime = 1.8,
    BlockStaminaDrainPerSecond = 12,
    BlockBreakThreshold = 100,
    KickCooldown = 3,
    DashCooldown = 1.5,
    DashForce = 80,
    DashDuration = 0.2,
    StaminaMax = 100,
    StaminaRegenRate = 18,
    SprintDrainPerSecond = 18,
    SprintSpeedMultiplier = 1.4,
  },
  Rewards = {
    KOReward = 10,
  },
  Animations = {
    Attack = {
      "rbxassetid://13838895771",
      "rbxassetid://13838896125",
      "rbxassetid://13838896411",
    },
    Block = "rbxassetid://13838902167",
    Kick = "rbxassetid://13838903889",
    Dash = "rbxassetid://13838904556",
    Taunt = "rbxassetid://13838905272",
    Emotes = {
      Wave = "rbxassetid://507770239",
      Bow = "rbxassetid://914084420",
      Meditate = "rbxassetid://5915696692",
    },
  },
}

return Config
