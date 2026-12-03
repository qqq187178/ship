--女神装备主面板（202 2 服）
acNszbDialog = commonDialog:new()

function acNszbDialog:new()
    local nc = {
        layerTab1 = nil,
        layerTab2 = nil,
        
        rtTab1 = nil,
        rtTab2 = nil,
    }
    
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acNszbDialog:resetTab()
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
end

function acNszbDialog:resetForbidLayer()
    if self and self.topforbidSp then
        local topH
        if (self.selectedTabIndex == 1) then
            topH = 340
        elseif (self.selectedTabIndex == 0) then
            topH = 10
        end
        self.topforbidSp:setPosition(ccp(0, G_VisibleSizeHeight-topH))
        self.topforbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, topH))
        -- self.topforbidSp:setVisible(true)
    end
end

function acNszbDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.panelLineBg:setVisible(false)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local backSprite=CCSprite:create("public/acNszbBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setPosition(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 160)
    self.bgLayer:addChild(backSprite)
    
    -- local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),G_t21)
    -- timeTime:setAnchorPoint(ccp(0.5,1))
    -- timeTime:setPosition(ccp(420, backSprite:getContentSize().height-10))
    -- backSprite:addChild(timeTime)
    local vo = acNszbVoApi:getAcVo()

    local timeStr = acNszbVoApi:getTimeStr()
    local timeLabel = GetTTFLabel(timeStr, 20)
    timeLabel:setAnchorPoint(ccp(0, 1))
    -- timeLabel:setPosition(timeTime:getPositionX(),timeTime:getPositionY()-timeTime:getContentSize().height-5)
    timeLabel:setPosition(ccp(240, backSprite:getContentSize().height-10))
    backSprite:addChild(timeLabel)

    local function showInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr={}
        for i=1,4 do
            if (i == 2 or i == 4) and vo.cfgIndex and vo.cfgIndex >= 2 then
                table.insert(tabStr,getlocal("ac_nszb_info_v2_"..i))
            else
                table.insert(tabStr,getlocal("ac_nszb_info"..i))
            end
        end
        
        local titleStr=getlocal("ac_nszb_recharge_title")
        if vo.cfgIndex and vo.cfgIndex >= 2 then
            titleStr=getlocal("ac_nszb_recharge_title_v2")
        end
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,titleStr,tabStr,nil,25)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,11,nil,nil)
    infoItem:setScale(0.8)
    local infoBtn=CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(ccp(G_VisibleSizeWidth-50,backSprite:getContentSize().height-30))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    backSprite:addChild(infoBtn)
    
    local descStr = getlocal("ac_nszb_desc")
    if vo and vo.cfgIndex >= 2 then
        descStr = getlocal("ac_nszb_desc_v2")
    end
    local desTv, desLabel = G_LabelTableView(CCSizeMake(345, 100), descStr, G_t5, kCCTextAlignmentLeft)
    backSprite:addChild(desTv)
    desTv:setPosition(250,50)
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    
    local function callBack()
        self.initFlag = true
        self:tabClick()
    end
    acNszbVoApi:refreshData(callBack)
end

function acNszbDialog:tabClick(idx)
    if idx then
        PlayEffect(audioCfg.mouseClick)
    end

    self:switchTab(self.selectedTabIndex+1)

    self:resetForbidLayer()
end


function acNszbDialog:switchTab(tabType)
    if tabType == nil then
        tabType = 1
    end
    if self["rtTab"..tabType] == nil then
        local tab
        if(tabType == 1)then
            local function gotoFun()
                self:gotoTab1()
            end
            tab = acNszbTab1:new(gotoFun)
        elseif(tabType == 2)then
            tab = acNszbTab2:new()
        end
        self["rtTab"..tabType] = tab
        self["layerTab"..tabType] = tab:init(self.layerNum, self)
        self.bgLayer:addChild(self["layerTab"..tabType], 10)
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

function acNszbDialog:tick()
    local vo=acNszbVoApi:getAcVo()
    if vo and activityVoApi:isStart(vo) == true then
        if self.initFlag == true and acNszbVoApi:checkIfNeedRefreshAcData() == true then
            acNszbVoApi:setRefreshTs()
            local function refreshBack( ... )
                self:update()
            end
            acNszbVoApi:refreshData(refreshBack)
        end
    else
        self:close()
    end
end

function acNszbDialog:update()
    local acVo = acNszbVoApi:getAcVo()
    if acVo and activityVoApi:isStart(acVo) == true then
        if self ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            if self.rtTab1 and self.rtTab1.updateUI then
                self.rtTab1:updateUI()
            end
            if self.rtTab2 and self.rtTab2.updateUI then
                self.rtTab2:updateUI()
            end
        end
    end
end

function acNszbDialog:dispose()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acNszbBkg.jpg")
    if self.rtTab1 then
        self.rtTab1:dispose()
        self.rtTab1 = nil
    end
    if self.rtTab2 then
        self.rtTab2:dispose()
        self.rtTab2 = nil
    end
    self.initFlag = nil
    self.layerTab1 = nil
    self.layerTab2 = nil   
end
