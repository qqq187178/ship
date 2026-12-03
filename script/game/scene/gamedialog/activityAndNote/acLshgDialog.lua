-- 活动 猎杀海怪
-- 此活动两个界面因为很多UI和动画效果都相同，所以都写在此文件内了，方法名后缀带Boss的为boss的界面逻辑，共用开炮、爆炸、飘奖励等逻辑
acLshgDialog = commonDialog:new()

function acLshgDialog:new(fromAnniversary)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.fromAnniversary = fromAnniversary -- 入口是不是周年庆活动组
    self.initTs = nil -- 本次刷新时间
    
    spriteController:addPlist("public/acLshg/acLshgImage.plist")
    spriteController:addTexture("public/acLshg/acLshgImage.pvr.ccz")
    return nc
end

function acLshgDialog:dispose()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.fromAnniversary = nil 
    self.initTs = nil
    self = nil
    
    spriteController:removePlist("public/acLshg/acLshgImage.plist")
    spriteController:removeTexture("public/acLshg/acLshgImage.pvr.ccz")
    
    spriteController:removeTexture("public/acLshg/ac_lshg_boss1.jpg")
    
    spriteController:removeTexture("public/acLshg/ac_lshg_boss2.jpg")
end

function acLshgDialog:loadingData()
    local function callBack()
        self:initContent()
        self.initTs = base.serverTime
    end
    acLshgVoApi:requestInitData(callBack)
end

