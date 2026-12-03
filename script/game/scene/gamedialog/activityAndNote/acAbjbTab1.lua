acAbjbTab1 = commonDialog:new()

function acAbjbTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.award = {}
    self.shipChooseSps = {}
    self.curType = 1
    self.state = 0 -- 0平时状态 1开始加工 2停止
    
    return nc
end

function acAbjbTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initView()
    return self.bgLayer
end

function acAbjbTab1:initView()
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
            
            for i = 1, 40 do
                local sp = tolua.cast(self.bgLayer:getChildByTag(40000 + i), "CCSprite")
                if(sp)then
                    sp:removeFromParentAndCleanup(true)
                end
            end
            self.state = 0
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
    
    local acVo = acAbjbVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel").." "..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_abjb_desc"), G_t5, kCCTextAlignmentLeft)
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
            local rewardData = G_getShenHeAward(acAbjbVoApi.name)
            local reward = FormatItem(rewardData)[1]
            tabStr = {" ", getlocal("sh_activity_abjb_notice4"), " ", getlocal("sh_activity_abjb_notice3"), " ", getlocal("sh_activity_abjb_notice2", {reward.name}), " ", getlocal("sh_activity_abjb_notice1", {reward.name}), " "}
        else
            tabStr = {" ", getlocal("activity_abjb_notice3"), " ", getlocal("activity_abjb_notice2"), " ", getlocal("activity_abjb_notice1"), " "}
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
    local function clickLogHandler()
        PlayEffect(audioCfg.mouseClick)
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
                                desc = getlocal("sh_activity_abjb_one")
                            else
                                desc = getlocal("activity_abjb_one")
                            end
                        elseif(v[3] and v[3] == 0)then
                            desc = getlocal("activity_abjb_big")
                        else
                            if(base.harmonyversion == 1)then
                                desc = getlocal("sh_activity_abjb_multi", {v[3]})
                            else
                                desc = getlocal("activity_abjb_multi", {v[3]})
                            end
                        end
                        -- desc = desc.. "("..getlocal("activity_abjb_log", {v[5]}) .. ")"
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
        socketHelper:abjb_getReportLog(getReportLogCallback)
    end
    local logSp = LuaCCSprite:createWithSpriteFrameName("acCollect_history.png", clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    logSp:setScale(0.7)
    logSp:setAnchorPoint(ccp(0.5, 0))
    logSp:setPosition(75, G_VisibleSizeHeight - 360)
    self.bgLayer:addChild(logSp, 1)
    
    local logLb = GetTTFLabel(getlocal("activity_bzdh_log"), 20)
    logLb:setAnchorPoint(ccp(0.5, 1))
    -- logLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(logLb, 1)
    logLb:setPosition(ccp(75, G_VisibleSizeHeight - 360))
    -------------------------------------------------------------------
    local oneGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(165, 125))
    
    local oneCostLb = GetTTFLabel("8888", 22)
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
        
        local function abjbLottery()
            local free = 0
            if(acAbjbVoApi:isFree() == true)then
                free = 1
            end
            local function abjbLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "abjbLotteryCallback")
                if ret == true then
                    local oldData = acVo.l1
                    acVo:updateSpecialData(sData.data.abjb)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.abjb.hReward then
                        local rd = FormatItem(sData.data.abjb.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    for k, v in pairs(sData.data.abjb.allreward) do
                        local obj = FormatItem(v)[1]
                        table.insert(self.award, obj)
                        if obj.type == "h" then
                            heroVoApi:addSoul(obj.key, tonumber(obj.num))
                        else
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                    end
                    
                    if(free == 0)then
                        playerVoApi:setGems(playerVoApi:getGems() - acVo.cost1[self.curType])
                    else
                        acAbjbVoApi:daDian(10)
                    end
                    acAbjbVoApi:daDian(self.curType)
                    
                    local function callback(...)
                        G_showRewardTip(self.award, true)
                        self.multiCostBtn:setEnabled(true)
                        self.oneCostBtn:setEnabled(true)
                        self:updateUI()
                        self.award = {}
                    end
                    
                    -- callback()
                    self:play(sData.data.abjb.exlog, callback)
                end
            end
            socketHelper:abjb_lottery(free, 1, self.curType, abjbLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end
        
        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function touchBuy()
            abjbLottery()
        end
        
        if playerVo.gems < tonumber(acVo.cost1[self.curType]) and acAbjbVoApi:isFree() == false then
            local num = tonumber(acVo.cost1[self.curType]) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost1[self.curType]), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end
    local oneCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", oneCost, 6, getlocal("activity_abjb_one"), 22, 7)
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
    
    local tenCostLb = GetTTFLabel("8888", 22)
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
        
        local function abjbLottery()
            local function abjbLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "abjbLotteryCallback")
                if ret == true then
                    acVo:updateSpecialData(sData.data.abjb)
                    -- acAbjbVoApi:daDian(2)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.abjb.hReward then
                        local rd = FormatItem(sData.data.abjb.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    for k, v in pairs(sData.data.abjb.allreward) do
                        local obj = FormatItem(v)[1]
                        table.insert(self.award, obj)
                        if obj.type == "h" then
                            heroVoApi:addSoul(obj.key, tonumber(obj.num))
                        else
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                    end
                    
                    playerVoApi:setGems(playerVoApi:getGems() - acVo.cost2[self.curType])
                    acAbjbVoApi:daDian(self.curType + 3)
                    
                    local function callback(...)
                        G_showRewardTip(self.award, true)
                        self.multiCostBtn:setEnabled(true)
                        self.oneCostBtn:setEnabled(true)
                        self:updateUI()
                        self.award = {}
                    end
                    
                    -- callback()
                    self:play(sData.data.abjb.exlog, callback)
                end
            end
            local free = 0
            if(acAbjbVoApi:isFree() == true)then
                free = 1
            end
            socketHelper:abjb_lottery(free, 10, self.curType, abjbLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end
        
        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function touchBuy()
            abjbLottery()
        end
        
        local acVo = acAbjbVoApi:getAcVo()
        if acAbjbVoApi:isFree() == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_Gqlh_has_free"), 30)
            do return end
        end
        
        if playerVo.gems < tonumber(acVo.cost2[self.curType]) then
            local num = tonumber(acVo.cost2[self.curType]) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost2[self.curType]), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end
    local multiCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", multiCost, 8, getlocal("activity_abjb_multi"), 22, 9)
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
    local bg = CCSprite:create("public/acAbjb_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5, 1))
    bg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 150)--- yPosOffset / 2)-- - yPosOffset / 2)
    bg:setScaleY((G_VisibleSizeHeight - 175) / bg:getContentSize().height)
    self.bgLayer:addChild(bg, -1)
    -------------------------------------------------------------------
    local function clickChooseHandler(object, name, tag)
        PlayEffect(audioCfg.mouseClick)
        
        for k, v in pairs(self.shipChooseSps) do
            v:setVisible(false)
        end
        self.shipChooseSps[tag - 10000]:setVisible(true)
        self.curType = tag - 10000
        self:updateUI()
        
        require "luascript/script/componet/tankInfoDialog"
        tankInfoDialog:create(self.bgLayer, tonumber(RemoveFirstChar(Split(acVo.shipType[self.curType], "_")[2])), self.layerNum + 1)
    end
    for i = 1, 3 do
        local shipTypeSp = LuaCCSprite:createWithSpriteFrameName("acAbjb_choose_bg.png", clickChooseHandler)
        shipTypeSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        shipTypeSp:setAnchorPoint(ccp(0, 1))
        shipTypeSp:setPosition(330 + (i - 1) * 95, G_VisibleSizeHeight - 263 - 25)
        shipTypeSp:setTag(10000 + i)
        self.bgLayer:addChild(shipTypeSp, 1)
        
        local shipChooseSp = CCSprite:createWithSpriteFrameName("acAbjb_choose.png")
        shipChooseSp:setAnchorPoint(ccp(0, 1))
        shipChooseSp:setPosition(330 + (i - 1) * 95, G_VisibleSizeHeight - 263 - 25)
        shipChooseSp:setVisible(false)
        self.bgLayer:addChild(shipChooseSp, 1)
        self.shipChooseSps[i] = shipChooseSp
        
        local ship = CCSprite:createWithSpriteFrameName(tankCfg[tonumber(RemoveFirstChar(Split(acVo.shipType[i], "_")[2]))].iconBig);
        ship:setAnchorPoint(ccp(0.5, 0.5));
        ship:setPosition(330 + (i - 1) * 95 + shipTypeSp:getContentSize().width / 2, G_VisibleSizeHeight - 310 - 25)
        ship:setScale(120 / ship:getContentSize().width)
        self.bgLayer:addChild(ship, 2)
    end
    self.curType = 1
    self.shipChooseSps[self.curType]:setVisible(true)
    
    local chooseDescLb = GetTTFLabel(getlocal("activity_abjb_choose_notice"), G_t5)
    chooseDescLb:setAnchorPoint(ccp(1, 1))
    self.bgLayer:addChild(chooseDescLb)
    chooseDescLb:setPosition(ccp(G_VisibleSizeWidth-30, G_VisibleSizeHeight - 363 - 25))
    -------------------------------------------------------------------
    
    local processLineBgSp = CCSprite:createWithSpriteFrameName("acAbjb_line_bg.png")
    processLineBgSp:setAnchorPoint(ccp(0.5, 0))
    self.bgLayer:addChild(processLineBgSp)
    processLineBgSp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 680 - 25 - yPosOffset / 2))
    
    for i = 1, 30 do
        local processLineSp = CCSprite:createWithSpriteFrameName("acAbjb_line.png")
        processLineSp:setAnchorPoint(ccp(0, 0))
        self.bgLayer:addChild(processLineSp)
        processLineSp:setPosition(ccp((i - 1) * processLineSp:getContentSize().width, G_VisibleSizeHeight - 638 - 25 - yPosOffset / 2))
        processLineSp:setTag(30000 + i)
    end
    self.state = 0
    
    local maskSp1 = CCSprite:createWithSpriteFrameName("acAbjb_mask.png")
    maskSp1:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(maskSp1, 100)
    maskSp1:setPosition(ccp(0, G_VisibleSizeHeight - 638 - 25 - yPosOffset / 2))
    
    local maskSp2 = CCSprite:createWithSpriteFrameName("acAbjb_mask.png")
    maskSp2:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(maskSp2, 100)
    maskSp2:setPosition(ccp(G_VisibleSizeWidth, G_VisibleSizeHeight - 638 - 25 - yPosOffset / 2))
    
    for i = 1, 4 do
        local processSp = CCSprite:createWithSpriteFrameName("acAbjb_process.png")
        processSp:setAnchorPoint(ccp(0.5, 0))
        self.bgLayer:addChild(processSp, 4)
        processSp:setPosition(ccp(164 + (i - 1) * 103, G_VisibleSizeHeight - 655 - 25 - yPosOffset / 2))
    end
    
    -------------------------------------------------------------------
    if base.harmonyversion == 1 then
        local rewardData = G_getShenHeAward(acAbjbVoApi.name)
        local reward = FormatItem(rewardData)[1]
        
        -- local shenHeBg=CCSprite:createWithSpriteFrameName("acGqlh_descBg.png")
        -- shenHeBg:setAnchorPoint(ccp(0.5,0.5))
        -- self.bgLayer:addChild(shenHeBg)
        -- shenHeBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-930-yPosOffset))
        -- shenHeBg:setScaleX(300/shenHeBg:getContentSize().width)
        -- shenHeBg:setScaleY(30/shenHeBg:getContentSize().height)
        
        local shenHeLb = GetTTFLabel(getlocal("sh_activity_abjb_shenHeDesc", {reward.name}), 18)
        shenHeLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(G_VisibleSizeWidth / 2, 15))
        -- shenHeLb:setColor(ccc3(112,148,163))
        
        -- local btnOne = tolua.cast(self.bgLayer:getChildByTag(6),"CCMenuItemSprite")
        local btnLbOne = tolua.cast(self.oneCostBtn:getChildByTag(7), "CCLabelTTF")
        btnLbOne:setString(getlocal("sh_activity_abjb_one"))
        
        -- local btnMulti = tolua.cast(self.bgLayer:getChildByTag(8),"CCMenuItemSprite")
        local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9), "CCLabelTTF")
        btnLbMulti:setString(getlocal("sh_activity_abjb_multi"))
        
        oneGemsSp:setPositionY(oneGemsSp:getPositionY() + 8)
        oneCostLb:setPositionY(oneCostLb:getPositionY() + 8)
        tenGemsSp:setPositionY(tenGemsSp:getPositionY() + 8)
        tenCostLb:setPositionY(tenCostLb:getPositionY() + 8)
        oneCostMenu:setPositionY(oneCostMenu:getPositionY() + 13)
        multiCostBtn:setPositionY(multiCostBtn:getPositionY() + 13)
    end
    
    self:updateUI()
