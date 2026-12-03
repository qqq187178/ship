
-- 跨服军演 设置部队
acHhzfSetTroopDialog=commonDialog:new()

function acHhzfSetTroopDialog:new(targetInfo,parent)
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

    nc.parent = parent

    return nc
end

function acHhzfSetTroopDialog:initTableView()
    self.canRefresh = true
    local vo = acHhzfVoApi:getAcVo()
    local fightState = acHhzfVoApi:curFightState()
    local troopsTb = vo.tinfo and vo.tinfo.troops
    print("initewfrdf....")
    G_dayin(troopsTb and troopsTb or {})
    if troopsTb==nil or troopsTb[1]==nil or troopsTb[2]==nil or troopsTb[3]==nil or SizeOfTable(troopsTb[1])==0 or SizeOfTable(troopsTb[2])==0 or SizeOfTable(troopsTb[3])==0 then
        if fightState==1 or fightState==2 or fightState==3 then
        --     G_addWrapLb(self.bgLayer, ccp(20, G_SH*0.4), getlocal("ac_hhzf_troops_no_troop2"), G_getLS(25,22), 600, {anchorCcp=ccp(0, 0.5),lbType="center", fColor=G_ColorRed})
            self.canRefresh = false
            -- return self.bgLayer
        end
    end
end

function acHhzfSetTroopDialog:resetTab()

    local tabNum = 4
    local index=0
    local width = G_SW
    local posTmp = G_getIconSequencePosx(2,width/tabNum,G_VisibleSizeWidth/2,tabNum)
    for k,v in pairs(self.allTabs) do
        local scale = 158/v:getContentSize().width
        v:setScaleX(scale)
        v:setPosition(posTmp[k],G_VisibleSizeHeight-80-v:getContentSize().height/2)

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

function acHhzfSetTroopDialog:tabClickColor(idx)
end

function acHhzfSetTroopDialog:tabClickColor2(idx)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(self:getTabLbColor(2))

            if self.tabDisplayType == "worldCup22" then
                tabBtnLabel:setColor(self:getTabLbColor(4))
            end
         else
            v:setEnabled(true)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(self:getTabLbColor(1))
            if self.tabDisplayType == "worldCup22" then
                tabBtnLabel:setColor(self:getTabLbColor(3))
            end
         end
    end
end

function acHhzfSetTroopDialog:tabClick(idx)
    local function gotoNextTab()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
        end
        self:getDataByType(idx+1,true)
        self:tabClickColor2(idx)
    end
    local tType=idx+1
    local curTab = self.oldSelectedTabIndex + 1
    if curTab~=tType and self["tab"..curTab] and self["tab"..curTab].isChangeFleet then
        local isChangeFleet=self["tab"..curTab]:isChangeFleet()
        if isChangeFleet==true then
            local function onConfirm()
                local function saveBack()
                    gotoNextTab()
                end
                if self["tab"..curTab].saveHandler then
                    self["tab"..curTab]:saveHandler(saveBack)
                end
            end
            local function onCancle()
                gotoNextTab()
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("world_war_set_changed_fleet"),nil,self.layerNum+2,nil,nil,onCancle)
            return
        end
    end

    gotoNextTab()
end

function acHhzfSetTroopDialog:getDataByType(tType,audioFlag)
    if audioFlag == true then
        PlayEffect(audioCfg.mouseClick)
    end
    -- if(tType==nil)then
    --     tType=self.selectedTabIndex+1
    --     self:tabClickColor(self.selectedTabIndex)
    -- end
    -- local curTab = self.oldSelectedTabIndex + 1
    -- if curTab~=tType and self["tab"..curTab] and self["tab"..curTab].isChangeFleet then
    --     local isChangeFleet=self["tab"..curTab]:isChangeFleet()
    --     if isChangeFleet==true then
    --         local function onConfirm()
    --             local function saveBack()
    --                 self:switchTab(tType)
    --             end
    --             if self["tab"..curTab].saveHandler then
    --                 self["tab"..curTab]:saveHandler(saveBack)
    --             end
    --         end
    --         local function onCancle()
    --             self:switchTab(tType)
    --         end
    --         smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("world_war_set_changed_fleet"),nil,self.layerNum+2,nil,nil,onCancle)
    --     else
    --         self:switchTab(tType)
    --     end
    -- else
        self:switchTab(tType)
    -- end
end

function acHhzfSetTroopDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if(tabType==1) then
        if self.tab1==nil then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfSetTroopTab1"
            self.tab1=acHhzfSetTroopTab1:new()
            self.layerTab1=self.tab1:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab1)
        end
    elseif(tabType==2)then
        if(self.tab2==nil)then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfSetTroopTab2"
            self.tab2=acHhzfSetTroopTab2:new()
            self.layerTab2=self.tab2:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab2)
        end
    elseif(tabType==3)then
        if(self.tab3==nil)then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfSetTroopTab3"
            self.tab3=acHhzfSetTroopTab3:new()
            self.layerTab3=self.tab3:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab3)
        end
    elseif(tabType==4)then
        if(self.tab4==nil)then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfSetTroopTab4"
            self.tab4=acHhzfSetTroopTab4:new(self.layerNum, self)
            self.layerTab4=self.tab4:init(self.layerNum,self, self.canRefresh)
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

            local fleetType = i + G_FIGHT_TYPE_hhzf1 - 1
            if G_editLayer~=nil then
                for k,v in pairs(G_editLayer) do
                    if k==G_FIGHT_TYPE_hhzf1 or k==G_FIGHT_TYPE_hhzf2 or k==G_FIGHT_TYPE_hhzf3 then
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

function acHhzfSetTroopDialog:close(hasAnim)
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
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("world_war_set_changed_fleet"),nil,self.layerNum+2,nil,nil,onCancle)
        else
            self:close2(hasAnim)
        end
    else
        self:close2(hasAnim)
    end
end

function acHhzfSetTroopDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function acHhzfSetTroopDialog:dispose()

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
