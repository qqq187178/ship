-- 配件反应堆 培养
reactorFosterSD = smallDialog:new()
function reactorFosterSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.tagOffset = 518
    nc.dialogWidth = 530
    nc.dialogHeight = 715
    nc.checkSelectTb = {false, false, false, false} -- 选择属性类型
    nc.selectTb = {1, 1} -- 选择培养方式和次数
    
    spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
    
    spriteController:addPlist("public/alienStone/alienStoneImage.plist")
    spriteController:addTexture("public/alienStone/alienStoneImage.pvr.ccz")
    
    spriteController:addPlist("public/platWar/platWarImage.plist")
    spriteController:addTexture("public/platWar/platWarImage.pvr.ccz")
    return nc
end

function reactorFosterSD:dispose()
    
    self.bgLayer = nil
    self = nil
    
    spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
    
    spriteController:removePlist("public/alienStone/alienStoneImage.plist")
    spriteController:removeTexture("public/alienStone/alienStoneImage.pvr.ccz")
    
    spriteController:removePlist("public/platWar/platWarImage.plist")
    spriteController:removeTexture("public/platWar/platWarImage.pvr.ccz")
end

function reactorFosterSD:init(layerNum, parent)
    self.layerNum = layerNum
    self.parent = parent
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer = dialogBg
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        if self.upgradeFlag == true then
            eventDispatcher:dispatchEvent("reactor.main.refresh", {type = {110}})
        end
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil)
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum - 1) * 20 - 5)
    closeBtn:setPosition(ccp(self.dialogWidth - closeBtnItem:getContentSize().width, self.dialogHeight - closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)
    
    local titleLb = GetTTFLabel(getlocal("reactor_foster"), G_getLS(22, 18))
    titleLb:setColor(ccc3(183, 247, 255))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(titleLb)
    
    self:initContent()
    
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
end

function reactorFosterSD:initContent()
    
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.contentBg:setContentSize(CCSize(self.dialogWidth - 4, self.dialogHeight - 50))
    self.contentBg:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:setPosition(self.dialogWidth / 2, self.dialogHeight - 50)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height
    
    local diffY = G_getLS(15, 10)
    
    local effectTitleBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
    effectTitleBg:setAnchorPoint(ccp(0.5, 1))
    effectTitleBg:setPosition(bgWidth / 2, bgHeight - 10)
    self.contentBg:addChild(effectTitleBg)
    
    local effectTitleLb = GetTTFLabelWrap(getlocal("reactor_fosterTarget"), G_getLS(22, 18), CCSizeMake(effectTitleBg:getContentSize().width - 40, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    effectTitleLb:setAnchorPoint(ccp(0.5, 0.5))
    effectTitleLb:setPosition(getCenterPoint(effectTitleBg))
    effectTitleLb:setColor(G_orangeBtnColor)
    effectTitleBg:addChild(effectTitleLb)
    
    local percentStr1, percentStr2 = (reactorVoApi:getConfig("showSuccessRate")[1] * 100), (reactorVoApi:getConfig("showSuccessRate")[2] * 100)
    G_addInfoBtn(effectTitleBg, self.layerNum, ccp(effectTitleBg:getContentSize().width - 40, effectTitleBg:getContentSize().height / 2), 6, "reactor_fosterInfo", {paramTb = {nil, nil, nil, {percentStr1}, {percentStr2}}})
    
    local startPosX = G_getLS(50, 25)
    local startPosY = effectTitleBg:getPositionY() - effectTitleBg:getContentSize().height - diffY
    local cellHeight = 55
    
    local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    blackBg:setContentSize(CCSize(bgWidth, 250))
    blackBg:setAnchorPoint(ccp(0.5, 0))
    blackBg:setPosition(bgWidth / 2, 120)
    self.contentBg:addChild(blackBg)
    
    local fosterTypeLb = GetTTFLabelWrap(getlocal("reactor_fosterType"), G_getLS(22, 18), CCSizeMake(150, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    fosterTypeLb:setAnchorPoint(ccp(0, 0.5))
    fosterTypeLb:setPosition(startPosX, blackBg:getContentSize().height - 40)
    fosterTypeLb:setColor(G_subTitleColor)
    blackBg:addChild(fosterTypeLb)
    
    local fosterTimesLb = GetTTFLabelWrap(getlocal("reactor_fosterTimes"), G_getLS(22, 18), CCSizeMake(fosterTypeLb:getContentSize().width, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    fosterTimesLb:setAnchorPoint(ccp(0, 0.5))
    fosterTimesLb:setPosition(fosterTypeLb:getPositionX(), fosterTypeLb:getPositionY() - fosterTypeLb:getContentSize().height - 40)
    fosterTimesLb:setColor(G_subTitleColor)
    blackBg:addChild(fosterTimesLb)

    local gemIcon, lbPrice = nil, nil
    
    local timesTb = {1, 10, 50, 100} -- 培养次数
    local canFoster = true
    local function computeCostHandler()
        
        local attNum = 0
        for k, v in pairs(self.checkSelectTb) do
            if v == true then
                attNum = attNum + 1
            end
        end
        
        local costProp = self.selectTb[1] == 1 and reactorVoApi:getConfig("nomalTrainProp") or reactorVoApi:getConfig("highTrainProp")
        costProp = FormatItem(costProp)[1]
        
        local times = timesTb[self.selectTb[2]] * attNum

        if gemIcon then
            gemIcon:removeFromParentAndCleanup(true)
            gemIcon = nil
        end
        
        gemIcon = G_getItemIcon(costProp, 45, true, self.layerNum + 1)
        gemIcon:setAnchorPoint(ccp(1, 0.5))
        gemIcon:setScale(0.45)
        gemIcon:setPosition(bgWidth / 2 - 15, blackBg:getContentSize().height - 145 - 37 - 35)
        gemIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        blackBg:addChild(gemIcon)
        
        if lbPrice then
            lbPrice:setString("x "..times)
        else
            lbPrice = GetTTFLabel("x "..times, 22)
            lbPrice:setAnchorPoint(ccp(0, 0.5))
            blackBg:addChild(lbPrice)
        end
        lbPrice:setPosition(gemIcon:getPositionX() + 15, gemIcon:getPositionY())
        
        if reactorVoApi:getPropNum(costProp.key) < times then
            canFoster = false
            lbPrice:setColor(G_PropertyColor22)
        else
            canFoster = true
            lbPrice:setColor(G_PropertyColor18)
        end
    end

    local attKeyCfg = reactorVoApi:getConfig("trainList")
    local attKeyList = superEquipVoApi:getEquipAttUpForShow(attKeyCfg)
    local checkBoxList = {}
    
    local function onSelect(object, fn, tag)
        local attIdx = tag - self.tagOffset
        local attKey = attKeyList[attIdx] and attKeyList[attIdx][1] or ""
        local attValueStr, attStatus = reactorVoApi:getAttValueAndStatus(attKey)
        if attStatus == 1 then
            if self.checkSelectTb[attIdx] == false then
                self.checkSelectTb[attIdx] = true
            else
                self.checkSelectTb[attIdx] = false
            end
            if checkBoxList[attIdx] then
                checkBoxList[attIdx]:setVisible(self.checkSelectTb[attIdx])
            end
            computeCostHandler()
        end
    end
    
    for k, v in pairs(attKeyList) do
        
        local offset = k
        local background = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), onSelect)
        background:setAnchorPoint(ccp(0.5, 1))
        background:setContentSize(CCSizeMake(bgWidth, cellHeight))
        background:setPosition(bgWidth / 2, startPosY - cellHeight * (offset - 1))
        background:setTag(self.tagOffset + k)
        background:setOpacity(0)
        self.contentBg:addChild(background)
        
        local checkBox = LuaCCSprite:createWithSpriteFrameName("alien_stone_check_flag.png", function()end)
        checkBox:setPosition(startPosX + checkBox:getContentSize().width / 2, background:getContentSize().height / 2)
        checkBoxList[k] = checkBox
        checkBox:setVisible(self.checkSelectTb[k])
        background:addChild(checkBox, 2)
        
        local uncheckBox = LuaCCSprite:createWithSpriteFrameName("alien_stone_check_bg.png", function()end)
        uncheckBox:setPosition(checkBox:getPositionX(), checkBox:getPositionY())
        background:addChild(uncheckBox, 1)
        
        local buffCfg = G_getBuffEffectCfgByKey(v[1])
        
        local attIconSp = CCSprite:createWithSpriteFrameName(buffCfg.iconNew)
        attIconSp:setAnchorPoint(ccp(0, 0.5))
        attIconSp:setPosition(checkBox:getPositionX() + checkBox:getContentSize().width / 2 + 20, checkBox:getPositionY())
        attIconSp:setScale(50 / attIconSp:getContentSize().height)
        background:addChild(attIconSp)
        
        local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]), G_getLS(20, 16), CCSizeMake(G_getLS(70, 100), 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        attNameLb:setAnchorPoint(ccp(0, 0.5))
        attNameLb:setPosition(attIconSp:getPositionX() + attIconSp:getContentSize().width * attIconSp:getScale() + 10, checkBox:getPositionY())
        background:addChild(attNameLb)
        
        local attValueStr, attStatus, attValue = reactorVoApi:getAttValueAndStatus(v[1], true)
        local attMaxValue, needLevel, attMaxValueStr = reactorVoApi:getAttMaxValue(v[1])
        
        local valuesStr1, valuesStr2, valueSymbolStr
        if attValueStr == nil then
            valuesStr1 = getlocal("reactor_att_lock", {needLevel})
        else
            valuesStr1 = attValueStr
            if attStatus == 1 then
                valuesStr2 = attMaxValueStr
                valueSymbolStr = getlocal("activity_fqdzz_num", {"", ""})
            end
        end
        
        if valuesStr1 then
            local valueStrLb1 = GetTTFLabel(valuesStr1, G_getLS(18, 16))
            valueStrLb1:setAnchorPoint(ccp(0, 0.5))
            valueStrLb1:setPosition(attNameLb:getPositionX() + attNameLb:getContentSize().width + 5, attNameLb:getPositionY())
            background:addChild(valueStrLb1, 3)
            
            if valueSymbolStr then
                local valueStrLb2 = GetTTFLabel(valueSymbolStr, G_getLS(18, 16))
                valueStrLb2:setAnchorPoint(ccp(0, 0.5))
                valueStrLb2:setPosition(valueStrLb1:getPositionX() + valueStrLb1:getContentSize().width + 5, attNameLb:getPositionY())
                background:addChild(valueStrLb2, 3)
                
                if valuesStr2 then
                    local valueStrLb3 = GetTTFLabel(valuesStr2, G_getLS(18, 16))
                    valueStrLb3:setAnchorPoint(ccp(0, 0.5))
                    valueStrLb3:setPosition(valueStrLb2:getPositionX() + valueStrLb2:getContentSize().width + 5, attNameLb:getPositionY())
                    background:addChild(valueStrLb3, 3)
                    
                    if attStatus == 1 then
                        valueStrLb1:setColor(G_PropertyColor18)
                        valueStrLb3:setColor(G_ColorWhite)
                    end
                end
            end
            
            if attStatus == 0 then
                valueStrLb1:setColor(G_PropertyColor22)
                uncheckBox:setVisible(false)
            end

            if attStatus == 1 then
                background:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
            else
                checkBox:setVisible(false)
                uncheckBox:setVisible(false)
            end
 
            if attStatus == 2 then
                local maxSymbolLb = GetTTFLabel(getlocal("donatePointMax"), G_t5)
                maxSymbolLb:setAnchorPoint(ccp(0, 0.5))
                maxSymbolLb:setPosition(valueStrLb1:getPositionX() + valueStrLb1:getContentSize().width + 10, checkBox:getPositionY())
                maxSymbolLb:setColor(G_PropertyColor18)
                background:addChild(maxSymbolLb)
            end
        end
    end
    
    -- 培养方式
    local arrowBtn = CCMenu:create()
    arrowBtn:setPosition(0, 0)
    arrowBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    blackBg:addChild(arrowBtn)
    
    local fosterFontStr = {{getlocal("reactor_fosterType1"), getlocal("reactor_fosterType2")}, {}, }
    for k = 1, 4 do
        table.insert(fosterFontStr[2], getlocal("activity_newyearseve_prompt1_1", {timesTb[k]}))
    end
    local arrowItemTb = {}
    local fontSelectLbTb = {}
    local function clickArrowHandler(tag)
        local selectType = tag < 3 and 1 or 2
        if tag % 2 == 1 then
            self.selectTb[selectType] = self.selectTb[selectType] - 1
            if self.selectTb[selectType] < 1 then
                self.selectTb[selectType] = 1
            end
        else
            self.selectTb[selectType] = self.selectTb[selectType] + 1
            if self.selectTb[selectType] > #fosterFontStr[selectType] then
                self.selectTb[selectType] = #fosterFontStr[selectType]
            end
        end
        
        for k, v in pairs(self.selectTb) do
            if v <= 1 then
                if k == 1 then
                    arrowItemTb[1]:setEnabled(false)
                    arrowItemTb[2]:setEnabled(true)
                else
                    arrowItemTb[3]:setEnabled(false)
                    arrowItemTb[4]:setEnabled(true)
                end
            elseif v >= #fosterFontStr[k] then
                if k == 1 then
                    arrowItemTb[1]:setEnabled(true)
                    arrowItemTb[2]:setEnabled(false)
                else
                    arrowItemTb[3]:setEnabled(true)
                    arrowItemTb[4]:setEnabled(false)
                end
            else
                arrowItemTb[3]:setEnabled(true)
                arrowItemTb[4]:setEnabled(true)
            end
        end
        
        fontSelectLbTb[selectType]:setString(fosterFontStr[selectType][self.selectTb[selectType]])
        
        computeCostHandler()
    end
    local tagIdx = 1
    for k = 1, 2 do
        
        local arrowItem = GetButtonItem6("platWar_arrow.png", clickArrowHandler)
        arrowItem:setAnchorPoint(ccp(0, 0.5))
        arrowItem:setPosition(fosterTypeLb:getPositionX() + fosterTypeLb:getContentSize().width + 10, k == 1 and fosterTypeLb:getPositionY() or fosterTimesLb:getPositionY())
        arrowBtn:addChild(arrowItem)
        arrowItem:setTag(tagIdx)
        arrowItem:setEnabled(false)
        arrowItemTb[tagIdx] = arrowItem
        tagIdx = tagIdx + 1
        
        local fontBg = LuaCCScale9Sprite:createWithSpriteFrameName("comboBox_blackBg.png", CCRect(13, 13, 2, 2), function()end)
        fontBg:setContentSize(CCSize(170, 35))
        fontBg:setAnchorPoint(ccp(0, 0.5))
        fontBg:setPosition(arrowItem:getPositionX() + arrowItem:getContentSize().width + 10, arrowItem:getPositionY())
        blackBg:addChild(fontBg)
        
        local fosterFontLb = GetTTFLabelWrap(fosterFontStr[k][self.selectTb[k]], G_getLS(20, 16), CCSizeMake(fontBg:getContentSize().width - 10, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        fosterFontLb:setAnchorPoint(ccp(0.5, 0.5))
        fosterFontLb:setPosition(getCenterPoint(fontBg))
        fontBg:addChild(fosterFontLb)
        fontSelectLbTb[k] = fosterFontLb
        
        local arrowItem1 = GetButtonItem6("platWar_arrow.png", clickArrowHandler)
        arrowItem1:setAnchorPoint(ccp(0.5, 0.5))
        arrowItem1:setPosition(fontBg:getPositionX() + fontBg:getContentSize().width + 10 + arrowItem1:getContentSize().width / 2, fontBg:getPositionY())
        arrowBtn:addChild(arrowItem1)
        arrowItem1:setTag(tagIdx)
        arrowItem1:setRotation(180)
        arrowItemTb[tagIdx] = arrowItem1
        tagIdx = tagIdx + 1
    end
    
    local costTitleBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
    costTitleBg:setAnchorPoint(ccp(0.5, 1))
    costTitleBg:setPosition(bgWidth / 2, blackBg:getContentSize().height - 145)
    blackBg:addChild(costTitleBg)
    
    local costTitleLb = GetTTFLabelWrap(getlocal("aiTroops_lb51"), G_getLS(22, 18), CCSizeMake(costTitleBg:getContentSize().width - 40, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    costTitleLb:setAnchorPoint(ccp(0.5, 0.5))
    costTitleLb:setPosition(getCenterPoint(costTitleBg))
    costTitleLb:setColor(G_orangeBtnColor)
    costTitleBg:addChild(costTitleLb)
    
    computeCostHandler()
    
    local function upgradeFun()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local canFosterNum = 0
        for k, v in pairs(attKeyList) do
            local attValueStr, attStatus = reactorVoApi:getAttValueAndStatus(v[1])
            if attStatus == 1 then
                canFosterNum = canFosterNum + 1
            end
        end
        if canFosterNum <= 0 then -- 当前全都max了
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("reactor_fosterPrompt3"), 28)
            do return end
        end
        local att = {}
        local trainAttKeyList = reactorVoApi:getConfig("trainAttr")
        for k, v in pairs(self.checkSelectTb) do
            if v == true then
                table.insert(att, trainAttKeyList[k])
            end
        end
        if #att <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("reactor_fosterPrompt1"), 28)
            do return end
        end
        if canFoster == false then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("noenough_prop1"), 28)
            do return end
        end
        local function requestCallBack(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                self.upgradeFlag = true
                if sData.data.flog then
                    reactorVoApi:showFosterResultSmallDialog(self.layerNum + 1, self, sData.data.flog)
                end
                if self:checkCanRefresh() then
                    self:initContent()
                end
            end
        end
        socketHelper:reactorFoster(requestCallBack, att, timesTb[self.selectTb[2]], self.selectTb[1])
    end
    
    local createItem = GetButtonItem("eliteShip_goldBtn.png", "eliteShip_goldBtnDown.png", "eliteShip_goldBtnDown.png", upgradeFun, 11, getlocal("reactor_foster"), G_getLS(22, 16))
    createItem:setPosition(self.dialogWidth / 2, 40)
    
    local createMenu = CCMenu:createWithItem(createItem)
    createMenu:setPosition(0, 0)
    createMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.contentBg:addChild(createMenu)
    
    local leftTimes, maxTimes = reactorVoApi:getDailyFosterTimes()
    local leftTimesLb = GetTTFLabelWrap(getlocal("reactor_fosterLeftTimes", {leftTimes, maxTimes}), G_getLS(20, 16), CCSizeMake(bgWidth - 50, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    leftTimesLb:setPosition(createItem:getPositionX(), createItem:getPositionY() + createItem:getContentSize().height / 2 + 20)
    self.contentBg:addChild(leftTimesLb)
end
