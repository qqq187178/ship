acZjbjdTab1 = commonDialog:new()

function acZjbjdTab1:new(gotoTab2Func)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.page = 1
    self.gotoTab2Func = gotoTab2Func
    
    return nc
end

function acZjbjdTab1:getYPos(s4, s5)
    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acZjbjdTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    local acVo = acZjbjdVoApi:getAcVo()
    self:initView()
    self:initTableView()
    return self.bgLayer
end

function acZjbjdTab1:initView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bg = CCSprite:create("public/acFlyskill_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5, 1))
    bg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 170)--- yPosOffset / 2)-- - yPosOffset / 2)
    bg:setScaleY((G_VisibleSizeHeight - 170 - 20) / bg:getContentSize().height)
    self.bgLayer:addChild(bg, -1)
    
    local function bgClick(...)
    end
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acZjbjd_mid_bg.png", CCRect(2, 2, 6, 6), function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 50, self:getYPos(80, 108) + 40))
    backSprie:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 145 - 20))
    backSprie:setAnchorPoint(ccp(0.5, 1))
    backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.bgLayer:addChild(backSprie)
    
    local acVo = acZjbjdVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t23)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(160, 173) - 20))
    self.bgLayer:addChild(messageLabel)
    messageLabel:setFontSize(20)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, self:getYPos(45, 55) + 40), getlocal("activity_zjbjd_tab1_desc", {acVo.tokenPro}), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - self:getYPos(220, 245) - 20 - 40))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(18)
    
    local function touch(tag, object)
        local sd = smallDialog:new()
        local tabStr = {" ", getlocal("activity_zjbjd_tab1_notice4"), " ", getlocal("activity_zjbjd_tab1_notice3", {acVo.tokenPro}), " ", getlocal("activity_zjbjd_tab1_notice2"), " ", getlocal("activity_zjbjd_tab1_notice1"), " "}
        if base.harmonyversion == 1 then
            tabStr = {" ", getlocal("activity_zjbjd_tab1_notice5"), " ", getlocal("activity_zjbjd_tab1_notice4"), " ", getlocal("activity_zjbjd_tab1_notice3", {acVo.tokenPro}), " ", getlocal("activity_zjbjd_tab1_notice2"), " ", getlocal("activity_zjbjd_tab1_notice1"), " "}
        end
        local dialogLayer = sd:init("TankInforPanel.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 25, nil, nil, nil, true)
        sceneGame:addChild(dialogLayer, self.layerNum + 1)
        dialogLayer:setPosition(ccp(0, 0))
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - 173 - 20))
    self.bgLayer:addChild(menuDesc, 1)
    
    -----------------------------------------------------------------------------------
    -- local barBg = CCSprite:createWithSpriteFrameName("acZjbjd_bar_bg.png")
    -- barBg:setPosition(25, G_VisibleSizeHeight - self:getYPos(225, 265) - 20)
    -- barBg:setAnchorPoint(ccp(0, 1))
    -- self.bgLayer:addChild(barBg)
    
    -- local leftGemsSp = CCSprite:createWithSpriteFrameName("acZjbjd_zjbjd_pz2.png")
    -- leftGemsSp:setAnchorPoint(ccp(1, 0.5))
    -- self.bgLayer:addChild(leftGemsSp)
    -- leftGemsSp:setPosition(ccp(73, G_VisibleSizeHeight - self:getYPos(240, 280) - 20))
    -- leftGemsSp:setScale(40 / leftGemsSp:getContentSize().width)
    
    -- local leftCostLb = GetTTFLabel("x"..acVo.tokenPro, 22)
    -- leftCostLb:setAnchorPoint(ccp(0, 0.5))
    -- leftCostLb:setColor(ccc3(255, 255, 255))
    -- self.bgLayer:addChild(leftCostLb)
    -- leftCostLb:setPosition(ccp(73, G_VisibleSizeHeight - self:getYPos(240, 280) - 20))
    
    -- local rightGemsSp = CCSprite:createWithSpriteFrameName("acZjbjd_zjbjd_pz1.png")
    -- rightGemsSp:setAnchorPoint(ccp(1, 0.5))
    -- self.bgLayer:addChild(rightGemsSp)
    -- rightGemsSp:setPosition(ccp(200, G_VisibleSizeHeight - self:getYPos(240, 280) - 20))
    -- rightGemsSp:setScale(40 / rightGemsSp:getContentSize().width)
    
    -- local rightCostLb = GetTTFLabel("x1", 22)
    -- rightCostLb:setAnchorPoint(ccp(0, 0.5))
    -- rightCostLb:setColor(ccc3(255, 255, 255))
    -- self.bgLayer:addChild(rightCostLb)
    -- rightCostLb:setPosition(ccp(200, G_VisibleSizeHeight - self:getYPos(240, 280) - 20))
    
    -- local arrowSp = CCSprite:createWithSpriteFrameName("acZjbjd_arrow.png")
    -- arrowSp:setPosition(130, G_VisibleSizeHeight - self:getYPos(240, 280) - 20)
    -- arrowSp:setAnchorPoint(ccp(0.5, 0.5))
    -- self.bgLayer:addChild(arrowSp)
    
    -----------------------------------------------------------------------------------
    local midBg = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_commonBg.png", CCRect(24, 24, 54, 4), function()end)
    midBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, self:getYPos(92, 115)))
    midBg:setAnchorPoint(ccp(0.5, 1))
    midBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(253, 298) - 20))
    midBg:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    midBg:setIsSallow(true)
    self.bgLayer:addChild(midBg)
    
    local pz1NumLb = GetTTFLabel(getlocal("activity_zjbjd_item_num1", {acVo.zjbjd_pz1}), 22)
    pz1NumLb:setAnchorPoint(ccp(0, 0.5))
    pz1NumLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(pz1NumLb)
    self.pz1NumLb = pz1NumLb
    pz1NumLb:setPosition(ccp(G_VisibleSizeWidth / 2 - 50, G_VisibleSizeHeight - self:getYPos(283, 336) - 20))
    pz1NumLb:setFontSize(18)
    
    local pz1IconSp = CCSprite:createWithSpriteFrameName("acZjbjd_zjbjd_pz1.png")
    pz1IconSp:setPosition(G_VisibleSizeWidth / 2 - 50 + pz1NumLb:getContentSize().width + 20, G_VisibleSizeHeight - self:getYPos(283, 336) - 20)
    pz1IconSp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(pz1IconSp)
    self.pz1IconSp = pz1IconSp
    pz1IconSp:setScale(40 / pz1IconSp:getContentSize().width)
    
    local pz2NumLb = GetTTFLabel(getlocal("activity_zjbjd_pz1_desc", {}), 22)
    pz2NumLb:setAnchorPoint(ccp(0.5, 0.5))
    pz2NumLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(pz2NumLb)
    self.pz2NumLb = pz2NumLb
    pz2NumLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(318, 372) - 20))
    pz2NumLb:setFontSize(18)