function acLshgDialog:initContent()
    
    self.panelLineBg:setVisible(false)
    local timeBgStr = "common_infoBg1.png"
    local timeRectRect = CCRect(46, 39, 1, 1)
    local infoBtnStr1, infoBtnStr2 = nil, nil
    if self.fromAnniversary == true then
        timeBgStr = "ac_lshg_timeBg.png"
        timeRectRect = CCRect(33, 21, 1, 1)
        infoBtnStr1, infoBtnStr2 = "yellow_info_btn.png", "yellow_info_btnDown.png"
        self.closeBtn:setPosition(ccp(self.bgSize.width-60, self.bgSize.height-60))
    end
    
    local dateBgSp = LuaCCScale9Sprite:createWithSpriteFrameName(timeBgStr, timeRectRect, function()end)
    dateBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth - 15, 78))
    dateBgSp:setAnchorPoint(ccp(0.5, 1))
    dateBgSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 80)
    self.bgLayer:addChild(dateBgSp, 5)
    
    local st, et = acLshgVoApi:getOpenDate()
    local dateStr = getlocal("activity_timeLabel") .. "\n"..G_getDataTimeStr(st, true, true) .. " ~ "..G_getDataTimeStr(et, true, true)
    local dateLb = GetTTFLabelWrap(dateStr, G_getLS(20, 16), CCSizeMake(G_VisibleSizeWidth - 150, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    dateLb:setAnchorPoint(ccp(0.5, 0.5))
    dateLb:setPosition(G_VisibleSizeWidth / 2, dateBgSp:getContentSize().height / 2)
    dateBgSp:addChild(dateLb)
    
    local function displayRewardHandler()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acLshgVoApi:showDisplayRewardSD(self.layerNum + 1, self)
    end
    -- 奖励预览
    local rewardDisplayItem = GetButtonItem6("adj_icon_book.png", displayRewardHandler)
    rewardDisplayItem:setAnchorPoint(ccp(0.5, 0.5))
    rewardDisplayItem:setPosition(40, dateBgSp:getContentSize().height / 2)
    
    local btnMenu = CCMenu:createWithItem(rewardDisplayItem)
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    btnMenu:setPosition(ccp(0, 0))
    dateBgSp:addChild(btnMenu)

    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward("default")
        local rewardName = FormatItem(rewardData)[1].name
        G_addInfoBtn(dateBgSp, self.layerNum, ccp(dateBgSp:getContentSize().width - 40, dateBgSp:getContentSize().height / 2), 6, "sh_ac_lshg_info", {paramTb = {{rewardName}, {rewardName}, nil, {acLshgVoApi:getCfg()["needNums"], rewardName}, {rewardName}}, btnPic=infoBtnStr1, btnPicDown=infoBtnStr2})
    else
        G_addInfoBtn(dateBgSp, self.layerNum, ccp(dateBgSp:getContentSize().width - 40, dateBgSp:getContentSize().height / 2), 6, "ac_lshg_info", {paramTb = {nil, nil, nil, {acLshgVoApi:getCfg()["needNums"]}}, btnPic=infoBtnStr1, btnPicDown=infoBtnStr2})
    end
    
    self:showJPG()
    
    if acLshgVoApi:getPoolStatus() == 1 then
        self:initActionContont()
    else
        self:initActionContontBoss()
    end
    
end

function acLshgDialog:showJPG()
    
    if self.mapBgSp then
        self.mapBgSp:removeFromParentAndCleanup(true)
        self.mapBgSp = nil
    end
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.mapBgSp = CCSprite:create("public/acLshg/ac_lshg_boss"..acLshgVoApi:getPoolStatus() .. ".jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.mapBgSp:setAnchorPoint(ccp(0.5, 1))
    self.mapBgSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 85 - 78)
    self.mapBgSp:setScaleX((G_VisibleSizeWidth - 10) / self.mapBgSp:getContentSize().width)
    self.bgLayer:addChild(self.mapBgSp, 2)
end

function acLshgDialog:initActionContont()
    if self.contentBg ~= nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0, 0))
    self.contentBg:setPosition(0, 0)
    self.contentBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg, 3)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height
    
    local monsterNum = acLshgVoApi:getCfg()["pool1ShowNums"]
    local posXTb = {
        {x = 47, y = 453},
        {x = 155, y = 476},
        {x = 288, y = 505},
        {x = 398, y = 458},
        {x = 518, y = 483},
        {x = 596, y = 430},
    }
    
    self.monsterList = {}
    local displayReward = FormatItem(acLshgVoApi:getCfg()["pool1"], nil, true)
    for k = 1, monsterNum do
        local monsterSp = CCSprite:createWithSpriteFrameName("blueBg.png")
        if k == monsterNum then
            monsterSp:setPosition(bgWidth / 2 - 8, self.mapBgSp:getPositionY() - 300 + 60)
        else
            monsterSp:setPosition(posXTb[k].x, self.mapBgSp:getPositionY() - posXTb[k].y + 60)
        end
        monsterSp:setOpacity(0)
        self.contentBg:addChild(monsterSp, 1)
        table.insert(self.monsterList, monsterSp)
        
        if k < monsterNum and displayReward[k] then
            local iconSp = G_getItemIcon(displayReward[k], 50, true, self.layerNum + 1, nil, nil, nil, nil, nil, true, 50, 16)
            iconSp:setAnchorPoint(ccp(0.5, 1))
            iconSp:setPosition(monsterSp:getContentSize().width / 2, 15)
            iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
            monsterSp:addChild(iconSp)
            if displayReward[k].type == "p" then
                G_showPropDetail2(displayReward[k].key,iconSp,nil,nil,self.layerNum+1,88,0,nil, -(self.layerNum - 1) * 20 - 4)
            end
        end
    end
    
    local gunBodySp = CCSprite:createWithSpriteFrameName("ac_lshg_gunBody.png")
    gunBodySp:setAnchorPoint(ccp(0.5, 0))
    gunBodySp:setPosition(bgWidth / 2 + 20, self.mapBgSp:getPositionY() - 978 + 60)
    self.contentBg:addChild(gunBodySp, 3)
    
    self.gunSp = CCSprite:createWithSpriteFrameName("ac_lshg_gun1.png")
    self.gunSp:setAnchorPoint(ccp(0.5, 0))
    self.gunSp:setPosition(gunBodySp:getPositionX(), gunBodySp:getPositionY() + gunBodySp:getContentSize().height - 90)
    self.contentBg:addChild(self.gunSp, 2)
    
    if base.harmonyversion == 1 then
        local rewardData = G_getShenHeAward("default")
        local rewardName = FormatItem(rewardData)[1].name
        local buyPromptLb = GetTTFLabelWrap(getlocal("sh_ac_lshg_cost_prompt2", {rewardName}), G_t5, CCSizeMake(G_VisibleSizeWidth - 80, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        buyPromptLb:setAnchorPoint(ccp(0.5, 0.5))
        buyPromptLb:setPosition(bgWidth / 2, self.gunSp:getPositionY() + G_is5x(40, 90))
        -- buyPromptLb:setPosition(bgWidth / 2, self.gunSp:getPositionY() + 40)
        self.contentBg:addChild(buyPromptLb, 4)
    end
    
    self:refreshBtn()
    
end

function acLshgDialog:refreshBtn()
    
    if self.btnBg ~= nil then
        self.btnBg:removeFromParentAndCleanup(true)
        self.btnBg = nil
    end
    
    local btnBgStr = "BlackBg.png"
    local bgRect = CCRect(2, 2, 2, 2)
    local opacityValue = 0
    if self.fromAnniversary == true then
        btnBgStr = "ac_lshg_gradientBg.png"
        bgRect = CCRect(5, 2, 1, 1)
        opacityValue = 255
    end

    self.btnBg = LuaCCScale9Sprite:createWithSpriteFrameName(btnBgStr, bgRect, function()end)
    self.btnBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 10, G_VisibleSizeHeight))
    self.btnBg:setAnchorPoint(ccp(0.5, 0))
    self.btnBg:setPosition(G_SW/2, 0)
    self.btnBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.btnBg:setOpacity(opacityValue)
    self.bgLayer:addChild(self.btnBg, 4)
    
    local bgWidth = self.btnBg:getContentSize().width
    local bgHeight = self.btnBg:getContentSize().height
    
    local lotteryTimes = acLshgVoApi:getCfg()["needNums"] - acLshgVoApi:getPool1LotteryNum()
    local lotteryFreeTimes = acLshgVoApi:getFreeDrawTimes() -- 剩余的免费抽奖次数

    local btnStr = {getlocal("ac_lshg_lotteryBtn", {1}), getlocal("ac_lshg_lotteryBtn", {lotteryTimes})}
    if base.harmonyversion == 1 then
        btnStr = {getlocal("sh_planeSkill__getBtn", {1}), getlocal("sh_planeSkill__getBtn", {lotteryTimes})}
    end

    if lotteryFreeTimes > 0 then
        btnStr[1] = getlocal("daily_lotto_tip_2")
    end
    
    local function lotteryHandler1()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:lotteryHandler(1, nil, nil, true)
    end
    
    local lotteryOneItem = GetButtonItem("alienArms_btnBlue.png", "alienArms_btnBlue_Down.png", "alienArms_btnBlue_Down.png", lotteryHandler1, 2, btnStr[1], G_getLS(22, 16))
    lotteryOneItem:setAnchorPoint(ccp(0.5, 0.5))
    lotteryOneItem:setPosition(bgWidth / 4, self.gunSp:getPositionY() - G_is5x(60,0))
    
    -- 按钮红点
    local redPointIcon = LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",CCRect(17, 17, 1, 1),function()end)
    redPointIcon:setPosition(ccp(G_getW(lotteryOneItem) - 5, G_getH(lotteryOneItem) - 5))
    redPointIcon:setScale(0.8)
    redPointIcon:setVisible(lotteryFreeTimes > 0)
    lotteryOneItem:addChild(redPointIcon,1)

    local function lotteryHandler2()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:lotteryHandler(lotteryTimes)
    end
    
    local lotteryTenItem = GetButtonItem("alienArms_btnGold.png", "alienArms_btnGold_Down.png", "alienArms_btnGold_Down.png", lotteryHandler2, 2, btnStr[2], G_getLS(22, 16))
    lotteryTenItem:setAnchorPoint(ccp(0.5, 0.5))
    lotteryTenItem:setPosition(bgWidth * 3 / 4, lotteryOneItem:getPositionY())
    
    local btnMenu = CCMenu:createWithItem(lotteryOneItem)
    btnMenu:addChild(lotteryTenItem)
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    btnMenu:setPosition(ccp(0, 0))
    self.btnBg:addChild(btnMenu, 5)
    
    local countPromptLb = GetTTFLabelWrap(getlocal("ac_lshg_cost_prompt3", {acLshgVoApi:getPool1LotteryNum(), acLshgVoApi:getCfg()["needNums"]}), G_t5, CCSizeMake(G_VisibleSizeWidth - 80, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    countPromptLb:setAnchorPoint(ccp(0.5, 1))
    countPromptLb:setPosition(bgWidth / 2, lotteryTenItem:getPositionY() - G_is5x(65, 40))
    self.btnBg:addChild(countPromptLb)
    
    local lotteryProp = acLshgVoApi:getLotteryProp1()
    local btnTb = {lotteryOneItem, lotteryTenItem}
    local iconWidth = 40
    for k = 1, 2 do
        local iconPic = "IconGold.png"
        local needNum = k == 1 and acLshgVoApi:getCfg()["cost1"] or acLshgVoApi:getCfg()["cost1"] * lotteryTimes
        -- local hasNum = playerVoApi:getGems()
        if (k == 1 and acLshgVoApi:getDrawPropNum() > 0) or acLshgVoApi:getDrawPropNum() >= lotteryTimes then
            iconPic = lotteryProp.pic
            needNum = k == 1 and lotteryProp.num or lotteryProp.num * lotteryTimes
            -- hasNum = acLshgVoApi:getDrawPropNum()
        end
        local iconSp = CCSprite:createWithSpriteFrameName(iconPic)
        iconSp:setAnchorPoint(ccp(0.5, 0))
        iconSp:setPosition(btnTb[k]:getContentSize().width / 2.5, btnTb[k]:getContentSize().height + 5)
        iconSp:setScale(iconWidth / iconSp:getContentSize().width)
        btnTb[k]:addChild(iconSp)
        
        local numLb = GetTTFLabel(FormatNumber(needNum), G_t5)
        -- local numLb = GetTTFLabel(getlocal("ac_redbagback_lb3", {FormatNumber(hasNum), FormatNumber(needNum)}), G_t5)
        numLb:setAnchorPoint(ccp(0, 0.5))
        numLb:setPosition(iconSp:getPositionX() + iconSp:getContentSize().width * iconSp:getScale() / 2, iconSp:getPositionY() + iconSp:getContentSize().height * iconSp:getScale() / 2)
        btnTb[k]:addChild(numLb)

        -- 单抽是否免费
        if k == 1 and lotteryFreeTimes > 0 then
            iconSp:setVisible(false)
            numLb:setVisible(false)
        else
            iconSp:setVisible(true)
            numLb:setVisible(true)
        end
    end
end

function acLshgDialog:checkGotoBoss(idx)
    if self.lotteryIsBoss ~= true and self.lotteryTarget and G_checkIsSameNumber(self.lotteryTarget[idx], acLshgVoApi:getCfg()["pool1ShowNums"]) then
        return true
    else
        return false
    end
end

function acLshgDialog:showReward(showAll)
    
    if self.actionTimes == nil then
        do return end
    end
    
    local gotoBoss = false -- 是否进入处决boss
    
    if showAll == true then
        local rewardTb = {}
        for k = self.actionTimes, #self.lotteryTarget do
            if self:checkGotoBoss(k) == true then -- 此次无奖励，命中boss，进入处决boss
                gotoBoss = true
            else
                local v = self.lotteryReward[k]
                if v then
                    local rwd = FormatItem(v)
                    for kk, vv in pairs(rwd) do
                        table.insert(rewardTb, vv)
                    end
                end
            end
            self.actionTimes = self.actionTimes + 1
        end
        for k, v in pairs(rewardTb) do
            G_addPlayerAward(v.type, v.key, v.id, tonumber(v.num), false, true)
        end
        G_showRewardTip(rewardTb, true)
    else
        if self:checkGotoBoss(self.actionTimes) == true then -- 此次无奖励，命中boss，进入处决boss
            gotoBoss = true
        else
            local v = self.lotteryReward[self.actionTimes]
            if v then
                local rewardTb = FormatItem(v)
                for k, v in pairs(rewardTb) do
                    G_addPlayerAward(v.type, v.key, v.id, tonumber(v.num), false, true)
                end
                G_showRewardTip(rewardTb, true)
            end
        end
        self.actionTimes = self.actionTimes + 1
    end
    -- 抽到boss 或者 奖励展示已完成
    if gotoBoss == true or self.actionTimes > #self.lotteryTarget then
        self:stopAction()
        if gotoBoss == true then
            smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("ac_lshg_gotoBoss_prompt2"), nil, self.layerNum + 1)
            self:showJPG()
            self:initActionContontBoss()
        elseif self.lotteryIsBoss == true and acLshgVoApi:getPoolStatus() == 1 then
            smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("ac_lshg_gotoBoss_prompt1"), nil, self.layerNum + 1)
            self:showJPG()
            self:initActionContont()
        else
            if acLshgVoApi:getPoolStatus() == 1 then
                self:refreshBtn()
            else
                self:refreshBtnBoss()
            end
        end
    else
        self:fireAction()
    end
