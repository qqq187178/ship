
-- 狭路相逢 部署信息界面(三条路分别有哪些玩家，军团长操作团员换线界面)
narrowBattleTeamInfoDialog=commonDialog:new()

function narrowBattleTeamInfoDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tabNum = 3
    nc.selectedTabIndex = 0

    return nc
end

function narrowBattleTeamInfoDialog:resetTab()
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
end

function narrowBattleTeamInfoDialog:tabClick(idx)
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

function narrowBattleTeamInfoDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if(tabType==1) then
        if self.tab1==nil then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleTeamInfoDialogTab"
                self.tab1=narrowBattleTeamInfoDialogTab:new(tabType)
                self.layerTab1=self.tab1:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab1)
            end
            showTab()
        end
    elseif(tabType==2)then
        if(self.tab2==nil)then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleTeamInfoDialogTab"
                self.tab2=narrowBattleTeamInfoDialogTab:new(tabType)
                self.layerTab2=self.tab2:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab2)
            end
            showTab()
        end
    elseif(tabType==3)then
        if(self.tab3==nil)then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleTeamInfoDialogTab"
                self.tab3=narrowBattleTeamInfoDialogTab:new(tabType)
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

function narrowBattleTeamInfoDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function narrowBattleTeamInfoDialog:dispose()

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
