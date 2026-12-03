acCleanmirrorTab2 = commonDialog:new()

function acCleanmirrorTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.leftType = 0 -- 0:未选择 1-4:A组 5:B组
    self.rightType = 0 -- 0:未选择 1-4:A组 5:B组
    
    return nc
end

function acCleanmirrorTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acCleanmirrorTab2:getHeroHidBySid(sid)
    for k, v in pairs(heroCfg.soul2hero) do
        if(sid == k)then
            return v
        end
    end
end

function acCleanmirrorTab2:initTableView()
    local acVo = acCleanmirrorVoApi:getAcVo()
    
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
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_cleanmirror_tab2_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local tabStr = {" ", getlocal("activity_cleanmirror_tab2_notice2"), " ", getlocal("activity_cleanmirror_tab2_notice1"), " "}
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
    
    local names = {}
    for i = 1, 4 do
        table.insert(names, getlocal(heroListCfg[self:getHeroHidBySid(Split(acVo.heroA[i], "_")[2])].heroName))
    end
    for i = 1, 2 do
        table.insert(names, getlocal(heroListCfg[self:getHeroHidBySid(Split(acVo.heroB[1], "_")[2])].heroName))
    end
    for i = 1, 4 do
        table.insert(names, getlocal(heroListCfg[self:getHeroHidBySid(Split(acVo.heroA[i], "_")[2])].heroName))
    end
    local midDescLb = GetTTFLabelWrap(getlocal("activity_cleanmirror_tab2_mid_desc", names), G_getLS(22,18), CCSizeMake(460, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    midDescLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(midDescLb)
    midDescLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 340))
    
    local timesNumLb = GetTTFLabel(getlocal("activity_cleanmirror_tab2_left_times", {acVo.ex, acVo.exLimit}), 22)
    timesNumLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(timesNumLb)
    timesNumLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 420))
    self.timesNumLb = timesNumLb
    
    -------------------------------------------------------------------
    -- param1:兑换类型 param2:下标
    local function getExchangeType()
        if(self.leftType == 0 or self.rightType == 0)then
            return 0, 0
        elseif(self.leftType >= 1 and self.leftType <= 4)then --左兑换右
            return 1, self.leftType, acVo.exCost1
        elseif(self.leftType > 4 and self.rightType ~= 0)then --右兑换左
            return 2, self.rightType, acVo.exCost2
        end
    end
    
    local oneGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(165, 125))
    
    local oneCostLb = GetTTFLabel("0", 22)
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
        
        local curEx, curId, curNeed = getExchangeType()
        if(curEx == 0 or curId == 0)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_cleanmirror_tab2_click"), 30)
            return
        end
        
        local heroIconSid
        if(self.leftType >= 1 and self.leftType <= 4)then
            heroIconSid = Split(acVo.heroA[self.leftType], "_")[2]
            if(heroVoApi:getSoulNumListBySid(heroIconSid) < acVo.exchangeNum1[self.leftType])then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_cleanmirror_not_enough"), 30)
                return
            end
        elseif(self.leftType > 4)then
            heroIconSid = Split(acVo.heroB[1], "_")[2]
            if(heroVoApi:getSoulNumListBySid(heroIconSid) < 1)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_cleanmirror_not_enough"), 30)
                return
            end
        end
        
        if(acVo.ex >= acVo.exLimit)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_cleanmirror_today_no_times"), 30)
            return
        end
        
        local function cleanmirrorExchange()
            local function cleanmirrorExchangeCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "cleanmirrorExchangeCallback")
                if ret == true then
                    -- local oldData = acVo.l1
                    acVo:updateSpecialData(sData.data.cleanmirror)
                    local award = {}
                    for k, v in pairs(FormatItem(sData.data.cleanmirror.reward)) do
                        local obj = v--FormatItem(v)[1]
                        table.insert(award, obj)
                        -- if obj.type == "h" then
                        --     heroVoApi:addSoul(obj.key, tonumber(obj.num))
                        -- else
                        --     G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        -- end
                    end
                    
                    playerVoApi:setGems(playerVoApi:getGems() - curNeed)
                    if(curEx == 1)then
                        acCleanmirrorVoApi:daDian(5)
                    elseif(curEx == 2)then
                        acCleanmirrorVoApi:daDian(6)
                    end
                    
                    local function callback(...)
                        G_showRewardTip(award, true)
                        self.multiCostBtn:setEnabled(true)
                        self.oneCostBtn:setEnabled(true)
                        self:updateUI()
                    end
                    
                    callback()
                    -- self:play(oldData, callback)
                end
            end
            socketHelper:cleanmirror_exchange(curEx, 1, curId, cleanmirrorExchangeCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end
        
        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function touchBuy()
            cleanmirrorExchange()
        end
        
        if playerVo.gems < tonumber(curNeed) then
            local num = tonumber(curNeed) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(curNeed), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end
    local oneCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", oneCost, 6, getlocal("activity_cleanmirror_exchange_one"), 22, 7)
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
    
    local tenCostLb = GetTTFLabel("0", 22)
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
        
        local curEx, curId = getExchangeType()
        if(curEx == 0 or curId == 0)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_cleanmirror_tab2_click"), 30)
            return
        end
        
        local heroIconSid
        if(self.leftType >= 1 and self.leftType <= 4)then
            heroIconSid = Split(acVo.heroA[self.leftType], "_")[2]
            if(heroVoApi:getSoulNumListBySid(heroIconSid) < acVo.exchangeNum1[self.leftType])then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_cleanmirror_not_enough"), 30)
                return
            end
        elseif(self.leftType > 4)then
            heroIconSid = Split(acVo.heroB[1], "_")[2]
            if(heroVoApi:getSoulNumListBySid(heroIconSid) < 1)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_cleanmirror_not_enough"), 30)
                return
            end
        end
        
        if(acVo.ex >= acVo.exLimit)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_cleanmirror_today_no_times"), 30)
            return
        end
        
        local gemsNeedNum = 0
        if(self.leftType < 1)then
        elseif(self.leftType <= 4)then -- A换B
            gemsNeedNum = math.max(acVo.exCost1, acVo.exCost1 * math.min((acVo.exLimit - acVo.ex), math.floor(heroVoApi:getSoulNumListBySid(heroIconSid) / acVo.exchangeNum1[self.leftType])))
        else -- B换A
            gemsNeedNum = math.max(acVo.exCost2, acVo.exCost2 * math.min((acVo.exLimit - acVo.ex), heroVoApi:getSoulNumListBySid(heroIconSid)))
        end
        
        local function cleanmirrorExchange()
            local function cleanmirrorExchangeCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "cleanmirrorExchangeCallback")
                if ret == true then
                    -- local oldData = acVo.l1
                    acVo:updateSpecialData(sData.data.cleanmirror)
                    local award = {}
                    for k, v in pairs(FormatItem(sData.data.cleanmirror.reward)) do
                        local obj = v--FormatItem(v)[1]
                        table.insert(award, obj)
                        -- if obj.type == "h" then
                        --     heroVoApi:addSoul(obj.key, tonumber(obj.num))
                        -- else
                        --     G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        -- end
                    end
                    
                    playerVoApi:setGems(playerVoApi:getGems() - gemsNeedNum)
                    if(curEx == 1)then
                        acCleanmirrorVoApi:daDian(5, math.min((acVo.exLimit - acVo.ex), math.floor(heroVoApi:getSoulNumListBySid(heroIconSid) / acVo.exchangeNum1[self.leftType])))
                    elseif(curEx == 2)then
                        acCleanmirrorVoApi:daDian(6, math.min((acVo.exLimit - acVo.ex), heroVoApi:getSoulNumListBySid(heroIconSid)))
                    end
                    
                    local function callback(...)
                        G_showRewardTip(award, true)
                        self.multiCostBtn:setEnabled(true)
                        self.oneCostBtn:setEnabled(true)
                        self:updateUI()
                    end
                    
                    callback()
                    -- self:play(oldData, callback)
                end
            end
            socketHelper:cleanmirror_exchange(curEx, 2, curId, cleanmirrorExchangeCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end
        
        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function touchBuy()
            cleanmirrorExchange()
        end
        
        if playerVo.gems < tonumber(gemsNeedNum) then
            local num = tonumber(gemsNeedNum) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(gemsNeedNum), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end
    local multiCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", multiCost, 8, getlocal("activity_cleanmirror_exchange_all"), 22, 9)
    multiCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    multiCostBtn:setScale(0.9)
    self.multiCostBtn = multiCostBtn
    local multiCostMenu = CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    multiCostMenu:setPosition(ccp(480, 75))
    self.bgLayer:addChild(multiCostMenu)
    
    -------------------------------------------------------------------
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local leftNoticeLb = GetTTFLabel(getlocal("activity_cleanmirror_tab2_click"), G_t5)
    leftNoticeLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(leftNoticeLb)
    leftNoticeLb:setPosition(ccp(190, G_VisibleSizeHeight - 500 - 50-yPosOffset/2))
    
    local rightNoticeLb = GetTTFLabel(getlocal("activity_cleanmirror_tab2_can_get"), G_t5)
    rightNoticeLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(rightNoticeLb)
    rightNoticeLb:setPosition(ccp(G_VisibleSizeWidth - 190, G_VisibleSizeHeight - 500 - 50-yPosOffset/2))
    
    local midNoticeLb = GetTTFLabel(getlocal("activity_cleanmirror_tab2_scale"), G_t5)
    midNoticeLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(midNoticeLb)
    midNoticeLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 580 - 50-yPosOffset/2))
    
    local scaleLb = GetTTFLabel("0 : 0", G_t5)
    scaleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(scaleLb)
    scaleLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 620 - 50-yPosOffset/2))
    self.scaleLb = scaleLb
    
    -------------------------------------------------------------------
    local function showSmallDialog()
        PlayEffect(audioCfg.mouseClick)
        local function callback(leftType)
            self.leftType = leftType
            if(self.leftType >= 1 and self.leftType <= 4)then
                self.rightType = 5
            elseif(self.leftType > 4)then
                self.rightType = 1
            end
            self:updateUI()
        end
        
        local td = acCleanmirrorSmallDialog:new()
        td:init(self.layerNum + 1, 1 + 1, callback)
    end
    local leftIconBg = LuaCCSprite:createWithSpriteFrameName("Icon_BG.png", showSmallDialog)
    leftIconBg:setScaleX(120 / leftIconBg:getContentSize().width)
    leftIconBg:setScaleY(120 / leftIconBg:getContentSize().height)
    leftIconBg:setPosition(ccp(190, G_VisibleSizeHeight - 580 - 50-yPosOffset/2))
    leftIconBg:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(leftIconBg)
    
    local plusSp = CCSprite:createWithSpriteFrameName("acCleanmirror_plus.png")
    -- plusSp:setAnchorPoint(ccp(0, 0))
    plusSp:setPosition(ccp(190, G_VisibleSizeHeight - 580 - 50-yPosOffset/2))
    self.bgLayer:addChild(plusSp,1)
    self.plusSp = plusSp
    self.plusSp:setVisible(true)
    
    local function changeRightIcon()
        PlayEffect(audioCfg.mouseClick)
        if(self.leftType <= 4)then
            return
        end
        if(self.rightType == 4)then
            self.rightType = 1
        else
            self.rightType = self.rightType + 1
        end
        
        self:updateUI()
    end
    local rightIconBg = LuaCCSprite:createWithSpriteFrameName("Icon_BG.png", changeRightIcon)
    rightIconBg:setScaleX(120 / rightIconBg:getContentSize().width)
    rightIconBg:setScaleY(120 / rightIconBg:getContentSize().height)
    rightIconBg:setPosition(ccp(G_VisibleSizeWidth - 190, G_VisibleSizeHeight - 580 - 50-yPosOffset/2))
    rightIconBg:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(rightIconBg)
    
    local switchSp = CCSprite:createWithSpriteFrameName("acCleanmirror_switch.png")
    switchSp:setAnchorPoint(ccp(0, 0))
    switchSp:setPosition(ccp(G_VisibleSizeWidth - 190 - 60, G_VisibleSizeHeight - 580 - 60 - 50-yPosOffset/2))
    self.bgLayer:addChild(switchSp, 10)
    switchSp:setScale(0.5)
    switchSp:setVisible(false)
    self.switchSp = switchSp
