acFqdzzDialog = commonDialog:new()

function acFqdzzDialog:new(refreshCallFunc)
    local nc = {
        layerTab1 = nil,
        layerTab2 = nil,
        layerTab3 = nil,
        
        rtTab1 = nil,
        rtTab2 = nil,
        rtTab3 = nil,

        btnLayerNum=100,
    }
    setmetatable(nc, self)
    self.__index = self
    self.refreshCallFunc=refreshCallFunc

    G_ap("public/acFqdzzV5/acFqdzzV5")
    G_ap("public/acFqdzzV6/acFqdzzV6")
    G_ap("public/acFqdzzV6/acFqdzzV6_2")
    G_ap("public/acSuperEquipLimit_6/acSuperEquipLimit_6")
    G_ap("public/acYxrq/acYxrq")
    G_ap("public/acFqdzzV5/acFqdzzV8")

    local acVo = acFqdzzVoApi:getAcVo()
    if acVo.appear == 4 then
        G_ap("public/acFqdzz4", 1)
    end

    G_ap("public/acGqlh", 1)
    G_ap("public/acSafeend", 1)
    G_ap("public/acFqdzz", 1)
    G_ap("public/acFqdzz3", 1)

    G_ap("boatImage/newUI2/newUI_build")
    
    return nc
end

-- function acFqdzzDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acFqdzzDialog:resetTab()
    local index = 0
    local tabY = self.bgSize.height - 115
    for k, v in pairs(self.allTabs) do
        local tabBtnItem = v
        if index == 0 then
            tabBtnItem:setPosition(118, tabY)
        elseif index == 1 then
            tabBtnItem:setPosition(320, tabY)
        elseif index == 2 then
            tabBtnItem:setPosition(520, tabY)
        end
        if index == self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index = index + 1
    end
    self.selectedTabIndex = 0
end

function acFqdzzDialog:resetForbidLayer()
    -- if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
    --     if (self.selectedTabIndex==1) then
    --         self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-175+70))
    --         self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 175+70))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
    --     elseif (self.selectedTabIndex==0) then
    --         self.topforbidSp:setContentSize(CCSizeMake(0, 0))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
    --     end
    -- end
end

function acFqdzzDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    local function callBack(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.bgLayer:getContentSize().width - 10, self.bgLayer:getContentSize().height - 85 - 120), nil)
    self.tv:setPosition(ccp(30, 165))
    
    -- self.panelLineBg:setAnchorPoint(ccp(0.5, 1))
    -- self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 200))
    -- self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSize.height-(G_VisibleSize.height-740)))
    self.panelLineBg:setVisible(false)
    
    self:tabClick(0)
    
    --------------------------------------------------------------
    if(allianceVoApi:isHasAlliance() == false)then
        local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
        maskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 190))
        maskBkg:setAnchorPoint(ccp(0, 0))
        maskBkg:setPosition(ccp(0, 20))
        maskBkg:setOpacity(200)
        self.bgLayer:addChild(maskBkg, 30)
        maskBkg:setTouchPriority(-(self.layerNum - 1) * 20 - 15)
        maskBkg:setIsSallow(true)
        self.maskBkg = maskBkg
        
        local maskLb = GetTTFLabel(getlocal("activity_fqdzz_need_alliance"), G_getLS(30,25))
        maskLb:setAnchorPoint(ccp(0.5, 0.5))
        maskLb:setColor(G_ColorRed)
        maskLb:setPosition(ccp(maskBkg:getContentSize().width * 0.5, maskBkg:getContentSize().height * 0.5))
        maskBkg:addChild(maskLb)
        
        local function goAllianceCallback()
            PlayEffect(audioCfg.mouseClick)
            G_goToDialog("ad",self.layerNum+1,true)
        end
        local goJoinAllianceBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", goAllianceCallback, nil, getlocal("activity_heartOfIron_goto"), G_t8)
        -- leftBtnItem:setScaleX(148 / leftBtnItem:getContentSize().width)
        -- leftBtnItem:setScaleY(64 / leftBtnItem:getContentSize().height)
        local leftBtnMenu = CCMenu:createWithItem(goJoinAllianceBtn);
        leftBtnMenu:setPosition(ccp(maskBkg:getContentSize().width * 0.5, maskBkg:getContentSize().height * 0.5-200))
        leftBtnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 20);
        maskBkg:addChild(leftBtnMenu)
    end
end

