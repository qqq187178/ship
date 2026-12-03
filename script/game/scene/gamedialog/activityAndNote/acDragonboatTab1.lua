acDragonboatTab1 = commonDialog:new()

function acDragonboatTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.award = {}
    self.isMulti = false
    self.oneCostBtns = {}
    self.ships = {}
    
    return nc
end

function acDragonboatTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initView()
    return self.bgLayer
end

function acDragonboatTab1:setBtnEnabled(bool)
    self.multiCostBtn:setEnabled(bool)
    for i = 1, 4 do
        self.oneCostBtns[i]:setEnabled(bool)
    end
end

function acDragonboatTab1:initView()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local function touchDialog()
        if(next(self.award) ~= nil)then
            PlayEffect(audioCfg.mouseClick)
            print("跳过动画")
            
            self.bg:stopAllActions()
            self.bgLayer:stopAllActions()
            
            G_showRewardTip(self.award, true, _, _, _, self.bgLayer)
            self:setBtnEnabled(true)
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
    
    local function bgClick(...)
    end
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    backSprite:setScaleY((110 + yPosOffset / 4) / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acDragonboatVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 185))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 55 + yPosOffset / 4), getlocal("activity_dragonboat_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 255 - yPosOffset / 4))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local tabStr = {}
        if base.harmonyversion == 1 then
            local rewardData = G_getShenHeAward(acDragonboatVoApi.name)
            local reward = FormatItem(rewardData)[1]
            local specialReward = G_getShenHeAward_special(acDragonboatVoApi.name)
            tabStr = {" ", getlocal("sh_activity_dragonboat_notice6"), " ", getlocal("sh_activity_dragonboat_notice5", {specialReward.name}), " ", getlocal("sh_activity_dragonboat_notice4"), " ", getlocal("sh_activity_dragonboat_notice3", {reward.name, specialReward.name}), " ", getlocal("sh_activity_dragonboat_notice2", {reward.name}), " ", getlocal("sh_activity_dragonboat_notice1", {reward.name}), " "}
        else
            tabStr = {" ", getlocal("activity_dragonboat_notice3"), " ", getlocal("activity_dragonboat_notice2"), " ", getlocal("activity_dragonboat_notice1"), " "}
        end
        local tabColor = {nil, nil, nil, nil, nil, nil, nil, nil, nil}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("acDragonboat_info.png", "acDragonboat_info_down.png", "acDragonboat_info.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    -- menuItemDesc:setScale(0.8)
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 200 + 10))
    self.bgLayer:addChild(menuDesc)
    -------------------------------------------------------------------
    local s1Sp = CCSprite:createWithSpriteFrameName("acDragonboat_money.png")
    s1Sp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(s1Sp)
    s1Sp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 308 + 10 - yPosOffset / 2))
    s1Sp:setScale(0.5)
    
    local scoreLb = GetTTFLabel(acVo.dragonboat_a1, 22)
    scoreLb:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(scoreLb)
    scoreLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 308 + 10 - yPosOffset / 2))
    self.scoreLb = scoreLb
    -------------------------------------------------------------------
    local function clickBoxHandler()
        G_showReward2(acVo.pool2, self.layerNum + 1, CCSizeMake(600, 650), true, getlocal("activity_dragonboat_award_title2"), "", nil, nil, getlocal("activity_dragonboat_award_title1"), acVo.pool1)
    end
    local boxSp = LuaCCSprite:createWithSpriteFrameName("acXpzp_reward_box.png", clickBoxHandler)
    boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    boxSp:setAnchorPoint(ccp(0.5, 0))
    boxSp:setPosition(60, G_VisibleSizeHeight - 350 + 10 - yPosOffset / 2)
    self.bgLayer:addChild(boxSp, 1)
    boxSp:setScale(0.6)
    
    local awardLb = GetTTFLabel(getlocal("activity_bzdh_award"), 18)
    awardLb:setAnchorPoint(ccp(0.5, 1))
    -- awardLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(awardLb, 1)
    awardLb:setPosition(ccp(60, G_VisibleSizeHeight - 350 + 10 - yPosOffset / 2))
    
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
                        if v[5] and v[5] == 0 then
                            if(base.harmonyversion == 1)then
                                desc = getlocal("sh_activity_dragonboat_one", {FormatItem(G_getShenHeAward(acDragonboatVoApi.name))[1].name})
                            else
                                desc = getlocal("activity_dragonboat_one")
                            end
                        else
                            if(base.harmonyversion == 1)then
                                desc = getlocal("sh_activity_dragonboat_multi", {G_getShenHeAward_special(acDragonboatVoApi.name).name})
                            else
                                desc = getlocal("activity_dragonboat_multi")
                            end
                        end
                        -- desc = desc.. "("..getlocal("activity_dragonboat_log", {v[5]}) .. ")"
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
        socketHelper:dragonboat_getReportLog(getReportLogCallback)
    end
    local logSp = LuaCCSprite:createWithSpriteFrameName("acCollect_history.png", clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    logSp:setScale(0.6)
    logSp:setAnchorPoint(ccp(0.5, 0))
    logSp:setPosition(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 350 + 10 - yPosOffset / 2)
    self.bgLayer:addChild(logSp, 1)
    
    local logLb = GetTTFLabel(getlocal("activity_bzdh_log"), 18)
    logLb:setAnchorPoint(ccp(0.5, 1))
    -- logLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(logLb, 1)
    logLb:setPosition(ccp(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 350 + 10 - yPosOffset / 2))
    -------------------------------------------------------------------
    local oneGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(334, 53 + yPosOffset / 4))
    
    local oneCostLb = GetTTFLabel(tostring(acVo.cost1[1]), 22)
    oneCostLb:setAnchorPoint(ccp(0, 0.5))
    oneCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(oneCostLb)
    oneCostLb:setPosition(ccp(334, 53 + yPosOffset / 4))
    self.oneCostLb = oneCostLb
    
    local btnPos = {{95, 120 + yPosOffset / 4}, {232, 120 + yPosOffset / 4}, {95, 53 + yPosOffset / 4}, {232, 53 + yPosOffset / 4}}
    for i = 1, 4 do
        local function oneCost()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            
            local function dragonboatLottery()
                local free = 0
                if(acDragonboatVoApi:isFree() == true)then
                    free = 1
                end
                local function dragonboatLotteryCallback(fn, data)
                    local ret, sData = base:checkServerData(data)
                    print_r(sData, "dragonboatLotteryCallback")
                    if ret == true then
                        acVo:updateSpecialData(sData.data.dragonboat)
                        self.award = {}
                        if base.harmonyversion == 1 and sData.data.dragonboat.hReward then
                            local rd = FormatItem(sData.data.dragonboat.hReward[1])[1]
                            table.insert(self.award, rd)
                            G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                        end
                        for k, v in pairs(sData.data.dragonboat.reward) do
                            local obj = FormatItem(v)[1]
                            table.insert(self.award, obj)
                            if obj.type == "h" then
                                heroVoApi:addSoul(obj.key, tonumber(obj.num))
                            else
                                G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                            end
                        end
                        
                        if(free == 0 and self.isMulti == false)then
                            playerVoApi:setGems(playerVoApi:getGems() - acVo.cost1[1])
                            acDragonboatVoApi:daDian(1, 1)
                        elseif(free == 0 and self.isMulti == true)then
                            playerVoApi:setGems(playerVoApi:getGems() - acVo.cost1[2])
                            acDragonboatVoApi:daDian(3, 1)
                        end
                        
                        local function callback(...)
                            G_showRewardTip(self.award, true, _, _, _, self.bgLayer)
                            self:setBtnEnabled(true)
                            self:updateUI()
                            self.award = {}
                        end
                        
                        self:play(sData.data.dragonboat.num, i, callback)
                    end
                end
                socketHelper:dragonboat_lottery(free, self:getLotteryNum(), 0, dragonboatLotteryCallback)
                self:setBtnEnabled(false)
            end
            
            local function buyGems()
                G_closeAllCommonDialog()
                vipVoApi:showRechargeDialog(self.layerNum + 1)
            end
            
            local function touchBuy()
                dragonboatLottery()
            end
            
            if acDragonboatVoApi:isFree() == true and self.isMulti == true then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_Gqlh_has_free"), 30)
                do return end
            end
            
            if self.isMulti == false and playerVo.gems < tonumber(acVo.cost1[1]) and acDragonboatVoApi:isFree() == false then
                local num = tonumber(acVo.cost1[1]) - playerVo.gems
                local smallD = smallDialog:new()
                smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost1[1]), playerVo.gems, num}), nil, self.layerNum + 1)
            elseif self.isMulti == true and playerVo.gems < tonumber(acVo.cost1[2]) then
                local num = tonumber(acVo.cost1[2]) - playerVo.gems
                local smallD = smallDialog:new()
                smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost1[2]), playerVo.gems, num}), nil, self.layerNum + 1)
            else
                touchBuy()
            end
        end
        local oneCostBtn = GetButtonItem("acDragonboat_btn"..i..".png", "acDragonboat_btn"..i.."_down.png", "acDragonboat_btn"..i..".png", oneCost, 6, getlocal("activity_dragonboat_btn_text"..i), 18, 7)
        oneCostBtn:setAnchorPoint(ccp(0.5, 0.5))
        oneCostBtn:setScaleX(120 / oneCostBtn:getContentSize().width)
        oneCostBtn:setScaleY(48 / oneCostBtn:getContentSize().height)
        self.oneCostBtns[i] = oneCostBtn
        local oneCostMenu = CCMenu:createWithItem(oneCostBtn)
        oneCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        oneCostMenu:setPosition(ccp(btnPos[i][1], btnPos[i][2]))
        self.bgLayer:addChild(oneCostMenu)
    end
    
    local tenGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(tenGemsSp)
    tenGemsSp:setPosition(ccp(520, 105 + yPosOffset / 4))
    
    local tenCostLb = GetTTFLabel(tostring(acVo.cost2[1]), 22)
    tenCostLb:setAnchorPoint(ccp(0, 0.5))
    tenCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(tenCostLb)
    tenCostLb:setPosition(ccp(520, 105 + yPosOffset / 4))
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
        
        local function dragonboatLottery()
            local function dragonboatLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "dragonboatLotteryCallback")
                if ret == true then
                    acVo:updateSpecialData(sData.data.dragonboat)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.dragonboat.hReward then
                        local rd = FormatItem(sData.data.dragonboat.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    for k, v in pairs(sData.data.dragonboat.reward) do
                        local obj = FormatItem(v)[1]
                        table.insert(self.award, obj)
                        if obj.type == "h" then
                            heroVoApi:addSoul(obj.key, tonumber(obj.num))
                        else
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                    end
                    
                    if(self.isMulti == false)then
                        playerVoApi:setGems(playerVoApi:getGems() - acVo.cost2[1])
                        acDragonboatVoApi:daDian(2, 1)
                    elseif(self.isMulti == true)then
                        playerVoApi:setGems(playerVoApi:getGems() - acVo.cost2[2])
                        acDragonboatVoApi:daDian(4, 1)
                    end
                    
                    local function callback(...)
                        G_showRewardTip(self.award, true, _, _, _, self.bgLayer)
                        self:setBtnEnabled(true)
                        self:updateUI()
                        self.award = {}
                    end
                    
                    self:play(0, 5, callback)
                end
            end
            local free = 0
            if(acDragonboatVoApi:isFree() == true)then
                free = 1
            end
            socketHelper:dragonboat_lottery(free, self:getLotteryNum(), 1, dragonboatLotteryCallback)
            self:setBtnEnabled(false)
        end
        
        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function touchBuy()
            dragonboatLottery()
        end
        
        local acVo = acDragonboatVoApi:getAcVo()
        if acDragonboatVoApi:isFree() == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_Gqlh_has_free"), 30)
            do return end
        end
        
        if self.isMulti == false and playerVo.gems < tonumber(acVo.cost2[1]) then
            local num = tonumber(acVo.cost2[1]) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost2[1]), playerVo.gems, num}), nil, self.layerNum + 1)
        elseif self.isMulti == true and playerVo.gems < tonumber(acVo.cost2[2]) then
            local num = tonumber(acVo.cost2[2]) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost2[2]), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end
    local multiCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", multiCost, 8, getlocal("activity_dragonboat_multi"), 25, 9)
    multiCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    multiCostBtn:setScale(0.8)
    self.multiCostBtn = multiCostBtn
    local multiCostMenu = CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    multiCostMenu:setPosition(ccp(530, 60 + yPosOffset / 4))
    self.bgLayer:addChild(multiCostMenu)
    -------------------------------------------------------------------
    local checkSp = CCSprite:createWithSpriteFrameName("acGoodsproce_check.png")
    checkSp:setScale(0.8)
    checkSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(checkSp, 1)
    checkSp:setPosition(ccp(505, 140 + yPosOffset / 4))
    
    local function checkCallback()
        if(self.isMulti == true)then
            self.isMulti = false
            checkSp:setVisible(false)
        else
            self.isMulti = true
            checkSp:setVisible(true)
        end
        self:updateUI()
    end
    local checkUnSp = LuaCCSprite:createWithSpriteFrameName("acGoodsproce_checkUn.png", checkCallback)
    checkUnSp:setScale(0.8)
    checkUnSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(checkUnSp)
    checkUnSp:setPosition(ccp(505, 140 + yPosOffset / 4))
    checkUnSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    
    if(self.isMulti == true)then
        checkSp:setVisible(true)
    else
        checkSp:setVisible(false)
    end
    
    local modeLb = GetTTFLabel(getlocal("activity_dragonboat_mode_name"), 20)
    modeLb:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(modeLb)
    modeLb:setPosition(ccp(510, 140 + yPosOffset / 4))
    -------------------------------------------------------------------
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bg = CCSprite:create("public/acDragonboat_bg.jpg")
    local bg1 = CCSprite:create("public/acDragonboat_bg.jpg")
    local bg2 = CCSprite:create("public/acDragonboat_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0, 1))
    bg:setPosition(20, G_VisibleSizeHeight - 310 + 35 - yPosOffset / 2)
    bg:setScaleY(510 / bg:getContentSize().height)
    -- bg:setScaleX(G_VisibleSizeWidth * 3 / bg:getContentSize().width)
    self.bgLayer:addChild(bg, -1)
    self.bg = bg
    
    bg1:setPosition(bg:getContentSize().width / 2 + bg:getContentSize().width, bg:getContentSize().height / 2)
    bg:addChild(bg1)
    bg2:setPosition(bg:getContentSize().width / 2 + bg:getContentSize().width * 2, bg:getContentSize().height / 2)
    bg:addChild(bg2)
    -------------------------------------------------------------------
    local finishingLine = CCSprite:createWithSpriteFrameName("acDragonboat_line.png")
    finishingLine:setScaleY(350 / finishingLine:getContentSize().height)
    finishingLine:setAnchorPoint(ccp(0.5, 1))
    self.bg:addChild(finishingLine, 1)
    finishingLine:setPosition(ccp(bg:getContentSize().width * 2.5, 410))
    
    local finishingLineSign1 = CCSprite:createWithSpriteFrameName("acDragonboat_goal.png")
    finishingLineSign1:setAnchorPoint(ccp(0.5, 1))
    self.bg:addChild(finishingLineSign1, 1)
    finishingLineSign1:setPosition(ccp(bg:getContentSize().width * 2.5, 390))
    
    local finishingLineSign2 = CCSprite:createWithSpriteFrameName("acDragonboat_goal.png")
    finishingLineSign2:setAnchorPoint(ccp(0.5, 1))
    self.bg:addChild(finishingLineSign2, 1)
    finishingLineSign2:setPosition(ccp(bg:getContentSize().width * 2.5, 70))
    -------------------------------------------------------------------
    local maskSp1 = CCSprite:createWithSpriteFrameName("acSafeend_mask.png")
    maskSp1:setAnchorPoint(ccp(0, 1))
    self.bgLayer:addChild(maskSp1, 10)
    maskSp1:setPosition(ccp(0, G_VisibleSizeHeight - 310 + 35 - yPosOffset / 2))
    maskSp1:setScaleY(510 / maskSp1:getContentSize().height)
    
    local maskSp2 = CCSprite:createWithSpriteFrameName("acSafeend_mask.png")
    maskSp2:setAnchorPoint(ccp(1, 1))
    self.bgLayer:addChild(maskSp2, 10)
    maskSp2:setPosition(ccp(G_VisibleSizeWidth, G_VisibleSizeHeight - 310 + 35 - yPosOffset / 2))
    maskSp2:setScaleY(510 / maskSp2:getContentSize().height)
    -------------------------------------------------------------------
    if base.harmonyversion == 1 then
        local rewardData = G_getShenHeAward(acDragonboatVoApi.name)
        local reward = FormatItem(rewardData)[1]
        local specialReward = G_getShenHeAward_special(acDragonboatVoApi.name)
        
        -- local shenHeBg=CCSprite:createWithSpriteFrameName("acGqlh_descBg.png")
        -- shenHeBg:setAnchorPoint(ccp(0.5,0.5))
        -- self.bgLayer:addChild(shenHeBg)
        -- shenHeBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-930-yPosOffset))
        -- shenHeBg:setScaleX(300/shenHeBg:getContentSize().width)
        -- shenHeBg:setScaleY(30/shenHeBg:getContentSize().height)
        
        local shenHeLb = GetTTFLabel(getlocal("sh_activity_dragonboat_shenHeDesc", {reward.name}), 18)
        shenHeLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(G_VisibleSizeWidth / 2, 20))
        -- shenHeLb:setColor(ccc3(112,148,163))
        
        -- local btnOne = tolua.cast(self.bgLayer:getChildByTag(6),"CCMenuItemSprite")
        -- local btnLbOne = tolua.cast(self.oneCostBtn:getChildByTag(7), "CCLabelTTF")
        -- btnLbOne:setString(getlocal("sh_activity_dragonboat_one"))
        
        -- local btnMulti = tolua.cast(self.bgLayer:getChildByTag(8),"CCMenuItemSprite")
        local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9), "CCLabelTTF")
        btnLbMulti:setString(getlocal("sh_activity_dragonboat_multi", {specialReward.name}))
        
        -- oneGemsSp:setPositionY(oneGemsSp:getPositionY() + 8)
        -- oneCostLb:setPositionY(oneCostLb:getPositionY() + 8)
        -- tenGemsSp:setPositionY(tenGemsSp:getPositionY() + 8)
        -- tenCostLb:setPositionY(tenCostLb:getPositionY() + 8)
        -- oneCostMenu:setPositionY(oneCostMenu:getPositionY() + 13)
        -- multiCostBtn:setPositionY(multiCostBtn:getPositionY() + 13)
    end
    
    self:updateUI()
