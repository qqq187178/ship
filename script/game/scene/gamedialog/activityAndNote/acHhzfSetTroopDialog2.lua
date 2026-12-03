
-- 跨服军演 设置部队
acHhzfSetTroopDialog2=commonDialog:new()

function acHhzfSetTroopDialog2:new(targetInfo,parent,isShiQu)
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
    nc.targetInfo = targetInfo
    nc.isShiQu = isShiQu

    return nc
end

function acHhzfSetTroopDialog2:resetTab()

    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(120,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
         tabBtnItem:setPosition(320,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==2 then
         tabBtnItem:setPosition(520,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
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
end

function acHhzfSetTroopDialog2:tabClick(idx)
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

function acHhzfSetTroopDialog2:getDataByType(tType,audioFlag)
    if audioFlag == true then
        PlayEffect(audioCfg.mouseClick)
    end
    if(tType==nil)then
        tType=self.selectedTabIndex+1
        self:tabClickColor(self.selectedTabIndex)
    end
    local curTab = self.oldSelectedTabIndex + 1
    if curTab~=tType and self["tab"..curTab] and self["tab"..curTab].isChangeFleet then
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
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("world_war_set_changed_fleet"),nil,self.layerNum+2,nil,nil,onCancle)
        else
            self:switchTab(tType)
        end
    else
        self:switchTab(tType)
    end
end

function acHhzfSetTroopDialog2:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if(tabType==1) then
        if self.tab1==nil then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfSetTroopTab21"
            self.tab1=acHhzfSetTroopTab21:new()
            self.layerTab1=self.tab1:init(self.layerNum,self,self.isShiQu)
            self.bgLayer:addChild(self.layerTab1)
        end
    elseif(tabType==2)then
        if(self.tab2==nil)then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfSetTroopTab22"
            self.tab2=acHhzfSetTroopTab22:new()
            self.layerTab2=self.tab2:init(self.layerNum,self,self.isShiQu)
            self.bgLayer:addChild(self.layerTab2)
        end
    elseif(tabType==3)then
        if(self.tab3==nil)then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfSetTroopTab23"
            self.tab3=acHhzfSetTroopTab23:new()
            self.layerTab3=self.tab3:init(self.layerNum,self,self.isShiQu)
            self.bgLayer:addChild(self.layerTab3)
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

    for i=1,3 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
            end

            if self["tab"..i] and self["tab"..i].refresh then
                self["tab"..i]:refresh()
            end

            local fleetType = i + G_FIGHT_TYPE_hhzfb1 - 1
            if G_editLayer~=nil then
                for k,v in pairs(G_editLayer) do
                    if k==G_FIGHT_TYPE_hhzfb1 or k==G_FIGHT_TYPE_hhzfb2 or k==G_FIGHT_TYPE_hhzfb3 then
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

function acHhzfSetTroopDialog2:close(hasAnim)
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

function acHhzfSetTroopDialog2:tick()
    if self and self.bgLayer then
        for i=1,3 do
            if self["tab"..i]~=nil and self["tab"..i].tick then
                self["tab"..i]:tick()
            end
        end
    end
end

function acHhzfSetTroopDialog2:showCompleted()
    G_hideAllCommonDialog(self)
end

function acHhzfSetTroopDialog2:dispose()

    G_displayAllCommonDialog()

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
end