function acFqdzzDialog:tabClick(idx, isEffect)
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
    if(allianceVoApi:isHasAlliance() == false)then
        callBack()
    else
        if idx == 0 then
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.fqdzz then
                    acFqdzzVoApi:updateData(sData.data.fqdzz)
                    callBack()
                end
            end
            socketHelper:fqdzz_refresh(realSwitchSubTab)
        elseif(idx == 2)then
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.fqdzz then
                    acFqdzzVoApi:updateData(sData.data.fqdzz)
                    callBack()
                end
            end
            socketHelper:fqdzz_rankingList(allianceVoApi:getSelfAlliance().aid, realSwitchSubTab)
        elseif(idx == 1)then
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.fqdzz then
                    acFqdzzVoApi:updateData(sData.data.fqdzz)
                    callBack()
                end
            end
            socketHelper:fqdzz_refresh2(realSwitchSubTab)
        end
    end
    
end

function acFqdzzDialog:hideTabAll()
    for i = 1, 3 do
        if self then
            if (self["layerTab"..i] ~= nil) then
                self["layerTab"..i]:setPosition(ccp(999333, 0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acFqdzzDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType == nil then
        tabType = 1
    end
    self:switchTab(tabType)
end

function acFqdzzDialog:switchTab(tabType)
    if tabType == nil then
        tabType = 1
    end
    if self["rtTab"..tabType] == nil then
        local tab
        local vo = acFqdzzVoApi:getAcVo()
        -- if vo.appear==1 then
        if(tabType == 1)then
            tab = acFqdzzTab1:new()
        elseif(tabType == 2)then
            tab = acFqdzzTab2:new()
        elseif(tabType == 3)then
            tab = acFqdzzTab3:new()
        end
        -- else
        --     if(tabType==1)then
        --         tab=acFqdzzTab1_v2:new()
        --     elseif(tabType==2)then
        --         tab=acFqdzzTab2_v2:new()
        --     elseif(tabType==3)then
        --         tab=acFqdzzTab3_v2:new()
        --     end
        -- end
        self["rtTab"..tabType] = tab
        self["layerTab"..tabType] = tab:init(self.layerNum, self)
        self.bgLayer:addChild(self["layerTab"..tabType], 10)
    end
    for i = 1, 3 do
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

function acFqdzzDialog:update()
    if self.refreshCallFunc then
        self.refreshCallFunc()
    end
    if self.rtTab1 and self.rtTab1.updateUI then
        self.rtTab1:updateUI()
    end
    if self.rtTab2 and self.rtTab2.updateUI then
        self.rtTab2:updateUI()
    end
    if self.rtTab3 and self.rtTab3.updateUI then
        self.rtTab3:updateUI()
    end
end

function acFqdzzDialog:tick()
    if acFqdzzVoApi:isEnd() == true then
        self:close()
        do return end
    end
    if acFqdzzVoApi:isToday() == false then
        self:update()
        local vo = acFqdzzVoApi:getAcVo()
        if vo and vo.t then
            vo.t = G_getWeeTs(base.serverTime)
        end
    end
    if self.rtTab2 and self.rtTab2.tick then
        self.rtTab2:tick()
    end
end

function acFqdzzDialog:fastTick()
    if self.rtTab1 and self.rtTab1.updateUI then
        self.rtTab1:fastTick()
    end
end

function acFqdzzDialog:dispose()
    if self.rtTab1 then
        self.rtTab1:dispose()
    end
    if self.rtTab2 then
        self.rtTab2:dispose()
    end
    if self.rtTab3 then
        self.rtTab3:dispose()
    end
    
    self.layerTab1 = nil
    self.layerTab2 = nil
    self.layerTab3 = nil
    
    self.rtTab1 = nil
    self.rtTab2 = nil
    self.rtTab3 = nil
    if self.refreshCallFunc then
        self.refreshCallFunc()
    end

    G_rp("public/acFqdzzV5/acFqdzzV5")
    G_rp("public/acSuperEquipLimit_6/acSuperEquipLimit_6")
    G_rp("public/acYxrq/acYxrq")
    G_rp("public/acFqdzzV6/acFqdzzV6")
    G_rp("public/acFqdzzV6/acFqdzzV6_2")
    G_rp("public/acFqdzzV5/acFqdzzV8")
    local acVo = acFqdzzVoApi:getAcVo()
    if acVo.appear == 4 then
        G_ap("public/acFqdzz4", 1)
    end
    G_rp("public/acGqlh", 1)
    G_rp("public/acSafeend", 1)
    G_rp("public/acFqdzz", 1)
    G_rp("public/acFqdzz3", 1)

    G_ap("boatImage/newUI2/newUI_build")
end
