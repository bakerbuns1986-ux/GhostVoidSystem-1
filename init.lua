local gvs = {
  voidEnergyRegenPerSecond = 5,
  stabilityRegenPerSecond = 0.25,
  ghostStepCost = 35,
  ghostStepStabilityCost = 2.0,
  ghostStepCorruptionStabilityCost = 4.0,
  ghostStepDistance = 3.0,
  ghostStepCooldown = 3.0,
  ghostStepCooldownRemaining = 0.0,
  ghostStepMessage = "Ghost Step: ready",
  voidRecoveryCost = 25,
  voidRecoveryCollapseStability = 20.0,
  voidRecoveryAvailable = false,
  voidRecoveryPosition = nil,
  voidRecoveryYaw = 0.0,
  voidRecoveryMessage = "Void Recovery: no anchor",
  showPanel = false,
  showHUD = true,
  hudLeftOffset = 55,
  hudBottomOffset = 250,
  phasePulseDuration = 1.50,
  phasePulseRemaining = 0.0,
  corruptionGlitchTimer = 0.0,
  corruptionGlitchRemaining = 0.0,
  corruptionGlitchIndex = 0,
  corruptionDrainTimer = 0.0,
  corruptionDrainLastAmount = 0.0,
  corruptionDrainQueued = false,
}

local function getState()
  local success, state = pcall(function()
    return Game.GetScriptableSystemsContainer():Get(
      "GVS.GhostVoid.GVSStateSystem"
    )
  end)

  if success and state then
    return state
  end

  return nil
end

local function getLiveCombatState()
  local player = Game.GetPlayer()

  if not player then
    return nil
  end

  local success, inCombat = pcall(function()
    return player:IsInCombat()
  end)

  if success then
    return inCombat
  end

  return nil
end

local function getSpatialQuerySystem()
  local success, system = pcall(function()
    return Game.GetSpatialQueriesSystem()
  end)

  if success and system then
    return system
  end

  return nil
end

 local function getPlayerWorldPosition()
  local player = Game.GetPlayer()

  if not player then
    return nil
  end

  local success, position = pcall(function()
    return player:GetWorldPosition()
  end)

  if success and position then
    return position
  end

  return nil
end

local function isGhostStepPathClear(startPosition, endPosition)
  return true, nil
end


local function addVoidEnergy(amount)
  local state = getState()

  if state then
    state:AddVoidEnergy(amount)
  end
end

local function addStability(amount)
  local state = getState()

  if state then
    state:AddStability(amount)
  end
end

local function addVoidAffinity(amount)
  local state = getState()

  if state then
    state:AddVoidAffinity(amount)
  end
end

local function getVoidCorruptionStatus(stability)
  if stability <= 0.0 then
    return "COLLAPSE IMMINENT", "The Void has claimed the signal."
  elseif stability <= 5.0 then
    return "CRITICAL", "Something waits beyond the veil."
  elseif stability <= 10.0 then
    return "UNSTABLE", "Reality is breaking around V."
  elseif stability <= 15.0 then
    return "DETECTED", "The Void clings to your shadow."
  end

  return "STABLE", "Reality thins around V."
end

local function getVoidGlitchLevel(stability)
  if stability <= 0.0 then
    return 3
  elseif stability <= 5.0 then
    return 2
  elseif stability <= 10.0 then
    return 1
  end

  return 0
end

local function getVoidHealthDrainPercent(stability)
  if stability <= 5.0 then
    return 6.0
  elseif stability <= 10.0 then
    return 4.0
  elseif stability <= 15.0 then
    return 2.0
  end

  return 0.0
end

local function isVoidCollapseActive()
  local state = getState()

  if not state then
    return false
  end

  local success, stability = pcall(function()
    return state:GetStability()
  end)

  if not success or not stability then
    return false
  end

  return stability <= 0.0
end

local function getGhostStepDistance()
  local state = getState()

  if state and state:GetGhostStepRangeRank() >= 1 then
    return 5.0
  end

  return gvs.ghostStepDistance
end

local function getGhostStepCost()
  local state = getState()

  if state and state:GetGhostStepEfficiencyRank() >= 1 then
    return 30.0
  end

  return gvs.ghostStepCost
end


local function tryBuyGhostStepEfficiency()
  local state = getState()

  if not state then
    gvs.ghostStepMessage =
      "Phase Efficiency: GVS state unavailable"
    return
  end

  if state:GetGhostStepEfficiencyRank() >= 1 then
    gvs.ghostStepMessage =
      "Phase Efficiency I: already unlocked"
    return
  end

  if state:GetVoidAffinity() < 3 then
    gvs.ghostStepMessage =
      "Phase Efficiency I: requires Void Affinity 3"
    return
  end

  if state:GetVoidPoints() < 1 then
    gvs.ghostStepMessage =
      "Phase Efficiency I: requires 1 Void Point"
    return
  end

  state:AddVoidPoints(-1)
  state:SetGhostStepEfficiencyRank(1)

  gvs.ghostStepMessage =
    "Phase Efficiency I unlocked: Ghost Step cost 30 VE"
