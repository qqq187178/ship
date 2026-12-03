acGsgcTab2 = commonDialog:new()

function acGsgcTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acGsgcTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acGsgcTab2:updateUI()
    local acVo = acGsgcVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
            local acVo = acGsgcVoApi:getAcVo()
            self.scoreLb:setString(acVo.gsgc_a2)
        end
    end
end

function acGsgcTab2:initTableView()
    local acVo = acGsgcVoApi:getAcVo()
    
    self.version =acGsgcVoApi:getVersion()
    local function bgClick(...)
    end
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acGsgcVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desLabelStr = getlocal("activity_gsgc_tab2_desc")
    if self.version>1 then
        desLabelStr = getlocal("activity_gsgc_tab2_desc_v"..self.version)
    end
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65),desLabelStr , G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local s1BgSp = CCSprite:createWithSpriteFrameName("Icon_BG.png")
    s1BgSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(s1BgSp)
    s1BgSp:setPosition(ccp(G_VisibleSizeWidth / 2-5, G_VisibleSizeHeight - 308))
    s1BgSp:setScale(40/s1BgSp:getContentSize().width)

    local t = {name = getlocal("activity_gsgc_a2_name"),desc = "activity_gsgc_a2_desc",pic = "acGsgc_gsgc_a2.png",iconbg = "Icon_BG.png"}
    if self.version>1 then
        t = {name = getlocal("activity_gsgc_a2_name_v"..self.version),desc = "activity_gsgc_a2_desc_v"..self.version,pic = "acGsgc_gsgc_a2_v"..self.version..".png",iconbg = "Icon_BG.png"}
    end
    local s1Sp = G_getItemIcon(t, 40, true, self.layerNum)
    s1Sp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    s1Sp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(s1Sp)
    s1Sp:setPosition(ccp(G_VisibleSizeWidth / 2-5, G_VisibleSizeHeight - 308))
    -- s1Sp:setScale(40/s1Sp:getContentSize().width)
    
    local scoreLb = GetTTFLabel(acVo.gsgc_a2, 22)
    scoreLb:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(scoreLb)
    scoreLb:setPosition(ccp(G_VisibleSizeWidth / 2 + 5, G_VisibleSizeHeight - 308))
    self.scoreLb = scoreLb
    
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

function acGsgcTab2:eventHandler(handler, fn, idx, cel)
    self.cellHeght = 160
    if G_isLongLanguage() == true then
        self.cellHeght = 250
    end
    local acVo = acGsgcVoApi:getAcVo()
    if fn == "numberOfCellsInTableView" then
        return SizeOfTable(acVo.shopList)
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_VisibleSizeWidth - 60, self.cellHeght)
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png", CCRect(20, 20, 10, 10), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60, self.cellHeght - 15))
        backSprie:setPosition(ccp((G_VisibleSizeWidth - 60) / 2, self.cellHeght / 2))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        
        local acVo = acGsgcVoApi:getAcVo()
        local cfg = acVo.shopList[idx + 1]
        local curCostNum = cfg.price
        local hasCostNum = acVo.gsgc_a2
        local curBuyNum = 0
        local maxBuyNum = cfg.limit
        local award = FormatItem(cfg.r)[1]
        local nameStr = award.name
        if acVo.shop and acVo.shop[idx + 1] then
            curBuyNum = acVo.shop[idx + 1]
        end
        
        local fontSize = 22
        if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
            fontSize = 18
        end
        local nameLb = GetTTFLabelWrap(nameStr.."(" .. curBuyNum .. "/" .. maxBuyNum .. ")", G_t4, CCSizeMake(300, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        nameLb:setAnchorPoint(ccp(0, 0.5))
        -- nameLb:setColor(G_ColorGreen)
        nameLb:setPosition(ccp(140, self.cellHeght - 50))
        backSprie:addChild(nameLb)
        
        local exchangeNum = maxBuyNum - curBuyNum
        if exchangeNum < 0 then
            exchangeNum = 0
        end
        
        local descLb = GetTTFLabelWrap(getlocal(award.desc), fontSize - 2, CCSizeMake(280, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0, 1))
        descLb:setPosition(ccp(nameLb:getPositionX(), self.cellHeght - 70 - 10))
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
        icon:setPosition(20, self.cellHeght * 0.5 - 15 + 5)
        backSprie:addChild(icon)
        local numLb = GetTTFLabel("x"..FormatNumber(award.num), 25 / iconScale)
        numLb:setAnchorPoint(ccp(1, 0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width - 5, 5)
        icon:addChild(numLb)
        
        if award.type == "at" then

        else
            G_showPropDetail2(award.key, icon, nil, nil, self.layerNum, 88, 0)
        end
        
        local goldBgSp = CCSprite:createWithSpriteFrameName("Icon_BG.png")
        goldBgSp:setScale(40/goldBgSp:getContentSize().width)
        goldBgSp:setAnchorPoint(ccp(1, 0.5))
        goldBgSp:setPosition(ccp(505 - 5, 110 - 10))
        backSprie:addChild(goldBgSp)
        
        local goldSpStr = "acGsgc_gsgc_a2.png"
        if self.version>1 then
            goldSpStr = "acGsgc_gsgc_a2_v"..self.version..".png"
        end
        local goldSp = CCSprite:createWithSpriteFrameName(goldSpStr)
        goldSp:setScale(40/goldSp:getContentSize().width)
        goldSp:setAnchorPoint(ccp(1, 0.5))
        goldSp:setPosition(ccp(505 - 5, 110 - 10))
        backSprie:addChild(goldSp)
        
        local priceLb2 = GetTTFLabel(cfg.price, 20)
        priceLb2:setAnchorPoint(ccp(0, 0.5))
        priceLb2:setPosition(ccp(505+5, 110 - 10))
        backSprie:addChild(priceLb2)
        
        if hasCostNum < curCostNum then
            priceLb2:setColor(G_notOwnedColor)
        else
            priceLb2:setColor(G_textColor)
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
            
            local function duihuan(useNum)
                -- local useNum = 1
                local function realSwitchSubTab(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.gsgc then
                        local acVo = acGsgcVoApi:getAcVo()
                        acVo:updateSpecialData(sData.data.gsgc)
                        local cfg = acVo.shopList[idx + 1]
                        local award = FormatItem(cfg.r, true)
                        for k, v in pairs(award) do
                            v.num = v.num * useNum
                            if award.type == "h" then
                                heroVoApi:addSoul(v.key, v.num)
                            else
                                G_addPlayerAward(v.type, v.key, v.id, tonumber(v.num), nil, true)
                            end
                        end
                        G_showRewardTip(award, true)
                        -- acGsgcVoApi:updata(sData.data.gsgc)
                        acGsgcVoApi:daDian(2+#acVo.giftList+idx+1)
                        self:updateUI()
                    end
                end
                socketHelper:gsgc_shop(tag, useNum, realSwitchSubTab)
            end
            -- smallDialog:new():initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),duihuan,getlocal("dialog_title_prompt"),getlocal("activity_gsgc_left"),nil,self.layerNum+1)
            local maxNum = math.min(exchangeNum, math.floor(hasCostNum / curCostNum))
            local descStr = "activity_gsgc_need_point"
            if self.version>1 then
                descStr = "activity_gsgc_need_point_v"..self.version
            end
            smallDialog:showUsePropsDialog2("TankInforPanel.png", CCSizeMake(550, 550), CCRect(0, 0, 400, 350), CCRect(130, 50, 1, 1), true, self.layerNum + 1, award, duihuan, maxNum, true, descStr, curCostNum)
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

function acGsgcTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
