acLjtsczDialog = commonDialog:new()

function acLjtsczDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    self.award = {}
    
    self.needSetList = true
    self.cellHeight = 67
    self.tvHeight = 200
    
    self.timesLbs = {}
    
    return nc;
    
end

function acLjtsczDialog:initTableView()
    if(self.bgLayer == nil)then
        return
    end
    
    self.closeBtnItem:setVisible(false)
    self.panelLineBg:setAnchorPoint(ccp(0.5, 1))
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 90))
    self.panelLineBg:setContentSize(CCSizeMake(600, 850))
    self.panelLineBg:setVisible(false)
    self.bgLayer:setOpacity(0)
    self.titleLabel:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(66, 105))
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    -- touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0, 0))
    touchDialogBg:setAnchorPoint(ccp(0, 0))
    self.bgLayer:addChild(touchDialogBg)
    
    -- local bigBg = LuaCCScale9Sprite:createWithSpriteFrameName("acLjtscz_bg.png", CCRect(0, 71, 618, 12), function()end)
    local bigBg = CCSprite:createWithSpriteFrameName("acSjb_bg.png")
    -- bigBg:setContentSize(CCSizeMake(618, G_VisibleSizeHeight-self:getYPos(30+15,65+70)))
    bigBg:setAnchorPoint(ccp(0.5, 1))
    bigBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(30, 70)))
    bigBg:setScaleY((G_VisibleSizeHeight - self:getYPos(30 + 15, 65 + 70)) / bigBg:getContentSize().height)
    self.bgLayer:addChild(bigBg)
    
    local function exitCallback()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local exitBtn = GetButtonItem("acSjb_exit.png", "acSjb_exit.png", "acSjb_exit.png", exitCallback, 6, "", 22, 7)
    exitBtn:setAnchorPoint(ccp(1, 0.5))
    exitBtn:setScale(1.3)
    local exitMenu = CCMenu:createWithItem(exitBtn)
    exitMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    exitMenu:setPosition(ccp(G_VisibleSizeWidth, G_VisibleSizeHeight - self:getYPos(66, 105)))
    self.bgLayer:addChild(exitMenu, 1)
    
    local logoSp = CCSprite:createWithSpriteFrameName("acSjb_logo.png")
    logoSp:setAnchorPoint(ccp(0, 0.5))
    logoSp:setPosition(ccp(0, G_VisibleSizeHeight - self:getYPos(80, 90)))
    self.bgLayer:addChild(logoSp, 1)
    
    -------------------------------------------------------------------
    
    local function ljtsczRefreshCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        print_r(sData, "ljtsczRefreshCallback")
        if ret == true then
            local acVo = acLjtsczVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.ljtscz)
            self:initLjtsczDialog()
        end
    end
    socketHelper:ljtscz_refresh(ljtsczRefreshCallback)
end

