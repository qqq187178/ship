acXpzpTab1 = commonDialog:new()

function acXpzpTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    self.award = {}

    return nc
end

function acXpzpTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent

    self:initView()
    return self.bgLayer
end

function acXpzpTab1:initView()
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

            for i = 1, 6 do
                local sp = tolua.cast(self.bgLayer:getChildByTag(20000 + i), "CCSprite")
                if(sp)then
                    sp:removeFromParentAndCleanup(true)
                end
            end
            self:initChips()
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

    local function bgClick(...)
    end
    local backSprite = CCSprite:createWithSpriteFrameName("acXpzp_upBg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    self.bgLayer:addChild(backSprite)

    local acVo = acXpzpVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_xpzp_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)

    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)

        local tabStr = {}
        if base.harmonyversion == 1 then
            local rewardData = G_getShenHeAward(acXpzpVoApi.name)
            local reward = FormatItem(rewardData)[1]
            tabStr = {" ", getlocal("sh_activity_xpzp_notice4"), " ", getlocal("sh_activity_xpzp_notice3"), " ", getlocal("sh_activity_xpzp_notice2", {reward.name}), " ", getlocal("sh_activity_xpzp_notice1", {reward.name}), " "}
        else
            tabStr = {" ", getlocal("activity_xpzp_notice3"), " ", getlocal("activity_xpzp_notice2"), " ", getlocal("activity_xpzp_notice1"), " "}
        end
        local tabColor = {nil, nil, nil, nil, nil, nil, nil, nil, nil}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("BtnInfor.png", "BtnInfor_Down.png", "BtnInfor.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    -- menuItemDesc:setScale(0.8)
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 200 + 10))
    self.bgLayer:addChild(menuDesc)
    -------------------------------------------------------------------
    local function clickBoxHandler()
        G_showReward2(acVo.flickReward, self.layerNum + 1, CCSizeMake(600, 650), true, getlocal("activity_xpzp_award_title2"), "", nil, nil, getlocal("activity_xpzp_award_title1"), acVo.normalReward)
    end
    local boxSp = LuaCCSprite:createWithSpriteFrameName("acXpzp_reward_box.png", clickBoxHandler)
    boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    boxSp:setAnchorPoint(ccp(0.5, 0))
    boxSp:setPosition(77, G_VisibleSizeHeight - 380)
    self.bgLayer:addChild(boxSp, 1)
    boxSp:setScale(0.8)
    local awardLb = GetTTFLabelWrap(getlocal("activity_bzdh_award"), 20,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    awardLb:setAnchorPoint(ccp(0.5, 1))
    -- awardLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(awardLb, 1)
    awardLb:setPosition(ccp(77, G_VisibleSizeHeight - 380))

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
                        if v[3] and v[3] == 1 then
                            if(base.harmonyversion == 1)then
                                desc = getlocal("sh_activity_xpzp_one")-- .. "("..getlocal("activity_xpzp_log", {v[4]}) .. ")"
                            else
                                desc = getlocal("activity_xpzp_one")-- .. "("..getlocal("activity_xpzp_log", {v[4]}) .. ")"
                            end
                        else
                            if(base.harmonyversion == 1)then
                                desc = getlocal("sh_activity_xpzp_multi", {v[3]})-- .. "("..getlocal("activity_xpzp_log", {v[4]}) .. ")"
                            else
                                desc = getlocal("activity_xpzp_multi", {v[3]})-- .. "("..getlocal("activity_xpzp_log", {v[4]}) .. ")"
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
        socketHelper:xpzp_getReportLog(getReportLogCallback)
    end
    local logSp = LuaCCSprite:createWithSpriteFrameName("acCollect_history.png", clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    logSp:setScale(0.8)
    logSp:setAnchorPoint(ccp(0.5, 0))
    logSp:setPosition(G_VisibleSizeWidth - 90, G_VisibleSizeHeight - 380)
    self.bgLayer:addChild(logSp, 1)
    
    local logLb = GetTTFLabel(getlocal("activity_bzdh_log"), 20)
    logLb:setAnchorPoint(ccp(0.5, 1))
    -- logLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(logLb, 1)
    logLb:setPosition(ccp(G_VisibleSizeWidth - 90, G_VisibleSizeHeight - 380))
    -------------------------------------------------------------------
    local oneGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(165, 125))
    
    local oneCostLb = GetTTFLabel(tostring(acVo.cost1), 22)
    oneCostLb:setAnchorPoint(ccp(0, 0.5))
    oneCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(oneCostLb)
    oneCostLb:setPosition(ccp(165, 125))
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

        local function xpzpLottery()
            local free = 0
            if(acXpzpVoApi:isFree() == true)then
                free = 1
            end
            local function xpzpLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "xpzpLotteryCallback")
                if ret == true then
                    local curChipNum = #acVo.rlog
                    acXpzpVoApi:daDian(1)
                    if(acVo.l+1==acVo.poolNum)then
                        acXpzpVoApi:daDian(3)
                    end
                    acVo:updateSpecialData(sData.data.xpzp)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.xpzp.hReward then
                        local rd = FormatItem(sData.data.xpzp.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    for k, v in pairs(sData.data.xpzp.reward) do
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

                    self:play(sData.data.xpzp.reward, curChipNum, callback)
                end
            end
            socketHelper:xpzp_lottery(free, 1, xpzpLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end

        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end

        local function touchBuy()
            xpzpLottery()
        end

        if playerVo.gems < tonumber(acVo.cost1) and acXpzpVoApi:isFree() == false then
            local num = tonumber(acVo.cost1) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost1), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end
    local oneCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", oneCost, 6, getlocal("activity_xpzp_one"), 22, 7)
    oneCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    oneCostBtn:setScale(0.9)
    self.oneCostBtn = oneCostBtn
    local oneCostMenu = CCMenu:createWithItem(oneCostBtn)
    oneCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    oneCostMenu:setPosition(ccp(170, 75))
    self.bgLayer:addChild(oneCostMenu)

    local tenGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(tenGemsSp)
    tenGemsSp:setPosition(ccp(470, 125))
    
    local tenCostLb = GetTTFLabel(tostring(acVo.cost2[acVo.l + 1]), 22)
    tenCostLb:setAnchorPoint(ccp(0, 0.5))
    tenCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(tenCostLb)
    tenCostLb:setPosition(ccp(470, 125))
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

        local function xpzpLottery()
            local function xpzpLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "xpzpLotteryCallback")
                if ret == true then
                    local cost2Idx = acVo.l+1
                    local curChipNum = #acVo.rlog
                    acXpzpVoApi:daDian(2)
                    acVo:updateSpecialData(sData.data.xpzp)
                    if(#acVo.rlog==0 and acVo.l==0)then
                        acXpzpVoApi:daDian(3)
                    end
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.xpzp.hReward then
                        local rd = FormatItem(sData.data.xpzp.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    for k, v in pairs(sData.data.xpzp.reward) do
                        local obj = FormatItem(v)[1]
                        table.insert(self.award, obj)
                        if obj.type == "h" then
                            heroVoApi:addSoul(obj.key, tonumber(obj.num))
                        else
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                    end

                    playerVoApi:setGems(playerVoApi:getGems() - acVo.cost2[cost2Idx])
                    
                    local function callback(...)
                        G_showRewardTip(self.award, true)
                        self.multiCostBtn:setEnabled(true)
                        self.oneCostBtn:setEnabled(true)
                        self:updateUI()
                        self.award = {}
                    end

                    self:play(sData.data.xpzp.reward, curChipNum, callback)
                end
            end
            local free = 0
            if(acXpzpVoApi:isFree() == true)then
                free = 1
            end
            socketHelper:xpzp_lottery(free, acVo.poolNum, xpzpLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end

        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end

        local function touchBuy()
            xpzpLottery()
        end

        local acVo = acXpzpVoApi:getAcVo()
        if acXpzpVoApi:isFree() == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_Gqlh_has_free"), 30)
            do return end
        end

        if playerVo.gems < tonumber(acVo.cost2[acVo.l + 1]) then
            local num = tonumber(acVo.cost2[acVo.l + 1]) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost2[acVo.l + 1]), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end
    local multiCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", multiCost, 8, getlocal("activity_xpzp_multi", {acVo.poolNum - acVo.l}), 22, 9)
    multiCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    multiCostBtn:setScale(0.9)
    self.multiCostBtn = multiCostBtn
    local multiCostMenu = CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    multiCostMenu:setPosition(ccp(480, 75))
    self.bgLayer:addChild(multiCostMenu)
    -------------------------------------------------------------------
    local blackBg = CCSprite:createWithSpriteFrameName("acXpzp_black.jpg")
    blackBg:setAnchorPoint(ccp(0.5, 1))
    self.bgLayer:addChild(blackBg, -1)
    blackBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    blackBg:setScaleX(640 / blackBg:getContentSize().width)
    blackBg:setScaleY((G_VisibleSizeHeight) / blackBg:getContentSize().height)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bg = CCSprite:create("public/acXpzp_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5, 1))
    bg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 163 - yPosOffset / 2)-- - yPosOffset / 2)
    -- bg:setScaleY((550 + yPosOffset) / bg:getContentSize().height)
    self.bgLayer:addChild(bg, -1)

    local midDescBg = CCSprite:createWithSpriteFrameName("acXpzp_midBg.png")
    midDescBg:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(midDescBg)
    midDescBg:setPosition(ccp(G_VisibleSizeWidth / 2, 180))

    local midDescLb = GetTTFLabelWrap(getlocal("activity_xpzp_mid_desc"), 20,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    midDescLb:setAnchorPoint(ccp(0.5, 0.5))
    midDescLb:setColor(G_subTitleColor)
    self.bgLayer:addChild(midDescLb, 1)
    midDescLb:setPosition(ccp(G_VisibleSizeWidth / 2, 180))
    -------------------------------------------------------------------
    local midIconBg = CCSprite:createWithSpriteFrameName("acXpzp_mid_icon_bg.png")
    midIconBg:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(midIconBg)
    midIconBg:setPosition(ccp(G_VisibleSizeWidth / 2, (G_VisibleSizeHeight - 378 - yPosOffset / 2 + G_VisibleSizeHeight - 714 - yPosOffset / 2) / 2))

    if base.harmonyversion == 1 then
        local rewardData = G_getShenHeAward(acXpzpVoApi.name)
        local reward = FormatItem(rewardData)[1]

        -- local shenHeBg=CCSprite:createWithSpriteFrameName("acGqlh_descBg.png")
        -- shenHeBg:setAnchorPoint(ccp(0.5,0.5))
        -- self.bgLayer:addChild(shenHeBg)
        -- shenHeBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-930-yPosOffset))
        -- shenHeBg:setScaleX(300/shenHeBg:getContentSize().width)
        -- shenHeBg:setScaleY(30/shenHeBg:getContentSize().height)

        local shenHeLb = GetTTFLabel(getlocal("sh_activity_xpzp_shenHeDesc", {reward.name}), 18)
        shenHeLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(G_VisibleSizeWidth / 2, 20))
        -- shenHeLb:setColor(ccc3(112,148,163))

        -- local btnOne = tolua.cast(self.bgLayer:getChildByTag(6),"CCMenuItemSprite")
        local btnLbOne = tolua.cast(self.oneCostBtn:getChildByTag(7), "CCLabelTTF")
        btnLbOne:setString(getlocal("sh_activity_xpzp_one"))

        -- local btnMulti = tolua.cast(self.bgLayer:getChildByTag(8),"CCMenuItemSprite")
        local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9), "CCLabelTTF")
        btnLbMulti:setString(getlocal("sh_activity_xpzp_multi", {acVo.poolNum - acVo.l}))

        oneGemsSp:setPositionY(oneGemsSp:getPositionY() + 8)
        oneCostLb:setPositionY(oneCostLb:getPositionY() + 8)
        tenGemsSp:setPositionY(tenGemsSp:getPositionY() + 8)
        tenCostLb:setPositionY(tenCostLb:getPositionY() + 8)
        oneCostMenu:setPositionY(oneCostMenu:getPositionY() + 13)
        multiCostBtn:setPositionY(multiCostBtn:getPositionY() + 13)
    end
    
    self:initChips()
    self:updateUI()
