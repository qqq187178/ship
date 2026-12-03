acFlyskillTab1 = commonDialog:new()

function acFlyskillTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.award = {}
    self.lightSps = {}
    
    return nc
end

function acFlyskillTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initView()
    return self.bgLayer
end

function acFlyskillTab1:initView()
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
            
            for i = 1, 8 do
                local sp = tolua.cast(self.bgLayer:getChildByTag(20000 + i), "CCSprite")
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
    self.bgLayer:addChild(touchDialogBg, 10)
    
    local function bgClick(...)
    end
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acFlyskillVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_flyskill_desc"), G_t5, kCCTextAlignmentLeft)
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
            local rewardData = G_getShenHeAward(acFlyskillVoApi.name)
            local reward = FormatItem(rewardData)[1]
            tabStr = {" ", getlocal("sh_activity_flyskill_notice4"), " ", getlocal("sh_activity_flyskill_notice3"), " ", getlocal("sh_activity_flyskill_notice2", {reward.name}), " ", getlocal("sh_activity_flyskill_notice1", {reward.name}), " "}
        else
            tabStr = {" ", getlocal("activity_flyskill_notice3"), " ", getlocal("activity_flyskill_notice2"), " ", getlocal("activity_flyskill_notice1"), " "}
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
    local s1Sp = CCSprite:createWithSpriteFrameName("acFlyskill_money.png")
    s1Sp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(s1Sp)
    s1Sp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 308))
    s1Sp:setScale(0.5)
    
    local scoreLb = GetTTFLabel(acVo.flyskill_a1, 22)
    scoreLb:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(scoreLb)
    scoreLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 308))
    self.scoreLb = scoreLb
    -------------------------------------------------------------------
    local function clickBoxHandler()
        G_showReward2(acVo.pool2, self.layerNum + 1, CCSizeMake(600, 650), true, getlocal("activity_flyskill_award_title2"), "", nil, nil, getlocal("activity_flyskill_award_title1"), acVo.pool1)
    end
    local boxSp = LuaCCSprite:createWithSpriteFrameName("acXpzp_reward_box.png", clickBoxHandler)
    boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    boxSp:setAnchorPoint(ccp(0.5, 0))
    boxSp:setPosition(60, G_VisibleSizeHeight - 350)
    self.bgLayer:addChild(boxSp, 1)
    boxSp:setScale(0.6)
    
    local awardLb = GetTTFLabelWrap(getlocal("activity_bzdh_award"), 20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    awardLb:setAnchorPoint(ccp(0.5, 1))
    -- awardLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(awardLb, 1)
    awardLb:setPosition(ccp(60, G_VisibleSizeHeight - 350))
    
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
                                desc = getlocal("sh_activity_flyskill_one")
                            else
                                desc = getlocal("activity_flyskill_one")
                            end
                        elseif(v[3] and v[3] == 0)then
                            desc = getlocal("activity_flyskill_big")
                        else
                            if(base.harmonyversion == 1)then
                                desc = getlocal("sh_activity_flyskill_multi", {v[3]})
                            else
                                desc = getlocal("activity_flyskill_multi", {v[3]})
                            end
                        end
                        -- desc = desc.. "("..getlocal("activity_flyskill_log", {v[5]}) .. ")"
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
        socketHelper:flyskill_getReportLog(getReportLogCallback)
    end
    local logSp = LuaCCSprite:createWithSpriteFrameName("acCollect_history.png", clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    logSp:setScale(0.6)
    logSp:setAnchorPoint(ccp(0.5, 0))
    logSp:setPosition(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 350)
    self.bgLayer:addChild(logSp, 1)
    
    local logLb = GetTTFLabel(getlocal("activity_bzdh_log"), 20)
    logLb:setAnchorPoint(ccp(0.5, 1))
    -- logLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(logLb, 1)
    logLb:setPosition(ccp(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 350))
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
        
        if self:isCanGetBig() == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_flyskill_big_notice"), 30)
            do return end
        end
        
        local function flyskillLottery()
            local free = 0
            if(acFlyskillVoApi:isFree() == true)then
                free = 1
            end
            local function flyskillLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "flyskillLotteryCallback")
                if ret == true then
                    local oldData = acVo.l1
                    acVo:updateSpecialData(sData.data.flyskill)
                    acFlyskillVoApi:daDian(1)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.flyskill.hReward then
                        local rd = FormatItem(sData.data.flyskill.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    for k, v in pairs(sData.data.flyskill.reward) do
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
                    
                    self:play(oldData, callback)
                end
            end
            socketHelper:flyskill_lottery(free, 1, flyskillLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end
        
        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function touchBuy()
            flyskillLottery()
        end
        
        if playerVo.gems < tonumber(acVo.cost1) and acFlyskillVoApi:isFree() == false then
            local num = tonumber(acVo.cost1) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost1), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end
    local oneCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", oneCost, 6, getlocal("activity_flyskill_one"), 22, 7)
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
    
    local tenCostLb = GetTTFLabel(tostring(acVo.cost2), 22)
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
        
        if self:isCanGetBig() == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_flyskill_big_notice"), 30)
            do return end
        end
        
        local function flyskillLottery()
            local function flyskillLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "flyskillLotteryCallback")
                if ret == true then
                    local oldData = acVo.l1
                    acVo:updateSpecialData(sData.data.flyskill)
                    acFlyskillVoApi:daDian(2)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.flyskill.hReward then
                        local rd = FormatItem(sData.data.flyskill.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    for k, v in pairs(sData.data.flyskill.reward) do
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
                    
                    self:play(oldData, callback)
                end
            end
            local free = 0
            if(acFlyskillVoApi:isFree() == true)then
                free = 1
            end
            socketHelper:flyskill_lottery(free, 10, flyskillLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end
        
        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function touchBuy()
            flyskillLottery()
        end
        
        local acVo = acFlyskillVoApi:getAcVo()
        if acFlyskillVoApi:isFree() == true then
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
    local multiCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", multiCost, 8, getlocal("activity_flyskill_multi"), 22, 9)
    multiCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    multiCostBtn:setScale(0.9)
    self.multiCostBtn = multiCostBtn
    local multiCostMenu = CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    multiCostMenu:setPosition(ccp(480, 75))
    self.bgLayer:addChild(multiCostMenu)
    -------------------------------------------------------------------
    -- local blackBg = CCSprite:createWithSpriteFrameName("acXpzp_black.jpg")
    -- blackBg:setAnchorPoint(ccp(0.5, 1))
    -- self.bgLayer:addChild(blackBg, -1)
    -- blackBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    -- blackBg:setScaleX(640 / blackBg:getContentSize().width)
    -- blackBg:setScaleY((G_VisibleSizeHeight) / blackBg:getContentSize().height)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bg = CCSprite:create("public/acFlyskill_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5, 1))
    bg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 170)--- yPosOffset / 2)-- - yPosOffset / 2)
    bg:setScaleY((G_VisibleSizeHeight - 170) / bg:getContentSize().height)
    self.bgLayer:addChild(bg, -1)
    
    local midDescBg = CCSprite:createWithSpriteFrameName("acXpzp_midBg.png")
    midDescBg:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(midDescBg)
    midDescBg:setPosition(ccp(G_VisibleSizeWidth / 2, 180))
    
    local midDescLb = GetTTFLabelWrap(getlocal("activity_flyskill_mid_desc"), 20,CCSizeMake(600,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    midDescLb:setAnchorPoint(ccp(0.5, 0.5))
    midDescLb:setColor(G_subTitleColor)
    self.bgLayer:addChild(midDescLb, 1)
    midDescLb:setPosition(ccp(G_VisibleSizeWidth / 2, 180))
    -------------------------------------------------------------------
    -- local midIconBg = CCSprite:createWithSpriteFrameName("acXpzp_mid_icon_bg.png")
    -- midIconBg:setAnchorPoint(ccp(0.5, 0.5))
    -- self.bgLayer:addChild(midIconBg)
    -- midIconBg:setPosition(ccp(G_VisibleSizeWidth / 2, (G_VisibleSizeHeight - 378 - yPosOffset / 2 + G_VisibleSizeHeight - 714 - yPosOffset / 2) / 2))
    
    if base.harmonyversion == 1 then
        local rewardData = G_getShenHeAward(acFlyskillVoApi.name)
        local reward = FormatItem(rewardData)[1]
        
        -- local shenHeBg=CCSprite:createWithSpriteFrameName("acGqlh_descBg.png")
        -- shenHeBg:setAnchorPoint(ccp(0.5,0.5))
        -- self.bgLayer:addChild(shenHeBg)
        -- shenHeBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-930-yPosOffset))
        -- shenHeBg:setScaleX(300/shenHeBg:getContentSize().width)
        -- shenHeBg:setScaleY(30/shenHeBg:getContentSize().height)
        
        local shenHeLb = GetTTFLabel(getlocal("sh_activity_flyskill_shenHeDesc", {reward.name}), 18)
        shenHeLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(G_VisibleSizeWidth / 2, 20))
        -- shenHeLb:setColor(ccc3(112,148,163))
        
        -- local btnOne = tolua.cast(self.bgLayer:getChildByTag(6),"CCMenuItemSprite")
        local btnLbOne = tolua.cast(self.oneCostBtn:getChildByTag(7), "CCLabelTTF")
        btnLbOne:setString(getlocal("sh_activity_flyskill_one"))
        
        -- local btnMulti = tolua.cast(self.bgLayer:getChildByTag(8),"CCMenuItemSprite")
        local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9), "CCLabelTTF")
        btnLbMulti:setString(getlocal("sh_activity_flyskill_multi"))
        
        oneGemsSp:setPositionY(oneGemsSp:getPositionY() + 8)
        oneCostLb:setPositionY(oneCostLb:getPositionY() + 8)
        tenGemsSp:setPositionY(tenGemsSp:getPositionY() + 8)
        tenCostLb:setPositionY(tenCostLb:getPositionY() + 8)
        oneCostMenu:setPositionY(oneCostMenu:getPositionY() + 13)
        multiCostBtn:setPositionY(multiCostBtn:getPositionY() + 13)
    end
    
    local pos = self:getPos()
    for i = 1, #pos do
        -- local lightBgSp = CCSprite:createWithSpriteFrameName("acXpzp_mid_icon_bg.png")
        -- lightBgSp:setAnchorPoint(ccp(0.5, 0.5))
        -- self.bgLayer:addChild(lightBgSp)
        -- lightBgSp:setPosition(ccp(pos[i][1], pos[i][2]))
        -- lightBgSp:setScale(0.5)
        
        local lightSp = CCSprite:createWithSpriteFrameName("acFlyskill_light.png")
        lightSp:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(lightSp, 2)
        lightSp:setPosition(ccp(pos[i][1], pos[i][2]))
        self.lightSps[i] = lightSp
    end
    
    local bigIconBg = CCSprite:createWithSpriteFrameName("acFlyskill_mid_bg.png")
    bigIconBg:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(bigIconBg)
    bigIconBg:setPosition(ccp(322, G_VisibleSizeHeight - 543 - yPosOffset / 2))
    
    local bigIconLight = CCSprite:createWithSpriteFrameName("acFlyskill_mid_bg_light.png")
    bigIconLight:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(bigIconLight)
    bigIconLight:setPosition(ccp(322, G_VisibleSizeHeight - 543 - yPosOffset / 2))
    self.bigIconLight = bigIconLight
    
    local bigIconMidBg = CCSprite:createWithSpriteFrameName("acFlyskill_big_bg.png")
    bigIconMidBg:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(bigIconMidBg)
    bigIconMidBg:setPosition(ccp(322, G_VisibleSizeHeight - 543 - yPosOffset / 2))
    self.bigIconMidBg = bigIconMidBg
    
    local bigIconMidCircle = CCSprite:createWithSpriteFrameName("acFlyskill_big_circle.png")
    bigIconMidCircle:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(bigIconMidCircle)
    bigIconMidCircle:setPosition(ccp(322, G_VisibleSizeHeight - 543 - yPosOffset / 2))
    self.bigIconMidCircle = bigIconMidCircle
    
    -- local pool2={p={{p4925=1,index=1}}}
    local bigData = FormatItem(acVo.pool2)[1]
    local function bigCallback()
        if(self:isCanGetBig())then
            local function flyskillRewardCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "flyskillRewardCallback")
                if ret == true then
                    acVo:updateSpecialData(sData.data.flyskill)
                    acFlyskillVoApi:daDian(3)
                    
                    local award = {}
                    for k, v in pairs(sData.data.flyskill.reward) do
                        local obj = FormatItem(v)[1]
                        table.insert(award, obj)
                        G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                    end
                    G_showRewardTip(award, true)
                    self:updateUI()
                end
            end
            socketHelper:flyskill_reward(flyskillRewardCallback)
            
            return false
        else
            print_r(bigData)
            if(propCfg[bigData.key] ~= nil and propCfg[bigData.key].isShow == 1)then
                local sbReward = G_rewardFromPropCfg(bigData.key)
                local btnTb = {{name = getlocal("confirm"), tag = nil, callback = nil}}
                local titleStr = bigData.name
                local desStr
                local random = bigData.isRandom
                if random and random == 1 then
                    desStr = getlocal("database_des1")
                elseif random and random == 0 then
                    desStr = getlocal("database_des2")
                else
                    desStr = getlocal("database_des3")
                end
                bagVoApi:showPropDisplaySmallDialog(self.layerNum + 1, sbReward, titleStr, desStr, btnTb)
                return false
            else
                return true
            end
        end
    end
    local bigIconSp = G_getItemIcon(bigData, 100, true, self.layerNum + 1, bigCallback, _, _, _, _, _, _, _, _, _, 1)
    bigIconSp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(bigIconSp)
    bigIconSp:setPosition(ccp(322, G_VisibleSizeHeight - 543 - yPosOffset / 2))
    bigIconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bigIconSp = bigIconSp
    
    self:updateUI()