end

function acCleanmirrorTab2:updateUI()
    local acVo = acCleanmirrorVoApi:getAcVo()
    print(self.leftType, self.rightType)
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local leftHeroSid
    for i = 1, 2 do
        local sp = tolua.cast(self.bgLayer:getChildByTag(10000 + i), "CCSprite")
        if(sp)then
            sp:removeFromParentAndCleanup(true)
        end
        
        local sp = tolua.cast(self.bgLayer:getChildByTag(60000 + i), "CCSprite")
        if(sp)then
            sp:removeFromParentAndCleanup(true)
        end
        
        local curType = self.leftType
        if(i == 2)then
            curType = self.rightType
        end
        
        local heroIcon, heroIconSid
        if(curType == 0)then
            heroIcon = CCSprite:createWithSpriteFrameName("Icon_BG.png")
            self.plusSp:setVisible(true)
        elseif(curType >= 1 and curType <= 4)then
            heroIconSid = Split(acVo.heroA[curType], "_")[2]
            heroIcon = heroVoApi:getHeroIcon(heroIconSid)
            self.plusSp:setVisible(false)
        elseif(curType > 4)then
            heroIconSid = Split(acVo.heroB[1], "_")[2]
            heroIcon = heroVoApi:getHeroIcon(heroIconSid)
            self.plusSp:setVisible(false)
        end
        heroIcon:setPosition(ccp(190 + 260 * (i - 1), G_VisibleSizeHeight - 580 - 50-yPosOffset/2))
        self.bgLayer:addChild(heroIcon)
        local iconScale = 120 / heroIcon:getContentSize().width
        heroIcon:setScale(iconScale)
        heroIcon:setTag(10000 + i)
        
        if(curType ~= 0)then
            local function heroInfo(tag, object)
                require "luascript/script/game/scene/gamedialog/activityAndNote/acHuoxianmingjiangHeroInfoDialog"
                local td = acHuoxianmingjiangHeroInfoDialog:new(self:getHeroHidBySid(heroIconSid), 4)
                local dialog = td:init("PanelHeaderPopup.png", self.layerNum + 1, CCRect(168, 86, 10, 10), CCSizeMake(600, 800), getlocal("report_hero_message"))
                sceneGame:addChild(dialog, self.layerNum + 1)
            end
            local heroInfoBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", heroInfo, 8, getlocal("world_scene_info"), 25, 9)
            heroInfoBtn:setAnchorPoint(ccp(0.5, 0.5))
            heroInfoBtn:setScale(120 / heroInfoBtn:getContentSize().width)
            -- heroInfoBtn:setScaleY(60 / heroInfoBtn:getContentSize().height)
            local heroInfoMenu = CCMenu:createWithItem(heroInfoBtn)
            heroInfoMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
            heroInfoMenu:setPosition(ccp(190 + 260 * (i - 1), G_VisibleSizeHeight - 580 - 60 - 40 - 50-yPosOffset/2))
            heroInfoMenu:setTag(60000 + i)
            self.bgLayer:addChild(heroInfoMenu)
        end
        
        if(i == 1)then
            if(heroIconSid)then
                local soulNum = heroVoApi:getSoulNumListBySid(heroIconSid)
                local leftNumLb = GetTTFLabel("x"..soulNum, 20 / iconScale)
                leftNumLb:setAnchorPoint(ccp(1, 0))
                leftNumLb:setPosition(heroIcon:getContentSize().width - 10, 5)
                heroIcon:addChild(leftNumLb, 2)
                
                local rightNumBg = LuaCCScale9Sprite:createWithSpriteFrameName("acCleanmirror_num_bg.png", CCRect(1, 1, 8, 8), function()end)
                rightNumBg:setContentSize(CCSizeMake(leftNumLb:getContentSize().width, leftNumLb:getContentSize().height))
                rightNumBg:setAnchorPoint(ccp(1, 0))
                rightNumBg:setPosition(heroIcon:getContentSize().width - 10, 5)
                heroIcon:addChild(rightNumBg, 1)
                
                local needNum = 0
                if(self.leftType > 4)then
                    needNum = 1
                else
                    needNum = acVo.exchangeNum1[self.leftType]
                end
                if(soulNum < needNum)then
                    leftNumLb:setColor(G_notOwnedColor)
                else
                    leftNumLb:setColor(G_ownedColor)
                end
            end
            leftHeroSid = heroIconSid
        elseif(i == 2)then
            local rightNum = 0
            if(self.leftType < 1)then
            elseif(self.leftType <= 4)then --A换B
                rightNum = math.min((acVo.exLimit - acVo.ex), math.floor(heroVoApi:getSoulNumListBySid(leftHeroSid) / acVo.exchangeNum1[self.leftType]))
            else -- B换A
                rightNum = math.min((acVo.exLimit - acVo.ex) * acVo.exchangeNum2[self.rightType], heroVoApi:getSoulNumListBySid(leftHeroSid) * acVo.exchangeNum2[self.rightType])
            end
            if(heroIconSid)then
                local rightNumLb = GetTTFLabel("x"..rightNum, 20 / iconScale)
                rightNumLb:setAnchorPoint(ccp(1, 0))
                rightNumLb:setPosition(heroIcon:getContentSize().width - 10, 5)
                heroIcon:addChild(rightNumLb, 2)
                
                local rightNumBg = LuaCCScale9Sprite:createWithSpriteFrameName("acCleanmirror_num_bg.png", CCRect(1, 1, 8, 8), function()end)
                rightNumBg:setContentSize(CCSizeMake(rightNumLb:getContentSize().width, rightNumLb:getContentSize().height))
                rightNumBg:setAnchorPoint(ccp(1, 0))
                rightNumBg:setPosition(heroIcon:getContentSize().width - 10, 5)
                heroIcon:addChild(rightNumBg, 1)
            end
        end
    end
    
    local leftNeed, rightNeed = 0, 0
    local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9), "CCLabelTTF")
    if(self.leftType < 1)then
        btnLbMulti:setString(getlocal("activity_cleanmirror_exchange_all", {0}))
        self.switchSp:setVisible(false)
    elseif(self.leftType <= 4)then -- A换B
        self.oneCostLb:setString(acVo.exCost1)
        self.tenCostLb:setString(math.max(acVo.exCost1, acVo.exCost1 * math.min((acVo.exLimit - acVo.ex), math.floor(heroVoApi:getSoulNumListBySid(leftHeroSid) / acVo.exchangeNum1[self.leftType]))))
        self.scaleLb:setString(acVo.exchangeNum1[self.leftType] .. " : 1")
        leftNeed, rightNeed = acVo.exCost1, math.max(acVo.exCost1, acVo.exCost1 * math.min((acVo.exLimit - acVo.ex), math.floor(heroVoApi:getSoulNumListBySid(leftHeroSid) / acVo.exchangeNum1[self.leftType])))
        btnLbMulti:setString(getlocal("activity_cleanmirror_exchange_all", {math.min((acVo.exLimit - acVo.ex), math.floor(heroVoApi:getSoulNumListBySid(leftHeroSid) / acVo.exchangeNum1[self.leftType]))}))
        self.switchSp:setVisible(false)
    else -- B换A
        self.oneCostLb:setString(acVo.exCost2)
        self.tenCostLb:setString(math.max(acVo.exCost2, acVo.exCost2 * math.min((acVo.exLimit - acVo.ex), heroVoApi:getSoulNumListBySid(leftHeroSid))))
        self.scaleLb:setString("1 : "..acVo.exchangeNum2[self.rightType])
        leftNeed, rightNeed = acVo.exCost2, math.max(acVo.exCost2, acVo.exCost2 * math.min((acVo.exLimit - acVo.ex), heroVoApi:getSoulNumListBySid(leftHeroSid)))
        btnLbMulti:setString(getlocal("activity_cleanmirror_exchange_all", {math.min((acVo.exLimit - acVo.ex), heroVoApi:getSoulNumListBySid(leftHeroSid))}))
        self.switchSp:setVisible(true)
    end
    
    if(playerVo.gems < leftNeed)then
        self.oneCostLb:setColor(G_notOwnedColor)
    else
        self.oneCostLb:setColor(G_ownedColor)
    end
    
    if(playerVo.gems < rightNeed)then
        self.tenCostLb:setColor(G_notOwnedColor)
    else
        self.tenCostLb:setColor(G_ownedColor)
    end
    
    self.timesNumLb:setString(getlocal("activity_cleanmirror_tab2_left_times", {acVo.ex, acVo.exLimit}))