end

function acAbjbTab1:playFrameAnimation(idx, success, tag)
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local frameInterval = 0.03
    local checkNum = 15
    local crossNum = 14
    local circleNum = 31
    local yPos = G_VisibleSizeHeight - 655 - 25 + 75 / 2 - yPosOffset / 2
    
    local sp = CCSprite:createWithSpriteFrameName("acAbjb_circle1.png")
    sp:setAnchorPoint(ccp(0.5, 0.5))
    sp:setPosition(ccp(164 + (idx - 1) * 103, yPos))
    self.bgLayer:addChild(sp, 10)
    sp:setTag(40000 + tag + 10)
    
    local rewardArr = CCArray:create()
    for kk = 1, circleNum do
        local nameStr = "acAbjb_circle"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        rewardArr:addObject(frame)
    end
    local animation = CCAnimation:createWithSpriteFrames(rewardArr)
    animation:setDelayPerUnit(frameInterval)
    local animate = CCAnimate:create(animation)
    
    local function playCallback()
        sp:removeFromParentAndCleanup(true)
    end
    local acArr = CCArray:create()
    -- local delay = CCDelayTime:create(0.6)
    -- acArr:addObject(delay)
    acArr:addObject(animate)
    local fade = CCFadeTo:create(0.2, 0)
    acArr:addObject(fade)
    local callFunc2 = CCCallFuncN:create(playCallback)
    acArr:addObject(callFunc2)
    local seq = CCSequence:create(acArr)
    sp:runAction(seq)
    
    -------------------------------------------------------------------
    
    local res, frameNum = "acAbjb_cross", crossNum
    if(success == 1)then
        res, frameNum = "acAbjb_check", checkNum
    end
    
    local sp = CCSprite:createWithSpriteFrameName(res.."1.png")
    sp:setAnchorPoint(ccp(0.5, 0.5))
    sp:setPosition(ccp(164 + (idx - 1) * 103, yPos))
    self.bgLayer:addChild(sp, 10)
    sp:setTag(40000 + tag + 20)
    
    local rewardArr = CCArray:create()
    for kk = 1, frameNum do
        local nameStr = res..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        rewardArr:addObject(frame)
    end
    local animation = CCAnimation:createWithSpriteFrames(rewardArr)
    animation:setDelayPerUnit(frameInterval)
    local animate = CCAnimate:create(animation)
    
    local function playCallback()
        sp:removeFromParentAndCleanup(true)
    end
    local acArr = CCArray:create()
    local delay = CCDelayTime:create(frameInterval * circleNum)
    acArr:addObject(delay)
    acArr:addObject(animate)
    local fade = CCFadeTo:create(0.2, 0)
    acArr:addObject(fade)
    local callFunc2 = CCCallFuncN:create(playCallback)
    acArr:addObject(callFunc2)
    local seq = CCSequence:create(acArr)
    sp:runAction(seq)
    
    -------------------------------------------------------------------
    local acVo = acAbjbVoApi:getAcVo()
    local boomSp
    if(success == 1)then
        boomSp = G_getItemIcon(FormatItem(acVo.prize[self.curType][idx].serverreward)[1], 60, false)
    else
        boomSp = CCSprite:createWithSpriteFrameName("acAbjb_product.png")
    end
    boomSp:setAnchorPoint(ccp(0.5, 0.5))
    boomSp:setPosition(ccp(164 + (idx - 1) * 103, yPos))
    self.bgLayer:addChild(boomSp, 30)
    -- boomSp:setScale(50/boomSp:getContentSize().width)
    boomSp:setVisible(false)
    boomSp:setTag(40000 + tag + 30)
    
    local function callback()
        boomSp:removeFromParentAndCleanup(true)
    end
    local function setVisible()
        boomSp:setVisible(true)
    end
    local acArr = CCArray:create()
    local delay = CCDelayTime:create(frameInterval * (circleNum + checkNum))
    acArr:addObject(delay)
    local callFunc1 = CCCallFuncN:create(setVisible)
    acArr:addObject(callFunc1)
    if(success == 1)then
        local move = CCMoveBy:create(0.5, CCPointMake(0, 60))
        acArr:addObject(move)
    else
        local move = CCMoveBy:create(0.5, CCPointMake(0, -60))
        acArr:addObject(move)
    end
    local fade = CCFadeOut:create(0.5)
    acArr:addObject(fade)
    local callFunc2 = CCCallFuncN:create(callback)
    acArr:addObject(callFunc2)
    local seq = CCSequence:create(acArr)
    boomSp:runAction(seq)
