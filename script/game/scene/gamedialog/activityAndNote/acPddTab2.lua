acPddTab2 = {}
function acPddTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.curPage = 1
    self.timeLbs = {}
    
    return nc;
end

function acPddTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self.isToday = acPddVoApi:isToday()
    self:initTableView()
    return self.bgLayer
end

function acPddTab2:initTableView()
    self:initTitle()
end

function acPddTab2:initTitle()
    local function bgClick(...)
    end
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acPddVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t23)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_pdd_tab2_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        local sd = smallDialog:new()
        local tabStr = {" ", getlocal("activity_pdd_tab2_notice3"), " ", getlocal("activity_pdd_tab2_notice2"), " ", getlocal("activity_pdd_tab2_notice1"), " "}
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
    
    -- self.cellLen = SizeOfTable(acVo.taskList)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 330 - 60 - 30), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, 35 + 60))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    local function toPage(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.pdd then
            print_r(sData, "pdd_page"..self.curPage)
            acPddVoApi:updata(sData.data.pdd)
            self:updateUI()
        end
    end
    
    local function previousPage(...)
        PlayEffect(audioCfg.mouseClick)
        if(self.curPage < 2)then
            return
        end
        self.curPage = self.curPage - 1
        socketHelper:pdd_page(self.curPage, toPage)
    end
    
    local function nextPage(...)
        PlayEffect(audioCfg.mouseClick)
        if(self.curPage + 1 > acVo.bigpage)then
            return
        end
        self.curPage = self.curPage + 1
        socketHelper:pdd_page(self.curPage, toPage)
    end
    
    local buyItem1 = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", previousPage, 1, getlocal("activity_pdd_tab2_previous_page"), 25)
    buyItem1:setScaleX(143 / buyItem1:getContentSize().width)
    buyItem1:setScaleY(60 / buyItem1:getContentSize().height)
    buyItem1:setAnchorPoint(ccp(0.5, 0.5))
    local buyBtn1 = CCMenu:createWithItem(buyItem1)
    buyBtn1:setPosition(ccp(95, 55))
    buyBtn1:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.bgLayer:addChild(buyBtn1)
    
    local buyItem2 = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", nextPage, 1, getlocal("activity_pdd_tab2_next_page"), 25)
    buyItem2:setScaleX(143 / buyItem1:getContentSize().width)
    buyItem2:setScaleY(60 / buyItem1:getContentSize().height)
    buyItem2:setAnchorPoint(ccp(0.5, 0.5))
    local buyBtn2 = CCMenu:createWithItem(buyItem2)
    buyBtn2:setPosition(ccp(545, 55))
    buyBtn2:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.bgLayer:addChild(buyBtn2)
    
    local descMidLb = GetTTFLabel(getlocal("activity_pdd_tab2_mid_desc", {acVo.startLimit}), G_t23)
    descMidLb:setAnchorPoint(ccp(0.5, 0.5))
    descMidLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 300))
    self.bgLayer:addChild(descMidLb)
    
    local pageLb = GetTTFLabel(self.curPage .. "/" .. acVo.bigpage, G_t5)
    pageLb:setAnchorPoint(ccp(0.5, 0.5))
    pageLb:setPosition(ccp(G_VisibleSizeWidth / 2, 50))
    self.bgLayer:addChild(pageLb)
    self.pageLb = pageLb
    
    local noDataLb = GetTTFLabel(getlocal("serverWarLocal_noData"), G_t12)
    noDataLb:setAnchorPoint(ccp(0.5, 0.5))
    noDataLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 555))
    self.bgLayer:addChild(noDataLb)
    self.noDataLb = noDataLb
    
    local topforbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topforbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, 300))
    topforbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    topforbidSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight)
    topforbidSp:setAnchorPoint(ccp(0.5, 1))
    self.bgLayer:addChild(topforbidSp)
    topforbidSp:setOpacity(0)
    
    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, 90))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    bottomForbidSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 0))
    self.bgLayer:addChild(bottomForbidSp)
    bottomForbidSp:setOpacity(0)
    
    self:updateUI()
end