end

function acCleanmirrorTab2:tick()
    local acVo = acCleanmirrorVoApi:getAcVo()
    if(G_getWeeTs(base.serverTime) ~= acVo.rt)then
        acVo.ex = 0
        acVo.rt = G_getWeeTs(base.serverTime)
    end
end

function acCleanmirrorTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

-------------------------------------------------------------------
acCleanmirrorSmallDialog = smallDialog:new()

function acCleanmirrorSmallDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acCleanmirrorSmallDialog:init(layerNum, idx, callback)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(580, 450)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("dailyAnswer_tab1_btn"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height - 40
    local visibleSizeWidth = self.bgLayer:getContentSize().width
    
    local descLb = GetTTFLabelWrap(getlocal("activity_cleanmirror_small_desc"), G_getLS(G_t4,20), CCSizeMake(460, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(descLb)
    descLb:setPosition(ccp(visibleSizeWidth / 2, visibleSizeHeight - 50))
    
    local acVo = acCleanmirrorVoApi:getAcVo()
    for k, v in pairs(acVo.heroA) do
        local infos = Split(v, "_")
        local soulNum = heroVoApi:getSoulNumListBySid(infos[2])
        
        local function heroCallback(...)
            if(soulNum < acVo.exchangeNum1[k])then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_cleanmirror_small_notice"), 30)
                return
            end
            callback(k)
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_cleanmirror_change_notice"), 30)
            self:close()
        end
        local heroIcon = heroVoApi:getHeroIcon(infos[2], _, _, heroCallback)
        local iconScale = 100 / heroIcon:getContentSize().width
        heroIcon:setPosition(ccp(116 + 116 * (k - 1), visibleSizeHeight - 165))
        self.bgLayer:addChild(heroIcon)
        heroIcon:setTouchPriority(-(layerNum - 1) * 20 - 2)
        heroIcon:setScale(iconScale)
        
        local numLabel = GetTTFLabel("x"..soulNum, 20 / iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(heroIcon:getContentSize().width - 10, 5)
        heroIcon:addChild(numLabel, 2)
        
        local rightNumBg = LuaCCScale9Sprite:createWithSpriteFrameName("acCleanmirror_num_bg.png", CCRect(1, 1, 8, 8), function()end)
        rightNumBg:setContentSize(CCSizeMake(numLabel:getContentSize().width, numLabel:getContentSize().height))
        rightNumBg:setAnchorPoint(ccp(1, 0))
        rightNumBg:setPosition(heroIcon:getContentSize().width - 10, 5)
        heroIcon:addChild(rightNumBg, 1)
        
        local needLb = GetTTFLabel(getlocal("activity_cleanmirror_small_need", {acVo.exchangeNum1[k]}), G_getLS(G_t5,18))
        needLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(needLb)
        needLb:setPosition(ccp(116 + 116 * (k - 1), visibleSizeHeight - 100))
        
        if(soulNum < acVo.exchangeNum1[k])then
            numLabel:setColor(G_notOwnedColor)
        else
            numLabel:setColor(G_ownedColor)
        end
    end
    
    for k, v in pairs(acVo.heroB) do
        local infos = Split(v, "_")
        local soulNum = heroVoApi:getSoulNumListBySid(infos[2])
        
        local function heroCallback(...)
            if(soulNum < 1)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_cleanmirror_small_notice"), 30)
                return
            end
            callback(5)
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_cleanmirror_change_notice"), 30)
            self:close()
        end
        local heroIcon = heroVoApi:getHeroIcon(infos[2], _, _, heroCallback)
        local iconScale = 100 / heroIcon:getContentSize().width
        heroIcon:setPosition(ccp(visibleSizeWidth / 2 + 116 * (k - 1), visibleSizeHeight - 330))
        self.bgLayer:addChild(heroIcon)
        heroIcon:setTouchPriority(-(layerNum - 1) * 20 - 2)
        heroIcon:setScale(iconScale)
        
        local numLabel = GetTTFLabel("x"..soulNum, 20 / iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(heroIcon:getContentSize().width - 10, 5)
        heroIcon:addChild(numLabel, 2)
        
        local rightNumBg = LuaCCScale9Sprite:createWithSpriteFrameName("acCleanmirror_num_bg.png", CCRect(1, 1, 8, 8), function()end)
        rightNumBg:setContentSize(CCSizeMake(numLabel:getContentSize().width, numLabel:getContentSize().height))
        rightNumBg:setAnchorPoint(ccp(1, 0))
        rightNumBg:setPosition(heroIcon:getContentSize().width - 10, 5)
        heroIcon:addChild(rightNumBg, 1)
        
        local needLb = GetTTFLabel(getlocal("activity_cleanmirror_small_need", {1}), G_getLS(G_t5,18))
        needLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(needLb)
        needLb:setPosition(ccp(visibleSizeWidth / 2 + 116 * (k - 1), visibleSizeHeight - 265))
        
        if(soulNum < 1)then
            numLabel:setColor(G_notOwnedColor)
        else
            numLabel:setColor(G_ownedColor)
        end
    end
end