end

local function getGhostStepCooldown()
  local state = getState()

  if state and state:GetGhostStepControlRank() >= 1 then
    return 2.0
  end

  return gvs.ghostStepCooldown
end

local function tryBuyGhostStepCooldown()
  local state = getState()

  if not state then
    gvs.ghostStepMessage =
      "Phase Control: GVS state unavailable"
    return
  end

  if state:GetGhostStepControlRank() >= 1 then
    gvs.ghostStepMessage =
      "Phase Control I: already unlocked"
    return
  end

  if state:GetVoidAffinity() < 4 then
    gvs.ghostStepMessage =
      "Phase Control I: requires Void Affinity 4"
    return
  end

  if state:GetVoidPoints() < 2 then
    gvs.ghostStepMessage =
      "Phase Control I: requires 2 Void Points"
    return
  end

  state:AddVoidPoints(-2)
  state:SetGhostStepCooldownRank(1)

  gvs.ghostStepMessage =
    "Phase Control I unlocked: Ghost Step cooldown 2 sec"
end

local function tryBuyGhostStepRange()
  local state = getState()

  if not state then
    gvs.ghostStepMessage =
      "Phase Reach: GVS state unavailable"
    return
  end

  if state:GetGhostStepRangeRank() >= 1 then
    gvs.ghostStepMessage =
      "Phase Reach I: already unlocked"
    return
  end

  if state:GetVoidAffinity() < 2 then
    gvs.ghostStepMessage =
      "Phase Reach I: requires Void Affinity 2"
    return
  end

  if state:GetVoidPoints() < 1 then
    gvs.ghostStepMessage =
      "Phase Reach I: requires 1 Void Point"
    return
  end

  state:AddVoidPoints(-1)
  state:SetGhostStepRangeRank(1)

  gvs.ghostStepMessage =
    "Phase Reach I unlocked: Ghost Step range 5 m"
end

local function tryGhostStep()
  local state = getState()
  local player = Game.GetPlayer()

  if not state or not player then
    gvs.ghostStepMessage = "Ghost Step: player or state unavailable"
    return
  end

  local stability = state:GetStability()

  if stability <= 0.0 then
    gvs.ghostStepMessage = "Ghost Step: LOCKED — VOID COLLAPSE"
    return
  end

  local stability = state:GetStability()

  if stability <= 0.0 then
    gvs.ghostStepMessage = "Ghost Step: LOCKED — VOID COLLAPSE"
    return
  end

  local mountedVehicle = Game.GetMountedVehicle(player)

  if mountedVehicle then
    gvs.ghostStepMessage = "Ghost Step: unavailable in vehicles"
    return
  end

  if gvs.ghostStepCooldownRemaining > 0 then
    gvs.ghostStepMessage = string.format(
      "Ghost Step: cooldown %.1f sec",
      gvs.ghostStepCooldownRemaining
    )
    return
  end

  local voidEnergy = state:GetVoidEnergy()
  local ghostStepCost = getGhostStepCost()

  if voidEnergy < ghostStepCost then
    gvs.ghostStepMessage = string.format(
      "Ghost Step: need %.0f VE",
      ghostStepCost
    )
    return
  end

  local position = player:GetWorldPosition()
  local forward = player:GetWorldForward()
  local distance = getGhostStepDistance()

  local destination = Vector4.new(
    position.x + (forward.x * distance),
    position.y + (forward.y * distance),
    position.z,
    position.w
  )

  local pathClear, safetyMessage = isGhostStepPathClear(
    position,
    destination
  )

  if not pathClear then
    gvs.ghostStepMessage = "Ghost Step: " .. safetyMessage
    return
  end

  local moved = pcall(function()
    Game.GetTeleportationFacility():Teleport(
      player,
      destination,
      EulerAngles.new(0, 0, player:GetWorldYaw())
    )
  end)

  if not moved then
    gvs.ghostStepMessage = "Ghost Step: movement failed"
    return
  end

  gvs.voidRecoveryPosition = Vector4.new(
    position.x,
    position.y,
    position.z,
    position.w
  )

  gvs.voidRecoveryYaw = player:GetWorldYaw()
  gvs.voidRecoveryAvailable = true
  gvs.voidRecoveryMessage = "Void Recovery: anchor established"

  local stabilityCost = gvs.ghostStepStabilityCost

  if state:GetStability() <= 15.0 then
    stabilityCost = gvs.ghostStepCorruptionStabilityCost
  end

  addVoidEnergy(-ghostStepCost)
  addStability(-stabilityCost)
  gvs.ghostStepCooldownRemaining = getGhostStepCooldown()
  gvs.phasePulseRemaining = gvs.phasePulseDuration
  local stabilityAfterPhase = state:GetStability()

  if stabilityAfterPhase <= 15.0 then
    gvs.ghostStepMessage = string.format(
      "Ghost Step: VOID CORRUPTION WARNING (%.0f%% Stability)",
      stabilityAfterPhase
    )
  else
    gvs.ghostStepMessage = string.format(
      "Ghost Step: activated (%.0fm, -%.0f%% Stability)",
      distance,
      stabilityCost
    )
  end