function acPddTab2:eventHandler(handler, fn, idx, cel)
    self.cellHeight = 137
    local acVo = acPddVoApi:getAcVo()
    if fn == "numberOfCellsInTableView" then
        return #acVo.list
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_VisibleSizeWidth, self.cellHeight)
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("acPdd_list_bg2.png", CCRect(4, 7, 124, 119), function () end)
        bkg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, self.cellHeight - 5))
        bkg:setPosition(ccp(20, 0))
        bkg:setAnchorPoint(ccp(0, 0))
        bkg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        cell:addChild(bkg)
        
        local listIdx = idx + 1
        local acVo = acPddVoApi:getAcVo()
        local listData = acVo.list[listIdx]
        local cfg = acVo.shopList[listData.id]
        
        local titleBgSp
        if(acVo.fqnum > 0 and listIdx <= acVo.fqnum)then
            titleBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("acPdd_title_bg3.png", CCRect(134, 2, 1, 24), function () end)
        elseif(acVo.cynum > 0 and listIdx <= acVo.cynum + acVo.fqnum)then
            titleBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("acPdd_title_bg2.png", CCRect(134, 2, 1, 24), function () end)
        else
            titleBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("acPdd_title_bg1.png", CCRect(134, 2, 1, 24), function () end)
        end
        titleBgSp:setContentSize(CCSizeMake(300, 31))
        titleBgSp:setAnchorPoint(ccp(0, 1))
        bkg:addChild(titleBgSp)
        titleBgSp:setPosition(ccp(-1, bkg:getContentSize().height))
        
        local function isJoin() --是否参与
            for k, v in pairs(acVo.uidkeys) do
                if(listData.key == v)then
                    return 2 --已拼单
                end
            end
            if(listData.people >= cfg.needNum)then --是否拼满
                return 3 -- 已拼满
            else
                return 1 --可拼单
            end
        end
        
        local function isPurchased() --是否购买
            local isPurchased = false
            for k, v in pairs(acVo.bykeys) do
                if(listData.key == v)then
                    isPurchased = true
                end
            end
            for k, v in pairs(acVo.mykeys) do
                if(listData.key == v)then
                    isPurchased = true
                end
            end
            if(isPurchased == true)then
                return 2 --已购买
            end
            if((listData.uid == playerVoApi:getUid() or isJoin() == 2) and listData.people >= cfg.needNum)then
                return 1 --可购买
            else
                return 0 --未购买
            end
        end
        
        local titleStr
        if(listData.uid == playerVoApi:getUid())then
            titleStr = getlocal("activity_pdd_tab2_list_title_my")
        elseif(isJoin() == 2)then
            titleStr = getlocal("activity_pdd_tab2_list_title", {listData.nickname}) .. "(" .. getlocal("activity_pdd_tab2_have_pdd") .. ")"
        else
            titleStr = getlocal("activity_pdd_tab2_list_title", {listData.nickname})
        end
        
        local nameLb = GetTTFLabel(titleStr, 20)
        nameLb:setAnchorPoint(ccp(0, 0.5))
        -- nameLb:setColor(ccc3(255, 255, 255))
        bkg:addChild(nameLb)
        nameLb:setPosition(ccp(10, bkg:getContentSize().height - 12))
        
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        local rd = cfg.r
        local itemName
        for k2, v2 in pairs(FormatItem(rd, true, true)) do
            local icon, iconScale
            v2.num = v2.num * listData.bn
            itemName = v2.name
            icon, iconScale = G_getItemIcon(v2, 80, true, self.layerNum, checkTvScroll)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0, 0))
            icon:setPosition(20, 15)
            bkg:addChild(icon)
            local numLb = GetTTFLabel("x"..FormatNumber(v2.num --[[* listData.bn]]), 20)
            numLb:setAnchorPoint(ccp(1, 0))
            numLb:setScale(1 / iconScale)
            numLb:setPosition(icon:getContentSize().width - 5, 0)
            icon:addChild(numLb)
        end
        
        local numsLb = GetTTFLabelWrap(getlocal("activity_pdd_tab2_list_nums", {listData.people, cfg.needNum}), G_t5, CCSizeMake(210, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        numsLb:setPosition(ccp(130, 76))
        numsLb:setAnchorPoint(ccp(0, 0.5))
        bkg:addChild(numsLb)
        -- if(listData.people >= cfg.needNum)then
        --     numsLb:setColor(G_ownedColor)
        -- else
        --     numsLb:setColor(G_notOwnedColor)
        -- end
        
        local timesLb = GetTTFLabelWrap(getlocal("activity_pdd_tab2_list_time", {GetTimeForItemStrState(listData.lt - base.serverTime)}), G_t23, CCSizeMake(210, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        timesLb:setPosition(ccp(130, 40))
        timesLb:setAnchorPoint(ccp(0, 0.5))
        -- timesLb:setColor(ccc3(101, 227, 254))
        bkg:addChild(timesLb)
        self.timeLbs[idx + 1] = timesLb
        
        if(listData.uid == playerVoApi:getUid())then
        else
            local leftGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
            leftGemsSp:setAnchorPoint(ccp(1, 0.5))
            bkg:addChild(leftGemsSp)
            leftGemsSp:setPosition(ccp(400, 95))
            
            local leftCostLb = GetTTFLabel(acVo.partCost + (listData.bn - 1) * acVo.isUp * acVo.partCost, 22)
            leftCostLb:setAnchorPoint(ccp(0, 0.5))
            -- leftCostLb:setColor(ccc3(255, 255, 255))
            bkg:addChild(leftCostLb)
            leftCostLb:setPosition(ccp(400, 95))
        end
        
        local rightGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        rightGemsSp:setAnchorPoint(ccp(1, 0.5))
        bkg:addChild(rightGemsSp)
        rightGemsSp:setPosition(ccp(510, 95))
        
        local rightCostLb = GetTTFLabel(cfg.price2 * listData.bn, 22)
        rightCostLb:setAnchorPoint(ccp(0, 0.5))
        -- rightCostLb:setColor(ccc3(255, 255, 255))
        bkg:addChild(rightCostLb)
        rightCostLb:setPosition(ccp(510, 95))
        
        -- 按钮文字状态
        local btn1Str, btn2Str
        if(listData.uid == playerVoApi:getUid())then --自己发起的
            btn1Str = "ac_beerfestival_lab11"
        else --别人的订单
            if(isJoin() == 1)then --可拼单
                btn1Str = "activity_pdd_small_pdd"
            elseif(isJoin() == 2 and listData.people < cfg.needNum)then --我参与的且未拼满则可以分享
                btn1Str = "ac_beerfestival_lab11"
            elseif(isJoin() == 2 and listData.people >= cfg.needNum)then --已拼单 且拼满
                btn1Str = "activity_pdd_tab2_full"
            elseif(isJoin() == 3)then --已拼满 且未参与此拼单
                btn1Str = "activity_pdd_tab2_full"
            end
        end
        if(isPurchased() == 0 or isPurchased() == 1)then
            btn2Str = "buy"
        elseif(isPurchased() == 2)then
            btn2Str = "hasBuy"
        end
        
        local function goShare()
            local acVo = acPddVoApi:getAcVo()
            
            local function sendReportHandler(tag, object)
                base.lastSendTime = base.serverTime
                local channelType = tag or 1
                local sender = playerVoApi:getUid()
                local senderName = playerVoApi:getPlayerName()
                
                local message = getlocal("activity_pdd_share_text", {itemName, (cfg.needNum - listData.people)})
                local params = playerVoApi:getPlayerDataForChatMsg(channelType, 2, message)
                params["pddShareData"] = {ownId = playerVoApi:getUid(), et = listData.lt, orderId = listData.key}
                local aid = playerVoApi:getPlayerAid()
                if channelType == 1 then
                    chatVoApi:sendChatMessage(1, sender, senderName, 0, "", params)
                elseif aid then
                    chatVoApi:sendChatMessage(aid + 1, sender, senderName, 0, "", params)
                end
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("shareSuccess"), 28)
            end
            require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
            allianceSmallDialog:selectChannelDialog("PanelHeaderPopup.png", CCSizeMake(450, 350), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), true, self.layerNum + 1, sendReportHandler)
        end
        
        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function leftBtnCallback()
            if(checkTvScroll() == false)then
                return
            end
            PlayEffect(audioCfg.mouseClick)
            
            if(listData.lt - base.serverTime <= 0)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_bindcontinueRecharge_over"), 30)
                return
            end
            
            if(listData.uid == playerVoApi:getUid())then --自己发起的,则为分享
                goShare()
            elseif(isJoin() == 2 and listData.people < cfg.needNum)then --我参与的且未拼满则可以分享
                goShare()
            else-- 可拼单
                if(playerVoApi:getPlayerLevel() < cfg.num)then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_pdd_tab1_condition1", {cfg.num}), 30)
                    return
                end
                
                if(acVo.ob[listData.id] < listData.bn)then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_pdd_tab1_condition2", {cfg.num}), 30)
                    return
                end
                
                if playerVo.gems < acVo.partCost + (listData.bn - 1) * acVo.isUp * acVo.partCost then
                    local num = (acVo.partCost + (listData.bn - 1) * acVo.isUp * acVo.partCost) - playerVo.gems
                    local smallD = smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"),
                    getlocal("gemNotEnough", {(acVo.partCost + (listData.bn - 1) * acVo.isUp * acVo.partCost), playerVo.gems, num}), nil, self.layerNum + 1)
                    return
                end
                
                local function confirmBuy(...)
                    local function realSwitchSubTab(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true and sData.data.pdd then
                            print_r(sData, "pdd_pinorbuy1")
                            if(sData.data.pdd.isfull and sData.data.pdd.isfull == 1)then -- 已满,需要刷新此单数据并提示
                                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_pdd_fail_notice"), 30)
                            else -- 拼单成功
                                playerVoApi:setGems(playerVoApi:getGems() - (acVo.partCost + (listData.bn - 1) * acVo.isUp * acVo.partCost))
                                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_pdd_success"), 30)
                                -- print("拼单成功打点", listData.people, cfg.needNum, type(listData.people), type(cfg.needNum))
                                if(listData.people == cfg.needNum - 1)then
                                    acPddVoApi:daDian(#acVo.shopList * 2 + listData.id, 1)
                                end
                            end
                            acPddVoApi:updata(sData.data.pdd)
                            self.curPage = sData.data.pdd.page
                            self:updateUI()
                        end
                    end
                    socketHelper:pdd_pinorbuy(listData.id, 1, listData.key, listData.bn, realSwitchSubTab)
                end
                smallDialog:new():initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), confirmBuy, getlocal("dialog_title_prompt"), getlocal("activity_pdd_join_notice", {acVo.partCost + (listData.bn - 1) * acVo.isUp * acVo.partCost}), nil, self.layerNum + 1)
            end
        end
        
        local function rightBtnCallback()
            if(checkTvScroll() == false)then
                return
            end
            PlayEffect(audioCfg.mouseClick)
            
            if(listData.lt - base.serverTime <= 0)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_bindcontinueRecharge_over"), 30)
                return
            end
            
            if playerVo.gems < listData.bn * cfg.price2 then
                local num = (listData.bn * cfg.price2) - playerVo.gems
                local smallD = smallDialog:new()
                smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"),
                getlocal("gemNotEnough", {(listData.bn * cfg.price2), playerVo.gems, num}), nil, self.layerNum + 1)
                return
            end
            
            local function confirmBuy(...)
                local function realSwitchSubTab(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.pdd then
                        print_r(sData, "pdd_pinorbuy2")
                        acPddVoApi:updata(sData.data.pdd)
                        FormatItem2(sData.data.pdd.r, true, true)
                        playerVoApi:setGems(playerVoApi:getGems() - listData.bn * cfg.price2)
                        acPddVoApi:daDian(#acVo.shopList * 3 + listData.id, listData.bn)
                        self.curPage = sData.data.pdd.page
                        self:updateUI()
                    end
                end
                socketHelper:pdd_pinorbuy(listData.id, 2, listData.key, listData.bn, realSwitchSubTab)
            end
            smallDialog:new():initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), confirmBuy, getlocal("dialog_title_prompt"), getlocal("activity_tyczsd_confirm_buy"), nil, self.layerNum + 1)
        end
        
        local buyItem1 = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", leftBtnCallback, 1, getlocal(btn1Str, {}), 25)
        buyItem1:setScaleX(113 / buyItem1:getContentSize().width)
        buyItem1:setScaleY(54 / buyItem1:getContentSize().height)
        buyItem1:setAnchorPoint(ccp(0.5, 0.5))
        local buyBtn1 = CCMenu:createWithItem(buyItem1)
        buyBtn1:setPosition(ccp(400, 58))
        buyBtn1:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        bkg:addChild(buyBtn1)
        
        local buyItem2 = GetButtonItem("BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", "BtnRechargeSmall_Down.png", rightBtnCallback, 1, getlocal(btn2Str, {}), 25)
        buyItem2:setScaleX(113 / buyItem1:getContentSize().width)
        buyItem2:setScaleY(54 / buyItem1:getContentSize().height)
        buyItem2:setAnchorPoint(ccp(0.5, 0.5))
        local buyBtn2 = CCMenu:createWithItem(buyItem2)
        buyBtn2:setPosition(ccp(520, 58))
        buyBtn2:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        bkg:addChild(buyBtn2)
        
        -- local closeItem = GetButtonItem("acPdd_close1.png", "acPdd_close2.png", "acPdd_close1.png", gotoFun, 1, nil, 25)
        -- -- closeItem:setScaleX(113 / buyItem1:getContentSize().width)
        -- -- closeItem:setScaleY(54 / buyItem1:getContentSize().height)
        -- closeItem:setAnchorPoint(ccp(1, 1))
        -- local closeBtn = CCMenu:createWithItem(closeItem)
        -- closeBtn:setPosition(ccp(bkg:getContentSize().width, bkg:getContentSize().height))
        -- closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        -- bkg:addChild(closeBtn)
        
        -- 按钮状态
        if(listData.uid == playerVoApi:getUid())then --自己发起的
            buyItem1:setEnabled(true)
        else --别人的订单
            if(isJoin() == 1)then --可拼单
                buyItem1:setEnabled(true)
            elseif(isJoin() == 2)then --已拼单 可以分享
                buyItem1:setEnabled(true)
            elseif(isJoin() == 3)then --已拼满
                buyItem1:setEnabled(false)
            end
        end
        if(isPurchased() == 0)then
            buyItem2:setEnabled(false)
        elseif(isPurchased() == 1)then
            buyItem2:setEnabled(true)
            buyItem1:setEnabled(false)
        elseif(isPurchased() == 2)then
            buyItem2:setEnabled(false)
            buyItem1:setEnabled(false)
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

