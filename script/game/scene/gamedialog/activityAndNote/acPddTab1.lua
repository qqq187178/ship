acPddTab1 = commonDialog:new()

function acPddTab1:new(callFun)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.callFun = callFun
    return nc
end

function acPddTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    local acVo = acPddVoApi:getAcVo()
    self:initView()
    -- self:initTableView()
    return self.bgLayer
end

function acPddTab1:initView()
    local acVo = acPddVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local function bgClick(...)
    end
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    
    local function touch(tag, object)
        local sd = smallDialog:new()
        local tabStr = {" ", getlocal("activity_pdd_tab1_notice3",{acVo.startLimit}), " ", getlocal("activity_pdd_tab1_notice2"), " ", getlocal("activity_pdd_tab1_notice1"), " "}
        local dialogLayer = sd:init("TankInforPanel.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 25, nil, nil, nil, true)
        sceneGame:addChild(dialogLayer, self.layerNum + 1)
        dialogLayer:setPosition(ccp(0, 0))
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - 190))
    self.bgLayer:addChild(menuDesc, 1)
    
    local acVo = acPddVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t23)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_pdd_tab1_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 330), nil)
    -- self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, 40))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acPddTab1:eventHandler(handler, fn, idx, cel)
    local cellHeight = 220
    local acVo = acPddVoApi:getAcVo()
    if fn == "numberOfCellsInTableView" then
        return math.ceil(#acVo.shopList / 2)
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_VisibleSizeWidth, cellHeight)
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        for i = 1, 2 do
            local bkg = CCSprite:createWithSpriteFrameName("acPdd_list_bg.png")
            bkg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60, cellHeight))
            bkg:setPosition(ccp(15 + 305 * (i - 1), 5))
            bkg:setAnchorPoint(ccp(0, 0))
            -- bkg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
            cell:addChild(bkg)
            
            local listIdx = idx * 2 + i
            local acVo = acPddVoApi:getAcVo()
            local cfg = acVo.shopList[listIdx]
            
            local function checkTvScroll()
                if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    return true
                else
                    return false
                end
            end
            local rd = cfg.r
            for k2, v2 in pairs(FormatItem(rd, true, true)) do
                local icon, iconScale
                icon, iconScale = G_getItemIcon(v2, 80, true, self.layerNum, checkTvScroll)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0, 0))
                icon:setPosition(15, 115)
                bkg:addChild(icon)
                local numLb = GetTTFLabel("x"..FormatNumber(v2.num), 20)
                numLb:setAnchorPoint(ccp(1, 0))
                numLb:setScale(1 / iconScale)
                numLb:setPosition(icon:getContentSize().width - 5, 0)
                icon:addChild(numLb)
                
                local titleLb = GetTTFLabelWrap(v2.name, G_getLS2(G_t5,18), CCSizeMake(185, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                titleLb:setPosition(ccp(103, cellHeight - 20))
                titleLb:setAnchorPoint(ccp(0, 1))
                -- titleLb:setColor(ccc3(101, 227, 254))
                bkg:addChild(titleLb)
            end
            
            local numsLb = GetTTFLabelWrap(getlocal("activity_pdd_tab1_nums", {acVo.ob[listIdx], cfg.limit}), G_getLS2(G_t23,20), CCSizeMake(185, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentBottom)
            numsLb:setPosition(ccp(103, cellHeight - 103))
            numsLb:setAnchorPoint(ccp(0, 0))
            -- numsLb:setColor(ccc3(101, 227, 254))
            bkg:addChild(numsLb)
            
            local leftGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
            leftGemsSp:setAnchorPoint(ccp(1, 0.5))
            bkg:addChild(leftGemsSp)
            leftGemsSp:setPosition(ccp(65, 86))
            
            local leftCostLb = GetTTFLabel(cfg.price1, 22)
            leftCostLb:setAnchorPoint(ccp(0, 0.5))
            -- leftCostLb:setColor(ccc3(255, 255, 255))
            bkg:addChild(leftCostLb)
            leftCostLb:setPosition(ccp(65, 86))
            
            local function buyCallback(type, page, wz)
                if(type == 1)then
                    self:updateUI()
                elseif(type == 2)then
                    self.callFun(page, wz)
                end
            end
            
            local function buyGems()
                G_closeAllCommonDialog()
                vipVoApi:showRechargeDialog(self.layerNum + 1)
            end
            
            local function directBuy()
                if(checkTvScroll() == false)then
                    return
                end
                PlayEffect(audioCfg.mouseClick)
                
                -- if(playerVoApi:getPlayerLevel() < cfg.num)then
                --     smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_pdd_tab1_condition1", {cfg.num}), 30)
                --     return
                -- end
                
                if(acVo.ob[listIdx] < 1)then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_pdd_tab1_condition2", {cfg.num}), 30)
                    return
                end
                
                if playerVo.gems < cfg.price1 then
                    local num = cfg.price1 - playerVo.gems
                    local smallD = smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {cfg.price1, playerVo.gems, num}), nil, self.layerNum + 1)
                else
                    local max = math.min(acVo.ob[listIdx], math.floor(playerVo.gems / cfg.price1))
                    
                    local td = acPddSmallDialog:new()
                    td:init(self.layerNum + 1, listIdx, max, 0, buyCallback)
                end
            end
            local buyItem1 = GetButtonItem("acPdd_btn3.png", "acPdd_btn4.png", "acPdd_btn3.png", directBuy, 1, getlocal("activity_pdd_tab1_direct_buy", {}), G_getLS2(25,20))
            -- buyItem1:setScale(0.85)
            buyItem1:setAnchorPoint(ccp(0.5, 0.5))
            local buyBtn1 = CCMenu:createWithItem(buyItem1)
            buyBtn1:setPosition(ccp(80, 40))
            buyBtn1:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            bkg:addChild(buyBtn1)
            
            local rightGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
            rightGemsSp:setAnchorPoint(ccp(1, 0.5))
            bkg:addChild(rightGemsSp)
            rightGemsSp:setPosition(ccp(215, 86))
            
            local rightCostLb = GetTTFLabel(cfg.price2, 22)
            rightCostLb:setAnchorPoint(ccp(0, 0.5))
            -- rightCostLb:setColor(ccc3(255, 255, 255))
            bkg:addChild(rightCostLb)
            rightCostLb:setPosition(ccp(215, 86))
            
            local function pddBuy()
                if(checkTvScroll() == false)then
                    return
                end
                PlayEffect(audioCfg.mouseClick)
                
                if(playerVoApi:getPlayerLevel() < cfg.num)then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_pdd_tab1_condition1", {cfg.num}), 30)
                    return
                end
                
                if(acVo.ob[listIdx] < 1)then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_pdd_tab1_condition2", {cfg.num}), 30)
                    return
                end
                
                if(acVo.sl >= acVo.startLimit)then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_pdd_tab1_condition3", {cfg.num}), 30)
                    return
                end
                
                if playerVo.gems < acVo.startCost then
                    local num = acVo.startCost - playerVo.gems
                    local smallD = smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {acVo.startCost, playerVo.gems, num}), nil, self.layerNum + 1)
                else
                    local max = math.min(acVo.ob[listIdx], math.floor(playerVo.gems / acVo.startCost))
                    if(acVo.isUp==0)then
                        max = math.min(acVo.ob[listIdx], cfg.limit)
                    end
                    
                    local td = acPddSmallDialog:new()
                    td:init(self.layerNum + 1, listIdx, max, 1, buyCallback)
                end
            end
            local buyItem2 = GetButtonItem("acPdd_btn1.png", "acPdd_btn2.png", "acPdd_btn1.png", pddBuy, 1, getlocal("activity_pdd_tab1_pdd", {}), G_getLS2(25,20))
            -- buyItem2:setScale(0.85)
            buyItem2:setAnchorPoint(ccp(0.5, 0.5))
            local buyBtn2 = CCMenu:createWithItem(buyItem2)
            buyBtn2:setPosition(ccp(220, 40))
            buyBtn2:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            bkg:addChild(buyBtn2)
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acPddTab1:updateUI()
    local acVo = acPddVoApi:getAcVo()
    
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end

function acPddTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

-------------------------------------------------------------------
acPddSmallDialog = smallDialog:new()

function acPddSmallDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

-- btnType 0直接买 1拼一拼
function acPddSmallDialog:init(layerNum, idx, max, btnType, callback)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png", CCRect(130, 50, 1, 1), touchHander)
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
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width
    
    local acVo = acPddVoApi:getAcVo()
    local cfg = acVo.shopList[idx]
    local award = FormatItem(cfg.r, nil, true)
    local lbNeed = {}
    for j = 1, #award do
        local icon, iconScale = G_getItemIcon(award[j], 100, true, self.layerNum, checkTvScroll, _, _, _, _, _, _, _, true)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(ccp(64 + 116 - 116 * (j - 1), visibleSizeHeight - 126))
        self.bgLayer:addChild(icon)
        if(#award == 1)then
            icon:setPositionX(64)
        end
        
        local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)
        lbNeed[j] = numLabel
    end
    
    local nameLb = GetTTFLabelWrap(award[1].name, 20, CCSizeMake(330, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    nameLb:setPosition(64 + 116 + 20, visibleSizeHeight - 126 + 30)
    nameLb:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(nameLb)

    local midDescLb = GetTTFLabelWrap(getlocal("activity_pdd_small_desc", {0, max}), 20, CCSizeMake(330, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    midDescLb:setPosition(64 + 116 + 20, visibleSizeHeight - 126 - 30)
    midDescLb:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(midDescLb)
    
    local rightGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    rightGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(rightGemsSp)
    rightGemsSp:setPosition(ccp(410, visibleSizeHeight - 360))
    
    local rightCostLb = GetTTFLabel(0, 22)
    rightCostLb:setAnchorPoint(ccp(0, 0.5))
    -- rightCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(rightCostLb)
    rightCostLb:setPosition(ccp(410, visibleSizeHeight - 360))
    
    --------------------------------------------------
    local maxSlider = max
    
    local bgSp = CCSprite:createWithSpriteFrameName("TeamProduceTank_Bg.png");
    bgSp:setAnchorPoint(ccp(0.5, 0.5));
    bgSp:setPosition(480 + (570 / 2 - 63) + 20, visibleSizeHeight - 270);
    self.bgLayer:addChild(bgSp, 1);
    
    local m_numLb = GetTTFLabel(" ", 20)
    m_numLb:setPosition(480 + 20, visibleSizeHeight - 270);
    self.bgLayer:addChild(m_numLb, 2);
    
    local function sliderTouch(handler, object)
        local count = math.floor(object:getValue())
        m_numLb:setString(count)
        for i = 1, #award do
            lbNeed[i]:setString("x"..count * award[1].num)
        end
        midDescLb:setString(getlocal("activity_pdd_small_desc", {count, max}))
        if(btnType == 0)then
            rightCostLb:setString(count * cfg.price1)
        elseif(btnType == 1)then
            if(acVo.isUp == 1)then
                rightCostLb:setString(count * acVo.startCost)
            elseif(acVo.isUp == 0)then
                rightCostLb:setString(acVo.startCost)
            end
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr = CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 = CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    local slider = LuaCCControlSlider:create(spBg, spPr, spPr1, sliderTouch);
    slider:setTouchPriority(-(self.layerNum - 1) * 20 - 4);
    slider:setIsSallow(true);
    slider:setMinimumValue(1.0);
    slider:setMaximumValue(maxSlider);
    slider:setValue(1);
    slider:setPosition(ccp(220, visibleSizeHeight - 270))
    slider:setTag(99)
    self.bgLayer:addChild(slider, 2)
    m_numLb:setString(math.floor(slider:getValue()))
    
    local function touchAdd()
        slider:setValue(slider:getValue() + 1);
    end
    
    local function touchMinus()
        if slider:getValue() - 1 > 0 then
            slider:setValue(slider:getValue() - 1);
        end
    end
    
    local minusSp = LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png", touchMinus)
    minusSp:setPosition(ccp(70 - 35, visibleSizeHeight - 270))
    self.bgLayer:addChild(minusSp, 1)
    minusSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4);
    
    local addSp = LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png", touchAdd)
    addSp:setPosition(ccp(405, visibleSizeHeight - 270))
    self.bgLayer:addChild(addSp, 1)
    addSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4);
    
    --------------------------------------------------
    
    local function listBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        
        if(btnType == 0)then
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.pdd then
                    print_r(sData, "pdd_buy0")
                    acPddVoApi:updata(sData.data.pdd)
                    FormatItem2(sData.data.pdd.r, true, true)
                    playerVoApi:setGems(playerVoApi:getGems() - math.floor(slider:getValue()) * cfg.price1)
                    acPddVoApi:daDian(idx, math.floor(slider:getValue()))
                    callback(1)
                    self:close()
                end
            end
            socketHelper:pdd_buy(idx, btnType, math.floor(slider:getValue()), realSwitchSubTab)
        elseif(btnType == 1)then
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.pdd then
                    print_r(sData, "pdd_buy1")
                    acPddVoApi:updata(sData.data.pdd)
                    
                    if(sData.data.pdd.page == nil)then --没有合适拼单,直接发起拼单成功
                        playerVoApi:setGems(playerVoApi:getGems() - acVo.startCost - (math.floor(slider:getValue()) - 1) * acVo.isUp * acVo.startCost)
                        callback(2)
                        acPddVoApi:daDian(#acVo.shopList + idx, 1)
                        self:close()
                    else -- 有合适的拼单,提示是否去拼单或发起订单
                        local function goJoin(...)
                            callback(2, sData.data.pdd.page, sData.data.pdd.wz)
                            self:close()
                        end
                        
                        local function startPdd(...)
                            local function startPddCallback(fn, data)
                                local ret, sData = base:checkServerData(data)
                                if ret == true and sData.data.pdd then
                                    print_r(sData, "pdd_buy2")
                                    acPddVoApi:updata(sData.data.pdd)
                                    -- FormatItem2(sData.data.pdd.r, true, true)
                                    playerVoApi:setGems(playerVoApi:getGems() - acVo.startCost - (math.floor(slider:getValue()) - 1) * acVo.isUp * acVo.startCost)
                                    acPddVoApi:daDian(#acVo.shopList + idx, 1)
                                    callback(2)
                                    self:close()
                                end
                            end
                            socketHelper:pdd_buy(idx, 2, math.floor(slider:getValue()), startPddCallback)
                        end
                        
                        local smallD = smallDialog:new()
                        smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                            goJoin, getlocal("dialog_title_prompt"), getlocal("activity_pdd_small_notice", {}), nil, self.layerNum + 1, nil, nil, startPdd,
                        getlocal("activity_pdd_small_notice_join"), getlocal("activity_pdd_small_notice_start"))
                    end
                end
            end
            socketHelper:pdd_buy(idx, btnType, math.floor(slider:getValue()), realSwitchSubTab)
        end
    end
    local btnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", listBtnCallback, nil, getlocal("activity_pdd_small_direct_buy"), G_t8)
    if(btnType == 1)then
        btnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", listBtnCallback, nil, getlocal("activity_pdd_small_pdd1"), G_t8)
    end
    -- btnItem:setScaleX(170/btnItem:getContentSize().width)
    -- btnItem:setScaleY(63/btnItem:getContentSize().height)
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(visibleSizeWidth / 2, visibleSizeHeight - 360))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(btnMenu)
end

