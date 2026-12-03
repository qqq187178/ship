acGoodsproceTab1 = commonDialog:new()

function acGoodsproceTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    self.award = {}
    self.gemLbs = {}
    self.scoreLb = {}
    self.isMulti = false

    return nc
end

function acGoodsproceTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent

    self:initView()
    return self.bgLayer
end

function acGoodsproceTab1:initView()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end

    local function touchDialog()
        if(next(self.award) ~= nil)then
            PlayEffect(audioCfg.mouseClick)
            print("跳过动画")

            for i=1,5 do
                local sp = tolua.cast(self.bgLayer:getChildByTag(10000+i),"CCSprite")
                if(sp)then
                    sp:removeFromParentAndCleanup(true)
                end
            end
            self.armShadowSp1:stopAllActions()
            self.armSp1:stopAllActions()
            self.armShadowSp2:stopAllActions()
            self.armSp2:stopAllActions()
            self.armShadowSp1:setPosition(ccp(120, G_VisibleSizeHeight - 630 - yPosOffset / 2))
            self.armSp1:setPosition(ccp(120, G_VisibleSizeHeight - 530 - yPosOffset / 2))
            self.armShadowSp2:setPosition(ccp(G_VisibleSizeWidth - 120, G_VisibleSizeHeight - 630 - yPosOffset / 2))
            self.armSp2:setPosition(ccp(G_VisibleSizeWidth - 120, G_VisibleSizeHeight - 530 - yPosOffset / 2))
            self.box:stopAllActions()
            self.box:setOpacity(255)

            G_showRewardTip(self.award, true)
            self.multiCostBtn:setEnabled(true)
            self.oneCostBtn:setEnabled(true)
            self.primaryCostBtn:setEnabled(true)
            self:updateUI()
            self.award = {}
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 10)
    local rect = CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setIsSallow(false) -- 碌茫禄梅脢脗录镁脥赂脧脗脠楼
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(touchDialogBg, 10)

    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- local bg = CCSprite:create("public/acgoodsproce_upbg.jpg")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- bg:setAnchorPoint(ccp(0.5, 1))
    -- bg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160)
    -- -- bg:setScaleY((bg:getContentSize().height + yPosOffset / 2) / bg:getContentSize().height)
    -- self.bgLayer:addChild(bg, -1)

    local upBg = CCSprite:createWithSpriteFrameName("acGoodsproce_upBg.png")
    upBg:setAnchorPoint(ccp(0.5, 1))
    self.bgLayer:addChild(upBg)
    upBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 90+3))

    local acVo = acGoodsproceVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel") .. "\n" ..timeStr, 22)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 137 - 5))-- - yPosOffset / 4))
    self.bgLayer:addChild(messageLabel)
    messageLabel:setColor(G_PropertyColor26)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(510, 75), getlocal("activity_goodsproce_desc"), 20, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(38, G_VisibleSizeHeight - 255))-- - yPosOffset / 4))
    -- desTv:setAnchorPoint(ccp(0,0.5))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(5)
    -- desLabel:setColor(G_PropertyColor26)
    -- desLabel:setFontSize(20)

    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)

        local tabStr = {}
        if base.harmonyversion == 1 then
            local rewardData = G_getShenHeAward(acGoodsproceVoApi.name)
            local reward = FormatItem(rewardData)[1]
            tabStr = {" ", getlocal("sh_activity_goodsproce_notice5"), " ", getlocal("sh_activity_goodsproce_notice4", {1, 2, 3}), " ", getlocal("sh_activity_goodsproce_notice3"), " ", getlocal("sh_activity_goodsproce_notice2", {reward.name, 2}), " ", getlocal("sh_activity_goodsproce_notice1", {reward.name}), " "}
        else
            tabStr = {" ", getlocal("activity_goodsproce_notice3"), " ", getlocal("activity_goodsproce_notice2"), " ", getlocal("activity_goodsproce_notice1"), " "}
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
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 215))-- - yPosOffset / 4))
    self.bgLayer:addChild(menuDesc)
    -------------------------------------------------------------------
    local function clickBoxHandler()
        G_showReward2(acVo.pool1, self.layerNum + 1, CCSizeMake(600, 650), true, getlocal("activity_goodsproce_award_title1"), "", nil, nil, getlocal("activity_goodsproce_award_title2"), acVo.pool2, getlocal("activity_goodsproce_award_title3"), acVo.pool3)
    end
    local boxSp = LuaCCSprite:createWithSpriteFrameName("acGoodsproce_reward_box.png", clickBoxHandler)
    boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    boxSp:setAnchorPoint(ccp(0.5, 0))
    boxSp:setPosition(G_VisibleSizeWidth - 77, G_VisibleSizeHeight - 355)
    self.bgLayer:addChild(boxSp, 1)
    boxSp:setScale(0.8)
    
    local awardLb = GetTTFLabelWrap(getlocal("activity_bzdh_award"), 20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    awardLb:setAnchorPoint(ccp(0.5, 1))
    -- awardLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(awardLb, 1)
    awardLb:setPosition(ccp(G_VisibleSizeWidth - 77, G_VisibleSizeHeight - 355))

    local function clickLogHandler()
        local function getReportLogCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                print_r(sData, "getReportLogCallback")
                if sData.data.report == nil or #sData.data.report == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_huoxianmingjiang_log_tip0"), 30)
                    do return end
                end

                local record = {}
                if sData.data.report then
                    for k, v in pairs(sData.data.report) do
                        if v[5] and v[5] == 1 then
                            if(base.harmonyversion == 1)then
                                desc = getlocal("sh_activity_goodsproce_primary", {v[5] * v[3]})-- .. "("..getlocal("activity_goodsproce_log", {v[4]}) .. ")"
                            else
                                desc = getlocal("activity_goodsproce_primary")-- .. "("..getlocal("activity_goodsproce_log", {v[4]}) .. ")"
                            end
                        elseif v[5] and v[5] == 2 then
                            if(base.harmonyversion == 1)then
                                desc = getlocal("sh_activity_goodsproce_one", {v[5] * v[3]})-- .. "("..getlocal("activity_goodsproce_log", {v[4]}) .. ")"
                            else
                                desc = getlocal("activity_goodsproce_one")-- .. "("..getlocal("activity_goodsproce_log", {v[4]}) .. ")"
                            end
                        else
                            if(base.harmonyversion == 1)then
                                desc = getlocal("sh_activity_goodsproce_multi", {v[5] * v[3]})-- .. "("..getlocal("activity_goodsproce_log", {v[4]}) .. ")"
                            else
                                desc = getlocal("activity_goodsproce_multi")-- .. "("..getlocal("activity_goodsproce_log", {v[4]}) .. ")"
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
        socketHelper:goodsproce_getReportLog(getReportLogCallback)
    end
    local logSp = LuaCCSprite:createWithSpriteFrameName("acCollect_history.png", clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    logSp:setScale(0.8)
    logSp:setAnchorPoint(ccp(0.5, 0))
    logSp:setPosition(G_VisibleSizeWidth - 77, G_VisibleSizeHeight - 770 - yPosOffset)
    self.bgLayer:addChild(logSp, 1)
    
    local logLb = GetTTFLabelWrap(getlocal("activity_bzdh_log"), 20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    logLb:setAnchorPoint(ccp(0.5, 1))
    -- logLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(logLb, 1)
    logLb:setPosition(ccp(G_VisibleSizeWidth - 77, G_VisibleSizeHeight - 770 - yPosOffset))

    -------------------------------------------------------------------
    local primaryGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    primaryGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(primaryGemsSp)
    primaryGemsSp:setPosition(ccp(110, G_VisibleSizeHeight - 850 - yPosOffset))
    
    local primaryCostLb = GetTTFLabel("", 22)
    primaryCostLb:setAnchorPoint(ccp(0, 0.5))
    primaryCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(primaryCostLb)
    primaryCostLb:setPosition(ccp(110, G_VisibleSizeHeight - 850 - yPosOffset))
    self.gemLbs[1] = primaryCostLb

    local function primaryCost()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function goodsproceLottery()
            local function goodsproceLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "goodsproceLotteryCallback")
                if ret == true then
                    acVo:updateSpecialData(sData.data.goodsproce)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.goodsproce.hReward then
                        local rd = FormatItem(sData.data.goodsproce.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    for k, v in pairs(sData.data.goodsproce.reward) do
                        local obj = FormatItem(v)[1]
                        table.insert(self.award, obj)
                        if obj.type == "h" then
                            heroVoApi:addSoul(obj.key, tonumber(obj.num))
                        else
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                    end

                    if(self.isMulti == false)then
                        playerVoApi:setGems(playerVoApi:getGems() - acVo.cost1[1])
                        acGoodsproceVoApi:daDian(1)
                    elseif(self.isMulti == true)then
                        playerVoApi:setGems(playerVoApi:getGems() - acVo.cost2[1])
                        acGoodsproceVoApi:daDian(2)
                    end
                    
                    local function callback(...)
                        local function closeCallback( ... )
                            G_showRewardTip(self.award, true)
                            self.award = {}
                        end
                        local getTb={}
                        for k,v in pairs(self.award) do
                            table.insert(getTb,{award=v})
                        end
                        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                        acMingjiangpeiyangSmallDialog:showSearchRewardsDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_chunjiepansheng_getReward"),getTb,nil,true,self.layerNum+1,closeCallback,true,false,nil,true)
                        
                        self.multiCostBtn:setEnabled(true)
                        self.oneCostBtn:setEnabled(true)
                        self.primaryCostBtn:setEnabled(true)
                        self:updateUI()
                    end

                    self:play(1, callback)
                end
            end
            local free = 0
            if(acGoodsproceVoApi:isFree() == true)then
                free = 1
            end
            socketHelper:goodsproce_lottery(free, self:getLotteryNum(), 1, goodsproceLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
            self.primaryCostBtn:setEnabled(false)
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
            goodsproceLottery()
        end

        local acVo = acGoodsproceVoApi:getAcVo()
        if acGoodsproceVoApi:isFree() == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_Gqlh_has_free"), 30)
            do return end
        end

        if self.isMulti == true and playerVo.gems < tonumber(acVo.cost2[1]) then
            local num = tonumber(acVo.cost2[1]) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost2[1]), playerVo.gems, num}), nil, self.layerNum + 1)
        elseif self.isMulti == false and playerVo.gems < tonumber(acVo.cost1[1]) then
            local num = tonumber(acVo.cost1[1]) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost1[1]), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end
    local primaryCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", primaryCost, 4, getlocal("activity_goodsproce_primary"), 22, 5)
    primaryCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    primaryCostBtn:setScale(0.9)
    self.primaryCostBtn = primaryCostBtn
    local primaryCostMenu = CCMenu:createWithItem(primaryCostBtn)
    primaryCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    primaryCostMenu:setPosition(ccp(110 + 10, G_VisibleSizeHeight - 900 - yPosOffset))
    self.bgLayer:addChild(primaryCostMenu)
    -------------------------------------------------------------------
    local oneGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(G_VisibleSizeWidth / 2 - 10, G_VisibleSizeHeight - 850 - yPosOffset))
    
    local oneCostLb = GetTTFLabel("", 22)
    oneCostLb:setAnchorPoint(ccp(0, 0.5))
    oneCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(oneCostLb)
    oneCostLb:setPosition(ccp(G_VisibleSizeWidth / 2 - 10, G_VisibleSizeHeight - 850 - yPosOffset))
    self.gemLbs[2] = oneCostLb

    local function oneCost()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function goodsproceLottery()
            local free = 0
            if(acGoodsproceVoApi:isFree() == true)then
                free = 1
            end
            local function goodsproceLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "goodsproceLotteryCallback")
                if ret == true then
                    acVo:updateSpecialData(sData.data.goodsproce)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.goodsproce.hReward then
                        local rd = FormatItem(sData.data.goodsproce.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    for k, v in pairs(sData.data.goodsproce.reward) do
                        local obj = FormatItem(v)[1]
                        table.insert(self.award, obj)
                        if obj.type == "h" then
                            heroVoApi:addSoul(obj.key, tonumber(obj.num))
                        else
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                    end
                    
                    if(free == 0 and self.isMulti == false)then
                        playerVoApi:setGems(playerVoApi:getGems() - acVo.cost1[2])
                        acGoodsproceVoApi:daDian(3)
                    elseif(free == 0 and self.isMulti == true)then
                        playerVoApi:setGems(playerVoApi:getGems() - acVo.cost2[2])
                        acGoodsproceVoApi:daDian(4)
                    end

                    local function callback(...)
                        local function closeCallback( ... )
                            G_showRewardTip(self.award, true)
                            self.award = {}
                        end

                        local getTb={}
                        for k,v in pairs(self.award) do
                            table.insert(getTb,{award=v})
                        end
                        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                        acMingjiangpeiyangSmallDialog:showSearchRewardsDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_chunjiepansheng_getReward"),getTb,nil,true,self.layerNum+1,closeCallback,true,false,nil,true)
                        
                        self.multiCostBtn:setEnabled(true)
                        self.oneCostBtn:setEnabled(true)
                        self.primaryCostBtn:setEnabled(true)
                        self:updateUI()
                    end

                    self:play(2, callback)
                end
            end
            socketHelper:goodsproce_lottery(free, self:getLotteryNum(), 2, goodsproceLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
            self.primaryCostBtn:setEnabled(false)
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
            goodsproceLottery()
        end

        local acVo = acGoodsproceVoApi:getAcVo()
        if acGoodsproceVoApi:isFree() == true and self.isMulti == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_Gqlh_has_free"), 30)
            do return end
        end

        if self.isMulti == false and playerVo.gems < tonumber(acVo.cost1[2]) and acGoodsproceVoApi:isFree() == false then
            local num = tonumber(acVo.cost1[2]) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost1[2]), playerVo.gems, num}), nil, self.layerNum + 1)
        elseif self.isMulti == true and playerVo.gems < tonumber(acVo.cost2[2]) and acGoodsproceVoApi:isFree() == false then
            local num = tonumber(acVo.cost2[2]) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost2[2]), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end
    local oneCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", oneCost, 6, getlocal("activity_goodsproce_one"), 22, 7)
    oneCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    oneCostBtn:setScale(0.9)
    self.oneCostBtn = oneCostBtn
    local oneCostMenu = CCMenu:createWithItem(oneCostBtn)
    oneCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    oneCostMenu:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 900 - yPosOffset))
    self.bgLayer:addChild(oneCostMenu)
    -------------------------------------------------------------------
    local tenGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(tenGemsSp)
    tenGemsSp:setPosition(ccp(530, G_VisibleSizeHeight - 850 - yPosOffset))
    
    local tenCostLb = GetTTFLabel("", 22)
    tenCostLb:setAnchorPoint(ccp(0, 0.5))
    tenCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(tenCostLb)
    tenCostLb:setPosition(ccp(530, G_VisibleSizeHeight - 850 - yPosOffset))
    self.gemLbs[3] = tenCostLb

    local function multiCost()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function goodsproceLottery()
            local function goodsproceLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "goodsproceLotteryCallback")
                if ret == true then
                    acVo:updateSpecialData(sData.data.goodsproce)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.goodsproce.hReward then
                        local rd = FormatItem(sData.data.goodsproce.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    for k, v in pairs(sData.data.goodsproce.reward) do
                        local obj = FormatItem(v)[1]
                        table.insert(self.award, obj)
                        if obj.type == "h" then
                            heroVoApi:addSoul(obj.key, tonumber(obj.num))
                        else
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                    end

                    if(self.isMulti == false)then
                        playerVoApi:setGems(playerVoApi:getGems() - acVo.cost1[3])
                        acGoodsproceVoApi:daDian(5)
                    elseif(self.isMulti == true)then
                        playerVoApi:setGems(playerVoApi:getGems() - acVo.cost2[3])
                        acGoodsproceVoApi:daDian(6)
                    end
                    
                    local function callback(...)
                        local function closeCallback( ... )
                            G_showRewardTip(self.award, true)
                            self.award = {}
                        end

                        local getTb={}
                        for k,v in pairs(self.award) do
                            table.insert(getTb,{award=v})
                        end
                        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                        acMingjiangpeiyangSmallDialog:showSearchRewardsDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_chunjiepansheng_getReward"),getTb,nil,true,self.layerNum+1,closeCallback,true,false,nil,true)
                        
                        self.multiCostBtn:setEnabled(true)
                        self.oneCostBtn:setEnabled(true)
                        self.primaryCostBtn:setEnabled(true)
                        self:updateUI()
                    end

                    self:play(3, callback)
                end
            end
            local free = 0
            if(acGoodsproceVoApi:isFree() == true)then
                free = 1
            end
            socketHelper:goodsproce_lottery(free, self:getLotteryNum(), 3, goodsproceLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
            self.primaryCostBtn:setEnabled(false)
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
            goodsproceLottery()
        end

        local acVo = acGoodsproceVoApi:getAcVo()
        if acGoodsproceVoApi:isFree() == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_Gqlh_has_free"), 30)
            do return end
        end

        if self.isMulti == true and playerVo.gems < tonumber(acVo.cost2[3]) then
            local num = tonumber(acVo.cost2[3]) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost2[3]), playerVo.gems, num}), nil, self.layerNum + 1)
        elseif self.isMulti == false and playerVo.gems < tonumber(acVo.cost1[3]) then
            local num = tonumber(acVo.cost1[3]) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost1[3]), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end
    local multiCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", multiCost, 8, getlocal("activity_goodsproce_multi"), 22, 9)
    multiCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    multiCostBtn:setScale(0.9)
    self.multiCostBtn = multiCostBtn
    local multiCostMenu = CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    multiCostMenu:setPosition(ccp(530 + 10, G_VisibleSizeHeight - 900 - yPosOffset))
    self.bgLayer:addChild(multiCostMenu)
    -------------------------------------------------------------------
    local colors = {G_PropertyColor18, G_PropertyColor19, G_PropertyColor20, G_PropertyColor21}
    for k, v in pairs(acVo.scoreItem) do
        local scoreLb = GetTTFLabel(getlocal("activity_" .. v .. "_name") .. ":"..acVo[v], 22)
        scoreLb:setAnchorPoint(ccp(0, 0.5))
        scoreLb:setColor(colors[tonumber(string.sub(v, string.len(v)))])
        self.bgLayer:addChild(scoreLb)
        scoreLb:setPosition(ccp(25, G_VisibleSizeHeight - 295 - (k - 1) * 30))
        self.scoreLb[k] = scoreLb
    end
    -------------------------------------------------------------------
    local checkSp = CCSprite:createWithSpriteFrameName("acGoodsproce_check.png")
    checkSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(checkSp, 1)
    checkSp:setPosition(ccp(80, G_VisibleSizeHeight - 755 - yPosOffset))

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
    checkUnSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(checkUnSp)
    checkUnSp:setPosition(ccp(80, G_VisibleSizeHeight - 755 - yPosOffset))
    checkUnSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)

    if(self.isMulti == true)then
        checkSp:setVisible(true)
    else
        checkSp:setVisible(false)
    end

    local modeLb = GetTTFLabel(getlocal("activity_goodsproce_mode_name"), 20)
    modeLb:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(modeLb)
    modeLb:setPosition(ccp(80 + 8, G_VisibleSizeHeight - 755 - yPosOffset))
    -------------------------------------------------------------------

    -- local boxSp1 = CCSprite:createWithSpriteFrameName("acGoodsproce_box1.png")
    -- boxSp1:setAnchorPoint(ccp(0.5, 1))
    -- self.bgLayer:addChild(boxSp1, -1)
    -- boxSp1:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 506 - yPosOffset / 2))

    local armShadowSp1 = CCSprite:createWithSpriteFrameName("acGoodsproce_arm_shadow.png")
    armShadowSp1:setAnchorPoint(ccp(1, 0))
    self.bgLayer:addChild(armShadowSp1, -1)
    armShadowSp1:setPosition(ccp(120, G_VisibleSizeHeight - 630 - yPosOffset / 2))
    self.armShadowSp1 = armShadowSp1

    local armSp1 = CCSprite:createWithSpriteFrameName("acGoodsproce_arm.png")
    armSp1:setAnchorPoint(ccp(1, 0))
    self.bgLayer:addChild(armSp1, -1)
    armSp1:setPosition(ccp(120, G_VisibleSizeHeight - 530 - yPosOffset / 2))
    self.armSp1 = armSp1
    
    local armShadowSp2 = CCSprite:createWithSpriteFrameName("acGoodsproce_arm_shadow.png")
    armShadowSp2:setAnchorPoint(ccp(0, 0))
    self.bgLayer:addChild(armShadowSp2, -1)
    armShadowSp2:setFlipX(true)
    armShadowSp2:setPosition(ccp(G_VisibleSizeWidth - 120, G_VisibleSizeHeight - 630 - yPosOffset / 2))
    self.armShadowSp2 = armShadowSp2
    
    local armSp2 = CCSprite:createWithSpriteFrameName("acGoodsproce_arm.png")
    armSp2:setAnchorPoint(ccp(0, 0))
    self.bgLayer:addChild(armSp2, -1)
    armSp2:setFlipX(true)
    armSp2:setPosition(ccp(G_VisibleSizeWidth - 120, G_VisibleSizeHeight - 530 - yPosOffset / 2))
    self.armSp2 = armSp2

    local mask1 = CCSprite:createWithSpriteFrameName("acGoodsproce_mask.png")
    mask1:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(mask1, 2)
    mask1:setPosition(ccp(0, G_VisibleSizeHeight/2))
    mask1:setScaleY(500/mask1:getContentSize().height)

    local mask2 = CCSprite:createWithSpriteFrameName("acGoodsproce_mask.png")
    mask2:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(mask2, 2)
    mask2:setPosition(ccp(G_VisibleSizeWidth, G_VisibleSizeHeight/2))
    mask2:setScaleY(500/mask2:getContentSize().height)
    
    -------------------------------------------------------------------
    if base.harmonyversion == 1 then
        local rewardData = G_getShenHeAward(acGoodsproceVoApi.name)
        local reward = FormatItem(rewardData)[1]
        print_r(FormatItem(rewardData))

        -- local shenHeBg=CCSprite:createWithSpriteFrameName("acGqlh_descBg.png")
        -- shenHeBg:setAnchorPoint(ccp(0.5,0.5))
        -- self.bgLayer:addChild(shenHeBg)
        -- shenHeBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-930-yPosOffset))
        -- shenHeBg:setScaleX(300/shenHeBg:getContentSize().width)
        -- shenHeBg:setScaleY(30/shenHeBg:getContentSize().height)

        local shenHeLb = GetTTFLabelWrap(getlocal("sh_activity_goodsproce_shenHeDesc", {reward.name}), 18, CCSize(640, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        shenHeLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 955 - yPosOffset + 13))
        -- shenHeLb:setColor(ccc3(112,148,163))

        -- local btnOne = tolua.cast(self.bgLayer:getChildByTag(6),"CCMenuItemSprite")
        local btnLbOne = tolua.cast(self.oneCostBtn:getChildByTag(7), "CCLabelTTF")
        btnLbOne:setString(getlocal("sh_activity_goodsproce_one", {2}))

        -- local btnMulti = tolua.cast(self.bgLayer:getChildByTag(8),"CCMenuItemSprite")
        local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9), "CCLabelTTF")
        btnLbMulti:setString(getlocal("sh_activity_goodsproce_multi", {3}))

        local btnLbPrimary = tolua.cast(self.primaryCostBtn:getChildByTag(5), "CCLabelTTF")
        btnLbPrimary:setString(getlocal("sh_activity_goodsproce_primary", {1}))

        primaryGemsSp:setPositionY(primaryGemsSp:getPositionY() + 8)
        primaryCostLb:setPositionY(primaryCostLb:getPositionY() + 8)
        oneGemsSp:setPositionY(oneGemsSp:getPositionY() + 8)
        oneCostLb:setPositionY(oneCostLb:getPositionY() + 8)
        tenGemsSp:setPositionY(tenGemsSp:getPositionY() + 8)
        tenCostLb:setPositionY(tenCostLb:getPositionY() + 8)
        primaryCostMenu:setPositionY(primaryCostMenu:getPositionY() + 13)
        oneCostMenu:setPositionY(oneCostMenu:getPositionY() + 13)
        multiCostBtn:setPositionY(multiCostBtn:getPositionY() + 13)
    end
    
    self:updateUI()
