
-- 狭路相逢 规则 奖励 排行 
narrowBattleInfoDialog=commonDialog:new()

function narrowBattleInfoDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tabNum = 3
    nc.selectedTabIndex = 0

    return nc
end

function narrowBattleInfoDialog:resetTab()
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

    -- base:addNeedRefresh(self)
end

function narrowBattleInfoDialog:tabClick(idx)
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

function narrowBattleInfoDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if(tabType==1) then
        if self.tab1==nil then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleInfoDialogTabRule"
                self.tab1=narrowBattleInfoDialogTabRule:new(1)
                self.layerTab1=self.tab1:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab1)
            end
            showTab()
        end
    elseif(tabType==2)then
        if(self.tab2==nil)then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleInfoDialogTabReward"
                self.tab2=narrowBattleInfoDialogTabReward:new(2)
                self.layerTab2=self.tab2:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab2)
            end
            showTab()
        end
    elseif(tabType==3)then
        if(self.tab3==nil)then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleInfoDialogTabRank"
                self.tab3=narrowBattleInfoDialogTabRank:new()
                self.layerTab3=self.tab3:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab3)
            end
            narrowBattleVoApi:requestRankList(showTab)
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

function narrowBattleInfoDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    -- if self.tab1 and self.tab1.tick then
    --     self.tab1:tick()
    -- end
    -- if self.tab2 and self.tab2.tick then
    --     self.tab2:tick()
    -- end
    -- if self.allTabs and self.allTabs[3] then
    --     local v = self.allTabs[3]
    --     if kingBattleVoApi:checkHeaterCanCollet() == true or kingBattleVoApi:checkHeaterIsIdle() == true then
    --         G_addRedPointSp(v)
    --     else
    --         G_removeRedPointSp(v)
    --     end
    -- end
end

function narrowBattleInfoDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function narrowBattleInfoDialog:dispose()

    -- base:removeFromNeedRefresh(self)

    G_displayAllCommonDialog()

    for i=1,self.tabNum do
        if (self["tab"..i]~=nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end

    self.bgLayer = nil
    self = nil

    G_rj("public/kingBattle/kingBattle_banner1.png")
end
