acZjsdTab2 = commonDialog:new()

function acZjsdTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.checkData = {}
    
    return nc
end

function acZjsdTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acZjsdTab2:updateUI()
    local acVo = acZjsdVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
            local acVo = acZjsdVoApi:getAcVo()
            self.scoreLb:setString(getlocal("activity_zjsd_a1_name") .. ":" .. acVo.zjsd_a1)
        end
    end
end

function acZjsdTab2:initTableView()
    local acVo = acZjsdVoApi:getAcVo()
    
    local function bgClick(...)
    end
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acZjsdVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_zjsd_tab2_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        local sd = smallDialog:new()
        local tabStr = {" ", getlocal("activity_zjsd_tab1_notice5"), " ", getlocal("activity_zjsd_tab1_notice4"), " ", getlocal("activity_zjsd_tab1_notice3", {acVo.tokenPro}), " ", getlocal("activity_zjsd_tab1_notice2"), " ", getlocal("activity_zjsd_tab1_notice1"), " "}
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
    
    local scoreLb = GetTTFLabel(getlocal("activity_zjsd_a1_name") .. ":" .. acVo.zjsd_a1, 22)
    scoreLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(scoreLb)
    scoreLb:setPosition(ccp(G_VisibleSizeWidth / 2 + 5, G_VisibleSizeHeight - 308))
    self.scoreLb = scoreLb
    
    local s1BgSp = CCSprite:createWithSpriteFrameName("Icon_BG.png")
    s1BgSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(s1BgSp)
    s1BgSp:setPosition(ccp(G_VisibleSizeWidth / 2 - scoreLb:getContentSize().width / 2 - 5, G_VisibleSizeHeight - 308))
    s1BgSp:setScale(40 / s1BgSp:getContentSize().width)
    
    local t = {name = getlocal("activity_zjsd_a1_name"), desc = "activity_zjsd_a1_desc", pic = "acZjsd_zjsd_a1.png", iconbg = "Icon_BG.png"}
    local s1Sp = G_getItemIcon(t, 40, true, self.layerNum)
    s1Sp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    s1Sp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(s1Sp)
    s1Sp:setPosition(ccp(G_VisibleSizeWidth / 2 - scoreLb:getContentSize().width / 2 - 5, G_VisibleSizeHeight - 308))
    -- s1Sp:setScale(40/s1Sp:getContentSize().width)
    
    self.checkData = acZjsdVoApi:getCheckList()
    self:shopListReorder()
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 20, G_VisibleSizeHeight - 340 - 30 + 10), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(30, 35 - 10))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acZjsdTab2:shopListReorder()
    local acVo = acZjsdVoApi:getAcVo()
    local shopList = G_clone(acVo.shopList)
    local shopListSorted = {}
    local isCheckNew = {}
    
    for i = 1, #shopList do
        if(self.checkData[i] == 1)then
            table.insert(shopListSorted, shopList[i])
        end
    end
    
    for i = 1, #shopList do
        if(self.checkData[i] == 0)then
            table.insert(shopListSorted, shopList[i])
        end
    end
    
    acZjsdVoApi:setCheckList(self.checkData)
    self.shopList = shopListSorted
end

