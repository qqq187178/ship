-- 下水试航 活动主界面
acXsshDialog=commonDialog:new()

function acXsshDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=11,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acXssh/acXsshImages")
    G_ap("public/acXssh/acXsshEff1")
    G_ap("public/acBbw/acBbwImages2021")

    return nc
end

function acXsshDialog:resetTab()
    local btnW1=200
    local midW1=2
    local sx=G_getCenterSx(G_SW, btnW1, 3, midW1)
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
function acXsshDialog:refreshRedBg()
    local show_tab1=acXsshVoApi:hasScoreR() -- 评分奖励
    local show_tab2=acXsshVoApi:hasGiftR() -- 礼包奖励
    local show_tab3=acXsshVoApi:hasRankR() -- 排行奖励
    self:setIconTipVisibleByIdx(show_tab1, 1)
    self:setIconTipVisibleByIdx(show_tab2, 2)
    self:setIconTipVisibleByIdx(show_tab3, 3)
end

function acXsshDialog:initTableView()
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
        local function getRankCallBack()
            self:initContent()
            self:refreshRedBg()
        end
        -- acXsshVoApi:getRank(getRankCallBack)
        getRankCallBack()
    end
    acXsshVoApi:requestInitData(realShow)
end

function acXsshDialog:initContent()
    self:tabClick(0)
end

function acXsshDialog:tabClick(idx,isEffect)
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

function acXsshDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acXsshDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end

    if tabType == 3 then -- 请求排行数据
        local function reqCallFunc(rankInfo)
            self:switchTab(tabType, rankInfo)
        end
        acXsshVoApi:getRank(reqCallFunc)
    else
        self:switchTab(tabType)
    end
end

function acXsshDialog:switchTab(tabType, rankInfo)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acXsshTab1:new()
        elseif(tabType==2)then
            tab=acXsshTab2:new()
        elseif(tabType==3)then
            tab=acXsshTab3:new()
        end
        self["acTab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1, 3 do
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

function acXsshDialog:tick()
    local vo=acXsshVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then
        if self then
            self:close()
            do return end
        end
    end
    if self and self.bgLayer then
        self:refreshRedBg()
        for i=1,3 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

function acXsshDialog:update()
    
end

function acXsshDialog:dispose()
    G_rp("public/acXssh/acXsshImages")
    G_rp("public/acXssh/acXsshEff1")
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