end

function acAbjbTab1:play(exlog, callback)
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    print_r(exlog)
    self.state = 1
    local yPos = G_VisibleSizeHeight - 655 - 25 - yPosOffset / 2
    local delayTimeInterval = 1
    local processMoveTime = delayTimeInterval
    local playAnimationTime = 0.03 * (31 + 15)
    
    local function goOn()
        self.state = 1
    end
    
    local endNum = 0
    for i = 1, #exlog do
        local productSp = CCSprite:createWithSpriteFrameName("acAbjb_product.png")
        productSp:setAnchorPoint(ccp(0.5, 0))
        self.bgLayer:addChild(productSp, 3)
        productSp:setPosition(ccp(-productSp:getContentSize().width / 2, yPos))
        productSp:setTag(40000 + i)
        productSp:setOpacity(0)
        
        local originSp = CCSprite:createWithSpriteFrameName("acAbjb_origin.png")
        originSp:setAnchorPoint(ccp(0.5, 0.5))
        productSp:addChild(originSp, 3)
        originSp:setPosition(ccp(productSp:getContentSize().width / 2, productSp:getContentSize().height / 2))
        
        local acArr = CCArray:create()
        -- 等待
        local delay = CCDelayTime:create((i - 1) * delayTimeInterval)
        acArr:addObject(delay)
        -- 出现到第一个工序
        local function playCallback()
            if(next(exlog[i]) ~= nil)then
                self:playFrameAnimation(1, 1, i)
            else
                self:playFrameAnimation(1, 0, i)
            end
            self.state = 2
            productSp:setOpacity(255)
            originSp:setVisible(false)
        end
        if(i == 1)then
            local move = CCMoveTo:create(processMoveTime * 2, ccp(164, yPos))
            acArr:addObject(move)
            local callFunc1 = CCCallFuncN:create(playCallback)
            acArr:addObject(callFunc1)
        else -- 第二个以后的要提前一个工位的距离 等待第一个完成
            local delay = CCDelayTime:create(playAnimationTime * (i - 2))
            acArr:addObject(delay)
            local move = CCMoveTo:create(processMoveTime * 1, ccp(164 - 103, yPos))
            acArr:addObject(move)
            local delay = CCDelayTime:create(playAnimationTime)
            acArr:addObject(delay)
            local move = CCMoveTo:create(processMoveTime * 1, ccp(164, yPos))
            acArr:addObject(move)
            local callFunc1 = CCCallFuncN:create(playCallback)
            acArr:addObject(callFunc1)
        end
        local delay = CCDelayTime:create(playAnimationTime)
        acArr:addObject(delay)
        local callFunc1 = CCCallFuncN:create(goOn)
        acArr:addObject(callFunc1)
        -- 每个工序处理
        for k, v in pairs(exlog[i]) do
            local function playCallback()
                if(exlog[i][k + 1] and k < 4)then
                    self:playFrameAnimation(k + 1, 1, i)
                elseif(k < 4)then
                    self:playFrameAnimation(k + 1, 0, i)
                end
                self.state = 2
            end
            local move = CCMoveTo:create(processMoveTime, ccp(164 + k * 103, yPos))
            acArr:addObject(move)
            local callFunc1 = CCCallFuncN:create(playCallback)
            acArr:addObject(callFunc1)
            local delay = CCDelayTime:create(playAnimationTime)
            acArr:addObject(delay)
            local callFunc1 = CCCallFuncN:create(goOn)
            acArr:addObject(callFunc1)
        end
        -- 结束加工
        if(exlog[i][4])then
            local move = CCMoveTo:create(processMoveTime * 2, ccp(G_VisibleSizeWidth + productSp:getContentSize().width / 2, yPos))
            acArr:addObject(move)
        end
        -- 结束
        local function productEndCallback()
            productSp:removeFromParentAndCleanup(true)
            endNum = endNum + 1
            if(endNum >= #exlog)then
                self.state = 0
                callback()
            end
        end
        local callFunc2 = CCCallFuncN:create(productEndCallback)
        acArr:addObject(callFunc2)
        local seq = CCSequence:create(acArr)
        productSp:runAction(seq)
    end
end

function acAbjbTab1:fastTick(fT)
    if(fT <= 0 or fT >= 1)then
        return
    end
    
    local speed = 0
    if(self.state == 0)then
        speed = 20
    elseif(self.state == 1)then
        speed = 67
    else
        return
    end
    
    local needResetIdx = -1
    for i = 1, 30 do
        local sp = tolua.cast(self.bgLayer:getChildByTag(30000 + i), "CCSprite")
        if(sp)then
            sp:setPositionX(sp:getPositionX() + math.ceil(speed * fT))
            if(sp:getPositionX() > G_VisibleSizeWidth)then
                needResetIdx = i
            end
        end
    end
    
    if(needResetIdx > 0)then
        local idx = needResetIdx + 1
        if(idx > 30)then
            idx = 1
        end
        local sp = tolua.cast(self.bgLayer:getChildByTag(30000 + needResetIdx), "CCSprite")
        local nextSp = tolua.cast(self.bgLayer:getChildByTag(30000 + idx), "CCSprite")
        sp:setPositionX(nextSp:getPositionX() - sp:getContentSize().width)
    end
end

function acAbjbTab1:updateUI()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local acVo = acAbjbVoApi:getAcVo()
    
    if(acAbjbVoApi:isFree() == true)then
        self.oneCostLb:setString(getlocal("daily_lotto_tip_2"))
    else
        self.oneCostLb:setString(tostring(acVo.cost1[self.curType]))
    end
    self.tenCostLb:setString(acVo.cost2[self.curType])
    
    for i = 1, 4 do
        local sp = tolua.cast(self.bgLayer:getChildByTag(20000 + i), "CCSprite")
        if(sp)then
            sp:removeFromParentAndCleanup(true)
        end
        
        -- print_r(FormatItem(acVo.prize[self.curType][i].serverreward))
        local iconSp = G_getItemIcon(FormatItem(acVo.prize[self.curType][i].serverreward)[1], 65, true, self.layerNum + 1)--, bigCallback, _, _, _, _, _, _, _, _, _, 1)
        iconSp:setAnchorPoint(ccp(0.5, 0))
        self.bgLayer:addChild(iconSp)
        iconSp:setPosition(ccp(164 + (i - 1) * 103, G_VisibleSizeHeight - 570 - 25 - yPosOffset / 2))
        iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        iconSp:setTag(20000 + i)
        
        local numLabel = GetTTFLabel("x"..FormatItem(acVo.prize[self.curType][i].serverreward)[1].num, 40)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(iconSp:getContentSize().width, 0)
        iconSp:addChild(numLabel, 1)
    end
end

function acAbjbTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
