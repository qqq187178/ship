-- 军营箱子特卖 活动主界面
acJyxzDialog=commonDialog:new()

function acJyxzDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=11,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acJyxz/acJyxzImages")
    G_ap("public/acBbw/acBbwImages2021")

    return nc
end

function acJyxzDialog:resetTab()
    local btnW1=298
    local midW1=2
    local sx=G_getCenterSx(self.bgSize.width, btnW1, 2, midW1)
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(sx + index * (btnW1 + midW1),self.bgSize.height-35-80)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
end

-- 刷新红点展示
function acJyxzDialog:refreshRedBg()
    local show_tab1=acJyxzVoApi:hasGiftR()
    local show_tab2=acJyxzVoApi:hasRankR()
    self:setIconTipVisibleByIdx(show_tab1, 1)
    self:setIconTipVisibleByIdx(show_tab2, 2)
end

function acJyxzDialog:initTableView()
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    
    local function realShow()
        self:initContent()
        self:refreshRedBg()

    end
    -- acJyxzVoApi:requestInitData(realShow)
    realShow()

    local function getRankCallBack()
        self:refreshRedBg()
    end
    acJyxzVoApi:getRank(getRankCallBack)
end

function acJyxzDialog:initContent()
    self:tabClick(0)
end

function acJyxzDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end

    local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self:getDataByIdx(idx+1)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
        end
    end
    callBack()
end

function acJyxzDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acJyxzDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end

    if tabType == 2 then -- 请求排行数据
        local function reqCallFunc(rankInfo)
            self:switchTab(tabType, rankInfo)
        end
        acJyxzVoApi:getRank(reqCallFunc)
    else
        self:switchTab(tabType)
    end
end

function acJyxzDialog:switchTab(tabType, rankInfo)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acJyxzTab1:new()
        elseif(tabType==2)then
            tab=acJyxzTab2:new()
        end
        self["acTab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1, 2 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
                if self["acTab"..tabType].updateUI then
                    self["acTab"..tabType]:updateUI(rankInfo)
                end
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function acJyxzDialog:tick()
    if acJyxzVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        self:refreshRedBg()
        for i=1,2 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

function acJyxzDialog:update()
    
end

function acJyxzDialog:dispose()
    G_rp("public/acJyxz/acJyxzImages")
    G_rp("public/acBbw/acBbwImages2021")

    self.layerNum = nil

    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.acTab1=nil
    self.acTab2=nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end

