
-- 王者之争 赛程表
kingBattleScheduleDialog=commonDialog:new()

function kingBattleScheduleDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tab1=nil
    nc.tab2=nil
    nc.tab3=nil
    nc.tab4=nil
    nc.layerTab1=nil
    nc.layerTab2=nil
    nc.layerTab3=nil
    nc.layerTab4=nil
    nc.selectedTabIndex = 0
    nc.btnLayerNum = 5
    nc.requestFlag = {0, 0}

    G_ap("public/kingBattle/kingBattleImage2")

    return nc
end

function kingBattleScheduleDialog:resetTab()
    local index=0
    local posXTb = G_getIconSequencePosx(2,(G_SW-50)/4,G_SW/2,4)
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

    self.lArrowSp = G_addSp(self.bgLayer, ccp(45, G_SH/2), "newUI_arrow_left.png", {scale=1.3, noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=10})
    self.lArrowSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(0.5, 100), CCFadeTo:create(0.5, 255))))
    self.rArrowSp = G_addSp(self.bgLayer, ccp(G_SW-45, G_SH/2), "newUI_arrow_right.png", {scale=1.3, noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=10})
    self.rArrowSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(0.5, 100), CCFadeTo:create(0.5, 255))))
    self:refreshArrowShow()
    
    local bgSp = G_addSp_noPlist(self.bgLayer, "public/kingBattle/kingBattle_banner1.png", ccp(0,G_SH-76), {anchorCcp=ccp(0,1), childNum=0})
    bgSp:setOpacity(80)
    G_addScale9Sp(self.bgLayer, ccp(0, G_SH-76), "kingBattle_topBlack.png", CCRect(0, 0, 40, 194), CCSizeMake(G_SW, 194), {anchorCcp=ccp(0,1), childNum=0})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-60,G_SH-170), 3, "kingBattle_scheduleInfo",{touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb={}, childNum=1})
end

function kingBattleScheduleDialog:refreshArrowShow()
    if G_isNull(self.lArrowSp) == false then
        self.lArrowSp:setVisible(self.selectedTabIndex ~= 0)
    end
    if G_isNull(self.rArrowSp) == false then
        self.rArrowSp:setVisible(self.selectedTabIndex ~= 0)
    end
end

function kingBattleScheduleDialog:tabClick(idx)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:refreshArrowShow()
    self:switchTab(idx+1)
end

function kingBattleScheduleDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if(tabType==1) then
        if self.tab1==nil then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleScheduleDialogTab1"
                self.tab1=kingBattleScheduleDialogTab1:new()
                self.layerTab1=self.tab1:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab1)
            end
            if self.requestFlag[1] ~= 1 then
                self.requestFlag[1] = 1
                kingBattleVoApi:requestScheduleTeam(showTab)
            else
                showTab()
            end
        end
    elseif(tabType==2)then
        if(self.tab2==nil)then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleScheduleDialogTab2"
                self.tab2=kingBattleScheduleDialogTab2:new(32)
                self.layerTab2=self.tab2:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab2)
            end
            if self.requestFlag[2] ~= 1 then
                self.requestFlag[2] = 1
                kingBattleVoApi:requestScheduleKing(showTab,true)
            else
                showTab()
            end
        end
    elseif(tabType==3)then
        if(self.tab3==nil)then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleScheduleDialogTab2"
                self.tab3=kingBattleScheduleDialogTab2:new(16)
                self.layerTab3=self.tab3:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab3)
            end
            if self.requestFlag[2] ~= 1 then
                self.requestFlag[2] = 1
                kingBattleVoApi:requestScheduleKing(showTab,true)
            else
                showTab()
            end
        end
    elseif(tabType==4)then
        if(self.tab4==nil)then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleScheduleDialogTab3"
                self.tab4=kingBattleScheduleDialogTab3:new()
                self.layerTab4=self.tab4:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab4)
            end
            if self.requestFlag[2] ~= 1 then
                self.requestFlag[2] = 1
                kingBattleVoApi:requestScheduleKing(showTab,true)
            else
                showTab()
            end
        end
    end

    for i=1,4 do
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

function kingBattleScheduleDialog:tick()
end

function kingBattleScheduleDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function kingBattleScheduleDialog:dispose()

    G_displayAllCommonDialog()

    for i=1,4 do
        if (self["tab"..i]~=nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end

    self.bgLayer = nil
    self = nil

    G_rp("public/kingBattle/kingBattleImage2")
    G_rj("public/kingBattle/kingBattle_banner1.png")
end