end

function acLshgDialog:stopAction()
    if self.bgLayer then
        self.gunSp:stopAllActions()
        self.actionTimes = nil
        if self.actionForbidSp then
            self.actionForbidSp:removeFromParentAndCleanup(true)
            self.actionForbidSp = nil
        end
    end
end

-- 怪兽身上显示击中后的爆炸效果
function acLshgDialog:showBoom()
    
    if self.actionTimes == nil then
        do return end
    end
    
    local boomPos = self.lotteryTarget[self.actionTimes] or 0
    if self.monsterList and self.monsterList[boomPos] then
        local boomSp = CCSprite:createWithSpriteFrameName("ac_lshg_attack1.png")
        boomSp:setPosition(getCenterPoint(self.monsterList[boomPos]))
        self.monsterList[boomPos]:addChild(boomSp)
        
        local spcArr = CCArray:create()
        for kk = 1, 15 do
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_lshg_attack"..kk..".png")
            spcArr:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(spcArr)
        animation:setRestoreOriginalFrame(true)
        animation:setDelayPerUnit(0.07)
        local animate = CCAnimate:create(animation)
        local function fireEndHandler()
            if self and self.bgLayer then
                boomSp:removeFromParentAndCleanup(true)
                boomSp = nil
                self:showReward()
            end
        end
        local fireEndFunc = CCCallFunc:create(fireEndHandler)
        local seq = G_getActionSequence({animate, fireEndFunc})
        boomSp:runAction(seq)
        
        if self.lotteryIsBoss == true then
            self:turnAction(self.monsterList[boomPos], true)
        end
    else
        self:stopAction()
    end
