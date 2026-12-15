local addonName, FC = ...
local module = {}
FC.modules[#FC.modules + 1] = module
local button
local function finite(value) return FC:IsPublic(value) and type(value) == "number" and value == value and value > -math.huge and value < math.huge end
local function combat() return InCombatLockdown and InCombatLockdown() == true end
function FC:GetMinimapSettings()
    if not self.db then return end
    if type(self.db.minimap) ~= "table" then
        if self.db.minimap ~= nil and self.db.minimapLegacyV1 == nil then self.db.minimapLegacyV1 = self.db.minimap end
        self.db.minimap = {}
    end
    local db = self.db.minimap
    if type(db.hide) ~= "boolean" then
        if type(self.db.showMinimapButton) == "boolean" then db.hide = not self.db.showMinimapButton else db.hide = true end
    end
    local shape = type(db.shape) == "string" and db.shape:upper() or (type(self.db.minimapButtonShape) == "string" and self.db.minimapButtonShape:upper())
    db.shape = (shape == "ROUND" or shape == "SQUARE") and shape or "SQUARE"
    if not finite(db.minimapPos) then db.minimapPos = finite(db.angle) and db.angle or (finite(self.db.minimapAngle) and self.db.minimapAngle or 225) end
    db.minimapPos = db.minimapPos % 360
    return db
end
-- Geometry reference: installed Dejunk/libs/LibDBIcon-1.0.lua, updatePosition.
-- Each quadrant chooses the elliptical rim or the library's clamped corner curve.
local minimapShapes = {
    ROUND={true,true,true,true}, SQUARE={false,false,false,false},
    ["CORNER-TOPLEFT"]={false,false,false,true}, ["CORNER-TOPRIGHT"]={false,false,true,false},
    ["CORNER-BOTTOMLEFT"]={false,true,false,false}, ["CORNER-BOTTOMRIGHT"]={true,false,false,false},
    ["SIDE-LEFT"]={false,true,false,true}, ["SIDE-RIGHT"]={true,false,true,false},
    ["SIDE-TOP"]={false,false,true,true}, ["SIDE-BOTTOM"]={true,true,false,false},
    ["TRICORNER-TOPLEFT"]={false,true,true,true}, ["TRICORNER-TOPRIGHT"]={true,false,true,true},
    ["TRICORNER-BOTTOMLEFT"]={true,true,false,true}, ["TRICORNER-BOTTOMRIGHT"]={true,true,true,false},
}
local function rimRadius()
    if LibStub then
        local ok, lib = pcall(function() return LibStub("LibDBIcon-1.0", true) end)
        if ok and type(lib)=="table" and finite(lib.radius) and lib.radius>=0 then return lib.radius end
    end
    return 5
end
function FC:PositionMinimapLauncher()
    local db = self:GetMinimapSettings()
    if not button or not db or not Minimap then return end
    local w, h = Minimap:GetWidth(), Minimap:GetHeight()
    w, h = finite(w) and w > 0 and w or 140, finite(h) and h > 0 and h or 140
    local angle = db.minimapPos * math.pi / 180
    local x, y = math.cos(angle), math.sin(angle)
    local mapShape = "ROUND"
    if type(GetMinimapShape) == "function" then
        local ok, value = pcall(GetMinimapShape)
        if ok and self:IsPublic(value) and type(value) == "string" then mapShape = value end
    end
    local quadrant = 1
    if x < 0 then quadrant = quadrant + 1 end
    if y > 0 then quadrant = quadrant + 2 end
    local shape = minimapShapes[mapShape] or minimapShapes.ROUND
    local radius = rimRadius()
    w, h = w/2 + radius, h/2 + radius
    if shape[quadrant] then x, y = x*w, y*h
    else
        x = math.max(-w, math.min(x*(math.sqrt(2*w*w)-10), w))
        y = math.max(-h, math.min(y*(math.sqrt(2*h*h)-10), h))
    end
    -- Center-to-center anchors match LibDBIcon; artwork shape never changes placement.
    button:ClearAllPoints(); button:SetPoint("CENTER", Minimap, "CENTER", x, y)
end
local function cursor(frame)
    if type(GetCursorPosition) ~= "function" then return end
    local x, y = GetCursorPosition()
    local scale = frame:GetEffectiveScale()
    local cx, cy = frame:GetCenter()
    if not finite(x) or not finite(y) or not finite(scale) or scale <= 0 or not finite(cx) or not finite(cy) then return end
    return x / scale - cx, y / scale - cy
end
local function angleOf(x, y)
    if math.atan2 then return math.atan2(y, x) * 180 / math.pi end
    if x > 0 then return math.atan(y / x) * 180 / math.pi end
    if x < 0 then return math.atan(y / x) * 180 / math.pi + (y >= 0 and 180 or -180) end
    return y >= 0 and 90 or -90
end
function FC:ApplyMinimapLauncher()
    local db = self:GetMinimapSettings()
    if not button or not db then return end
    local round = db.shape == "ROUND"
    button.launcherShape = db.shape
    button.icon:SetSize(20, 20)
    if button.mask then
        if round and not button.maskApplied then button.icon:AddMaskTexture(button.mask); button.highlight:AddMaskTexture(button.mask); button.maskApplied = true
        elseif not round and button.maskApplied then button.icon:RemoveMaskTexture(button.mask); button.highlight:RemoveMaskTexture(button.mask); button.maskApplied = false end
    end
    button:SetHitRectInsets(round and 1 or 0, round and 1 or 0, round and 1 or 0, round and 1 or 0)
    button:SetAlpha(combat() and 0.5 or 1)
    if db.hide then button.pressed, button.dragging = false, false; button:SetScript("OnUpdate", nil); button:Hide() else button:Show() end
    self:PositionMinimapLauncher()
end
function FC:SetMinimapVisible(visible)
    local db = self:GetMinimapSettings(); if not db then return end
    db.hide = visible ~= true; self:ApplyMinimapLauncher()
    if self.RefreshMinimapSettings then self:RefreshMinimapSettings() end
end
function FC:SetMinimapShape(shape)
    if shape ~= "SQUARE" and shape ~= "ROUND" then return false end
    local db = self:GetMinimapSettings(); if not db then return false end
    db.shape = shape; self:ApplyMinimapLauncher()
    if self.RefreshMinimapSettings then self:RefreshMinimapSettings() end
    return true
end
function FC:BuildMinimapSettings(panel, text)
    local show = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    show:SetPoint("TOPLEFT", 12, -8); show:SetSize(24, 24)
    local label = show:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    label:SetPoint("LEFT", show, "RIGHT", 8, 0); label:SetText("Show minimap button")
    show:SetScript("OnClick", function(self) FC:SetMinimapVisible(self:GetChecked() == true) end)
    text("Minimap button shape", "GameFontNormal", 12, -40, 440)
    local shape = self:CreateInlineDropdown(panel, 12, -64, 220, {{key="SQUARE",label="Square"},{key="ROUND",label="Round"}}, function(value) FC:SetMinimapShape(value) end)
    text("Click the icon to open CommunicationTools. Use ordinary left-button drag to move it around the minimap rim. Visibility, position and shape are saved. New launchers start hidden.", "GameFontHighlightSmall", 12, -112, 440)
    text("Square is the default. Round crops the icon when mask APIs are available. Both shapes are frameless and independent of the map shape. Clicks and dragging pause during combat.", "GameFontHighlightSmall", 12, -200, 440)
    self.minimapControls = {show = show, shape = shape}
    function FC:RefreshMinimapSettings()
        local db = self:GetMinimapSettings(); if not db then return end
        show:SetChecked(not db.hide); shape:SetSelected(db.shape)
    end
    self:RefreshMinimapSettings()
    return 280
end
function module:Initialize()
    FC:GetMinimapSettings()
    if not Minimap then return end
    button = CreateFrame("Button", addonName .. "MinimapLauncher", Minimap)
    button:SetSize(30, 30); button:EnableMouse(true); button:SetMovable(true); button:SetFrameStrata("MEDIUM")
    local parentLevel = type(Minimap.GetFrameLevel) == "function" and Minimap:GetFrameLevel() or 0
    button:SetFrameLevel(finite(parentLevel) and math.max(8, parentLevel + 2) or 8); button:SetClampedToScreen(true)
    button.icon = button:CreateTexture(nil, "ARTWORK"); button.icon:SetPoint("CENTER"); button.icon:SetTexture("Interface\\AddOns\\" .. addonName .. "\\Media\\RadioLogo.tga")
    button.highlight = button:CreateTexture(nil, "HIGHLIGHT"); button.highlight:SetAllPoints(button.icon); button.highlight:SetColorTexture(1, 1, 1, 0.18)
    if type(button.CreateMaskTexture) == "function" and type(button.icon.AddMaskTexture) == "function" and type(button.icon.RemoveMaskTexture) == "function" and type(button.highlight.AddMaskTexture) == "function" and type(button.highlight.RemoveMaskTexture) == "function" then
        button.mask = button:CreateMaskTexture(nil, "ARTWORK")
        if button.mask then button.mask:SetAllPoints(button.icon); button.mask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE") end
    end
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp"); button:RegisterForDrag("LeftButton")
    local function stop(self)
        self.pressed, self.dragging = false, false
        self:SetScript("OnUpdate", nil)
    end
    local function follow(self, final)
        if combat() then stop(self); return end
        if not final and type(IsMouseButtonDown) == "function" then
            local down = IsMouseButtonDown("LeftButton")
            if FC:IsPublic(down) and down == false then stop(self); return end
        end
        if not self.dragging then
            if not self.pressed or not finite(self.pressX) or not finite(self.pressY) or type(GetCursorPosition) ~= "function" then return end
            local x, y = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            if not finite(x) or not finite(y) or not finite(scale) or scale <= 0 then return end
            if (x-self.pressX)^2 + (y-self.pressY)^2 < (4*scale)^2 then return end
            self.dragging, self.suppressClick = true, true
        end
        local x, y = cursor(Minimap)
        local w, h = Minimap:GetWidth(), Minimap:GetHeight()
        if x and (x ~= 0 or y ~= 0) and finite(w) and finite(h) and w > 0 and h > 0 then
            FC:GetMinimapSettings().minimapPos = angleOf(x, y) % 360
            FC:PositionMinimapLauncher()
        end
    end
    button:SetScript("OnMouseDown", function(self, mouseButton)
        if combat() then return end
        self.suppressClick = false
        if mouseButton ~= "LeftButton" then return end
        self.pressed, self.dragging = true, false
        if type(GetCursorPosition) == "function" then self.pressX, self.pressY = GetCursorPosition() end
        self:SetScript("OnUpdate", function(widget) follow(widget, false) end)
    end)
    button:SetScript("OnDragStart", function(self)
        if combat() then return end
        self.pressed, self.dragging, self.suppressClick = true, true, true
        self:SetScript("OnUpdate", function(widget) follow(widget, false) end)
        follow(self, true)
    end)
    local function finish(self)
        if self.pressed or self.dragging then follow(self, true) end
        stop(self)
    end
    button:SetScript("OnMouseUp", function(self, mouseButton) if mouseButton == "LeftButton" then finish(self) end end)
    button:SetScript("OnDragStop", finish)
    button:SetScript("OnHide", stop)
    button:SetScript("OnClick", function(self)
        if self.dragging or self.suppressClick or combat() then return end
        if FC:GetMinimapSettings().shape == "ROUND" then local x, y = cursor(self); if x and x*x + y*y > 15*15 then return end end
        FC:OpenSettings()
    end)
    button:SetScript("OnEnter", function(self)
        if GameTooltip then GameTooltip:SetOwner(self, "ANCHOR_LEFT"); GameTooltip:SetText("CommunicationTools Classic"); GameTooltip:AddLine("Click: Settings | Drag: move", 1, 1, 1); GameTooltip:Show() end
    end)
    button:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    button:RegisterEvent("PLAYER_REGEN_DISABLED"); button:RegisterEvent("PLAYER_REGEN_ENABLED"); button:RegisterEvent("PLAYER_ENTERING_WORLD")
    button:SetScript("OnEvent", function() if combat() then stop(button) end; FC:ApplyMinimapLauncher() end)
    if type(Minimap.HookScript) == "function" then Minimap:HookScript("OnSizeChanged", function() FC:PositionMinimapLauncher() end) end
    FC.minimapLauncher = button
    FC:ApplyMinimapLauncher()
end
