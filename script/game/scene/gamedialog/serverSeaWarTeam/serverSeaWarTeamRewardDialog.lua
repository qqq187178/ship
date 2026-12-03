
-- 海域争霸 奖励界面
serverSeaWarTeamRewardDialog=commonDialog:new()

function serverSeaWarTeamRewardDialog:new(targetInfo,parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tab1=nil
    nc.tab2=nil

    nc.layerTab1=nil
    nc.layerTab2=nil

    nc.selectedTabIndex = 0

    G_ap("public/serverSeaWarTeam/serverSeaWarTeamImage3")

    return nc
end

function serverSeaWarTeamRewardDialog:resetTab()

    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(G_SW/4+7,self.bgSize.height-tabBtnItem:getContentSize().height/2-75)
        else
            tabBtnItem:setPosition(G_SW/4*3-7,self.bgSize.height-tabBtnItem:getContentSize().height/2-75)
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

    base:addNeedRefresh(self)
end

function serverSeaWarTeamRewardDialog:tabClick(idx)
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

function serverSeaWarTeamRewardDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if(tabType==1) then
        if self.tab1==nil then
            require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamRewardDialogTab1"
            self.tab1=serverSeaWarTeamRewardDialogTab1:new()
            self.layerTab1=self.tab1:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab1)
        end
    elseif(tabType==2)then
        if(self.tab2==nil)then
            require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamRewardDialogTab2"
            self.tab2=serverSeaWarTeamRewardDialogTab2:new()
            self.layerTab2=self.tab2:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab2)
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

function serverSeaWarTeamRewardDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    self:setNewIconTipVisibleByIdx(serverSeaWarTeamVoApi:checkTaskCanReward(),2)
end

function serverSeaWarTeamRewardDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function serverSeaWarTeamRewardDialog:dispose()

    G_displayAllCommonDialog()
    base:removeFromNeedRefresh(self)

    for i=1,2 do
        if (self["tab"..i]~=nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end

    self.tab1=nil
    self.tab2=nil
    self.layerTab1=nil
    self.layerTab2=nil
    self.bgLayer = nil
    self = nil

    G_rp("public/serverSeaWarTeam/serverSeaWarTeamImage3")
end
