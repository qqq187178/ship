-- 抵抗叛军主界面
defenceEnemyMainDialog=commonDialog:new()

function defenceEnemyMainDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=100,
    }
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function defenceEnemyMainDialog:resetTab()
    local btnW1=298
    local midW1=2
    local sx=G_getCenterSx(self.bgSize.width, btnW1, 2, midW1)

    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(sx + index * (btnW1 + midW1), self.bgSize.height - G_getH(tabBtnItem) / 2 - 80)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
end

function defenceEnemyMainDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)

    local function refreshListener(event,data)
        -- 团长开启活动，刷新数据
        if data and data.defenemy and data.defenemy==1 then
            local function requestEnd()
                local function callBack()
                end
                defenceEnemyVoApi:requestUserData(callBack)
            end
            defenceEnemyVoApi:requestAllianceData(requestEnd)
        end

    end
    -- 监听战报数据,有此事件说明护航舰队被攻击，刷新护航舰队
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("defenceEnemy.openAc.request",refreshListener)

end

function defenceEnemyMainDialog:tabClick(idx,isEffect)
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
            local lb=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            -- if v:getTag() == self.selectedTabIndex then
            --     lb:setColor(ccc3(245, 241, 171))
            -- else
            --     lb:setColor(ccc3(139, 137, 148))
            -- end
        end
    end
    callBack()
end

function defenceEnemyMainDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function defenceEnemyMainDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function defenceEnemyMainDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=defenceEnemyTab1:new()
        elseif(tabType==2)then
            tab=defenceEnemyTab2:new()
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

function defenceEnemyMainDialog:tick()
    if self and self.bgLayer then
        for i=1,2 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end

        -- 页签红点
        local rewardTb = defenceEnemyVoApi:checkHasPReward() -- 个人积分奖励
        self:setIconTipVisibleByIdx((SizeOfTable(rewardTb) > 0), 1)

        -- 军团任务奖励、军团积分奖励
        local flag = defenceEnemyVoApi:checkHasTab2Reward()
        if flag == false then
            flag = defenceEnemyVoApi:checkIsdeny()
        end
        self:setIconTipVisibleByIdx(flag, 2)
    end
end

function defenceEnemyMainDialog:fastTick()
    if self and self.bgLayer then
        for i=1,2 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:fastTick()
            end
        end
    end
end

function defenceEnemyMainDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
end

function defenceEnemyMainDialog:dispose()

    eventDispatcher:removeEventListener("defenceEnemy.openAc.request",self.refreshListener)
    self.refreshListener = nil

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