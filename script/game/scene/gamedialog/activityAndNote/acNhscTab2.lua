acNhscTab2 = commonDialog:new()

function acNhscTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.curPage = 1
    self.timeLbs = {}
    self.btnLbs = {}
    
    return nc
end

function acNhscTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initView()
    return self.bgLayer
end

function acNhscTab2:getYPos(s4, s5)
    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acNhscTab2:initView()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local acVo = acNhscVoApi:getAcVo()
    local backSprite = CCSprite:createWithSpriteFrameName("acNhsc_head" .. acVo.appear .. ".jpg")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 140 - 25))
    -- backSprite:setScaleY(120 / backSprite:getContentSize().height)
    -- backSprite:setScaleX((G_VisibleSizeWidth - 40) / backSprite:getContentSize().width)
    self.bgLayer:addChild(backSprite)
    
    -- local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    -- local messageLabel = GetTTFLabel(--[[getlocal("activity_timeLabel") ..]]timeStr, G_t21)
    -- messageLabel:setAnchorPoint(ccp(0, 0.5))
    -- messageLabel:setPosition(ccp(276, G_VisibleSizeHeight - 162 - 25))
    -- self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(330, 190), getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(275, G_VisibleSizeHeight - 330 - 25))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(10)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local tabStr = {" ",getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_notice4"), " ", getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_notice3"), " ", getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_notice2", {GetTimeForItemStrState(acVo.baseTime)}), " ", getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_notice1"), " "}
        local tabColor = {nil, nil, nil, nil, nil, nil, nil, nil, nil}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    menuItemDesc:setScale(0.8)
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 45, G_VisibleSizeHeight - 173 - 15))
    self.bgLayer:addChild(menuDesc)
    ------------------------------------------------------------------
    local oneGemsSp1 = CCSprite:createWithSpriteFrameName("acNhsc_nhsc_a1.png")
    oneGemsSp1:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(oneGemsSp1)
    oneGemsSp1:setPosition(ccp(125, G_VisibleSizeHeight - 300 - 25))
    -- oneGemsSp1:setScale(40 / oneGemsSp1:getContentSize().width)
    
    local ownedLb = GetTTFLabel(getlocal("ownedPropNum"), G_t5)
    ownedLb:setAnchorPoint(ccp(0, 0.5))
    ownedLb:setPosition(ccp(125, G_VisibleSizeHeight - 300 - 25))
    self.bgLayer:addChild(ownedLb)
    self.ownedLb = ownedLb
    
    local function btnCallback(...)
        PlayEffect(audioCfg.mouseClick)
        local td = acNhscRewardDialog:new()
        td:init(self.layerNum + 1)
    end
    local btnItem1 = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", btnCallback, nil, getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_btn_pool"), G_t8)
    -- btnItem1:setScaleX(150 / btnItem1:getContentSize().width)
    -- btnItem1:setScaleY(66 / btnItem1:getContentSize().height)
    local btnMenu1 = CCMenu:createWithItem(btnItem1);
    btnMenu1:setPosition(ccp(G_VisibleSizeWidth - 100, 45))
    btnMenu1:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(btnMenu1)
    ------------------------------------------------------------------
    local function setBtnVisible(idx)
        for i = 1, 2 do
            local btnDown = tolua.cast(self.bgLayer:getChildByTag(1000 + i), "CCSprite")
            btnDown:setVisible(false)
        end
        local btnDown = tolua.cast(self.bgLayer:getChildByTag(idx + 1000), "CCSprite")
        btnDown:setVisible(true)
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
    local startPosY = G_VisibleSizeHeight - 336 - 25
    local interval = 300
    local subTitle = "activity_v" .. acVo.appear .. "_nhsc_tab2_sub"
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
    ------------------------------------------------------------------------
    -- local oneGemsSp1 = CCSprite:createWithSpriteFrameName("acNhsc_nhsc_a1.png")
    -- oneGemsSp1:setAnchorPoint(ccp(1, 0.5))
    -- self.bgLayer:addChild(oneGemsSp1)
    -- oneGemsSp1:setPosition(ccp(G_VisibleSizeWidth / 2, 90))
    -- oneGemsSp1:setScale(40 / oneGemsSp1:getContentSize().width)
    
    local oneCostLb1 = GetTTFLabel(0, 22)
    oneCostLb1:setAnchorPoint(ccp(0.5, 0.5))
    oneCostLb1:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(oneCostLb1)
    oneCostLb1:setPosition(ccp(100, 90))
    self.oneCostLb = oneCostLb1
    
    local function btnCallback(...)
        PlayEffect(audioCfg.mouseClick)
        
        local status = 0
        if(self.curPage == 1 and type(acVo.order) == "number")then -- 本人可发起订单列表
            status = 1
        elseif(self.curPage == 1 and type(acVo.order) == "string")then -- 本人已发起订单列表
            status = 2
        elseif(self.curPage == 2 and type(acVo.join) =="number")then -- 可参与的运单列表
            status = 3
        elseif(self.curPage == 2 and type(acVo.join) == "string")then -- 已参与的运单列表
            status = 4
        end
        
        if(status == 2 or status == 4)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_refresh_notice"), 30)
            return
        end
        
        if(self.curPage == 1)then
            local free = 0
            if(acNhscVoApi:isFree() == true)then
                free = 1
            end
            
            local function getRewardCallback(fn, serverdata)
                local ret, sData = base:checkServerData(serverdata)
                print_r(sData, "nhsc_sxpd")
                if ret == true then
                    acVo:updateData(sData.data.nhsc)
                    if(free == 0)then
                        playerVoApi:setGems(playerVoApi:getGems() - acVo.refreshCost)
                    end
                    acNhscVoApi:daDian(13)
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
                    self:updateUI()
                end
            end
            
            if(free == 0 and playerVoApi:getGems() < acVo.refreshCost)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("notEnoughGem"), 30)
                return
            end
            
            socketHelper:nhsc_sxpd(free, getRewardCallback)
        elseif(self.curPage == 2)then
            local function getRewardCallback(fn, serverdata)
                local ret, sData = base:checkServerData(serverdata)
                print_r(sData, "nhsc_refresh")
                if ret == true then
                    acVo:updateData(sData.data.nhsc)
                    if free==0 then
                        playerVoApi:setGems(playerVoApi:getGems() - acVo.refreshCost)
                    end
                    acNhscVoApi:daDian(14)
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
                    self:updateUI()
                end
            end
            socketHelper:nhsc_refresh(getRewardCallback)
        end
    end
    local btnItem1 = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", btnCallback, nil, getlocal("dailyTaskFlush"), G_t8)
    -- btnItem1:setScaleX(150 / btnItem1:getContentSize().width)
    -- btnItem1:setScaleY(66 / btnItem1:getContentSize().height)
    self.btnItem = btnItem1
    local btnMenu1 = CCMenu:createWithItem(btnItem1);
    btnMenu1:setPosition(ccp(100, 45))
    btnMenu1:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(btnMenu1)
    
    ------------------------------------------------------------------------
    local noDataLb = GetTTFLabel(getlocal("serverWarLocal_noData"), G_t12)
    noDataLb:setAnchorPoint(ccp(0.5, 0.5))
    noDataLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 600))
    self.bgLayer:addChild(noDataLb)
    self.noDataLb = noDataLb
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 20, G_VisibleSizeHeight - 430 - 120), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(20, 105))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    self:updateUI()
end