function acLjtsczDialog:getYPos(s4, s5)
    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acLjtsczDialog:initLjtsczDialog()
    local acVo = acLjtsczVoApi:getAcVo()
    
    local upBg = CCSprite:createWithSpriteFrameName("acSjb_up_bg1.png")
    upBg:setAnchorPoint(ccp(0.5, 1))
    self.bgLayer:addChild(upBg)
    upBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(105, 145)))
    
    local bigIconSp = G_getItemIcon(FormatItem(acVo.bigGift)[1], 100, true, self.layerNum + 1)
    bigIconSp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(bigIconSp)
    bigIconSp:setPosition(ccp(115, G_VisibleSizeHeight - self:getYPos(165, 205)))
    bigIconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    
    local upDescLb = GetTTFLabelWrap(getlocal("activity_ljtscz_up_desc", {acVo.bigNeed}), G_getLS(G_t5,20), CCSize(300, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentBottom)
    upDescLb:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(upDescLb)
    upDescLb:setPosition(ccp(185, G_VisibleSizeHeight - self:getYPos(133, 181)))
    
    AddProgramTimer(self.bgLayer, ccp(310, G_VisibleSizeHeight - self:getYPos(183, 229)), 101, 102, self:getRechargeDayNum() .. "/"..acVo.bigNeed, "acSjb_bar2.png", "acSjb_bar1.png", 103)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(103), "CCProgressTimer")
    timerSprite:setPercentage(self:getRechargeDayNum() / acVo.bigNeed * 100)
    timerSprite:setScaleX(264 / timerSprite:getContentSize().width)
    timerSprite:setScaleY(25 / timerSprite:getContentSize().height)
    timerSpriteBg:setScaleX(264 / timerSpriteBg:getContentSize().width)
    timerSpriteBg:setScaleY(25 / timerSpriteBg:getContentSize().height)
    timerLabel:setScaleX(1 / (264 / timerSprite:getContentSize().width))
    timerLabel:setScaleY(1 / (25 / timerSprite:getContentSize().height))
    -- timerSprite:setScaleX(timerSpriteBg:getContentSize().width / timerSprite:getContentSize().width)
    -- timerLabel:setString(acVo.gems.. "/" ..acVo.rechargeNum)
    
    local function getBigCallback()
        PlayEffect(audioCfg.mouseClick)
        
        if(acLjtsczDialog:getRechargeDayNum() < acVo.bigNeed)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_ljtscz_big_need_recharge"), 28)
            return
        end
        
        local function ljtsczRewardCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            print_r(sData, "ljtsczRewardCallback")
            if ret == true then
                self:daDian(1, 1)
                acVo:updateSpecialData(sData.data.ljtscz)
                
                FormatItem2(sData.data.ljtscz.reward,true,true)
                self:updateUI()
            end
        end
        socketHelper:ljtscz_bigreward(ljtsczRewardCallback)
    end
    local getBigBtn = GetButtonItem("acSjb_up_btn1.png", "acSjb_up_btn2.png", "acSjb_up_btn1.png", getBigCallback, 6, getlocal(""), 22, 7)
    getBigBtn:setAnchorPoint(ccp(0.5, 0.5))
    getBigBtn:setScale(0.9)
    self.getBigBtn = getBigBtn
    local getBigMenu = CCMenu:createWithItem(getBigBtn)
    getBigMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    getBigMenu:setPosition(ccp(525, G_VisibleSizeHeight - self:getYPos(167, 210)))
    self.bgLayer:addChild(getBigMenu)
    
    -------------------------------------------------------------------
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("acSjb_mid_bg.png", CCRect(2, 2, 46, 46), function () end)
    tvBg:setContentSize(CCSizeMake(580, self:getYPos(360, 400)))
    tvBg:setAnchorPoint(ccp(0, 1))
    tvBg:setPosition(ccp(30, G_VisibleSizeHeight - self:getYPos(238, 290)))
    self.bgLayer:addChild(tvBg)
    
    local midDescLb = GetTTFLabel(getlocal("activity_ljtscz_mid_desc", {acVo.bigNeed, acVo.rechargeNum}), G_getLS(G_t23,18))
    midDescLb:setAnchorPoint(ccp(0.5, 0.5))
    midDescLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(257, 320)))
    self.bgLayer:addChild(midDescLb)
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(574, self.tvHeight), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(30, G_VisibleSizeHeight - self:getYPos(473, 535)))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv, 5)
    
    local descProgressLb1 = GetTTFLabel(getlocal("activity_lxxf_progress"), G_t23)
    descProgressLb1:setAnchorPoint(ccp(0.5, 0.5))
    descProgressLb1:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(490, 565)))
    self.bgLayer:addChild(descProgressLb1)
    
    local todayIdx = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st)) / 86400) + 1
    print("todayIdx", todayIdx)
    AddProgramTimer(self.bgLayer, ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(520, 593)), 201, 202, acVo.dayInfo[todayIdx] .. "/"..acVo.rechargeNum, "acSjb_bar2.png", "acSjb_bar1.png", 203)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(201), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(202), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(203), "CCSprite")
    timerSprite:setPercentage(acVo.dayInfo[todayIdx] / acVo.rechargeNum * 100)
    timerSprite:setScaleX(510 / timerSprite:getContentSize().width)
    timerSprite:setScaleY(25 / timerSprite:getContentSize().height)
    timerSpriteBg:setScaleX(510 / timerSpriteBg:getContentSize().width)
    timerSpriteBg:setScaleY(25 / timerSpriteBg:getContentSize().height)
    timerLabel:setScaleX(1 / (510 / timerSpriteBg:getContentSize().width))
    timerLabel:setScaleY(1 / (25 / timerSpriteBg:getContentSize().height))
    
    local function bgClick(...)
        -- body
    end
    local backSpriteMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), bgClick)
    backSpriteMask:setContentSize(CCSizeMake(G_VisibleSizeWidth, 5000))
    backSpriteMask:setAnchorPoint(ccp(0.5, 1))
    backSpriteMask:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(473, 535)))
    self.bgLayer:addChild(backSpriteMask)
    backSpriteMask:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    backSpriteMask:setOpacity(0)
    
    local backSpriteMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), bgClick)
    backSpriteMask:setContentSize(CCSizeMake(G_VisibleSizeWidth, 5000))
    backSpriteMask:setAnchorPoint(ccp(0.5, 0))
    backSpriteMask:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(473, 535) + self.tvHeight))
    self.bgLayer:addChild(backSpriteMask)
    backSpriteMask:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    backSpriteMask:setOpacity(0)
    -------------------------------------------------------------------
    -- local line = CCSprite:createWithSpriteFrameName("acSjb_line.png")
    -- line:setAnchorPoint(ccp(0.5, 0.5))
    -- self.bgLayer:addChild(line)
    -- line:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - self:getYPos(606,694)))
    
    local startPoint = 125
    local interval = 195
    for i = 1, 3 do
        local downBg = LuaCCScale9Sprite:createWithSpriteFrameName("acSjb_down_bg.png", CCRect(10, 10, 90, 90), function () end)
        -- local downBg = CCSprite:createWithSpriteFrameName("acSjb_down_bg.png")
        downBg:setContentSize(CCSizeMake(188, 305))
        downBg:setAnchorPoint(ccp(0.5, 1))
        self.bgLayer:addChild(downBg)
        downBg:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - self:getYPos(552 + 61, 646 + 69)))
        
        local rechargeDescLb = GetTTFLabelWrap(getlocal("activity_ljtscz_recharge_desc", {acVo.buyNeed[i]}), G_getLS(G_t19,18), CCSize(180, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
        rechargeDescLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(rechargeDescLb)
        rechargeDescLb:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - self:getYPos(572 + 61, 665 + 69)))
        -------------------------------------------------------------------
        -- local originPriceDescLb = GetTTFLabel(getlocal("activity_czzj_tab2_origin_price"), G_t5)
        -- originPriceDescLb:setAnchorPoint(ccp(1, 0.5))
        -- self.bgLayer:addChild(originPriceDescLb)
        -- originPriceDescLb:setPosition(ccp(startPoint + (i - 1) * interval - 20, G_VisibleSizeHeight - 715))
        
        local originGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        originGemsSp:setAnchorPoint(ccp(1, 0.5))
        self.bgLayer:addChild(originGemsSp)
        originGemsSp:setPosition(ccp(startPoint + (i - 1) * interval - 10, G_VisibleSizeHeight - self:getYPos(715 + 61, 808 + 69)))
        
        local originPriceLb = GetTTFLabel(acVo.shopList[i].showValue, G_t5)
        originPriceLb:setAnchorPoint(ccp(0, 0.5))
        self.bgLayer:addChild(originPriceLb)
        originPriceLb:setColor(G_notOwnedColor)
        originPriceLb:setPosition(ccp(startPoint + (i - 1) * interval - 10, G_VisibleSizeHeight - self:getYPos(715 + 61, 808 + 69)))
        
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        spriteController:addPlist("boatImage/mainUi/activity/acsuperEquipOff.plist")
        spriteController:addTexture("boatImage/mainUi/activity/acsuperEquipOff.png")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        local lineSp = CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
        lineSp:setAnchorPoint(ccp(0, 0.5))
        lineSp:setPosition(ccp(startPoint + (i - 1) * interval - 10, G_VisibleSizeHeight - self:getYPos(715 + 61, 808 + 69)))
        self.bgLayer:addChild(lineSp, 2)
        lineSp:setColor(G_ColorRed)
        lineSp:setScaleX(originPriceLb:getContentSize().width / lineSp:getContentSize().width)
        -------------------------------------------------------------------
        -- local newPriceDescLb = GetTTFLabel(getlocal("activity_czzj_tab2_new_price"), G_t5)
        -- newPriceDescLb:setAnchorPoint(ccp(1, 0.5))
        -- self.bgLayer:addChild(newPriceDescLb)
        -- newPriceDescLb:setPosition(ccp(startPoint + (i - 1) * interval - 20, G_VisibleSizeHeight - 745))
        
        local newGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        newGemsSp:setAnchorPoint(ccp(1, 0.5))
        self.bgLayer:addChild(newGemsSp)
        newGemsSp:setPosition(ccp(startPoint + (i - 1) * interval - 10, G_VisibleSizeHeight - self:getYPos(745 + 61, 838 + 69)))
        
        local newPriceLb = GetTTFLabel(acVo.shopList[i].price, 30)
        newPriceLb:setAnchorPoint(ccp(0, 0.5))
        self.bgLayer:addChild(newPriceLb)
        newPriceLb:setColor(G_ownedColor)
        newPriceLb:setPosition(ccp(startPoint + (i - 1) * interval - 10, G_VisibleSizeHeight - self:getYPos(745 + 61, 838 + 69)))
        -------------------------------------------------------------------
        local itemSp = G_getItemIcon(FormatItem(acVo.shopList[i].reward)[1], 90, true, self.layerNum + 1)
        itemSp:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(itemSp)
        itemSp:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - self:getYPos(647 + 61, 742 + 69)))
        itemSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        
        local timesLb = GetTTFLabel(getlocal("activity_czzj_tab2_times", {acVo.buynum[i], acVo.shopList[i].limit}), G_t5)
        timesLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(timesLb)
        timesLb:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - self:getYPos(782 + 61, 876 + 69)))
        self.timesLbs[i] = timesLb
        
        local function touch(tag, object)
            PlayEffect(audioCfg.mouseClick)
            local pid = "p"..FormatItem(acVo.shopList[i].reward)[1].id
            local prop2 = propCfg[pid]
            
            local function buyGems()
                G_closeAllCommonDialog()
                vipVoApi:showRechargeDialog(self.layerNum + 1)
            end
            
            -- 是否有权限购买
            if(self:getRechargeDayNum() < acVo.buyNeed[i])then
                local num = acVo.buyNeed[i] - self:getRechargeDayNum()
                local smallD = smallDialog:new()
                smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("activity_ljtscz_no_permission", {num}), nil, self.layerNum + 1)
                return
            end
            
            -- 是否有存货
            if(acVo.buynum[i] >= acVo.shopList[i].limit)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_czzj_tab2_prop_not_enough"), 28)
                return
            end
            
            -- 钻石是否够用
            if playerVo.gems < acVo.shopList[i].price then
                local num = acVo.shopList[i].price - playerVo.gems
                local smallD = smallDialog:new()
                smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {acVo.shopList[i].price, playerVo.gems, num}), nil, self.layerNum + 1)
                return
            end
            
            local function duihuan(useNum)
                local function realSwitchSubTab(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.ljtscz then
                        print_r(sData, "ljtscz_shop")
                        self:daDian(1 + i, useNum)
                        local acVo = acLjtsczVoApi:getAcVo()
                        acVo:updateSpecialData(sData.data.ljtscz)
                        playerVoApi:setGems(playerVoApi:getGems() - useNum * acVo.shopList[i].price)
                        
                        local award = FormatItem(sData.data.ljtscz.reward)
                        for k, v in pairs(award) do
                            local obj = v
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                        G_showRewardTip(award, true)
                        self:updateUI()
                    end
                end
                socketHelper:ljtscz_shop(i, useNum, realSwitchSubTab)
            end
            local maxNum = math.min(acVo.shopList[i].limit - acVo.buynum[i], math.floor(playerVo.gems / acVo.shopList[i].price))
            smallDialog:showUsePropsDialog2("TankInforPanel.png", CCSizeMake(550, 550), CCRect(0, 0, 400, 350), CCRect(130, 50, 1, 1), true, self.layerNum + 1, FormatItem(acVo.shopList[i].reward)[1], duihuan, maxNum, true, "activity_czzj_need_point", acVo.shopList[i].price)
        end
        local buyBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", touch, nil, getlocal("buy"), 25, 0)
        buyBtn:setAnchorPoint(ccp(0.5, 0.5))
        buyBtn:setScaleX(130 / buyBtn:getContentSize().width)
        buyBtn:setScaleY(56 / buyBtn:getContentSize().height)
        local buyMenu = CCMenu:createWithItem(buyBtn)
        buyMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        buyMenu:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - self:getYPos(822 + 61, 916 + 69)))
        self.bgLayer:addChild(buyMenu)
    end
    
    local function goRechargeCallback()
        PlayEffect(audioCfg.mouseClick)
        G_closeAllCommonDialog()
        vipVoApi:showRechargeDialog(self.layerNum + 1)
    end
    local goRechargeBtn = GetButtonItem("acSjb_recharg_btn1.png", "acSjb_recharg_btn2.png", "acSjb_recharg_btn1.png", goRechargeCallback, 6, getlocal("activity_lxxf_right_btn_text"), 22, 7)
    goRechargeBtn:setAnchorPoint(ccp(0.5, 0.5))
    -- goRechargeBtn:setScaleX(220 / goRechargeBtn:getContentSize().width)
    -- goRechargeBtn:setScaleY(50 / goRechargeBtn:getContentSize().height)
    local goRechargeMenu = CCMenu:createWithItem(goRechargeBtn)
    goRechargeMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    goRechargeMenu:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(568, 648)))
    self.bgLayer:addChild(goRechargeMenu)
    
    self:updateUI()