end

function acZjbjdTab1:initTableView()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 40, G_VisibleSizeHeight - self:getYPos(350, 420) - 20 - 30), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(20, 30))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    self.tvOriginPoint = self.tv:getRecordPoint()
    self:updateUI()
end

function acZjbjdTab1:eventHandler(handler, fn, idx, cel)
    self.cellHeight = 146
    if fn == "numberOfCellsInTableView" then
        local acVo = acZjbjdVoApi:getAcVo()
        return #acVo.task
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 60, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60, 128))
        backSprie:setPosition(ccp(0, 128 / 2))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        cell:addChild(backSprie, 1)
        backSprie:setOpacity(0)
        
        local acVo = acZjbjdVoApi:getAcVo()
        local data = acVo.task[idx + 1]
        
        local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
        itemBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, 140))
        itemBg:setPosition(0, 0)
        itemBg:setAnchorPoint(ccp(0, 0))
        backSprie:addChild(itemBg)
        
        local titleBg = LuaCCSprite:createWithSpriteFrameName("acxscz_t2.png", function()end)
        titleBg:setPosition(0, 140)
        titleBg:setAnchorPoint(ccp(0, 1))
        backSprie:addChild(titleBg)
        
        local strDesc = getlocal("activity_zjbjd_"..data.key, {data.needNum})
        local descLb = GetTTFLabelWrap(strDesc, 20, CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
        descLb:setPosition(20, 140 - 26 + 5)
        descLb:setAnchorPoint(ccp(0, 0.5))
        backSprie:addChild(descLb)
        -- descLb:setColor(ccc3(101, 227, 254))
        
        local scheduleStr = getlocal("activity_zjbjd_schedule", {acVo.tk[idx + 1][1], data.needNum})
        local descLb = GetTTFLabel(scheduleStr, 20)
        descLb:setPosition(G_VisibleSizeWidth - 30 - 20 - 10, 128 - 26 + 5)
        descLb:setAnchorPoint(ccp(1, 0.5))
        backSprie:addChild(descLb)
        
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local award = FormatItem(data.reward)
        for j = 1, #award do
            local icon, iconScale = G_getItemIcon(award[j], 65, true, self.layerNum, checkTvScroll)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0, 0.5))
            icon:setPosition(ccp(15 + (j - 1) * 70, 50))
            backSprie:addChild(icon)
            
            local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 18 / iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, 0)
            icon:addChild(numLabel, 1)
        end
        
        local isGet = acVo.tk[idx + 1][2]
        local btnType = 1 --1前往 2可领取 3已领取
        local btnStr = getlocal("activity_heartOfIron_goto")
        if(acVo.tk[idx + 1][1] >= data.needNum and isGet == 0)then -- 可领取且未领取
            btnStr = getlocal("daily_scene_get")
            btnType = 2
        elseif(isGet == 1)then --已领取
            btnStr = getlocal("activity_hadReward")
            btnType = 3
        end
        
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            
            if(btnType == 1)then
                acZjbjdVoApi:daDian(idx + 1)
                G_closeAllCommonDialog()
                -- G_goToDialog("pl", self.layerNum + 1, true)
                planeVoApi:showMainDialog(4, 2)
            elseif(btnType == 2)then
                local function getRewardCallback(fn, serverdata)
                    local ret, sData = base:checkServerData(serverdata)
                    print_r(sData, "listBtnCallback")
                    if ret == true then
                        acVo:updateSpecialData(sData.data.zjbjd)
                        FormatItem2(sData.data.zjbjd.reward, true, true)
                        acZjbjdVoApi:daDian(#acVo.task + idx + 1)
                        self:updateUI()
                    end
                end
                socketHelper:zjbjd_treward(idx + 1, getRewardCallback)
            end
        end
        local btnItem
        if(btnType == 1)then
            btnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", listBtnCallback, nil, " ", G_t8)
        else
            btnItem = GetButtonItem("allianceshare_green.png", "allianceshare_green2.png", "allianceshare_green2.png", listBtnCallback, nil, " ", G_t8)
        end
        btnItem:setScaleX(140 / btnItem:getContentSize().width)
        btnItem:setScaleY(63 / btnItem:getContentSize().height)
        local btnMenu = CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(510, 45))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
        backSprie:addChild(btnMenu)
        
        local btnLabel = GetTTFLabel(btnStr, 25)
        btnLabel:setAnchorPoint(ccp(0.5, 0.5))
        btnLabel:setPosition(510, 45)
        backSprie:addChild(btnLabel, 1)
        
        if(btnType == 3)then --已领取
            btnItem:setEnabled(false)
        else
            btnItem:setEnabled(true)
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
        -- local recordPoint = self.tv:getRecordPoint()
        -- print (recordPoint.y)
    end
