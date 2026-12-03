acGsgcTab1 = commonDialog:new()

function acGsgcTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.award = {}
    
    self.gboxSp = {}
    self.boxSp = {}
    self.boxSign = {}
    
    return nc
end

function acGsgcTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self.version = acGsgcVoApi:getVersion()
    self:initView()
    return self.bgLayer
end

function acGsgcTab1:initView()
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
            
            self.tree2Sp:stopAllActions()
            self.tree2Sp:setRotation(0)
            if self.version>1 then
                self:magicCubeMove(self.tree2Sp)
            end
            
            for i = 1, 10 do
                local sp = tolua.cast(self.bgLayer:getChildByTag(40000 + i), "CCSprite")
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
    
    local acVo = acGsgcVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desLabelStr = getlocal("activity_gsgc_desc")
    if self.version>1 then
        desLabelStr = getlocal("activity_gsgc_desc_v"..self.version)
    end
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65),desLabelStr , G_t5, kCCTextAlignmentLeft)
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
            local rewardData = G_getShenHeAward(acGsgcVoApi.name)
            local reward = FormatItem(rewardData)[1]
            if self.version == 1 then
                tabStr = {" ", getlocal("sh_activity_gsgc_notice4"), " ", getlocal("sh_activity_gsgc_notice3", {acVo.fruitRoutine}), " ", getlocal("sh_activity_gsgc_notice2", {reward.name}), " ", getlocal("sh_activity_gsgc_notice1", {reward.name}), " "}
            else
                tabStr = {" ", getlocal("sh_activity_gsgc_notice4_v"..self.version), " ", getlocal("sh_activity_gsgc_notice3_v"..self.version, {acVo.fruitRoutine}), " ", getlocal("sh_activity_gsgc_notice2_v"..self.version, {reward.name}), " ", getlocal("sh_activity_gsgc_notice1_v"..self.version, {reward.name}), " "}
            end
        else
            if self.version == 1 then
                tabStr = {" ", getlocal("activity_gsgc_notice3", {acVo.fruitRoutine}), " ", getlocal("activity_gsgc_notice2"), " ", getlocal("activity_gsgc_notice1"), " "}
            else
                tabStr = {" ",getlocal("activity_gsgc_notice4_v"..self.version)," ", getlocal("activity_gsgc_notice3_v"..self.version, {acVo.fruitRoutine}), " ", getlocal("activity_gsgc_notice2_v"..self.version), " ", getlocal("activity_gsgc_notice1_v"..self.version), " "}
            end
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
    local shopBg
    if self.version>1 then
        shopBg = CCSprite:createWithSpriteFrameName("acGsgc_mid_bg_v"..self.version..".png")
    else
        shopBg = LuaCCScale9Sprite:createWithSpriteFrameName("acGsgc_mid_bg.png", CCRect(8, 8, 14, 14), touchDialog);
        shopBg:setContentSize(CCSizeMake(586, 130))
    end
    shopBg:setAnchorPoint(ccp(0.5, 1))
    shopBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 290))
    self.bgLayer:addChild(shopBg, 2)
    
    local posY = G_VisibleSizeHeight - 335
    
    local iconSpStr = "acGsgc_bar_num_bg2.png"
    local iconSpPosY = 56
    local titleLbStr = "activity_gsgc_num"
    local titleLbColor = G_ColorWhite
    local iconLbColor = G_ColorWhite
    local barStr1 = "acGsgc_bar1.png"
    local barStr2 = "acGsgc_bar2.png"
    if self.version>1 then
        iconSpStr = "acGsgc_bar_num_bg2_v"..self.version..".png"
        iconSpPosY = 50
        titleLbStr = "activity_gsgc_num_v"..self.version
        -- titleLbColor = ccc3(80,52,30)
        iconLbColor = ccc3(80,52,30)
        barStr1 = "acGsgc_bar1_v"..self.version..".png"
        barStr2 = "acGsgc_bar2_v"..self.version..".png"
    end
    local iconSp = CCSprite:createWithSpriteFrameName(iconSpStr)
    -- iconSp:setScale(30 / iconSp:getContentSize().width)
    iconSp:setAnchorPoint(ccp(0.5, 0.5))
    iconSp:setPosition(ccp(70, posY - iconSpPosY))
    self.bgLayer:addChild(iconSp, 2)
    
    local iconLb = GetTTFLabel(acVo.gsgc_a1, 20)
    iconLb:setAnchorPoint(ccp(0.5, 0.5))
    iconLb:setPosition(ccp(70, posY - 50))
    iconLb:setColor(iconLbColor)
    self.bgLayer:addChild(iconLb, 2)
    -- iconLb:setColor(G_PropertyColor21)
    self.iconLb = iconLb
    
    local titleLb = GetTTFLabelWrap(getlocal(titleLbStr), G_getLS(20,16), CCSizeMake(100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(70, posY - 10))
    titleLb:setColor(titleLbColor)
    self.bgLayer:addChild(titleLb, 2)
    -- titleLb:setColor(G_PropertyColor21)
    
    local function boxClickHandler(object, name, tag)
        local acVo = acGsgcVoApi:getAcVo()
        
        local function getBoxReward()
            local function gsgcRewardCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "getBoxReward")
                if ret == true then
                    acVo:updateSpecialData(sData.data.gsgc)
                    FormatItem2(sData.data.gsgc.reward, true, true)
                    acGsgcVoApi:daDian(2 + (tag - 1000))
                    self:updateUI()
                end
            end
            socketHelper:gsgc_gift(tag - 1000, gsgcRewardCallback)
        end
        
        local str1 = getlocal("activity_gsgc_reward_title")
        if self.version>1 then
            str1 = getlocal("activity_gsgc_reward_title_v"..self.version)
        end
        if(acVo.g[tag - 1000] == 0 and acVo.gsgc_a1 >= acVo.giftList[tag - 1000].num)then
            G_showReward(acVo.giftList[tag - 1000].r, self.layerNum + 1, CCSizeMake(600, 550), _, str1, getlocal("alliance_rewardlist_pro"), getlocal("ac_Gqlh_reward_title"), getBoxReward)
        else
            G_showReward(acVo.giftList[tag - 1000].r, self.layerNum + 1, CCSizeMake(600, 550), _, str1, getlocal("alliance_rewardlist_pro"))
        end
    end
    
    AddProgramTimer(self.bgLayer, ccp(G_VisibleSizeWidth / 2 + 20, posY - 56), 401, 402, "", barStr1, barStr2, 403)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(401), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(402), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(403), "CCProgressTimer")
    timerSprite:setPercentage(50 / 100 * 100)
    
    local borderWidth = 90
    for i = 1, #acVo.giftList do
        -- local posX = 70 + acVo.giftList[i].scoreNeed / acVo.giftList[#acVo.giftList].scoreNeed * (640 - 70 * 2)
        local posX = borderWidth + (640 - borderWidth * 2) / #acVo.giftList * i + 20
        
        local gboxSpStr = "acGsgc_bar_icon_bg.png"
        local numBgStr = "acGsgc_bar_num_bg1.png"
        local numLbColor = G_ColorWhite
        local numSize = 18
        local gap = 0
        if self.version>1 then
            gboxSpStr = "acGsgc_bar_icon_bg_v"..self.version..".png"
            numBgStr = "acGsgc_bar_num_bg1_v"..self.version..".png"
            numLbColor = ccc3(80,52,30)
            numSize = 14
            gap = 20
        end
        local gboxSp = LuaCCSprite:createWithSpriteFrameName(gboxSpStr, boxClickHandler)
        gboxSp:setPosition(ccp(posX, posY))
        gboxSp:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(gboxSp, 2)
        gboxSp:setScale(64 / gboxSp:getContentSize().width)
        self.gboxSp[i] = gboxSp
        gboxSp:setTag(1000 + i)
        gboxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        
        local boxSp, iconScale = G_getItemIcon(FormatItem(acVo.giftList[i].r)[1], 55, true, self.layerNum)
        -- local boxSp = LuaCCSprite:createWithSpriteFrameName("giftBox.png", boxClickHandler)
        -- boxSp:setTag(1000 + i)
        -- boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        boxSp:setAnchorPoint(ccp(0.5, 0.5))
        boxSp:setPosition(ccp(posX, posY))
        self.bgLayer:addChild(boxSp, 3)
        -- boxSp:setScale(64 / boxSp:getContentSize().width)
        self.boxSp[i] = boxSp
        -- G_addRectFlicker(boxSp,1.4,1.4)
        
        local numLabel = GetTTFLabel("x"..FormatItem(acVo.giftList[i].r)[1].num, numSize / iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(boxSp:getContentSize().width - 10, -5 + 4)
        boxSp:addChild(numLabel, 1)
        
        local boxSign = CCSprite:createWithSpriteFrameName("acGqlh_sign.png")
        boxSign:setAnchorPoint(ccp(1, 0))
        boxSign:setPosition(ccp(posX + boxSp:getContentSize().width * (64 / boxSp:getContentSize().width) / 2, posY - gboxSp:getContentSize().height * iconScale+gap))
        self.bgLayer:addChild(boxSign, 4)
        boxSign:setVisible(false)
        self.boxSign[i] = boxSign
        
        local numBg = CCSprite:createWithSpriteFrameName(numBgStr)
        numBg:setAnchorPoint(ccp(0.5, 0.5))
        numBg:setPosition(ccp(posX, posY - 56))
        self.bgLayer:addChild(numBg, 4)
        numBg:setScale(1.2)
        
        local numLb = GetTTFLabel(acVo.giftList[i].num, 18)
        numLb:setAnchorPoint(ccp(0.5, 0.5))
        numLb:setPosition(ccp(posX, posY - 56 + 2))
        numLb:setColor(numLbColor)
        self.bgLayer:addChild(numLb, 4)
    end
    -------------------------------------------------------------------
    local function clickBoxHandler()
        G_showReward(acVo.pool, self.layerNum + 1, CCSizeMake(600, 650), true, getlocal("activity_gsgc_award_title"))
    end
    local boxSpStr = "acXpzp_reward_box.png"
    local logName = "acCollect_history.png"
    local btnScale = 0.6
    if self.version>1 then
        boxSpStr = "ac_tzdh_view.png"
        logName = "adj_icon_record.png"
        btnScale = 1
    end
    local boxSp = LuaCCSprite:createWithSpriteFrameName(boxSpStr, clickBoxHandler)
    boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    boxSp:setAnchorPoint(ccp(0.5, 0))
    boxSp:setPosition(60, G_VisibleSizeHeight - 790 - yPosOffset)
    self.bgLayer:addChild(boxSp, 1)
    boxSp:setScale(btnScale)
    
    local awardLb = GetTTFLabelWrap(getlocal("activity_bzdh_award"), 20, CCSizeMake(100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
    awardLb:setAnchorPoint(ccp(0.5, 1))
    -- awardLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(awardLb, 1)
    awardLb:setPosition(ccp(60, G_VisibleSizeHeight - 790 - yPosOffset))
    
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
                                desc = getlocal("sh_activity_gsgc_one")
                            else
                                desc = getlocal("activity_gsgc_one")
                                if self.version>1 then
                                    desc = getlocal("activity_gsgc_one_v"..self.version)
                                end
                            end
                        elseif(v[3] and v[3] == 0)then
                            desc = getlocal("activity_gsgc_big")
                        else
                            if(base.harmonyversion == 1)then
                                desc = getlocal("sh_activity_gsgc_multi", {v[3]})
                            else
                                desc = getlocal("activity_gsgc_multi", {v[3]})
                                if self.version>1 then
                                    desc = getlocal("activity_gsgc_multi_v"..self.version, {v[3]})
                                end
                            end
                        end
                        -- desc = desc.. "("..getlocal("activity_gsgc_log", {v[5]}) .. ")"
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
        socketHelper:gsgc_getReportLog(getReportLogCallback)
    end
    local logSp = LuaCCSprite:createWithSpriteFrameName(logName, clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    logSp:setScale(btnScale)
    logSp:setAnchorPoint(ccp(0.5, 0))
    logSp:setPosition(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 790 - yPosOffset)
    self.bgLayer:addChild(logSp, 1)
    
    local logLb = GetTTFLabel(getlocal("activity_bzdh_log"), 20)
    logLb:setAnchorPoint(ccp(0.5, 1))
    -- logLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(logLb, 1)
    logLb:setPosition(ccp(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 790 - yPosOffset))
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
        
        local function gsgcLottery()
            local free = 0
            if(acGsgcVoApi:isFree() == true)then
                free = 1
            end
            local function gsgcLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "gsgcLotteryCallback")
                if ret == true then
                    acVo:updateSpecialData(sData.data.gsgc)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.gsgc.hReward then
                        local rd = FormatItem(sData.data.gsgc.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    local appleNum = 0
                    for k, v in pairs(sData.data.gsgc.reward) do
                        local obj = FormatItem(v)[1]
                        table.insert(self.award, obj)
                        if obj.type == "h" then
                            heroVoApi:addSoul(obj.key, tonumber(obj.num))
                        else
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                        if(obj.key=="gsgc_a1")then
                            appleNum = appleNum + obj.num 
                        end
                    end
                    
                    if(free == 0)then
                        playerVoApi:setGems(playerVoApi:getGems() - acVo.cost1)
                        acGsgcVoApi:daDian(1)
                    end
                    
                    local function callback(...)
                        G_showRewardTip(self.award, true)
                        self.multiCostBtn:setEnabled(true)
                        self.oneCostBtn:setEnabled(true)
                        self:updateUI()
                        self.award = {}
                    end
                    
                    self:play(appleNum, callback)
                end
            end
            socketHelper:gsgc_lottery(free, 1, gsgcLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end
        
        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function touchBuy()
            gsgcLottery()
        end
        
        if playerVo.gems < tonumber(acVo.cost1) and acGsgcVoApi:isFree() == false then
            local num = tonumber(acVo.cost1) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost1), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end
    local oneBtnStr1 = "BtnOkSmall.png"
    local oneBtnStr2 = "BtnOkSmall_Down.png"
    local oneCostName = getlocal("activity_gsgc_one")
    local multiBtnStr1 = "BtnOkSmall.png"
    local multiBtnStr2 = "BtnOkSmall_Down.png"
    local multiCostName = getlocal("activity_gsgc_multi", {acVo.costMul})
    if self.version>1 then
        oneBtnStr1 = "dailyTask3_btn.png"
        oneBtnStr2 = "dailyTask3_btnDown.png"
        oneCostName = getlocal("activity_gsgc_one_v"..self.version)
        multiBtnStr1 = "acNszb_btn.png"
        multiBtnStr2 = "acNszb_btnDown.png"
        multiCostName = getlocal("activity_gsgc_multi_v"..self.version, {acVo.costMul})
    end
    local oneCostBtn = GetButtonItem(oneBtnStr1, oneBtnStr2, oneBtnStr1, oneCost, 6,oneCostName , 20, 7)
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
        
        local function gsgcLottery()
            local function gsgcLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "gsgcLotteryCallback")
                if ret == true then
                    acVo:updateSpecialData(sData.data.gsgc)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.gsgc.hReward then
                        local rd = FormatItem(sData.data.gsgc.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    local appleNum = 0
                    for k, v in pairs(sData.data.gsgc.reward) do
                        local obj = FormatItem(v)[1]
                        table.insert(self.award, obj)
                        if obj.type == "h" then
                            heroVoApi:addSoul(obj.key, tonumber(obj.num))
                        else
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                        if(obj.key=="gsgc_a1")then
                            appleNum = appleNum + obj.num 
                        end
                    end
                    
                    playerVoApi:setGems(playerVoApi:getGems() - acVo.cost2)
                    acGsgcVoApi:daDian(2)
                    
                    local function callback(...)
                        G_showRewardTip(self.award, true)
                        self.multiCostBtn:setEnabled(true)
                        self.oneCostBtn:setEnabled(true)
                        self:updateUI()
                        self.award = {}
                    end
                    
                    self:play(appleNum, callback)
                end
            end
            local free = 0
            if(acGsgcVoApi:isFree() == true)then
                free = 1
            end
            socketHelper:gsgc_lottery(free, acVo.costMul, gsgcLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end
        
        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function touchBuy()
            gsgcLottery()
        end
        
        local acVo = acGsgcVoApi:getAcVo()
        if acGsgcVoApi:isFree() == true then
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
    local multiCostBtn = GetButtonItem(multiBtnStr1, multiBtnStr2, multiBtnStr1, multiCost, 8, multiCostName, 20, 9)
    multiCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    multiCostBtn:setScale(0.9)
    self.multiCostBtn = multiCostBtn
    local multiCostMenu = CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    multiCostMenu:setPosition(ccp(480, 75))
    self.bgLayer:addChild(multiCostMenu)
    -------------------------------------------------------------------
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bgStr = "public/acGsgc_bg.jpg"
    if self.version>1 then
        bgStr = "public/acGsgc_bg_v"..self.version..".jpg"
    end
    local bg = CCSprite:create(bgStr)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5, 1))
    bg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 285)
    bg:setScaleY((550 + yPosOffset) / bg:getContentSize().height)
    self.bgLayer:addChild(bg, -1)
    -------------------------------------------------------------------
    if base.harmonyversion == 1 then
        local rewardData = G_getShenHeAward(acGsgcVoApi.name)
        local reward = FormatItem(rewardData)[1]
        
        -- local shenHeBg=CCSprite:createWithSpriteFrameName("acGqlh_descBg.png")
        -- shenHeBg:setAnchorPoint(ccp(0.5,0.5))
        -- self.bgLayer:addChild(shenHeBg)
        -- shenHeBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-930-yPosOffset))
        -- shenHeBg:setScaleX(300/shenHeBg:getContentSize().width)
        -- shenHeBg:setScaleY(30/shenHeBg:getContentSize().height)
        local shenheStr = getlocal("sh_activity_gsgc_shenHeDesc", {reward.name})
        if self.version>1 then
            shenheStr = getlocal("sh_activity_gsgc_shenHeDesc_v"..self.version, {reward.name})
        end
        local shenHeLb = GetTTFLabel(shenheStr, 18)
        shenHeLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(G_VisibleSizeWidth / 2, 20))
        -- shenHeLb:setColor(ccc3(112,148,163))
        
        -- local btnOne = tolua.cast(self.bgLayer:getChildByTag(6),"CCMenuItemSprite")
        local btnLbOne = tolua.cast(self.oneCostBtn:getChildByTag(7), "CCLabelTTF")
        btnLbOne:setString(getlocal("sh_activity_gsgc_one"))
        
        -- local btnMulti = tolua.cast(self.bgLayer:getChildByTag(8),"CCMenuItemSprite")
        local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9), "CCLabelTTF")
        btnLbMulti:setString(getlocal("sh_activity_gsgc_multi", {acVo.costMul}))
        
        -- oneGemsSp:setPositionY(oneGemsSp:getPositionY() + 8)
        -- oneCostLb:setPositionY(oneCostLb:getPositionY() + 8)
        -- tenGemsSp:setPositionY(tenGemsSp:getPositionY() + 8)
        -- tenCostLb:setPositionY(tenCostLb:getPositionY() + 8)
        -- oneCostMenu:setPositionY(oneCostMenu:getPositionY() + 13)
        -- multiCostBtn:setPositionY(multiCostBtn:getPositionY() + 13)
    end
    
    if self.version == 1 then
        local tree1Sp = CCSprite:createWithSpriteFrameName("acGsgc_tree1.png")
        tree1Sp:setAnchorPoint(ccp(0.5, 0))
        self.bgLayer:addChild(tree1Sp)
        tree1Sp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 800 - yPosOffset * 0.8)
        
        local tree2Sp = CCSprite:createWithSpriteFrameName("acGsgc_tree2.png")
        tree2Sp:setAnchorPoint(ccp(0.5, 0.15))
        self.bgLayer:addChild(tree2Sp, 1)
        tree2Sp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 710 + tree2Sp:getContentSize().height * 0.15 - yPosOffset * 0.8)
        self.tree2Sp = tree2Sp
        
        local appleSp = CCSprite:createWithSpriteFrameName("acGsgc_tree3.png")
        appleSp:setAnchorPoint(ccp(0.5, 0.5))
        tree2Sp:addChild(appleSp)
        appleSp:setPosition(tree2Sp:getContentSize().width / 2, tree2Sp:getContentSize().height / 2)
    else
        local magicCubeSp = CCSprite:createWithSpriteFrameName("acGsgc_magicCube.png")
        magicCubeSp:setAnchorPoint(ccp(0.5, 0))
        self.bgLayer:addChild(magicCubeSp)
        magicCubeSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 650 - yPosOffset * 0.8)
        self:magicCubeMove(magicCubeSp)
        self.tree2Sp = magicCubeSp
    end
    
    self:updateUI()
