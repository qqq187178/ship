-- 联合军演 防守部队
unionDrillDefenseDialog=commonDialog:new()

function unionDrillDefenseDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tab1=nil
    nc.tab2=nil
    nc.layerTab1=nil
    nc.layerTab2=nil

    return nc
end

function unionDrillDefenseDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,G_VisibleSizeHeight-tabBtnItem:getContentSize().height/2-84)
        else
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,G_VisibleSizeHeight-tabBtnItem:getContentSize().height/2-84)
        end
        if self.selectedTabIndex==index then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    -- self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    -- self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,self.panelLineBg:getContentSize().height+20))
    -- self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,20))

    -- local function eventListener(event,data)
    --     self:dealEvent(event,data)
    -- end
    -- self.eventListener=eventListener
    -- eventDispatcher:addEventListener("localWar.battle",eventListener)
end

-- function unionDrillDefenseDialog:dealEvent(event,data)
--     if(data.type=="over")then
--         self:close()
--     end
-- end

function unionDrillDefenseDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    local function realSwitchSubTab()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self.selectedTabIndex=idx
                self:tabClickColor(idx)
            else
                v:setEnabled(true)
            end
        end
        self:getDataByType(idx+1)
    end
    self.panelLineBg:setVisible(true)
    if idx==0 then
        self.panelLineBg:setVisible(false)
    end
    if idx==1 and self.tab2 and self.tab2.isChangeFleet then
        local isChangeFleet,costTanks=self.tab2:isChangeFleet()
        if isChangeFleet==true then
            local function onConfirm()
                local function saveBack()
                    realSwitchSubTab()
                end
                self.tab2:saveHandler(saveBack)
            end
            local function onCancle()
                self.tab2:refresh()
                realSwitchSubTab()
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("world_war_set_changed_fleet"),nil,self.layerNum+1,nil,nil,onCancle)
        else
            realSwitchSubTab()
        end
    else
        realSwitchSubTab()
    end
end

function unionDrillDefenseDialog:getDataByType(type)
    if(type==nil)then
        type=self.selectedTabIndex+1
    end
    if(type==1)then
        if(self.tab1==nil)then
            require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillDefenseDialogTab1"
            self.tab1=unionDrillDefenseDialogTab1:new()
            self.layerTab1=self.tab1:init(self.layerNum)
            self.bgLayer:addChild(self.layerTab1)
            if(self.selectedTabIndex==0)then
                self:switchTab(1)
            end
        else
            self:switchTab(1)
        end
    elseif(type==2)then
        if(self.tab2==nil)then
            require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillDefenseDialogTab2"
            self.tab2=unionDrillDefenseDialogTab2:new()
            self.layerTab2=self.tab2:init(self.layerNum)
            self.bgLayer:addChild(self.layerTab2)
            if(self.selectedTabIndex==1)then
                self:switchTab(2)
            end
        else
            self:switchTab(2)
        end
    end
end

function unionDrillDefenseDialog:switchTab(type)
    if type==nil then
        type=1
    end
    for i=1,2 do
        if(i==type)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function unionDrillDefenseDialog:dispose()

    -- eventDispatcher:removeEventListener("localWar.battle",self.eventListener)

    for i=1,2 do
        if (self["tab"..i]~=nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end
    self.tab1=nil
    self.tab2=nil
    self.layerTab1=nil
    self.layerTab2=nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
    end
    self.bgLayer = nil

    self = nil
end