end

function acLshgDialog:fireAction()
    
    if self.actionTimes == nil then
        do return end
    end
    
    if self.actionForbidSp == nil then
        
        local function clickForbid()
            local rewardNum = #self.lotteryReward
            if self.actionTimes and rewardNum > 1 then
                if self.actionTimes > rewardNum then
                else
                    self:showReward(true)
                end
                self:stopAction()
            end
        end
        
        self.actionForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), clickForbid)
        self.actionForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
        self.actionForbidSp:setAnchorPoint(ccp(0, 0))
        self.actionForbidSp:setPosition(0, 0)
        self.actionForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 10)
        self.actionForbidSp:setOpacity(0)
        self.bgLayer:addChild(self.actionForbidSp)
        
    end
    
    local gunAnimate = G_getImageSequenceAnimate("ac_lshg_gun", 1, 4, 0.07)
    local fireDelay = CCDelayTime:create(0.01)
    local function fireEndHandler()
        if self and self.bgLayer then
            self:showBoom()
        end
    end
    local fireEndFunc = CCCallFunc:create(fireEndHandler)
    local seq = G_getActionSequence({gunAnimate, fireDelay, fireEndFunc})
    self.gunSp:runAction(seq)
    
    local fireSp = CCSprite:createWithSpriteFrameName("ac_lshg_attack1.png")
    fireSp:setPosition(self.gunSp:getContentSize().width / 2, self.gunSp:getContentSize().height - 20)
    self.gunSp:addChild(fireSp, -1)
    local fireAnimate = G_getImageSequenceAnimate("ac_lshg_fire", 1, 14, 0.07)
    fireSp:runAction(fireAnimate)
