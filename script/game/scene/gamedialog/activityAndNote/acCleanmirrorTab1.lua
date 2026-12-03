acCleanmirrorTab1 = commonDialog:new()

function acCleanmirrorTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.award = {}
    self.lightSps = {}
    self.garbageSps = {}
    
    return nc
end

function acCleanmirrorTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initView()
    return self.bgLayer
end

function acCleanmirrorTab1:initView()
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
                
                local sp = tolua.cast(self.bgLayer:getChildByTag(30000 + i), "CCSprite")
                if(sp)then
                    sp:removeFromParentAndCleanup(true)
                end
            end
            local sp = tolua.cast(self.bgLayer:getChildByTag(40000), "CCSprite")
            if(sp)then
                sp:removeFromParentAndCleanup(true)
            end
            local sp = tolua.cast(self.bgLayer:getChildByTag(50000), "CCSprite")
            if(sp)then
                sp:removeFromParentAndCleanup(true)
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
    
    local acVo = acCleanmirrorVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_cleanmirror_desc"), G_t5, kCCTextAlignmentLeft)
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
            local rewardData = G_getShenHeAward(acCleanmirrorVoApi.name)
            local reward = FormatItem(rewardData)[1]
            tabStr = {" ", getlocal("sh_activity_cleanmirror_notice4"), " ", getlocal("sh_activity_cleanmirror_notice3"), " ", getlocal("sh_activity_cleanmirror_notice2", {reward.name}), " ", getlocal("sh_activity_cleanmirror_notice1", {reward.name}), " "}
        else
            tabStr = {" ", getlocal("activity_cleanmirror_notice3"), " ", getlocal("activity_cleanmirror_notice2"), " ", getlocal("activity_cleanmirror_notice1"), " "}
        end
        local tabColor = {nil, nil, nil, nil, nil, nil, nil, nil, nil}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("acCleanmirror_info.png", "acCleanmirror_info_down.png", "acCleanmirror_info.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    -- menuItemDesc:setScale(0.8)
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 200 + 10))
    self.bgLayer:addChild(menuDesc)
    -------------------------------------------------------------------
    -- local s1Sp = CCSprite:createWithSpriteFrameName("acFlyskill_money.png")
    -- s1Sp:setAnchorPoint(ccp(1, 0.5))
    -- self.bgLayer:addChild(s1Sp)
    -- s1Sp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 308))
    -- s1Sp:setScale(0.5)
    
    -- local scoreLb = GetTTFLabel("acVo.cleanmirror_a1", 22)
    -- scoreLb:setAnchorPoint(ccp(0, 0.5))
    -- self.bgLayer:addChild(scoreLb)
    -- scoreLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 308))
    -- self.scoreLb = scoreLb
    -------------------------------------------------------------------
    local function clickBoxHandler()
        G_showReward2(acVo.pool2, self.layerNum + 1, CCSizeMake(600, 650), true, getlocal("activity_cleanmirror_award_title2"), "", nil, nil, getlocal("activity_cleanmirror_award_title1"), acVo.pool1)
    end
    local boxSp = LuaCCSprite:createWithSpriteFrameName("acXpzp_reward_box.png", clickBoxHandler)
    boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    boxSp:setAnchorPoint(ccp(0.5, 0))
    boxSp:setPosition(60, G_VisibleSizeHeight - 350)
    self.bgLayer:addChild(boxSp, 1)
    boxSp:setScale(0.6)
    
    local awardLb = GetTTFLabelWrap(getlocal("activity_bzdh_award"), 20, CCSizeMake(100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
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
                                desc = getlocal("sh_activity_cleanmirror_one")
                            else
                                desc = getlocal("activity_cleanmirror_one")
                            end
                        elseif(v[3] and v[3] == 0)then
                            desc = getlocal("activity_cleanmirror_big")
                        else
                            if(base.harmonyversion == 1)then
                                desc = getlocal("sh_activity_cleanmirror_multi", {v[3]})
                            else
                                desc = getlocal("activity_cleanmirror_multi", {v[3]})
                            end
                        end
                        -- desc = desc.. "("..getlocal("activity_cleanmirror_log", {v[5]}) .. ")"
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
        socketHelper:cleanmirror_getReportLog(getReportLogCallback)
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
        
        -- if self:isCanGetBig() == true then
        --     smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_cleanmirror_big_notice"), 30)
        --     do return end
        -- end
        
        local function cleanmirrorLottery()
            local free = 0
            if(acCleanmirrorVoApi:isFree() == true)then
                free = 1
            end
            local function cleanmirrorLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "cleanmirrorLotteryCallback")
                if ret == true then
                    local oldData = acVo.l1
                    acVo:updateSpecialData(sData.data.cleanmirror)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.cleanmirror.hReward then
                        local rd = FormatItem(sData.data.cleanmirror.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    for k, v in pairs(sData.data.cleanmirror.reward) do
                        local obj = FormatItem(v)[1]
                        table.insert(self.award, obj)
                        if obj.type == "h" then
                            heroVoApi:addSoul(obj.key, tonumber(obj.num))
                        else
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                    end
                    
                    if(free == 0)then
                        acCleanmirrorVoApi:daDian(4)
                        playerVoApi:setGems(playerVoApi:getGems() - acVo.cost1)
                    end
                    acCleanmirrorVoApi:daDian(1)
                    
                    local oldLightNum, newLightNum = 0, 0
                    for i = 1, 8 do
                        if(oldData[i] == 1)then
                            oldLightNum = oldLightNum + 1
                        end
                        if(acVo.l1[i] == 1)then
                            newLightNum = newLightNum + 1
                        end
                    end
                    if(oldLightNum > newLightNum)then --擦除成功且全部擦除
                        acCleanmirrorVoApi:daDian(3)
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
            socketHelper:cleanmirror_lottery(free, 1, cleanmirrorLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end
        
        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function touchBuy()
            cleanmirrorLottery()
        end
        
        if playerVo.gems < tonumber(acVo.cost1) and acCleanmirrorVoApi:isFree() == false then
            local num = tonumber(acVo.cost1) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost1), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end
    local oneCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", oneCost, 6, getlocal("activity_cleanmirror_one"), 22, 7)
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
        
        -- if self:isCanGetBig() == true then
        --     smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_cleanmirror_big_notice"), 30)
        --     do return end
        -- end
        
        local function cleanmirrorLottery()
            local function cleanmirrorLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "cleanmirrorLotteryCallback")
                if ret == true then
                    local oldData = acVo.l1
                    acVo:updateSpecialData(sData.data.cleanmirror)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.cleanmirror.hReward then
                        local rd = FormatItem(sData.data.cleanmirror.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    for k, v in pairs(sData.data.cleanmirror.reward) do
                        local obj = FormatItem(v)[1]
                        table.insert(self.award, obj)
                        if obj.type == "h" then
                            heroVoApi:addSoul(obj.key, tonumber(obj.num))
                        else
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                    end
                    
                    playerVoApi:setGems(playerVoApi:getGems() - acVo.cost2)
                    acCleanmirrorVoApi:daDian(2)
                    
                    local oldLightNum, newLightNum = 0, 0
                    for i = 1, 8 do
                        if(oldData[i] == 1)then
                            oldLightNum = oldLightNum + 1
                        end
                        if(acVo.l1[i] == 1)then
                            newLightNum = newLightNum + 1
                        end
                    end
                    if(oldLightNum > newLightNum)then --擦除成功且全部擦除
                        acCleanmirrorVoApi:daDian(3)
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
            local free = 0
            if(acCleanmirrorVoApi:isFree() == true)then
                free = 1
            end
            socketHelper:cleanmirror_lottery(free, 5, cleanmirrorLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end
        
        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function touchBuy()
            cleanmirrorLottery()
        end
        
        local acVo = acCleanmirrorVoApi:getAcVo()
        if acCleanmirrorVoApi:isFree() == true then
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
    local multiCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", multiCost, 8, getlocal("activity_cleanmirror_multi"), 22, 9)
    multiCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    multiCostBtn:setScale(0.9)
    self.multiCostBtn = multiCostBtn
    local multiCostMenu = CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    multiCostMenu:setPosition(ccp(480, 75))
    self.bgLayer:addChild(multiCostMenu)
    -------------------------------------------------------------------
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- local bg = CCSprite:create("public/acCleanmirror_bg.jpg")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- bg:setAnchorPoint(ccp(0.5, 1))
    -- bg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 170)--- yPosOffset / 2)-- - yPosOffset / 2)
    -- bg:setScaleY((G_VisibleSizeHeight - 190) / bg:getContentSize().height)
    -- self.bgLayer:addChild(bg, -1)
    
    local midDescLb = GetTTFLabelWrap(getlocal("activity_cleanmirror_mid_desc"), G_t23, CCSizeMake(500, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
    midDescLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(midDescLb, 1)
    midDescLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 310))
    -------------------------------------------------------------------
    if base.harmonyversion == 1 then
        local rewardData = G_getShenHeAward(acCleanmirrorVoApi.name)
        local reward = FormatItem(rewardData)[1]
        
        -- local shenHeBg=CCSprite:createWithSpriteFrameName("acGqlh_descBg.png")
        -- shenHeBg:setAnchorPoint(ccp(0.5,0.5))
        -- self.bgLayer:addChild(shenHeBg)
        -- shenHeBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-930-yPosOffset))
        -- shenHeBg:setScaleX(300/shenHeBg:getContentSize().width)
        -- shenHeBg:setScaleY(30/shenHeBg:getContentSize().height)
        
        local shenHeLb = GetTTFLabel(getlocal("sh_activity_cleanmirror_shenHeDesc", {reward.name}), 18)
        shenHeLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(G_VisibleSizeWidth / 2, 20))
        -- shenHeLb:setColor(ccc3(112,148,163))
        
        -- local btnOne = tolua.cast(self.bgLayer:getChildByTag(6),"CCMenuItemSprite")
        local btnLbOne = tolua.cast(self.oneCostBtn:getChildByTag(7), "CCLabelTTF")
        btnLbOne:setString(getlocal("sh_activity_cleanmirror_one"))
        
        -- local btnMulti = tolua.cast(self.bgLayer:getChildByTag(8),"CCMenuItemSprite")
        local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9), "CCLabelTTF")
        btnLbMulti:setString(getlocal("sh_activity_cleanmirror_multi"))
        
        -- oneGemsSp:setPositionY(oneGemsSp:getPositionY() + 8)
        -- oneCostLb:setPositionY(oneCostLb:getPositionY() + 8)
        -- tenGemsSp:setPositionY(tenGemsSp:getPositionY() + 8)
        -- tenCostLb:setPositionY(tenCostLb:getPositionY() + 8)
        -- oneCostMenu:setPositionY(oneCostMenu:getPositionY() + 13)
        -- multiCostBtn:setPositionY(multiCostBtn:getPositionY() + 13)
    end
    
    local pos, garbagePos = self:getPos()
    for i = 1, #pos do
        local lightBgSp = CCSprite:createWithSpriteFrameName("acCleanmirror_icon_bg.png")
        lightBgSp:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(lightBgSp, 2)
        lightBgSp:setPosition(ccp(pos[i][1], pos[i][2]))
        
        local lightSp = CCSprite:createWithSpriteFrameName("acCleanmirror_icon" .. i .. ".png")
        lightSp:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(lightSp, 3)
        lightSp:setPosition(ccp(pos[i][1], pos[i][2]))
        self.lightSps[i] = lightSp
        
        local garbageSp = CCSprite:createWithSpriteFrameName("acCleanmirror_garbage" .. i .. ".png")
        garbageSp:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(garbageSp, 1)
        garbageSp:setPosition(ccp(garbagePos[i][1], garbagePos[i][2]))
        self.garbageSps[i] = garbageSp
    end
    
    local statueSp = CCSprite:createWithSpriteFrameName("acCleanmirror_statue.png")
    statueSp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(statueSp)
    statueSp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 600 - yPosOffset / 2))
    -- statueSp:setVisible(false)
    
    self:updateUI()
