acAbjbTab2 = commonDialog:new()

function acAbjbTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    if G_isIphone5() == true or G_isIphoneX() == true then
        self.expandHeight = G_VisibleSize.height - 156
    else
        self.expandHeight = 800--1136-230
    end
    self.normalHeight = 130
    
    self.requireTvTb = {} --需求tv集合
    self.expandIdx = {}
    
    self.tankResultTypeTab = {}
    -- self.tankResultLockTab = {}
    -- self.tankResultCountTab = {}
    self.extendSpTag = 113
    self.bid = 12
    
    return nc
end

function acAbjbTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acAbjbTab2:updateUI()
    local acVo = acAbjbVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
            local acVo = acAbjbVoApi:getAcVo()
            -- self.scoreLb:setString("acVo.flyskill_a1")
        end
    end
end

function acAbjbTab2:initTableView()
    local acVo = acAbjbVoApi:getAcVo()
    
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
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_abjb_tab2_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local tabStr = {" ", getlocal("activity_refitPlanT99_Tab2_desc2"), " ", getlocal("activity_refitPlanT99_Tab2_desc1"), " "}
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
    
    self.tankResultTypeTab = {tonumber(RemoveFirstChar(Split(acVo.shipType[1], "_")[2])), tonumber(RemoveFirstChar(Split(acVo.shipType[2], "_")[2])), tonumber(RemoveFirstChar(Split(acVo.shipType[3], "_")[2]))}
    print_r(self.tankResultTypeTab)
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.bgLayer:getContentSize().width - 50, self.bgLayer:getContentSize().height - 10 - 310 + 20), nil)
    -- self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(25, 10))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acAbjbTab2:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return SizeOfTable(self.tankResultTypeTab)
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize
        if self.expandIdx["k"..idx] ~= nil then
            tmpSize = CCSizeMake(600, self.expandHeight)
        else
            tmpSize = CCSizeMake(600, self.normalHeight)
        end
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        
        local cell = CCTableViewCell:new()
        cell:autorelease()
        self:loadCCTableViewCell(cell, idx)
        return cell
        
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
        
    elseif fn == "ccScrollEnable" then
        for k, v in pairs(self.requireTvTb) do
            if v ~= nil and v.getScrollEnable ~= nil and v.getIsScrolled ~= nil then
                if v:getScrollEnable() == true and v:getIsScrolled() == true then
                    return 0
                end
            end
        end
        return 1
    end
end

