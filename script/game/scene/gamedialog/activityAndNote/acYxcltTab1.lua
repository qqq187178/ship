acYxcltTab1 = commonDialog:new()

function acYxcltTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.award = {}
    
    return nc
end

function acYxcltTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    local acVo = acYxcltVoApi:getAcVo()
    self:initView()
    self:initTableView()
    return self.bgLayer
end

function acYxcltTab1:initView()
    local acVo = acYxcltVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local function touchDialog()
        if(next(self.award) ~= nil)then
            PlayEffect(audioCfg.mouseClick)
            print("跳过动画")
            self.bgLayer:stopAllActions()
            
            for i = 1, 5 do
                local sp = tolua.cast(self.bgLayer:getChildByTag(20000 + i), "CCSprite")
                if(sp)then
                    sp:removeFromParentAndCleanup(true)
                end
            end
            
            local sp = tolua.cast(self.bgLayer:getChildByTag(30000), "CCSprite")
            if(sp)then
                sp:removeFromParentAndCleanup(true)
            end
            
            G_showRewardTip(self.award, true)
            self.multiCostBtn:setEnabled(true)
            self.oneCostBtn:setEnabled(true)
            self:updateUI()
            self.award = {}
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
    local xxBkg = CCSprite:create("public/acYxclt_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    xxBkg:setAnchorPoint(ccp(0.5, 1))
    -- xxBkg:setScaleY((G_VisibleSizeHeight - 82) / xxBkg:getContentSize().height)
    xxBkg:setPosition(ccp(G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight - 160 - 40 - yPosOffset / 2))
    self.bgLayer:addChild(xxBkg, -1)
    
    local function bgClick(...)
    end
    -- local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 100))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    backSprite:setScaleX(640 / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    backSprite:setColor(ccc3(0, 0, 0))
    backSprite:setOpacity(120)
    
    local acVo = acYxcltVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t23)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_yxclt_tab1_desc"), G_t5, kCCTextAlignmentLeft)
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
            local rewardData = G_getShenHeAward(acYxcltVoApi.name)
            local reward = FormatItem(rewardData)[1]
            tabStr = {" ", getlocal("sh_activity_yxclt_notice5"), " ", getlocal("sh_activity_yxclt_notice4"), " ", getlocal("sh_activity_yxclt_notice3"), " ", getlocal("sh_activity_yxclt_notice2", {reward.name}), " ", getlocal("sh_activity_yxclt_notice1", {reward.name}), " "}
        else
            tabStr = {" ", getlocal("activity_yxclt_notice4"), " ", getlocal("activity_yxclt_notice3"), " ", getlocal("activity_yxclt_notice2"), " ", getlocal("activity_yxclt_notice1"), " "}
        end
        local tabColor = {nil, nil, nil, nil, nil, nil, nil, nil, nil}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    -- menuItemDesc:setScale(0.8)
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 200 + 10))
    self.bgLayer:addChild(menuDesc)
    --------------------------------------------------------------------------------
    local function clickBoxHandler()
        G_showReward2(acVo.pool2, self.layerNum + 1, CCSizeMake(600, 650), true, getlocal("activity_yxclt_award_title2"), "", nil, nil, getlocal("activity_yxclt_award_title1"), acVo.pool1)
    end
    local boxSp = LuaCCSprite:createWithSpriteFrameName("acXpzp_reward_box.png", clickBoxHandler)
    boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    boxSp:setAnchorPoint(ccp(0.5, 0))
    boxSp:setPosition(77, G_VisibleSizeHeight - 380)
    self.bgLayer:addChild(boxSp, 1)
    boxSp:setScale(0.8)
    local awardLb = GetTTFLabelWrap(getlocal("activity_bzdh_award"), 20, CCSizeMake(100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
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
                                desc = getlocal("sh_activity_yxclt_one")-- .. "("..getlocal("activity_yxclt_log", {v[4]}) .. ")"
                            else
                                desc = getlocal("activity_yxclt_one")-- .. "("..getlocal("activity_yxclt_log", {v[4]}) .. ")"
                            end
                        else
                            if(base.harmonyversion == 1)then
                                desc = getlocal("sh_activity_yxclt_multi", {v[3]})-- .. "("..getlocal("activity_yxclt_log", {v[4]}) .. ")"
                            else
                                desc = getlocal("activity_yxclt_multi", {v[3]})-- .. "("..getlocal("activity_yxclt_log", {v[4]}) .. ")"
                            end
                        end
                        reward = {}
                        if v[5] then
                            table.insert(reward, FormatItem(v[5][1])[1])
                        end
                        -- for m, n in pairs(v[2]) do
                        --     if n.se then
                        --         n.se2 = n.se
                        --         n.se = nil
                        --     end
                        --     table.insert(reward, FormatItem(n)[1])
                        -- end
                        for m, n in pairs(FormatItem(v[2])) do
                            table.insert(reward, n)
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
        socketHelper:yxclt_getReportLog(getReportLogCallback)
    end
    local logSp = LuaCCSprite:createWithSpriteFrameName("acCollect_history.png", clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    logSp:setScale(0.8)
    logSp:setAnchorPoint(ccp(0.5, 0))
    logSp:setPosition(G_VisibleSizeWidth - 77, G_VisibleSizeHeight - 380)
    self.bgLayer:addChild(logSp, 1)
    
    local logLb = GetTTFLabel(getlocal("activity_bzdh_log"), 20)
    logLb:setAnchorPoint(ccp(0.5, 1))
    -- logLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(logLb, 1)
    logLb:setPosition(ccp(G_VisibleSizeWidth - 77, G_VisibleSizeHeight - 380))
    ------------------------------------------------------------------------------------------
    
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
        
        local function yxcltLottery()
            local free = 0
            if(acYxcltVoApi:isFree() == true)then
                free = 1
            end
            local function yxcltLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "yxcltLotteryCallback")
                if ret == true then
                    local oldNum = acVo.times
                    local oldData = acVo.rd
                    acVo:updateSpecialData(sData.data.yxclt)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.yxclt.hReward then
                        local rd = FormatItem(sData.data.yxclt.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    for k, v in pairs(FormatItem(sData.data.yxclt.reward)) do
                        local obj = v--FormatItem(v)[1]
                        table.insert(self.award, obj)
                        if obj.type == "h" then
                            heroVoApi:addSoul(obj.key, tonumber(obj.num))
                        else
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                    end
                    
                    if(free == 0)then
                        playerVoApi:setGems(playerVoApi:getGems() - acVo.cost1)
                        acYxcltVoApi:daDian(1)
                    end
                    
                    local function callback(...)
                        G_showRewardTip(self.award, true)
                        self.multiCostBtn:setEnabled(true)
                        self.oneCostBtn:setEnabled(true)
                        self:updateUI()
                        self.award = {}
                    end
                    
                    self:play(1, oldNum, oldData, callback)
                end
            end
            socketHelper:yxclt_lottery(free, acVo.times + 1, 1, yxcltLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end
        
        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function touchBuy()
            yxcltLottery()
        end
        
        if playerVo.gems < tonumber(acVo.cost1) and acYxcltVoApi:isFree() == false then
            local num = tonumber(acVo.cost1) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost1), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end
    local oneCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", oneCost, 6, getlocal("activity_yxclt_one"), 22, 7)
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
    
    local tenCostLb = GetTTFLabel(tostring(acVo.cost2[acVo.times + 1]), 22)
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
        
        local function yxcltLottery()
            local function yxcltLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "yxcltLotteryCallback")
                if ret == true then
                    local oldNum = acVo.times
                    local cost2Idx = acVo.times + 1
                    local oldData = acVo.rd
                    acVo:updateSpecialData(sData.data.yxclt)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.yxclt.hReward then
                        local rd = FormatItem(sData.data.yxclt.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    for k, v in pairs(FormatItem(sData.data.yxclt.reward)) do
                        local obj = v--FormatItem(v)[1]
                        table.insert(self.award, obj)
                        if obj.type == "h" then
                            heroVoApi:addSoul(obj.key, tonumber(obj.num))
                        else
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                    end
                    
                    playerVoApi:setGems(playerVoApi:getGems() - acVo.cost2[cost2Idx])
                    acYxcltVoApi:daDian(2)
                    
                    local function callback(...)
                        G_showRewardTip(self.award, true)
                        self.multiCostBtn:setEnabled(true)
                        self.oneCostBtn:setEnabled(true)
                        self:updateUI()
                        self.award = {}
                    end
                    
                    self:play(2, oldNum, oldData, callback)
                end
            end
            local free = 0
            if(acYxcltVoApi:isFree() == true)then
                free = 1
            end
            socketHelper:yxclt_lottery(free, acVo.times + 1, 2, yxcltLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end
        
        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function touchBuy()
            yxcltLottery()
        end
        
        local acVo = acYxcltVoApi:getAcVo()
        if acYxcltVoApi:isFree() == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_Gqlh_has_free"), 30)
            do return end
        end
        
        if playerVo.gems < tonumber(acVo.cost2[acVo.times + 1]) then
            local num = tonumber(acVo.cost2[acVo.times + 1]) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost2[acVo.times + 1]), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end
    local multiCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", multiCost, 8, getlocal("activity_yxclt_multi", {acVo.costMul - acVo.times}), 22, 9)
    multiCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    multiCostBtn:setScale(0.9)
    self.multiCostBtn = multiCostBtn
    local multiCostMenu = CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    multiCostMenu:setPosition(ccp(480, 75))
    self.bgLayer:addChild(multiCostMenu)
    
    self:updateUI()
    
    --------------------------------------------------------------
    if base.harmonyversion == 1 then
        local rewardData = G_getShenHeAward(acYxcltVoApi.name)
        local reward = FormatItem(rewardData)[1]
        
        -- local shenHeBg=CCSprite:createWithSpriteFrameName("acGqlh_descBg.png")
        -- shenHeBg:setAnchorPoint(ccp(0.5,0.5))
        -- self.bgLayer:addChild(shenHeBg)
        -- shenHeBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-930-yPosOffset))
        -- shenHeBg:setScaleX(300/shenHeBg:getContentSize().width)
        -- shenHeBg:setScaleY(30/shenHeBg:getContentSize().height)
        
        local shenHeLb = GetTTFLabel(getlocal("sh_activity_yxclt_shenHeDesc", {reward.name}), 18)
        shenHeLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(G_VisibleSizeWidth / 2, 20))
        -- shenHeLb:setColor(ccc3(112,148,163))
        
        -- local btnOne = tolua.cast(self.bgLayer:getChildByTag(6),"CCMenuItemSprite")
        local btnLbOne = tolua.cast(self.oneCostBtn:getChildByTag(7), "CCLabelTTF")
        btnLbOne:setString(getlocal("sh_activity_yxclt_one"))
        
        -- local btnMulti = tolua.cast(self.bgLayer:getChildByTag(8),"CCMenuItemSprite")
        local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9), "CCLabelTTF")
        btnLbMulti:setString(getlocal("sh_activity_yxclt_multi", {acVo.costMul - acVo.times}))
        
        oneGemsSp:setPositionY(oneGemsSp:getPositionY() + 8)
        oneCostLb:setPositionY(oneCostLb:getPositionY() + 8)
        tenGemsSp:setPositionY(tenGemsSp:getPositionY() + 8)
        tenCostLb:setPositionY(tenCostLb:getPositionY() + 8)
        oneCostMenu:setPositionY(oneCostMenu:getPositionY() + 13)
        multiCostBtn:setPositionY(multiCostBtn:getPositionY() + 13)
    end
