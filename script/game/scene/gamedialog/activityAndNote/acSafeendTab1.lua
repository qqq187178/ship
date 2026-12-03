acSafeendTab1 = commonDialog:new()

function acSafeendTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    self.award = {}

    return nc
end 

function acSafeendTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent

    self:initView()
    return self.bgLayer
end

function acSafeendTab1:initView()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end

    local function touchDialog()
        if(next(self.award) ~= nil)then
            PlayEffect(audioCfg.mouseClick)
            print("跳过动画")

            G_showRewardTip(self.award, true)
            self.multiCostBtn:setEnabled(true)
            self.oneCostBtn:setEnabled(true)
            self:updateUI()
            self.award = {}

            for i = 1, 10 do
                local sp = tolua.cast(self.bgLayer:getChildByTag(10000 + i), "CCSprite")
                if(sp)then
                    sp:removeFromParentAndCleanup(true)
                end

                local sp = tolua.cast(self.bgLayer:getChildByTag(12000 + i), "CCSprite")
                if(sp)then
                    sp:removeFromParentAndCleanup(true)
                end
            end
            local planeSp = tolua.cast(self.bgLayer:getChildByTag(11000), "CCSprite")
            if(planeSp)then
                planeSp:removeFromParentAndCleanup(true)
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
    self.bgLayer:addChild(touchDialogBg, 10)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bg = CCSprite:create("public/acSafeend_upbg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5, 1))
    bg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160)
    -- bg:setScaleY((bg:getContentSize().height + yPosOffset / 2) / bg:getContentSize().height)
    self.bgLayer:addChild(bg, -1)

    local acVo = acSafeendVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_getLS(20,18))
    messageLabel:setAnchorPoint(ccp(0, 0.5))
    messageLabel:setPosition(ccp(G_getLS(240,160), G_VisibleSizeHeight - 175))-- - yPosOffset / 4))
    self.bgLayer:addChild(messageLabel)
    messageLabel:setColor(G_PropertyColor26)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(340, 70), getlocal("activity_safeend_desc"), 18, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(240, G_VisibleSizeHeight - 260))-- - yPosOffset / 4))
    -- desTv:setAnchorPoint(ccp(0,0.5))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(5)
    -- desLabel:setColor(G_PropertyColor26)
    -- desLabel:setFontSize(20)

    local maskSp1 = CCSprite:createWithSpriteFrameName("acSafeend_mask.png")
    maskSp1:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(maskSp1, 1)
    maskSp1:setPosition(ccp(0, G_VisibleSizeHeight - 310 - 61))-- - yPosOffset / 2)) 

    local maskSp2 = CCSprite:createWithSpriteFrameName("acSafeend_mask.png")
    maskSp2:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(maskSp2, 1)
    maskSp2:setPosition(ccp(G_VisibleSizeWidth, G_VisibleSizeHeight - 310 - 61))-- - yPosOffset / 2)) 

    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)

        local tabStr = {}
        if base.harmonyversion == 1 then
            local rewardData = G_getShenHeAward(acSafeendVoApi.name)
            local reward = FormatItem(rewardData)[1]
            tabStr = {" ", getlocal("sh_activity_safeend_notice3"), " ", getlocal("sh_activity_safeend_notice2", {reward.name}), " ", getlocal("sh_activity_safeend_notice1", {reward.name}), " "}
        else
            tabStr = {" ", getlocal("activity_safeend_notice2"), " ", getlocal("activity_safeend_notice1"), " "}
        end
        local tabColor = {nil, nil, nil, nil, nil, nil, nil, nil, nil} 
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("BtnInfor.png", "BtnInfor_Down.png", "BtnInfor.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    menuItemDesc:setScale(0.8)
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - 200 + 15))-- - yPosOffset / 4))
    self.bgLayer:addChild(menuDesc)
    -------------------------------------------------------------------
    local function clickBoxHandler()
        G_showReward(acVo.pool, self.layerNum + 1, CCSizeMake(600, 650), true, getlocal("activity_safeend_award_title"), "")
    end
    local boxSp = LuaCCSprite:createWithSpriteFrameName("giftBox.png", clickBoxHandler)
    boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    boxSp:setAnchorPoint(ccp(0.5, 0))
    boxSp:setPosition(G_VisibleSizeWidth - 90, G_VisibleSizeHeight - 770 - yPosOffset)
    self.bgLayer:addChild(boxSp, 1)
    boxSp:setScale(0.5)
    
    local awardLb = GetTTFLabelWrap(getlocal("activity_bzdh_award"), 20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    awardLb:setAnchorPoint(ccp(0.5, 1))
    -- awardLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(awardLb, 1)
    awardLb:setPosition(ccp(G_VisibleSizeWidth - 90, G_VisibleSizeHeight - 770 - yPosOffset))

    local function clickLogHandler()
        local function getReportLogCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then 
                if sData.data.report == nil or #sData.data.report == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_huoxianmingjiang_log_tip0"), 30)
                    do return end
                end

                local record = {}
                if sData.data.report then
                    for k, v in pairs(sData.data.report) do
                        if v[3] and v[3] == 1 then
                            if(base.harmonyversion == 1)then
                                desc = getlocal("sh_activity_safeend_one")-- .. "("..getlocal("activity_safeend_log", {v[4]}) .. ")"
                            else
                                desc = getlocal("activity_safeend_one")-- .. "("..getlocal("activity_safeend_log", {v[4]}) .. ")"
                            end
                        else
                            if(base.harmonyversion == 1)then
                                desc = getlocal("sh_activity_safeend_multi")-- .. "("..getlocal("activity_safeend_log", {v[4]}) .. ")"
                            else
                                desc = getlocal("activity_safeend_multi")-- .. "("..getlocal("activity_safeend_log", {v[4]}) .. ")"
                            end
                        end
                        reward = {}
                        if v[4] then
                            table.insert(reward, FormatItem(v[4][1])[1])
                        end
                        for m, n in pairs(v[2]) do
                            if n.se then
                                n.se2 = n.se
                                n.se = nil
                            end
                            table.insert(reward, FormatItem(n)[1])
                        end
                        local colorTb = {nil, G_ColorYellowPro, nil}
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
        socketHelper:safeend_getReportLog(getReportLogCallback)
    end
    local logSp = LuaCCSprite:createWithSpriteFrameName("acCollect_history.png", clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    logSp:setScale(0.8)
    logSp:setAnchorPoint(ccp(0.5, 0))
    logSp:setPosition(77, G_VisibleSizeHeight - 770 - yPosOffset)
    self.bgLayer:addChild(logSp, 1)
    
    local logLb = GetTTFLabel(getlocal("activity_bzdh_log"), 20)
    logLb:setAnchorPoint(ccp(0.5, 1))
    -- logLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(logLb, 1)
    logLb:setPosition(ccp(77, G_VisibleSizeHeight - 770 - yPosOffset))

    local oneGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(165, G_VisibleSizeHeight - 850 - yPosOffset))
    
    local oneCostLb = GetTTFLabel(tostring(acVo.cost1), 22)
    oneCostLb:setAnchorPoint(ccp(0, 0.5))
    oneCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(oneCostLb)
    oneCostLb:setPosition(ccp(165, G_VisibleSizeHeight - 850 - yPosOffset))
    self.oneCostLb = oneCostLb

    local function oneCost()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function safeendLottery()
            local free = 0
            if(acSafeendVoApi:isFree() == true)then
                free = 1
            end
            local function safeendLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "safeendLotteryCallback")
                if ret == true then
                    acSafeendVoApi:daDian(1)
                    acVo:updateSpecialData(sData.data.safeend)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.safeend.hReward then
                        local rd = FormatItem(sData.data.safeend.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    for k, v in pairs(sData.data.safeend.reward) do
                        local obj = FormatItem(v)[1]
                        table.insert(self.award, obj)
                        if obj.type == "h" then
                            heroVoApi:addSoul(obj.key, tonumber(obj.num))
                        else
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                    end
                    
                    if(free == 0)then
                        playerVoApi:setGems(playerVoApi:getGems() - acVo.cost1)
                    end

                    local function callback(...)
                        G_showRewardTip(self.award, true)
                        self.multiCostBtn:setEnabled(true)
                        self.oneCostBtn:setEnabled(true)
                        self:updateUI()
                        self.award = {}
                    end

                    self:play(1,sData.data.safeend.reward, callback)
                end
            end
            socketHelper:safeend_lottery(free, 1, safeendLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end

        local function buyGems()
            if G_checkClickEnable() == false then
                do
                    return
                end
            end
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end

        local function touchBuy()
            safeendLottery()
        end

        if playerVo.gems < tonumber(acVo.cost1) and acSafeendVoApi:isFree() == false then
            local num = tonumber(acVo.cost1) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost1), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end 
    local oneCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", oneCost, 6, getlocal("activity_safeend_one"), 22, 7)
    oneCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    oneCostBtn:setScale(0.9)
    self.oneCostBtn = oneCostBtn
    local oneCostMenu = CCMenu:createWithItem(oneCostBtn)
    oneCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    oneCostMenu:setPosition(ccp(170, G_VisibleSizeHeight - 900 - yPosOffset))
    self.bgLayer:addChild(oneCostMenu)

    local tenGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(tenGemsSp)
    tenGemsSp:setPosition(ccp(470, G_VisibleSizeHeight - 850 - yPosOffset))
    
    local tenCostLb = GetTTFLabel(tostring(acVo.cost2), 22)
    tenCostLb:setAnchorPoint(ccp(0, 0.5))
    tenCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(tenCostLb)
    tenCostLb:setPosition(ccp(470, G_VisibleSizeHeight - 850 - yPosOffset))
    self.tenCostLb = tenCostLb

    local function multiCost()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function safeendLottery()
            local function safeendLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "safeendLotteryCallback")
                if ret == true then
                    acSafeendVoApi:daDian(2)
                    acVo:updateSpecialData(sData.data.safeend)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.safeend.hReward then
                        local rd = FormatItem(sData.data.safeend.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    for k, v in pairs(sData.data.safeend.reward) do
                        local obj = FormatItem(v)[1]
                        table.insert(self.award, obj)
                        if obj.type == "h" then
                            heroVoApi:addSoul(obj.key, tonumber(obj.num))
                        else
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                    end

                    playerVoApi:setGems(playerVoApi:getGems() - acVo.cost2)
                    
                    local function callback(...)
                        G_showRewardTip(self.award, true)
                        self.multiCostBtn:setEnabled(true)
                        self.oneCostBtn:setEnabled(true)
                        self:updateUI()
                        self.award = {}
                    end

                    self:play(10,sData.data.safeend.reward, callback)
                end
            end
            local free = 0
            if(acSafeendVoApi:isFree() == true)then
                free = 1
            end
            socketHelper:safeend_lottery(free, 10, safeendLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end

        local function buyGems()
            if G_checkClickEnable() == false then
                do
                    return
                end
            end
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end

        local function touchBuy()
            safeendLottery()
        end

        local acVo = acSafeendVoApi:getAcVo()
        if acSafeendVoApi:isFree() == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_Gqlh_has_free"), 30)
            do return end
        end

        if playerVo.gems < tonumber(acVo.cost2) then
            local num = tonumber(acVo.cost2) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost2), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end
    local multiCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", multiCost, 8, getlocal("activity_safeend_multi"), 22, 9)
    multiCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    multiCostBtn:setScale(0.9)
    self.multiCostBtn = multiCostBtn
    local multiCostMenu = CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    multiCostMenu:setPosition(ccp(480, G_VisibleSizeHeight - 900 - yPosOffset))
    self.bgLayer:addChild(multiCostMenu)
    -------------------------------------------------------------------
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bg = CCSprite:create("public/acSafeend_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5, 1))
    bg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 275)-- - yPosOffset / 2)
    bg:setScaleY((550 + yPosOffset) / bg:getContentSize().height)
    self.bgLayer:addChild(bg, -1)

    -------------------------------------------------------------------

    if base.harmonyversion == 1 then
        local rewardData = G_getShenHeAward(acSafeendVoApi.name)
        local reward = FormatItem(rewardData)[1]

        -- local shenHeBg=CCSprite:createWithSpriteFrameName("acGqlh_descBg.png")
        -- shenHeBg:setAnchorPoint(ccp(0.5,0.5))
        -- self.bgLayer:addChild(shenHeBg)
        -- shenHeBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-930-yPosOffset))
        -- shenHeBg:setScaleX(300/shenHeBg:getContentSize().width)
        -- shenHeBg:setScaleY(30/shenHeBg:getContentSize().height)

        local shenHeLb = GetTTFLabel(getlocal("sh_activity_safeend_shenHeDesc", {reward.name}), 18)
        shenHeLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 952 - yPosOffset + 13))
        -- shenHeLb:setColor(ccc3(112,148,163))

        -- local btnOne = tolua.cast(self.bgLayer:getChildByTag(6),"CCMenuItemSprite")
        local btnLbOne = tolua.cast(self.oneCostBtn:getChildByTag(7), "CCLabelTTF")
        btnLbOne:setString(getlocal("sh_activity_safeend_one"))

        -- local btnMulti = tolua.cast(self.bgLayer:getChildByTag(8),"CCMenuItemSprite")
        local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9), "CCLabelTTF")
        btnLbMulti:setString(getlocal("sh_activity_safeend_multi"))

        oneGemsSp:setPositionY(oneGemsSp:getPositionY() + 8)
        oneCostLb:setPositionY(oneCostLb:getPositionY() + 8)
        tenGemsSp:setPositionY(tenGemsSp:getPositionY() + 8)
        tenCostLb:setPositionY(tenCostLb:getPositionY() + 8)
        oneCostMenu:setPositionY(oneCostMenu:getPositionY() + 13)
        multiCostBtn:setPositionY(multiCostBtn:getPositionY() + 13)
    end
    
    self:updateUI()