end

function acFlyskillTab1:getPos()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local pos = {
        {146, G_VisibleSizeHeight - 365 - yPosOffset / 2}, --1
        {322, G_VisibleSizeHeight - 365 - yPosOffset / 2}, --2
        {497, G_VisibleSizeHeight - 365 - yPosOffset / 2}, --3
        {497, G_VisibleSizeHeight - 542 - yPosOffset / 2}, --4
        {497, G_VisibleSizeHeight - 717 - yPosOffset / 2}, --5
        {322, G_VisibleSizeHeight - 717 - yPosOffset / 2}, --6
        {146, G_VisibleSizeHeight - 717 - yPosOffset / 2}, --7
        {146, G_VisibleSizeHeight - 542 - yPosOffset / 2}, --8
    }
    return pos
end

function acFlyskillTab1:play(oldData, callback)
    local acVo = acFlyskillVoApi:getAcVo()
    local data = {0, 0, 0, 0, 0, 0, 0, 0}
    for k, v in pairs(oldData) do
        if(v ~= acVo.l1[k])then
            data[k] = 1
        end
    end
    print_r(data)
    
    local pos = self:getPos()
    local isPlay = false
    for k, v in pairs(data) do
        if(v == 1)then
            isPlay = true
            
            -- 光效
            local lightSp = CCSprite:createWithSpriteFrameName("acFlyskill_light_flash.png")
            lightSp:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(lightSp, 3)
            lightSp:setPosition(ccp(pos[k][1], pos[k][2]))
            lightSp:setOpacity(0)
            lightSp:setTag(20000 + k)
            
            local function showLightCallback()
                self.lightSps[k]:setVisible(true)
            end
            
            local function lightCallback()
                lightSp:removeFromParentAndCleanup(true)
            end
            
            local acArr = CCArray:create()
            local fade1 = CCFadeIn:create(0.5)
            acArr:addObject(fade1)
            local callFunc1 = CCCallFuncN:create(showLightCallback)
            acArr:addObject(callFunc1)
            local fade2 = CCFadeOut:create(0.5)
            acArr:addObject(fade2)
            local callFunc2 = CCCallFuncN:create(lightCallback)
            acArr:addObject(callFunc2)
            local seq = CCSequence:create(acArr)
            lightSp:runAction(seq)
        end
    end
    
    if(callback and isPlay)then
        local function playCallback(...)
            callback()
        end
        local delay = CCDelayTime:create(1)
        local callFunc2 = CCCallFuncN:create(playCallback)
        local acArr = CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(callFunc2)
        local seq = CCSequence:create(acArr)
        self.bgLayer:runAction(seq)
    elseif(callback)then
        callback()
    end
    
    if(self:isCanGetBig())then
        self.bigIconLight:setVisible(true)
        self.bigIconLight:setOpacity(0)
        self.bigIconLight:runAction(CCFadeIn:create(1))
    end
