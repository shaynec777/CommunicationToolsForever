local addonName, FC = ...
FC.ui = {actionHeight = 24, headerHeight = 28, inset = 12, gap = 8, rowHeight = 24}
function FC:StyleAction(button)
    if button.communicationStyled == true then return end
    button.communicationStyled = true
    button:SetHeight(24)
    button:SetNormalFontObject("GameFontNormal")
    button:SetHighlightFontObject("GameFontHighlight")
    button:SetDisabledFontObject("GameFontDisable")
    button:HookScript("OnEnter", function(self)
        if GameTooltip then GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText(self.tooltipText or self:GetText() or ""); GameTooltip:Show() end
    end)
    button:HookScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
end
function FC:StyleText(region, heading, disabled)
    local color = disabled and GRAY_FONT_COLOR or (heading and NORMAL_FONT_COLOR or HIGHLIGHT_FONT_COLOR)
    if color then region:SetTextColor(color.r, color.g, color.b) end
end
function FC:SetActionSelected(button, selected)
    button.selected = selected == true
    if selected then button:LockHighlight() else button:UnlockHighlight() end
end
function FC:CreateRadio(parent, caption, x, y, width, callback)
    local radio = CreateFrame("CheckButton", nil, parent, "UIRadioButtonTemplate")
    radio:SetPoint("TOPLEFT", x, y); radio:SetSize(24, 24)
    local text = radio:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    text:SetPoint("LEFT", radio, "RIGHT", 8, 0); text:SetWidth(width or 360); text:SetJustifyH("LEFT"); text:SetText(caption)
    radio:SetScript("OnClick", callback)
    return radio
end
function FC:CreateSearch(parent, x, y, width, changed)
    local label = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    label:SetPoint("TOPLEFT", x, y - 5); label:SetText("Search")
    local input = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
    input:SetPoint("TOPLEFT", x + 52, y); input:SetSize(width - 52, 24); input:SetAutoFocus(false); input:SetMaxBytes(160)
    input:SetScript("OnTextChanged", function(self) changed((self:GetText() or ""):lower()) end)
    input:SetScript("OnEscapePressed", function(self) self:SetText(""); self:ClearFocus() end)
    return input
