acZbxljjDialog = commonDialog:new()

function acZbxljjDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    self.curPage = 1
    
    return nc;
end

function acZbxljjDialog:getYPos(s4, s5)
    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acZbxljjDialog:initTableView()
    self.panelLineBg:setVisible(false)
    if(self.bgLayer == nil)then
        return
    end
    
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 78 - 10))
    backSprite:setScaleY(145 / backSprite:getContentSize().height)
    backSprite:setScaleX((G_VisibleSizeWidth - 40) / backSprite:getContentSize().width)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acZbxljjVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel") ..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 111 - 10))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(500, 60), getlocal("activity_zbxljj_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(67, G_VisibleSizeHeight - 190 - 10))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(10)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local tabStr = {" ", getlocal("activity_zbxljj_notice3"), " ", getlocal("activity_zbxljj_notice2"), " ", getlocal("activity_zbxljj_notice1"), " "}
        local tabColor = {nil, nil, nil, nil, nil, nil, nil, nil, nil}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    -- menuItemDesc:setScale(0.8)
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - 111 - 10))
    self.bgLayer:addChild(menuDesc)
    
    local noticeLb = GetTTFLabelWrap(getlocal("activity_zbxljj_desc_sub"), G_getLS(20,16), CCSizeMake(580, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    noticeLb:setAnchorPoint(ccp(0.5, 0.5))
    noticeLb:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 205 - 10))
    self.bgLayer:addChild(noticeLb)
    ----------------------------------------------------------------------------------------------------
    local function zbxljjRefreshCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        print_r(sData, "zbxljj_refresh")
        if ret == true then
            local acVo = acZbxljjVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.zbxljj)
            self:acZbxljjDialog()
        end
    end
    socketHelper:zbxljj_refresh(zbxljjRefreshCallback)
end

