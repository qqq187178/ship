acSdrlTab2 = commonDialog:new()

function acSdrlTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.gboxSp = {}
    self.boxSp = {}
    self.boxSign = {}
    self.lightSp = {}
    self.lightSp1 = {}
    
    self.cardTodays = {}
    self.cardFinishs = {}
    self.cardLights = {}
    
    return nc
end

function acSdrlTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acSdrlTab2:initTableView()
    local acVo = acSdrlVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bg = CCSprite:create("public/acSdrl_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5, 1))
    bg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 170)--- yPosOffset / 2)-- - yPosOffset / 2)
    bg:setScaleY((G_VisibleSizeHeight - 170 - 10) / bg:getContentSize().height)
    self.bgLayer:addChild(bg)
    -- bg:setOpacity(150)
    
    local acVo = acSdrlVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, 18)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 170 - 10))
    self.bgLayer:addChild(messageLabel)
    messageLabel:setColor(G_PropertyColor23)
    
    local snowLeftSp = CCSprite:createWithSpriteFrameName("acSdrl_snow.png")
    snowLeftSp:setAnchorPoint(ccp(0.5, 0.5))
    snowLeftSp:setPosition(ccp(G_VisibleSizeWidth / 2 - messageLabel:getContentSize().width / 2 - snowLeftSp:getContentSize().width / 2, G_VisibleSizeHeight - 170 - 10))
    self.bgLayer:addChild(snowLeftSp)
    
    local snowRightSp = CCSprite:createWithSpriteFrameName("acSdrl_snow.png")
    snowRightSp:setAnchorPoint(ccp(0.5, 0.5))
    snowRightSp:setPosition(ccp(G_VisibleSizeWidth / 2 + messageLabel:getContentSize().width / 2 + snowLeftSp:getContentSize().width / 2, G_VisibleSizeHeight - 170 - 10))
    self.bgLayer:addChild(snowRightSp)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(515, 50), getlocal("activity_sdrl_tab2_desc"), 18, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(65, G_VisibleSizeHeight - 235 - 10))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        local sd = smallDialog:new()
        local tabStr = {" ", getlocal("activity_sdrl_tab2_notice3", {}), " ", getlocal("activity_sdrl_tab2_notice2"), " ", getlocal("activity_sdrl_tab2_notice1"), " "}
        local dialogLayer = sd:init("TankInforPanel.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 25, nil, nil, nil, true)
        sceneGame:addChild(dialogLayer, self.layerNum + 1)
        dialogLayer:setPosition(ccp(0, 0))
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 29, G_VisibleSizeHeight - 186 - 10))
    self.bgLayer:addChild(menuDesc, 1)
    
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
                        if v[2] then
                            desc = getlocal("activity_zjbjd_bottom_btn_txt", {v[2]})
                        end
                        reward = {}
                        for m, n in pairs(v[3]) do
                            for kk,vv in pairs(FormatItem(n)) do
                                table.insert(reward, vv)
                            end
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
        socketHelper:sdrl_getReportLog(getReportLogCallback)
    end
    local logSp = LuaCCSprite:createWithSpriteFrameName("acSdrl_log_btn1.png", clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    logSp:setScale(45 / logSp:getContentSize().width)
    logSp:setAnchorPoint(ccp(0, 1))
    logSp:setPosition(9, G_VisibleSizeHeight - 163 - 10)
    self.bgLayer:addChild(logSp, 1)
    
    ------------------------------------------------------------------------
    
    local processTitleBg = CCSprite:createWithSpriteFrameName("acSdrl_text_bg.png");
    processTitleBg:setAnchorPoint(ccp(0, 1))
    processTitleBg:setPosition(ccp(0, G_VisibleSizeHeight - 240 - 10 - yPosOffset / 4))
    self.bgLayer:addChild(processTitleBg)
    
    local titleLb = GetTTFLabel(getlocal("activity_sdrl_tab2_process_title", {}), 18)
    titleLb:setAnchorPoint(ccp(0, 0.5))
    titleLb:setPosition(ccp(10, G_VisibleSizeHeight - 255 - 10 - yPosOffset / 4))
    self.bgLayer:addChild(titleLb, 2)
    titleLb:setColor(G_PropertyColor23)
    self.titleLb = titleLb
    
    local posY = G_VisibleSizeHeight - 307 - 10 - yPosOffset / 4
    local function boxClickHandler(object, name, tag)
        local acVo = acSdrlVoApi:getAcVo()
        
        local function getBoxReward()
            local function sdrlRewardCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "sdrl_box")
                if ret == true then
                    acVo:updateSpecialData(sData.data.sdrl)
                    FormatItem2(sData.data.sdrl.reward, true, true)
                    acSdrlVoApi:daDian(6 + (tag - 1000) - 1, 1)
                    self:updateUI()
                end
            end
            socketHelper:sdrl_box(tag - 1000, sdrlRewardCallback)
        end
        
        if(acVo.boxs[tag - 1000] ~= 2 and acVo.c >= acVo.scheduleReward[tag - 1000].needNum)then
            G_showReward(acVo.scheduleReward[tag - 1000].r, self.layerNum + 1, CCSizeMake(600, 550), _, getlocal("activity_sdrl_tab2_reward_title"), getlocal("alliance_rewardlist_pro"), getlocal("ac_Gqlh_reward_title"), getBoxReward)
        else
            G_showReward(acVo.scheduleReward[tag - 1000].r, self.layerNum + 1, CCSizeMake(600, 550), _, getlocal("activity_sdrl_tab2_reward_title"), getlocal("alliance_rewardlist_pro"))
        end
    end
    
    AddProgramTimer(self.bgLayer, ccp(G_VisibleSizeWidth / 2 - 80, posY), 401, 402, "", "acGsgc_bar1.png", "acGsgc_bar2.png", 403)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(401), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(402), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(403), "CCProgressTimer")
    -- timerSprite:setPercentage(50 / 100 * 100)
    
    -- local borderWidth = 90
    for i = 1, #acVo.scheduleReward do
        local posX = 20 + acVo.scheduleReward[i].needNum / acVo.scheduleReward[#acVo.scheduleReward].needNum * (640 - 20 - 180)
        -- local posX = borderWidth + (640 - borderWidth * 2) / #acVo.scheduleReward * i + 20
        
        local gboxSp = LuaCCSprite:createWithSpriteFrameName("acSdrl_box" .. i .. ".png", boxClickHandler)
        gboxSp:setPosition(ccp(posX, posY + 10))
        gboxSp:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(gboxSp, 20)
        -- gboxSp:setScale(64 / gboxSp:getContentSize().width)
        self.gboxSp[i] = gboxSp
        gboxSp:setTag(1000 + i)
        gboxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        
        local boxSign = CCSprite:createWithSpriteFrameName("acGqlh_sign.png")
        boxSign:setAnchorPoint(ccp(1, 0))
        boxSign:setPosition(ccp(posX + gboxSp:getContentSize().width / 3, posY - gboxSp:getContentSize().height / 3))
        self.bgLayer:addChild(boxSign, 40)
        boxSign:setVisible(false)
        self.boxSign[i] = boxSign
        
        local numLb = GetTTFLabel(acVo.scheduleReward[i].needNum, 18)
        numLb:setAnchorPoint(ccp(0.5, 0.5))
        numLb:setPosition(ccp(posX, posY - 30))
        self.bgLayer:addChild(numLb, 40)
        
        --可领取特效
        local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        lightSp:setAnchorPoint(ccp(0.5, 0.5))
        lightSp:setPosition(ccp(posX, posY + 10))
        self.bgLayer:addChild(lightSp, 1)
        -- 缩放
        local lightScale = gboxSp:getContentSize().width / lightSp:getContentSize().width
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
        lightSp1:setScale(gboxSp:getContentSize().width / lightSp1:getContentSize().width)
        local acRotate1 = CCRotateBy:create(1, -90)
        local acForever1 = CCRepeatForever:create(acRotate1)
        lightSp1:runAction(acForever1)
        lightSp1:setVisible(false)
        self.lightSp1[i] = lightSp1
    end
    
    local t = {name = getlocal(propCfg[acVo.needItem].name), desc = propCfg[acVo.needItem].description, pic = propCfg[acVo.needItem].icon, iconBg = propCfg[acVo.needItem].iconBg}
    
    local oneGemsSp = G_getItemIcon(t, 30, true, self.layerNum)
    oneGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(G_VisibleSizeWidth - 68, G_VisibleSizeHeight - 263 - 10 - yPosOffset / 4))
    
    local signMoneyLb = GetTTFLabel(acVo.supplement[acVo.v + 1], 22)
    signMoneyLb:setAnchorPoint(ccp(0, 0.5))
    signMoneyLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(signMoneyLb)
    signMoneyLb:setPosition(ccp(G_VisibleSizeWidth - 68, G_VisibleSizeHeight - 263 - 10 - yPosOffset / 4))
    self.signMoneyLb = signMoneyLb
    
    local function btnCallback(...)
        PlayEffect(audioCfg.mouseClick)

        if bagVoApi:getItemNumId(tonumber(RemoveFirstChar(acVo.needItem))) < acVo.supplement[acVo.v + 1] then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("notenoughprop"), 30)
            do return end
        end
        
        local function onConfirm(...)
            local function getRewardCallback(fn, serverdata)
                local ret, sData = base:checkServerData(serverdata)
                print_r(sData, "sdrl_bsign")
                if ret == true then
                    -- playerVoApi:setGems(playerVoApi:getGems() - acVo.supplement[acVo.v + 1])
                    bagVoApi:useItemNumId(tonumber(RemoveFirstChar(acVo.needItem)), acVo.supplement[acVo.v + 1])
                    acVo:updateSpecialData(sData.data.sdrl)
                    -- FormatItem2(sData.data.sdrl.reward, true, true)
                    acSdrlVoApi:daDian(4)
                    self:updateUI()
                end
            end
            socketHelper:sdrl_bsign(getRewardCallback)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), onConfirm, getlocal("dialog_title_prompt"), getlocal("activity_sdrl_tab2_sign_confirm", {acVo.supplement[acVo.v + 1]}), nil, self.layerNum + 1)
    end
    local btnItem = GetButtonItem("acSdrl_btn1.png", "acSdrl_btn2.png", "acSdrl_btn1.png", btnCallback, nil, getlocal("addSignBtn"), G_getLS(22, 16))
    -- btnItem:setScaleX(110 / btnItem:getContentSize().width)
    -- btnItem:setScaleY(44 / btnItem:getContentSize().height)
    self.bsignBtn = btnItem
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(G_VisibleSizeWidth - 68, G_VisibleSizeHeight - 306 - 10 - yPosOffset / 4))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(btnMenu)
    -------------------------------------------------------------------
    local coinLb = GetTTFLabel(getlocal("propOwned"), 22)
    coinLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(coinLb, 1)
    coinLb:setPosition(ccp(G_VisibleSizeWidth / 2 + 15, G_VisibleSizeHeight - 823 - 10 - yPosOffset * 0.9))
    self.coinLb = coinLb
    
    local coinSp, coinScale = G_getItemIcon(t, 30, true, self.layerNum)
    coinSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(coinSp, 1)
    coinSp:setPosition(ccp(coinLb:getPositionX() - coinLb:getContentSize().width / 2, G_VisibleSizeHeight - 823 - 10 - yPosOffset * 0.9))
    self.coinSp = coinSp
    
    local coinBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("acSdrl_coin_bg.png", CCRect(10, 10, 27, 27), function () end)
    coinBgSp:setContentSize(CCSizeMake(coinLb:getContentSize().width + 30 + 45 * 2, coinLb:getContentSize().height + 15 * 2))
    coinBgSp:setPosition(ccp(coinLb:getPositionX(), G_VisibleSizeHeight - 823 - 10 - yPosOffset * 0.9))
    self.bgLayer:addChild(coinBgSp)
    self.coinBgSp = coinBgSp
    
    local boxLeftLb = GetTTFLabel(getlocal("activity_sdrl_tab2_left"), G_t15)
    boxLeftLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(boxLeftLb, 1)
    boxLeftLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 823 - 10 - (coinLb:getContentSize().height / 2 + 15) - boxLeftLb:getContentSize().height / 2 - yPosOffset * 0.9))
    self.boxLeftLb = boxLeftLb
    -------------------------------------------------------------------
    local oneGemsSp = G_getItemIcon(t, 30, true, self.layerNum)
    oneGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(G_VisibleSizeWidth / 2 - 225, G_VisibleSizeHeight - 860 - yPosOffset))
    -- oneGemsSp:setScale(40 / oneGemsSp:getContentSize().width)
    
    local oneCostLb = GetTTFLabel(acVo.calendarCost, 22)
    oneCostLb:setAnchorPoint(ccp(0, 0.5))
    oneCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(oneCostLb)
    oneCostLb:setPosition(ccp(G_VisibleSizeWidth / 2 - 225, G_VisibleSizeHeight - 860 - yPosOffset))
    
    local function btnCallback(...)
        PlayEffect(audioCfg.mouseClick)
        
        local todayIdx = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st)) / 86400) + 1
        if(acVo.exc[todayIdx]==nil or acVo.limitNum - acVo.exc[todayIdx] < 1)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_sdrl_tab2_left_notice"), 30)
            do return end
        end

        if bagVoApi:getItemNumId(tonumber(RemoveFirstChar(acVo.needItem))) < acVo.calendarCost then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("notenoughprop"), 30)
            do return end
        end
        
        local function getRewardCallback(fn, serverdata)
            local ret, sData = base:checkServerData(serverdata)
            print_r(sData, "sdrl_exchange")
            if ret == true then
                bagVoApi:useItemNumId(tonumber(RemoveFirstChar(acVo.needItem)), acVo.calendarCost)
                acVo:updateSpecialData(sData.data.sdrl)
                FormatItem2(sData.data.sdrl.reward, true, true)
                acSdrlVoApi:daDian(5, 1)
                self:updateUI()
            end
        end
        socketHelper:sdrl_exchange(1, getRewardCallback)
    end
    local btnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", btnCallback, nil, getlocal("activity_zjbjd_bottom_btn_txt", {1}), G_t8)
    btnItem:setScaleX(150 / btnItem:getContentSize().width)
    btnItem:setScaleY(66 / btnItem:getContentSize().height)
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(G_VisibleSizeWidth / 2 - 225, G_VisibleSizeHeight - 908 - yPosOffset))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(btnMenu)
    
    local oneGemsSp1 = G_getItemIcon(t, 30, true, self.layerNum)
    oneGemsSp1:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(oneGemsSp1)
    oneGemsSp1:setPosition(ccp(G_VisibleSizeWidth / 2 + 225, G_VisibleSizeHeight - 860 - yPosOffset))
    oneGemsSp1:setScale(40 / oneGemsSp1:getContentSize().width)
    
    local oneCostLb1 = GetTTFLabel(acVo.conNum * acVo.calendarCost, 22)
    oneCostLb1:setAnchorPoint(ccp(0, 0.5))
    oneCostLb1:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(oneCostLb1)
    oneCostLb1:setPosition(ccp(G_VisibleSizeWidth / 2 + 225, G_VisibleSizeHeight - 860 - yPosOffset))
    
    local function btnCallback(...)
        PlayEffect(audioCfg.mouseClick)
        
        local todayIdx = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st)) / 86400) + 1
        if(acVo.exc[todayIdx]==nil or acVo.limitNum - acVo.exc[todayIdx] < acVo.conNum)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_sdrl_tab2_left_notice"), 30)
            do return end
        end

        if bagVoApi:getItemNumId(tonumber(RemoveFirstChar(acVo.needItem))) < acVo.conNum * acVo.calendarCost then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("notenoughprop"), 30)
            do return end
        end
        
        local function getRewardCallback(fn, serverdata)
            local ret, sData = base:checkServerData(serverdata)
            print_r(sData, "sdrl_exchange")
            if ret == true then
                bagVoApi:useItemNumId(tonumber(RemoveFirstChar(acVo.needItem)), acVo.conNum * acVo.calendarCost)
                acVo:updateSpecialData(sData.data.sdrl)
                FormatItem2(sData.data.sdrl.reward, true, true)
                acSdrlVoApi:daDian(5, acVo.conNum)
                self:updateUI()
            end
        end
        socketHelper:sdrl_exchange(acVo.conNum, getRewardCallback)
    end
    local btnItem1 = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", btnCallback, nil, getlocal("activity_zjbjd_bottom_btn_txt", {acVo.conNum}), G_t8)
    btnItem1:setScaleX(150 / btnItem1:getContentSize().width)
    btnItem1:setScaleY(66 / btnItem1:getContentSize().height)
    local btnMenu1 = CCMenu:createWithItem(btnItem1);
    btnMenu1:setPosition(ccp(G_VisibleSizeWidth / 2 + 225, G_VisibleSizeHeight - 908 - yPosOffset))
    btnMenu1:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(btnMenu1)
    -------------------------------------------------------------------
    local function calendarClickHandler(object, name, tag)
        local acVo = acSdrlVoApi:getAcVo()
        if(acVo.calendarReward[tag - 10000])then
            G_showReward(acVo.calendarReward[tag - 10000].r, self.layerNum + 1, CCSizeMake(600, 550), _, getlocal("activity_sdrl_tab2_calendar_title", {tag - 10000}), getlocal("activity_sdrl_tab2_calendar_desc"))
        end
    end
    
    local centerPos = {G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 590 - 10 - yPosOffset / 2}
    local frameSp = CCSprite:createWithSpriteFrameName("acSdrl_frame.png")
    frameSp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(frameSp, 2)
    frameSp:setPosition(ccp(centerPos[1], centerPos[2]))
    
    local curIdx = 1
    local startPosX = 20
    local IntervalX = 151
    local startPosY = G_VisibleSizeHeight - 385 - 12 - yPosOffset / 2
    local IntervalY = 189
    for i = 1, 2 do
        for j = 1, 4 do
            local card = LuaCCSprite:createWithSpriteFrameName("acSdrl_pic" .. curIdx .. ".png", calendarClickHandler)
            card:setAnchorPoint(ccp(0, 1))
            self.bgLayer:addChild(card)
            card:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
            card:setTag(10000 + curIdx)
            card:setPosition(ccp(startPosX + (j - 1) * IntervalX, startPosY - (i - 1) * IntervalY))
            
            local cardToday = CCSprite:createWithSpriteFrameName("acSdrl_today_pic" .. curIdx .. ".png")
            cardToday:setAnchorPoint(ccp(0, 1))
            self.bgLayer:addChild(cardToday)
            cardToday:setPosition(ccp(startPosX + (j - 1) * IntervalX, startPosY - (i - 1) * IntervalY))
            cardToday:setVisible(false)
            self.cardTodays[curIdx] = cardToday
            
            local cardFinish = CCSprite:createWithSpriteFrameName("acSdrl_got.png")
            cardFinish:setAnchorPoint(ccp(0, 1))
            self.bgLayer:addChild(cardFinish)
            cardFinish:setPosition(ccp(startPosX + (j - 1) * IntervalX, startPosY - (i - 1) * IntervalY))
            cardFinish:setVisible(false)
            self.cardFinishs[curIdx] = cardFinish
            
            local cardLight = CCSprite:createWithSpriteFrameName("acSdrl_light.png")
            cardLight:setAnchorPoint(ccp(0, 1))
            self.bgLayer:addChild(cardLight, 3)
            cardLight:setPosition(ccp(startPosX + (j - 1) * IntervalX - 5, startPosY - (i - 1) * IntervalY + 5))
            cardLight:setVisible(false)
            self.cardLights[curIdx] = cardLight
            
            local particle = CCParticleSystemQuad:create("public/ui.plist")
            particle:setPositionType(kCCPositionTypeGrouped)
            particle:setAnchorPoint(ccp(0.5, 0.5))
            particle:setPosition(ccp(cardLight:getContentSize().width * 0.5, cardLight:getContentSize().height * 0.25))
            -- p1:setAutoRemoveOnFinish(true) -- 自动移除
            particle:setScale(1.5)
            cardLight:addChild(particle, 32)
            
            curIdx = curIdx + 1
        end
    end
    
    self:updateUI()
