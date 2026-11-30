local addonPath, mainFC = ...
local globals = {"CreateFrame", "Minimap", "GetCursorPosition", "GetMinimapShape", "GetTime", "InCombatLockdown", "GameTooltip", "IsMouseButtonDown", "LibStub"}
local original = {}; for _, key in ipairs(globals) do original[key] = _G[key] end
local function copy(t) if type(t) ~= "table" then return t end; local r = {}; for k,v in pairs(t) do r[k] = copy(v) end; return r end
local function fixture(db, noMask)
    local clock, inCombat, shape, px, py, opens, leftDown, mapW, mapH, mapScale = 100, false, "ROUND", 200, 200, 0, false, 140, 140, 2
    local secret = {}
    local textureMethods = {}
    function textureMethods:SetSize(w,h) self.w,self.h=w,h end
    function textureMethods:SetPoint(...) self.point={...} end
    function textureMethods:SetAllPoints(target) self.target=target end
    function textureMethods:SetTexture(path) assert(path ~= nil, "Never pass absent assets to native texture setters"); self.path=path end
    function textureMethods:SetShown(value) self.shown=value end
    function textureMethods:SetVertexColor(...) self.color={...} end
    function textureMethods:SetColorTexture(...) self.color={...} end
    function textureMethods:Show() self.shown=true end
    function textureMethods:Hide() self.shown=false end
    function textureMethods:AddMaskTexture(mask) self.mask=mask end
    function textureMethods:RemoveMaskTexture(mask) assert(self.mask==mask); self.mask=nil end
    local function texture() return setmetatable({}, {__index=textureMethods}) end
    local methods={}
    function methods:SetSize(w,h) self.w,self.h=w,h end
    function methods:SetPoint(_,parent,_,x,y) self.x,self.y=x,y end
    function methods:ClearAllPoints() self.x,self.y=nil,nil end
    function methods:SetFrameStrata(value) self.strata=value end
    function methods:SetFrameLevel(value) self.level=value end
    function methods:SetClampedToScreen(value) self.clamped=value end
    function methods:EnableMouse(value) self.mouseEnabled=value end
    function methods:SetMovable(value) self.movable=value end
    function methods:SetBackdrop(value) self.backdrop=value end
    function methods:SetBackdropColor(...) self.background={...} end
    function methods:SetBackdropBorderColor(...) self.border={...} end
    function methods:CreateTexture() local t=texture(); self.regions=self.regions or {}; self.regions[#self.regions+1]=t; return t end
    if not noMask then function methods:CreateMaskTexture() return texture() end end
    function methods:SetHighlightTexture(path) assert(path ~= nil); self.highlightPath=path; self.highlight=texture() end
    function methods:GetHighlightTexture() return self.highlight end
    function methods:SetHitRectInsets(...) self.hit={...} end
    function methods:SetAlpha(value) self.alpha=value end
    function methods:GetCenter() return 100+(self.x or 0),100+(self.y or 0) end
    function methods:GetEffectiveScale() return 2 end
    function methods:Show() self.shown=true end
    function methods:Hide() local was=self.shown; self.shown=false; if was~=false and self.scripts.OnHide then self.scripts.OnHide(self) end end
    function methods:RegisterForClicks(...) self.clicks={...} end
    function methods:RegisterForDrag(...) self.drags={...} end
    function methods:SetScript(key,fn) self.scripts[key]=fn end
    function methods:RegisterEvent(key) self.events[key]=true end
    CreateFrame=function(kind,name,parent,template) return setmetatable({scripts={},events={},template=template}, {__index=methods}) end
    LibStub=nil
    Minimap={GetWidth=function() return mapW end,GetHeight=function() return mapH end,GetCenter=function() return 100,100 end,GetEffectiveScale=function() return mapScale end,HookScript=function(self,key,fn) self[key]=fn end}
    GetCursorPosition=function() return px,py end
    GetMinimapShape=function() return shape end
    GetTime=function() return clock end
    InCombatLockdown=function() return inCombat end
    GameTooltip=nil
    IsMouseButtonDown=function() return leftDown end
    local FC={db=db or {},modules={}}
    function FC:IsPublic(value) return value~=secret end
    function FC:OpenSettings() opens=opens+1 end
    assert(loadfile(addonPath.."/Minimap.lua"))("MinimapFixture",FC)
    FC.modules[1]:Initialize()
    return {fc=FC,button=FC.minimapLauncher,secret=secret,openCount=function() return opens end,
        combat=function(value) inCombat=value end,time=function(value) clock=value end,mapShape=function(value) shape=value end,
        cursor=function(x,y) px,py=x*mapScale,y*mapScale end,
        scale=function(value) mapScale=value end,
        mapSize=function(w,h) mapW,mapH=w,h end,
        down=function(value) leftDown=value end,
        press=function(which) if which=="LeftButton" then leftDown=true end; FC.minimapLauncher.scripts.OnMouseDown(FC.minimapLauncher,which) end,
        release=function(which) if which=="LeftButton" then leftDown=false end; FC.minimapLauncher.scripts.OnMouseUp(FC.minimapLauncher,which); FC.minimapLauncher.scripts.OnClick(FC.minimapLauncher,which) end}
end
local f=fixture({otherSetting="keep",characterDataV2={other={keep=true}}})
local db,b=f.fc.db.minimap,f.button
assert(db.hide and db.shape=="SQUARE" and db.minimapPos==225 and not b.shown, "New launcher is hidden, square, with a stable initial angle")
assert(b.icon.path:find("RadioLogo.tga",1,true) and b.hit[1]==0)
assert(b.w==30 and b.h==30 and b.icon.w==20 and b.icon.h==20 and #b.regions==2 and not b.backdrop and not b.highlightPath, "Frameless CraftingTools footprint has no background, border or oversized hover")
assert(b.mouseEnabled and b.movable and b.drags[1]=="LeftButton" and b.clicks[1]=="LeftButtonUp", "Native drag and mouse registration are explicit")
f.fc:SetMinimapVisible(true); assert(b.shown and not db.hide)
local angle=db.minimapPos
f.fc:SetMinimapShape("ROUND"); assert(db.minimapPos==angle and b.icon.mask and b.highlight.mask and b.hit[1]==1)
f.fc:SetMinimapShape("SQUARE"); assert(not b.icon.mask and not b.highlight.mask and b.icon.w==20)
assert(not f.fc:SetMinimapShape("TRIANGLE") and db.shape=="SQUARE")
local cx,cy=b:GetCenter(); f.cursor(cx+13,cy+13); f.press("LeftButton"); f.release("LeftButton"); assert(f.openCount()==1, "Square corners are usable")
f.fc:SetMinimapShape("ROUND"); f.press("LeftButton"); f.release("LeftButton"); assert(f.openCount()==1, "Round corners do not activate")
f.cursor(cx,cy); f.press("RightButton"); f.release("RightButton"); assert(f.openCount()==2)
f.press("LeftButton"); b.scripts.OnDragStart(b); f.cursor(180,100); b.scripts.OnUpdate(b)
assert(math.abs(db.minimapPos)<0.0001 and math.abs(b.x-75)<0.0001)
b.scripts.OnDragStop(b); assert(not b.scripts.OnUpdate)
b.scripts.OnClick(b,"LeftButton"); assert(f.openCount()==2, "Drag release does not click through")
f.time(101); cx,cy=b:GetCenter(); f.cursor(cx,cy); f.press("LeftButton"); f.release("LeftButton"); assert(f.openCount()==3, "Next intentional click works")
-- Fallback deliberately omits native OnDragStart, reproducing a missed drag event.
cx,cy=b:GetCenter(); f.cursor(cx,cy); f.press("LeftButton"); f.cursor(100,180); b.scripts.OnUpdate(b)
assert(b.dragging and math.abs(db.minimapPos-90)<0.001)
f.release("LeftButton"); assert(f.openCount()==3 and not b.scripts.OnUpdate)
-- Loss of mouse capture stops the cursor loop, without opening the UI.
f.press("LeftButton"); f.down(false); b.scripts.OnUpdate(b); assert(not b.scripts.OnUpdate and not b.dragging)
f.combat(true); b.scripts.OnEvent(b,"PLAYER_REGEN_DISABLED"); b.scripts.OnClick(b,"LeftButton"); b.scripts.OnDragStart(b)
assert(f.openCount()==3 and not b.dragging and b.alpha==0.5)
f.combat(false); b.scripts.OnEvent(b,"PLAYER_REGEN_ENABLED"); assert(b.alpha==1)
f.fc:SetMinimapVisible(false); assert(not b.shown and not b.scripts.OnUpdate)
f.fc:SetMinimapVisible(true); assert(math.abs(db.minimapPos-90)<0.001)
db.minimapPos=45; f.mapShape("SQUARE"); f.fc:ApplyMinimapLauncher(); assert(b.launcherShape=="ROUND" and math.abs(b.x-(75-10/math.sqrt(2)))<0.001 and math.abs(b.y-(75-10/math.sqrt(2)))<0.001, "Button art is independent from map shape")
-- Reference drag uses physical cursor angle after effective-scale conversion.
f.mapSize(200,100); f.cursor(155,130); f.press("LeftButton"); b.scripts.OnDragStart(b); b.scripts.OnUpdate(b)
assert(math.abs(db.minimapPos-math.atan(30/55)*180/math.pi)<0.001)
f.release("LeftButton")
f.mapSize(140,140); db.minimapPos=45; f.fc:PositionMinimapLauncher()
local snapshot=copy(f.fc.db)
local again=fixture(snapshot)
assert(again.button.shown and again.button.launcherShape=="ROUND" and again.fc.db.minimap.minimapPos==45 and again.fc.db.otherSetting=="keep" and again.fc.db.characterDataV2.other.keep)
local legacy=fixture({minimap={hide=false,minimapPos=72,extra="keep"}})
assert(legacy.button.shown and legacy.fc.db.minimap.shape=="SQUARE" and legacy.fc.db.minimap.minimapPos==72 and legacy.fc.db.minimap.extra=="keep")
-- Even a quick press/move/release between update ticks commits the drag once.
local fast=fixture({minimap={hide=false,minimapPos=225,shape="SQUARE"}})
local fx,fy=fast.button:GetCenter(); fast.cursor(fx,fy); fast.press("LeftButton"); fast.cursor(180,100); fast.release("LeftButton")
assert(fast.openCount()==0 and math.abs(fast.fc.db.minimap.minimapPos)<0.001 and not fast.button.scripts.OnUpdate)
local oldFields=fixture({showMinimapButton=true,minimapButtonShape="round",minimapAngle=87},true)
assert(oldFields.button.shown and oldFields.button.launcherShape=="ROUND" and oldFields.fc.db.minimap.minimapPos==87 and not oldFields.button.mask)
oldFields.fc:SetMinimapShape("SQUARE"); oldFields.fc:SetMinimapShape("ROUND"); assert(oldFields.button.icon.w==20 and #oldFields.button.regions==2, "Maskless fallback stays frameless")
local invalid=fixture({minimap={hide=true,shape="invalid",minimapPos=0/0}})
assert(invalid.fc.db.minimap.hide and invalid.fc.db.minimap.shape=="SQUARE" and invalid.fc.db.minimap.minimapPos==225)
local malformed=fixture({minimap="preserve legacy value"})
assert(malformed.fc.db.minimapLegacyV1=="preserve legacy value" and malformed.fc.db.minimap.shape=="SQUARE")
-- Execute the installed reference's updatePosition unchanged, instead of comparing
-- against a second copy of our implementation. Optional outside this workstation.
local referenceFile=io.open("E:/World of Warcraft/_forever_/Interface/AddOns/Dejunk/libs/LibDBIcon-1.0.lua","rb")
if referenceFile then
    local source=referenceFile:read("*a"):gsub("\r\n","\n"); referenceFile:close()
    local start=assert(source:find("\tlocal minimapShapes = {",1,true))
    local finish=assert(source:find("\nend\n",start,true))
    local makeReference=assert(loadstring("return function(Minimap,GetMinimapShape,lib) local updatePosition\n"..source:sub(start,finish-1).."\nreturn updatePosition end"))()
    local geometry=fixture({minimap={hide=false,minimapPos=217,shape="SQUARE"}})
    local mapShapes={"ROUND","SQUARE","CORNER-TOPLEFT","CORNER-TOPRIGHT","CORNER-BOTTOMLEFT","CORNER-BOTTOMRIGHT","SIDE-LEFT","SIDE-RIGHT","SIDE-TOP","SIDE-BOTTOM","TRICORNER-TOPLEFT","TRICORNER-TOPRIGHT","TRICORNER-BOTTOMLEFT","TRICORNER-BOTTOMRIGHT"}
    local comparisons=0
    for _,size in ipairs({{140,140},{200,100}}) do
        geometry.mapSize(size[1],size[2])
        for _,scale in ipairs({0.75,1,2}) do
            geometry.scale(scale)
            for _,radius in ipairs({5,13}) do
                local lib={radius=radius}
                LibStub=function(name,silent) assert(name=="LibDBIcon-1.0" and silent);return lib end
                local reference=makeReference(Minimap,GetMinimapShape,lib)
                for _,shape in ipairs(mapShapes) do
                    geometry.mapShape(shape)
                    for _,angle in ipairs({0,30,45,90,135,180,217,270,315,359}) do
                        geometry.fc.db.minimap.minimapPos=angle
                        for _,art in ipairs({"SQUARE","ROUND"}) do
                            geometry.fc:SetMinimapShape(art)
                            local expected={SetPoint=function(self,_,_,_,x,y) self.x,self.y=x,y end}
                            reference(expected,angle)
                            assert(math.abs(geometry.button.x-expected.x)<1e-8 and math.abs(geometry.button.y-expected.y)<1e-8,"LibDBIcon geometry mismatch: "..shape.." angle "..angle)
                            assert(geometry.fc.db.minimap.minimapPos==angle and geometry.fc.db.minimap.shape==art)
                            comparisons=comparisons+1
                        end
                    end
                end
            end
            geometry.cursor(150,125); geometry.press("LeftButton"); geometry.button.scripts.OnDragStart(geometry.button)
            assert(math.abs(geometry.fc.db.minimap.minimapPos-math.atan(0.5)*180/math.pi)<1e-8,"Scaled drag matches reference raw cursor angle")
            geometry.release("LeftButton")
        end
    end
    geometry.mapSize(140,140);geometry.mapShape("ROUND");geometry.fc.db.minimap.minimapPos=0
    for _,badRadius in ipairs({-1,0/0,math.huge,"bad",geometry.secret}) do
        LibStub=function() return {radius=badRadius} end
        geometry.fc:PositionMinimapLauncher();assert(math.abs(geometry.button.x-75)<1e-8)
    end
    LibStub=function() error("optional library unavailable") end
    geometry.mapShape("UNKNOWN");geometry.fc:PositionMinimapLauncher();assert(math.abs(geometry.button.x-75)<1e-8)
    print("PASS: "..comparisons.." positions match installed LibDBIcon across 14 map shapes, angles, scales, sizes, artwork and optional radii; safe fallback and raw-angle dragging")
end
for _,key in ipairs(globals) do _G[key]=original[key] end
-- Normal settings entry point and persistent, exclusive controls are available even when a test has no Minimap frame.
local originalSettings=copy(mainFC.db.minimap)
mainFC.minimapSettingsButton.scripts.OnClick(); assert(mainFC.currentSettingsPage=="launcher")
mainFC.minimapControls.show:SetChecked(true); mainFC.minimapControls.show.scripts.OnClick(mainFC.minimapControls.show)
assert(not mainFC.db.minimap.hide)
local dropdown=mainFC.minimapControls.shape
assert(dropdown.height==24 and dropdown.template=="BackdropTemplate", "Shape selector is a dark inline face, not an action/modal")
local previousDialog=mainFC.confirmation
mainFC:SetMinimapShape("SQUARE"); dropdown.scripts.OnClick(dropdown)
assert(dropdown.popupOpen and dropdown.menu.shown and dropdown.value.text=="Square")
assert(dropdown.rows[1].radio:GetChecked() and not dropdown.rows[2].radio:GetChecked())
dropdown.dismiss.scripts.OnClick(); assert(not dropdown.popupOpen and mainFC.db.minimap.shape=="SQUARE")
dropdown:Open(); dropdown.rows[2].button.scripts.OnEnter(); assert(dropdown.rows[2].hover.shown)
dropdown.rows[2].button.scripts.OnLeave(); assert(not dropdown.rows[2].hover.shown)
dropdown.rows[2].button.scripts.OnClick()
assert(mainFC.db.minimap.shape=="ROUND" and dropdown.selectedKey=="ROUND" and dropdown.value.text=="Round" and not dropdown.menu.shown)
dropdown:Open(); dropdown.menu.scripts.OnKeyDown(dropdown.menu,"ESCAPE"); assert(not dropdown.popupOpen and mainFC.db.minimap.shape=="ROUND")
dropdown:Open(); dropdown.rows[1].radio.scripts.OnClick(); assert(mainFC.db.minimap.shape=="SQUARE" and not dropdown.popupOpen)
dropdown:Open(); dropdown.menu.scripts.OnEvent(dropdown.menu,"PLAYER_REGEN_DISABLED"); assert(not dropdown.popupOpen)
assert(mainFC.confirmation==previousDialog, "Shape choice never opens a separate confirmation or modal")
mainFC.db.minimap=originalSettings; mainFC:RefreshMinimapSettings()
print("PASS: frameless launcher, explicit mouse/movable/left-drag registration, native and press-tracking drag paths, click suppression, combat, shape crops, defaults/persistence and inline popup choose/dismiss")
