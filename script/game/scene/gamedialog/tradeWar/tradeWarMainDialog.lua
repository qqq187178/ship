
-- 贸易战 主界面
tradeWarMainDialog=commonDialog:new()

function tradeWarMainDialog:new(tabIdx,showType)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectedTabIndex = tabIdx or 0
    nc.useResetTabNew = 1
    nc.showType = showType or 1

    base.pauseSync = true

    G_ap("public/tradeWar/tradeWarImage")
    G_ap("public/tradeWar/tradeWarImage2")
    G_ap("public/tradeWar/tradeWarActionImage1")
    G_ap("public/tradeWar/tradeWarActionImage2")
    G_ap("public/tradeWar/tradeWarActionImage3")

    return nc
end

function tradeWarMainDialog:dispose()
    -- eventDispatcher:removeEventListener("dockRefit.main.refresh",self.refreshListener)
    base:removeFromNeedRefresh(self)

    for i=1,2 do
        if (self["tab"..i]~=nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/tradeWar/tradeWarImage")
    G_rp("public/tradeWar/tradeWarImage2")
    G_rp("public/tradeWar/tradeWarActionImage1")
    G_rp("public/tradeWar/tradeWarActionImage2")
    G_rp("public/tradeWar/tradeWarActionImage3")

    base.pauseSync = false

    tradeWarVoApi:removeSocket2()
end

function tradeWarMainDialog:initTableView()

    if G_isNull(self.closeBtn) == false then
        self.bgLayer:reorderChild(self.closeBtn,10)
    end

    if G_isNull(self.titleLabel) == false then
        self.bgLayer:reorderChild(self.titleLabel,10)
    end

    if G_isNull(self.specialTabBtn) == false then
        self.bgLayer:reorderChild(self.specialTabBtn,10)
    end

    G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH), "newUI_top_bg.png",CCRect(168, 1, 4, 79), CCSizeMake(G_SW, 79), {anchorCcp=ccp(0.5,1), childNum=9})

    self:switchTab(self.selectedTabIndex + 1)
    base:addNeedRefresh(self)
end

function tradeWarMainDialog:tabClick(idx)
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

function tradeWarMainDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if(tabType==1) then
        if self.tab1==nil then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarMainDialogTab1"
                self.tab1=tradeWarMainDialogTab1:new(self.showType)
                self.layerTab1=self.tab1:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab1,1)
            end
            showTab()
        end
    elseif(tabType==2)then
        if(self.tab2==nil)then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarMainDialogTab2"
                self.tab2=tradeWarMainDialogTab2:new()
                self.layerTab2=self.tab2:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab2,1)
            end
            tradeWarVoApi:requestGetRobList(showTab)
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

function tradeWarMainDialog:tick()
    for i=1,2 do
        if (self["tab"..i]~=nil and self["tab"..i].tick) then
            self["tab"..i]:tick()
        end
    end
    if G_isNull(self.allTabs[1]) == false then
        if tradeWarVoApi:getPersonTradeCanRewardNum() > 0 or tradeWarVoApi:checkShowSignUpTip() == true then
            G_addRedPointSp(self.allTabs[1],ccp(295,65))
        else
            G_removeRedPointSp(self.allTabs[1])
        end
    end
end

function tradeWarMainDialog:fastTick()
    if (self["tab2"]~=nil and self["tab2"].fastTick) then
        self["tab2"]:fastTick()
    end
end