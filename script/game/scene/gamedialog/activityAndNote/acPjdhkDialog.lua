acPjdhkDialog = commonDialog:new()

function acPjdhkDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    self.timesLbs = {}
    self.frameSps = {}
    self.lightSps = {}
    
    return nc;    
end

function acPjdhkDialog:getYPos(s4, s5)
    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acPjdhkDialog:initTableView()
    if(self.bgLayer == nil)then
        return
    end
    
    -- self.panelLineBg:setAnchorPoint(ccp(0.5, 1))
    -- self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 90))
    -- self.panelLineBg:setContentSize(CCSizeMake(600, 850))
    self.panelLineBg:setVisible(false)
    
    local function bgClick(...)
    end
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(96,104)))
    backSprite:setScaleY(self:getYPos(120,142) / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acPjdhkVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel").." "..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(130,138)))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, self:getYPos(65,75)), getlocal("activity_pjdhk_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - self:getYPos(208,234)))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    -------------------------------------------------------------------
    
    local function pjdhkRefreshCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        print_r(sData, "pjdhkRefreshCallback")
        if ret == true then
            local acVo = acPjdhkVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.pjdhk)
            self:initSctjgiftDialog()
        end
    end
    socketHelper:pjdhk_refresh(pjdhkRefreshCallback)
end

-- 0未达到条件 1可领取 2已领取
function acPjdhkDialog:getMidIconState(idx)
    local acVo = acPjdhkVoApi:getAcVo()
    local need = 0
    for k, v in pairs(acVo.energyNeed) do
        need = need + v
        if(idx == k)then
            if(acVo.energy < need)then
                return 0
            elseif(acVo.energy >= need and acVo.elog[idx] == 0)then
                return 1
            else
                return 2
            end
        end
    end
end

