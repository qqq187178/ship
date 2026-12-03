acXpdhDialog = commonDialog:new()

function acXpdhDialog:new()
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

function acXpdhDialog:resetTab()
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

function acXpdhDialog:resetForbidLayer()
    if self and self.topforbidSp then
        local topH
        if (self.selectedTabIndex == 1) then
            topH = 340 + 60
        elseif (self.selectedTabIndex == 0) then
            topH = 340
        end
        self.topforbidSp:setPosition(ccp(0, G_VisibleSizeHeight-topH))
        self.topforbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, topH))
        -- self.topforbidSp:setVisible(true)
    end
end

function acXpdhDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.panelLineBg:setVisible(false)
    local version = acXpdhVoApi:getVersion()
    local bgPic
    if version > 1 then
        bgPic = "public/acXpdhBkg_v"..version..".jpg"
    else
        bgPic = "public/acXpdhBkg.jpg"
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local backSprite=CCSprite:create(bgPic)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setPosition(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 160)
    self.bgLayer:addChild(backSprite)
    
    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),G_t21)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setPosition(ccp(420, backSprite:getContentSize().height-10))
    backSprite:addChild(timeTime)
    
    local acVo = acXpdhVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local timeLabel = GetTTFLabel(timeStr, G_t21)
    timeLabel:setAnchorPoint(ccp(0.5, 1))
    timeLabel:setPosition(timeTime:getPositionX(),timeTime:getPositionY()-timeTime:getContentSize().height-5)
    backSprite:addChild(timeLabel)

    local function showInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr={}
        local types = acXpdhVoApi:getTypes()
        for i=1,4 do
            if types == 1 then
                if version > 1 then
                    table.insert(tabStr,getlocal("ac_xpdh_info"..i.."_v"..version))
                else
                    table.insert(tabStr,getlocal("ac_xpdh_info"..i))
                end
            else
                if version > 1 then
                    table.insert(tabStr,getlocal("ac_xpdh_info"..i.."_"..types.."_v"..version))
                else
                    table.insert(tabStr,getlocal("ac_xpdh_info"..i.."_"..types))
                end
            end
        end
        
        local titleStr=getlocal("activity_baseLeveling_ruleTitle")
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,titleStr,tabStr,nil,25)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,11,nil,nil)
    infoItem:setScale(0.8)
    local infoBtn=CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(ccp(G_VisibleSizeWidth-70,backSprite:getContentSize().height-30))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    backSprite:addChild(infoBtn)
    
    local types = acXpdhVoApi:getTypes()
    local descStr
    if types == 1 then
        if version > 1 then
            descStr = getlocal("ac_xpdh_desc_v"..version)
        else
            descStr = getlocal("ac_xpdh_desc")
        end
    else
        if version > 1 then
            descStr = getlocal("ac_xpdh_desc".."_"..types.."_v"..version)
        else
            descStr = getlocal("ac_xpdh_desc".."_"..types)
        end
    end
    local desTv, desLabel = G_LabelTableView(CCSizeMake(315, 100), descStr, G_t5, kCCTextAlignmentLeft)
    backSprite:addChild(desTv)
    desTv:setPosition(265,6)
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    
    local resetTipStr = getlocal("ac_xpdh_resetTip"..self.selectedTabIndex)
    if version > 1 then
        resetTipStr = getlocal("ac_xpdh_resetTip"..self.selectedTabIndex.."_v"..version)
    end
    self.resetTipLb = GetTTFLabelWrap(resetTipStr,G_t13,CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.resetTipLb:setAnchorPoint(ccp(0.5, 0))
    self.resetTipLb:setPosition(ccp(G_VisibleSizeWidth*0.5, 30))
    self.bgLayer:addChild(self.resetTipLb)

    local lineBg = LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_box.png",CCRect(4, 5, 2, 2),function()end)
    lineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight-420))
    lineBg:setPosition(ccp(G_VisibleSizeWidth*0.5,80))
    lineBg:setAnchorPoint(ccp(0.5,0))
    self.bgLayer:addChild(lineBg)

    local function clickTab()
        self:tabClick()
    end
    
    local function callBack()
        if acXpdhVoApi:getTypes() == 2 then
            local alienTechOpenLv=base.alienTechOpenLv or alienTechCfg.openlevel
            if base.alien==1 and base.richMineOpen==1 and alienTechVoApi and alienTechVoApi.getTechData and playerVoApi:getPlayerLevel()>=alienTechOpenLv then
                alienTechVoApi:getTechData(clickTab)
            end
        else
            clickTab()
        end
    end
    acXpdhVoApi:refreshData(callBack)
end

function acXpdhDialog:tabClick(idx)
    if idx then
        PlayEffect(audioCfg.mouseClick)
    end

    self:switchTab(self.selectedTabIndex+1)
    local version = acXpdhVoApi:getVersion()
    local resetTipStr = getlocal("ac_xpdh_resetTip"..self.selectedTabIndex)
    if version > 1 then
        resetTipStr = getlocal("ac_xpdh_resetTip"..self.selectedTabIndex.."_v"..version)
    end
    if self.resetTipLb then
        self.resetTipLb:setString(resetTipStr)
    end
    self:resetForbidLayer()
end


function acXpdhDialog:switchTab(tabType)
    if tabType == nil then
        tabType = 1
    end
    if self["rtTab"..tabType] == nil then
        local tab
        if(tabType == 1)then
            local function gotoFun()
                self:gotoTab1()
            end
            tab = acXpdhTab1:new(gotoFun)
        elseif(tabType == 2)then
            tab = acXpdhTab2:new()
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

function acXpdhDialog:tick()
end

function acXpdhDialog:update()
  local acVo = acXpdhVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self ~= nil then
            self:close()
        end
    elseif self ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
        if self.rtTab1 and self.rtTab1.updateUI then
            self.rtTab1:updateUI()
        end
        if self.rtTab2 and self.rtTab2.updateUI then
            self.rtTab2:updateUI()
        end
    end
  end
end

function acXpdhDialog:dispose()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acXpdhBkg.jpg")
    if self.rtTab1 then
        self.rtTab1:dispose()
        self.rtTab1 = nil
    end
    if self.rtTab2 then
        self.rtTab2:dispose()
        self.rtTab2 = nil
    end
    
    self.layerTab1 = nil
    self.layerTab2 = nil   
end
