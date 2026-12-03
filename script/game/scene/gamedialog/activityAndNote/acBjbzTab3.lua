acBjbzTab3 = commonDialog:new()

function acBjbzTab3:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.award = {}
    
    self.gboxSp = {}
    self.boxSp = {}
    self.boxSign = {}
    self.lightSp = {}
    self.lightSp1 = {}
    
    self.costBtns = {}
    
    return nc
end

function acBjbzTab3:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acBjbzTab3:initTableView()
    local acVo = acBjbzVoApi:getAcVo()
    local yOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yOffset = 1136 - 960
    end
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bg = CCSprite:create("public/acBjbz_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5, 1))
    bg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 170)--- yPosOffset / 2)-- - yPosOffset / 2)
    bg:setScaleY((G_VisibleSizeHeight - 190) / bg:getContentSize().height)
    self.bgLayer:addChild(bg)
    
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160 - 10))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    backSprite:setScaleX((G_VisibleSizeWidth - 40) / backSprite:getContentSize().width)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acBjbzVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt - 24 * 3600)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195 - 10))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_bjbz_tab3_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275 - 10))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        local sd = smallDialog:new()
        local tabStr = {" ", getlocal("activity_bjbz_tab3_notice4", {}), " ", getlocal("activity_bjbz_tab3_notice3", {}), " ", getlocal("activity_bjbz_tab3_notice2"), " ", getlocal("activity_bjbz_tab3_notice1"), " "}
        local dialogLayer = sd:init("TankInforPanel.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 25, nil, nil, nil, true)
        sceneGame:addChild(dialogLayer, self.layerNum + 1)
        dialogLayer:setPosition(ccp(0, 0))
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - 173 - 20 - 10))
    self.bgLayer:addChild(menuDesc, 1)
    
    local function setBtnEnable(bool)
        for k, v in pairs(self.costBtns) do
            v:setEnabled(bool)
        end
    end
    
    local function touchDialog()
        if(next(self.award) ~= nil)then
            PlayEffect(audioCfg.mouseClick)
            print("跳过动画")
            
            G_showRewardTip(self.award, true)
            setBtnEnable(true)
            self:updateUI()
            self.award = {}
            
            for i = 1, 4 do
                local sp = tolua.cast(self.bgLayer:getChildByTag(50000 + i), "CCSprite")
                if(sp)then
                    sp:removeFromParentAndCleanup(true)
                end
            end
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 10)
    local rect = CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setIsSallow(false) -- 点击事件透下去
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(touchDialogBg, 20)
    ------------------------------------------------------------------------
    
    -- local processTitleBg = CCSprite:createWithSpriteFrameName("acSdrl_text_bg.png");
    -- processTitleBg:setAnchorPoint(ccp(0, 1))
    -- processTitleBg:setPosition(ccp(0, G_VisibleSizeHeight - 240 - 10))
    -- self.bgLayer:addChild(processTitleBg)
    
    local timesLb = GetTTFLabel(getlocal("activity_bjbz_tab3_times", {}), 20)
    timesLb:setAnchorPoint(ccp(0.5, 0.5))
    timesLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 300 - 25 - yOffset / 3))
    self.bgLayer:addChild(timesLb, 2)
    timesLb:setColor(G_PropertyColor23)
    self.timesLb = timesLb
    
    local posY = G_VisibleSizeHeight - 360 - 25 - yOffset / 3
    local function boxClickHandler(object, name, tag)
        local acVo = acBjbzVoApi:getAcVo()
        
        local function getBoxReward()
            local function sdrlRewardCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "bjbz_box")
                if ret == true then
                    acVo:updateSpecialData(sData.data.bjbz)
                    FormatItem2(sData.data.bjbz.r, true, true)
                    acBjbzVoApi:daDian(#acVo.taskList + tag - 1000)
                    self:updateUI()
                end
            end
            socketHelper:bjbz_box(tag - 1000, sdrlRewardCallback)
        end
        
        if(acVo.box[tag - 1000] ~= 2 and acVo.times >= acVo.stepList[tag - 1000].num)then
            G_showReward(acVo.stepList[tag - 1000].r, self.layerNum + 1, CCSizeMake(600, 550), _, getlocal("activity_bjbz_tab3_reward_title"), getlocal("alliance_rewardlist_pro"), getlocal("ac_Gqlh_reward_title"), getBoxReward)
        else
            G_showReward(acVo.stepList[tag - 1000].r, self.layerNum + 1, CCSizeMake(600, 550), _, getlocal("activity_bjbz_tab3_reward_title"), getlocal("alliance_rewardlist_pro"))
        end
    end
    
    AddProgramTimer(self.bgLayer, ccp(G_VisibleSizeWidth / 2, posY), 401, 402, "", "acBjbz_bar2.png", "acBjbz_bar1.png", 403)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(401), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(402), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(403), "CCProgressTimer")
    -- timerSprite:setPercentage(50 / 100 * 100)
    
    local numLb = GetTTFLabel(0, 20)
    numLb:setAnchorPoint(ccp(0.5, 0.5))
    numLb:setPosition(ccp(60, posY - 40))
    self.bgLayer:addChild(numLb, 40)
    numLb:setColor(G_PropertyColor23)
    
    local numBg = CCSprite:createWithSpriteFrameName("acBjbz_num_bg.png")
    numBg:setAnchorPoint(ccp(0.5, 0.5))
    numBg:setPosition(ccp(60, posY - 35))
    self.bgLayer:addChild(numBg, 4)
    
    local borderWidth = 60
    for i = 1, #acVo.stepList do
        -- local posX = 20 + acVo.stepList[i].num / acVo.stepList[#acVo.stepList].num * (640 - 20 - 180)
        local posX = borderWidth + (640 - borderWidth * 2) / #acVo.stepList * i - 10
        
        local gboxSp = LuaCCSprite:createWithSpriteFrameName("acBjbz_box.png", boxClickHandler)
        gboxSp:setPosition(ccp(posX, posY + 10))
        gboxSp:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(gboxSp, 20)
        -- gboxSp:setScale(64 / gboxSp:getContentSize().width)
        self.gboxSp[i] = gboxSp
        gboxSp:setTag(1000 + i)
        gboxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        
        local boxSign = CCSprite:createWithSpriteFrameName("acGqlh_sign.png")
        boxSign:setAnchorPoint(ccp(1, 0))
        boxSign:setPosition(ccp(posX + gboxSp:getContentSize().width / 2, posY - gboxSp:getContentSize().height / 2))
        self.bgLayer:addChild(boxSign, 40)
        boxSign:setVisible(false)
        self.boxSign[i] = boxSign
        
        local numLb = GetTTFLabel(acVo.stepList[i].num, 20)
        numLb:setAnchorPoint(ccp(0.5, 0.5))
        numLb:setPosition(ccp(posX, posY - 40))
        self.bgLayer:addChild(numLb, 40)
        numLb:setColor(G_PropertyColor23)
        
        local numBg = CCSprite:createWithSpriteFrameName("acBjbz_num_bg.png")
        numBg:setAnchorPoint(ccp(0.5, 0.5))
        numBg:setPosition(ccp(posX, posY - 35))
        self.bgLayer:addChild(numBg, 4)
        
        --可领取特效
        local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        lightSp:setAnchorPoint(ccp(0.5, 0.5))
        lightSp:setPosition(ccp(posX, posY + 10))
        self.bgLayer:addChild(lightSp, 1)
        -- 缩放
        local lightScale = gboxSp:getContentSize().width * 1.5 / lightSp:getContentSize().width
        lightSp:setScale(lightScale)
        local acRotate = CCRotateBy:create(1, 90)
        local acForever = CCRepeatForever:create(acRotate)
        lightSp:runAction(acForever)
        lightSp:setVisible(false)
        self.lightSp[i] = lightSp
        
        local lightSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        lightSp1:setAnchorPoint(ccp(0.5, 0.5))
        lightSp1:setPosition(ccp(posX, posY + 10))
        self.bgLayer:addChild(lightSp1, 1)
        lightSp1:setScale(gboxSp:getContentSize().width * 1.5 / lightSp1:getContentSize().width)
        local acRotate1 = CCRotateBy:create(1, -90)
        local acForever1 = CCRepeatForever:create(acRotate1)
        lightSp1:runAction(acForever1)
        lightSp1:setVisible(false)
        self.lightSp1[i] = lightSp1
    end
    -------------------------------------------------------------------
    local logY=G_VisibleSizeHeight - 760 - 20 - yOffset+120
    local function clickBoxHandler()
        G_showReward(acVo.pool, self.layerNum, CCSizeMake(600, 600))
    end
    local boxSp = LuaCCSprite:createWithSpriteFrameName("acXpzp_reward_box.png", clickBoxHandler)
    boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    boxSp:setAnchorPoint(ccp(0.5, 0))
    boxSp:setPosition(60, logY)
    self.bgLayer:addChild(boxSp, 1)
    boxSp:setScale(0.6)
    
    local awardLb = GetTTFLabelWrap(getlocal("activity_bzdh_award"), 20, CCSizeMake(100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
    awardLb:setAnchorPoint(ccp(0.5, 1))
    -- awardLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(awardLb, 1)
    awardLb:setPosition(ccp(60, logY))
    
    local function clickLogHandler()
        local function getReportLogCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                print_r(sData, "getReportLog")
                if sData.data.report == nil or #sData.data.report == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_huoxianmingjiang_log_tip0"), 30)
                    do return end
                end
                
                local record = {}
                if sData.data.report then
                    for k, v in pairs(sData.data.report) do
                        local desc = ""
                        if v[2] then
                            desc = getlocal("activity_bjbz_tab3_btn", {v[2]})
                        end
                        local reward = {}
                        if v[3] then
                            for m, n in pairs(v[3]) do
                                for kk, vv in pairs(FormatItem(n)) do
                                    table.insert(reward, vv)
                                end
                            end
                        end
                        table.insert(record, {award = reward, time = v[1], desc = desc, colorTb = colorTb})
                    end
                end
                local function sortFunc(a, b)
                    if a and b and a.time and b.time then
                        return tonumber(a.time) > tonumber(b.time)
                    end
                end
                table.sort(record, sortFunc)
                local recordCount = SizeOfTable(record)
                if recordCount == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_huoxianmingjiang_log_tip0"), 30)
                    do return end
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png", CCSizeMake(550, G_VisibleSizeHeight - 300), CCRect(130, 50, 1, 1), getlocal("activity_customLottery_RewardRecode"), record, false, self.layerNum + 1, confirmHandler, true, 10)
            end
        end
        socketHelper:bjbz_getReportLog(getReportLogCallback)
    end
    local logSp = LuaCCSprite:createWithSpriteFrameName("acCollect_history.png", clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    logSp:setScale(0.6)
    logSp:setAnchorPoint(ccp(0.5, 0))
    logSp:setPosition(G_VisibleSizeWidth - 60, logY)
    self.bgLayer:addChild(logSp, 1)
    
    local logLb = GetTTFLabel(getlocal("activity_bzdh_log"), 20)
    logLb:setAnchorPoint(ccp(0.5, 1))
    -- logLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(logLb, 1)
    logLb:setPosition(ccp(G_VisibleSizeWidth - 60, logY))
    -----------------------------------------------------------------------------------------
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_ONE
    blendFunc.dst = GL_ONE
    
    local light1Sp = CCSprite:createWithSpriteFrameName("acBjbz_light1.png")
    light1Sp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(light1Sp)
    light1Sp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 550 - 15 - 25 - yOffset / 2))
    light1Sp:runAction(CCRepeatForever:create(CCRotateBy:create(20, 360)))
    light1Sp:setBlendFunc(blendFunc)
    
    local light2Sp = CCSprite:createWithSpriteFrameName("acBjbz_light2.png")
    light2Sp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(light2Sp)
    light2Sp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 550 - 15 - 25 - yOffset / 2))
    light2Sp:runAction(CCRepeatForever:create(CCRotateBy:create(20, -360)))
    light2Sp:setBlendFunc(blendFunc)
    
    local bigBoxSp = CCSprite:createWithSpriteFrameName("acBjbz_big_box.png")
    bigBoxSp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(bigBoxSp)
    bigBoxSp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 585 - 15 - 25 - yOffset / 2))
    
    local light3Sp = CCSprite:createWithSpriteFrameName("acBjbz_light3.png")
    light3Sp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(light3Sp)
    light3Sp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 615 - 15 - 25 - yOffset / 2))
    light3Sp:runAction(CCRepeatForever:create(CCRotateBy:create(20, 360)))
    light3Sp:setBlendFunc(blendFunc)
    
    local oneGemsSp = CCSprite:createWithSpriteFrameName("acBjbz_bjbz_a1.png")
    oneGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(270, G_VisibleSizeHeight - 720 - 25 - yOffset))
    oneGemsSp:setScale(30 / oneGemsSp:getContentSize().width)
    
    local numLb = GetTTFLabel(getlocal("ownedGem", {}), 20)
    numLb:setAnchorPoint(ccp(0, 0.5))
    numLb:setPosition(ccp(270, G_VisibleSizeHeight - 720 - 25 - yOffset))
    self.bgLayer:addChild(numLb, 2)
    -- numLb:setColor(G_PropertyColor23)
    self.numLb = numLb
    
    local descLb = GetTTFLabelWrap(getlocal("activity_bjbz_tab3_bottom_Desc", {}), 20, CCSizeMake(560, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
    descLb:setAnchorPoint(ccp(0.5, 0.5))
    descLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 720 - 25 - 25 - yOffset-10))
    self.bgLayer:addChild(descLb, 2)
    -----------------------------------------------------------------------------------------
    for i = 1, 2 do
        local oneGemsSp = CCSprite:createWithSpriteFrameName("acBjbz_bjbz_a1.png")
        oneGemsSp:setAnchorPoint(ccp(1, 0.5))
        self.bgLayer:addChild(oneGemsSp)
        oneGemsSp:setPosition(ccp(110 + 410 * (i - 1), G_VisibleSizeHeight - 835 - yOffset))
        oneGemsSp:setScale(30 / oneGemsSp:getContentSize().width)
        
        local oneCostLb = GetTTFLabel((i == 1 and {1} or {acVo.costMul})[1], 22)
        oneCostLb:setAnchorPoint(ccp(0, 0.5))
        oneCostLb:setColor(ccc3(255, 255, 255))
        self.bgLayer:addChild(oneCostLb)
        oneCostLb:setPosition(ccp(110 + 410 * (i - 1), G_VisibleSizeHeight - 835 - yOffset))
        self.oneCostLb = oneCostLb
        
        local function oneCost()
            PlayEffect(audioCfg.mouseClick)
            
            local function bjbzLottery()
                local function bjbzLotteryCallback(fn, data)
                    local ret, sData = base:checkServerData(data)
                    print_r(sData, "bjbzLotteryCallback")
                    if ret == true then
                        acVo:updateSpecialData(sData.data.bjbz)
                        self.award = FormatItem2(sData.data.bjbz.r, true, false)
                        playerVoApi:setGems(sData.data.bjbz.curgems)
                        acBjbzVoApi:daDian(#acVo.stepList + #acVo.taskList + i)
                        
                        local function callback(...)
                            G_showRewardTip(self.award, true)
                            setBtnEnable(true)
                            self:updateUI()
                            self.award = {}
                        end
                        
                        self:play(callback)
                    end
                end
                socketHelper:bjbz_lottery((i == 1 and {1} or {acVo.costMul})[1], bjbzLotteryCallback)
                setBtnEnable(false)
            end
            
            local function confirmHandler()
                if (i == 1 and playerVoApi:getGems() >= acVo.cost1) or
                    (i == 2 and playerVoApi:getGems() >= (acVo.costMul - acVo.bjbz_a1) * (acVo.cost2 / acVo.costMul)) then -- 钻石够,直接抽
                    bjbzLottery()
                else -- 提示钻石不足
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("notEnoughGem"), 30)
                end
            end
            
            if i == 1 and acVo.bjbz_a1 < 1 then -- 单抽数量不足,提示用金币
                local smallD = smallDialog:new()
                smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), confirmHandler,
                getlocal("dialog_title_prompt"), getlocal("activity_bjbz_tab3_btn_not_enough", {acVo.cost1}), nil, self.layerNum + 1)
            elseif i == 2 and acVo.bjbz_a1 < 10 then -- 多抽数量不足,提示用金币
                local smallD = smallDialog:new()
                smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), confirmHandler,
                getlocal("dialog_title_prompt"), getlocal("activity_bjbz_tab3_btn_not_enough", {(acVo.costMul - acVo.bjbz_a1) * (acVo.cost2 / acVo.costMul)}), nil, self.layerNum + 1)
            else -- 数量够,直接抽
                bjbzLottery()
            end
        end
        local oneCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", oneCost, 6, getlocal("activity_bjbz_tab3_btn", {(i == 1 and {1} or {acVo.costMul})[1]}), 22, 7)
        oneCostBtn:setAnchorPoint(ccp(0.5, 0.5))
        oneCostBtn:setScale(0.9)
        self.costBtns[i] = oneCostBtn
        local oneCostMenu = CCMenu:createWithItem(oneCostBtn)
        oneCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        oneCostMenu:setPosition(ccp(110 + 410 * (i - 1), G_VisibleSizeHeight - 885 - yOffset))
        self.bgLayer:addChild(oneCostMenu)
    end
    
    -----------------------------------------------------
    local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    maskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 190))
    maskBkg:setAnchorPoint(ccp(0, 0))
    maskBkg:setPosition(ccp(9999, 20))
    maskBkg:setOpacity(200)
    self.bgLayer:addChild(maskBkg, 40)
    maskBkg:setTouchPriority(-(self.layerNum - 1) * 20 - 15)
    maskBkg:setIsSallow(true)
    self.maskBkg = maskBkg
    
    local maskLb = GetTTFLabelWrap(getlocal("activity_bjbz_over"), G_getLS(30,22), CCSizeMake(560, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setColor(G_ColorRed)
    maskLb:setPosition(ccp(maskBkg:getContentSize().width * 0.5, maskBkg:getContentSize().height * 0.5))
    maskBkg:addChild(maskLb)
    
    self:updateUI()
end

function acBjbzTab3:play(callback)
    local yOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yOffset = 1136 - 960
    end
    
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_ONE
    blendFunc.dst = GL_ONE
    
    local light1Sp = CCSprite:createWithSpriteFrameName("acBjbz_play1.png")
    light1Sp:setAnchorPoint(ccp(0.5, 0.5))
    light1Sp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 468 - 25 - yOffset / 2))
    self.bgLayer:addChild(light1Sp, 10)
    light1Sp:setTag(50001)
    light1Sp:setOpacity(0)
    light1Sp:setScale(2)
    light1Sp:setBlendFunc(blendFunc)
    
    local function handCallback()
        light1Sp:removeFromParentAndCleanup(true)
        if(callback)then
            callback()
        end
    end
    
    local acArr = CCArray:create()
    local fade1 = CCFadeTo:create(0.27, 255)
    acArr:addObject(fade1)
    local fade2 = CCFadeOut:create(0.73 - 0.27)
    acArr:addObject(fade2)
    local callFunc2 = CCCallFuncN:create(handCallback)
    acArr:addObject(callFunc2)
    local seq = CCSequence:create(acArr)
    light1Sp:runAction(seq)
    -----------------------------------------------------------------------------------------------------------
    local light2Sp = CCSprite:createWithSpriteFrameName("acBjbz_play2.png")
    light2Sp:setAnchorPoint(ccp(0.5, 0.5))
    light2Sp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 617 - 25 - yOffset / 2))
    self.bgLayer:addChild(light2Sp, 10)
    light2Sp:setTag(50002)
    light2Sp:setOpacity(0)
    light2Sp:setScale(2)
    light2Sp:setBlendFunc(blendFunc)
    
    local function handCallback()
        light2Sp:removeFromParentAndCleanup(true)
    end
    
    local acArr = CCArray:create()
    local fade1 = CCFadeTo:create(0.07, 255 * 0.5)
    acArr:addObject(fade1)
    local fade1 = CCFadeTo:create(0.14 - 0.07, 255 * 0.2)
    acArr:addObject(fade1)
    local fade1 = CCFadeTo:create(0.28 - 0.14, 255)
    acArr:addObject(fade1)
    local fade2 = CCFadeOut:create(0.42 - 0.28)
    acArr:addObject(fade2)
    local callFunc2 = CCCallFuncN:create(handCallback)
    acArr:addObject(callFunc2)
    local seq = CCSequence:create(acArr)
    light2Sp:runAction(seq)
    -----------------------------------------------------------------------------------------------------------
    local light3Sp = CCSprite:createWithSpriteFrameName("acBjbz_play3.png")
    light3Sp:setAnchorPoint(ccp(0.5, 0.5))
    light3Sp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 625 - 25 - yOffset / 2))
    self.bgLayer:addChild(light3Sp, 10)
    light3Sp:setTag(50003)
    -- light3Sp:setOpacity(0)
    -- light3Sp:setScale(2)
    light3Sp:setBlendFunc(blendFunc)
    
    local function handCallback()
        light3Sp:removeFromParentAndCleanup(true)
    end
    
    local acArr = CCArray:create()
    local delay = CCDelayTime:create(0.07)
    acArr:addObject(delay)
    local scale = CCScaleTo:create(0.21 - 0.07, 2.333)
    acArr:addObject(scale)
    local scale = CCScaleTo:create(0.53 - 0.21, 0.01)
    acArr:addObject(scale)
    local callFunc2 = CCCallFuncN:create(handCallback)
    acArr:addObject(callFunc2)
    local seq = CCSequence:create(acArr)
    light3Sp:runAction(seq)
    -----------------------------------------------------------------------------------------------------------
    local light4Sp = CCSprite:createWithSpriteFrameName("acBjbz_play4.png")
    light4Sp:setAnchorPoint(ccp(0.5, 0.5))
    light4Sp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 635 - 25 - yOffset / 2))
    self.bgLayer:addChild(light4Sp, 9)
    light4Sp:setTag(50004)
    -- light4Sp:setOpacity(0)
    light4Sp:setScale(0.01)
    light4Sp:setBlendFunc(blendFunc)
    
    local function handCallback()
        light4Sp:removeFromParentAndCleanup(true)
    end
    
    local fade = CCFadeOut:create(0.42 - 0.14)
    local rotate = CCRotateTo:create(0.42 - 0.14, -45)
    local scale = CCScaleTo:create(0.42 - 0.14, 3.5)
    local carray = CCArray:create()
    carray:addObject(fade)
    carray:addObject(rotate)
    carray:addObject(scale)
    local spawn = CCSpawn:create(carray)
    
    local acArr = CCArray:create()
    local scale = CCScaleTo:create(0.14, 1)
    acArr:addObject(scale)
    acArr:addObject(spawn)
    local callFunc2 = CCCallFuncN:create(handCallback)
    acArr:addObject(callFunc2)
    local seq = CCSequence:create(acArr)
    light4Sp:runAction(seq)
