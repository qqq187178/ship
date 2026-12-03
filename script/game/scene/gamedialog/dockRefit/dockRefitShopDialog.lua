
-- 船坞改造厂 商店和抽奖
dockRefitShopDialog=commonDialog:new()

function dockRefitShopDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectedTabIndex = 0

    G_ap("public/dockRefit/dockRefitImage2")
    return nc
end

function dockRefitShopDialog:resetTab()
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

    base:addNeedRefresh(self)
end

function dockRefitShopDialog:tabClick(idx)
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

function dockRefitShopDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if(tabType==1) then
        if self.tab1==nil then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/dockRefit/dockRefitShopDialogTab1"
                self.tab1=dockRefitShopDialogTab1:new()
                self.layerTab1=self.tab1:init(self.layerNum,self,tabType)
                self.bgLayer:addChild(self.layerTab1)
            end
            showTab()
        end
    elseif(tabType==2)then
        if(self.tab2==nil)then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/dockRefit/dockRefitShopDialogTab2"
                self.tab2=dockRefitShopDialogTab2:new()
                self.layerTab2=self.tab2:init(self.layerNum,self,tabType)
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

function dockRefitShopDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self.allTabs and self.allTabs[2] then
        if dockRefitVoApi:checkLotteryCanFreeAndReward() == true then
            G_addRedPointSp(self.allTabs[2],ccp(295,67))
        else
            G_removeRedPointSp(self.allTabs[2])
        end
    end
    for i=1,2 do
        if (self["tab"..i]~=nil and self["tab"..i].tick) then
            self["tab"..i]:tick()
        end
    end
end

function dockRefitShopDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function dockRefitShopDialog:dispose()
    base:removeFromNeedRefresh(self)
    G_displayAllCommonDialog()

    for i=1,2 do
        if (self["tab"..i]~=nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end

    self.bgLayer = nil
    self = nil
    G_rp("public/dockRefit/dockRefitImage2")
end