end

function acSdrlTab2:updateUI()
    local acVo = acSdrlVoApi:getAcVo()
    
    self.titleLb:setString(getlocal("activity_sdrl_tab2_process_title", {acVo.c}))
    self.signMoneyLb:setString(acVo.supplement[acVo.v + 1])
    
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(401), "CCProgressTimer")
    timerSprite:setPercentage(acVo.c / acVo.scheduleReward[#acVo.scheduleReward].needNum * 100)
    
    for i = 1, #acVo.scheduleReward do
        local boxSp = self.gboxSp[i]
        local boxSign = self.boxSign[i]
        local lightSp = self.lightSp[i]
        local lightSp1 = self.lightSp1[i]
        
        if(acVo.boxs[i] == 2)then
            boxSign:setVisible(true)
        end
        
        if(acVo.boxs[i] ~= 2 and acVo.c >= acVo.scheduleReward[i].needNum)then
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
    
    local todayIdx = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st)) / 86400) + 1
    -- 补兑
    -- 服务器记录的已兑换天数(包括补兑) 小于 日历中已过去的天数
    if(acVo.exc[todayIdx] and acVo.exc[todayIdx] == 0)then -- 今天未签
        if(acVo.c < math.min(todayIdx - 1, #acVo.exc))then
            self.bsignBtn:setEnabled(true)
        else
            self.bsignBtn:setEnabled(false)
        end
    elseif(acVo.exc[todayIdx] and acVo.exc[todayIdx] ~= 0)then --今日已签
        if(acVo.c - 1 < math.min(todayIdx - 1, #acVo.exc))then
            self.bsignBtn:setEnabled(true)
        else
            self.bsignBtn:setEnabled(false)
        end
    end
    
    for k, v in pairs(self.cardTodays) do
        if(k == todayIdx)then
            v:setVisible(true)
            self.cardLights[k]:setVisible(true)
        else
            v:setVisible(false)
            self.cardLights[k]:setVisible(false)
        end
    end
    
    for k, v in pairs(self.cardFinishs) do
        if(acVo.exc[k] and acVo.exc[k] > 0)then
            v:setVisible(true)
        else
            v:setVisible(false)
        end
    end
    
    local acVo = acSdrlVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local coinLb = self.coinLb
    local coinSp = self.coinSp
    local coinBgSp = self.coinBgSp
    
    coinLb:setString(getlocal("propOwned")..bagVoApi:getItemNumId(tonumber(RemoveFirstChar(acVo.needItem))))
    coinLb:setPositionX(G_VisibleSizeWidth / 2 + 15)
    
    coinSp:setPositionX(coinLb:getPositionX() - coinLb:getContentSize().width / 2)
    
    coinBgSp:setContentSize(CCSizeMake(coinLb:getContentSize().width + 30 + 45 * 2, coinLb:getContentSize().height + 15 * 2))
    coinBgSp:setPositionX(coinLb:getPositionX() - 15)
    
    if(acVo.exc[todayIdx])then
        self.boxLeftLb:setString(getlocal("activity_sdrl_tab2_left", {acVo.limitNum - acVo.exc[todayIdx]}))
    end
end

function acSdrlTab2:tick()
    local vo = acSdrlVoApi:getAcVo()
    if not G_isToday(vo.t) then
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.sdrl then
                acSdrlVoApi:updateData(sData.data.sdrl)
                self:updateUI()
            end
        end
        socketHelper:sdrl_refresh(realSwitchSubTab)
    end
end

function acSdrlTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
