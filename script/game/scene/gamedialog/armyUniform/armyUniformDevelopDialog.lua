-- 军装 升级 继承
armyUniformDevelopDialog = commonDialog:new()

function armyUniformDevelopDialog:new(id, tabIdx)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.id = id -- 军装的唯一id
    nc.selectedTabIndex = tabIdx or 0
    
    spriteController:addPlist("public/allianceDomain/allianceDomainMiniMap.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainMiniMap.pvr.ccz")
    
    return nc
end

function armyUniformDevelopDialog:setOperateFlag()
    self.operateFlag = true
end

function armyUniformDevelopDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function armyUniformDevelopDialog:dispose()
    
    for i = 1, 2 do
        if (self["tab"..i] ~= nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    if self.operateFlag == true then
        eventDispatcher:dispatchEvent("armyUniform.plan.refresh")
        eventDispatcher:dispatchEvent("armyUniform.bag.refresh")
    end
    
    self = nil

    G_displayAllCommonDialog()
    
    spriteController:removePlist("public/allianceDomain/allianceDomainMiniMap.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainMiniMap.pvr.ccz")
end

function armyUniformDevelopDialog:resetTab()
    local index = 0
    local tabHeight = 0
    for k, v in pairs(self.allTabs) do
        local tabBtnItem = v
        if index == 0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 20, G_VisibleSizeHeight - tabBtnItem:getContentSize().height / 2 - 80)
        elseif index == 1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 24 + tabBtnItem:getContentSize().width, G_VisibleSizeHeight - tabBtnItem:getContentSize().height / 2 - 80)
        end
        if index == self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index = index + 1
    end
    
    self.panelLineBg:setVisible(false)
    -- self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    -- self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-165)
    -- self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-165-130-150))
    
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    end
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    end
end

function armyUniformDevelopDialog:tabClick(idx)
    for k, v in pairs(self.allTabs) do
        if v:getTag() == idx then
            v:setEnabled(false)
            self.selectedTabIndex = idx
        else
            v:setEnabled(true)
        end
    end
    self:getDataByType(idx + 1)
    self:tabClickColor(idx)
end

function armyUniformDevelopDialog:getDataByType(type)
    if(type == nil)then
        type = self.selectedTabIndex + 1
        self:tabClickColor(self.selectedTabIndex)
    end
    if(type == 1) then
        if self.tab1 == nil then
            require "luascript/script/game/scene/gamedialog/armyUniform/armyUniformDevelopDialogTab1"
            self.tab1 = armyUniformDevelopDialogTab1:new()
            self.layerTab1 = self.tab1:init(self.layerNum, self, self.id)
            self.bgLayer:addChild(self.layerTab1)
            if(self.selectedTabIndex == 0)then
                self:switchTab(1)
            end
        else
            self:switchTab(1)
        end
    elseif(type == 2)then
        if(self.tab2 == nil)then
            require "luascript/script/game/scene/gamedialog/armyUniform/armyUniformDevelopDialogTab2"
            self.tab2 = armyUniformDevelopDialogTab2:new()
            self.layerTab2 = self.tab2:init(self.layerNum, self, self.id)
            self.bgLayer:addChild(self.layerTab2)
            if(self.selectedTabIndex == 1)then
                self:switchTab(2)
            end
        else
            self:switchTab(2)
        end
    end
end

function armyUniformDevelopDialog:switchTab(tabType)
    if tabType == nil then
        tabType = 1
    end
    for i = 1, 2 do
        if(i == tabType)then
            if(self["layerTab"..i] ~= nil)then
                self["layerTab"..i]:setPosition(ccp(0, 0))
                self["layerTab"..i]:setVisible(true)
            end
        else
            if(self["layerTab"..i] ~= nil)then
                self["layerTab"..i]:setPosition(ccp(999333, 0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function armyUniformDevelopDialog:tick()
    for i = 1, 2 do
        if self["tab"..i] ~= nil and self["tab"..i].tick and (self.selectedTabIndex + 1) == i then
            self["tab"..i]:tick()
        end
    end
end