end

function acLshgDialog:lotteryHandler(lotteryNum, isBoss, targetId, isPool1OneDraw)
    if isBoss ~= true and acLshgVoApi:getFreeDrawTimes() > 0 and isPool1OneDraw ~= true then -- 普通奖池有免费抽奖次数的时候不能连抽
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_ainlt_lb11"), 28)
        do return end
    end
    
    if isBoss == true and acLshgVoApi:getPoolStatus() ~= 2 then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_lshg_lotteryStatus_prompt2"), 28)
        do return end
    elseif isBoss ~= true and acLshgVoApi:getPoolStatus() ~= 1 then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_lshg_lotteryStatus_prompt1"), 28)
        do return end
    end
    
    local costGems = nil
    local needProps = nil
    local lotteryProp = acLshgVoApi:getLotteryProp1()
    local freeTimes = acLshgVoApi:getFreeDrawTimes() -- 普通奖池剩余的可免费抽奖的次数
    
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.lshg then
            local bRetData = sData.data.lshg
            acLshgVoApi:updateData(bRetData)
            if bRetData.hReward then
                local rewardTb = FormatItem(bRetData.hReward[1])
                for k, v in pairs(rewardTb) do
                    G_addPlayerAward(v.type, v.key, v.id, tonumber(v.num), false, true)
                end
                G_showRewardTip(rewardTb, true)
            end
            
            if costGems and costGems > 0 then
                if isBoss ~= true then
                    costGems = acLshgVoApi:getCfg()["cost1"] * #bRetData.target -- 打了几下 就扣多少钱
                    if freeTimes > 0 and isPool1OneDraw == true then
                        costGems = 0
                    end
                end
                playerVoApi:setGems(playerVoApi:getGems() - costGems)
            elseif isBoss ~= true and needProps and needProps > 0 then -- 普通抽奖用道具
                needProps = lotteryProp.num * #bRetData.target
                bagVoApi:useItemNumId(lotteryProp.id, needProps)
            end
            
            self.lotteryTarget = nil
            self.lotteryIsBoss = nil
            if isBoss == true then
                self.lotteryIsBoss = true
                self.lotteryTarget = {}
                if targetId then
                    table.insert(self.lotteryTarget, targetId)
                else
                    for k, v in pairs(self.monsterList) do
                        local sp = v:getChildByTag(11)
                        if sp == nil then
                            table.insert(self.lotteryTarget, k)
                        end
                    end
                end
            else
                self.lotteryTarget = bRetData.target
            end
            self.lotteryReward = bRetData.reward
            self.actionTimes = 1 -- 打响第一炮
            self:fireAction()
        end
    end
    
    local function confirm()
        local lotteryNum1, lotteryNum2 = nil, nil
        if isBoss ~= true then
            lotteryNum1 = lotteryNum  -- 奖池1 抽奖数量
        else
            if targetId then
                lotteryNum2 = 0 -- 奖池2 是否为全抽 1全抽
            else
                lotteryNum2 = 1
            end
        end
        socketHelper:lshg_lottery(requestCallBack, lotteryNum1, lotteryNum2, targetId)
    end
    
    if isBoss == true then
        costGems = acLshgVoApi:getPool2CostGems(lotteryNum)
    else
        needProps = lotteryProp.num * lotteryNum
        if acLshgVoApi:getDrawPropNum() >= needProps then -- 杀小怪 道具足够
            confirm()
        else
            if freeTimes > 0 and isPool1OneDraw == true then -- 单抽并且有免费次数的时候
                costGems = 0
            else
                costGems = acLshgVoApi:getCfg()["cost1"] * lotteryNum
            end
        end
    end
    
    if costGems then
        if costGems > 0 then
            local promptStr = getlocal("ac_lshg_lotteryPrompt", {costGems, lotteryNum, lotteryNum})
            if base.harmonyversion == 1 then
                promptStr = getlocal("sh_ac_lshg_lotteryPrompt", {costGems, lotteryNum, lotteryNum})
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), confirm, getlocal("dialog_title_prompt"), promptStr, nil, self.layerNum + 1)
        else
            confirm()
        end
    end