end
function FC:FilterNamedEntries(entries, query)
    if not query or query == "" then return entries end
    local result = {}
    for _, entry in ipairs(entries) do
        local label = type(entry) == "table" and ((entry.name or entry.guild or "") .. " " .. (entry.guid or "")) or entry
        if type(label) == "string" and label:lower():find(query, 1, true) then result[#result + 1] = entry end
    end
    return result
end
function FC:ConfirmAction(title, detail, accept, cancel, action)
    local controls = self.confirmation
    if controls then controls.root:Hide() end
    if not controls then
        local root = CreateFrame("Frame", addonName .. "Confirmation", UIParent, "BackdropTemplate")
        root:SetSize(480, 280); root:SetPoint("CENTER"); root:SetFrameStrata("FULLSCREEN_DIALOG"); root:SetClampedToScreen(true); root:EnableMouse(true)
        if self.StyleWindow then self:StyleWindow(root) end
        if UISpecialFrames then UISpecialFrames[#UISpecialFrames + 1] = addonName .. "Confirmation" end
        local heading = root:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
        heading:SetPoint("TOPLEFT", 12, -12); heading:SetWidth(424); heading:SetHeight(28); heading:SetWordWrap(false); heading:SetJustifyH("LEFT")
        local body = root:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        body:SetPoint("TOPLEFT", 12, -52); body:SetWidth(456); body:SetHeight(180); body:SetJustifyH("LEFT")
        local close = CreateFrame("Button", nil, root, "UIPanelCloseButton"); close:SetPoint("TOPRIGHT", -4, -4)
        local yes = CreateFrame("Button", nil, root, "UIPanelButtonTemplate"); yes:SetSize(120, 24); yes:SetPoint("BOTTOMRIGHT", -12, 12); self:StyleAction(yes)
        local no = CreateFrame("Button", nil, root, "UIPanelButtonTemplate"); no:SetSize(120, 24); no:SetPoint("RIGHT", yes, "LEFT", -8, 0); no:SetText("Cancel"); self:StyleAction(no)
        controls = {root = root, accept = yes, cancel = no, close = close, title = heading, detail = body}
        self.confirmation = controls
    end
    controls.title:SetText(title); controls.detail:SetText(detail); controls.accept:SetText(action or "Delete")
    local complete = false
    controls.root:SetScript("OnHide", function() if not complete then complete = true; if cancel then cancel() end end end)
    controls.accept:SetScript("OnClick", function() if complete then return end; complete = true; controls.root:Hide(); accept() end)
    controls.cancel:SetScript("OnClick", function() controls.root:Hide() end)
    controls.close:SetScript("OnClick", function() controls.root:Hide() end)
    controls.root:Show()
    return controls.root
end

-- Compact anchored single-choice menu; deliberately not a red action or modal.
function FC:CreateInlineDropdown(parent, x, y, width, choices, changed)
    local face = CreateFrame("Button", nil, parent, "BackdropTemplate")
    face:SetPoint("TOPLEFT", x, y); face:SetSize(width, 24)
    face:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 8})
    face:SetBackdropColor(0.055, 0.055, 0.055, 1); face:SetBackdropBorderColor(0.4, 0.4, 0.4, 1)
    local value = face:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    value:SetPoint("LEFT", 8, 0); value:SetWidth(width-34); value:SetJustifyH("LEFT")
    local arrow = face:CreateTexture(nil, "ARTWORK"); arrow:SetSize(16,16); arrow:SetPoint("RIGHT",-6,0); arrow:SetTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up")
    local dismiss = CreateFrame("Button", nil, UIParent)
    dismiss:SetAllPoints(UIParent); dismiss:SetFrameStrata("FULLSCREEN_DIALOG"); dismiss:SetFrameLevel(1); dismiss:EnableMouse(true); dismiss:RegisterForClicks("LeftButtonUp","RightButtonUp"); dismiss:Hide()
    self.inlineDropdownCount = (self.inlineDropdownCount or 0) + 1
    local menuName = addonName .. "InlineMenu" .. self.inlineDropdownCount
    -- A scroll child clips descendant popups and can intercept their clicks.
    -- Anchor to the face, but keep the popup outside the scrolling hierarchy.
    local menu = CreateFrame("Frame", menuName, UIParent, "BackdropTemplate")
    menu:SetPoint("TOPLEFT", face, "BOTTOMLEFT", 0, -2); menu:SetSize(width, 8 + #choices*24)
    menu:SetFrameStrata("FULLSCREEN_DIALOG"); menu:SetFrameLevel(2); menu:EnableMouse(true)
    menu:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 8})
    menu:SetBackdropColor(0.055,0.055,0.055,1); menu:SetBackdropBorderColor(0.4,0.4,0.4,1); menu:Hide()
    if type(menu.EnableKeyboard) ~= "function" or type(menu.SetPropagateKeyboardInput) ~= "function" then
        if UISpecialFrames then UISpecialFrames[#UISpecialFrames+1] = menuName end
    end
    face.menu, face.dismiss, face.rows, face.value = menu, dismiss, {}, value
    face.popupOpen = false
    function face:Close() menu:Hide(); dismiss:Hide(); if type(menu.EnableKeyboard)=="function" then menu:EnableKeyboard(false) end; self.popupOpen=false; if FC.openDropdown==self then FC.openDropdown=nil end end
    function face:SetSelected(key)
        self.selectedKey=key
        for i,choice in ipairs(choices) do self.rows[i].radio:SetChecked(choice.key==key); if choice.key==key then value:SetText(choice.label) end end
    end
    function face:Open()
        if FC.openDropdown and FC.openDropdown~=self then FC.openDropdown:Close() end
        if type(self.GetEffectiveScale)=="function" and type(UIParent.GetEffectiveScale)=="function" then
            local scale, parentScale = self:GetEffectiveScale(), UIParent:GetEffectiveScale()
            if type(scale)=="number" and type(parentScale)=="number" and parentScale>0 then menu:SetScale(scale/parentScale) end
        end
        self.popupOpen=true; FC.openDropdown=self
        if type(menu.EnableKeyboard)=="function" and type(menu.SetPropagateKeyboardInput)=="function" and not (InCombatLockdown and InCombatLockdown()) then menu:EnableKeyboard(true); menu:SetPropagateKeyboardInput(true) end
        dismiss:Show(); menu:Show()
    end
    for i,choice in ipairs(choices) do
        local row=CreateFrame("Button",nil,menu); row:SetSize(width-8,24); row:SetPoint("TOPLEFT",4,-4-(i-1)*24)
        local radio=CreateFrame("CheckButton",nil,row,"UIRadioButtonTemplate"); radio:SetSize(24,24); radio:SetPoint("LEFT",0,0)
        local caption=row:CreateFontString(nil,"ARTWORK","GameFontHighlight"); caption:SetPoint("LEFT",32,0); caption:SetText(choice.label)
        local hover=row:CreateTexture(nil,"BACKGROUND"); hover:SetAllPoints(row); hover:SetColorTexture(1,0.82,0,0.15); hover:Hide()
        local function enter() hover:Show(); FC:StyleText(caption,true) end
        local function leave() hover:Hide(); FC:StyleText(caption,false) end
        row:SetScript("OnEnter",enter); row:SetScript("OnLeave",leave); radio:SetScript("OnEnter",enter); radio:SetScript("OnLeave",leave)
        local key=choice.key
        local function choose() face:Close(); changed(key) end
        row:SetScript("OnClick",choose); radio:SetScript("OnClick",choose)
        face.rows[i]={button=row,radio=radio,label=caption,hover=hover}
    end
    face:SetScript("OnClick",function(self) if self.popupOpen then self:Close() else self:Open() end end)
    face:SetScript("OnHide",function(self) self:Close() end)
    dismiss:SetScript("OnClick",function() face:Close() end)
    if type(menu.EnableKeyboard)=="function" and type(menu.SetPropagateKeyboardInput)=="function" then
        menu:SetScript("OnKeyDown",function(self,key)
            if InCombatLockdown and InCombatLockdown() then face:Close(); return end
            if key=="ESCAPE" then self:SetPropagateKeyboardInput(false); face:Close() else self:SetPropagateKeyboardInput(true) end
        end)
    end
    menu:SetScript("OnHide",function() dismiss:Hide(); face.popupOpen=false; if FC.openDropdown==face then FC.openDropdown=nil end end)
    menu:RegisterEvent("PLAYER_REGEN_DISABLED")
    menu:SetScript("OnEvent",function() face:Close() end)
    return face
end
