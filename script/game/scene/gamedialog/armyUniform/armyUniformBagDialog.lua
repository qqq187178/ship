-- 军装仓库 四页签 1抽奖 2军装库 3材料库 4套装展示
armyUniformBagDialog = commonDialog:new()

function armyUniformBagDialog:new(tabIdx)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.selectedTabIndex = tabIdx or 0

    spriteController:addPlist("public/allianceDomain/allianceDomainMiniMap.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainMiniMap.pvr.ccz")
    
    return nc
end

function armyUniformBagDialog:dispose()
    
    for i = 1, 4 do
        if (self["tab"..i] ~= nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self = nil

    spriteController:removePlist("public/allianceDomain/allianceDomainMiniMap.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainMiniMap.pvr.ccz")
end

function armyUniformBagDialog:resetTab()
    local index = 0
    local posXTb = G_getIconSequencePosx(2, (G_VisibleSizeWidth - 20)/#self.allTabs, G_VisibleSizeWidth / 2, #self.allTabs)
    for k, v in pairs(self.allTabs) do
        v:setAnchorPoint(ccp(0.5,0.5))
        v:setScale(1.1)
        v:setPosition(posXTb[k], G_VisibleSizeHeight - v:getContentSize().height / 2 - 87)
        if index == self.selectedTabIndex then
            v:setEnabled(false)
        end
        index = index + 1
    end
    
    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    end
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    end
end

function armyUniformBagDialog:tabClick(idx)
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

function armyUniformBagDialog:getDataByType(type)
    if(type == nil)then
        type = self.selectedTabIndex + 1
        self:tabClickColor(self.selectedTabIndex)
    end
    if(type == 1) then
        if self.tab1 == nil then
            require "luascript/script/game/scene/gamedialog/armyUniform/armyUniformBagDialogTab1"
            self.tab1 = armyUniformBagDialogTab1:new()
            self.layerTab1 = self.tab1:init(self.layerNum, self)
            self.bgLayer:addChild(self.layerTab1)
            if(self.selectedTabIndex == 0)then
                self:switchTab(1)
            end
        else
            self:switchTab(1)
        end
    elseif(type == 2)then
        if(self.tab2 == nil)then
            require "luascript/script/game/scene/gamedialog/armyUniform/armyUniformBagDialogTab2"
            self.tab2 = armyUniformBagDialogTab2:new()
            self.layerTab2 = self.tab2:init(self.layerNum, self)
            self.bgLayer:addChild(self.layerTab2)
            if(self.selectedTabIndex == 1)then
                self:switchTab(2)
            end
        else
            self:switchTab(2)
        end
    elseif(type == 3)then
        if(self.tab3 == nil)then
            require "luascript/script/game/scene/gamedialog/armyUniform/armyUniformBagDialogTab3"
            self.tab3 = armyUniformBagDialogTab3:new()
            self.layerTab3 = self.tab3:init(self.layerNum, self)
            self.bgLayer:addChild(self.layerTab3)
            if(self.selectedTabIndex == 2)then
                self:switchTab(3)
            end
        else
            self:switchTab(3)
        end
    elseif(type == 4)then
        if(self.tab4 == nil)then
            require "luascript/script/game/scene/gamedialog/armyUniform/armyUniformBagDialogTab4"
            self.tab4 = armyUniformBagDialogTab4:new()
            self.layerTab4 = self.tab4:init(self.layerNum, self)
            self.bgLayer:addChild(self.layerTab4)
            if(self.selectedTabIndex == 3)then
                self:switchTab(4)
            end
        else
            self:switchTab(4)
        end
    end
end

function armyUniformBagDialog:switchTab(tabType)
    if tabType == nil then
        tabType = 1
    end
    for i = 1, 4 do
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

function armyUniformBagDialog:tick()
    for i = 1, 1 do
        if self["tab"..i] ~= nil and self["tab"..i].tick and (self.selectedTabIndex + 1) == i then
            self["tab"..i]:tick()
        end
    end
end