function acZbxljjDialog:acZbxljjDialog()
    local acVo = acZbxljjVoApi:getAcVo()
    
    local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_cardFrame.png", CCRect(1, 1, 8, 8), function()end)
    maskSp:setAnchorPoint(ccp(0, 0))
    maskSp:setPosition(ccp(20, 20))
    self.bgLayer:addChild(maskSp, 10)
    maskSp:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, G_VisibleSizeHeight - 520 - 20))
    maskSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6);
    self.maskSp = maskSp
    
    local maskLb = GetTTFLabel(getlocal("activity_zbxljj_mask", {}), G_t16)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setPosition(ccp(maskSp:getContentSize().width / 2, maskSp:getContentSize().height / 2))
    maskSp:addChild(maskLb, 10)
    ------------------------------------------------------------------
    local function setBtnVisible(idx)
        for i = 1, 2 do
            local btnDown = tolua.cast(self.bgLayer:getChildByTag(1000 + i), "CCSprite")
            btnDown:setVisible(false)
        end
        local btnDown = tolua.cast(self.bgLayer:getChildByTag(idx + 1000), "CCSprite")
        btnDown:setVisible(true)
        
        if(acVo.hold[self.curPage] == 0)then
            maskSp:setPositionX(20)
        else
            maskSp:setPositionX(99999)
        end
    end
    local function boxClickHandler(object, name, tag)
        if(self.curPage == tag - 1000)then
            return
        end
        self.curPage = tag - 1000
        setBtnVisible(self.curPage)
        print(self.curPage)
        self:updateUI()
    end
    
    local startPosX = 20
    local startPosY = G_VisibleSizeHeight - 227 - 10
    local interval = 300
    local subTitle = "activity_zbxljj_tab"
    for i = 1, 2 do
        local btn = CCSprite:createWithSpriteFrameName("tabBtnBig.png")
        btn:setAnchorPoint(ccp(0, 1))
        btn:setPosition(ccp(startPosX + interval * (i - 1), startPosY))
        self.bgLayer:addChild(btn)
        -- btn:setScaleX(304 / btn:getContentSize().width)
        -- btn:setScaleY(80 / btn:getContentSize().height)
        
        local btnDown = LuaCCSprite:createWithSpriteFrameName("tabBtnBig_Selected.png", boxClickHandler)
        btnDown:setAnchorPoint(ccp(0, 1))
        btnDown:setTag(1000 + i)
        btnDown:setPosition(ccp(startPosX + interval * (i - 1), startPosY))
        self.bgLayer:addChild(btnDown)
        -- btnDown:setScaleX(304 / btnDown:getContentSize().width)
        btnDown:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        -- btnDown:setScaleY(80 / btnDown:getContentSize().height)
        
        local btnLb = GetTTFLabel(getlocal(subTitle..i, {}), 25)
        btnLb:setAnchorPoint(ccp(0.5, 0.5))
        btnLb:setPosition(ccp(startPosX + interval * (i - 1) + btn:getContentSize().width / 2, startPosY - btn:getContentSize().height / 2))
        self.bgLayer:addChild(btnLb, 1)
        
        -- local noticeSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
        -- noticeSp:setAnchorPoint(ccp(1, 1))
        -- noticeSp:setPosition(ccp(btnDown:getPositionX() + interval, btnDown:getPositionY()))
        -- self.bgLayer:addChild(noticeSp, 10)
        -- self.noticeSps[i] = noticeSp
    end
    setBtnVisible(1)
    ----------------------------------------------------------------------------------------------------
    -- local midBg = CCSprite:createWithSpriteFrameName("acZbxljj_bg.png")
    -- midBg:setAnchorPoint(ccp(0.5, 1))
    -- midBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 313 - 10))
    -- self.bgLayer:addChild(midBg)
    -- midBg:setScaleX((G_VisibleSizeWidth - 40) / midBg:getContentSize().width)
    -- midBg:setTag(50000)
    
    local diamondLabel = GetBMLabel("00", G_GoldFontSrc2, 25)
    diamondLabel:setAnchorPoint(ccp(0, 0.5))
    diamondLabel:setScale(50 / diamondLabel:getContentSize().height)
    diamondLabel:setPosition(ccp(255, G_VisibleSizeHeight - 400 - 10))
    self.bgLayer:addChild(diamondLabel,1)
    self.diamondLabel = diamondLabel
    
    local midDescLb = GetTTFLabel(getlocal("activity_zbxljj_desc_mid", {}), 20)
    midDescLb:setAnchorPoint(ccp(0, 0.5))
    midDescLb:setPosition(ccp(30, G_VisibleSizeHeight - 478 - 10))
    self.bgLayer:addChild(midDescLb, 1)
    self.midDescLb = midDescLb
    
    local oneGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(oneGemsSp,1)
    oneGemsSp:setPosition(ccp(G_VisibleSizeWidth - 126 - 10, G_VisibleSizeHeight - 382 - 10))
    
    local oneCostLb = GetTTFLabel(0, 22)
    oneCostLb:setAnchorPoint(ccp(0, 0.5))
    oneCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(oneCostLb,1)
    oneCostLb:setPosition(ccp(G_VisibleSizeWidth - 126 - 10, G_VisibleSizeHeight - 382 - 10))
    self.oneCostLb = oneCostLb
    
    local function listBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        
        local function onConfirm(...)
            local function getRewardCallback(fn, serverdata)
                local ret, sData = base:checkServerData(serverdata)
                self:daDian("ac_zbxljj_"..self.curPage,1)
                if ret == true then
                    acVo:updateSpecialData(sData.data.zbxljj)
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("vip_tequanlibao_goumai_success"), 30)
                    -- FormatItem2(sData.data.zbxljj.r, true, true)
                    playerVoApi:setGems(playerVoApi:getGems() - acVo["cost"..self.curPage])
                    self:updateUI()
                end
            end
            socketHelper:zbxljj_buy(self.curPage, getRewardCallback)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), onConfirm, getlocal("dialog_title_prompt"), getlocal("activity_tyczsd_confirm_buy", {}), nil, self.layerNum + 1)
    end
    local btnItem = GetButtonItem("BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", "BtnRechargeSmall_Down.png", listBtnCallback, nil, getlocal("buy"), G_t10, 100)
    -- btnItem:setScaleX(170 / btnItem:getContentSize().width)
    -- btnItem:setScaleY(60 / btnItem:getContentSize().height)
    self.btnItem = btnItem
    self.btnItem:setEnabled(false)
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(G_VisibleSizeWidth - 130, G_VisibleSizeHeight - 438 - 10))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(btnMenu,1)
    ----------------------------------------------------------------------------------------------------
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 40, G_VisibleSizeHeight - 520 - 20), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(20, 20))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    self:updateUI()
end