end

function acDragonboatTab1:initShips()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    self.bg:setPositionX(20)
    
    for i = 1, 4 do
        if(self.ships[i])then
            self.ships[i]:removeFromParentAndCleanup(true)
        end
    end
    
    local shipPosX = 200
    local shipPosY = G_VisibleSizeHeight - 445 - yPosOffset / 2
    local shipPosInterval = 85
    for i = 1, 4 do
        local ship = CCSprite:createWithSpriteFrameName("acDragonboat_ship" .. i .. ".png")
        ship:setAnchorPoint(ccp(1, 0.5))
        self.bgLayer:addChild(ship, 1)
        ship:setPosition(ccp(shipPosX, shipPosY - shipPosInterval * (i - 1)))
        self.ships[i] = ship
        
        local flag = CCSprite:createWithSpriteFrameName("acDragonboat_flag.png")
        flag:setAnchorPoint(ccp(0.5, 0.5))
        ship:addChild(flag, 2)
        flag:setPosition(ccp(ship:getContentSize().width / 2, ship:getContentSize().height))
        flag:setVisible(false)
        flag:setTag(i + 3000)
        
        local shipWater = CCSprite:createWithSpriteFrameName("acDragonboat_water.png")
        shipWater:setAnchorPoint(ccp(0.5, 0.5))
        ship:addChild(shipWater, -1)
        shipWater:setPosition(ccp(shipWater:getContentSize().width / 4 + 10, shipWater:getContentSize().height / 2 + 5))
        shipWater:setVisible(false)
        shipWater:setTag(i + 1000)
        
        local shipBodyWater = CCSprite:createWithSpriteFrameName("acDragonboat_bady_water.png")
        shipBodyWater:setAnchorPoint(ccp(0.5, 0.5))
        ship:addChild(shipBodyWater, -1)
        shipBodyWater:setPosition(ccp(ship:getContentSize().width / 2, ship:getContentSize().height / 2))
        shipBodyWater:setTag(i + 2000)
        shipBodyWater:setVisible(false)
        
        local shipRoll = CCSprite:createWithSpriteFrameName("acDragonboat_roll1.png")
        shipRoll:setAnchorPoint(ccp(0.5, 0.5))
        ship:addChild(shipRoll, 1)
        shipRoll:setPosition(ccp(ship:getContentSize().width / 2, ship:getContentSize().height / 2))
        
        local rewardArr = CCArray:create()
        for kk = 1, 3 do
            local nameStr = "acDragonboat_roll"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            rewardArr:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(rewardArr)
        animation:setDelayPerUnit(0.1)
        local animate2 = CCAnimate:create(animation)
        local repeatForever = CCRepeatForever:create(animate2)
        shipRoll:runAction(repeatForever)
    end