end

function acLshgDialog:tick()
    if acLshgVoApi:acIsStop() == true then
        self:close()
        do return end
    end
    if self.initTs and G_isToday(self.initTs) == false then -- 跨天刷新
        local function callBack()
            self.initTs = base.serverTime
            if acLshgVoApi:getPoolStatus() == 1 then
                self:initActionContont()
            end
        end
        acLshgVoApi:requestInitData(callBack)
    end    
end

function acLshgDialog:initActionContontBoss()
    if self.contentBg ~= nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0, 0))
    self.contentBg:setPosition(0, 0)
    self.contentBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg, 3)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height
    
    self.posTb = {
        {x = 136, y = 105},
        {x = 71, y = 247},
        {x = 136, y = 415},
        {x = bgWidth / 2, y = 452},
        {x = 483, y = 415},
        {x = 562, y = 247},
        {x = 483, y = 105},
        {x = bgWidth / 2, y = 130},
    }
    
    local function clickCardHandler(p1, p2, tag)
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:lotteryHandler(1, true, tag - 1000)
    end
    
    self.monsterList = {}
    local displayReward = FormatItem(acLshgVoApi:getCfg()["pool2"], nil, true)
    self.monsterNum = #displayReward
    local isNew = acLshgVoApi:checkPool2IsNew()
    for k = 1, self.monsterNum do
        local cardStatus, rewardIdx = acLshgVoApi:getPool2CardStatus(k)
        if isNew == true then -- 初始状态需要展示所有奖励
            cardStatus = 2
        end
        local monsterSp = LuaCCSprite:createWithSpriteFrameName("ac_lshg_card_" .. cardStatus .. ".png", clickCardHandler)
        monsterSp:setPosition(self.posTb[k].x, self.mapBgSp:getPositionY() - self.posTb[k].y - 20)
        monsterSp:setTag(1000 + k)
        self.contentBg:addChild(monsterSp, 1)
        table.insert(self.monsterList, monsterSp)
        
        local rewardItem = nil
        if isNew == true then
            rewardItem = displayReward[k]
        elseif rewardIdx > 0 then
            rewardItem = displayReward[rewardIdx]
        else
            monsterSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        end
        if (isNew == true or cardStatus == 2) and rewardItem then
            local iconSp = G_getItemIcon(rewardItem, 50, true, self.layerNum + 1, nil, nil, nil, nil, nil, true, 50, 16)
            iconSp:setAnchorPoint(ccp(0.5, 0.5))
            iconSp:setPosition(monsterSp:getContentSize().width / 2, monsterSp:getContentSize().height - 53)
            iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
            iconSp:setTag(11)
            monsterSp:addChild(iconSp)

            if rewardItem.type == "p" then
                G_showPropDetail2(rewardItem.key,iconSp,nil,nil,self.layerNum+1,88,0,nil,-(self.layerNum - 1) * 20 - 7)
            end
        end
    end
    
    local gunBodySp = CCSprite:createWithSpriteFrameName("ac_lshg_gunBody.png")
    gunBodySp:setAnchorPoint(ccp(0.5, 0))
    gunBodySp:setPosition(bgWidth / 2 + 20, self.mapBgSp:getPositionY() - 978 + 60)
    self.contentBg:addChild(gunBodySp, 3)
    
    self.gunSp = CCSprite:createWithSpriteFrameName("ac_lshg_gun1.png")
    self.gunSp:setAnchorPoint(ccp(0.5, 0))
    self.gunSp:setPosition(gunBodySp:getPositionX(), gunBodySp:getPositionY() + gunBodySp:getContentSize().height - 90)
    self.contentBg:addChild(self.gunSp, 2)
    
    local strKey = "ac_lshg_cost_prompt1"
    if base.harmonyversion == 1 then
        strKey = "sh_ac_lshg_cost_prompt1"
    end

    self.costPromptLb = GetTTFLabelWrap(getlocal(strKey, {acLshgVoApi:getPool2CostGems(1)}), G_getLS(22, 16), CCSizeMake(G_VisibleSizeWidth - 80, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    self.costPromptLb:setAnchorPoint(ccp(0.5, 0.5))
    self.costPromptLb:setPosition(bgWidth / 2, bgHeight - 185)
    self.costPromptLb:setColor(G_ColorBlack)
    self.contentBg:addChild(self.costPromptLb)
    
    self:refreshBtnBoss()
    
end

function acLshgDialog:refreshBtnBoss(flag)
    
    if self.btnBg ~= nil then
        self.btnBg:removeFromParentAndCleanup(true)
        self.btnBg = nil
    end

    local btnBgStr = "BlackBg.png"
    local bgRect = CCRect(2, 2, 2, 2)
    local opacityValue = 0
    if self.fromAnniversary == true then
        btnBgStr = "ac_lshg_gradientBg.png"
        bgRect = CCRect(5, 2, 1, 1)
        opacityValue = 255
    end
    self.btnBg = LuaCCScale9Sprite:createWithSpriteFrameName(btnBgStr, bgRect, function()end)
    self.btnBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 10, G_VisibleSizeHeight))
    self.btnBg:setAnchorPoint(ccp(0.5, 0))
    self.btnBg:setPosition(G_SW/2, 0)
    self.btnBg:setOpacity(opacityValue)
    self.btnBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer:addChild(self.btnBg, 4)
    
    local bgWidth = self.btnBg:getContentSize().width
    local bgHeight = self.btnBg:getContentSize().height

    local strKey = "ac_lshg_cost_prompt1"
    if base.harmonyversion == 1 then
        strKey = "sh_ac_lshg_cost_prompt1"
    end
    if self.costPromptLb then
        self.costPromptLb:setString(getlocal(strKey, {acLshgVoApi:getPool2CostGems(1)}))
    end
    
    local btnMenu = CCMenu:create()
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    btnMenu:setPosition(ccp(0, 0))
    self.btnBg:addChild(btnMenu, 5)
    
    local isNew, lotteryTimes = acLshgVoApi:checkPool2IsNew()
    
    if isNew == true and flag == nil then
        
        local function startHandler()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:showStartAction()
        end
        local startItem = GetButtonItem("alienArms_btnBlue.png", "alienArms_btnBlue_Down.png", "alienArms_btnBlue_Down.png", startHandler, 2, getlocal("ac_lshg_lotteryBtn1"), G_getLS(22, 16))
        startItem:setAnchorPoint(ccp(0.5, 0.5))
        startItem:setPosition(bgWidth / 2, self.gunSp:getPositionY() - G_is5x(60,40))
        btnMenu:addChild(startItem)
        
    else
        
        local function overHandler()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function confirm()
                local function requestCallBack(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.lshg then
                        acLshgVoApi:updateData(sData.data.lshg)
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
                        self:showJPG()
                        self:initActionContont()
                    end
                end
                socketHelper:lshg_lotteryFinish(requestCallBack)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), confirm, getlocal("dialog_title_prompt"), getlocal("ac_lshg_lotteryEndPrompt"), nil, self.layerNum + 1)
        end
        
        local overItem = GetButtonItem("alienArms_btnBlue.png", "alienArms_btnBlue_Down.png", "alienArms_btnBlue_Down.png", overHandler, 2, getlocal("ac_lshg_lotteryBtn2"), G_getLS(22, 16))
        overItem:setAnchorPoint(ccp(0.5, 0.5))
        overItem:setPosition(bgWidth / 4, self.gunSp:getPositionY() - G_is5x(60,40))
        btnMenu:addChild(overItem)
        
        local function lotteryHandler3()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:lotteryHandler(lotteryTimes, true)
        end
        local btnStr = getlocal("ac_lshg_lotteryBtn", {lotteryTimes})
        if base.harmonyversion == 1 then
            btnStr = getlocal("sh_planeSkill__getBtn", {lotteryTimes})
        end
        local lotteryTenItem = GetButtonItem("alienArms_btnGold.png", "alienArms_btnGold_Down.png", "alienArms_btnGold_Down.png", lotteryHandler3, 2, btnStr, G_getLS(22, 16))
        lotteryTenItem:setAnchorPoint(ccp(0.5, 0.5))
        lotteryTenItem:setPosition(bgWidth * 3 / 4, overItem:getPositionY())
        btnMenu:addChild(lotteryTenItem)
        
        local needNum = acLshgVoApi:getPool2CostGems(lotteryTimes)
        local iconSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        iconSp:setAnchorPoint(ccp(0.5, 0))
        iconSp:setPosition(lotteryTenItem:getContentSize().width / 2.5, lotteryTenItem:getContentSize().height + 5)
        iconSp:setScale(40 / iconSp:getContentSize().width)
        lotteryTenItem:addChild(iconSp)
        
        local numLb = GetTTFLabel(FormatNumber(needNum), G_t5)
        -- local hasNum = playerVoApi:getGems()
        -- local numLb = GetTTFLabel(getlocal("ac_redbagback_lb3", {FormatNumber(hasNum), FormatNumber(needNum)}), G_t5)
        numLb:setAnchorPoint(ccp(0, 0.5))
        numLb:setPosition(iconSp:getPositionX() + iconSp:getContentSize().width * iconSp:getScale() / 2, iconSp:getPositionY() + iconSp:getContentSize().height * iconSp:getScale() / 2)
        lotteryTenItem:addChild(numLb)
    end