end

function acCleanmirrorTab1:getPos()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local iconPos = {
        {185, G_VisibleSizeHeight - 372 - yPosOffset / 2}, --1
        {140, G_VisibleSizeHeight - 468 - yPosOffset / 2}, --2
        {140, G_VisibleSizeHeight - 564 - yPosOffset / 2}, --3
        {185, G_VisibleSizeHeight - 663 - yPosOffset / 2}, --4
        {G_VisibleSizeWidth - 185, G_VisibleSizeHeight - 663 - yPosOffset / 2}, --5
        {G_VisibleSizeWidth - 140, G_VisibleSizeHeight - 564 - yPosOffset / 2}, --6
        {G_VisibleSizeWidth - 140, G_VisibleSizeHeight - 468 - yPosOffset / 2}, --7
        {G_VisibleSizeWidth - 185, G_VisibleSizeHeight - 372 - yPosOffset / 2}, --8
    }
    local garbageOriginPosX, garbageOriginPosY = G_VisibleSizeWidth / 2 - 363 / 2, G_VisibleSizeHeight - 600 - 452 / 2 - yPosOffset / 2
    local garbagePos = {
        {garbageOriginPosX + 177, garbageOriginPosY + 414},
        {garbageOriginPosX + 160.5, garbageOriginPosY + 349.5},
        {garbageOriginPosX + 159.5, garbageOriginPosY + 240},
        {garbageOriginPosX + 239, garbageOriginPosY + 184},
        {garbageOriginPosX + 116.5, garbageOriginPosY + 116.5},
        {garbageOriginPosX + 129, garbageOriginPosY + 85.5},
        {garbageOriginPosX + 191, garbageOriginPosY + 84.5},
        {garbageOriginPosX + 252, garbageOriginPosY + 86},
    }
    return iconPos, garbagePos