end

function acBjbzTab3:updateUI()
    local acVo = acBjbzVoApi:getAcVo()
    
    local isStop = acBjbzVoApi:isOver()
    if isStop == true then
        self.maskBkg:setPosition(ccp(0, 20))
    else
        self.maskBkg:setPosition(ccp(9999, 20))
    end
    
    self.timesLb:setString(getlocal("activity_bjbz_tab3_times", {acVo.times}))
    self.numLb:setString(getlocal("ownedGem", {acVo.bjbz_a1}))
    
    for i = 1, #acVo.stepList do
        local boxSp = self.gboxSp[i]
        local boxSign = self.boxSign[i]
        local lightSp = self.lightSp[i]
        local lightSp1 = self.lightSp1[i]
        
        if(acVo.box[i] == 2)then
            boxSign:setVisible(true)
        end
        
        if(acVo.box[i] ~= 2 and acVo.times >= acVo.stepList[i].num)then
            local time = 0.1
            local rotate1 = CCRotateTo:create(time, 30)
            local rotate2 = CCRotateTo:create(time, -30)
            local rotate3 = CCRotateTo:create(time, 20)
            local rotate4 = CCRotateTo:create(time, -20)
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
            boxSp:runAction(repeatForever)
            
            lightSp:setVisible(true)
            lightSp1:setVisible(true)
        else
            boxSp:stopAllActions()
            lightSp:setVisible(false)
            lightSp1:setVisible(false)
            boxSp:setRotation(0)
        end
    end
    
    ----------------------------------------------------
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(401), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(402), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(403), "CCProgressTimer")
    
    local curInterval = 0
    for i = 1, #acVo.stepList do
        if(acVo.times > acVo.stepList[i].num)then
            curInterval = i
        else
            break
        end
    end
    local a, b = 0, 0
    if(curInterval == 0)then
        a = acVo.times
        b = acVo.stepList[curInterval + 1].num
    elseif(curInterval == #acVo.stepList)then
    else
        a = acVo.times - acVo.stepList[curInterval].num
        b = acVo.stepList[curInterval + 1].num - acVo.stepList[curInterval].num
    end
    local curInterval = curInterval + a / b
    timerSprite:setPercentage(curInterval / #acVo.stepList * 100)
end

function acBjbzTab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