end

-- "num":0,--0表示大奖 非0表示小奖
function acDragonboatTab1:play(num, btnIdx, callback)
    print("acDragonboatTab1:play", num, btnIdx)
    for i = 1, 4 do
        tolua.cast(self.ships[i]:getChildByTag(i + 1000), "CCSprite"):setVisible(true)
        tolua.cast(self.ships[i]:getChildByTag(i + 2000), "CCSprite"):setVisible(true)
        tolua.cast(self.ships[i]:getChildByTag(i + 3000), "CCSprite"):setVisible(false)
    end
    
    if(btnIdx == 5)then
        for i = 1, 4 do
            tolua.cast(self.ships[i]:getChildByTag(i + 3000), "CCSprite"):setVisible(true)
        end
    else
        tolua.cast(self.ships[btnIdx]:getChildByTag(btnIdx + 3000), "CCSprite"):setVisible(true)
    end
    
    local times = {0, 0, 0, 0}
    local basicTime = 10
    if(btnIdx == 5)then -- 全押注 无所谓
    elseif(num == 0)then -- 玩家押注为大奖
        times[btnIdx] = basicTime
    else -- 玩家押注为非大奖
        local first = btnIdx
        while btnIdx == first do
            btnIdx = math.random(4)
        end
        times[btnIdx] = basicTime
    end
    
    -- 填充其他船的时间
    for i = 1, #times do
        if(times[i] == 0)then
            times[i] = basicTime + math.random() * i
        end
    end
    
    print_r(times)
    for i = 1, 4 do
        local move = CCMoveBy:create(times[i], ccp(self.bg:getContentSize().width, 0))
        self.ships[i]:runAction(move)
    end
    
    local function playBgCallback()
        if(btnIdx == 5 or num == 0)then
            self:playFirework()
        end
    end
    local bgMove = CCMoveBy:create(basicTime - 3, ccp(-self.bg:getContentSize().width * 2, 0))
    local callFunc = CCCallFuncN:create(playBgCallback)
    local acArr = CCArray:create()
    acArr:addObject(bgMove)
    acArr:addObject(callFunc)
    local seq = CCSequence:create(acArr)
    self.bg:runAction(seq)
    
    local function playCallback(...)
        callback()
    end
    local delay = CCDelayTime:create(basicTime + 1)
    local callFunc2 = CCCallFuncN:create(playCallback)
    local acArr = CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(callFunc2)
    local seq = CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function acDragonboatTab1:playFirework()
    for i = 1, 3 do
        local function playFireCallback(...)
            local particles = {"lanse", "lvse", "zise", "hongse", "huangse"}
            local color = math.random(#particles)
            local levelUpParticle = CCParticleSystemQuad:create("public/" .. particles[color] .. ".plist")
            levelUpParticle:setPositionType(kCCPositionTypeGrouped)
            levelUpParticle:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
            levelUpParticle:setAutoRemoveOnFinish(true) -- 自动移除
            self.bgLayer:addChild(levelUpParticle, 10)
        end
        local delay = CCDelayTime:create((i - 1) * 0.5)
        local callFunc2 = CCCallFuncN:create(playFireCallback)
        local acArr = CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(callFunc2)
        local seq = CCSequence:create(acArr)
        self.bgLayer:runAction(seq)
    end
end

function acDragonboatTab1:getLotteryNum()
    if(self.isMulti == true)then
        return 5
    else
        return 1
    end
end

function acDragonboatTab1:updateUI()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local acVo = acDragonboatVoApi:getAcVo()
    
    self.scoreLb:setString(acVo.dragonboat_a1)
    
    if(self.isMulti == true)then
        self.oneCostLb:setString(acVo.cost1[2])
        self.tenCostLb:setString(acVo.cost2[2])
    else
        self.oneCostLb:setString(acVo.cost1[1])
        self.tenCostLb:setString(acVo.cost2[1])
    end
    
    if(acDragonboatVoApi:isFree() == true and self.isMulti == false)then
        self.oneCostLb:setString(getlocal("daily_lotto_tip_2"))
    end
    
    self:initShips()
end

function acDragonboatTab1:dispose()
    if self.bgLayer then
        self.bgLayer:stopAllActions()
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