end

-- 卡牌翻转动画
-- flag：true=翻到正面(显示道具) false=翻到背面(显示问号)
function acLshgDialog:turnAction(targetSp, flag, callback)
    
    if flag == true then
        targetSp:setTouchPriority(0)
    else
        targetSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    end
    
    local function onFlipHandler()
        
        local tmpFlag = (flag == true) and 2 or 1
        
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_lshg_card_"..tmpFlag..".png")
        targetSp:setDisplayFrame(frame)
        
        local iconSp = tolua.cast(targetSp:getChildByTag(11), "LuaCCSprite")
        if G_checkIsSameNumber(tmpFlag, 2) then -- 翻开，显示奖励
            targetSp:setTouchPriority(0)
            if iconSp == nil then
                local rewardItem = acLshgVoApi:getPool2ShowedReward(targetSp:getTag() - 1000)
                if rewardItem then
                    local iconSp = G_getItemIcon(rewardItem, 50, true, self.layerNum + 1, nil, nil, nil, nil, nil, true, 50, 16)
                    iconSp:setAnchorPoint(ccp(0.5, 0.5))
                    iconSp:setPosition(targetSp:getContentSize().width / 2, targetSp:getContentSize().height - 50)
                    iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
                    iconSp:setTag(11)
                    targetSp:addChild(iconSp)

                    if rewardItem.type == "p" then
                        G_showPropDetail2(rewardItem.key,iconSp,nil,nil,self.layerNum+1,88,0,nil,-(self.layerNum - 1) * 20 - 7)
                    end
                end
            end
        else
            targetSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
            if iconSp then
                iconSp:removeFromParentAndCleanup(true)
                iconSp = nil
            end
        end
        
        local acArr = CCArray:create()
        local acScale = CCScaleTo:create(0.3, 1, 1)
        acArr:addObject(acScale)
        local seq = CCSequence:create(acArr)
        targetSp:runAction(seq)
    end
    
    local callFunc = CCCallFunc:create(onFlipHandler)
    local delay = CCDelayTime:create(2)
    local acArr = CCArray:create()
    local acScale = CCScaleTo:create(0.3, 0, 1)
    acArr:addObject(acScale)
    acArr:addObject(callFunc)
    local seq = CCSequence:create(acArr)
    targetSp:runAction(seq)
