acGejptTab3 = commonDialog:new()

function acGejptTab3:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.page = 1
    
    return nc
end

function acGejptTab3:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initView()
    -- self:initTableView()
    return self.bgLayer
end

function acGejptTab3:initView()
    local acVo = acGejptVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local acVo = acGejptVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local fsize = 20
    local timeLb1 = G_addLb(self.bgLayer, ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 175), getlocal("activity_timeLabel"), fsize, {anchorCcp=ccp(0.5, 0.5), fColor=G_subTitleColor})
    local timeLb2 = G_addLb(self.bgLayer, ccp(G_getPx(timeLb1), G_getPy(timeLb1)-G_getH(timeLb1)/2-5), timeStr, fsize, {anchorCcp=ccp(0.5, 1)})
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 50), getlocal("activity_v" .. acVo.appear .. "_gejpt_tab3_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 300))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setColor(ccc3(255, 227, 122))
    desLabel:setFontSize(20)

    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-35, G_SH-195), 3, "activity_v" .. acVo.appear .. "_gejpt_tab3_notice",{childNum=3,touchNum=5,anchorCcp=ccp(0.5,0.5)})
    
    ----------------------------------------------------------------
    
    local midTitleBg = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-370), "acGejpt_tab3_bg1.png", {anchorCcp=ccp(0.5, 1), childNum=1, layerNum=self.layerNum, touchNum=2})
    local midTitleLb = G_addLb(midTitleBg, getCenterPoint(midTitleBg), getlocal("activity_v" .. acVo.appear .. "_gejpt_tab3_title1"), 20, {anchorCcp=ccp(0.5, 0.5)})
    
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv1 = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 40, 210), nil)
    self.tv1:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.tv1:setAnchorPoint(ccp(0, 0))
    self.tv1:setPosition(ccp(20, G_VisibleSizeHeight - 630))
    self.tv1:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv1, 2)
    
    ----------------------------------------------------------------
    local midTitleBg2 = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-690), "acGejpt_tab3_bg2.png", {anchorCcp=ccp(0.5, 1), childNum=1, layerNum=self.layerNum, touchNum=2})
    local midTitleLb2 = G_addLb(midTitleBg2, getCenterPoint(midTitleBg2), getlocal("activity_v" .. acVo.appear .. "_gejpt_tab3_title2"), 20, {anchorCcp=ccp(0.5, 0.5)})
    
    local scoreLb = GetTTFLabel(getlocal("serverwar_reward_desc2", {acVo.pscore}), G_t18)
    scoreLb:setAnchorPoint(ccp(1, 0.5))
    scoreLb:setPosition(ccp(G_VisibleSizeWidth - 20, G_getPy(midTitleBg2)-G_getH(midTitleBg2)/2))
    self.bgLayer:addChild(scoreLb)
    self.scoreLb = scoreLb
    
    local function callBack(...)
        return self:eventHandler2(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv2 = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 40, 210), nil)
    self.tv2:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.tv2:setAnchorPoint(ccp(0, 0))
    self.tv2:setPosition(ccp(20, G_VisibleSizeHeight - 950))
    self.tv2:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv2, 2)
end

