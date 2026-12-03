--抢购活动面板(202-7服)
acQghdDialog=commonDialog:new()

function acQghdDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.initFlag = 0

    self.extraRewardTb = nil
    self.sureRewardTb = nil
    self.tvW = 464

    G_addFlickerPlist()
    G_ap("public/acLzjs/acLzjsImages")
    return nc
end

function acQghdDialog:initTableView( ... )
    if(self.bgLayer == nil)then
        return
    end
    if self.closeBtn then
        self.closeBtn:setVisible(false)
    end
    if self.closeBtnItem then
        self.closeBtnItem:setEnabled(false)
    end
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleLabel then
        self.titleLabel:setVisible(false)
    end
    self.bgLayer:setOpacity(0)

    local function exitCallback()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),exitCallback)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5)
    self.bgLayer:addChild(touchDialogBg)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.bigBg = LuaCCSprite:createWithFileName("boatImage/mainUi/activity/acQghd_panelBg.jpg", function()end)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.bigBg:setAnchorPoint(ccp(0.5, 0.5))
    self.bigBg:setPosition(ccp(G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight*0.5))
    self.bgLayer:addChild(self.bigBg)
    self.bigBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)

    local fontSize = G_getLS(20,18)
    local timeTime=GetTTFLabelWrap(getlocal("activity_timeLabel"),fontSize,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    timeTime:setAnchorPoint(ccp(0.5,0.5))
    timeTime:setPosition(ccp(325,self.bigBg:getContentSize().height - 15))
    self.bigBg:addChild(timeTime)

    local timeLb=GetTTFLabelWrap(acQghdVoApi:getTimeStr(),fontSize,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    timeLb:setAnchorPoint(ccp(0.5,0.5))
    timeLb:setPosition(ccp(325,self.bigBg:getContentSize().height - 35))
    self.bigBg:addChild(timeLb)
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        local tabStr = {" ",getlocal("ac_qghd_info5"), " ",getlocal("ac_qghd_info4"), " ",getlocal("ac_qghd_info3"), " ",getlocal("ac_qghd_info2"), " ",getlocal("ac_qghd_info1"), " "}   
        local tabColor = {}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("new_info_btn.png", "new_info_btn_down.png","new_info_btn_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    menuDesc:setPosition(ccp(self.bigBg:getContentSize().width - 25, self.bigBg:getContentSize().height - 25))
    self.bigBg:addChild(menuDesc)
    -------------------------------------------------------------------
    
    local posX,posY = 390,self.bigBg:getContentSize().height - 240
    local lbW = 240

    local getLb=GetTTFLabelWrap("",fontSize,CCSizeMake(lbW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    getLb:setAnchorPoint(ccp(0.5,0))
    getLb:setPosition(ccp(posX,posY))
    self.bigBg:addChild(getLb)
    getLb:setTag(11)
    getLb:setColor(G_ColorYellow2)

    posY = posY + getLb:getContentSize().height+6

    local limitLb=GetTTFLabelWrap(getlocal("ac_qghd_limit"),fontSize+6,CCSizeMake(lbW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    limitLb:setAnchorPoint(ccp(0.5,0))
    limitLb:setPosition(ccp(posX,posY))
    self.bigBg:addChild(limitLb)
    limitLb:setTag(12)
    limitLb:setColor(ccc3(253,252,126))

    posY = posY + limitLb:getContentSize().height+6

    local priceLb1 = GetTTFLabel("",fontSize+G_getLS(65,40))
    priceLb1:setAnchorPoint(ccp(0.5,0))
    priceLb1:setPosition(ccp(posX,posY))
    self.bigBg:addChild(priceLb1)
    priceLb1:setTag(13)
    priceLb1:setColor(ccc3(253,252,126))

    
    local  tmpStoreCfg=G_getPayCfg("platCfgStoreCfg")
    if tmpStoreCfg==nil then
        tmpStoreCfg=localCfg
    end
    local mType=tmpStoreCfg["moneyType"][GetMoneyName()]
    local priceLb2 = GetTTFLabel(mType,fontSize+6)
    priceLb2:setAnchorPoint(ccp(0.5,0))
    priceLb2:setPosition(ccp(posX,posY))
    self.bigBg:addChild(priceLb2)
    priceLb2:setTag(14)

    local function onClickTab(tag)
        self:tabClick(tag)
    end
    self.selectedTabIndex = 1
    self.allTabs = {}
    local tabArray = CCArray:create()
    local tabNum = acQghdVoApi:getOpenDays()
    local tabX = self.bigBg:getContentSize().width * 0.5 - 136 * tabNum * 0.5
    local ts = acQghdVoApi:getStartZeroTs()
    for i=1,tabNum do
        local tabItem = CCMenuItemImage:create("common_bo_btn.png", "common_bo_btnDown.png","common_bo_btnDown.png")
        tabItem:registerScriptTapHandler(onClickTab)
        tabItem:setPosition(ccp(tabX+(i-0.5)*136,25))
        tabItem:setTag(i)
        
        local date=G_getDate(ts+86400*(i-1))
        local lb=GetTTFLabelWrap(getlocal("activity_equipSearch_data",{date.month,date.day}),fontSize,CCSizeMake(tabItem:getContentSize().width-5,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabItem:getContentSize().width/2,tabItem:getContentSize().height/2))
        lb:setTag(31)
        tabItem:addChild(lb,1)

        local noticeSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
        noticeSp:setAnchorPoint(ccp(1, 1))
        noticeSp:setPosition(ccp(tabItem:getContentSize().width, tabItem:getContentSize().height))
        tabItem:addChild(noticeSp)
        noticeSp:setTag(30)
        noticeSp:setVisible(false)

        if i==self.selectedTabIndex then
            tabItem:setEnabled(false)
            lb:setColor(G_ColorWhite)
        else
            tabItem:setEnabled(true)
            lb:setColor(ccc3(255,164,128))
        end
        self.allTabs[i] = tabItem

        tabArray:addObject(tabItem)
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,self.bigBg:getContentSize().height - 300))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bigBg:addChild(tabMenu)

    local sureGetLb=GetTTFLabelWrap(getlocal("ac_qghd_sureGet"),fontSize,CCSizeMake(lbW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    sureGetLb:setAnchorPoint(ccp(0.5,0.5))
    sureGetLb:setPosition(ccp(self.bigBg:getContentSize().width*0.5,463))
    self.bigBg:addChild(sureGetLb)

    local extraGetLb=GetTTFLabelWrap(getlocal("ac_qghd_extraGet"),fontSize,CCSizeMake(lbW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    extraGetLb:setAnchorPoint(ccp(0.5,0.5))
    extraGetLb:setPosition(ccp(self.bigBg:getContentSize().width*0.5,311))
    self.bigBg:addChild(extraGetLb)
    
    if G_isZeroPay() == false then
        local tipLb=GetTTFLabelWrap("",fontSize,CCSizeMake(self.bigBg:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        tipLb:setAnchorPoint(ccp(0.5,0.5))
        tipLb:setPosition(ccp(self.bigBg:getContentSize().width*0.5,18))
        self.bigBg:addChild(tipLb)
        tipLb:setTag(15)
        tipLb:setColor(G_ColorYellow2)
    end

    local function getBack()
        self:update()
    end

    local function buy()
        if self.initFlag == 1 and acQghdVoApi:checkIfOpened(self.selectedTabIndex) == true then
            local status = acQghdVoApi:getStatusByDay(self.selectedTabIndex)
            if status == 1 then
                self.getItem:setEnabled(false)
                acQghdVoApi:getReward(self.selectedTabIndex,getBack)
            elseif status ==0 then
                local cfg = acQghdVoApi:getSureRewardCfgByDay(self.selectedTabIndex)
                if cfg then
                    self.getItem:setEnabled(false)
                    require "luascript/script/config/gameconfig/zgmatchCfg"
                    local parStr=(zgmatchCfg.qghd+cfg.rechargeSection-1)
                    if cfg.rechargeSection >= 7 then
                        vipVoApi:gotoRecharge_forZeroPay(cfg.rechargeSection, parStr)
                        self:close()
                    else
                        G_goZeroPay(cfg.rechargeSection,parStr,self.layerNum)
                        self:close()
                    end
                end
            end
        end
    end
    self.getItem = GetButtonItem("common_sy2_btn.png","common_sy2_btnDown.png","common_sy2_btnDown.png",buy,nil,"",fontSize,11)
    self.getItem:setAnchorPoint(ccp(0.5,0.5))
    local getBtn = CCMenu:createWithItem(self.getItem)
    getBtn:setPosition(ccp(self.bigBg:getContentSize().width*0.5,55))
    getBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bigBg:addChild(getBtn)
    self.getItem:setEnabled(false)

    local function callback()
        self.initFlag = 1
        self:update()
    end
    acQghdVoApi:getAcData(callback)
end

function acQghdDialog:hideMainUI()
end

function acQghdDialog:updateSureBg()
    if self.sureBg then
        self.sureBg:removeFromParentAndCleanup(true)
        self.sureBg = nil
    end
    self.sureBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    self.sureBg:setContentSize(CCSize(self.tvW,100))
    self.sureBg:setAnchorPoint(ccp(0,0))
    self.sureBg:setPosition(ccp(26,343))
    self.bigBg:addChild(self.sureBg)
    self.sureBg:setOpacity(0)

    if self.sureRewardTb then
        local iconW = (self.tvW - 60) / 4
        local iconX,iconY = 30 + iconW * 0.5,self.sureBg:getContentSize().height * 0.5
        for k,v in pairs(self.sureRewardTb) do
            if v then
                local iconSp = G_getItemIcon(v,70,true,self.layerNum,nil,nil,nil,nil,nil,true,80,nil,nil,true)
                iconSp:setAnchorPoint(ccp(0.5,0.5))
                iconSp:setPosition(ccp(iconX,iconY))
                iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                self.sureBg:addChild(iconSp)
                iconX = iconX + iconW
            end
        end
    end
end

function acQghdDialog:updateExtraBg()
    if self.extraBg then
        self.extraBg:removeFromParentAndCleanup(true)
        self.extraBg = nil
    end
    self.extraBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    self.extraBg:setContentSize(CCSize(self.tvW,200))
    self.extraBg:setAnchorPoint(ccp(0,0))
    self.extraBg:setPosition(ccp(26, 88))
    self.bigBg:addChild(self.extraBg)
    self.extraBg:setOpacity(0)

    if self.extraRewardTb then
        local iconW = (self.tvW - 60) / 4
        local iconH = self.extraBg:getContentSize().height/math.ceil(SizeOfTable(self.extraRewardTb)/4)
        local iconX,iconY = 30 + iconW * 0.5,self.extraBg:getContentSize().height - iconH * 0.5
        local index = 1
        local hadReward = acQghdVoApi:getHadExtraReward(self.selectedTabIndex)
        for k,v in pairs(self.extraRewardTb) do
            if v then
                local iconSp = G_getItemIcon(v,70,true,self.layerNum,nil,nil,nil,nil,nil,true,80,nil,nil,true)
                iconSp:setAnchorPoint(ccp(0.5,0.5))
                iconSp:setPosition(ccp(iconX,iconY))
                iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                self.extraBg:addChild(iconSp)
                if hadReward and v.type == hadReward.type and v.key == hadReward.key and v.num == hadReward.num then
                    G_addRectFlicker2(self.extraBg,1,1,1,nil,ccp(iconX,iconY))
                end 
                if index == 4 then
                    index = 1
                    iconX = 30 + iconW * 0.5
                    iconY = iconY - iconH
                else
                    index = index + 1
                    iconX = iconX + iconW
                end
            end
        end
    end
end

function acQghdDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick,self.resetVolume)
    if acQghdVoApi:checkIfOpened(idx) == false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qghd_notOpen"),30)
        do return end
    end
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_ColorWhite)
        else
            v:setEnabled(true)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(ccc3(255,164,128))
        end
    end
    self:update()
end

function acQghdDialog:update()
    if self and self.bigBg then
        local cfg = acQghdVoApi:getSureRewardCfgByDay(self.selectedTabIndex)
        local mPrice,gold,mType = G_getPriceBySection(cfg.rechargeSection)

        local getLb = tolua.cast(self.bigBg:getChildByTag(11),"CCLabelTTF")
        local limitLb = tolua.cast(self.bigBg:getChildByTag(12),"CCLabelTTF")
        local priceLb1 = tolua.cast(self.bigBg:getChildByTag(13),"CCLabelTTF")
        local priceLb2 = tolua.cast(self.bigBg:getChildByTag(14),"CCLabelTTF")
        local tipLb = tolua.cast(self.bigBg:getChildByTag(15),"CCLabelTTF")
        getLb:setString(getlocal("ac_qghd_maxGet",{cfg.maxValue}))
        local posY = getLb:getPositionY() + getLb:getContentSize().height+6
        limitLb:setPositionY(posY)
        posY = posY + limitLb:getContentSize().height+6
        priceLb1:setString(mPrice)
        local totalW = priceLb1:getContentSize().width*0.5 + priceLb2:getContentSize().width
        priceLb1:setPosition(math.min(390,self.bigBg:getContentSize().width-totalW-10),posY-6)
        priceLb2:setPosition(priceLb1:getPositionX() + priceLb1:getContentSize().width*0.5 + priceLb2:getContentSize().width*0.5,posY)
        if tipLb then
            tipLb:setString(getlocal("ac_qghd_rechargeTip",{gold}))
        end

        self.extraRewardTb = acQghdVoApi:getExtraRewardTbById(cfg.pool)
        self.sureRewardTb = FormatItem(cfg.reward,nil,true)

        self:updateSureBg()
        self:updateExtraBg()

        if self.getItem then
            local status = acQghdVoApi:getStatusByDay(self.selectedTabIndex)
            local getLb = tolua.cast(self.getItem:getChildByTag(11),"CCLabelTTF")
            local str
            if status == 2 then
                str = getlocal("activity_hadReward")
                self.getItem:setEnabled(false)
            elseif status == 1 then
                str = getlocal("newGiftsReward")
                self.getItem:setEnabled(true)
            else
                str =getlocal("buyGemsPrice2",{mType,mPrice})
                if G_isKakao()==true then
                    str =getlocal("buyGemsPrice2",{mPrice,mType})
                end

                if status == 0 then
                    self.getItem:setEnabled(true)
                else
                    self.getItem:setEnabled(false)
                end
            end
            if getLb then
                getLb:setString(str)
            end
        end

        if self.allTabs then
            for k,v in pairs(self.allTabs) do
                local dayIndex = v:getTag()
                local noticeSp = tolua.cast(v:getChildByTag(30),"CCSprite")
                if acQghdVoApi:getStatusByDay(dayIndex) == 1 then
                    noticeSp:setVisible(true)
                else
                    noticeSp:setVisible(false)
                end
            end
        end
    end
end

function acQghdDialog:tick()
    local vo=acQghdVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        self:close()
    elseif self.initFlag == 1 and acQghdVoApi:checkIfNeedRefreshAcData() == true then
        acQghdVoApi:setRefreshTs()
        local function callback( ... )
            self:update()
        end
        acQghdVoApi:getAcData(callback)
    end
end

function acQghdDialog:dispose()

    G_rp("public/acLzjs/acLzjsImages")
    G_removeFlickerPlist()

    self.initFlag = nil
    self.extraRewardTb = nil
    self.sureRewardTb = nil
    self.tvW = nil
    self.sureBg = nil
    self.extraBg = nil
    self = nil
end
