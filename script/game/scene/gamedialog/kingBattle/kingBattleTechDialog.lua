
-- 王者之争 科技
kingBattleTechDialog=commonDialog:new()

function kingBattleTechDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tabNum = 3
    nc.selectedTabIndex = 0
    nc.btnLayerNum = 5

    G_ap("public/kingBattle/kingBattleImage2")
    G_ap("public/warAirShip/warAirShip_techIcon", 1)
    G_ap("public/acXzzz/acXzzzEff")
    return nc
end

function kingBattleTechDialog:resetTab()
    local index=0
    local posXTb = G_getIconSequencePosx(2,(G_SW-30)/self.tabNum,G_SW/2,self.tabNum)
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(posXTb[k],self.bgSize.height-tabBtnItem:getContentSize().height/2-85)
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

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-60,G_SH-175), 6, "kingBattle_techInfo",{touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb={}, childNum=1})    

    local function btnHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        kingBattleVoApi:showTechEnergyProduceSD(self.layerNum+1,self)
    end

    -- 加工炉
    self.energyBtnItem = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-70,70), nil, "kingBattle_energyBtn.png","kingBattle_energyBtn.png", btnHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=10, touchNum=8})

    base:addNeedRefresh(self)
end

function kingBattleTechDialog:tabClick(idx)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:switchTab(idx+1)
end

function kingBattleTechDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if(tabType==1) then
        if self.tab1==nil then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleTechDialogTab1"
                self.tab1=kingBattleTechDialogTab1:new(1)
                self.layerTab1=self.tab1:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab1)
            end
            showTab()
        end
    elseif(tabType==2)then
        if(self.tab2==nil)then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleTechDialogTab1"
                self.tab2=kingBattleTechDialogTab1:new(2)
                self.layerTab2=self.tab2:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab2)
            end
            showTab()
        end
    elseif(tabType==3)then
        if(self.tab3==nil)then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleTechDialogTab1"
                self.tab3=kingBattleTechDialogTab1:new(3)
                self.layerTab3=self.tab3:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab3)
            end
            showTab()
        end
    end

    for i=1,self.tabNum do
        if(i==tabType)then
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

function kingBattleTechDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    
    for i = 1, 3, 1 do
        if self["tab"..i] and self["tab"..i].tick then
            self["tab"..i]:tick()
        end
    end

    if G_isNull(self.energyBtnItem) == false then
        local v = self.energyBtnItem
        if kingBattleVoApi:checkHeaterCanCollet() == true or kingBattleVoApi:checkHeaterIsIdle() == true then
            G_addRedPointSp(v,ccp(72,58))
        else
            G_removeRedPointSp(v)
        end
    end
end

function kingBattleTechDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function kingBattleTechDialog:dispose()

    base:removeFromNeedRefresh(self)

    G_displayAllCommonDialog()

    for i=1,self.tabNum do
        if (self["tab"..i]~=nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end

    self.bgLayer = nil
    self = nil

    G_rp("public/kingBattle/kingBattleImage2")
    G_rp("public/warAirShip/warAirShip_techIcon", 1)
    G_rp("public/acXzzz/acXzzzEff")
    G_rj("public/kingBattle/kingBattle_banner1.png")
end