end

function acSafeendTab1:play(num,reward, callback)
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local flyTime = 3
    local packageInterval = 0.15
    local multiStartDelayTime = 0.8
    local pakcageFlyTime = 3

    local planeSp = CCSprite:createWithSpriteFrameName("acSafeend_plane.png")
    planeSp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(planeSp)
    planeSp:setPosition(ccp(G_VisibleSizeWidth + planeSp:getContentSize().width / 2, G_VisibleSizeHeight - 310 - planeSp:getContentSize().height / 2))-- - yPosOffset / 2)) 
    planeSp:setTag(11000)

    local function playCallback()
        planeSp:removeFromParentAndCleanup(true)
        if(callback)then
            callback()
        end
    end
    local move = CCMoveTo:create(flyTime, ccp(-planeSp:getContentSize().width / 2, G_VisibleSizeHeight - 310 - planeSp:getContentSize().height / 2))-- - yPosOffset / 2))
    local callFunc2 = CCCallFuncN:create(playCallback)
    local acArr = CCArray:create()
    acArr:addObject(move)
    acArr:addObject(CCDelayTime:create(0.3+0.5))
    acArr:addObject(callFunc2)
    local seq = CCSequence:create(acArr)
    planeSp:runAction(seq)

    local delayTime = flyTime / 2
    if(num > 1)then
        delayTime = multiStartDelayTime 
    end

    for i = 1, num do
        local function createPackage()
            local packageSp = CCSprite:createWithSpriteFrameName("acSafeend_reward.png")
            packageSp:setAnchorPoint(ccp(0.5, 1))
            self.bgLayer:addChild(packageSp)
            packageSp:setPosition(ccp(planeSp:getPositionX(), planeSp:getPositionY())) 
            packageSp:setRotation(math.random(-10, 10))
            packageSp:setTag(10000 + i)

            local function moveCallback()
                packageSp:removeFromParentAndCleanup(true)
            end

            local function createItemIcon()
                local itemSp = G_getItemIcon(FormatItem(reward[i])[1],50,false)
                itemSp:setAnchorPoint(ccp(0.5, 0.5))
                self.bgLayer:addChild(itemSp)
                itemSp:setPosition(ccp(packageSp:getPositionX(), packageSp:getPositionY()-50)) 
                itemSp:setTag(12000 + i)

                local function itemMoveCallback()
                    itemSp:removeFromParentAndCleanup(true)
                end

                local move = CCMoveBy:create(0.5, ccp(0, 50))
                local fade = CCFadeOut:create(0.3) 
                local callFunc2 = CCCallFuncN:create(itemMoveCallback)
                local acArr = CCArray:create()
                acArr:addObject(move)
                acArr:addObject(fade)
                acArr:addObject(callFunc2)
                local seq = CCSequence:create(acArr)
                itemSp:runAction(seq)
            end

            local move = CCMoveBy:create(pakcageFlyTime, ccp(0, -320 - yPosOffset + 100))
            local callFunc1 = CCCallFuncN:create(createItemIcon)
            local fade = CCFadeOut:create(1) 
            local callFunc2 = CCCallFuncN:create(moveCallback)
            local acArr = CCArray:create()
            acArr:addObject(move)
            acArr:addObject(callFunc1)
            acArr:addObject(fade)
            acArr:addObject(callFunc2)
            local seq = CCSequence:create(acArr)
            packageSp:runAction(seq)
        end
        local delay = CCDelayTime:create(delayTime + (i - 1) * packageInterval)
        local callFunc1 = CCCallFuncN:create(createPackage)
        local acArr = CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(callFunc1)
        local seq = CCSequence:create(acArr)
        planeSp:runAction(seq)
    end
end

function acSafeendTab1:updateUI()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local acVo = acSafeendVoApi:getAcVo()

    if(acSafeendVoApi:isFree() == true)then
        self.oneCostLb:setString(getlocal("daily_lotto_tip_2"))
    else
        self.oneCostLb:setString(tostring(acVo.cost1))
    end
end

function acSafeendTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