--创建或刷新CCTableViewCell
function acAbjbTab2:loadCCTableViewCell(cell, idx, refresh)
    local expanded = false
    if self.expandIdx["k"..idx] == nil then
        expanded = false
    else
        expanded = true
    end
    if expanded then
        cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width - 60, self.expandHeight))
    else
        cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width - 60, self.normalHeight))
    end
    local rect = CCRect(0, 0, 50, 50);
    local capInSet = CCRect(20, 20, 10, 10);
    
    local function cellClick(hd, fn, idx)
        return self:cellClick(idx)
    end
    local headerSprie = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png", capInSet, cellClick)
    headerSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width - 50, self.normalHeight - 4))
    headerSprie:ignoreAnchorPointForPosition(false);
    headerSprie:setAnchorPoint(ccp(0, 0));
    headerSprie:setTag(1000 + idx)
    headerSprie:setIsSallow(false)
    headerSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    headerSprie:setPosition(ccp(0, cell:getContentSize().height - headerSprie:getContentSize().height));
    cell:addChild(headerSprie)
    
    local m_tankIndex = self.tankResultTypeTab[idx + 1]
    local lbName = GetTTFLabel(getlocal(tankCfg[m_tankIndex].name), G_t11)
    lbName:setPosition(120, headerSprie:getContentSize().height / 2 + 30)
    lbName:setAnchorPoint(ccp(0, 0.5));
    headerSprie:addChild(lbName, 2)
    
    local lbNum = GetTTFLabel(getlocal("schedule_ship_num", {tankVoApi:getTankCountByItemId(m_tankIndex)}), G_t11)
    lbNum:setPosition(120, headerSprie:getContentSize().height / 2)
    lbNum:setAnchorPoint(ccp(0, 0.5));
    headerSprie:addChild(lbNum, 2)
    
    local sprite = CCSprite:createWithSpriteFrameName(tankCfg[m_tankIndex].icon);
    sprite:setAnchorPoint(ccp(0, 0.5));
    sprite:setPosition(20, headerSprie:getContentSize().height / 2)
    sprite:setScale(0.5)
    headerSprie:addChild(sprite, 2)
    
    local acVo = acAbjbVoApi:getAcVo()
    local shipData = acVo.consumes[idx + 1]["a"..self.tankResultTypeTab[idx + 1]]
    --显示加减号
    local btn
    if expanded == false then
        if playerVoApi:getR1() < tonumber(shipData.upgradeMetalConsume) or
            playerVoApi:getR2() < tonumber(shipData.upgradeOilConsume) or
            playerVoApi:getR3() < tonumber(shipData.upgradeSiliconConsume) or
            playerVoApi:getR4() < tonumber(shipData.upgradeUraniumConsume) or
            playerVoApi:getGems() < tonumber(shipData.upgradeMoneyConsume) or
            bagVoApi:getItemNumId(tonumber(RemoveFirstChar(shipData.upgradePropConsume[1][1]))) < shipData.upgradePropConsume[1][2] or
            bagVoApi:getItemNumId(tonumber(RemoveFirstChar(shipData.upgradePropConsume[2][1]))) < shipData.upgradePropConsume[2][2] or
            tankVoApi:getTankCountByItemId(tonumber(RemoveFirstChar(shipData.upgradeShipConsume[1]))) < shipData.upgradeShipConsume[2]
            then
            btn = GraySprite:createWithSpriteFrameName("newUI_moreBtn.png")
        else
            btn = CCSprite:createWithSpriteFrameName("newUI_moreBtn.png")
        end
    else
        if playerVoApi:getR1() < tonumber(shipData.upgradeMetalConsume) or
            playerVoApi:getR2() < tonumber(shipData.upgradeOilConsume) or
            playerVoApi:getR3() < tonumber(shipData.upgradeSiliconConsume) or
            playerVoApi:getR4() < tonumber(shipData.upgradeUraniumConsume) or
            playerVoApi:getGems() < tonumber(shipData.upgradeMoneyConsume) or
            bagVoApi:getItemNumId(tonumber(RemoveFirstChar(shipData.upgradePropConsume[1][1]))) < shipData.upgradePropConsume[1][2] or
            bagVoApi:getItemNumId(tonumber(RemoveFirstChar(shipData.upgradePropConsume[2][1]))) < shipData.upgradePropConsume[2][2] or
            tankVoApi:getTankCountByItemId(tonumber(RemoveFirstChar(shipData.upgradeShipConsume[1]))) < shipData.upgradeShipConsume[2]
            then
            btn = GraySprite:createWithSpriteFrameName("newUI_lessBtn.png")
        else
            btn = CCSprite:createWithSpriteFrameName("newUI_lessBtn.png")
        end
    end
    btn:setAnchorPoint(ccp(0, 0.5))
    btn:setPosition(ccp(headerSprie:getContentSize().width - 10 - btn:getContentSize().width, headerSprie:getContentSize().height/2))
    headerSprie:addChild(btn)
    btn:setTag(self.extendSpTag)
    
    if expanded == true then --显示展开信息
        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(20, 20, 10, 10);
        local function touchHander()
            
        end
        local exBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_detail_bg.png", capInSet, touchHander)
        exBg:setAnchorPoint(ccp(0, 0))
        
        if newGuidMgr:isNewGuiding() then
            exBg:setContentSize(CCSize(590, self.expandHeight - self.normalHeight - 350))
            exBg:setPosition(ccp(0, 210))
        else
            exBg:setContentSize(CCSize(590, self.expandHeight - self.normalHeight - 300))
            exBg:setPosition(ccp(0, 180))
        end
        
        exBg:setTag(2)
        cell:addChild(exBg)
        
        local dis = 5
        
        local m_tankIndex = self.tankResultTypeTab[idx + 1]
        local spriteIcon = CCSprite:createWithSpriteFrameName(tankCfg[m_tankIndex].icon);
        spriteIcon:setAnchorPoint(ccp(0, 0.5));
        spriteIcon:setScale(0.7)
        spriteIcon:setPosition(0, exBg:getContentSize().height + 70 - dis)
        exBg:addChild(spriteIcon, 2)
        
        local function touchInfo()
            -- 0604添加tv拖动判断
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if G_checkClickEnable() == false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                require "luascript/script/componet/tankInfoDialog"
                tankInfoDialog:create(exBg, m_tankIndex, self.layerNum + 1)
            end
        end
        
        local menuItemInfo = GetButtonItem("BtnInfor.png", "BtnInfor_Down.png", "BtnInfor_Down.png", touchInfo, 11, nil, nil)
        local menuInfo = CCMenu:createWithItem(menuItemInfo);
        menuInfo:setPosition(ccp(550, exBg:getContentSize().height + 70));
        menuInfo:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
        exBg:addChild(menuInfo, 3);
        
        local lifeSp = CCSprite:createWithSpriteFrameName("pro_ship_life.png");
        
        local iconScale = 50 / lifeSp:getContentSize().width
        
        lifeSp:setAnchorPoint(ccp(0, 0.5));
        lifeSp:setPosition(160, exBg:getContentSize().height + 100 - dis)
        exBg:addChild(lifeSp, 2)
        lifeSp:setScale(iconScale)
        
        local attackSp = CCSprite:createWithSpriteFrameName("pro_ship_attack.png");
        attackSp:setAnchorPoint(ccp(0, 0.5));
        attackSp:setPosition(320, exBg:getContentSize().height + 100 - dis)
        exBg:addChild(attackSp, 2)
        attackSp:setScale(iconScale)
        
        local typeStr = "pro_ship_attacktype_"..tankCfg[m_tankIndex].attackNum
        
        local attackTypeSp = CCSprite:createWithSpriteFrameName(typeStr..".png");
        attackTypeSp:setAnchorPoint(ccp(0, 0.5));
        attackTypeSp:setPosition(160, exBg:getContentSize().height + 40 - dis)
        exBg:addChild(attackTypeSp, 2)
        attackTypeSp:setScale(iconScale)
        
        local lifeLb = GetTTFLabel(tankCfg[m_tankIndex].life, G_t11)
        lifeLb:setAnchorPoint(ccp(0, 0.5))
        lifeLb:setPosition(ccp(220, exBg:getContentSize().height + 100 - dis))
        exBg:addChild(lifeLb)
        
        local attLb = GetTTFLabel(tankCfg[m_tankIndex].attack, G_t11)
        attLb:setAnchorPoint(ccp(0, 0.5))
        attLb:setPosition(ccp(380, exBg:getContentSize().height + 100 - dis))
        exBg:addChild(attLb)
        
        local attTypeLb = GetTTFLabelWrap(getlocal(typeStr), G_t11, CCSizeMake(24 * 10, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        attTypeLb:setAnchorPoint(ccp(0, 0.5))
        attTypeLb:setPosition(ccp(220, exBg:getContentSize().height + 40 - dis))
        exBg:addChild(attTypeLb)
        
        local bgSp = CCSprite:createWithSpriteFrameName("TeamProduceTank_Bg.png");
        bgSp:setAnchorPoint(ccp(0.5, 0.5));
        bgSp:setPosition(exBg:getContentSize().width / 2, -30);
        exBg:addChild(bgSp, 1);
        
        self:exbgCellForId1(idx, exBg)
    end
end

--点击了cell或cell上某个按钮
function acAbjbTab2:cellClick(idx)
    if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
        PlayEffect(audioCfg.mouseClick)
        if self.expandIdx["k" .. (idx - 1000)] == nil then
            self.expandIdx["k" .. (idx - 1000)] = idx - 1000
            self.tv:openByCellIndex(idx - 1000, self.normalHeight)
        else
            self.expandIdx["k" .. (idx - 1000)] = nil
            local requireTv = self.requireTvTb[(idx - 1000) + 1]
            requireTv:removeFromParentAndCleanup(true)
            requireTv = nil
            self.requireTvTb[(idx - 1000) + 1] = nil
            self.tv:closeByCellIndex(idx - 1000, self.expandHeight)
        end
    end
end

function acAbjbTab2:exbgCellForId1(idx, container)
    local m_tankIndex = self.tankResultTypeTab[idx + 1]
    local addH = 11;
    local acVo = acAbjbVoApi:getAcVo()
    local shipData = acVo.consumes[idx + 1]["a"..self.tankResultTypeTab[idx + 1]]
    local reR1, reR2, reR3, reR4, reUpgradedTime = shipData.upgradeMetalConsume, shipData.upgradeOilConsume, shipData.upgradeSiliconConsume, shipData.upgradeUraniumConsume, 0
    
    local typeLb = GetTTFLabel(getlocal("resourceType"), G_t4)
    typeLb:setAnchorPoint(ccp(0.5, 0.5))
    typeLb:setPosition(ccp(150, container:getContentSize().height - 40 + addH))
    container:addChild(typeLb)
    
    local resourceLb = GetTTFLabel(getlocal("resourceRequire"), G_t4)
    resourceLb:setAnchorPoint(ccp(0.5, 0.5))
    resourceLb:setPosition(ccp(300, container:getContentSize().height - 40 + addH))
    container:addChild(resourceLb)
    
    local haveLb = GetTTFLabel(getlocal("resourceOwned"), G_t4)
    haveLb:setAnchorPoint(ccp(0.5, 0.5))
    haveLb:setPosition(ccp(450, container:getContentSize().height - 40 + addH))
    container:addChild(haveLb)
    
    local tb = {
        {titleStr = "metal", spName = "resourse_normal_metal.png", needStr = FormatNumber(reR1), haveStr = FormatNumber(playerVoApi:getR1()), num1 = playerVoApi:getR1(), num2 = tonumber(reR1)},
        {titleStr = "oil", spName = "resourse_normal_oil.png", needStr = FormatNumber(reR2), haveStr = FormatNumber(playerVoApi:getR2()), num1 = playerVoApi:getR2(), num2 = tonumber(reR2)},
        {titleStr = "silicon", spName = "resourse_normal_silicon.png", needStr = FormatNumber(reR3), haveStr = FormatNumber(playerVoApi:getR3()), num1 = playerVoApi:getR3(), num2 = tonumber(reR3)},
        {titleStr = "uranium", spName = "resourse_normal_uranium.png", needStr = FormatNumber(reR4), haveStr = FormatNumber(playerVoApi:getR4()), num1 = playerVoApi:getR4(), num2 = tonumber(reR4)},
    }
    if(shipData.upgradeMoneyConsume and shipData.upgradeMoneyConsume > 0)then
        local tb1 = {titleStr = "award_7", spName = "resourse_normal_gem.png", needStr = FormatNumber(shipData.upgradeMoneyConsume), haveStr = playerVoApi:getGems(), num1 = playerVoApi:getGems(), num2 = tonumber(shipData.upgradeMoneyConsume)}
        table.insert(tb, tb1)
    end
    
    if shipData.upgradePropConsume then
        local pid1 = shipData.upgradePropConsume[1][1]
        local pid2 = shipData.upgradePropConsume[2][1]
        local nameStr1 = propCfg[pid1].name
        local numStr1 = shipData.upgradePropConsume[1][2]
        local nameStr2 = propCfg[pid2].name
        local numStr2 = shipData.upgradePropConsume[2][2]
        
        local tb1 = {titleStr = nameStr1, spName = propCfg[pid1].icon, needStr = FormatNumber(numStr1), haveStr = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(pid1))), num1 = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(pid1))), num2 = tonumber(numStr1)}
        local tb2 = {titleStr = nameStr2, spName = propCfg[pid2].icon, needStr = FormatNumber(numStr2), haveStr = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(pid2))), num1 = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(pid2))), num2 = tonumber(numStr2)}
        table.insert(tb, tb1)
        table.insert(tb, tb2)
    end
    
    local haveTankNum = tankVoApi:getTankCountByItemId(tonumber(RemoveFirstChar(shipData.upgradeShipConsume[1])))
    local tb3 = {titleStr = tankCfg[tonumber(RemoveFirstChar(shipData.upgradeShipConsume[1]))].name, spName = tankCfg[tonumber(RemoveFirstChar(shipData.upgradeShipConsume[1]))].icon, needStr = shipData.upgradeShipConsume[2], haveStr = FormatNumber(haveTankNum), num1 = haveTankNum, num2 = shipData.upgradeShipConsume[2], }
    table.insert(tb, tb3)
    
    local addy = 60
    local countTb = {}
    
    local isMoved = false
    local tvHeight = SizeOfTable(tb) * addy
    if(G_isIphone5() == false and G_isIphoneX() == false and tvHeight > 315)then
        tvHeight = 315
    end
    local function tvCallBack(handler, fn, idx, cel)
        if fn == "numberOfCellsInTableView" then
            return SizeOfTable(tb)
        elseif fn == "tableCellSizeForIndex" then
            return CCSizeMake(container:getContentSize().width, addy)
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            local tbItem = tb[idx + 1]
            
            local r1Lb = GetTTFLabelWrap(getlocal(tbItem.titleStr), G_t6, CCSizeMake(150, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
            r1Lb:setAnchorPoint(ccp(0.5, 0.5))
            r1Lb:setPosition(ccp(150, addy / 2))
            cell:addChild(r1Lb)
            
            local r1Sp = CCSprite:createWithSpriteFrameName(tbItem.spName)
            r1Sp:setAnchorPoint(ccp(0.5, 0.5))
            r1Sp:setPosition(ccp(40, addy / 2))
            cell:addChild(r1Sp)
            r1Sp:setScale(50 / r1Sp:getContentSize().width)
            
            local needR1Lb = GetTTFLabel(tbItem.needStr, G_t6)
            needR1Lb:setAnchorPoint(ccp(0.5, 0.5))
            needR1Lb:setPosition(ccp(300, addy / 2))
            cell:addChild(needR1Lb)
            
            local haveR1Lb = GetTTFLabel(tbItem.haveStr, G_t6)
            haveR1Lb:setAnchorPoint(ccp(0, 0.5))
            haveR1Lb:setPosition(ccp(450 - 20, addy / 2))
            cell:addChild(haveR1Lb)
            
            local p1Sp;
            if tbItem.num1 >= tbItem.num2 then
                p1Sp = CCSprite:createWithSpriteFrameName("IconCheck.png")
            else
                p1Sp = CCSprite:createWithSpriteFrameName("IconFault.png")
            end
            p1Sp:setAnchorPoint(ccp(0.5, 0.5))
            p1Sp:setPosition(ccp(400, addy / 2))
            
            cell:addChild(p1Sp)
            countTb[idx + 1] = needR1Lb
            
            return cell
        elseif fn == "ccTouchBegan" then
            isMoved = false
            return true
        elseif fn == "ccTouchMoved" then
            isMoved = true
        elseif fn == "ccTouchEnded" then
            
        end
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    local requireTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(container:getContentSize().width, tvHeight), nil)
    requireTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    requireTv:setAnchorPoint(ccp(0, 0))
    requireTv:setPosition(ccp(0, container:getContentSize().height - 60 + addH - tvHeight))
    requireTv:setMaxDisToBottomOrTop(120)
    container:addChild(requireTv)
    
    self.requireTvTb[idx + 1] = requireTv
    
    local m_numLb = GetTTFLabel(" ", G_t11)
    m_numLb:setPosition(70, -30);
    container:addChild(m_numLb, 2);
    local m_tankIndex = self.tankResultTypeTab[idx + 1]
    
    local function sliderTouch(handler, object)
        if newGuidMgr:isNewGuiding() == true then
            do
                return
            end
        end
        
        local count = math.floor(object:getValue())
        m_numLb:setString(count)
        if count > 0 then
            for k, v in pairs(countTb) do
                v:setString(FormatNumber(tb[k].num2 * count))
            end
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr = CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 = CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    local slider = LuaCCControlSlider:create(spBg, spPr, spPr1, sliderTouch);
    slider:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
    slider:setIsSallow(true);
    slider:setMinimumValue(0.0);
    slider:setMaximumValue(100.0);
    slider:setValue(0);
    slider:setPosition(ccp(355, -30))
    slider:setTag(99)
    container:addChild(slider, 2)
    m_numLb:setString(math.floor(slider:getValue()))
    
    local function touchAdd()
        -- 0604添加tv拖动判断
        if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            slider:setValue(slider:getValue() + 1);
        end
    end
    
    local function touchMinus()
        -- 0604添加tv拖动判断
        if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            if slider:getValue() - 1 > 0 then
                slider:setValue(slider:getValue() - 1);
            end
        end
    end
    
    local addSp = LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png", touchAdd)
    addSp:setPosition(ccp(549, -30))
    container:addChild(addSp, 1)
    addSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3);
    
    local minusSp = LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png", touchMinus)
    minusSp:setPosition(ccp(162, -30))
    container:addChild(minusSp, 1)
    minusSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3);
    
    function touch1()
        -- 0604添加tv拖动判断
        if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            
            local function serverUpgrade(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    local tankName = getlocal(tankCfg[self.tankResultTypeTab[idx + 1]].name)
                    local makeTankTip = getlocal("active_lottery_reward_tank", {tankName, " x"..math.floor(slider:getValue())})
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), makeTankTip, 28)
                    acAbjbVoApi:daDian(idx + 7, math.floor(slider:getValue()))
                    self.tv:reloadData()
                    
                    -- --聊天公告
                    -- local nameData = {key = tankCfg[self.tankid].name, param = {}}
                    -- local acName = getlocal("activity_zjmgc_title")
                    -- local message = {key = "chatSystemMessage17", param = {G_getShowNameForGm(playerVoApi:getUid(), playerVoApi:getPlayerName()), acName, nameData}}
                    -- chatVoApi:sendSystemMessage(message)
                end
            end
            socketHelper:abjb_shipupgrade(idx + 1, math.floor(slider:getValue()), serverUpgrade)
        end
    end
    local menuItem1 = GetButtonItem("newUI_btn.png", "newUI_btn_down.png", "newUI_btn_down.png", touch1, 11, getlocal("startProduce"), 28)
    local menu1 = CCMenu:createWithItem(menuItem1);
    menu1:setPosition(ccp(465, -93));
    menu1:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
    container:addChild(menu1, 3);
    ----------------------------------------------------------------------
    if playerVoApi:getR1() >= tonumber(shipData.upgradeMetalConsume) and
        playerVoApi:getR2() >= tonumber(shipData.upgradeOilConsume) and
        playerVoApi:getR3() >= tonumber(shipData.upgradeSiliconConsume) and
        playerVoApi:getR4() >= tonumber(shipData.upgradeUraniumConsume) and
        playerVoApi:getGems() >= tonumber(shipData.upgradeMoneyConsume) and
        bagVoApi:getItemNumId(tonumber(RemoveFirstChar(shipData.upgradePropConsume[1][1]))) >= shipData.upgradePropConsume[1][2] and
        bagVoApi:getItemNumId(tonumber(RemoveFirstChar(shipData.upgradePropConsume[2][1]))) >= shipData.upgradePropConsume[2][2] and
        tankVoApi:getTankCountByItemId(tonumber(RemoveFirstChar(shipData.upgradeShipConsume[1]))) >= shipData.upgradeShipConsume[2]
        then
        
        local tnum1 = playerVoApi:getR1() / tonumber(shipData.upgradeMetalConsume)
        local num1 = math.floor(tnum1)
        
        local tnum2 = playerVoApi:getR2() / tonumber(shipData.upgradeOilConsume)
        local num2 = math.floor(tnum2)
        
        local tnum3 = playerVoApi:getR3() / tonumber(shipData.upgradeSiliconConsume)
        local num3 = math.floor(tnum3)
        
        local tnum4 = playerVoApi:getR4() / tonumber(shipData.upgradeUraniumConsume)
        local num4 = math.floor(tnum4)
        
        local tnum5 = playerVoApi:getGems() / tonumber(shipData.upgradeMoneyConsume)
        local num5 = math.floor(tnum5)
        
        local tnum6 = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(shipData.upgradePropConsume[1][1]))) / shipData.upgradePropConsume[1][2]
        local num6 = math.floor(tnum6)
        
        local tnum7 = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(shipData.upgradePropConsume[2][1]))) / shipData.upgradePropConsume[2][2]
        local num7 = math.floor(tnum7)
        
        local tnum8 = tankVoApi:getTankCountByItemId(tonumber(RemoveFirstChar(shipData.upgradeShipConsume[1]))) / shipData.upgradeShipConsume[2]
        local num8 = math.floor(tnum8)
        
        local numTab = {num1, num2, num3, num4, num5, num6, num7, num8}
        
        table.sort(numTab, function(a, b) return a < b end)
        if numTab[1] > 100 then
            slider:setMaximumValue(100);
        else
            slider:setMaximumValue(numTab[1]);
        end
        
        if numTab[1] == 1 then
            slider:setMinimumValue(1.0);
            slider:setMaximumValue(1.0);
        else
            slider:setMinimumValue(1.0);
        end
        
        slider:setValue(numTab[1]);
        menuItem1:setEnabled(true)
    else
        slider:setMaximumValue(0);
        menuItem1:setEnabled(false)
        menu1:setTag(199)
    end
end

function acAbjbTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
