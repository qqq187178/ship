acCzzjDialog = commonDialog:new()

function acCzzjDialog:new()
    local nc = {
        layerTab1 = nil, 
        layerTab2 = nil, 

        rtTab1 = nil, 
        rtTab2 = nil, 
    }
    setmetatable(nc, self)
    self.__index = self
    self.btnLayerNum = 2
    G_ap("public/acCzzj/acCzzj")
    G_ap("public/supplyShop/supplyShopImages")
    return nc
end

-- function acCzzjDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acCzzjDialog:fastTick()
    -- if self.rtTab1 and self.rtTab1.updateUI then
    --     self.rtTab1:fastTick()
    -- end
end

function acCzzjDialog:resetTab()
    local index = 0
    for k, v in pairs(self.allTabs) do
        local tabBtnItem = v
        if index == 0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 20, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 80)
        elseif index == 1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 24 + tabBtnItem:getContentSize().width, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 80)
        end
        if index == self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end 
        index = index + 1
    end
    self.selectedTabIndex = 0
end

function acCzzjDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        if (self.selectedTabIndex == 1) then
            self.topforbidSp:setPosition(ccp(0, self.bgLayer:getContentSize().height - 175 + 70))
            self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 175 + 70))
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
        elseif (self.selectedTabIndex == 0) then
            self.topforbidSp:setContentSize(CCSizeMake(0, 0))
            self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
        end
    end
end

function acCzzjDialog:initTableView()

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local acVo = acCzzjVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setColor(ccc3(101,227,254))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 186))
    self.bgLayer:addChild(messageLabel,2)


    -- local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_czzj_tab2_desc"), G_t5, kCCTextAlignmentLeft)
    -- self.bgLayer:addChild(desTv,2)
    -- desTv:setPosition(ccp(60, G_VisibleSizeHeight - 257))
    -- desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    -- desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setFontSize(20)
    -- self.desLabel = desLabel

    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    local function callBack(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.bgLayer:getContentSize().width - 10, self.bgLayer:getContentSize().height - 85 - 120), nil)
    self.tv:setPosition(ccp(30, 165))

    self:tabClick(0)

    local tb = {childNum = 5,anchorCcp = ccp(1, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum,ccp(G_SW - 5, G_SH-197), 3, "activity_czzj_notice",tb)
end

function acCzzjDialog:tabClick(idx, isEffect)
    if isEffect == false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        for k, v in pairs(self.allTabs) do
            if v:getTag() == idx then
                v:setEnabled(false)
                self:getDataByIdx(idx + 1)
                self.selectedTabIndex = idx
            else
                v:setEnabled(true)
            end
        end
    end
    if idx == 0 then
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.czzj then
                print_r(sData, "czzj_refresh")
                acCzzjVoApi:updateData(sData.data.czzj)
                callBack()
            end
        end
        socketHelper:czzj_refresh(realSwitchSubTab)
    else
        callBack()
    end
end

function acCzzjDialog:hideTabAll()
    for i = 1, 2 do
        if self then
            if (self["layerTab"..i] ~= nil) then
                self["layerTab"..i]:setPosition(ccp(999333, 0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acCzzjDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType == nil then
        tabType = 1
    end
    self:switchTab(tabType)
end

function acCzzjDialog:switchTab(tabType)
    if tabType == nil then
        tabType = 1
    end
    if self["rtTab"..tabType] == nil then
        local tab
        if(tabType == 1)then
            tab = acCzzjTab1:new()
        elseif(tabType == 2)then
            tab = acCzzjTab2:new()
        end
        self["rtTab"..tabType] = tab
        self["layerTab"..tabType] = tab:init(self.layerNum, self)
        self.bgLayer:addChild(self["layerTab"..tabType], 1)
    end
    for i = 1, 2 do
        if(i == tabType)then
            if(self["layerTab"..i] ~= nil)then
                self["layerTab"..i]:setPosition(ccp(0, 0))
                self["layerTab"..i]:setVisible(true)
                if self["rtTab"..tabType].updateUI then
                    self["rtTab"..tabType]:updateUI()
                end
            end
        else
            if(self["layerTab"..i] ~= nil)then
                self["layerTab"..i]:setPosition(ccp(999333, 0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function acCzzjDialog:gotoTab1()
    self:tabClick(0)
end

function acCzzjDialog:update()
    if self.rtTab1 and self.rtTab1.updateUI then
        self.rtTab1:updateUI()
    end
    if self.rtTab2 and self.rtTab2.updateUI then
        self.rtTab2:updateUI()
    end
end

function acCzzjDialog:tick()
    if acCzzjVoApi:isEnd() == true then
        self:close()
        do return end
    end
    -- if acCzzjVoApi:isToday()==false then
    --     self:update()
    --     local vo=acCzzjVoApi:getAcVo()
    --     if vo and vo.t then
    --         vo.t=G_getWeeTs(base.serverTime)
    --     end
    -- end
end

function acCzzjDialog:dispose()
    G_rp("public/acCzzj/acCzzj")
    G_rp("public/supplyShop/supplyShopImages")
    if self.rtTab1 then
        self.rtTab1:dispose()
    end
    if self.rtTab2 then
        self.rtTab2:dispose()
    end

    self.layerTab1 = nil
    self.layerTab2 = nil
    self.layerTab3 = nil
    
    self.rtTab1 = nil
    self.rtTab2 = nil
end