end

function acLjtsczDialog:getRechargeDayNum()
    local acVo = acLjtsczVoApi:getAcVo()
    local num = 0
    for k, v in pairs(acVo.dayInfo) do
        if(v >= acVo.rechargeNum)then
            num = num + 1
        end
    end
    return num
end

function acLjtsczDialog:eventHandler(handler, fn, idx, cel)
    local cellHeight = self.cellHeight
    local cellWidth = 574
    local acVo = acLjtsczVoApi:getAcVo()
    if fn == "numberOfCellsInTableView" then
        return #acVo.dayInfo
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(cellWidth, cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        -- 今天是活动第几天
        local todayIdx = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st)) / 86400) + 1
        
        local function getListRewardCallback()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
            else
                return
            end
            if(acVo.dayInfo[idx + 1] >= acVo.rechargeNum and todayIdx >= idx + 1 and acVo.giftlog[idx + 1] == 0)then --过去日子/今天 已经达到消费额 未领取
                PlayEffect(audioCfg.mouseClick)
                
                local function callback(fn, data)
                    local ret, sData = base:checkServerData(data)
                    print_r(sData, "ljtscz_dayreward")
                    if ret == true then
                        acVo:updateSpecialData(sData.data.ljtscz)
                        local award = {}
                        for k, v in pairs(sData.data.ljtscz.reward) do
                            local obj = FormatItem(v)[1]
                            table.insert(award, obj)
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                        G_showRewardTip(award, true)
                        self:updateUI()
                    end
                end
                socketHelper:ljtscz_dayreward(idx + 1, callback)
            end
        end
        local backSprie1 = LuaCCSprite:createWithSpriteFrameName("acSjb_list_bg2.png", getListRewardCallback)
        backSprie1:setPosition(ccp(3, cellHeight / 2 + 2))
        backSprie1:setAnchorPoint(ccp(0, 0.5))
        backSprie1:setScaleX((cellWidth) / backSprie1:getContentSize().width)
        cell:addChild(backSprie1, 1)
        backSprie1:setVisible(false)
        backSprie1:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        
        local backSprie2 = LuaCCSprite:createWithSpriteFrameName("acSjb_list_bg1.png", getListRewardCallback)
        backSprie2:setPosition(ccp(3, cellHeight / 2 + 2))
        backSprie2:setAnchorPoint(ccp(0, 0.5))
        backSprie2:setScaleX((cellWidth) / backSprie2:getContentSize().width)
        cell:addChild(backSprie2, 1)
        backSprie2:setVisible(false)
        backSprie2:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function () end)
        backSprie:setContentSize(CCSizeMake(cellWidth, cellHeight - 5))
        backSprie:setPosition(ccp(0, cellHeight / 2))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setScaleX(cellWidth / backSprie:getContentSize().width)
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        cell:addChild(backSprie, 1)
        backSprie:setOpacity(0)
        
        local descLb1 = GetTTFLabel(getlocal("activity_lxxf_day", {idx + 1}), G_getLS(22,18))
        descLb1:setPosition(20, cellHeight / 2)
        descLb1:setAnchorPoint(ccp(0, 0.5))
        backSprie:addChild(descLb1)
        descLb1:setColor(ccc3(255, 255, 255))
        
        local descLb2 = GetTTFLabel(getlocal("activity_ljtscz_recharge", {acVo.rechargeNum}), G_getLS(22,18))
        descLb2:setPosition(135, cellHeight / 2)
        descLb2:setAnchorPoint(ccp(0, 0.5))
        backSprie:addChild(descLb2)
        descLb2:setColor(ccc3(255, 255, 255))
        
        local oneGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        oneGemsSp:setAnchorPoint(ccp(0, 0.5))
        backSprie:addChild(oneGemsSp)
        oneGemsSp:setPosition(ccp(descLb2:getPositionX() + descLb2:getContentSize().width, cellHeight / 2))
        
        -- local line = CCSprite:createWithSpriteFrameName("acLxxf_list_line.png")
        -- line:setPosition(ccp(cellWidth / 2, 0))
        -- backSprie:addChild(line, 1)
        
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local award = FormatItem(acVo.dailyGift)
        for j = 1, #award do
            local icon, iconScale = G_getItemIcon(award[j], 45, true, self.layerNum, checkTvScroll)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0, 0.5))
            icon:setPosition(ccp(400 - 50 + (j - 1) * 60, cellHeight / 2))
            backSprie:addChild(icon)
            
            local numLabel = GetTTFLabel("x"..award[j].num, 18 / iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, -5)
            icon:addChild(numLabel, 1)
        end
        
        local listSign = CCSprite:createWithSpriteFrameName("acSjb_right.png")
        listSign:setAnchorPoint(ccp(0.5, 0.5))
        listSign:setPosition(ccp(cellWidth - 55, cellHeight / 2))
        backSprie:addChild(listSign, 2)
        listSign:setVisible(false)
        
        local listCross = CCSprite:createWithSpriteFrameName("acSjb_cross.png")
        listCross:setAnchorPoint(ccp(0.5, 0.5))
        listCross:setPosition(ccp(cellWidth - 55, cellHeight / 2))
        backSprie:addChild(listCross, 2)
        listCross:setVisible(false)
        
        -- local function listBtnSignCallback()
        --     if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        --     else
        --         return
        --     end
        --     PlayEffect(audioCfg.mouseClick)
        
        -- end
        -- local listSignBtn=GetButtonItem("acLxxf_btn_sign1.png","acLxxf_btn_sign2.png","acLxxf_btn_sign1.png",listBtnSignCallback,8,getlocal("activity_lxxf_list_btn_text"),25,9)
        -- listSignBtn:setAnchorPoint(ccp(0.5,0.5))
        -- listSignBtn:setScale(0.9)
        -- local listSignMenu=CCMenu:createWithItem(listSignBtn)
        -- listSignMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        -- listSignMenu:setPosition(ccp(cellWidth-50,cellHeight/2))
        -- backSprie:addChild(listSignMenu)
        -- listSignBtn:setVisible(false)
        
        local function listBtnGoCallback()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
            else
                return
            end
            PlayEffect(audioCfg.mouseClick)
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        local listGoBtn = GetButtonItem("acSjb_arrow.png", "acSjb_arrow.png", "acSjb_arrow.png", listBtnGoCallback, 8, "", 25, 9)
        listGoBtn:setAnchorPoint(ccp(0.5, 0.5))
        listGoBtn:setScale(0.9)
        local listGoMenu = CCMenu:createWithItem(listGoBtn)
        listGoMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        listGoMenu:setPosition(ccp(cellWidth - 55, cellHeight / 2))
        backSprie:addChild(listGoMenu)
        listGoBtn:setVisible(false)
        
        local boxSp = CCSprite:createWithSpriteFrameName("acSjb_box.png")
        boxSp:setAnchorPoint(ccp(0.5, 0.5))
        backSprie:addChild(boxSp)
        boxSp:setPosition(ccp(cellWidth - 55, cellHeight / 2))
        boxSp:setVisible(false)
        
        if(todayIdx == idx + 1)then --是否是今天
            backSprie1:setVisible(true)
            backSprie2:setVisible(false)
            descLb1:setColor(ccc3(255, 255, 255))
            descLb2:setColor(ccc3(255, 255, 255))
            
            if(acVo.dayInfo[idx + 1] >= acVo.rechargeNum)then
                listGoBtn:setVisible(false)
            else
                listGoBtn:setVisible(true)
            end
        else
            descLb1:setColor(G_subTitleColor)
            descLb2:setColor(G_subTitleColor)
            backSprie1:setVisible(false)
            backSprie2:setVisible(true)
        end
        
        if(acVo.dayInfo[idx + 1] >= acVo.rechargeNum and todayIdx >= idx + 1)then --过去日子/今天 已经达到消费额
            listSign:setVisible(true)
            listCross:setVisible(false)
            
            if(acVo.giftlog[idx + 1] == 0)then --未领取
                boxSp:setVisible(true)
                listSign:setVisible(false)
                
                -- local time = 0.5
                -- local scale1 = CCScaleTo:create(time, 1.2)
                -- local scale2 = CCScaleTo:create(time, 0.7)
                -- local acArr = CCArray:create()
                -- acArr:addObject(scale1)
                -- acArr:addObject(scale2)
                -- local seq = CCSequence:create(acArr)
                -- local repeatForever = CCRepeatForever:create(seq)
                -- listSign:runAction(repeatForever)
                
                -- --可领取特效
                -- local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
                -- lightSp:setAnchorPoint(ccp(0.5, 0.5))
                -- lightSp:setPosition(ccp(cellWidth - 50, cellHeight / 2))
                -- backSprie:addChild(lightSp)
                -- -- 缩放
                -- local lightScale = (listSign:getContentSize().width + 5) / lightSp:getContentSize().width
                -- lightSp:setScale(lightScale)
                -- local acRotate = CCRotateBy:create(1, 90)
                -- local acForever = CCRepeatForever:create(acRotate)
                -- lightSp:runAction(acForever)
                
                -- local lightSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
                -- lightSp1:setAnchorPoint(ccp(0.5, 0.5))
                -- lightSp1:setPosition(ccp(cellWidth - 50, cellHeight / 2))
                -- backSprie:addChild(lightSp1)
                -- lightSp1:setScale((listSign:getContentSize().width + 5) / lightSp1:getContentSize().width)
                -- local acRotate1 = CCRotateBy:create(1, -90)
                -- local acForever1 = CCRepeatForever:create(acRotate1)
                -- lightSp1:runAction(acForever1)
            elseif(todayIdx ~= idx + 1)then
                boxSp:setVisible(false)
                listSign:setVisible(true)
                descLb1:setColor(ccc3(125, 126, 128))
                descLb2:setColor(ccc3(125, 126, 128))
            end
        end
        
        if(acVo.dayInfo[idx + 1] < acVo.rechargeNum and todayIdx > idx + 1)then --过去日子 未达到消费额
            -- listSignBtn:setVisible(true)
            listSign:setVisible(false)
            listCross:setVisible(true)
            descLb1:setColor(ccc3(125, 126, 128))
            descLb2:setColor(ccc3(125, 126, 128))
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
        -- print(self.tv:getRecordPoint().y)
    end