function acPddTab2:tick()
    local acVo = acPddVoApi:getAcVo()
    for k, v in pairs(acVo.list) do
        if(v.lt - base.serverTime > 0)then
            if(self and self.timeLbs and self.timeLbs[k])then
                self.timeLbs[k]:setString(getlocal("activity_pdd_tab2_list_time", {GetTimeForItemStrState(v.lt - base.serverTime)}))
            end
        elseif(v.lt - base.serverTime <= 0)then
            if(self and self.timeLbs and self.timeLbs[k])then
                self.timeLbs[k]:setString(getlocal("activity_pdd_tab2_list_time", {getlocal("activity_bindcontinueRecharge_over")}))
            end
        end
    end
end

function acPddTab2:setWz(wz)
    print("setWz", wz)
    if self and self.tv then
        local recordPoint = self.tv:getRecordPoint()
        recordPoint.y = recordPoint.y + self.cellHeight * (wz - 1)
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acPddTab2:updateUI()
    local acVo = acPddVoApi:getAcVo()
    
    self.timeLbs = {}
    if self.tv then
        -- local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        -- self.tv:recoverToRecordPoint(recordPoint)
    end
    
    self.pageLb:setString(self.curPage .. "/" .. acVo.bigpage)
    
    if(acVo.list and #acVo.list < 1)then
        self.noDataLb:setVisible(true)
    else
        self.noDataLb:setVisible(false)
    end
end

function acPddTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
