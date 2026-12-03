
-- 海域战争 设置部队
serverSeaWarTeamSetTroopDialog=commonDialog:new()

function serverSeaWarTeamSetTroopDialog:new(parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tab1=nil
    nc.tab2=nil
    nc.tab3=nil

    nc.layerTab1=nil
    nc.layerTab2=nil
    nc.layerTab3=nil

    nc.selectedTabIndex = 0

    nc.parent = parent

    G_ap("public/serverSeaWarTeam/serverSeaWarTeamImage2")
    return nc
end

function serverSeaWarTeamSetTroopDialog:resetTab()

    local tabNum = SizeOfTable(self.allTabs)
    local index=0
    local width = G_VisibleSizeWidth - 30
    local posXTb = G_getIconSequencePosx(2,width/tabNum,G_VisibleSizeWidth/2,tabNum)
    for k,v in pairs(self.allTabs) do
        -- local scale = 158/v:getContentSize().width or 1
        -- v:setScaleX(scale)
        v:setPosition(posXTb[k],G_VisibleSizeHeight-75-v:getContentSize().height/2)

        local lb = tolua.cast(v:getChildByTag(31),"CCLabelTTF")
        -- lb:setScaleX(1/scale)
        if index==self.selectedTabIndex then
            v:setEnabled(false)
        end
        index=index+1
    end

    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    base:addNeedRefresh(self)
end

function serverSeaWarTeamSetTroopDialog:tabClick(idx)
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

function serverSeaWarTeamSetTroopDialog:getDataByType(tType,audioFlag)
    if audioFlag == true then
        PlayEffect(audioCfg.mouseClick)
    end
    if(tType==nil)then
        tType=self.selectedTabIndex+1
        self:tabClickColor(self.selectedTabIndex)
    end
    local curTab = self.oldSelectedTabIndex + 1
    if serverSeaWarTeamVoApi:checkCanSetTroops(true) and curTab~=tType and self["tab"..curTab] and self["tab"..curTab].isChangeFleet then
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

function serverSeaWarTeamSetTroopDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if(tabType==1) then
        if self.tab1==nil then
            require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamSetTroopDialogTab1"
            self.tab1=serverSeaWarTeamSetTroopDialogTab1:new()
            self.layerTab1=self.tab1:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab1)
        end
    elseif(tabType==2)then
        if(self.tab2==nil)then
            require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamSetTroopDialogTab2"
            self.tab2=serverSeaWarTeamSetTroopDialogTab2:new()
            self.layerTab2=self.tab2:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab2)
        end
    elseif(tabType==3)then
        if(self.tab3==nil)then
            require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamSetTroopDialogTab3"
            self.tab3=serverSeaWarTeamSetTroopDialogTab3:new()
            self.layerTab3=self.tab3:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab3)
        end
    end

    -- for k=1,3 do
    --     if k==tabType then
    --     else
    --         if self["tab"..k] and self["tab"..k].setTanksRestore then
    --             self["tab"..k]:setTanksRestore()
    --         end
    --     end
    -- end

    for i=1,3 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
            end

            if self["tab"..i] and self["tab"..i].refresh then
                self["tab"..i]:refresh()
            end

            if i == 3 and serverSeaWarTeamVoApi:getTroop3RefreshFlag() == true then
                self["tab"..i]:initPartnerContent()
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function serverSeaWarTeamSetTroopDialog:tick()
    for i=1,3 do
        if self["tab"..i] and self["tab"..i].tick then
            self["tab"..i]:tick()
        end
    end
end

function serverSeaWarTeamSetTroopDialog:close(hasAnim)
    local curTab = (self.selectedTabIndex+1)
    if serverSeaWarTeamVoApi:checkCanSetTroops(true) and curTab and self["tab"..curTab] and self["tab"..curTab].isChangeFleet then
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

function serverSeaWarTeamSetTroopDialog:dispose()

    base:removeFromNeedRefresh(self)

    for i=1,3 do
        if (self["tab"..i]~=nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end

    heroVoApi:clearTroops()

    self.tab1=nil
    self.tab2=nil
    self.tab3=nil
    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil

    self.bgLayer = nil
    self = nil

    G_rp("public/serverSeaWarTeam/serverSeaWarTeamImage2")
end