end

function acLjtsczDialog:updateUI()
    local acVo = acLjtsczVoApi:getAcVo()
    
    if(acLjtsczDialog:getRechargeDayNum() >= acVo.bigNeed and acVo.biglog ~= 1)then
        self.getBigBtn:setEnabled(true)
    elseif(acLjtsczDialog:getRechargeDayNum() < acVo.bigNeed)then
        self.getBigBtn:setEnabled(true)
    else
        self.getBigBtn:setEnabled(false)
    end
    
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(103), "CCProgressTimer")
    timerSprite:setPercentage(self:getRechargeDayNum() / acVo.bigNeed * 100)
    timerLabel:setString(self:getRechargeDayNum() .. "/"..acVo.bigNeed)
    
    local todayIdx = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st)) / 86400) + 1
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    if(self.needSetList == true)then
        self.needSetList = false
        
        local firstLineY = -self.cellHeight * #acVo.dayInfo + (self.tvHeight)
        local curY = firstLineY + (todayIdx - 1) * self.cellHeight
        if(curY > 0)then
            curY = 0
        end
        recordPoint.y = curY
        self.tv:recoverToRecordPoint(recordPoint)
    else
        self.tv:recoverToRecordPoint(recordPoint)
    end
    
    for i = 1, 3 do
        self.timesLbs[i]:setString(getlocal("activity_czzj_tab2_times", {acVo.buynum[i], acVo.shopList[i].limit}))
        
        if(acVo.shopList[i].limit - acVo.buynum[i] < 1)then
            self.timesLbs[i]:setColor(G_notOwnedColor)
        else
            self.timesLbs[i]:setColor(G_textColor)
        end
    end
end

function acLjtsczDialog:dispose()
    if self.bgLayer then
        self.award = {}
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

function acLjtsczDialog:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_sjbleijitianshuchongzhi_"..type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end
