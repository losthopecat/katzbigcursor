-- katzbigcursor: a slider for the cursor size, for the 1.12 client.
-- An addon can't resize the cursor by itself. bigcursor.dll (WeirdUtils) does
-- that and adds SetCursorScale/GetCursorScale, which this addon controls.

local MIN, MAX, STEP = 1, 4, 0.1
local DEFAULT_SCALE = 2
local DEFAULT_ANGLE = 200

local window, slider, status
local syncing = false     -- true while the addon itself moves the slider
local refresher = CreateFrame("Frame")
refresher:Hide()

local function Print(text)
  DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99katzbigcursor:|r " .. text)
end

local function HasDLL()
  return type(SetCursorScale) == "function"
end

local function Round(value)
  value = math.floor(value / STEP + 0.5) * STEP
  return math.max(MIN, math.min(MAX, value))
end

-- The DLL resizes the cursor only when its picture changes, so swap to the
-- inspect cursor for one frame and back.
local function RefreshCursor()
  if CursorHasItem() then return end
  ShowInspectCursor()
  refresher:Show()
end

refresher:SetScript("OnUpdate", function()
  refresher:Hide()
  ResetCursor()
end)

local function UpdateWindow()
  if not window then return end
  syncing = true
  slider:SetValue(BigCursorDB.scale)
  syncing = false
  getglobal("BigCursorSliderText"):SetText(
    string.format("Cursor size: %.1fx", BigCursorDB.scale))

  local ok, hardware = pcall(GetCVar, "gxCursor")
  if not HasDLL() then
    status:SetText("|cffff4040bigcursor.dll is not loaded, so the slider does nothing yet. See README.md.|r")
  elseif ok and hardware == "0" then
    status:SetText("|cffffd100Turn on Hardware Cursor in Video Options for this to work.|r")
  else
    status:SetText("1.0x is the normal size.")
  end
end

local function SetScale(value)
  BigCursorDB.scale = Round(value)
  if HasDLL() then
    SetCursorScale(BigCursorDB.scale)
    RefreshCursor()
  end
  UpdateWindow()
end

local function CreateWindow()
  window = CreateFrame("Frame", "BigCursorWindow", UIParent)
  window:Hide()
  window:SetWidth(280)
  window:SetHeight(170)
  window:SetFrameStrata("DIALOG")
  window:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
  window:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 },
  })
  window:EnableMouse(true)
  window:SetMovable(true)
  window:SetClampedToScreen(true)
  window:RegisterForDrag("LeftButton")
  window:SetScript("OnDragStart", function() window:StartMoving() end)
  window:SetScript("OnDragStop", function() window:StopMovingOrSizing() end)
  table.insert(UISpecialFrames, "BigCursorWindow") -- Escape closes it

  local title = window:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  title:SetPoint("TOP", window, "TOP", 0, -18)
  title:SetText("katzbigcursor")
  local close = CreateFrame("Button", nil, window, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", window, "TOPRIGHT", -6, -6)
  close:SetScript("OnClick", function() window:Hide() end)

  slider = CreateFrame("Slider", "BigCursorSlider", window, "OptionsSliderTemplate")
  slider:SetWidth(220)
  slider:SetPoint("TOP", window, "TOP", 0, -65)
  syncing = true
  slider:SetMinMaxValues(MIN, MAX)
  slider:SetValueStep(STEP)
  syncing = false
  getglobal("BigCursorSliderLow"):SetText("1x")
  getglobal("BigCursorSliderHigh"):SetText("4x")
  slider:SetScript("OnValueChanged", function()
    if syncing then return end
    local value = Round(slider:GetValue())
    if value ~= BigCursorDB.scale then SetScale(value) end
  end)

  status = window:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  status:SetWidth(230)
  status:SetPoint("TOP", slider, "BOTTOM", 0, -24)
end

local function ToggleWindow()
  if not window then CreateWindow() end
  if window:IsShown() then
    window:Hide()
  else
    UpdateWindow()
    window:Show()
  end
end

local function CreateMinimapButton()
  local button = CreateFrame("Button", "BigCursorMinimapButton", Minimap)
  button:SetWidth(31)
  button:SetHeight(31)
  button:SetFrameStrata("MEDIUM")
  button:SetFrameLevel(8)
  button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

  local icon = button:CreateTexture(nil, "BACKGROUND")
  icon:SetTexture("Interface\\Cursor\\Point")
  icon:SetWidth(18)
  icon:SetHeight(18)
  icon:SetPoint("TOPLEFT", button, "TOPLEFT", 8, -7)
  local border = button:CreateTexture(nil, "OVERLAY")
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  border:SetWidth(53)
  border:SetHeight(53)
  border:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)

  local function Place()
    local angle = math.rad(BigCursorDB.angle)
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER",
      80 * math.cos(angle), 80 * math.sin(angle))
  end
  local function FollowMouse()
    local x, y = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    local centerX, centerY = Minimap:GetCenter()
    BigCursorDB.angle = math.deg(math.atan2(y / scale - centerY, x / scale - centerX))
    Place()
  end

  button:RegisterForDrag("LeftButton")
  button:SetScript("OnDragStart", function() button:SetScript("OnUpdate", FollowMouse) end)
  button:SetScript("OnDragStop", function() button:SetScript("OnUpdate", nil) end)
  button:SetScript("OnClick", ToggleWindow)
  button:SetScript("OnEnter", function()
    GameTooltip:SetOwner(button, "ANCHOR_LEFT")
    GameTooltip:SetText("katzbigcursor")
    GameTooltip:AddLine("Click to change the cursor size. Drag to move.", 1, 1, 1)
    GameTooltip:Show()
  end)
  button:SetScript("OnLeave", function() GameTooltip:Hide() end)
  Place()
end

SLASH_BIGCURSOR1 = "/bigcursor"
SlashCmdList["BIGCURSOR"] = function(text)
  local value = tonumber(text)
  if value then
    SetScale(value)
    if HasDLL() then
      Print(string.format("size set to %.1fx.", BigCursorDB.scale))
    else
      Print("bigcursor.dll is not loaded, so the size can't change yet. See README.md.")
    end
  else
    ToggleWindow()
  end
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("VARIABLES_LOADED")
loader:RegisterEvent("PLAYER_ENTERING_WORLD")
loader:SetScript("OnEvent", function()
  if event == "VARIABLES_LOADED" then
    BigCursorDB = BigCursorDB or {}
    BigCursorDB.scale = Round(tonumber(BigCursorDB.scale) or DEFAULT_SCALE)
    BigCursorDB.angle = tonumber(BigCursorDB.angle) or DEFAULT_ANGLE
    CreateMinimapButton()
  else
    loader:UnregisterEvent("PLAYER_ENTERING_WORLD")
    SetScale(BigCursorDB.scale)
    if not HasDLL() then
      Print("bigcursor.dll is not loaded, so the cursor stays normal size. See README.md.")
    end
  end
end)