end

local function tryVoidRecovery()
  local state = getState()
  local player = Game.GetPlayer()

  if not state or not player then
    gvs.voidRecoveryMessage =
      "Void Recovery: player or state unavailable"
    return
  end

  if not gvs.voidRecoveryAvailable
    or not gvs.voidRecoveryPosition then
    gvs.voidRecoveryMessage =
      "Void Recovery: no Ghost Step anchor"
    return
  end

  local mountedVehicle = Game.GetMountedVehicle(player)

  if mountedVehicle then
    gvs.voidRecoveryMessage =
      "Void Recovery: unavailable in vehicles"
    return
  end

  local voidEnergy = state:GetVoidEnergy()

  if voidEnergy < gvs.voidRecoveryCost then
    gvs.voidRecoveryMessage = string.format(
      "Void Recovery: need %.0f VE",
      gvs.voidRecoveryCost
    )
    return
  end

  local recovered = pcall(function()
    Game.GetTeleportationFacility():Teleport(
      player,
      gvs.voidRecoveryPosition,
      EulerAngles.new(0, 0, gvs.voidRecoveryYaw)
    )
  end)

  if not recovered then
    gvs.voidRecoveryMessage =
      "Void Recovery: recall failed"
    return
  end

  local wasCollapsed = state:GetStability() <= 0.0

  addVoidEnergy(-gvs.voidRecoveryCost)

  gvs.voidRecoveryAvailable = false
  gvs.voidRecoveryPosition = nil

  if wasCollapsed then
    state:SetStability(
      gvs.voidRecoveryCollapseStability
    )

    gvs.voidRecoveryMessage = string.format(
      "Void Recovery: Collapse escaped (%.0f%% Stability)",
      gvs.voidRecoveryCollapseStability
    )
  else
    gvs.voidRecoveryMessage = string.format(
      "Void Recovery: returned to anchor (-%.0f VE)",
      gvs.voidRecoveryCost
    )
  end
 
end  

registerHotkey("gvs_toggle_panel", "Ghost Void: Toggle Debug Panel", function()
  gvs.showPanel = not gvs.showPanel
end)

registerHotkey("gvs_toggle_hud", "Ghost Void: Toggle HUD", function()
  gvs.showHUD = not gvs.showHUD
end)

registerInput("gvs_ghost_step", "Ghost Void: Activate Ghost Step", function(keypress)
  if not keypress then
    return
  end

  tryGhostStep()
end)

registerInput("gvs_void_recovery", "Ghost Void: Void Recovery", function(keypress)
  if not keypress then
    return
  end

  tryVoidRecovery()
end)

registerForEvent("onInit", function()
  print("[GVS] Ghost Void state bridge loaded")
end)