end

function acGoodsproceTab1:play(boxType, callback)
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    if(self.box)then
        self.box:removeFromParentAndCleanup(true)
    end

    -- 机械臂移动
    self.armSp1:runAction(CCMoveTo:create(0.6, ccp(150, G_VisibleSizeHeight - 610 - yPosOffset / 2)))
    self.armShadowSp1:runAction(CCMoveTo:create(0.6, ccp(150, G_VisibleSizeHeight - 630 - yPosOffset / 2)))
    self.armSp2:runAction(CCMoveTo:create(0.6, ccp(G_VisibleSizeWidth - 150, G_VisibleSizeHeight - 610 - yPosOffset / 2)))
    self.armShadowSp2:runAction(CCMoveTo:create(0.6, ccp(G_VisibleSizeWidth - 150, G_VisibleSizeHeight - 630 - yPosOffset / 2)))

    -------------------------------------------------------------------
    -- 光点
    local armLightSp1 = CCSprite:createWithSpriteFrameName("acGoodsproce_arm_light.png")
    armLightSp1:setAnchorPoint(ccp(1, 0))
    self.bgLayer:addChild(armLightSp1, -1)
    armLightSp1:setPosition(ccp(180 - 47, G_VisibleSizeHeight - 528 - yPosOffset / 2))
    armLightSp1:setOpacity(0)
    armLightSp1:setTag(10001)

    local function playCallback()
        armLightSp1:removeFromParentAndCleanup(true)
    end
    local acArr = CCArray:create()
    local delay = CCDelayTime:create(0.6)
    acArr:addObject(delay)
    local fade = CCFadeIn:create(0.5)
    acArr:addObject(fade)
    local fadeOut = CCFadeOut:create(0.3)
    acArr:addObject(fadeOut)
    local callFunc2 = CCCallFuncN:create(playCallback)
    acArr:addObject(callFunc2)
    local seq = CCSequence:create(acArr)
    armLightSp1:runAction(seq)

    local armLightSp2 = CCSprite:createWithSpriteFrameName("acGoodsproce_arm_light.png")
    armLightSp2:setAnchorPoint(ccp(0, 0))
    self.bgLayer:addChild(armLightSp2, -1)
    armLightSp2:setFlipX(true)
    armLightSp2:setPosition(ccp(G_VisibleSizeWidth - 180 + 47, G_VisibleSizeHeight - 528 - yPosOffset / 2))
    armLightSp2:setOpacity(0)
    armLightSp2:setTag(10002)

    local function playCallback()
        armLightSp2:removeFromParentAndCleanup(true)
    end
    local acArr = CCArray:create()
    local delay = CCDelayTime:create(0.6)
    acArr:addObject(delay)
    local fade = CCFadeIn:create(0.5)
    acArr:addObject(fade)
    local fadeOut = CCFadeOut:create(0.3)
    acArr:addObject(fadeOut)
    local callFunc2 = CCCallFuncN:create(playCallback)
    acArr:addObject(callFunc2)
    local seq = CCSequence:create(acArr)
    armLightSp2:runAction(seq)

    -------------------------------------------------------------------
    -- 激光左
    local frameInterval = 0.03
    local frameNum = 54

    local sp = CCSprite:createWithSpriteFrameName("acGoodsproce_light1.png")
    sp:setAnchorPoint(ccp(0.5, 0.5))
    sp:setPosition(ccp(180 - 20, G_VisibleSizeHeight - 585 - yPosOffset / 2))
    self.bgLayer:addChild(sp, 1)
    sp:setFlipX(true)
    sp:setTag(10003)

    local rewardArr = CCArray:create()
    for kk = 1, frameNum do
        local nameStr = "acGoodsproce_light"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        rewardArr:addObject(frame)
    end
    local animation = CCAnimation:createWithSpriteFrames(rewardArr)
    animation:setDelayPerUnit(frameInterval)
    local animate2 = CCAnimate:create(animation)
    -- local repeatForever=CCRepeatForever:create(animate2)
    -- sp:runAction(repeatForever)
    -- sp:runAction(animate2)

    local function playCallback()
        sp:removeFromParentAndCleanup(true)
    end
    local acArr = CCArray:create()
    local delay = CCDelayTime:create(0.6)
    acArr:addObject(delay)
    acArr:addObject(animate2)
    local callFunc2 = CCCallFuncN:create(playCallback)
    acArr:addObject(callFunc2)
    local seq = CCSequence:create(acArr)
    sp:runAction(seq)

    -------------------------------------------------------------------
    -- 激光右
    local sp = CCSprite:createWithSpriteFrameName("acGoodsproce_light1.png")
    sp:setAnchorPoint(ccp(0.5, 0.5))
    sp:setPosition(ccp(G_VisibleSizeWidth - 180 + 20, G_VisibleSizeHeight - 585 - yPosOffset / 2))
    self.bgLayer:addChild(sp, 1)
    sp:setTag(10004)

    local rewardArr = CCArray:create()
    for kk = 1, frameNum do
        local nameStr = "acGoodsproce_light"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        rewardArr:addObject(frame)
    end
    local animation = CCAnimation:createWithSpriteFrames(rewardArr)
    animation:setDelayPerUnit(frameInterval)
    local animate2 = CCAnimate:create(animation)
    -- local repeatForever=CCRepeatForever:create(animate2)
    -- sp:runAction(repeatForever)
    -- sp:runAction(animate2)

    local function playCallback()
        sp:removeFromParentAndCleanup(true)
    end
    local acArr = CCArray:create()
    local delay = CCDelayTime:create(0.6)
    acArr:addObject(delay)
    acArr:addObject(animate2)
    local callFunc2 = CCCallFuncN:create(playCallback)
    acArr:addObject(callFunc2)
    local seq = CCSequence:create(acArr)
    sp:runAction(seq)

    -------------------------------------------------------------------
    -- 方框
    local frameInterval = 0.1
    local frameNum = 22

    local sp = CCSprite:createWithSpriteFrameName("acGoodsproce_frame1.png")
    sp:setAnchorPoint(ccp(0.5, 0.5))
    sp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 506 - 70 - yPosOffset / 2))
    self.bgLayer:addChild(sp, 1)
    sp:setTag(10005)

    local rewardArr = CCArray:create()
    for kk = 1, frameNum do
        local nameStr = "acGoodsproce_frame"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        rewardArr:addObject(frame)
    end
    local animation = CCAnimation:createWithSpriteFrames(rewardArr)
    animation:setDelayPerUnit(frameInterval)
    local animate2 = CCAnimate:create(animation)
    -- local repeatForever=CCRepeatForever:create(animate2)
    -- sp:runAction(repeatForever)
    -- sp:runAction(animate2)

    local function playCallback()
        sp:removeFromParentAndCleanup(true)
    end
    local acArr = CCArray:create()
    local delay = CCDelayTime:create(0.6 + 0.1)
    acArr:addObject(delay)
    acArr:addObject(animate2)
    local callFunc2 = CCCallFuncN:create(playCallback)
    acArr:addObject(callFunc2)
    local seq = CCSequence:create(acArr)
    sp:runAction(seq)

    -------------------------------------------------------------------
    -- 箱子
    local box = CCSprite:createWithSpriteFrameName("acGoodsproce_box".. boxType ..".png")
    box:setAnchorPoint(ccp(0.5, 0.5))
    box:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 506 - 70 - yPosOffset / 2))
    self.bgLayer:addChild(box, 1)
    box:setOpacity(0)
    self.box = box

    local function playCallback()
        self.armShadowSp1:runAction(CCMoveTo:create(0.6, ccp(120, G_VisibleSizeHeight - 630 - yPosOffset / 2)))
        self.armSp1:runAction(CCMoveTo:create(0.6, ccp(120, G_VisibleSizeHeight - 530 - yPosOffset / 2)))
        self.armShadowSp2:runAction(CCMoveTo:create(0.6, ccp(G_VisibleSizeWidth - 120, G_VisibleSizeHeight - 630 - yPosOffset / 2)))
        self.armSp2:runAction(CCMoveTo:create(0.6, ccp(G_VisibleSizeWidth - 120, G_VisibleSizeHeight - 530 - yPosOffset / 2)))

        if(callback)then
            callback()
        end
    end
    local acArr = CCArray:create()
    local delay = CCDelayTime:create(0.6 + 0.1)
    acArr:addObject(delay)
    local fade = CCFadeIn:create(frameInterval * frameNum)
    acArr:addObject(fade)
    local callFunc2 = CCCallFuncN:create(playCallback)
    acArr:addObject(callFunc2)
    local seq = CCSequence:create(acArr)
    box:runAction(seq)