end

function acFlyskillTab1:updateUI()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local acVo = acFlyskillVoApi:getAcVo()
    
    if(acFlyskillVoApi:isFree() == true)then
        self.oneCostLb:setString(getlocal("daily_lotto_tip_2"))
    else
        self.oneCostLb:setString(tostring(acVo.cost1))
    end
    
    for k, v in pairs(self.lightSps) do
        if(acVo.l1[k] == 0)then
            v:setVisible(false)
        else
            v:setVisible(true)
        end
    end
    
    if(self:isCanGetBig())then
        self.bigIconLight:setVisible(true)
        
        local fade1 = CCFadeTo:create(1, 55)
        local fade2 = CCFadeTo:create(1, 255)
        local seq = CCSequence:createWithTwoActions(fade1, fade2)
        local repeatAction = CCRepeatForever:create(seq)
        self.bigIconLight:runAction(repeatAction)
        
        local acRotate = CCRotateBy:create(5, 360)
        local repeatForever = CCRepeatForever:create(acRotate)
        self.bigIconMidBg:runAction(repeatForever)
        
        local fade1 = CCFadeTo:create(1, 55)
        local fade2 = CCFadeTo:create(1, 255)
        local seq = CCSequence:createWithTwoActions(fade1, fade2)
        local repeatAction = CCRepeatForever:create(seq)
        self.bigIconMidBg:runAction(repeatAction)
        
        local acRotate = CCRotateBy:create(5, -360)
        local repeatForever = CCRepeatForever:create(acRotate)
        self.bigIconMidCircle:runAction(repeatForever)
        
        local fade1 = CCFadeTo:create(1, 55)
        local fade2 = CCFadeTo:create(1, 255)
        local seq = CCSequence:createWithTwoActions(fade1, fade2)
        local repeatAction = CCRepeatForever:create(seq)
        self.bigIconMidCircle:runAction(repeatAction)
    else
        self.bigIconLight:setVisible(false)
        self.bigIconLight:setOpacity(255)
        
        self.bigIconMidBg:stopAllActions()
        self.bigIconMidBg:setOpacity(255)
        
        self.bigIconMidCircle:stopAllActions()
        self.bigIconMidCircle:setOpacity(255)
    end
    
    self.scoreLb:setString(acVo.flyskill_a1)
end

function acFlyskillTab1:isCanGetBig()
    local acVo = acFlyskillVoApi:getAcVo()
    for k, v in pairs(acVo.l1) do
        if(v == 0)then
            return false
        end
    end
    return true
end

function acFlyskillTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