end

function acGsgcTab1:magicCubeMove( sp )
    local moveBy1 = CCMoveBy:create(3,ccp(0,15))
    local moveBy2 = CCMoveBy:create(3,ccp(0,-15))

    local acArr = CCArray:create()
    acArr:addObject(moveBy1)
    acArr:addObject(moveBy2)

    local seq=CCSequence:create(acArr)
    local repeatForever=CCRepeatForever:create(seq)
    sp:runAction(repeatForever)
end

function acGsgcTab1:play(num, callback)
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local tree2Sp = self.tree2Sp
    -- 晃动
    
    local function rockCallback(...)
        if(num < 1)then
            callback()
        end
        if self.version>1 then
            callback()
        end
    end
    local angle = {0, 5, -4, 3, -2, 1, -0.5, 0.3, -0.1, 0.1, 0}
    local acArr = CCArray:create()
    if self.version>1 then
        self.tree2Sp:stopAllActions()
        local moveTo = CCMoveTo:create(0.2,ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 650 - yPosOffset * 0.8))
        local moveTo1 = CCMoveTo:create(0.2,ccp(G_VisibleSizeWidth / 2-15, G_VisibleSizeHeight - 650 - yPosOffset * 0.8))
        local moveTo2 = CCMoveTo:create(0.2,ccp(G_VisibleSizeWidth / 2+15, G_VisibleSizeHeight - 650 - yPosOffset * 0.8))
        local moveTo3 = CCMoveTo:create(0.2,ccp(G_VisibleSizeWidth / 2-15, G_VisibleSizeHeight - 650 - yPosOffset * 0.8))
        local moveTo4 = CCMoveTo:create(0.2,ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 650 - yPosOffset * 0.8))
        acArr:addObject(moveTo)
        acArr:addObject(moveTo1)
        acArr:addObject(moveTo2)
        acArr:addObject(moveTo3)
        acArr:addObject(moveTo4)

        local function callback4(...)
            local pzArr2=CCArray:create()
            local metalSp1 = CCSprite:createWithSpriteFrameName("signTotal_re0.png")
            metalSp1:setScale(2)
            metalSp1:setAnchorPoint(ccp(0.5,0.5))
            metalSp1:setPosition(ccp(tree2Sp:getContentSize().width/2,tree2Sp:getContentSize().height/2))
            tree2Sp:addChild(metalSp1)
            for kk=0,9 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("signTotal_re"..kk..".png")
                if frame then
                    pzArr2:addObject(frame)
                end
            end
            local animation2=CCAnimation:createWithSpriteFrames(pzArr2)
            animation2:setDelayPerUnit(0.08)
            local function callback5( ... )
                if metalSp1 then
                    metalSp1:removeFromParentAndCleanup(true)
                    metalSp1=nil
                end
            end
            local animate = CCAnimate:create(animation2)
            local acArr1 = CCArray:create()
            acArr1:addObject(CCCallFuncN:create(callback5))
            local seq=CCSequence:createWithTwoActions(animate,CCCallFuncN:create(callback5))
            metalSp1:runAction(seq)
            
        end
        local callFunc4 = CCCallFuncN:create(callback4)
        acArr:addObject(callFunc4)
        
    else
    
        for k, v in pairs(angle) do
            -- local delay = CCDelayTime:create(0.07)
            -- acArr:addObject(delay)
            local rotate = CCRotateTo:create(0.07, v)
            acArr:addObject(rotate)
        end
    end

    if self.version>1 then
        local function callback3(...)
            -- tree2Sp:stopAllActions()
            self:magicCubeMove(tree2Sp)
        end
        local callFunc3 = CCCallFuncN:create(callback3)
        acArr:addObject(callFunc3)
    end

    local callFunc2 = CCCallFuncN:create(rockCallback)
    acArr:addObject(callFunc2)



    local seq = CCSequence:create(acArr)
    tree2Sp:runAction(seq)
    tree2Sp:setOpacity(255)

    if self.version==1 then
        if(num < 1)then
            return
        end

        for i = 1, num do
            local sp = CCSprite:createWithSpriteFrameName("acGsgc_apple_drop1.png")
            sp:setAnchorPoint(ccp(0.5, 0))
            sp:setPosition(ccp(G_VisibleSizeWidth / 2 - (tree2Sp:getContentSize().width / 2 - 50) + math.random(tree2Sp:getContentSize().width - 100), G_VisibleSizeHeight - 800 - yPosOffset * 0.8))
            self.bgLayer:addChild(sp)
            sp:setTag(40000 + i)
            if(math.random(10) > 5)then
                sp:setFlipX(true)
            end
            
            local rewardArr = CCArray:create()
            for kk = 1, 11 do
                local nameStr = "acGsgc_apple_drop"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                rewardArr:addObject(frame)
            end
            local animation = CCAnimation:createWithSpriteFrames(rewardArr)
            animation:setDelayPerUnit(0.1)
            local animate = CCAnimate:create(animation)
            
            local function statueLightCallback(...)
                sp:removeFromParentAndCleanup(true)
                if(i == num)then
                    callback()
                end
            end
            
            local acArr = CCArray:create()
            local delay = CCDelayTime:create(0.1 * #angle / 2 + 0.1 * (i - 1))
            acArr:addObject(delay)
            acArr:addObject(animate)
            local callFunc2 = CCCallFuncN:create(statueLightCallback)
            acArr:addObject(callFunc2)
            local seq = CCSequence:create(acArr)
            sp:runAction(seq)
        end
    end
end

function acGsgcTab1:updateUI()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local acVo = acGsgcVoApi:getAcVo()
    
    if(acGsgcVoApi:isFree() == true)then
        self.oneCostLb:setString(getlocal("daily_lotto_tip_2"))
    else
        self.oneCostLb:setString(tostring(acVo.cost1))
    end
    self.iconLb:setString(acVo.gsgc_a1)
    
    for i = 1, #acVo.giftList do
        local gboxSp = self.gboxSp[i]
        local boxSp = self.boxSp[i]
        local boxSign = self.boxSign[i]
        
        if(acVo.g[i] == 1)then
            boxSign:setVisible(true)
        end
        
        if(acVo.g[i] == 0 and acVo.gsgc_a1 >= acVo.giftList[i].num)then
            
            if self.version> 1 then
                self:addRectFlicker(gboxSp, 1.1, 1.1)
            else
                self:addRectFlicker(gboxSp, 1, 1)
            end
        else
            G_removeFlicker(gboxSp)
        end
    end
    
    ----------------------------------------------------
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(401), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(402), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(403), "CCProgressTimer")
    
    local curInterval = 0
    for i = 1, #acVo.giftList do
        if(acVo.gsgc_a1 > acVo.giftList[i].num)then
            curInterval = i
        else
            break
        end
    end
    local a, b = 0, 0
    if(curInterval == 0)then
        a = acVo.gsgc_a1
        b = acVo.giftList[curInterval + 1].num
    elseif(curInterval == #acVo.giftList)then
    else
        a = acVo.gsgc_a1 - acVo.giftList[curInterval].num
        b = acVo.giftList[curInterval + 1].num - acVo.giftList[curInterval].num
    end
    local curInterval = curInterval + a / b
    timerSprite:setPercentage(curInterval / #acVo.giftList * 100)
end

function acGsgcTab1:addRectFlicker(parentBg, scaleX, scaleY)
    if parentBg then
        local metalSp = tolua.cast(parentBg:getChildByTag(10101), "CCSprite")
        if metalSp ~= nil then
            return metalSp
        else
            local pzFrameName = "acGsgc_frame1.png"
            local frameNum = 10
            if self.version > 1 then
                pzFrameName = "RotatingEffect1.png"
                frameNum = 20
            end
            local metalSp = CCSprite:createWithSpriteFrameName(pzFrameName)
            local pzArr = CCArray:create()
            for kk = 1, frameNum do
                local nameStr = "acGsgc_frame"..kk..".png"
                if self.version > 1 then
                    nameStr = "RotatingEffect"..kk..".png"
                end
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    pzArr:addObject(frame)
                end
            end
            local animation = CCAnimation:createWithSpriteFrames(pzArr)
            animation:setDelayPerUnit(0.1)
            local animate = CCAnimate:create(animation)
            metalSp:setAnchorPoint(ccp(0.5, 0.5))
            if scaleX ~= nil then
                metalSp:setScaleX(scaleX)
            end
            if scaleY ~= nil then
                metalSp:setScaleY(scaleY)
            end
            metalSp:setPosition(ccp(parentBg:getContentSize().width / 2, parentBg:getContentSize().height / 2))
            metalSp:setTag(10101)
            parentBg:addChild(metalSp, 5)
            local repeatForever = CCRepeatForever:create(animate)
            metalSp:runAction(repeatForever)
            return metalSp
        end
    end
end

function acGsgcTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