end

function acGoodsproceTab1:getLotteryNum()
    if(self.isMulti == true)then
        return 10
    else
        return 1
    end
end

function acGoodsproceTab1:updateUI()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local acVo = acGoodsproceVoApi:getAcVo()

    for k, v in pairs(acVo.scoreItem) do
        self.scoreLb[k]:setString(getlocal("activity_" .. v .. "_name") .. ": "..acVo[v])
    end

    local btnLbPrimary = tolua.cast(self.primaryCostBtn:getChildByTag(5), "CCLabelTTF")
    local btnLbOne = tolua.cast(self.oneCostBtn:getChildByTag(7), "CCLabelTTF")
    local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9), "CCLabelTTF")
    local shStr = ""
    if(base.harmonyversion == 1)then
        shStr = "sh_"
    end
    for k = 1, 3 do
        local gems = 0
        if(self.isMulti == true)then
            self.gemLbs[k]:setString(acVo.cost2[k])
            gems = acVo.cost2[k]

            btnLbOne:setString(getlocal(shStr.."activity_goodsproce_one", {2 * 10}))
            btnLbMulti:setString(getlocal(shStr.."activity_goodsproce_multi", {3 * 10}))
            btnLbPrimary:setString(getlocal(shStr.."activity_goodsproce_primary", {1 * 10}))
        else
            self.gemLbs[k]:setString(acVo.cost1[k])
            gems = acVo.cost1[k]

            btnLbOne:setString(getlocal(shStr.."activity_goodsproce_one", {2}))
            btnLbMulti:setString(getlocal(shStr.."activity_goodsproce_multi", {3}))
            btnLbPrimary:setString(getlocal(shStr.."activity_goodsproce_primary", {1}))
        end

        if(playerVoApi:getGems() < gems)then
            self.gemLbs[k]:setColor(G_notOwnedColor)
        else
            self.gemLbs[k]:setColor(G_ownedColor)
        end
    end

    if(acGoodsproceVoApi:isFree() == true and self.isMulti == false)then
        self.gemLbs[2]:setString(getlocal("daily_lotto_tip_2"))
        self.gemLbs[2]:setColor(G_ownedColor)
    end
end

function acGoodsproceTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