function acZjsdTab2:eventHandler(handler, fn, idx, cel)
    local titleHeight = 40
    self.cellHeght = 160 + titleHeight
    if G_isLongLanguage() == true then
        self.cellHeght = 250
    end
    local acVo = acZjsdVoApi:getAcVo()
    if fn == "numberOfCellsInTableView" then
        return SizeOfTable(self.shopList)
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_VisibleSizeWidth - 60, self.cellHeght)
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local acVo = acZjsdVoApi:getAcVo()
        local cfg = self.shopList[idx + 1]
        
        local title1Bg = CCSprite:createWithSpriteFrameName("acBsjy_title2.jpg")
        title1Bg:setAnchorPoint(ccp(0, 1))
        title1Bg:setPosition(ccp(0, self.cellHeght))
        cell:addChild(title1Bg)
        title1Bg:setScaleX((G_VisibleSizeWidth - 60) / title1Bg:getContentSize().width)
        title1Bg:setScaleY(40 / title1Bg:getContentSize().height)
        
        local title1Lb = GetTTFLabel(getlocal("activity_zjsd_vip_need", {cfg.vip}), 20)
        title1Lb:setPosition(10, self.cellHeght - 20)
        title1Lb:setAnchorPoint(ccp(0, 0.5))
        cell:addChild(title1Lb)
        -------------------------------------------------------
        
        local checkSp = CCSprite:createWithSpriteFrameName("acFqdzz_check.png")
        -- checkSp:setScale(0.8)
        checkSp:setAnchorPoint(ccp(1, 0.5))
        cell:addChild(checkSp, 1)
        checkSp:setPosition(ccp(470, self.cellHeght - 20))
        
        local function checkCallback()
            if(self.checkData[cfg.index] == 1)then
                self.checkData[cfg.index] = 0
                checkSp:setVisible(false)
            else
                self.checkData[cfg.index] = 1
                checkSp:setVisible(true)
            end
            self:shopListReorder()
            self:updateUI()
        end
        local checkUnSp = LuaCCSprite:createWithSpriteFrameName("acFqdzz_checkUn.png", checkCallback)
        -- checkUnSp:setScale(0.8)
        checkUnSp:setAnchorPoint(ccp(1, 0.5))
        cell:addChild(checkUnSp)
        checkUnSp:setPosition(ccp(470, self.cellHeght - 20))
        checkUnSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        
        local checkUnBigSp = LuaCCSprite:createWithSpriteFrameName("acFqdzz_checkUn.png", checkCallback)
        checkUnBigSp:setScaleX(150 / checkUnBigSp:getContentSize().width)
        checkUnBigSp:setScaleY(40 / checkUnBigSp:getContentSize().height)
        checkUnBigSp:setAnchorPoint(ccp(0, 0.5))
        cell:addChild(checkUnBigSp, 10)
        checkUnBigSp:setPosition(ccp(470, self.cellHeght - 20))
        checkUnBigSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        checkUnBigSp:setOpacity(0)
        
        if(self.checkData[cfg.index] == 1)then
            checkSp:setVisible(true)
        else
            checkSp:setVisible(false)
        end
        
        local modeLb = GetTTFLabel(getlocal("activity_zjsd_notice_switch"), 20)
        modeLb:setAnchorPoint(ccp(0, 0.5))
        cell:addChild(modeLb)
        modeLb:setPosition(ccp(470 + 10, self.cellHeght - 20))
        -- modeLb:setColor(G_PropertyColor21)
        -------------------------------------------------------
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png", CCRect(20, 20, 10, 10), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60, self.cellHeght - 15 - titleHeight))
        backSprie:setPosition(ccp((G_VisibleSizeWidth - 60) / 2, (self.cellHeght - titleHeight) / 2))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        
        local curCostNum = cfg.num
        local hasCostNum = acVo.zjsd_a1
        local curBuyNum = 0
        local maxBuyNum = cfg.limit
        local award = FormatItem(cfg.r)[1]
        local nameStr = award.name
        if acVo.shop and acVo.shop[cfg.index] then
            curBuyNum = acVo.shop[cfg.index]
        end
        
        local fontSize = 22
        if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
            fontSize = 18
        end
        local nameLb = GetTTFLabelWrap(nameStr.."(" .. curBuyNum .. "/" .. maxBuyNum .. ")", G_t4, CCSizeMake(300, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        nameLb:setAnchorPoint(ccp(0, 0.5))
        -- nameLb:setColor(G_ColorGreen)
        nameLb:setPosition(ccp(140, self.cellHeght - 50 - titleHeight))
        backSprie:addChild(nameLb)
        
        local exchangeNum = maxBuyNum - curBuyNum
        if exchangeNum < 0 then
            exchangeNum = 0
        end
        
        local descLb = GetTTFLabelWrap(getlocal(award.desc), fontSize - 2, CCSizeMake(280, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0, 1))
        descLb:setPosition(ccp(nameLb:getPositionX(), self.cellHeght - 70 - 10 - titleHeight))
        backSprie:addChild(descLb)
        
        local icon, iconScale
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        icon, iconScale = G_getItemIcon(award, 100, true, self.layerNum, checkTvScroll)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(20, (self.cellHeght - titleHeight) * 0.5 - 15 + 5)
        backSprie:addChild(icon)
        local numLb = GetTTFLabel("x"..FormatNumber(award.num), 25 / iconScale)
        numLb:setAnchorPoint(ccp(1, 0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width - 5, 5)
        icon:addChild(numLb)
        
        G_showPropDetail2(award.key, icon, nil, nil, self.layerNum, 88, 0)
        
        local goldBgSp = CCSprite:createWithSpriteFrameName("Icon_BG.png")
        goldBgSp:setScale(40 / goldBgSp:getContentSize().width)
        goldBgSp:setAnchorPoint(ccp(1, 0.5))
        goldBgSp:setPosition(ccp(505 - 5, 110 - 10))
        backSprie:addChild(goldBgSp)
        
        local goldSp = CCSprite:createWithSpriteFrameName("acZjsd_zjsd_a1.png")
        goldSp:setScale(40 / goldSp:getContentSize().width)
        goldSp:setAnchorPoint(ccp(1, 0.5))
        goldSp:setPosition(ccp(505 - 5, 110 - 10))
        backSprie:addChild(goldSp)
        
        local priceLb2 = GetTTFLabel(cfg.num, 20)
        priceLb2:setAnchorPoint(ccp(0, 0.5))
        priceLb2:setPosition(ccp(505 + 5, 110 - 10))
        backSprie:addChild(priceLb2)
        
        if hasCostNum < curCostNum then
            priceLb2:setColor(G_notOwnedColor)
        else
            priceLb2:setColor(G_textColor)
        end
        
        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function onClick(tag, object)
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                PlayEffect(audioCfg.mouseClick)
            end
            
            if(playerVoApi:getVipLevel() < cfg.vip)then
                local smallD = smallDialog:new()
                smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("chooseTypeiswrong"), nil, self.layerNum + 1)
                return
            end
            
            local function duihuan(useNum)
                -- local useNum = 1
                local function realSwitchSubTab(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.zjsd then
                        local acVo = acZjsdVoApi:getAcVo()
                        acVo:updateSpecialData(sData.data.zjsd)
                        acZjsdVoApi:daDian(#acVo.taskList * 2 + idx + 1, useNum)
                        FormatItem2(sData.data.zjsd.reward, true, true)
                        self:updateUI()
                    end
                end
                socketHelper:zjsd_shop(cfg.index, useNum, realSwitchSubTab)
            end
            -- smallDialog:new():initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),duihuan,getlocal("dialog_title_prompt"),getlocal("activity_zjsd_left"),nil,self.layerNum+1)
            local maxNum = math.min(exchangeNum, math.floor(hasCostNum / curCostNum))
            smallDialog:showUsePropsDialog2("TankInforPanel.png", CCSizeMake(550, 550), CCRect(0, 0, 400, 350), CCRect(130, 50, 1, 1), true, self.layerNum + 1, award, duihuan, maxNum, true, "activity_zjsd_need_point", curCostNum)
        end
        local buyItem = GetButtonItem("BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", "BtnRechargeSmall.png", onClick, idx + 1, getlocal("code_gift"), 25)
        buyItem:setScale(0.8)
        local buyBtn = CCMenu:createWithItem(buyItem)
        buyBtn:setPosition(ccp(G_VisibleSizeWidth - 135, 40 + 5))
        buyBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        backSprie:addChild(buyBtn)
        
        if exchangeNum < 1 or hasCostNum < curCostNum then
            buyItem:setEnabled(false)
        else
            buyItem:setEnabled(true)
        end
        
        cell:addChild(backSprie, 1)
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acZjsdTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
