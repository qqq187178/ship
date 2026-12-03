
-- 活动 汤圆抽奖
acTycjDialog=commonDialog:new()

function acTycjDialog:new()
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

    G_ap("public/acTycj/acTycjImage")

    local vo=acTycjVoApi:getAcVo()
    if vo and vo.appear == 2 then
        G_ap("public/acTycj/acTycjImage_v2")
    end
    return nc
end

function acTycjDialog:resetTab()

    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(G_SW/4-45,self.bgSize.height-tabBtnItem:getContentSize().height/2-75)
        elseif index==1 then
            tabBtnItem:setPosition(G_SW/2,self.bgSize.height-tabBtnItem:getContentSize().height/2-75)
        else
            tabBtnItem:setPosition(G_SW/4*3+45,self.bgSize.height-tabBtnItem:getContentSize().height/2-75)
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

function acTycjDialog:initTableView()
    local function requestCallBack()
        self:tabClick(0)
        base:addNeedRefresh(self)
    end
    acTycjVoApi:requestInit(requestCallBack)
end

function acTycjDialog:tabClick(idx)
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

function acTycjDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if(tabType==1) then
        if self.tab1==nil then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acTycjDialogTab1"
            self.tab1=acTycjDialogTab1:new()
            self.layerTab1=self.tab1:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab1)
        end
    elseif(tabType==2)then
        if(self.tab2==nil)then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acTycjDialogTab2"
            self.tab2=acTycjDialogTab2:new()
            self.layerTab2=self.tab2:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab2)
        end
    elseif(tabType==3)then
        if(self.tab3==nil)then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acTycjDialogTab3"
            self.tab3=acTycjDialogTab3:new()
            self.layerTab3=self.tab3:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab3)
        end
    end

    for i=1,3 do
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

function acTycjDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end

    for i=1,3 do
        if (self["tab"..i]~=nil and self["tab"..i].tick) then
            self["tab"..i]:tick()
        end
    end

    self:setNewIconTipVisibleByIdx(acTycjVoApi:checkTaskCanReward(), 2)
end

function acTycjDialog:dispose()

    base:removeFromNeedRefresh(self)

    for i=1,3 do
        if (self["tab"..i]~=nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end

    self.tab1=nil
    self.tab2=nil
    self.tab3=nil
    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    self.bgLayer = nil
    self = nil

    G_rp("public/acTycj/acTycjImage")

    local vo=acTycjVoApi:getAcVo()
    if vo and vo.appear == 2 then
        G_rp("public/acTycj/acTycjImage_v2")
    end
end