registerForEvent("onUpdate", function(deltaTime)

  local corruptionState = getState()
  local glitchLevel = 0

  if corruptionState then
    glitchLevel = getVoidGlitchLevel(
      corruptionState:GetStability()
    )
  end

  if glitchLevel > 0 then
    local glitchInterval = 0.75
    local glitchDuration = 0.06

    if glitchLevel == 2 then
      glitchInterval = 0.55
      glitchDuration = 0.08
    elseif glitchLevel == 3 then
      glitchInterval = 0.50
      glitchDuration = 0.10
    end

    gvs.corruptionGlitchTimer =
      gvs.corruptionGlitchTimer + deltaTime

    if gvs.corruptionGlitchTimer >= glitchInterval then
      gvs.corruptionGlitchTimer = 0.0
      gvs.corruptionGlitchRemaining = glitchDuration
      gvs.corruptionGlitchIndex =
        (gvs.corruptionGlitchIndex % 3) + 1
    end
  else
    gvs.corruptionGlitchTimer = 0.0
    gvs.corruptionGlitchRemaining = 0.0
  end

  if gvs.corruptionGlitchRemaining > 0 then
    gvs.corruptionGlitchRemaining = math.max(
      0,
      gvs.corruptionGlitchRemaining - deltaTime
    )
  end

  local drainState = getState()
  local drainPercent = 0.0

  if drainState then
    drainPercent = getVoidHealthDrainPercent(
      drainState:GetStability()
    )
  end

  if drainPercent > 0.0 then
    gvs.corruptionDrainTimer =
      gvs.corruptionDrainTimer + deltaTime

    if gvs.corruptionDrainTimer >= 1.0 then
      gvs.corruptionDrainTimer = 0.0
      gvs.corruptionDrainQueued = true
    end
  else
    gvs.corruptionDrainTimer = 0.0
    gvs.corruptionDrainLastAmount = 0.0
  end

  if gvs.phasePulseRemaining > 0 then
    gvs.phasePulseRemaining = math.max(
      0,
      gvs.phasePulseRemaining - deltaTime
    )
  end
    
  if gvs.ghostStepCooldownRemaining > 0 then
    gvs.ghostStepCooldownRemaining = math.max(
      0,
      gvs.ghostStepCooldownRemaining - deltaTime
    )
  end

  local liveCombat = getLiveCombatState()


  if liveCombat == false then
    addVoidEnergy(gvs.voidEnergyRegenPerSecond * deltaTime)

  local stabilityState = getState()

  if stabilityState then
    local currentStability = stabilityState:GetStability()

    if currentStability > 0.0
      and currentStability < 100.0 then
      addStability(
        gvs.stabilityRegenPerSecond * deltaTime
      )
    end
  end
end

end)

local function getPlayerHealth()
  local player = Game.GetPlayer()

  if not player then
    return nil, nil, nil
  end

  local success, healthPercent, maxHealth = pcall(function()
    local playerID = player:GetEntityID()

    local currentPercent =
      Game.GetStatPoolsSystem():GetStatPoolValue(
        playerID,
        gamedataStatPoolType.Health
      )

    local maximumHealth =
      Game.GetStatsSystem():GetStatValue(
        playerID,
        gamedataStatType.Health
      )

    return currentPercent, maximumHealth
  end)

  if success and healthPercent and maxHealth then
    local currentHealth = maxHealth * (healthPercent / 100.0)

    return currentHealth, maxHealth, healthPercent
  end

  return nil, nil, nil
end

local function testVoidHealthDrain()
  local player = Game.GetPlayer()

  if not player then
    gvs.ghostStepMessage = "Void test: player unavailable"
    return
  end

  local currentHealth, maxHealth, healthPercent =
    getPlayerHealth()

  if not currentHealth or not maxHealth or not healthPercent then
    gvs.ghostStepMessage = "Void test: health unavailable"
    return
  end

  local drainAmount = maxHealth * 0.01
  local targetHealth = math.max(
    0.0,
    currentHealth - drainAmount
  )

  local success = pcall(function()
    Game.GetStatPoolsSystem():RequestSettingStatPoolValue(
      player:GetEntityID(),
      gamedataStatPoolType.Health,
      targetHealth,
      nil,
      nil
    )
  end)

  if success then
    gvs.ghostStepMessage = string.format(
      "Void test: drained %.2f HP (1%% max Health)",
      drainAmount
    )
  else
    gvs.ghostStepMessage = "Void test: health drain failed"
  end
end

local function applyVoidCorruptionDrain()
  local state = getState()

  if not state then
    gvs.corruptionDrainLastAmount = 0.0
    return
  end

  local drainPercent = getVoidHealthDrainPercent(
    state:GetStability()
  )

  if drainPercent <= 0.0 then
    gvs.corruptionDrainLastAmount = 0.0
    return
  end

  local player = Game.GetPlayer()
  local currentHealth, maxHealth = getPlayerHealth()

  if not player or not currentHealth or not maxHealth then
    gvs.corruptionDrainLastAmount = 0.0
    return
  end

  local drainAmount = maxHealth * (drainPercent / 100.0)

  local targetHealth = math.max(
    1.0,
    currentHealth - drainAmount
  )

  local success = pcall(function()
    Game.GetStatPoolsSystem():RequestSettingStatPoolValue(
      player:GetEntityID(),
      gamedataStatPoolType.Health,
      targetHealth,
      nil,
      nil
    )
  end)

  if success then
    gvs.corruptionDrainLastAmount = drainAmount
  else
    gvs.corruptionDrainLastAmount = 0.0
  end
end