end

function acZjbjdTab1:updateUI()
    local acVo = acZjbjdVoApi:getAcVo()
    
    self.pz1NumLb:setString(getlocal("activity_zjbjd_item_num1", {acVo.zjbjd_pz1}))
    self.pz1IconSp:setPosition(G_VisibleSizeWidth / 2 - 50 + self.pz1NumLb:getContentSize().width + 20, G_VisibleSizeHeight - self:getYPos(283, 336) - 20)
    
    local curShowIdx = 0
    for i = 1, #acVo.tk do
        if(acVo.tk[i][1] >= acVo.task[i].needNum and acVo.tk[i][2] == 0)then -- 可领取且未领取
            curShowIdx = i - 1
            break
        end
    end
    
    local curShowIdx = #acVo.task - curShowIdx
    local hideNum = math.ceil((-self.tvOriginPoint.y) / self.cellHeight)
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    -- print("cjlaaa ", curShowIdx, #acVo.task - hideNum, hideNum, self.tvOriginPoint.y)
    if(curShowIdx > #acVo.task - hideNum)then
        recordPoint.y = self.tvOriginPoint.y + (#acVo.task - curShowIdx) * self.cellHeight
        self.tv:recoverToRecordPoint(recordPoint)
    else
        recordPoint.y = 0
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acZjbjdTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