function acNhscTab2:eventHandler(handler, fn, idx, cel)
    local acVo = acNhscVoApi:getAcVo()
    self.cellHeight = 180
    self.cellAddH = self.curPage == 2 and G_getLS(0,40) or 0
    if fn == "numberOfCellsInTableView" then
        if(self.curPage == 1 and type(acVo.order) == "number")then -- 本人可发起订单列表
            return #acVo.gdlist
        elseif(self.curPage == 1 and type(acVo.order) == "string")then -- 本人已发起订单列表
            return #acVo.orderlist[1]
        elseif(self.curPage == 2 and type(acVo.join) == "number")then -- 可参与的运单列表
            return #acVo.orderlist[2]
        elseif(self.curPage == 2 and type(acVo.join) == "string")then -- 已参与的运单列表
            return #acVo.orderlist[2]
        end
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 20, self.cellHeight + self.cellAddH)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, (self.cellHeight + self.cellAddH) - 5))
        backSprie:setPosition(ccp(0, (self.cellHeight + self.cellAddH) / 2))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        cell:addChild(backSprie, 1)
        backSprie:setOpacity(0)
        
        local acVo = acNhscVoApi:getAcVo()
        local cfg, user, status
        if(self.curPage == 1 and type(acVo.order) == "number")then -- 本人可发起订单列表
            cfg = acVo.giftList[acVo.gdlist[idx + 1][2]][acVo.gdlist[idx + 1][1]]
            user = {}
            status = 1
        else
            cfg = acVo.giftList[acVo.orderlist[self.curPage][idx + 1][2]][acVo.orderlist[self.curPage][idx + 1][3]]
            user = acVo.orderlist[self.curPage][idx + 1]
            if(self.curPage == 1 and type(acVo.order) == "string")then -- 本人已发起订单列表
                status = 2
            elseif(self.curPage == 2 and type(acVo.join) == "number")then -- 可参与的运单列表
                status = 3
            elseif(self.curPage == 2 and type(acVo.join) == "string")then -- 已参与的运单列表
                status = 4
            end
        end
        
        local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        itemBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, self.cellHeight + self.cellAddH - 10))
        itemBg:setPosition(0, 5)
        itemBg:setAnchorPoint(ccp(0, 0))
        backSprie:addChild(itemBg)
        
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local bg = {"fragmentBg1.png", "fragmentBg2.png", "fragmentBg3.png", "fragmentBg4.png"}
        local function onBoxClickCallback(...)
            if checkTvScroll() == false then
                return
            end
            PlayEffect(audioCfg.mouseClick)
            G_showReward(cfg.r, self.layerNum, CCSizeMake(600, 600), _, _, getlocal("alliance_rewardlist_pro"))
        end
        local iconBg = LuaCCSprite:createWithSpriteFrameName(bg[cfg.color], onBoxClickCallback)
        iconBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        iconBg:setAnchorPoint(ccp(0.5, 0.5))
        iconBg:setPosition(ccp(88, 97+self.cellAddH))
        backSprie:addChild(iconBg)
        
        local icon = LuaCCSprite:createWithSpriteFrameName("ac_yrj_box1.png", onBoxClickCallback)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setPosition(ccp(88, 97+self.cellAddH))
        backSprie:addChild(icon)
        
        local titleStr, timeStr, noticeStr, priceStr, btnStr, statusStr = "", "", "", "", "", ""
        local xx1,xx2=""
        if(status == 1)then
            xx1="activity_v" .. acVo.appear .. "_nhsc_tab2_box_type"..idx+1
            xx2=getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_box" .. cfg.color .. "_name")
            -- print(xx1,xx2,getlocal(xx1),getlocal(xx1,{xx2}),"....d...d....1")
            titleStr = getlocal(xx1,{xx2})
        else
            xx1="activity_v" .. acVo.appear .. "_nhsc_tab2_box_type"..user[2]
            xx2=getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_box" .. cfg.color .. "_name")
            -- print(xx1,xx2,getlocal(xx1),getlocal(xx1,{xx2}),"....d...d....2")
            titleStr = getlocal(xx1,{xx2})
        end
        if(status == 1)then -- 需要时间
            timeStr = getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_time_need", {GetTimeForItemStrState(cfg.time)})
        else -- 剩余时间
            timeStr = getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_time_left", {GetTimeForItemStrState(user[5] - base.serverTime)})
        end
        if((status == 3 or status == 4) and user[7] and tonumber(user[7]) < 1000000)then -- 系统订单
        elseif(status == 3 or status == 4)then -- 订单发起人
            noticeStr = getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_buyer", {user[6]})
        end
        if(status == 1 or status == 3)then -- 需要代币数
            priceStr = getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_need", {cfg.num})
        elseif(user[5] <= base.serverTime)then -- 已抵达
            priceStr = getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_completed")
        else --可加速
            priceStr = getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_cost", {acVo.timeWorth})
        end
        if(status == 1)then -- 可拼单
            btnStr = getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_btn_buy")
        elseif(status == 3)then -- 可参与拼单
            btnStr = getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_btn_join")
        elseif((status == 2 or status == 4) and user[5] <= base.serverTime)then -- 可领取
            btnStr = getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_btn_get")
        else --可加速
            btnStr = getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_btn_speed", {})
        end
        if(user[5] and user[5] <= base.serverTime)then --已抵达不显示
            statusStr = ""
        elseif(status == 1)then --可减少时间
            statusStr = getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_time_reduce", {GetTimeForItemStrState(cfg.time - acVo.baseTime)})
        elseif(status == 3)then
            statusStr = getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_time_reduce", {GetTimeForItemStrState(((user[5] - base.serverTime - acVo.baseTime) > 0 and {(user[5] - base.serverTime - acVo.baseTime)} or {0})[1])})
        else -- 未完成订单
            if self.curPage == 2 then
                statusStr=""
            else
                statusStr = getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_undone", {user[4]})
            end
        end
        
        local descLb = GetTTFLabelWrap(titleStr, 20, CCSizeMake(300, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        descLb:setPosition(145, 130+self.cellAddH)
        descLb:setAnchorPoint(ccp(0, 0.5))
        backSprie:addChild(descLb)
        
        local subLb = GetTTFLabel(timeStr, G_t21)
        subLb:setAnchorPoint(ccp(0, 0.5))
        subLb:setPosition(ccp(145, 65+self.cellAddH))
        backSprie:addChild(subLb)
        self.timeLbs[idx + 1] = subLb
        
        local bottomLb = GetTTFLabel(noticeStr, G_t3)
        bottomLb:setAnchorPoint(ccp(0, 0.5))
        bottomLb:setPosition(ccp(20, 25+self.cellAddH))
        backSprie:addChild(bottomLb)
        
        local rightLb = GetTTFLabel(statusStr, G_getLS(20,16))
        rightLb:setAnchorPoint(ccp(1, 0.5))
        rightLb:setPosition(ccp(580, 25))
        backSprie:addChild(rightLb)
        
        local priceLb = GetTTFLabel(priceStr, G_getLS(25,18))
        priceLb:setAnchorPoint(ccp(0.5, 0.5))
        priceLb:setPosition(ccp(510, 113 + 10+self.cellAddH))
        backSprie:addChild(priceLb)
        
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            if checkTvScroll() == false then
                return
            end
            
            local function sendReportHandler(id)
                base.lastSendTime = base.serverTime
                local channelType = 1 -- 军团
                local sender = playerVoApi:getUid()
                local senderName = playerVoApi:getPlayerName()
                
                local message = getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_share_text", {titleStr})
                local params = playerVoApi:getPlayerDataForChatMsg(channelType, 2, message)
                params["nhscShareData"] = {ownId = playerVoApi:getUid(), et = base.serverTime + cfg.time, orderId = id, num = cfg.num, boxName = titleStr, boxType = idx + 1, senderName = senderName}
                local aid = playerVoApi:getPlayerAid()
                -- if channelType == 1 then
                -- chatVoApi:sendChatMessage(1, sender, senderName, 0, "", params)
                -- elseif aid then
                chatVoApi:sendChatMessage(aid + 1, sender, senderName, 0, "", params)
                -- end
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("shareSuccess"), 28)
            end
            
            if(status == 1)then -- 可拼单
                if(acVo.nhsc_a1 < cfg.num)then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_newTech_pNotEnought"), 30)
                    return
                end
                
                local function getRewardCallback(fn, serverdata)
                    local ret, sData = base:checkServerData(serverdata)
                    print_r(sData, "nhsc_fqpd")
                    if ret == true then
                        acVo:updateData(sData.data.nhsc)
                        -- FormatItem2(sData.data.nhsc.reward, true, true)
                        acNhscVoApi:daDian(3 + idx + 1)
                        sendReportHandler(sData.data.nhsc.orderlist[1][1][1])
                        self:updateUI()
                    end
                end
                socketHelper:nhsc_fqpd(idx + 1, acVo.gdlist[idx + 1][1], getRewardCallback)
            elseif(status == 3)then -- 可参与
                if playerVoApi:getPlayerLevel() < acVo.orderlist[self.curPage][idx + 1][8] then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("lv_not_enough"), 30)
                    return
                end
                if(acVo.nhsc_a1 < cfg.num)then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_newTech_pNotEnought"), 30)
                    return
                end
                
                local function getRewardCallback(fn, serverdata)
                    local ret, sData = base:checkServerData(serverdata)
                    print_r(sData, "nhsc_cypd")
                    if ret == true then
                        acVo:updateData(sData.data.nhsc)
                        -- FormatItem2(sData.data.nhsc.reward, true, true)
                        acNhscVoApi:daDian(7 + user[2])
                        self:updateUI()
                    end
                end
                socketHelper:nhsc_cypd(user[1], getRewardCallback)
            elseif((status == 2 or status == 4) and user[5] <= base.serverTime)then -- 已抵达 领取奖励
                local function getRewardCallback(fn, serverdata)
                    local ret, sData = base:checkServerData(serverdata)
                    print_r(sData, "nhsc_lqpd")
                    if ret == true then
                        acVo:updateData(sData.data.nhsc)
                        FormatItem2(sData.data.nhsc.reward, true, true)
                        self:updateUI()
                    end
                end
                socketHelper:nhsc_lqpd((status == 2 and {1} or {2})[1], getRewardCallback)
            else -- 加速
                if(user[5] - base.serverTime <= acVo.baseTime)then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_speed_notice"), 30)
                    return
                end

                if playerVo.gems < 1 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("notEnoughGem"), 30)
                    return
                end
                
                local function buyCallback(count)
                    if(count > math.ceil((user[5] - base.serverTime - acVo.baseTime) / acVo.timeWorth))then
                        count = math.ceil((user[5] - base.serverTime - acVo.baseTime) / acVo.timeWorth)
                    end
                    local function getRewardCallback(fn, serverdata)
                        local ret, sData = base:checkServerData(serverdata)
                        print_r(sData, "nhsc_jspd")
                        if ret == true then
                            acVo:updateData(sData.data.nhsc)
                            -- FormatItem2(sData.data.nhsc.reward, true, true)
                            acNhscVoApi:daDian(12, count)
                            playerVoApi:setGems(sData.data.nhsc.curgems)
                            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_v".. acVo.appear .."_nhsc_tab2_speed_success_notice",{sData.data.nhsc.realcost}), 28)
                            self:updateUI()
                        end
                    end
                    socketHelper:nhsc_jspd(count, (status == 2 and {1} or {2})[1], getRewardCallback)
                end
                
                local td = acNhscSmallDialog:new()
                td:init(self.layerNum + 1, cfg, user, cfg.color, math.min(playerVoApi:getGems(), math.ceil((user[5] - base.serverTime - acVo.baseTime) / acVo.timeWorth)), buyCallback)
            end
        end
        local btnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", listBtnCallback, nil, btnStr, G_getLS(22,20), 7)
        -- btnItem:setScaleX(140 / btnItem:getContentSize().width)
        -- btnItem:setScaleY(63 / btnItem:getContentSize().height)
        local btnMenu = CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(510, 68 + 10+self.cellAddH))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
        backSprie:addChild(btnMenu)
        
        self.btnLbs[idx + 1] = tolua.cast(btnItem:getChildByTag(7), "CCLabelTTF")
        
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

