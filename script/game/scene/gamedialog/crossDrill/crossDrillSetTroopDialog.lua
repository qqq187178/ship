
-- 跨服军演 设置部队
crossDrillSetTroopDialog=commonDialog:new()

function crossDrillSetTroopDialog:new(targetInfo,parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tab1=nil
    nc.tab2=nil
    nc.tab3=nil
    nc.tab4=nil -- 总览

    nc.layerTab1=nil
    nc.layerTab2=nil
    nc.layerTab3=nil
    nc.layerTab4=nil -- 总览

    nc.selectedTabIndex = 0

    nc.targetInfo = targetInfo -- 对战玩家数据
    if targetInfo then
        nc.tabDisplayType = "crossDrillSetTroop"
    end

    nc.parent = parent

    return nc
end

function crossDrillSetTroopDialog:resetTab()

    local tabNum = SizeOfTable(self.allTabs)
    local index=0
    local posXTb = {}
    local width = tabNum == 4 and G_VisibleSizeWidth or (G_VisibleSizeWidth - 30)
    local posTmp = G_getIconSequencePosx(2,width/tabNum,G_VisibleSizeWidth/2,tabNum)
    if tabNum == 4 then
        for k = 1, tabNum, 1 do
            local idx = k + 1
            if idx > tabNum then
                idx = 1
            end
            table.insert(posXTb,posTmp[idx])
        end
    else
        posXTb = posTmp
    end
    for k,v in pairs(self.allTabs) do
        local scale = tabNum == 4 and 158/v:getContentSize().width or 1
        v:setScaleX(scale)
        v:setPosition(posXTb[k],G_VisibleSizeHeight-70-v:getContentSize().height/2)

        local lb = tolua.cast(v:getChildByTag(31),"CCLabelTTF")
        lb:setScaleX(1/scale)
        if index==self.selectedTabIndex then
            v:setEnabled(false)
        end
        index=index+1
    end

    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    if self.targetInfo ~= nil then
        self.selectedTabIndex = 3
    end
end

function crossDrillSetTroopDialog:tabClick(idx)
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

function crossDrillSetTroopDialog:getDataByType(tType,audioFlag)
    if audioFlag == true then
        PlayEffect(audioCfg.mouseClick)
    end
    if(tType==nil)then
        tType=self.selectedTabIndex+1
        self:tabClickColor(self.selectedTabIndex)
    end
    local curTab = self.oldSelectedTabIndex + 1
    if curTab~=tType and curTab~=4 and self["tab"..curTab] and self["tab"..curTab].isChangeFleet then
        local isChangeFleet=self["tab"..curTab]:isChangeFleet()
        if isChangeFleet==true then
            local function onConfirm()
                local function saveBack()
                    self:switchTab(tType)
                end
                if self["tab"..curTab].saveHandler then
                    self["tab"..curTab]:saveHandler(saveBack)
                end
            end
            local function onCancle()
                self:switchTab(tType)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("world_war_set_changed_fleet"),nil,self.layerNum+1,nil,nil,onCancle)
        else
            self:switchTab(tType)
        end
    else
        self:switchTab(tType)
    end
end

function crossDrillSetTroopDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if(tabType==1) then
        if self.tab1==nil then
            require "luascript/script/game/scene/gamedialog/crossDrill/crossDrillSetTroopTab1"
            self.tab1=crossDrillSetTroopTab1:new()
            self.layerTab1=self.tab1:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab1)
        end
    elseif(tabType==2)then
        if(self.tab2==nil)then
            require "luascript/script/game/scene/gamedialog/crossDrill/crossDrillSetTroopTab2"
            self.tab2=crossDrillSetTroopTab2:new()
            self.layerTab2=self.tab2:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab2)
        end
    elseif(tabType==3)then
        if(self.tab3==nil)then
            require "luascript/script/game/scene/gamedialog/crossDrill/crossDrillSetTroopTab3"
            self.tab3=crossDrillSetTroopTab3:new()
            self.layerTab3=self.tab3:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab3)
        end
    elseif(tabType==4)then
        if(self.tab4==nil)then
            require "luascript/script/game/scene/gamedialog/crossDrill/crossDrillSetTroopVsTab"
            self.tab4=crossDrillSetTroopVsTab:new(self.targetInfo)
            self.layerTab4=self.tab4:init(self.layerNum,self,self.parent)
            self.bgLayer:addChild(self.layerTab4)
        end
    end

    for k=1,3 do
        if k==tabType then
        else
            if self["tab"..k] and self["tab"..k].setTanksRestore then
                self["tab"..k]:setTanksRestore()
            end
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

            local fleetType = i + G_FIGHT_TYPE_crossDrill1 - 1
            if G_editLayer~=nil then
                for k,v in pairs(G_editLayer) do
                    if k==G_FIGHT_TYPE_crossDrill1 or k==G_FIGHT_TYPE_crossDrill2 or k==G_FIGHT_TYPE_crossDrill3 then
                        if v.clayer~=nil then
                            if fleetType==k then
                                v.clayer:setTouchEnabled(true)
                            else
                                v.clayer:setTouchEnabled(false)
                            end
                        end
                    end
                end
            end

            if self["tab"..i] and self["tab"..i].checkRefresh then
                self["tab"..i]:checkRefresh()
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function crossDrillSetTroopDialog:close(hasAnim)
    local curTab = (self.selectedTabIndex+1)
    if curTab and self["tab"..curTab] and self["tab"..curTab].isChangeFleet then
        local isChangeFleet=self["tab"..curTab]:isChangeFleet()
        if isChangeFleet==true then
            local function onConfirm()
                local function saveBack()
                    self:close2(hasAnim)
                end
                if self["tab"..curTab].saveHandler then
                    self["tab"..curTab]:saveHandler(saveBack)
                end
            end
            local function onCancle()
                if self["tab"..curTab].setTanksRestore then
                    self["tab"..curTab]:setTanksRestore()
                end
                self:close2(hasAnim)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("world_war_set_changed_fleet"),nil,self.layerNum+1,nil,nil,onCancle)
        else
            self:close2(hasAnim)
        end
    else
        self:close2(hasAnim)
    end
end

function crossDrillSetTroopDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function crossDrillSetTroopDialog:dispose()

    G_displayAllCommonDialog()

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
