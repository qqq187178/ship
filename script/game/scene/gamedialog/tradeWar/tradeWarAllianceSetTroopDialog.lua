
-- 贸易战 设置部队（军团护航or掠夺，掠夺时有4个页签，多了首页总览）
tradeWarAllianceSetTroopDialog=commonDialog:new()

function tradeWarAllianceSetTroopDialog:new(tType,troopIdx,tradeData)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1

    nc.tab1=nil
    nc.tab2=nil
    nc.tab3=nil
    nc.tab4=nil
    nc.layerTab1=nil
    nc.layerTab2=nil
    nc.layerTab3=nil
    nc.layerTab4=nil

    nc.tType = tType -- 1=护航 2=掠夺 3=查看剩余部队
    nc.tradeData = tradeData or tradeWarVoApi:getAllianceTradeData() -- 没有tradeData，则获取军团护航的数据
    nc.selectedTabIndex = troopIdx ~= nil and troopIdx - 1 or 0
    
    return nc
end

function tradeWarAllianceSetTroopDialog:resetTabNew()
    self.panelLineBg:setVisible(false)

    if self.closeBtn and G_isNull(self.closeBtn) == false then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-9)
    end

    if self.specialTabBtn and G_isNull(self.specialTabBtn) == false then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-9)
    end

    local tabNum = #self.allTabs
    local posXTb = G_getIconSequencePosx(2, (G_SW-20)/tabNum, G_SW/2, tabNum)
    if tabNum == 4 then -- 有总览时，将总览按钮放到最前面
        local tmpPosX = posXTb[1]
        table.remove(posXTb,1)
        table.insert(posXTb,tmpPosX)
    end
    for k,v in pairs(self.allTabs) do
        v:setPosition(posXTb[k], G_SH-v:getContentSize().height/2-83)
        if (k-1) == self.selectedTabIndex then
            v:setEnabled(false)
        end
    end
end

function tradeWarAllianceSetTroopDialog:tabClick(idx)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:getDataByType(idx+1,true)
    self:tabClickColor(idx)
end

function tradeWarAllianceSetTroopDialog:getDataByType(tType,audioFlag)
    if audioFlag == true then
        PlayEffect(audioCfg.mouseClick)
    end
    if(tType==nil)then
        tType=self.selectedTabIndex+1
        self:tabClickColor(self.selectedTabIndex)
    end
    local curTab = self.oldSelectedTabIndex + 1
    if self.tType ~= 3 and curTab~=tType and self["tab"..curTab] and self["tab"..curTab].isChangeFleet then
        local isChangeFleet=self["tab"..curTab]:isChangeFleet()
        if isChangeFleet==true then
            if self["tab"..curTab] and self["tab"..curTab].refresh then
                self["tab"..curTab]:refresh()
            end
        end
    end
    self:switchTab(tType)
end

function tradeWarAllianceSetTroopDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if(tabType==1) then -- 第1支部队
        if self.tab1==nil then
            require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarAllianceSetTroopDialogTab2"
            self.tab1=tradeWarAllianceSetTroopDialogTab2:new(1,self.tType,self.tradeData)
            self.layerTab1=self.tab1:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab1)
        end
    elseif(tabType==2)then -- 第2支部队
        if(self.tab2==nil)then
            require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarAllianceSetTroopDialogTab2"
            self.tab2=tradeWarAllianceSetTroopDialogTab2:new(2,self.tType,self.tradeData)
            self.layerTab2=self.tab2:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab2)
        end
    elseif(tabType==3)then
        if(self.tab3==nil)then -- 第3支部队
            require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarAllianceSetTroopDialogTab2"
            self.tab3=tradeWarAllianceSetTroopDialogTab2:new(3,self.tType,self.tradeData)
            self.layerTab3=self.tab3:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab3)
        end
    elseif(tabType==4)then -- 首页总览展示3支部队，虽然tab按钮放在第一位，但实际tabIdx为4
        if(self.tab4==nil)then
            require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarAllianceSetTroopDialogTab1"
            self.tab4=tradeWarAllianceSetTroopDialogTab1:new(self.tradeData)
            self.layerTab4=self.tab4:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab4)
        end
    end

    for i=1,4 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
            end

            if self["tab"..i] and self["tab"..i].refresh then
                self["tab"..i]:refresh()
            end

            if self["tab"..i] and self["tab"..i].checkIfShowForbid then
                self["tab"..i]:checkIfShowForbid()
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function tradeWarAllianceSetTroopDialog:tick()
    for i=1,4 do
        if self["tab"..i] and self["tab"..i].tick then
            self["tab"..i]:tick()
        end
    end
end

function tradeWarAllianceSetTroopDialog:close(hasAnim)
    -- local curTab = (self.selectedTabIndex+1)
    -- if self.tType ~= 3 and curTab and self["tab"..curTab] and self["tab"..curTab].isChangeFleet then
    --     local isChangeFleet=self["tab"..curTab]:isChangeFleet()
    --     if isChangeFleet==true then
    --         local function onConfirm()
    --             self:close2(hasAnim)
    --         end
    --         local function onCancle()
    --         end
    --         G_showSureAndCancle2(self.layerNum+1,getlocal("tradeWar_robPrompt9"),onConfirm,onCancle)
    --     else
    --         self:close2(hasAnim)
    --     end
    -- else
        self:close2(hasAnim)
    -- end
end

function tradeWarAllianceSetTroopDialog:dispose()

    for i=1,4 do
        if (self["tab"..i]~=nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end

    heroVoApi:clearTroops()

    self.tab1=nil
    self.tab2=nil
    self.tab3=nil
    self.tab4=nil
    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    self.layerTab4=nil

    self.bgLayer = nil
    self = nil

end