function acPjdhkDialog:initSctjgiftDialog()
    local acVo = acPjdhkVoApi:getAcVo()

    local function cellClick(hd, fn, index)
    end
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), cellClick)
    backSprie:setContentSize(CCSizeMake(600, self:getYPos(266,320)))
    backSprie:setAnchorPoint(ccp(0.5, 1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(243,290)))
    self.bgLayer:addChild(backSprie)
    
    local headerSp = CCSprite:createWithSpriteFrameName("acPjdhk_header.png")
    headerSp:setAnchorPoint(ccp(0.5, 1))
    self.bgLayer:addChild(headerSp)
    headerSp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(234,281)))
    
    local desLabel = GetTTFLabel(getlocal("activity_pjdhk_mid_title"), G_getLS(G_t21,18))
    desLabel:setAnchorPoint(ccp(0.5, 0.5))
    -- desLabel:setColor(G_ColorYellowPro)
    desLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(254,300)))
    self.bgLayer:addChild(desLabel)

    local midDescLb = GetTTFLabelWrap(getlocal("activity_pjdhk_mid_desc", {acVo.energyNeed[1]}), G_getLS(G_t23,18),CCSizeMake(380,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    midDescLb:setAnchorPoint(ccp(0, 0.5))
    midDescLb:setPosition(ccp(45, G_VisibleSizeHeight - self:getYPos(305,373)))
    self.bgLayer:addChild(midDescLb)
    
    AddProgramTimer(self.bgLayer, ccp(240, G_VisibleSizeHeight - self:getYPos(331,401)), 101, 102, acVo.energy .. "/"..acVo.energyNeed[1] + acVo.energyNeed[2], "acPjdhk_bar2.png", "acPjdhk_bar1.png", 103)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(103), "CCProgressTimer")
    timerSprite:setPercentage(acVo.energy / acVo.energyNeed[1] + acVo.energyNeed[2] * 100)
    timerSprite:setScaleX(395 / timerSprite:getContentSize().width)
    timerSprite:setScaleY(20 / timerSprite:getContentSize().height)
    timerSpriteBg:setScaleX(395 / timerSpriteBg:getContentSize().width)
    timerSpriteBg:setScaleY(20 / timerSpriteBg:getContentSize().height)
    timerLabel:setScaleX(1 / (395 / timerSprite:getContentSize().width))
    timerLabel:setScaleY(1 / (20 / timerSprite:getContentSize().height))
    
    local function gotoUseEnergy()
        PlayEffect(audioCfg.mouseClick)
        G_goToDialog("cn", 4, true)
    end
    local gotoUseEnergyBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", gotoUseEnergy, 8, getlocal("activity_pjdhk_mid_btn"), 30, 9)
    gotoUseEnergyBtn:setAnchorPoint(ccp(0.5, 0.5))
    gotoUseEnergyBtn:setScaleX(110 / gotoUseEnergyBtn:getContentSize().width)
    gotoUseEnergyBtn:setScaleY(48 / gotoUseEnergyBtn:getContentSize().height)
    local gotoUseEnergyMenu = CCMenu:createWithItem(gotoUseEnergyBtn)
    gotoUseEnergyMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    gotoUseEnergyMenu:setPosition(ccp(540, G_VisibleSizeHeight - self:getYPos(320,388)))
    self.bgLayer:addChild(gotoUseEnergyMenu)
    
    local startPoint = 222
    local interval = 177
    local midData = FormatItem(acVo.getItem)
    for i = 1, 2 do
        local function midIconCallback()
            if(self:getMidIconState(i) == 1)then
                local function getRewardCallback(fn, data)
                    local ret, sData = base:checkServerData(data)
                    print_r(sData, "pjdhk_ereward")
                    if ret == true then
                        acVo:updateSpecialData(sData.data.pjdhk)
                        self:daDian(i)
                        
                        local award = FormatItem(sData.data.pjdhk.reward)
                        for k, v in pairs(award) do
                            local obj = v
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                        G_showRewardTip(award, true)
                        self:updateUI()
                    end
                end
                socketHelper:pjdhk_ereward(i, getRewardCallback)
                 
                return false
            else
                return true
            end
        end
        local midIconSp = G_getItemIcon(midData[i], 100, true, self.layerNum + 1, midIconCallback)
        midIconSp:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(midIconSp, 2)
        midIconSp:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - self:getYPos(420,506)))
        midIconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        
        -- local frameSp = LuaCCScale9Sprite:createWithSpriteFrameName("acPjdhk_frame.png", CCRect(1, 1, 8, 8), function()end)
        local frameSp = CCSprite:createWithSpriteFrameName("acPjdhk_frame.png")
        frameSp:setAnchorPoint(ccp(0.5, 0.5))
        frameSp:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - self:getYPos(420,506)))
        self.bgLayer:addChild(frameSp, 3)
        frameSp:setOpacity(100)
        -- frameSp:setContentSize(CCSizeMake(100, 100))
        frameSp:setVisible(false)
        self.frameSps[i] = frameSp
        
        local hadLb = GetTTFLabel(getlocal("activity_hadReward", {acVo.rechargeNum}), 25)
        hadLb:setAnchorPoint(ccp(0.5, 0.5))
        hadLb:setPosition(ccp(frameSp:getContentSize().width / 2, frameSp:getContentSize().height / 2))
        frameSp:addChild(hadLb)
        
        local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        lightSp:setAnchorPoint(ccp(0.5, 0.5))
        lightSp:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - self:getYPos(420,506)))
        self.bgLayer:addChild(lightSp, 1)
        local acRotate = CCRotateBy:create(1, 90)
        local acForever = CCRepeatForever:create(acRotate)
        lightSp:runAction(acForever)
        lightSp:setVisible(false)
        self.lightSps[i] = lightSp
    end
    -------------------------------------------------------------------
    
    local function cellClick(hd, fn, index)
    end
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), cellClick)
    backSprie:setContentSize(CCSizeMake(600, self:getYPos(405,453)))
    backSprie:setAnchorPoint(ccp(0.5, 1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(534,653)))
    self.bgLayer:addChild(backSprie)
    
    local headerSp = CCSprite:createWithSpriteFrameName("acPjdhk_header.png")
    headerSp:setAnchorPoint(ccp(0.5, 1))
    self.bgLayer:addChild(headerSp)
    headerSp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(525,643)))
    
    local desLabel = GetTTFLabel(getlocal("activity_pjdhk_down_title"), G_getLS(G_t21,18))
    desLabel:setAnchorPoint(ccp(0.5, 0.5))
    -- desLabel:setColor(G_ColorYellowPro)
    desLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(545,662)))
    self.bgLayer:addChild(desLabel)
    
    local downDescLb = GetTTFLabelWrap(getlocal("activity_pjdhk_down_desc", {acVo.rechargeNum}), G_getLS(G_t23,18),CCSizeMake(380,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    downDescLb:setAnchorPoint(ccp(0, 0.5))
    downDescLb:setPosition(ccp(45, G_VisibleSizeHeight - self:getYPos(595,733)))
    self.bgLayer:addChild(downDescLb)
    
    AddProgramTimer(self.bgLayer, ccp(240, G_VisibleSizeHeight - self:getYPos(620,758)), 104, 105, acVo.gem .. "/"..acVo.rechargeNum, "acPjdhk_bar2.png", "acPjdhk_bar1.png", 106)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(104), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(105), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(106), "CCProgressTimer")
    timerSprite:setPercentage(acVo.gem / acVo.rechargeNum * 100)
    timerSprite:setScaleX(395 / timerSprite:getContentSize().width)
    timerSprite:setScaleY(20 / timerSprite:getContentSize().height)
    timerSpriteBg:setScaleX(395 / timerSpriteBg:getContentSize().width)
    timerSpriteBg:setScaleY(20 / timerSpriteBg:getContentSize().height)
    timerLabel:setScaleX(1 / (395 / timerSprite:getContentSize().width))
    timerLabel:setScaleY(1 / (20 / timerSprite:getContentSize().height))
    
    local function gotoRecharge()
        PlayEffect(audioCfg.mouseClick)
        G_goToDialog("gb", 4, true)
    end
    local gotoUseEnergyBtn = GetButtonItem("BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", "BtnRechargeSmall.png", gotoRecharge, 8, getlocal("activity_pjdhk_down_btn"), 30, 9)
    gotoUseEnergyBtn:setAnchorPoint(ccp(0.5, 0.5))
    gotoUseEnergyBtn:setScaleX(110 / gotoUseEnergyBtn:getContentSize().width)
    gotoUseEnergyBtn:setScaleY(48 / gotoUseEnergyBtn:getContentSize().height)
    local gotoUseEnergyMenu = CCMenu:createWithItem(gotoUseEnergyBtn)
    gotoUseEnergyMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    gotoUseEnergyMenu:setPosition(ccp(540, G_VisibleSizeHeight - self:getYPos(610,747)))
    self.bgLayer:addChild(gotoUseEnergyMenu)
    
    local startPoint = 100
    local interval = 147
    for i = 1, 4 do
        -- local downBg = LuaCCScale9Sprite:createWithSpriteFrameName("acSjb_down_bg.png", CCRect(10, 10, 90, 90), function () end)
        local downBg = CCSprite:createWithSpriteFrameName("acPjdhk_down_bg.png")
        -- downBg:setContentSize(CCSizeMake(188, 305))
        downBg:setAnchorPoint(ccp(0.5, 1))
        self.bgLayer:addChild(downBg)
        downBg:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - self:getYPos(654,820)))
        
        local originGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        originGemsSp:setAnchorPoint(ccp(1, 0.5))
        self.bgLayer:addChild(originGemsSp)
        originGemsSp:setPosition(ccp(startPoint + (i - 1) * interval - 10, G_VisibleSizeHeight - self:getYPos(815,974)))
        
        local originPriceLb = GetTTFLabel(acVo.shopList[i].showValue, 24)
        originPriceLb:setAnchorPoint(ccp(0, 0.5))
        self.bgLayer:addChild(originPriceLb)
        originPriceLb:setColor(G_notOwnedColor)
        originPriceLb:setPosition(ccp(startPoint + (i - 1) * interval - 10, G_VisibleSizeHeight - self:getYPos(815,974)))
        
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        spriteController:addPlist("boatImage/mainUi/activity/acsuperEquipOff.plist")
        spriteController:addTexture("boatImage/mainUi/activity/acsuperEquipOff.png")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        local lineSp = CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
        lineSp:setAnchorPoint(ccp(0, 0.5))
        lineSp:setPosition(ccp(startPoint + (i - 1) * interval - 10, G_VisibleSizeHeight - self:getYPos(815,974)))
        self.bgLayer:addChild(lineSp, 2)
        lineSp:setColor(G_ColorRed)
        lineSp:setScaleX(originPriceLb:getContentSize().width / lineSp:getContentSize().width)
        -------------------------------------------------------------------
        local newGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        newGemsSp:setAnchorPoint(ccp(1, 0.5))
        self.bgLayer:addChild(newGemsSp)
        newGemsSp:setPosition(ccp(startPoint + (i - 1) * interval - 10, G_VisibleSizeHeight - self:getYPos(843,1002)))
        
        local newPriceLb = GetTTFLabel(acVo.shopList[i].price, 28)
        newPriceLb:setAnchorPoint(ccp(0, 0.5))
        self.bgLayer:addChild(newPriceLb)
        newPriceLb:setColor(G_ownedColor)
        newPriceLb:setPosition(ccp(startPoint + (i - 1) * interval - 10, G_VisibleSizeHeight - self:getYPos(843,1002)))
        -------------------------------------------------------------------
        local itemSp = G_getItemIcon(FormatItem(acVo.shopList[i].reward)[1], 90, true, self.layerNum + 1)
        itemSp:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(itemSp)
        itemSp:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - self:getYPos(725,885)))
        itemSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        
        local timesLb = GetTTFLabel(getlocal("activity_czzj_tab2_times", {acVo.slog[i], acVo.shopList[i].limit}), G_t5)
        timesLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(timesLb)
        timesLb:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - self:getYPos(787,946)))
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
            if(acVo.gem < acVo.rechargeNum)then
                local num = acVo.rechargeNum - acVo.gem
                local smallD = smallDialog:new()
                smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("activity_czzj_tab2_gems_not_enough", {num}), nil, self.layerNum + 1)
                return
            end
            
            -- 是否有存货
            if(acVo.slog[i] >= acVo.shopList[i].limit)then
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
                    if ret == true and sData.data.pjdhk then
                        print_r(sData, "pjdhk_buy")
                        local acVo = acPjdhkVoApi:getAcVo()
                        acVo:updateSpecialData(sData.data.pjdhk)
                        playerVoApi:setGems(playerVoApi:getGems() - useNum * acVo.shopList[i].price)
                        self:daDian(i + 2)
                        
                        local award = FormatItem(sData.data.pjdhk.reward)
                        for k, v in pairs(award) do
                            local obj = v
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                        G_showRewardTip(award, true)
                        self:updateUI()
                    end
                end
                socketHelper:pjdhk_buy(i, realSwitchSubTab)
            end
            local maxNum = math.min(acVo.shopList[i].limit - acVo.slog[i], math.floor(playerVo.gems / acVo.shopList[i].price))
            smallDialog:showUsePropsDialog2("TankInforPanel.png", CCSizeMake(550, 550), CCRect(0, 0, 400, 350), CCRect(130, 50, 1, 1), true, self.layerNum + 1, FormatItem(acVo.shopList[i].reward)[1], duihuan, maxNum, true, "activity_czzj_need_point", acVo.shopList[i].price)
        end
        local buyBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", touch, nil, getlocal("buy"), 25, 0)
        buyBtn:setAnchorPoint(ccp(0.5, 0.5))
        buyBtn:setScaleX(111 / buyBtn:getContentSize().width)
        buyBtn:setScaleY(48 / buyBtn:getContentSize().height)
        local buyMenu = CCMenu:createWithItem(buyBtn)
        buyMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        buyMenu:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - self:getYPos(890,1049)))
        self.bgLayer:addChild(buyMenu)
    end
    
    self:updateUI()