local function drawGvsHud()
  if not gvs.showHUD then
    return
  end

  local state = getState()

  if not state then
    return
  end

  local stability = state:GetStability()
  local voidEnergy = state:GetVoidEnergy()
  local maxVoidEnergy = state:GetMaxVoidEnergy()

  local vePercent = 0.0

  if maxVoidEnergy > 0.0 then
    vePercent = math.max(
      0.0,
      math.min(1.0, voidEnergy / maxVoidEnergy)
    )
  end

  local stabilityPercent = math.max(
    0.0,
    math.min(1.0, stability / 100.0)
  )

  local stateRed = 0.15
  local stateGreen = 0.90
  local stateBlue = 1.00

  if stability <= 5.0 then
    stateRed = 1.00
    stateGreen = 0.12
    stateBlue = 0.30
  elseif stability <= 15.0 then
    stateRed = 0.80
    stateGreen = 0.25
    stateBlue = 1.00
  end

  ImGui.SetNextWindowPos(
    45,
    185,
    ImGuiCond.Always
  )

  ImGui.SetNextWindowBgAlpha(0.64)

  local hudFlags =
    ImGuiWindowFlags.NoTitleBar +
    ImGuiWindowFlags.NoResize +
    ImGuiWindowFlags.NoMove +
    ImGuiWindowFlags.NoScrollbar +
    ImGuiWindowFlags.NoSavedSettings +
    ImGuiWindowFlags.AlwaysAutoResize

  if ImGui.Begin("GVS HUD##GVS", hudFlags) then

    ImGui.TextColored(
      stateRed,
      stateGreen,
      stateBlue,
      1.0,
      "GHOST VOID SYSTEM"
    )

    ImGui.Separator()

    ImGui.Text(string.format(
      "VE  %.0f / %.0f",
      voidEnergy,
      maxVoidEnergy
    ))

    ImGui.PushStyleColor(
      ImGuiCol.PlotHistogram,
      0.15,
      0.85,
      1.0,
      1.0
    )

    ImGui.ProgressBar(
      vePercent,
      190,
      7,
      ""
    )

    ImGui.PopStyleColor()

    ImGui.Text(string.format(
      "STABILITY  %.0f%%",
      stability
    ))

    ImGui.PushStyleColor(
      ImGuiCol.PlotHistogram,
      stateRed,
      stateGreen,
      stateBlue,
      1.0
    )

    ImGui.ProgressBar(
      stabilityPercent,
      190,
      7,
      ""
    )

    ImGui.PopStyleColor()

    local corruptionTier = getVoidCorruptionStatus(
      stability
    )

    ImGui.TextColored(
      stateRed,
      stateGreen,
      stateBlue,
      1.0,
      "VOID STATE: " .. corruptionTier
    )

    local drainPercent = getVoidHealthDrainPercent(
      stability
    )

    if drainPercent > 0.0 then
      local _, maxHealth = getPlayerHealth()

      if maxHealth then
        ImGui.TextColored(
          1.0,
          0.30,
          0.35,
          1.0,
          string.format(
            "DRAIN: %.2f HP/sec",
            maxHealth * (drainPercent / 100.0)
          )
        )
      end
    end

    ImGui.Separator()

    if stability <= 0.0 then
      ImGui.TextColored(
        1.0,
        0.15,
        0.25,
        1.0,
        "GHOST STEP: LOCKED"
      )
    elseif gvs.ghostStepCooldownRemaining > 0.0 then
      ImGui.Text(string.format(
        "GHOST STEP: %.1f sec",
        gvs.ghostStepCooldownRemaining
      ))
    elseif stability <= 15.0 then
      ImGui.TextColored(
        0.85,
        0.30,
        1.0,
        1.0,
        "GHOST STEP: CORRUPTED"
      )
    else
      ImGui.TextColored(
        0.20,
        1.0,
        0.75,
        1.0,
        "GHOST STEP: READY"
      )
    end

    if gvs.voidRecoveryAvailable then
      ImGui.TextColored(
        0.35,
        0.80,
        1.0,
        1.0,
        string.format(
          "RECOVERY: ANCHOR ACTIVE (%.0f VE)",
          gvs.voidRecoveryCost
        )
      )
    else
      ImGui.Text("RECOVERY: NO ANCHOR")
    end
  end

  if stability > 0.0
  and stability <= 5.0
  and not gvs.voidRecoveryAvailable then

  ImGui.Separator()

  ImGui.TextColored(
    1.0,
    0.12,
    0.25,
    1.0,
    "CRITICAL: NO VOID RECOVERY ANCHOR"
  )

  ImGui.TextColored(
    1.0,
    0.30,
    0.35,
    1.0,
    "ESTABLISH ANCHOR BEFORE COLLAPSE"
  )
end

  ImGui.End()
end