end

function acYxcltTab1:getPos()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    return {{320, G_VisibleSizeHeight - 314 - 40 - yPosOffset / 2},
        {515, G_VisibleSizeHeight - 460 - 40 - yPosOffset / 2},
        {440, G_VisibleSizeHeight - 700 - 40 - yPosOffset / 2},
        {187, G_VisibleSizeHeight - 700 - 40 - yPosOffset / 2},
    {115, G_VisibleSizeHeight - 460 - 40 - yPosOffset / 2}},
    {G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 530 - 40 - yPosOffset / 2}
end

function acYxcltTab1:play(playType, oldNum, oldData, callback)
    local pos, midPos = self:getPos()
    local acVo = acYxcltVoApi:getAcVo()
    local show = {0, 0, 0, 0, 0, 0}
    local curIdx = acVo.times
    if(acVo.times == 0)then
        curIdx = 6
    end
    
    if(playType == 1)then
        show[curIdx] = 1
    else
        for k, v in pairs(oldData) do
            if(v == 0)then
                show[k] = 1
            end
        end
        if(oldNum == 0)then --从头激活
            show = {1, 1, 1, 1, 1, 1}
        end
    end
    
    -- print_r(show)
    for k, v in pairs(show) do
        if(show[k] == 1)then
            local markSp = tolua.cast(self.bgLayer:getChildByTag(40000 + k * 10 + 7), "CCSprite")
            local acArr = CCArray:create()
            if(k ~= #show)then
                local scale = CCScaleTo:create(0.25, 0, 1)
                acArr:addObject(scale)
                local scale = CCScaleTo:create(0.15, 1, 1)
                acArr:addObject(scale)
                local scale = CCScaleTo:create(0.1, 0, 1)
                acArr:addObject(scale)
            else
                local scale = CCScaleTo:create(0.5, 0, 0)
                acArr:addObject(scale)
            end
            local seq = CCSequence:create(acArr)
            markSp:runAction(seq)
            
            local smallSandSp = tolua.cast(self.bgLayer:getChildByTag(40000 + k * 10 + 5), "CCSprite")
            if(smallSandSp)then
                smallSandSp:setScale(0)
                smallSandSp:setVisible(true)
                local acArr = CCArray:create()
                local scale = CCScaleTo:create(1, 1, 1)
                acArr:addObject(scale)
                local seq = CCSequence:create(acArr)
                smallSandSp:runAction(seq)
            end
            
            local icon, iconScale, iconBg = G_getItemIcon(FormatItem(acVo.rd[k])[1], 80, true, self.layerNum)
            -- local fragmentSp = tolua.cast(icon:getChildByTag(53765), "CCSprite")
            -- if(fragmentSp)then
            --     fragmentSp:setVisible(false)
            -- end
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0.5, 0.5))
            if(pos[k])then
                icon:setPosition(pos[k][1], pos[k][2])
            else
                icon:setPosition(midPos[1], midPos[2])
            end
            self.bgLayer:addChild(icon, 1)
            icon:setTag(40000 + k * 10 + 8)
            local numLb = GetTTFLabel("x"..FormatNumber(FormatItem(acVo.rd[k])[1].num), 20)
            numLb:setAnchorPoint(ccp(1, 0))
            numLb:setScale(1 / iconScale)
            numLb:setPosition(icon:getContentSize().width - 5, 0)
            icon:addChild(numLb)
            icon:setScale(0)
            
            if(k ~= #show)then
                icon:setScaleX(0)
                -- iconBg:setScaleX(0)
                -- iconBg:setVisible(false)
                
                local acArr = CCArray:create()
                local delay = CCDelayTime:create(0.5)
                acArr:addObject(delay)
                local scale = CCScaleTo:create(0.5, iconScale, iconScale)
                acArr:addObject(scale)
                local seq = CCSequence:create(acArr)
                icon:runAction(seq)
                
                -- 光效
                local lightSp = CCSprite:createWithSpriteFrameName("acYxclt_earth_light.png")
                lightSp:setAnchorPoint(ccp(0.5, 0.5))
                self.bgLayer:addChild(lightSp, 10)
                if(pos[k])then
                    lightSp:setPosition(pos[k][1], pos[k][2])
                else
                    lightSp:setPosition(midPos[1], midPos[2])
                end
                lightSp:setOpacity(0)
                lightSp:setTag(20000 + k)
                
                local function lightCallback()
                    lightSp:removeFromParentAndCleanup(true)
                end
                
                local callFunc2 = CCCallFuncN:create(lightCallback)
                local acArr = CCArray:create()
                -- local delay = CCDelayTime:create(0.3)
                -- acArr:addObject(delay)
                local fade1 = CCFadeIn:create(0.5)
                acArr:addObject(fade1)
                local fade2 = CCFadeOut:create(0.5)
                acArr:addObject(fade2)
                acArr:addObject(callFunc2)
                local seq = CCSequence:create(acArr)
                lightSp:runAction(seq)
            else
                -- icon:setOpacity(0)
                -- iconBg:setOpacity(0)
                
                local function playCallback()
                    local bombParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryBombParticle.plist")
                    bombParticleS.positionType = kCCPositionTypeFree
                    bombParticleS:setPosition(ccp(midPos[1], midPos[2]))
                    bombParticleS:setAutoRemoveOnFinish(true) -- 自动移除
                    self.bgLayer:addChild(bombParticleS)
                    bombParticleS:setTag(30000)
                end
                
                local acArr = CCArray:create()
                local delay = CCDelayTime:create(0.5)
                acArr:addObject(delay)
                local callFunc1 = CCCallFuncN:create(playCallback)
                acArr:addObject(callFunc1)
                local scale = CCScaleTo:create(0.5, iconScale * 1.3, iconScale * 1.3)
                acArr:addObject(scale)
                local seq = CCSequence:create(acArr)
                icon:runAction(seq)
                
                -- local acArr = CCArray:create()
                -- local delay = CCDelayTime:create(0.5)
                -- acArr:addObject(delay)
                -- local fade = CCFadeIn:create(0.5)
                -- acArr:addObject(fade)
                -- local seq = CCSequence:create(acArr)
                -- iconBg:runAction(seq)
            end
            
            local circleLight = tolua.cast(self.bgLayer:getChildByTag(40000 + k * 10 + 4), "CCSprite")
            if(circleLight)then
                circleLight:setVisible(true)
                circleLight:setOpacity(0)
                
                local acArr = CCArray:create()
                local delay = CCDelayTime:create(0.5)
                acArr:addObject(delay)
                local fade1 = CCFadeIn:create(0.5)
                acArr:addObject(fade1)
                local seq = CCSequence:create(acArr)
                circleLight:runAction(seq)
            end
        end
    end
    
    local function playCallback()
        callback()
    end
    local acArr = CCArray:create()
    local delay = CCDelayTime:create(1.5)
    acArr:addObject(delay)
    local callFunc1 = CCCallFuncN:create(playCallback)
    acArr:addObject(callFunc1)
    local seq = CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function acYxcltTab1:refreshEarth()
    local pos, midPos = self:getPos()
    local acVo = acYxcltVoApi:getAcVo()
    if(acVo.times == 0)then
        acVo.rd = {}
    end
    
    for k, v in pairs(pos) do
        for i = 1, 8 do
            local sp = tolua.cast(self.bgLayer:getChildByTag(40000 + k * 10 + i), "CCSprite")
            if(sp)then
                sp:removeFromParentAndCleanup(true)
            end
        end
    end
    
    for k, v in pairs(pos) do
        local light2Sp = CCSprite:createWithSpriteFrameName("acYxclt_light2.png")
        light2Sp:setAnchorPoint(ccp(0.5, 0))
        self.bgLayer:addChild(light2Sp)
        light2Sp:setPosition(ccp(midPos[1], midPos[2]))
        light2Sp:setRotation(360 / 5 * (k - 1))
        light2Sp:setTag(40000 + k * 10 + 1)
        
        local light1Sp = CCSprite:createWithSpriteFrameName("acYxclt_light1.png")
        light1Sp:setAnchorPoint(ccp(0.5, 0))
        self.bgLayer:addChild(light1Sp)
        light1Sp:setPosition(ccp(midPos[1], midPos[2]))
        light1Sp:setRotation(360 / 5 * (k - 1))
        light1Sp:setTag(40000 + k * 10 + 2)
        light1Sp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(2, 55), CCFadeTo:create(2, 255))))
        
        local circle2Sp = CCSprite:createWithSpriteFrameName("acYxclt_circle2.png")
        circle2Sp:setAnchorPoint(ccp(0, 0))
        self.bgLayer:addChild(circle2Sp)
        circle2Sp:setPosition(ccp(midPos[1] - 5, midPos[2] - 5))
        circle2Sp:setRotation(360 / 5 * (k - 1))
        circle2Sp:setTag(40000 + k * 10 + 3)
        
        local circle1Sp = CCSprite:createWithSpriteFrameName("acYxclt_circle1.png")
        circle1Sp:setAnchorPoint(ccp(0, 0))
        self.bgLayer:addChild(circle1Sp)
        circle1Sp:setPosition(ccp(midPos[1] - 5, midPos[2] - 5))
        circle1Sp:setRotation(360 / 5 * (k - 1))
        circle1Sp:setTag(40000 + k * 10 + 4)
        ---------------------------------------------------------------------------------
        
        local smallSandSp = CCSprite:createWithSpriteFrameName("acYxclt_small_sand.png")
        smallSandSp:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(smallSandSp)
        smallSandSp:setPosition(ccp(v[1], v[2]))
        smallSandSp:setTag(40000 + k * 10 + 5)
        smallSandSp:runAction(CCRepeatForever:create(CCRotateBy:create(6, 90)))
        
        local earthSp = CCSprite:createWithSpriteFrameName("acYxclt_earth.png")
        earthSp:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(earthSp, 1)
        earthSp:setPosition(ccp(v[1], v[2]))
        earthSp:setTag(40000 + k * 10 + 6)
        
        local markSp = CCSprite:createWithSpriteFrameName("acYxclt_question.png")
        markSp:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(markSp, 1)
        markSp:setPosition(ccp(v[1], v[2]))
        markSp:setTag(40000 + k * 10 + 7)
        ---------------------------------------------------------------------------------
        
        if(acVo.rd[k] and type(acVo.rd[k]) == "table")then
            -- print_r(FormatItem(acVo.rd[k]))
            local icon, iconScale = G_getItemIcon(FormatItem(acVo.rd[k])[1], 80, true, self.layerNum)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0.5, 0.5))
            icon:setPosition(v[1], v[2])
            self.bgLayer:addChild(icon, 1)
            icon:setTag(40000 + k * 10 + 8)
            local numLb = GetTTFLabel("x"..FormatNumber(FormatItem(acVo.rd[k])[1].num), 20)
            numLb:setAnchorPoint(ccp(1, 0))
            numLb:setScale(1 / iconScale)
            numLb:setPosition(icon:getContentSize().width - 5, 0)
            icon:addChild(numLb)
            
            light1Sp:setVisible(true)
            circle1Sp:setVisible(true)
            smallSandSp:setVisible(true)
        else
            light1Sp:setVisible(false)
            circle1Sp:setVisible(false)
            smallSandSp:setVisible(false)
        end
    end
    
    local sp = tolua.cast(self.bgLayer:getChildByTag(50000), "CCSprite")
    if(sp)then
        sp:removeFromParentAndCleanup(true)
    end
    local midSp = CCSprite:createWithSpriteFrameName("acYxclt_small_circle.png")
    midSp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(midSp)
    midSp:setPosition(ccp(midPos[1], midPos[2]))
    midSp:setTag(50000)
    midSp:runAction(CCRepeatForever:create(CCRotateBy:create(6, 90)))
    midSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(2, 55), CCFadeTo:create(2, 255))))
    
    local sp = tolua.cast(self.bgLayer:getChildByTag(40000 + 6 * 10 + 7), "CCSprite")
    if(sp)then
        sp:removeFromParentAndCleanup(true)
    end
    local sp = tolua.cast(self.bgLayer:getChildByTag(40000 + 6 * 10 + 8), "CCSprite")
    if(sp)then
        sp:removeFromParentAndCleanup(true)
    end
    local midBoxSp = GraySprite:createWithSpriteFrameName("acYxclt_mid_icon.png")
    if(acVo.times == 5)then
        midBoxSp = CCSprite:createWithSpriteFrameName("acYxclt_mid_icon.png")
    end
    midBoxSp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(midBoxSp)
    midBoxSp:setPosition(ccp(midPos[1], midPos[2]))
    midBoxSp:setTag(40000 + 6 * 10 + 7)
    
    local sp = tolua.cast(self.bgLayer:getChildByTag(50001), "CCSprite")
    if(sp)then
        sp:removeFromParentAndCleanup(true)
    end
    local bigSandSp = CCSprite:createWithSpriteFrameName("acYxclt_big_sand.png")
    bigSandSp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(bigSandSp)
    bigSandSp:setPosition(ccp(midPos[1], midPos[2]))
    bigSandSp:setTag(50001)
    bigSandSp:runAction(CCRepeatForever:create(CCRotateBy:create(8, 90)))
    bigSandSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(2, 55), CCFadeTo:create(2, 255))))
end

function acYxcltTab1:updateUI()
    local acVo = acYxcltVoApi:getAcVo()
    
    if(acYxcltVoApi:isFree() == true)then
        self.oneCostLb:setString(getlocal("daily_lotto_tip_2"))
    else
        self.oneCostLb:setString(tostring(acVo.cost1))
    end
    self.tenCostLb:setString(tostring(acVo.cost2[acVo.times + 1]))
    
    local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9), "CCLabelTTF")
    if base.harmonyversion == 1 then
        btnLbMulti:setString(getlocal("sh_activity_yxclt_multi", {acVo.costMul - acVo.times}))
    else
        btnLbMulti:setString(getlocal("activity_yxclt_multi", {acVo.costMul - acVo.times}))
    end
    
    self:refreshEarth()
end

function acYxcltTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