end

function acPjdhkDialog:updateUI()
    local acVo = acPjdhkVoApi:getAcVo()
    
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(103), "CCProgressTimer")
    timerSprite:setPercentage(acVo.energy / (acVo.energyNeed[1] + acVo.energyNeed[2]) * 100)
    timerLabel:setString(acVo.energy .. "/"..acVo.energyNeed[1] + acVo.energyNeed[2])
    
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(104), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(105), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(106), "CCProgressTimer")
    timerSprite:setPercentage(acVo.gem / acVo.rechargeNum * 100)
    timerLabel:setString(acVo.gem .. "/"..acVo.rechargeNum)
    
    for i = 1, 4 do
        self.timesLbs[i]:setString(getlocal("activity_czzj_tab2_times", {acVo.slog[i], acVo.shopList[i].limit}))
    end
    
    for i = 1, 2 do
        if(self:getMidIconState(i) == 0)then
            self.frameSps[i]:setVisible(false)
            self.lightSps[i]:setVisible(false)
        elseif(self:getMidIconState(i) == 1)then
            self.frameSps[i]:setVisible(false)
            self.lightSps[i]:setVisible(true)
        else
            self.frameSps[i]:setVisible(true)
            self.lightSps[i]:setVisible(false)
        end
    end
end

function acPjdhkDialog:dispose()
    if self.bgLayer then
        self.award = {}
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

function acPjdhkDialog:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_peijiandahuikui_"..type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end