end

function acXpzpTab1:play(reward, curChipNum, callback)
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local acVo = acXpzpVoApi:getAcVo()
    local pos = {
        {191, G_VisibleSizeHeight - 443 - yPosOffset / 2},
        {322, G_VisibleSizeHeight - 378 - yPosOffset / 2},
        {450, G_VisibleSizeHeight - 442 - yPosOffset / 2},
        {191, G_VisibleSizeHeight - 643 - yPosOffset / 2},
        {322, G_VisibleSizeHeight - 714 - yPosOffset / 2},
        {450, G_VisibleSizeHeight - 643 - yPosOffset / 2},
    }

    if(curChipNum == 0)then
        self:initChips()
    end

    -- 统计有多少个芯片要镶嵌
    local chips = {}
    for k, v in pairs(reward) do
        local obj = FormatItem(v)[1]
        table.insert(chips, obj)
    end
    print_r(chips)

    -- 镶嵌位置
    local startIdx = curChipNum + 1
    local endIdx = curChipNum + 1 + #chips - 1
    if(endIdx > 6)then
        endIdx = 6
    end

    for posIdx = startIdx, endIdx do
        -- 光效
        local lightSp = CCSprite:createWithSpriteFrameName("acXpzp_light.png")
        lightSp:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(lightSp)
        lightSp:setPosition(ccp(pos[posIdx][1], pos[posIdx][2]))
        lightSp:setOpacity(0)
        lightSp:setTag(20000 + posIdx)

        local function lightCallback()
            lightSp:removeFromParentAndCleanup(true)
        end

        local fade1 = CCFadeIn:create(0.5)
        local fade2 = CCFadeOut:create(0.5)
        local callFunc2 = CCCallFuncN:create(lightCallback)
        local acArr = CCArray:create()
        acArr:addObject(fade1)
        acArr:addObject(fade2)
        acArr:addObject(callFunc2)
        local seq = CCSequence:create(acArr)
        lightSp:runAction(seq)
    end

    local i = 1
    for posIdx = startIdx, endIdx do
        -- 添加物品图标
        local itemData = chips[i]
        local chipSp = G_getItemIcon(itemData, 60, true, self.layerNum + 1, _, _, _, _, _, _, _, _, _, _, 1)
        chipSp:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(chipSp)
        chipSp:setPosition(ccp(pos[posIdx][1], pos[posIdx][2]))
        chipSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        chipSp:setTag(10000 + posIdx)
        chipSp:setVisible(false)

        local function itemCallback(...)
            local sp = tolua.cast(self.bgLayer:getChildByTag(10000 + posIdx), "CCSprite")
            if(sp)then
                sp:removeFromParentAndCleanup(true)
            end

            chipSp:setVisible(true)
            
            if(callback and posIdx == endIdx)then
                callback()
            end
        end
        local delay = CCDelayTime:create(0.5)
        local callFunc2 = CCCallFuncN:create(itemCallback)
        local acArr = CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(callFunc2)
        local seq = CCSequence:create(acArr)
        chipSp:runAction(seq)

        if(posIdx == endIdx and #chips > 1)then --中心大奖
            local itemData = chips[i + 1]
            local chipBigSp = G_getItemIcon(itemData, 60, true, self.layerNum + 1, _, _, _, _, _, _, _, _, _, _, 1)
            chipBigSp:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(chipBigSp)
            chipBigSp:setPosition(ccp(G_VisibleSizeWidth / 2, (pos[2][2] + pos[5][2]) / 2))
            chipBigSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            chipBigSp:setTag(10000 + 7)
            chipBigSp:setVisible(false)
            chipBigSp:setScale(0.7)

            local function itemCallback(...)
                chipBigSp:setVisible(true)
            end
            local delay = CCDelayTime:create(0.5)
            local callFunc2 = CCCallFuncN:create(itemCallback)
            local scale = CCScaleTo:create(0.5, 0.6)
            local acArr = CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(callFunc2)
            acArr:addObject(scale)
            local seq = CCSequence:create(acArr)
            chipBigSp:runAction(seq)
        end

        i = i + 1
    end
end

function acXpzpTab1:initChips()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local acVo = acXpzpVoApi:getAcVo()
    local pos = {
        {191, G_VisibleSizeHeight - 443 - yPosOffset / 2},
        {322, G_VisibleSizeHeight - 378 - yPosOffset / 2},
        {450, G_VisibleSizeHeight - 442 - yPosOffset / 2},
        {191, G_VisibleSizeHeight - 643 - yPosOffset / 2},
        {322, G_VisibleSizeHeight - 714 - yPosOffset / 2},
        {450, G_VisibleSizeHeight - 643 - yPosOffset / 2},
    }

    for i = 1, #pos do
        local sp = tolua.cast(self.bgLayer:getChildByTag(10000 + i), "CCSprite")
        if(sp)then
            sp:removeFromParentAndCleanup(true)
        end

        if(next(acVo.rlog) ~= nil and acVo.rlog[i])then
            local itemData = FormatItem(acVo.rlog[i])[1]
            local chipSp = G_getItemIcon(itemData, 60, true, self.layerNum + 1, _, _, _, _, _, _, _, _, _, _, 1)
            chipSp:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(chipSp)
            chipSp:setPosition(ccp(pos[i][1], pos[i][2]))
            chipSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            chipSp:setTag(10000 + i)
        else
            local chipSp = CCSprite:createWithSpriteFrameName("acXpzp_chip.png")
            chipSp:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(chipSp)
            chipSp:setPosition(ccp(pos[i][1], pos[i][2]))
            chipSp:setTag(10000 + i)
        end
    end

    local sp = tolua.cast(self.bgLayer:getChildByTag(10000 + 7), "CCSprite")
    if(sp)then
        sp:removeFromParentAndCleanup(true)
    end
end

function acXpzpTab1:updateUI()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local acVo = acXpzpVoApi:getAcVo()

    if(acXpzpVoApi:isFree() == true)then
        self.oneCostLb:setString(getlocal("daily_lotto_tip_2"))
    else
        self.oneCostLb:setString(tostring(acVo.cost1))
    end
    self.tenCostLb:setString(tostring(acVo.cost2[acVo.l + 1]))

    local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9), "CCLabelTTF")
    if base.harmonyversion == 1 then
        btnLbMulti:setString(getlocal("sh_activity_xpzp_multi", {acVo.poolNum - acVo.l}))
    else
        btnLbMulti:setString(getlocal("activity_xpzp_multi", {acVo.poolNum - acVo.l}))
    end
end

function acXpzpTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