function acGejptTab3:eventHandler1(handler, fn, idx, cel)
    local cfg = {gejpt = {{gejpt_a1 = 1, index = 1}, {gejpt_a2 = 1, index = 2}, {gejpt_a3 = 1, index = 3}, {gejpt_a4 = 1, index = 4}, {gejpt_a5 = 1, index = 5}, {gejpt_a6 = 1, index = 6}}}
    local showList = FormatItem(cfg, nil, true)
    if fn == "numberOfCellsInTableView" then
        return SizeOfTable(showList)
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(182, 210)
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local bkg = CCSprite:createWithSpriteFrameName("acGejpt_itemBg.png")
        bkg:setPosition(ccp(5, 0))
        bkg:setAnchorPoint(ccp(0, 0))
        cell:addChild(bkg)
        
        local acVo = acGejptVoApi:getAcVo()
        local award = showList[idx + 1]
        local iconY = 110
        local function checkTvScroll()
            if self.tv1:getScrollEnable() == true and self.tv1:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        local icon, iconScale, iconBg = G_getItemIcon(award, 100, true, self.layerNum, checkTvScroll)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setPosition(91, iconY)
        cell:addChild(icon)
        icon:setOpacity(0)
        iconBg:setOpacity(0)
        
        local picIcon = CCSprite:createWithSpriteFrameName("acGejpt_gejpt_a" .. idx + 1 .. "_" .. acVo.appear .. ".png")
        picIcon:setAnchorPoint(ccp(0.5, 0.5))
        picIcon:setPosition(91, iconY)
        cell:addChild(picIcon)
        
        local picLbBg = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_cardFrame.png", CCRect(1, 1, 8, 8), function()end)
        picLbBg:setAnchorPoint(ccp(1, 0))
        picLbBg:setPosition(ccp(picIcon:getContentSize().width - 15, 15))
        picIcon:addChild(picLbBg)
        picLbBg:setContentSize(CCSizeMake(30, 18))

        local numLabel = GetTTFLabel("x"..award.num, 18)
        numLabel:setAnchorPoint(ccp(0.5, 0.5))
        numLabel:setPosition(getCenterPoint(picLbBg))
        picLbBg:addChild(numLabel, 1)
        
        local costY = 50
        local oneGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        oneGemsSp:setAnchorPoint(ccp(1, 0.5))
        cell:addChild(oneGemsSp)
        oneGemsSp:setPosition(ccp(92, costY))
        
        local oneCostLb = GetTTFLabel(acVo.gemCost[idx + 1], 22)
        oneCostLb:setAnchorPoint(ccp(0, 0.5))
        oneCostLb:setColor(ccc3(255, 255, 255))
        cell:addChild(oneCostLb)
        oneCostLb:setPosition(ccp(92, costY))
        
        local function directBuy()
            if(checkTvScroll() == false)then
                return
            end
            PlayEffect(audioCfg.mouseClick)
            
            if(playerVoApi:getGems() < acVo.gemCost[idx + 1])then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("notEnoughGem"), 30)
                return
            end
            
            local function buyCallback(useNum)
                local function getRewardCallback(fn, serverdata)
                    local ret, sData = base:checkServerData(serverdata)
                    if ret == true then
                        acVo:updateSpecialData(sData.data.gejpt)
                        FormatItem2(sData.data.gejpt.reward, true, true)
                        -- smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("serverwar_get_point")..sData.data.gejpt.getscore, 30)
                        acGejptVoApi:daDian(#acVo.signList + #acVo.taskList1 + #acVo.taskList2 + #acVo.puzzleItem + idx + 1, useNum)
                        playerVoApi:setGems(playerVoApi:getGems() - useNum * acVo.gemCost[idx + 1])
                        self:updateUI()
                    end
                end
                socketHelper:gejpt_buy(idx + 1, useNum, getRewardCallback)
            end
            
            local td = acGejptSmallDialog:new()
            local params = {layerNum = self.layerNum + 1, titleStr = "", width = 540, height = 592, noTouch=true, itemIdx=idx + 1, buyCallback=buyCallback, windowType=2, maxBuyNum=math.min(math.floor(playerVoApi:getGems() / acVo.gemCost[idx + 1]), 100)}
            td:init(params)
        end
        local buyItem1 = GetButtonItem("acGejpt_btn1.png", "acGejpt_btn1.png", "acGejpt_btn1.png", directBuy, 1, getlocal("buy", {}), 25)
        buyItem1:setAnchorPoint(ccp(0.5, 0))
        local buyBtn1 = CCMenu:createWithItem(buyItem1)
        buyBtn1:setPosition(ccp(G_getW(bkg)/2, 0))
        buyBtn1:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        bkg:addChild(buyBtn1)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acGejptTab3:eventHandler2(handler, fn, idx, cel)
    local cfg = {gejpt = {{gejpt_a1 = 1, index = 1}, {gejpt_a2 = 1, index = 2}, {gejpt_a3 = 1, index = 3}, {gejpt_a4 = 1, index = 4}, {gejpt_a5 = 1, index = 5}, {gejpt_a6 = 1, index = 6}}}
    local showList = FormatItem(cfg, nil, true)
    if fn == "numberOfCellsInTableView" then
        return SizeOfTable(showList)
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(182, 210)
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local bkg = CCSprite:createWithSpriteFrameName("acGejpt_itemBg.png")
        bkg:setPosition(ccp(5, 0))
        bkg:setAnchorPoint(ccp(0, 0))
        cell:addChild(bkg)

        local iconY = 110
        
        local acVo = acGejptVoApi:getAcVo()
        local award = showList[idx + 1]
        local function checkTvScroll()
            if self.tv2:getScrollEnable() == true and self.tv2:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        local icon, iconScale, iconBg = G_getItemIcon(award, 100, true, self.layerNum, checkTvScroll)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setPosition(91, iconY)
        cell:addChild(icon)
        icon:setOpacity(0)
        iconBg:setOpacity(0)
        
        local picIcon = CCSprite:createWithSpriteFrameName("acGejpt_gejpt_a" .. idx + 1 .. "_" .. acVo.appear .. ".png")
        picIcon:setAnchorPoint(ccp(0.5, 0.5))
        picIcon:setPosition(91, iconY)
        cell:addChild(picIcon)
        
        local picLbBg = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_cardFrame.png", CCRect(1, 1, 8, 8), function()end)
        picLbBg:setAnchorPoint(ccp(1, 0))
        picLbBg:setPosition(ccp(picIcon:getContentSize().width - 15, 15))
        picIcon:addChild(picLbBg)
        picLbBg:setContentSize(CCSizeMake(30, 18))

        local numLabel = GetTTFLabel("x"..acVo.astore[idx + 1], 18)
        numLabel:setAnchorPoint(ccp(0.5, 0.5))
        numLabel:setPosition(getCenterPoint(picLbBg))
        picLbBg:addChild(numLabel, 1)
        
        local oneCostLb = GetTTFLabel(acVo.costScore[idx + 1].." "..getlocal("serverwar_point"), G_getLS(20, 18))
        oneCostLb:setAnchorPoint(ccp(0.5, 0.5))
        oneCostLb:setColor(ccc3(255, 255, 255))
        cell:addChild(oneCostLb)
        oneCostLb:setPosition(ccp(92, 47))
        
        local function directBuy()
            if(checkTvScroll() == false)then
                return
            end
            PlayEffect(audioCfg.mouseClick)
            
            if(allianceVoApi:isHasAlliance() == false)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_unitepower_tab1_lb5"), 30)
                return
            end
            
            if(acVo.astore[idx + 1] < 1)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_czzj_tab2_prop_not_enough"), 30)
                return
            end
            
            if(acVo.pscore < acVo.costScore[idx + 1])then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("serverwar_point_not_enough"), 30)
                return
            end
            
            local function buyCallback(useNum)
                local function getRewardCallback(fn, serverdata)
                    local ret, sData = base:checkServerData(serverdata)
                    if ret == true then
                        acVo:updateSpecialData(sData.data.gejpt)
                        FormatItem2(sData.data.gejpt.reward, true, true)
                        -- smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("serverwar_get_point")..sData.data.gejpt.getscore, 30)
                        acGejptVoApi:daDian(#acVo.signList + #acVo.taskList1 + #acVo.taskList2 + #acVo.puzzleItem * 2 + idx + 1, useNum)
                        self:updateUI()
                    end
                end
                socketHelper:gejpt_expic(idx + 1, useNum, getRewardCallback)
            end
            
            local td = acGejptSmallDialog:new()
            local params = {layerNum = self.layerNum + 1, titleStr = "", width = 540, height = 592, noTouch=true, itemIdx=idx + 1, buyCallback=buyCallback, windowType=3, maxBuyNum=math.min(acVo.astore[idx + 1], math.floor(acVo.pscore / acVo.costScore[idx + 1]))}
            td:init(params)
        end
        local buyItem1 = GetButtonItem("acGejpt_btn2.png", "acGejpt_btn2.png", "acGejpt_btn2.png", directBuy, 1, getlocal("code_gift", {}), 25)
        -- buyItem1:setScale(0.85)
        buyItem1:setAnchorPoint(ccp(0.5, 0))
        local buyBtn1 = CCMenu:createWithItem(buyItem1)
        buyBtn1:setPosition(ccp(G_getW(bkg)/2, 0))
        buyBtn1:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        bkg:addChild(buyBtn1)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acGejptTab3:updateUI()
    local acVo = acGejptVoApi:getAcVo()
    
    local recordPoint = self.tv1:getRecordPoint()
    self.tv1:reloadData()
    self.tv1:recoverToRecordPoint(recordPoint)
    recordPoint = self.tv2:getRecordPoint()
    self.tv2:reloadData()
    self.tv2:recoverToRecordPoint(recordPoint)
    self.scoreLb:setString(getlocal("serverwar_reward_desc2", {acVo.pscore}))
end

function acGejptTab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