registerForEvent("onDraw", function()

  if gvs.corruptionDrainQueued then
    gvs.corruptionDrainQueued = false
    applyVoidCorruptionDrain()
  end

  drawGvsHud()

    if isVoidCollapseActive() then
    ImGui.SetNextWindowPos(
      720,
      105,
      ImGuiCond.Always
    )

    ImGui.SetNextWindowBgAlpha(0.82)

    local collapseFlags =
      ImGuiWindowFlags.NoTitleBar +
      ImGuiWindowFlags.NoResize +
      ImGuiWindowFlags.NoMove +
      ImGuiWindowFlags.NoScrollbar +
      ImGuiWindowFlags.NoSavedSettings +
      ImGuiWindowFlags.AlwaysAutoResize

    if ImGui.Begin(
      "GVS_VOID_COLLAPSE_ALERT##GVS",
      collapseFlags
    ) then

      ImGui.TextColored(
        1.0,
        0.08,
        0.20,
        1.0,
        "/// VOID COLLAPSE ///"
      )

      ImGui.Separator()

      ImGui.TextColored(
        1.0,
        0.25,
        0.30,
        1.0,
        "STABILITY SIGNAL: 0%"
      )

      ImGui.TextColored(
        1.0,
        0.25,
        0.30,
        1.0,
        "GHOST STEP: LOCKED"
      )

      if gvs.voidRecoveryAvailable then
        ImGui.TextColored(
          0.40,
          0.85,
          1.0,
          1.0,
          "VOID RECOVERY: ANCHOR AVAILABLE"
        )
      else
        ImGui.TextColored(
          1.0,
          0.35,
          0.35,
          1.0,
          "VOID RECOVERY: NO ANCHOR"
        )
      end

      ImGui.Separator()

      ImGui.TextColored(
        1.0,
        0.12,
        0.25,
        1.0,
        "THE VOID HAS CLAIMED THE SIGNAL"
      )
    end

    ImGui.End()
  end

  if gvs.phasePulseRemaining > 0 then
    local state = getState()
    local stability = 100.0

    if state then
      stability = state:GetStability()
    end

    local pulseStrength = gvs.phasePulseRemaining / gvs.phasePulseDuration
    local corruption = 1.0 - (stability / 100.0)

    local red = 0.10 + (0.55 * corruption)
    local green = 0.90 - (0.65 * corruption)
    local blue = 1.00
    local alpha = 0.35 + (0.45 * pulseStrength)

    ImGui.SetNextWindowPos(780, 150, ImGuiCond.Always)
    ImGui.SetNextWindowBgAlpha(alpha)

    if ImGui.Begin(
      "GVS_VOID_PHASE_PULSE##GVS",
      ImGuiWindowFlags.AlwaysAutoResize
    ) then
      ImGui.TextColored(
        red,
        green,
        blue,
        1.0,
        "/// VOID PHASE ///"
      )

      ImGui.Separator()

      local corruptionTier, corruptionMessage =
        getVoidCorruptionStatus(stability)

      ImGui.Text(corruptionMessage)

      ImGui.TextColored(
        red,
        green,
        blue,
        0.85,
        "VOID STATE: " .. corruptionTier
      )

      ImGui.TextColored(
        red,
        green,
        blue,
        0.85,
        string.format("STABILITY: %.0f%%", stability)
      )
    end

    ImGui.End()
  end

    if gvs.corruptionGlitchRemaining > 0 then
    local glitchState = getState()
    local glitchStability = 100.0

    if glitchState then
      glitchStability = glitchState:GetStability()
    end

    local glitchLevel = getVoidGlitchLevel(glitchStability)
    local glitchX = 120
    local glitchY = 260
    local glitchText = "/// OPTIC SIGNAL FRACTURE ///"

    if gvs.corruptionGlitchIndex == 2 then
      glitchX = 1220
      glitchY = 360
      glitchText = "[[ VOID SIGNAL LEAK ]]"
    elseif gvs.corruptionGlitchIndex == 3 then
      glitchX = 700
      glitchY = 690
      glitchText = "!! COGNITIVE DESYNC !!"
    end

    local glitchRed = 0.70
    local glitchGreen = 0.15
    local glitchBlue = 0.95

    if glitchLevel == 3 then
      glitchRed = 1.00
      glitchGreen = 0.05
      glitchBlue = 0.25
    end

    ImGui.SetNextWindowPos(
      glitchX,
      glitchY,
      ImGuiCond.Always
    )

    ImGui.SetNextWindowBgAlpha(0.20)

    if ImGui.Begin(
      "GVS_CORRUPTION_GLITCH##GVS",
      ImGuiWindowFlags.AlwaysAutoResize
    ) then
      ImGui.TextColored(
        glitchRed,
        glitchGreen,
        glitchBlue,
        1.0,
        glitchText
      )
    end

    ImGui.End()
  end

  if not gvs.showPanel then
    return
  end

  local state = getState()

  if ImGui.Begin("Ghost Void System##GVS") then
    ImGui.Text("Ghost Void Prototype 0.1")
    ImGui.Separator()

    if not state then
      ImGui.Text("GVS state system: NOT AVAILABLE")
      ImGui.Text("Load a save, then reopen the panel.")
    else
      local voidEnergy = state:GetVoidEnergy()
      local maxVoidEnergy = state:GetMaxVoidEnergy()
      local stability = state:GetStability()
      local voidAffinity = state:GetVoidAffinity()
      local maxVoidAffinity = state:GetMaxVoidAffinity()
      local voidPoints = state:GetVoidPoints()

      ImGui.Text("GVS state system: CONNECTED")
      ImGui.Separator()

      ImGui.Text(string.format(
        "Void Energy: %.0f / %.0f",
        voidEnergy,
        maxVoidEnergy
      ))

      ImGui.Text(string.format(
        "Stability: %.0f%%",
        stability
      ))

      local corruptionTier, corruptionMessage =
        getVoidCorruptionStatus(stability)

      ImGui.Text("VOID STATE: " .. corruptionTier)
      ImGui.Text(corruptionMessage)

      ImGui.Text(string.format(
        "Void Affinity: %d / %d",
        voidAffinity,
        maxVoidAffinity
      ))

      ImGui.Text(string.format(
        "Void Points: %d",
        voidPoints
      ))

      local currentHealth, maxHealth, healthPercent = getPlayerHealth()

      if currentHealth and maxHealth and healthPercent then
        ImGui.Text(string.format(
          "Health: %.2f / %.2f (%.1f%%)",
          currentHealth,
          maxHealth,
          healthPercent
       ))
     else
      ImGui.Text("Health: unavailable")
    end

    local currentDrainPercent = getVoidHealthDrainPercent(
      stability
    )

    if currentDrainPercent > 0.0 then
      ImGui.Text(string.format(
        "VOID DRAIN: %.2f HP/sec (%.0f%% max Health)",
        maxHealth * (currentDrainPercent / 100.0),
        currentDrainPercent
     ))
   else
     ImGui.Text("VOID DRAIN: inactive")
  end


  ImGui.Text(string.format(
    "Drain timer: %.2f | Queued: %s | Last tick: %.2f HP",
    gvs.corruptionDrainTimer,
    tostring(gvs.corruptionDrainQueued),
    gvs.corruptionDrainLastAmount
   ))  

      ImGui.Separator()
      ImGui.Text("Debug Controls")

      ImGui.Text(string.format(
        "VE Regeneration: %.0f VE/sec",
        gvs.voidEnergyRegenPerSecond
      ))

      ImGui.Text(string.format(
        "Stability Recovery: %.2f%%/sec out of combat",
        gvs.stabilityRegenPerSecond
      ))

      local liveCombat = getLiveCombatState()

      if liveCombat == nil then
        ImGui.Text("Live Combat State: UNAVAILABLE")
      elseif liveCombat then
        ImGui.Text("Live Combat State: IN COMBAT")
      else
        ImGui.Text("Live Combat State: OUT OF COMBAT")
      end

      local spatialQueries = getSpatialQuerySystem()

      if spatialQueries then
        ImGui.Text("Ghost Step Risk: UNBOUNDED PHASE")
        ImGui.Text("Destination checks: disabled by design")
        ImGui.Text("Warning: terrain, boundaries, and Void falls remain possible")
      else
        ImGui.Text("Ghost Step Safety: spatial queries unavailable")
      end

      ImGui.Separator()
      ImGui.Text("GVS Coordinate Diagnostic")

      local player = Game.GetPlayer()

      if not player then
        ImGui.Text("Coordinates: player unavailable")
      else
        local success, playerPosition = pcall(function()
          return player:GetWorldPosition()
        end)

        if not success or not playerPosition then
          ImGui.Text("Coordinates: position read failed")
        else
          ImGui.Text(string.format(
            "Current: X %.2f | Y %.2f | Z %.2f",
            playerPosition.x,
            playerPosition.y,
            playerPosition.z
          ))

          local forward = player:GetWorldForward()
          local ghostStepRange = getGhostStepDistance()

          ImGui.Text(string.format(
            "Phase target: X %.2f | Y %.2f | Z %.2f",
            playerPosition.x + (forward.x * ghostStepRange),
            playerPosition.y + (forward.y * ghostStepRange),
            playerPosition.z
          ))
        end
      end      

      if ImGui.Button("Spend 25 VE") then
        addVoidEnergy(-25)
      end

      ImGui.SameLine()

      if ImGui.Button("Restore 25 VE") then
        addVoidEnergy(25)
      end

      if ImGui.Button("Spend 3% Stability") then
        addStability(-3)
      end

      ImGui.SameLine()

      if ImGui.Button("Restore 3% Stability") then
        addStability(3)
      end

      if ImGui.Button("Gain 1 Void Affinity") then
        addVoidAffinity(1)
      end

      ImGui.SameLine()

      if ImGui.Button("Lose 1 Void Affinity") then
        addVoidAffinity(-1)
      end

      if ImGui.Button("Gain 1 Void Point") then
        state:AddVoidPoints(1)
      end


      if ImGui.Button("Reset Prototype Values") then
        state:SetVoidEnergy(100.0)
        state:SetStability(100.0)
        state:SetVoidAffinity(1)
        state:SetVoidPoints(0)
      end

      ImGui.Separator()
      ImGui.Text("GHOST STEP")
      ImGui.Text("Combat / Martial — Void Mobility")
      ImGui.Text("Spatial stride with residual Void echo")

      local ghostStepRange = getGhostStepDistance()
      local ghostStepVeCost = getGhostStepCost()
      local ghostStepCooldown = getGhostStepCooldown()
      local ghostStepCost = gvs.ghostStepStabilityCost

      if stability <= 15.0 then
        ghostStepCost = gvs.ghostStepCorruptionStabilityCost
      end

      ImGui.Text(string.format(
        "Cost: %.0f VE | Stability: -%.0f%% | Range: %.0f m",
        ghostStepVeCost,
        ghostStepCost,
        ghostStepRange
      ))

      ImGui.Text(string.format(
        "Cooldown: %.1f sec",
        ghostStepCooldown
      ))

      ImGui.Separator()
      ImGui.Text("Ghost Step Upgrades")

      local phaseReachRank = state:GetGhostStepRangeRank()

      if phaseReachRank >= 1 then
        ImGui.Text("Phase Reach I: UNLOCKED (5 m range)")
      else
        ImGui.Text("Phase Reach I: 1 VP | Requires Affinity 2")

        if ImGui.Button("Unlock Phase Reach I") then
          tryBuyGhostStepRange()
        end
      end

      local phaseEfficiencyRank =
        state:GetGhostStepEfficiencyRank()

      if phaseEfficiencyRank >= 1 then
        ImGui.Text(
          "Phase Efficiency I: UNLOCKED (30 VE cost)"
        )
      else
        ImGui.Text(
          "Phase Efficiency I: 1 VP | Requires Affinity 3"
       )

       if ImGui.Button("Unlock Phase Efficiency I") then
         tryBuyGhostStepEfficiency()
      end
    end

    local phaseControlRank =
      state:GetGhostStepControlRank()

    if phaseControlRank >= 1 then
      ImGui.Text(
        "Phase Control I: UNLOCKED (2.0 sec cooldown)"
      )
    else
      ImGui.Text(
        "Phase Control I: 2 VP | Requires Affinity 4"
      )

      if ImGui.Button("Unlock Phase Control I") then
        tryBuyGhostStepCooldown()
      end
    end

      if stability <= 0.0 then
        ImGui.Text("Status: LOCKED — VOID COLLAPSE")
      elseif stability <= 5.0 then
            ImGui.Text("Status: CRITICAL — corrupted phase signature")
      elseif stability <= 15.0 then
            ImGui.Text("Status: CORRUPTED — increased Stability cost")
      else
        ImGui.Text("Status: READY")
      end

      if stability > 0.0 then
        if ImGui.Button(string.format(
          "Activate Ghost Step (%.0f VE, %.0f m)",
          ghostStepVeCost,
          ghostStepRange
        )) then
          tryGhostStep()
        end
      end

      if gvs.voidRecoveryAvailable then
        ImGui.Text(string.format(
        "Void Recovery Anchor: ACTIVE (%.0f VE)",
        gvs.voidRecoveryCost
      ))

      if ImGui.Button("VOID RECOVERY — Return to Anchor") then
        tryVoidRecovery()
      end
    else
      ImGui.Text("Void Recovery Anchor: unavailable")
    end

    ImGui.Text(gvs.voidRecoveryMessage)

      ImGui.Text(gvs.ghostStepMessage)

      if gvs.ghostStepCooldownRemaining > 0 then
        ImGui.Text(string.format(
          "Cooldown: %.1f sec",
          gvs.ghostStepCooldownRemaining
        ))
      else
        ImGui.Text("Cooldown: ready")
      end
    end
  end

  ImGui.End()
end)