function acNhscTab2:updateUI()
    local acVo = acNhscVoApi:getAcVo()
    
    self.timeLbs = {}
    self.btnLbs = {}
    self.tv:reloadData()
    
    if(self.curPage == 2 and type(acVo.join) == "number" and #acVo.orderlist[2] < 1)then
        self.noDataLb:setVisible(true)
    else
        self.noDataLb:setVisible(false)
    end
    
    self.ownedLb:setString(getlocal("ownedPropNum", {acVo.nhsc_a1}))
    
    if(self.curPage == 1)then
        self.btnItem:setEnabled(true)
        if(acNhscVoApi:isFree() == true)then
            self.oneCostLb:setString(getlocal("daily_lotto_tip_2"))
        else
            self.oneCostLb:setString(tostring(acVo.refreshCost)..getlocal("gem"))
        end
    elseif(self.curPage == 2)then
        if(base.serverTime > acVo.cd)then --可刷新
            self.oneCostLb:setString(getlocal(" "))
            self.btnItem:setEnabled(true)
        else
            self.oneCostLb:setString(GetTimeForItemStrState(acVo.cd - base.serverTime))
            self.btnItem:setEnabled(false)
        end
    end
end

function acNhscTab2:tick()
    local acVo = acNhscVoApi:getAcVo()
    local cfg, user, status
    if(self.curPage == 1 and type(acVo.order) == "number")then -- 本人可发起订单列表
    else
        if(self.curPage == 1 and type(acVo.order) == "string")then -- 本人已发起订单列表
            status = 2
        elseif(self.curPage == 2 and type(acVo.join) =="number")then -- 可参与的运单列表
            status = 3
        elseif(self.curPage == 2 and type(acVo.join) == "string")then -- 已参与的运单列表
            status = 4
        end
        
        for k, v in pairs(acVo.orderlist[self.curPage]) do
            cfg = acVo.giftList[acVo.orderlist[self.curPage][k][2]][acVo.orderlist[self.curPage][k][3]]
            user = acVo.orderlist[self.curPage][k]
            -- print_r(cfg)
            -- print_r(user)
            
            local timeStr
            if(status == 1)then
                timeStr = getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_time_need", {GetTimeForItemStrState(cfg.time)})
            else
                timeStr = getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_time_left", {GetTimeForItemStrState(user[5] - base.serverTime)})
            end
            -- print(status,timeStr)
            
            if(user[5] - base.serverTime > 0)then
                if(self and self.timeLbs and self.timeLbs[k])then
                    self.timeLbs[k]:setString(timeStr)
                end
            elseif(user[5] - base.serverTime <= 0)then
                if(self and self.timeLbs and self.timeLbs[k])then
                    self.timeLbs[k]:setString(getlocal("activity_pdd_tab2_list_time", {getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_completed")}))
                end
            end
            
            if((status == 2 or status == 4) and user[5] <= base.serverTime)then -- 可领取
                self.btnLbs[k]:setString(getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_btn_get"))
            end
        end
    end
    
    if(self.curPage == 2)then
        if(base.serverTime > acVo.cd)then --可刷新
            self.oneCostLb:setString(getlocal(" "))
            self.btnItem:setEnabled(true)
        else
            self.oneCostLb:setString(GetTimeForItemStrState(acVo.cd - base.serverTime))
            self.btnItem:setEnabled(false)
        end
    end
end

function acNhscTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

--------------------------------------------------
acNhscSmallDialog = smallDialog:new()

function acNhscSmallDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acNhscSmallDialog:tick()
    local acVo = acNhscVoApi:getAcVo()
    self.midDescLb:setString(getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_time_left", {GetTimeForItemStrState(self.user[5] - base.serverTime - self.count * acVo.timeWorth)}))
end

function acNhscSmallDialog:dispose()
    base:removeFromNeedRefresh(self)
end

function acNhscSmallDialog:init(layerNum, cfg, user, color, max, callback)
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
    
    self.user = user
    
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
    local acVo = acNhscVoApi:getAcVo()
    
    local titleLb = GetTTFLabel(getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_btn_speed"), G_t23)
    titleLb:setPosition(visibleSizeWidth / 2, visibleSizeHeight - 50)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    
    local bg = {"fragmentBg1.png", "fragmentBg2.png", "fragmentBg3.png", "fragmentBg4.png"}
    local function onBoxClickCallback(...)
        -- PlayEffect(audioCfg.mouseClick)
        -- G_showReward(cfg.r, self.layerNum, CCSizeMake(600, 600))
    end
    local iconBg = LuaCCSprite:createWithSpriteFrameName(bg[color], onBoxClickCallback)
    iconBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    iconBg:setAnchorPoint(ccp(1, 0.5))
    iconBg:setPosition(ccp(64 + 116, visibleSizeHeight - 150))
    self.bgLayer:addChild(iconBg)
    
    local icon = LuaCCSprite:createWithSpriteFrameName("ac_yrj_box1.png", onBoxClickCallback)
    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    icon:setAnchorPoint(ccp(0.5, 0.5))
    icon:setPosition(ccp(iconBg:getPositionX() - iconBg:getContentSize().width / 2, visibleSizeHeight - 150))
    self.bgLayer:addChild(icon)
    
    local nameLb = GetTTFLabel(getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_box" .. cfg.color .. "_name"), 20)
    nameLb:setPosition(64 + 116 + 20, visibleSizeHeight - 150 + 35)
    nameLb:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(nameLb)
    
    local midDescLb = GetTTFLabelWrap("", 20, CCSizeMake(300, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    midDescLb:setPosition(64 + 116 + 20, visibleSizeHeight - 150 - 25)
    midDescLb:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(midDescLb)
    self.midDescLb = midDescLb
    
    -- local rightGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    -- rightGemsSp:setAnchorPoint(ccp(1, 0.5))
    -- self.bgLayer:addChild(rightGemsSp)
    -- rightGemsSp:setPosition(ccp(410, visibleSizeHeight - 360))
    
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
        m_numLb:setString(GetTimeForItemStrState(acVo.timeWorth * count))
        -- numLabel:setString("x" .. count)
        rightCostLb:setString(getlocal("activity_superEquipOff_des_gold", {count}))
        midDescLb:setString(getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_time_left", {GetTimeForItemStrState(user[5] - base.serverTime - count * acVo.timeWorth)}))
        self.count = count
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
    function btnCallback(...)
        self:close()
        callback(math.floor(slider:getValue()))
    end
    
    local btnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", btnCallback, nil, getlocal("confirm"), G_t8)
    -- btnItem:setScaleX(170/btnItem:getContentSize().width)
    -- btnItem:setScaleY(63/btnItem:getContentSize().height)
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(visibleSizeWidth / 2, visibleSizeHeight - 360))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(btnMenu)
    
    base:addNeedRefresh(self)
end

-------------------------------------------------------------------
acNhscRewardDialog = smallDialog:new()

function acNhscRewardDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acNhscRewardDialog:init(layerNum)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    
    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png", CCRect(168, 86, 10, 10), touchHander)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(590, 680)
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
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.bgLayer:getContentSize().width - 40, self.bgLayer:getContentSize().height - 120), nil)
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(20, 20))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(0)
    
    local acVo = acNhscVoApi:getAcVo()
    local titleLb = GetTTFLabel(getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_btn_pool"), G_getLS(34,24))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(visibleSizeWidth / 2, visibleSizeHeight - 45))
    self.bgLayer:addChild(titleLb)
    
    -- 关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png", "closeBtn_Down.png", "closeBtn_Down.png", close, nil, nil, nil);
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.closeBtn:setPosition(ccp(self.bgSize.width - closeBtnItem:getContentSize().width, self.bgSize.height - closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)
end

function acNhscRewardDialog:eventHandler(handler, fn, idx, cel)
    local size = CCSizeMake(550, G_getLS(140,160))
    if fn == "numberOfCellsInTableView" then
        return 4
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize = size
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local bg = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        bg:setContentSize(CCSizeMake(550, size.height - 10))
        -- bg:setAnchorPoint(ccp(1,1))
        bg:setPosition(ccp(size.width / 2, size.height / 2))
        cell:addChild(bg)
        
        local bg = {"fragmentBg1.png", "fragmentBg2.png", "fragmentBg3.png", "fragmentBg4.png"}
        local iconBg = LuaCCSprite:createWithSpriteFrameName(bg[idx + 1], function()end)
        iconBg:setAnchorPoint(ccp(0.5, 0.5))
        iconBg:setPosition(ccp(80, size.height / 2))
        cell:addChild(iconBg)
        
        local icon = CCSprite:createWithSpriteFrameName("ac_yrj_box1.png")
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setPosition(ccp(80, size.height / 2))
        cell:addChild(icon)
        
        local acVo = acNhscVoApi:getAcVo()
        local nameLb = GetTTFLabel(getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_box" .. idx + 1 .. "_name"), 20)
        nameLb:setPosition(160, size.height -10)
        nameLb:setAnchorPoint(ccp(0, 1))
        cell:addChild(nameLb)
        
        local lb = GetTTFLabelWrap(getlocal("activity_v" .. acVo.appear .. "_nhsc_tab2_box" .. idx + 1 .. "_desc", {acVo.itemNum[idx + 1], GetTimeForItemStrState(acVo.timeNum[idx + 1])}), 20, CCSizeMake(350, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        lb:setAnchorPoint(ccp(0, 0.5))
        lb:setPosition(ccp(160, size.height / 2 - 15))
        cell:addChild(lb)
        lb:setColor(G_subTitleColor)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
        
    end
end
