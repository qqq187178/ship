
-- 王者之争 竞猜
kingBattleBetDialog=commonDialog:new()

function kingBattleBetDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tab1=nil
    nc.tab2=nil
    nc.layerTab1=nil
    nc.layerTab2=nil
    nc.selectedTabIndex = 0
    nc.btnLayerNum = 5
    
    G_ap("public/kingBattle/kingBattleImage2")

    return nc
end

function kingBattleBetDialog:resetTab()
    local index=0
    local posXTb = G_getIconSequencePosx(2,(G_SW-20)/2,G_SW/2,2)
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(posXTb[k],self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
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

    local bgSp = G_addSp_noPlist(self.bgLayer, "public/kingBattle/kingBattle_banner1.png", ccp(0,G_SH-76), {anchorCcp=ccp(0,1), childNum=0})
    bgSp:setOpacity(80)
    G_addScale9Sp(self.bgLayer, ccp(0, G_SH-76), "kingBattle_topBlack.png", CCRect(0, 0, 40, 194), CCSizeMake(G_SW, 194), {anchorCcp=ccp(0,1), childNum=0})

    local paramTb = {nil,nil,nil,nil,{kingBattleVoApi:getCfg("stakeLimit"),kingBattleVoApi:getCfg("stakePer")},{kingBattleVoApi:getCfg("firstBet"),kingBattleVoApi:getCfg("addBet")}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-35,G_SH-180), 7, "kingBattle_betInfo",{touchNum=7,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=1})
    local function showRecordHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        kingBattleVoApi:showBetRecordSD(self.layerNum+1)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-85, G_SH-180), nil, "kingBattle_btnRecord.png","kingBattle_btnRecord.png", showRecordHandler, {anchorCcp=ccp(0.5,0.5), touchNum=7, childNum=1})

    kingBattleVoApi:setBetHasNew()
end

function kingBattleBetDialog:tabClickColor(idx)
    if idx == 1 and kingBattleVoApi:getBattleStatus() ~= 2 then
        G_showTipsDialog(getlocal("kingBattle_betPrompt1"))
        do return end
    end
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

function kingBattleBetDialog:tabClick(idx)
    if idx == 1 and kingBattleVoApi:getBattleStatus() ~= 2 then
        G_showTipsDialog(getlocal("kingBattle_betPrompt1"))
        do return end
    end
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

function kingBattleBetDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if(tabType==1) then
        if self.tab1==nil then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleBetDialogTab1"
                self.tab1=kingBattleBetDialogTab1:new()
                self.layerTab1=self.tab1:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab1)
            end
            showTab()
        end
    elseif(tabType==2)then
        if(self.tab2==nil)then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleBetDialogTab2"
                self.tab2=kingBattleBetDialogTab2:new()
                self.layerTab2=self.tab2:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab2)
            end
            showTab()
        end
    end

    for i=1,2 do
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

function kingBattleBetDialog:tick()
end

function kingBattleBetDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function kingBattleBetDialog:dispose()

    G_displayAllCommonDialog()

    for i=1,2 do
        if (self["tab"..i]~=nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end

    self.bgLayer = nil
    self = nil

    G_rp("public/kingBattle/kingBattleImage2")
    G_rj("public/kingBattle/kingBattle_banner1.png")
end
