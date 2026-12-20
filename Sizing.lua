local _,P=...
local A=P.host
if not A then return end
local function combat() return InCombatLockdown and InCombatLockdown() end
local function value(v,fallback,low,high)
    if not A.public(v,"number") or v~=v or math.abs(v)>100000 then v=fallback end
    return math.max(low,math.min(high,v))
end
function P:SizeMode() return self.db and self.db.sizeMode=="manual" and "manual" or "follow" end
function P:ManualSizingActive()
    local t=A.trackerTabs
    return self:SizeMode()=="manual" and t and t.active and t.provider=="questie"
end
function P:PaneSize(native,t,width)
    if self:SizeMode()~="manual" then return width,A:QuestieTabsHeight(native,t) end
    local scale=value(native:GetEffectiveScale(),1,0.01,100)
    local ui=value(UIParent:GetEffectiveScale(),1,0.01,100)
    local top=value(native:GetTop(),UIParent:GetHeight(),1,100000)
    local maxHeight=math.max(48,math.min(top-8,(UIParent:GetHeight()-48)*ui/scale))
    local left=value(native:GetLeft(),0,0,100000)
    local maxWidth=math.max(240,math.min(640,(UIParent:GetWidth()*ui-left-8)/scale))
    local f=A.sidebar
    local w=self.resizing and f:GetWidth() or self.db.manualWidth
    local h=self.resizing and f:GetHeight() or self.db.manualHeight
    w,h=value(w,340,240,maxWidth),value(h,420,math.min(160,maxHeight),maxHeight)
    if self.resizing then self.resizeWidth,self.resizeHeight=w,h end
    return w,h
end
function P:FinishResize()
    if not self.resizing then return end
    self.resizing=nil
    local f=A.sidebar
    f:StopMovingOrSizing()
    local w=f.viewCollapsed and self.resizeWidth or f:GetWidth()
    local h=f.viewCollapsed and self.resizeHeight or f:GetHeight()
    self.db.manualWidth=value(w,340,240,640)
    self.db.manualHeight=value(h,420,160,2000)
    self.resizeWidth,self.resizeHeight=nil,nil
    A:InvalidateTrackerIntegration(true)
end
function P:SetSizeMode(mode)
    if mode~="manual" and mode~="follow" then return end
    if combat() then
        self.pendingSizeMode=mode
        A:TrackerTabsNotice("Party pane sizing change queued until combat ends.")
        return
    end
    self:FinishResize()
    self.db.sizeMode=mode;self.pendingSizeMode=nil
    A:InvalidateTrackerIntegration(true);A:TrackerIntegrationTick()
    self:SyncSettings()
end
function P:UpdateResizeGrip()
    local f=A.sidebar
    if not f then return end
    if not self.resizeGrip then
        local grip=CreateFrame("Button",nil,f);self.resizeGrip=grip
        grip:SetSize(18,18);grip:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-1,1)
        grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
        grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
        grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
        grip:SetScript("OnMouseDown",function(_,button)
            if button~="LeftButton" or combat() or not P:ManualSizingActive() or f.viewCollapsed then return end
            f:SetResizable(true)
            if f.SetResizeBounds then f:SetResizeBounds(240,160,640,2000) end
            P.resizeWidth,P.resizeHeight=f:GetWidth(),f:GetHeight()
            P.resizing=true;f:StartSizing("BOTTOMRIGHT")
        end)
        grip:SetScript("OnMouseUp",function() P:FinishResize() end)
        grip:SetScript("OnHide",function() P:FinishResize() end)
        grip:SetScript("OnEnter",function(button)
            if GameTooltip then GameTooltip:SetOwner(button,"ANCHOR_LEFT");GameTooltip:SetText("Drag to resize Party Quests");GameTooltip:Show() end
        end)
        grip:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
    end
    local active=self:ManualSizingActive() and A.db.trackerTab=="party" and not f.viewCollapsed and not combat()
    self.resizeGrip:SetShown(active==true)
end
local size=A.SizeTrackerSidebar
function A:SizeTrackerSidebar(...)
    if not P:ManualSizingActive() then return size(self,...) end
    local f=self.sidebar
    local limit=f.heightLimit or 420
    local padding=(f.questiePlain==true and ((f.questieContentInset or 26)+8) or 44)+(f.headerOffset or 38)
    local content=f.contentHeight or 1
    local overflow=content+padding>limit
    local viewport=math.max(1,limit-padding-(overflow and 14 or 0))
    f.scroll:SetSize(math.max(1,f:GetWidth()-14),viewport)
    f.maxScroll=math.max(0,content-viewport)
    f.hint:SetShown(overflow and not f.viewCollapsed)
    local collapsed=f.questiePlain==true and f.questieCollapsedHeight or (padding-14)
    if not P.resizing or f.viewCollapsed then f:SetHeight(f.viewCollapsed and collapsed or limit) end
    if (f.scroll:GetVerticalScroll() or 0)>f.maxScroll then f.scroll:SetVerticalScroll(f.maxScroll) end
end
local tick,leave=A.TrackerTabsTick,A.LeaveTrackerTabs
function A:TrackerTabsTick(...)
    if not combat() and P.pendingSizeMode then
        P:FinishResize();P.db.sizeMode=P.pendingSizeMode;P.pendingSizeMode=nil
        self:InvalidateTrackerIntegration(true);P:SyncSettings()
    end
    local active=tick(self,...)
    P:UpdateResizeGrip()
    return active
end
function A:LeaveTrackerTabs(...)
    P:FinishResize()
    if P.resizeGrip then P.resizeGrip:Hide() end
    return leave(self,...)
end