function acZbxljjDialog:eventHandler(handler, fn, idx, cel)
    local acVo = acZbxljjVoApi:getAcVo()
    self.cellHeight = 146
    if fn == "numberOfCellsInTableView" then
        return #acVo.giftList1
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 60, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, 128))
        backSprie:setPosition(ccp(0, 128 / 2))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        cell:addChild(backSprie, 1)
        backSprie:setOpacity(0)
        
        local cfg = acVo["giftList"..self.curPage][idx + 1]
        local user = acVo["user"..self.curPage][idx + 1]
        local pro = acVo["pro"..self.curPage]
        
        local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        itemBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, self.cellHeight - 5))
        itemBg:setPosition(0, 0)
        itemBg:setAnchorPoint(ccp(0, 0))
        backSprie:addChild(itemBg)
        
        local titleBg = CCSprite:createWithSpriteFrameName("acDjjy_list_title1.png")
        titleBg:setPosition(0, self.cellHeight - 5)
        titleBg:setAnchorPoint(ccp(0, 1))
        backSprie:addChild(titleBg)
        
        local strDesc = getlocal("activity_zbxljj_"..cfg.type, {pro, cfg.num})
        local descLb = GetTTFLabelWrap(strDesc, G_t4, CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
        descLb:setPosition(20, 140 - 26 + 10)
        descLb:setAnchorPoint(ccp(0, 0.5))
        backSprie:addChild(descLb)
        -- descLb:setColor(ccc3(101, 227, 254))
        
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local award = FormatItem(cfg.r)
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
        
        local btnStr, btnType
        local isGet = user
        btnType = 1 --1前往 2可领取 3已领取
        btnStr = getlocal("activity_heartOfIron_goto")
        if(isGet == 1)then -- 可领取且未领取
            btnStr = getlocal("daily_scene_get")
            btnType = 2
        elseif(isGet == 2)then --已领取
            btnStr = getlocal("activity_hadReward")
            btnType = 3
        end
        
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            
            if(btnType == 1)then
                G_closeAllCommonDialog()
                G_goToDialog("zb", self.layerNum, true)
            elseif(btnType == 2)then
                local function getRewardCallback(fn, serverdata)
                    local ret, sData = base:checkServerData(serverdata)
                    self:daDian("ac_zbxljj_lq_"..self.curPage.."_"..(idx+1),1)
                    if ret == true then
                        acVo:updateSpecialData(sData.data.zbxljj)
                        FormatItem2(sData.data.zbxljj.r, true, true)
                        self:updateUI()
                    end
                end
                socketHelper:zbxljj_reward(idx + 1, self.curPage, getRewardCallback)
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
        
        if(btnType == 1)then -- 前往
            btnItem:setEnabled(true)
        elseif(btnType == 2)then -- 可领取
            btnItem:setEnabled(true)
        elseif(btnType == 3)then -- 已领取
            btnItem:setEnabled(false)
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

function acZbxljjDialog:updateUI()
    local acVo = acZbxljjVoApi:getAcVo()
    
    self.diamondLabel:setString(tostring(acVo["rebateGems"..self.curPage]))
    self.oneCostLb:setString(acVo["cost"..self.curPage])
    self.midDescLb:setString(getlocal("activity_zbxljj_desc_mid", {acVo["rebateGems"..self.curPage]}))
    
    local btnLb = tolua.cast(self.btnItem:getChildByTag(100), "CCLabelTTF")
    if(acVo.hold[self.curPage] == 0)then
        self.btnItem:setEnabled(true)
        btnLb:setString(getlocal("buy"))
    elseif(acVo.hold[self.curPage] == 1)then
        self.btnItem:setEnabled(false)
        btnLb:setString(getlocal("hasBuy"))
    end
    
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
    
    if(acVo.hold[self.curPage] == 0)then
        self.maskSp:setPositionX(20)
    else
        self.maskSp:setPositionX(99999)
    end
    
    local bg = tolua.cast(self.bgLayer:getChildByTag(50000), "CCSprite")
    if(bg)then
        bg:removeFromParentAndCleanup(true)
    end
    local midBg = CCSprite:createWithSpriteFrameName("acZbxljj_bg".. self.curPage ..".png")
    midBg:setAnchorPoint(ccp(0.5, 1))
    midBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 313 - 10))
    self.bgLayer:addChild(midBg)
    midBg:setScaleX((G_VisibleSizeWidth - 40) / midBg:getContentSize().width)
    midBg:setTag(50000)
end

function acZbxljjDialog:dispose()
    if self.bgLayer then
        self.award = {}
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

function acZbxljjDialog:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end
