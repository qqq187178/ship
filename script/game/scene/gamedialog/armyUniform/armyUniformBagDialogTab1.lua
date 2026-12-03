-- 军装 军装制造
armyUniformBagDialogTab1 = {}

function armyUniformBagDialogTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.initTime = base.serverTime
    
    spriteController:addPlist("public/armyUniform/armyUniformImage3.plist")
    spriteController:addTexture("public/armyUniform/armyUniformImage3.pvr.ccz")
    
    return nc
end

function armyUniformBagDialogTab1:dispose()
    
    base:removeFromNeedRefresh(self)
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self = nil
    
    spriteController:removePlist("public/armyUniform/armyUniformImage3.plist")
    spriteController:removeTexture("public/armyUniform/armyUniformImage3.pvr.ccz")
    
    spriteController:removeTexture("public/armyUniform/armyUniform_lotteryBg.jpg")
    spriteController:removeTexture("public/allianceDomain/aD_contentBg.jpg")
end

function armyUniformBagDialogTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initContent()
    
    return self.bgLayer
end

function armyUniformBagDialogTab1:initContent()
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.topBg = CCSprite:create("public/armyUniform/armyUniform_lotteryBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.topBg:setAnchorPoint(ccp(0.5, 1))
    self.topBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 82)
    self.bgLayer:addChild(self.topBg, 1)
    
    local linePosY = G_is5x(self.topBg:getPositionY() - self.topBg:getContentSize().height, G_VisibleSizeHeight / 2)
    
    local line = CCSprite:createWithSpriteFrameName("aD_line2.png")
    line:setAnchorPoint(ccp(0.5, 1))
    line:setPosition(G_VisibleSizeWidth / 2, linePosY)
    self.bgLayer:addChild(line, 2)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bottomBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bottomBg:setAnchorPoint(ccp(0.5, 1))
    bottomBg:setPosition(G_VisibleSizeWidth / 2, line:getPositionY() - line:getContentSize().height)
    bottomBg:setScale(bottomBg:getPositionY() / bottomBg:getContentSize().height)
    self.bgLayer:addChild(bottomBg, 5)
    
    local gunSp = CCSprite:createWithSpriteFrameName("aum_lottery_gun.png")
    gunSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 390)
    self.bgLayer:addChild(gunSp, 2)
    
    local posx, posy = gunSp:getPosition()
    local delay = CCDelayTime:create(0.26)
    local moveto = CCMoveTo:create(2, ccp(posx, posy + 10))
    local moveback = CCMoveTo:create(2, ccp(posx, posy))
    local moveArr = CCArray:create()
    moveArr:addObject(delay)
    moveArr:addObject(moveto)
    moveArr:addObject(moveback)
    local moveSeq = CCSequence:create(moveArr)
    gunSp:runAction(CCRepeatForever:create(moveSeq))
    
    local effectSp = CCSprite:createWithSpriteFrameName("aum_lotteryAc_2_1.png")
    effectSp:setAnchorPoint(ccp(0.5, 0))
    effectSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 620)
    self.bgLayer:addChild(effectSp, 2)
    effectSp:setScale(1.85)
    G_setBlendFunc(effectSp, GL_SRC_ALPHA, GL_ONE)
    
    local effectAction = G_getImageSequenceAnimate("aum_lotteryAc_2_", 1, 15, 1 / 15, true)
    effectSp:runAction(effectAction)
    
    local function btnHandler(tag)
        if tag == 102 then -- 宝箱奖励
            local schedule, complete = armyUniformVoApi:getLotteryBoxTimes()
            if schedule < complete then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("armyUniform_lottery_prompt"), 28)
                do return end
            end
            local function lotteryCallBack(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    local rewardData = sData.data.reward
                    if rewardData then
                        self:refreshTimesLb()
                        self:displayRewardLayer(rewardData.aum)
                    end
                end
            end
            socketHelper:armyUniformBox(lotteryCallBack)
        elseif tag == 103 then -- 记录
            armyUniformVoApi:showUniformLotteryRecordSD(self.layerNum + 1, self)
        elseif tag == 104 then -- 奖励预览
            armyUniformVoApi:showUniformLotteryDisplaySD(self.layerNum + 1, self)
        elseif tag == 105 or tag == 106 then -- 抽
            if armyUniformVoApi:getLotteryDayTimes() > armyUniformVoApi:getLotteryDayMaxTimes() then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("armyUniform_lottery_prompt"), 28)
                do return end
            end
            local tmp1, tmp2, isFree = armyUniformVoApi:getLotteryFreeStr()
            local lotteryNum = 1
            if tag == 106 then
                isFree = 0
                lotteryNum = 10
            end
            local gemCostNum = armyUniformVoApi:getLotteryCost(lotteryNum)
            if isFree == 1 then
                gemCostNum = 0
            end
            local propCostNum = 0
            local function lotteryHandler()
                local function lotteryCallBack(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        local rewardData = sData.data.reward
                        if rewardData then
                            self:refreshTimesLb()
                            if isFree ~= 1 and gemCostNum > 0 then
                                playerVoApi:setGems(playerVoApi:getGems() - gemCostNum)
                            end
                            self:displayRewardLayer(rewardData.aum)
                            eventDispatcher:dispatchEvent("armyUniform.bag.refresh")
                        end
                        if sData.data.hReward and sData.data.hReward[1] then
                            local reward = FormatItem(sData.data.hReward[1])
                            for k, v in pairs(reward) do
                                G_addPlayerAward(v.type, v.key, v.id, v.num)
                            end
                            G_showRewardTip(reward, true)
                        end
                        if base.playIntegrateSwitch == 1 then
                            eventDispatcher:dispatchEvent("playIntegrate.resetIcon")
                        end
                    end
                end
                socketHelper:armyUniformLottery(lotteryCallBack, lotteryNum, isFree, gemCostNum)
            end
            if isFree == 1 then
                lotteryHandler()
            elseif armyUniformVoApi:getLotteryPropNum() >= lotteryNum then
                propCostNum = lotteryNum
                gemCostNum = 0
                lotteryHandler()
            else
                propCostNum = armyUniformVoApi:getLotteryPropNum()
                gemCostNum = armyUniformVoApi:getLotteryCost(lotteryNum - propCostNum)
                local promptStr = getlocal("armyUniform_get_prompt" .. (propCostNum > 0 and 2 or 1), {gemCostNum, lotteryNum})
                if base.harmonyversion == 1 then
                    promptStr = getlocal("sh_armyUniform_get_prompt" .. (propCostNum > 0 and 2 or 1), {gemCostNum, lotteryNum, lotteryNum})
                end
                if gemCostNum > playerVoApi:getGems() then
                    GemsNotEnoughDialog(nil, nil, gemCostNum - playerVoApi:getGems(), self.layerNum + 2, gemCostNum)
                else
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), lotteryHandler, getlocal("dialog_title_prompt"), promptStr, nil, self.layerNum + 1)
                end
            end
        end
    end
    
    local btnMenu = CCMenu:create()
    btnMenu:setPosition(0, 0)
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(btnMenu, 6)
    
    local params = {}
    params.btnPic = "adj_icon_probability.png"
    params.btnScale = 1
    params.descFontSize = G_getLS(22, 16)
    G_addRateBtn(self.bgLayer, "armyUniform", self.layerNum, 70, G_VisibleSizeHeight - 200, params)
    
    -- 抽奖宝箱
    self.lotteryBoxItem = GetButtonItem6("adj_lottery_box.png", btnHandler)
    self.lotteryBoxItem:setAnchorPoint(ccp(0.5, 0.5))
    self.lotteryBoxItem:setPosition(G_VisibleSizeWidth - 70, line:getPositionY() + 75)
    btnMenu:addChild(self.lotteryBoxItem)
    self.lotteryBoxItem:setTag(102)
    
    self.leftBoxNumLb = GetTTFLabelWrap("", G_getLS(22, 18), CCSizeMake(120, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    self.leftBoxNumLb:setAnchorPoint(ccp(0.5, 0.5))
    self.leftBoxNumLb:setPosition(self.lotteryBoxItem:getPositionX(), self.lotteryBoxItem:getPositionY() - self.lotteryBoxItem:getContentSize().height / 2 + 10)
    self.bgLayer:addChild(self.leftBoxNumLb, 2)
    
    self.lotteryPromptLb = GetTTFLabelWrap(getlocal("armyUniform_lotteryDesc", {armyUniformVoApi:getConfig("boxNeedNums")}), G_getLS(22, 18), CCSizeMake(370, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    self.lotteryPromptLb:setAnchorPoint(ccp(0.5, 0.5))
    self.lotteryPromptLb:setPosition(G_VisibleSizeWidth / 2, self.lotteryBoxItem:getPositionY())
    self.lotteryPromptLb:setColor(G_PropertyColor23)
    self.bgLayer:addChild(self.lotteryPromptLb, 2)
    
    -- 抽奖记录
    local lotteryRecordItem = GetButtonItem6("adj_icon_record.png", btnHandler, getlocal("ac_tzdh_lotteryRecode_v3"), G_getLS(22, 18), 101, 120, 1)
    lotteryRecordItem:setAnchorPoint(ccp(0.5, 0.5))
    lotteryRecordItem:setPosition(70, line:getPositionY() + 75)
    btnMenu:addChild(lotteryRecordItem)
    lotteryRecordItem:setTag(103)
    
    -- 奖励预览
    local rewardDisplayItem = GetButtonItem6("adj_icon_book.png", btnHandler, getlocal("ac_tzdh_lotteryView_v3"), G_getLS(22, 18), 101, 120, 1)
    rewardDisplayItem:setAnchorPoint(ccp(0.5, 0.5))
    rewardDisplayItem:setPosition(G_VisibleSizeWidth - 70, G_VisibleSizeHeight - 200)
    btnMenu:addChild(rewardDisplayItem)
    rewardDisplayItem:setTag(104)
    
    -- 招募1次
    self.lotteryOneItem = GetButtonItem("alienArms_btnBlue.png", "alienArms_btnBlue_Down.png", "alienArms_btnBlue_Down.png", btnHandler)
    self.lotteryOneItem:setAnchorPoint(ccp(0.5, 0.5))
    self.lotteryOneItem:setPosition(G_VisibleSizeWidth / 4, line:getPositionY() - G_is5x(160, 130))
    btnMenu:addChild(self.lotteryOneItem)
    self.lotteryOneItem:setTag(105)
    
    self.oneBtnStr = GetTTFLabelWrap("", G_getLS(22, 16), CCSizeMake(self.lotteryOneItem:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    self.oneBtnStr:setAnchorPoint(ccp(0.5, 0.5))
    self.oneBtnStr:setPosition(self.lotteryOneItem:getContentSize().width / 2, self.lotteryOneItem:getContentSize().height / 2)
    self.lotteryOneItem:addChild(self.oneBtnStr)
    
    self.cdTimeLb = GetTTFLabelWrap("", G_getLS(22, 18), CCSizeMake(250, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
    self.cdTimeLb:setAnchorPoint(ccp(0.5, 0))
    self.cdTimeLb:setPosition(self.lotteryOneItem:getContentSize().width / 2, self.lotteryOneItem:getContentSize().height + 5)
    self.lotteryOneItem:addChild(self.cdTimeLb)
    
    -- 招募10次
    local lotteryTenItem = GetButtonItem("alienArms_btnGold.png", "alienArms_btnGold_Down.png", "alienArms_btnGold_Down.png", btnHandler, 106, getlocal("armyUniform_lotteryBtn", {10}), G_getLS(22, 16))
    lotteryTenItem:setAnchorPoint(ccp(0.5, 0.5))
    lotteryTenItem:setPosition(G_VisibleSizeWidth / 4 * 3, self.lotteryOneItem:getPositionY())
    btnMenu:addChild(lotteryTenItem)
    lotteryTenItem:setTag(106)
    
    self.propNumLb = GetTTFLabelWrap("", G_getLS(20, 16), CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
    self.propNumLb:setAnchorPoint(ccp(0.5, 0))
    self.propNumLb:setPosition(lotteryTenItem:getContentSize().width / 2, lotteryTenItem:getContentSize().height + 5)
    lotteryTenItem:addChild(self.propNumLb)
    
    self.bottomDescLb = GetTTFLabelWrap("", G_t15, CCSizeMake(G_VisibleSizeWidth - 100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    self.bottomDescLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bottomDescLb:setPosition(G_VisibleSizeWidth / 2, 50)
    self.bgLayer:addChild(self.bottomDescLb, 6)
    
    self:refreshTimesLb()
    
    base:addNeedRefresh(self)
end

function armyUniformBagDialogTab1:refreshTimesLb(isTick)
    
    if G_isToday(self.initTime) == false then
        armyUniformVoApi:resetLotteryNum()
        self.initTime = base.serverTime
    end
    
    local str, btnStr = armyUniformVoApi:getLotteryFreeStr()
    if self.cdTimeLb then
        self.cdTimeLb:setString(str)
    end
    if self.oneBtnStr then
        self.oneBtnStr:setString(btnStr)
    end
    
    if self.bottomDescLb then
        self.bottomDescLb:setString(getlocal("armyUniform_lottery_prompt2", {armyUniformVoApi:getLotteryDayTimes(), armyUniformVoApi:getLotteryDayMaxTimes()}))
    end
    
    -- if self.lotteryPromptLb then
    --     local adjCfg = heroAdjutantVoApi:getAdjutantCfg()
    --     self.lotteryPromptLb:setString("")
    -- end
    
    if isTick == true then
        do return end
    end
    
    if self.propNumLb then
        self.propNumLb:setString(getlocal("armyUniform_lottery_propLeft", {armyUniformVoApi:getLotteryPropNum()}))
    end
    
    if self.leftBoxNumLb then
        local schedule, complete = armyUniformVoApi:getLotteryBoxTimes()
        self.leftBoxNumLb:setString(schedule.."/"..complete)
        
        if schedule >= complete then
            if self.boxActionFlag ~= true then
                self.boxActionFlag = true
                local time = 0.11
                local rotate1 = CCRotateTo:create(time, 15)
                local rotate2 = CCRotateTo:create(time, -15)
                local rotate3 = CCRotateTo:create(time, 10)
                local rotate4 = CCRotateTo:create(time, -10)
                local rotate5 = CCRotateTo:create(time, 0)
                local delay = CCDelayTime:create(1)
                local acArr = CCArray:create()
                acArr:addObject(rotate1)
                acArr:addObject(rotate2)
                acArr:addObject(rotate3)
                acArr:addObject(rotate4)
                acArr:addObject(rotate5)
                acArr:addObject(delay)
                local seq = CCSequence:create(acArr)
                local repeatForever = CCRepeatForever:create(seq)
                self.lotteryBoxItem:runAction(repeatForever)
            end
        else
            if self.boxActionFlag == true then
                self.lotteryBoxItem:stopAllActions()
                self.boxActionFlag = false
            end
        end
    end
end

function armyUniformBagDialogTab1:displayRewardLayer(reward)
    
    if self.effectLayer then
        do return end
    end
    
    local lotteryNum = SizeOfTable(reward)
    
    self.effectLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.effectLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.effectLayer:setAnchorPoint(ccp(0.5, 0))
    self.effectLayer:setPosition(G_VisibleSizeWidth / 2, 0)
    self.effectLayer:setOpacity(0)
    self.effectLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.bgLayer:addChild(self.effectLayer, 3)
    
    local effectSp = CCSprite:createWithSpriteFrameName("aum_lotteryAc_1_1.png")
    effectSp:setAnchorPoint(ccp(0.5, 0.5))
    effectSp:setPosition(self.effectLayer:getContentSize().width / 2, G_VisibleSizeHeight - 460)
    self.effectLayer:addChild(effectSp)
    effectSp:setScale(2)
    G_setBlendFunc(effectSp, GL_SRC_ALPHA, GL_ONE)
    
    local animate = G_getImageSequenceAnimate("aum_lotteryAc_1_", 1, 15, 1 / 15)
    local function effectEndHandler()
        self.effectLayer:removeFromParentAndCleanup(true)
        self.effectLayer = nil
    end
    local effectEndFunc = CCCallFunc:create(effectEndHandler)
    local fadeOut = CCFadeOut:create(0.1)
    local seq = G_getActionSequence({animate, effectEndFunc, fadeOut})
    effectSp:runAction(seq)
    
    local function clickRewardLayer()
        if self.showRewardEndFlag == true and self.rewardLayer then
            self.rewardLayer:removeFromParentAndCleanup(true)
            self.rewardLayer = nil
        end
    end
    self.showRewardEndFlag = false
    self.rewardLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), clickRewardLayer)
    self.rewardLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.rewardLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.rewardLayer:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2)
    self.rewardLayer:setOpacity(0)
    self.rewardLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.bgLayer:addChild(self.rewardLayer, 21)
    
    local heiseSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(9, 9, 2, 2), function()end)
    heiseSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    heiseSp:setAnchorPoint(ccp(0.5, 0.5))
    heiseSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2)
    heiseSp:setOpacity(0)
    self.rewardLayer:addChild(heiseSp, 1)
    
    local oneRowNum = 3
    local cellWidth = (G_VisibleSizeWidth - 40) / oneRowNum
    local iconSpList = {}
    local lightSpList = {}
    for k, v in pairs(reward) do
        local uniformVo = armyUniformVoApi:getUniformVo(v)
        local iconSp = armyUniformVoApi:getIconSp(uniformVo, {layerNum = self.layerNum + 1, showType = 0, bg = 1})
        iconSp:setAnchorPoint(ccp(0.5, 0.5))
        iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        self.rewardLayer:addChild(iconSp, 2)
        iconSp:setScale(0)
        if lotteryNum == 1 then
            iconSp:setPosition(getCenterPoint(self.rewardLayer))
        else
            iconSp:setPosition(k == 10 and G_VisibleSizeWidth / 2 or (20 + cellWidth / 2 + ((k - 1) % oneRowNum) * cellWidth), G_VisibleSizeHeight / 2 + 200 - (math.floor((k - 1) / oneRowNum) * 150))
        end
        table.insert(iconSpList, iconSp)
        
        local uniformCfg = armyUniformVoApi:getUniformCfg(uniformVo.key)
        if uniformCfg and uniformCfg.quality then
            local lightSp = CCSprite:createWithSpriteFrameName("adj_effect_light" .. (uniformCfg.quality + 1) .. ".png")
            lightSp:setAnchorPoint(ccp(0.5, 0.5))
            lightSp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
            lightSp:setVisible(false)
            self.rewardLayer:addChild(lightSp, 4)
            G_setBlendFunc(lightSp,GL_SRC_ALPHA, GL_ONE)
            lightSpList[k] = lightSp
            iconSp.childList = {}
            
            if (uniformCfg.quality + 1) == 5 then
                -- local kuangSp = CCSprite:createWithSpriteFrameName("adj_effect_kuang.png")
                -- kuangSp:setAnchorPoint(ccp(0.5, 0.5))
                -- kuangSp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
                -- kuangSp:setVisible(false)
                -- self.rewardLayer:addChild(kuangSp, 3)
                -- table.insert(iconSp.childList, kuangSp)
                
                -- local kuangFadeOut = CCFadeOut:create(0.5)
                -- local kuangFadeIn = CCFadeIn:create(0.5)
                -- local kuangSeq = G_getActionSequence({kuangFadeOut, kuangFadeIn})
                -- local kuangRepeat = CCRepeatForever:create(kuangSeq)
                -- kuangSp:runAction(kuangRepeat)
                
                local xuanzhuan1Sp = CCSprite:createWithSpriteFrameName("adj_effect_xuanzhuan1.png")
                xuanzhuan1Sp:setAnchorPoint(ccp(0.5, 0.5))
                xuanzhuan1Sp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
                xuanzhuan1Sp:setVisible(false)
                self.rewardLayer:addChild(xuanzhuan1Sp, 1)
                table.insert(iconSp.childList, xuanzhuan1Sp)
                
                local xuanzhuan1Rotate = CCRotateBy:create(1, 90)
                local xuanzhuan1Repeat = CCRepeatForever:create(xuanzhuan1Rotate)
                xuanzhuan1Sp:runAction(xuanzhuan1Repeat)
                
                local xuanzhuan2Sp = CCSprite:createWithSpriteFrameName("adj_effect_xuanzhuan2.png")
                xuanzhuan2Sp:setAnchorPoint(ccp(0.5, 0.5))
                xuanzhuan2Sp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
                xuanzhuan2Sp:setVisible(false)
                self.rewardLayer:addChild(xuanzhuan2Sp, 1)
                table.insert(iconSp.childList, xuanzhuan2Sp)
                
                local xuanzhuan2Rotate = CCRotateBy:create(1, -90)
                local xuanzhuan2Repeat = CCRepeatForever:create(xuanzhuan2Rotate)
                xuanzhuan2Sp:runAction(xuanzhuan2Repeat)
            end
        end
    end
    
    local heiDelayTime = CCDelayTime:create(0.73)
    local heiFadeIn = CCFadeIn:create(0.2)
    local heiSeq = G_getActionSequence({heiDelayTime, heiFadeIn})
    heiseSp:runAction(heiSeq)
    
    local function rwdHandler3()
        local delayTmp = 0
        local time1, time2 = 0.13, 0.14
        local scale1, scale2, scale3, scale4 = 1.2, 1, 2.4, 2
        for k, v in pairs(iconSpList) do
            local iconDelayTime = CCDelayTime:create(delayTmp)
            local iconScale1 = CCScaleTo:create(time1, scale1, scale1)
            local iconScale2 = CCScaleTo:create(time2, scale2, scale2)
            local acList = {iconDelayTime, iconScale1, iconScale2}
            if k == lotteryNum then
                local function iconShowHandler()
                    self.showRewardEndFlag = true
                end
                local iconShowFunc = CCCallFunc:create(iconShowHandler)
                table.insert(acList, iconShowFunc)
            end
            local iconSeq = G_getActionSequence(acList)
            v:runAction(iconSeq)
            delayTmp = delayTmp + 0.13
            
            if lightSpList and lightSpList[k] then
                local lightDelayTime = CCDelayTime:create(delayTmp)
                local function lightShowHandler()
                    if lightSpList and lightSpList[k] then
                        lightSpList[k]:setScale(scale3)
                        lightSpList[k]:setVisible(true)
                    end
                    if v.childList then
                        for kk, vv in pairs(v.childList) do
                            vv:setScale(scale4)
                            vv:setVisible(true)
                        end
                    end
                end
                local lightShowFunc = CCCallFunc:create(lightShowHandler)
                local lightScale2 = CCScaleTo:create(time2, scale4, scale4)
                local lightFade2 = CCFadeTo:create(time2, 0)
                local lightSpawn2 = CCSpawn:createWithTwoActions(lightScale2, lightFade2)
                local lightShowSeq = G_getActionSequence({lightDelayTime, lightShowFunc, lightSpawn2})
                lightSpList[k]:runAction(lightShowSeq)
            end
        end
    end
    local rwdFunc3 = CCCallFunc:create(rwdHandler3)
    local rwdSeq = G_getActionSequence({CCDelayTime:create(1), rwdFunc3})
    self.rewardLayer:runAction(rwdSeq)
end

function armyUniformBagDialogTab1:tick()
    self:refreshTimesLb(true)
end