end

function acCleanmirrorTab1:play(oldData, callback)
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local acVo = acCleanmirrorVoApi:getAcVo()
    
    -- 擦拭动画
    local handSp = CCSprite:createWithSpriteFrameName("acCleanmirror_garbage_hand.png")
    handSp:setAnchorPoint(ccp(0.5, 0.5))
    handSp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 600 + 100 - yPosOffset / 2))
    self.bgLayer:addChild(handSp, 10)
    handSp:setTag(50000)
    handSp:setOpacity(0)
    
    local function handCallback()
        handSp:removeFromParentAndCleanup(true)
    end
    
    local acArr = CCArray:create()
    local fade1 = CCFadeIn:create(0.4)
    acArr:addObject(fade1)
    local move = CCMoveBy:create(0.3, ccp(20, 0))
    acArr:addObject(move)
    local move = CCMoveBy:create(0.3, ccp(-20, 0))
    acArr:addObject(move)
    local move = CCMoveBy:create(0.3, ccp(20, 0))
    acArr:addObject(move)
    local move = CCMoveBy:create(0.3, ccp(-20, 0))
    acArr:addObject(move)
    local fade2 = CCFadeOut:create(0.4)
    acArr:addObject(fade2)
    local callFunc2 = CCCallFuncN:create(handCallback)
    acArr:addObject(callFunc2)
    local seq = CCSequence:create(acArr)
    handSp:runAction(seq)
    
    local oldLightNum, newLightNum = 0, 0
    for i = 1, 8 do
        if(oldData[i] == 1)then
            oldLightNum = oldLightNum + 1
        end
        if(acVo.l1[i] == 1)then
            newLightNum = newLightNum + 1
        end
    end
    print("oldLightNum,newLightNum", oldLightNum, newLightNum)
    local isPlayStatueLight = false
    local data = {0, 0, 0, 0, 0, 0, 0, 0}
    if(oldLightNum == newLightNum)then --擦除失败
    elseif(oldLightNum < newLightNum)then --擦除成功
        for k, v in pairs(oldData) do
            if(v ~= acVo.l1[k])then
                data[k] = 1
            end
        end
        isPlayStatueLight = true
    elseif(oldLightNum > newLightNum)then --擦除成功且全部擦除
        for k, v in pairs(oldData) do
            if(v == 0)then
                data[k] = 1
            else
                data[k] = 0
            end
        end
        isPlayStatueLight = true
    end
    print_r(data)
    
    local pos, garbagePos = self:getPos()
    local playTime = 0
    for k, v in pairs(data) do
        if(v == 1)then
            playTime = 2
            
            -- 光效
            local lightSp = CCSprite:createWithSpriteFrameName("acCleanmirror_icon_light.png")
            lightSp:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(lightSp, 4)
            lightSp:setPosition(ccp(pos[k][1], pos[k][2]))
            lightSp:setOpacity(0)
            lightSp:setTag(20000 + k)
            
            local function showLightCallback()
                self.lightSps[k]:setVisible(false)
                self.garbageSps[k]:setVisible(false)
            end
            
            local function lightCallback()
                lightSp:removeFromParentAndCleanup(true)
            end
            
            local acArr = CCArray:create()
            local delay = CCDelayTime:create(2)
            acArr:addObject(delay)
            local fade1 = CCFadeIn:create(1)
            acArr:addObject(fade1)
            local callFunc1 = CCCallFuncN:create(showLightCallback)
            acArr:addObject(callFunc1)
            local fade2 = CCFadeOut:create(1)
            acArr:addObject(fade2)
            local callFunc2 = CCCallFuncN:create(lightCallback)
            acArr:addObject(callFunc2)
            local seq = CCSequence:create(acArr)
            lightSp:runAction(seq)
            
            -- 光效
            local garbageLightSp = CCSprite:createWithSpriteFrameName("acCleanmirror_garbage_light" .. k .. ".png")
            garbageLightSp:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(garbageLightSp, 4)
            garbageLightSp:setPosition(ccp(garbagePos[k][1], garbagePos[k][2]))
            garbageLightSp:setOpacity(0)
            garbageLightSp:setTag(30000 + k)
            
            local function lightCallback()
                garbageLightSp:removeFromParentAndCleanup(true)
            end
            
            local acArr = CCArray:create()
            local delay = CCDelayTime:create(2)
            acArr:addObject(delay)
            local fade1 = CCFadeIn:create(1)
            acArr:addObject(fade1)
            local fade2 = CCFadeOut:create(1)
            acArr:addObject(fade2)
            local callFunc2 = CCCallFuncN:create(lightCallback)
            acArr:addObject(callFunc2)
            local seq = CCSequence:create(acArr)
            garbageLightSp:runAction(seq)
        end
    end
    
    local function playStatueLight(time)
        if(isPlayStatueLight)then
        else
            return 0
        end
        
        local sp = CCSprite:createWithSpriteFrameName("acCleanmirror_statue_light1.png")
        sp:setAnchorPoint(ccp(0.5, 0.5))
        sp:setPosition(ccp(G_VisibleSizeWidth / 2 - 5, G_VisibleSizeHeight - 600 + 50 - yPosOffset / 2))
        self.bgLayer:addChild(sp, 10)
        sp:setTag(40000)
        
        local rewardArr = CCArray:create()
        for kk = 1, 19 do
            local nameStr = "acCleanmirror_statue_light"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            rewardArr:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(rewardArr)
        animation:setDelayPerUnit(0.1)
        local animate = CCAnimate:create(animation)
        
        local function statueLightCallback(...)
            sp:removeFromParentAndCleanup(true)
        end
        
        local acArr = CCArray:create()
        local delay = CCDelayTime:create(time)
        acArr:addObject(delay)
        acArr:addObject(animate)
        local callFunc2 = CCCallFuncN:create(statueLightCallback)
        acArr:addObject(callFunc2)
        local seq = CCSequence:create(acArr)
        sp:runAction(seq)
        
        return 19 * 0.1
    end
    
    if(callback --[[and isPlay]])then
        local function playCallback(...)
            callback()
        end
        local acArr = CCArray:create()
        local delay = CCDelayTime:create(2)
        acArr:addObject(delay)
        local delay = CCDelayTime:create(playStatueLight(2 + playTime))
        acArr:addObject(delay)
        local delay = CCDelayTime:create(playTime)
        acArr:addObject(delay)
        local callFunc2 = CCCallFuncN:create(playCallback)
        acArr:addObject(callFunc2)
        local seq = CCSequence:create(acArr)
        self.bgLayer:runAction(seq)
        -- elseif(callback)then
        --     callback()
    end
end

function acCleanmirrorTab1:updateUI()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local acVo = acCleanmirrorVoApi:getAcVo()
    
    if(acCleanmirrorVoApi:isFree() == true)then
        self.oneCostLb:setString(getlocal("daily_lotto_tip_2"))
    else
        self.oneCostLb:setString(tostring(acVo.cost1))
    end
    
    for k, v in pairs(self.lightSps) do
        if(acVo.l1[k] == 0)then
            v:setVisible(true)
            self.garbageSps[k]:setVisible(true)
        else
            v:setVisible(false)
            self.garbageSps[k]:setVisible(false)
        end
    end
end

function acCleanmirrorTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
