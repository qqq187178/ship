acTzjhDialog=commonDialog:new()

function acTzjhDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=11,
    }
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1 -- 使用新的重置页签方法 resetTabNew

    return nc
end

-- 刷新红点展示
function acTzjhDialog:refreshRedBg()
    -- 日常任务活跃奖励
    local hasR1=acTzjhVoApi:hasDailyTaskR()
    self:setIconTipVisibleByIdx(hasR1, 1)
    -- 每日馈赠
    local hasR=acTzjhVoApi:hasFreeGift()
    if hasR == false then
        hasR = acTzjhVoApi:hasOthterReward()
    end
    self:setIconTipVisibleByIdx(hasR, 2)
end

function acTzjhDialog:resetTabNew()
    self.panelLineBg:setVisible(false)
    self.selectedTabIndex = 0

    if self.closeBtn and G_isNull(self.closeBtn) == false then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-9)
    end

    if self.specialTabBtn and G_isNull(self.specialTabBtn) == false then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-9)
    end

    local tabNum = #self.allTabs
    local posXTb = G_getIconSequencePosx(2, (G_SW-20)/tabNum, G_SW/2, tabNum)
    for k,v in pairs(self.allTabs) do
        v:setPosition(posXTb[k], G_SH-v:getContentSize().height/2-79)
        if (k-1) == self.selectedTabIndex then
            v:setEnabled(false)
        end
    end
end

function acTzjhDialog:initTableView()
    G_ap("public/acTzjh/acTzjhImages")
    G_ap("public/acMmmy/acMmmy1")
    G_ap("public/acSykt/acSykt")
    G_ap("public/acSykt/acSykt2")

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    
    local function realShow()
        self:initContent()
        self:refreshRedBg()
    end
    acTzjhVoApi:requestInitData(realShow)

    local function sysTipRefresh(event,data)
        self:update()
    end
    self.sysTipRefreshListener=sysTipRefresh
    eventDispatcher:addEventListener("player.sys.tipRefresh",sysTipRefresh)
end

function acTzjhDialog:initContent()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
end

function acTzjhDialog:tabClick(idx,isEffect)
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

function acTzjhDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acTzjhDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acTzjhDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acTzjhTab1:new()
        elseif(tabType==2)then
            tab=acTzjhTab2:new()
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
                    self["acTab"..tabType]:updateUI()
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

function acTzjhDialog:tick()
    if acTzjhVoApi:acIsStop()==true then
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

function acTzjhDialog:update()
    if acTzjhVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    for i=1,2 do
        if self["acTab"..i]~=nil and self["acTab"..i].updateUI then
            self["acTab"..i]:updateUI()
        end
    end
end

function acTzjhDialog:dispose()
    if self.sysTipRefreshListener then
        eventDispatcher:removeEventListener("player.sys.tipRefresh",self.sysTipRefreshListener)
        self.sysTipRefreshListener=nil
    end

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

    G_rp("public/acTzjh/acTzjhImages")
    G_rp("public/acMmmy/acMmmy1")
    G_rp("public/acSykt/acSykt")
    G_rp("public/acSykt/acSykt2")

end