end

function acLshgDialog:hideMainUI()

end

function acLshgDialog:showStartAction()
    
    if self.startForbidSp == nil then
        self.startForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
        self.startForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
        self.startForbidSp:setAnchorPoint(ccp(0, 0))
        self.startForbidSp:setPosition(0, 0)
        self.startForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 11)
        self.startForbidSp:setOpacity(0)
        self.bgLayer:addChild(self.startForbidSp)
    else
        do return end
    end
    
    if self.monsterList then
        local function lastOneFinish()
            
            self:refreshBtnBoss(true)
            
            if self and self.bgLayer then
                self.startForbidSp:removeFromParentAndCleanup(true)
                self.startForbidSp = nil
            end
        end
        local callFunc = CCCallFunc:create(lastOneFinish)
        for k, v in pairs(self.monsterList) do
            self:turnAction(v, false)
            local move1 = CCMoveTo:create(0.4, ccp(self.contentBg:getContentSize().width / 2, self.mapBgSp:getPositionY() - 280))
            local delay1 = CCDelayTime:create(0.3)
            local move2 = CCMoveTo:create(0.2, ccp(self.posTb[k].x, self.mapBgSp:getPositionY() - self.posTb[k].y))
            v:runAction(G_getActionSequence({move1, delay1, move2, (k == 6 and callFunc or nil)}))
        end
    end
end
