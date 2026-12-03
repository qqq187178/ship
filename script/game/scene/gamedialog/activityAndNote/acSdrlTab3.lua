acSdrlTab3 = commonDialog:new()

function acSdrlTab3:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acSdrlTab3:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acSdrlTab3:updateUI()
    local acVo = acSdrlVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
            local acVo = acSdrlVoApi:getAcVo()
            -- self.scoreLb:setString(getlocal("activity_sdrl_a1_name") .. ":")
        end
    end
end

function acSdrlTab3:initTableView()
    local acVo = acSdrlVoApi:getAcVo()
    
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160 - 10))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    backSprite:setScaleX((G_VisibleSizeWidth - 40) / backSprite:getContentSize().width)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acSdrlVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195 - 10))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_sdrl_tab2_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275 - 10))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        local sd = smallDialog:new()
        local tabStr = {" ", getlocal("activity_sdrl_tab3_notice3", {}), " ", getlocal("activity_sdrl_tab3_notice2"), " ", getlocal("activity_sdrl_tab3_notice1"), " "}
        local dialogLayer = sd:init("TankInforPanel.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 25, nil, nil, nil, true)
        sceneGame:addChild(dialogLayer, self.layerNum + 1)
        dialogLayer:setPosition(ccp(0, 0))
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - 173 - 20 - 10))
    self.bgLayer:addChild(menuDesc, 1)
    
    ------------------------------------------------------------------------
    
    -- local scoreLb = GetTTFLabel(getlocal("activity_sdrl_a1_name") .. ":", 22)
    -- scoreLb:setAnchorPoint(ccp(0.5, 0.5))
    -- self.bgLayer:addChild(scoreLb)
    -- scoreLb:setPosition(ccp(G_VisibleSizeWidth / 2 + 5, G_VisibleSizeHeight - 308))
    -- self.scoreLb = scoreLb
    
    -- local s1BgSp = CCSprite:createWithSpriteFrameName("Icon_BG.png")
    -- s1BgSp:setAnchorPoint(ccp(1, 0.5))
    -- self.bgLayer:addChild(s1BgSp)
    -- s1BgSp:setPosition(ccp(G_VisibleSizeWidth / 2 - scoreLb:getContentSize().width / 2 - 5, G_VisibleSizeHeight - 308))
    -- s1BgSp:setScale(40 / s1BgSp:getContentSize().width)
    
    -- local t = {name = getlocal("activity_sdrl_a1_name"), desc = "activity_sdrl_a1_desc", pic = "Icon_BG.png", iconbg = "Icon_BG.png"}
    -- local s1Sp = G_getItemIcon(t, 40, true, self.layerNum)
    -- s1Sp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    -- s1Sp:setAnchorPoint(ccp(1, 0.5))
    -- self.bgLayer:addChild(s1Sp)
    -- s1Sp:setPosition(ccp(G_VisibleSizeWidth / 2 - scoreLb:getContentSize().width / 2 - 5, G_VisibleSizeHeight - 308))
    -- -- s1Sp:setScale(40/s1Sp:getContentSize().width)
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 20, G_VisibleSizeHeight - 340), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(30, 35 - 10))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acSdrlTab3:eventHandler(handler, fn, idx, cel)
    self.cellHeght = 180
    local acVo = acSdrlVoApi:getAcVo()
    if fn == "numberOfCellsInTableView" then
        return SizeOfTable(acVo.shop)
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_VisibleSizeWidth - 60, self.cellHeght)
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local acVo = acSdrlVoApi:getAcVo()
        local cfg = acVo.shop[idx + 1]
        local user = acVo.bnum[idx + 1]
        -------------------------------------------------------
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png", CCRect(20, 20, 10, 10), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60, self.cellHeght - 15))
        backSprie:setPosition(ccp((G_VisibleSizeWidth - 60) / 2, (self.cellHeght) / 2))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        
        local award = FormatItem(cfg.r)[1]
        
        local nameLb = GetTTFLabelWrap(award.name.."(" .. user .. "/" .. cfg.limit .. ")", G_t4, CCSizeMake(300, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        nameLb:setAnchorPoint(ccp(0, 0.5))
        -- nameLb:setColor(G_ColorGreen)
        nameLb:setPosition(ccp(140, self.cellHeght - 50))
        backSprie:addChild(nameLb)
        
        local descLb = GetTTFLabelWrap(getlocal(award.desc), 20, CCSizeMake(280, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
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
        icon:setPosition(20, (self.cellHeght) * 0.5 - 15 + 5)
        backSprie:addChild(icon)
        local numLb = GetTTFLabel("x"..FormatNumber(award.num), 25 / iconScale)
        numLb:setAnchorPoint(ccp(1, 0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width - 5, 5)
        icon:addChild(numLb)
        
        G_showPropDetail2(award.key, icon, nil, nil, self.layerNum, 88, 0)
        
        local goldSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldSp:setScale(30 / goldSp:getContentSize().width)
        goldSp:setAnchorPoint(ccp(1, 0.5))
        goldSp:setPosition(ccp(500, 130))
        backSprie:addChild(goldSp)
        
        local priceLb1 = GetTTFLabel(cfg.price1, 20)
        priceLb1:setAnchorPoint(ccp(0, 0.5))
        priceLb1:setPosition(ccp(500, 130))
        backSprie:addChild(priceLb1)
        priceLb1:setColor(G_notOwnedColor)
        
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        spriteController:addPlist("boatImage/mainUi/activity/acsuperEquipOff.plist")
        spriteController:addTexture("boatImage/mainUi/activity/acsuperEquipOff.png")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        local lineSp = CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
        lineSp:setAnchorPoint(ccp(0, 0.5))
        lineSp:setPosition(ccp(500, 135))
        cell:addChild(lineSp, 2)
        lineSp:setColor(G_ColorRed)
        lineSp:setScaleX(priceLb1:getContentSize().width / lineSp:getContentSize().width)
        
        local goldSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldSp:setScale(30 / goldSp:getContentSize().width)
        goldSp:setAnchorPoint(ccp(1, 0.5))
        goldSp:setPosition(ccp(500, 100))
        backSprie:addChild(goldSp)
        
        local priceLb2 = GetTTFLabel(cfg.price2, 20)
        priceLb2:setAnchorPoint(ccp(0, 0.5))
        priceLb2:setPosition(ccp(500, 100))
        backSprie:addChild(priceLb2)
        
        -- if hasCostNum < curCostNum then
        --     priceLb2:setColor(G_notOwnedColor)
        -- else
        --     priceLb2:setColor(G_textColor)
        -- end
        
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
            
            if(user >= cfg.limit)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_czzj_tab2_prop_not_enough"), 30)
                return
            end
            
            local function duihuan(useNum)
                -- local useNum = 1
                local function realSwitchSubTab(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.sdrl then
                        local acVo = acSdrlVoApi:getAcVo()
                        acVo:updateSpecialData(sData.data.sdrl)
                        playerVoApi:setGems(playerVoApi:getGems() - cfg.price2 * useNum)
                        FormatItem2(sData.data.sdrl.reward, true, true)
                        acSdrlVoApi:daDian(9 + idx, useNum)
                        self:updateUI()
                    end
                end
                socketHelper:sdrl_shop(cfg.index, cfg.type, useNum, realSwitchSubTab)
            end
            -- smallDialog:new():initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),duihuan,getlocal("dialog_title_prompt"),getlocal("activity_sdrl_left"),nil,self.layerNum+1)
            local maxNum = math.min(cfg.limit - user, math.floor(playerVo.gems / cfg.price2))
            smallDialog:showUsePropsDialog2("TankInforPanel.png", CCSizeMake(550, 550), CCRect(0, 0, 400, 350), CCRect(130, 50, 1, 1), true, self.layerNum + 1, award, duihuan, maxNum, true, "activity_czzj_need_point", cfg.price2)
        end
        local buyItem = GetButtonItem("BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", "BtnRechargeSmall.png", onClick, idx + 1, getlocal("buy"), 25)
        buyItem:setScale(0.8)
        local buyBtn = CCMenu:createWithItem(buyItem)
        buyBtn:setPosition(ccp(G_VisibleSizeWidth - 135, 40 + 5))
        buyBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        backSprie:addChild(buyBtn)
        
        -- if exchangeNum < 1 or hasCostNum < curCostNum then
        --     buyItem:setEnabled(false)
        -- else
        --     buyItem:setEnabled(true)
        -- end
        
        if(cfg.type == "dh" and acVo.c < cfg.condition) or (cfg.type == "xf" and acVo.gems < cfg.condition) then
            local picLbBg = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_cardFrame.png", CCRect(1, 1, 8, 8), function()end)
            picLbBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60, self.cellHeght - 15))
            picLbBg:setPosition(ccp((G_VisibleSizeWidth - 60) / 2, (self.cellHeght) / 2))
            picLbBg:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
            cell:addChild(picLbBg, 10)
            
            local conditionLb = GetTTFLabelWrap(getlocal("activity_sdrl_tab3_condition_"..cfg.type, {cfg.condition}), 20, CCSizeMake(580, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
            conditionLb:setAnchorPoint(ccp(0.5, 0.5))
            conditionLb:setPosition(ccp(picLbBg:getContentSize().width / 2, picLbBg:getContentSize().height / 2))
            picLbBg:addChild(conditionLb)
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

function acSdrlTab3:tick()
    local vo = acSdrlVoApi:getAcVo()
    if not G_isToday(vo.t) then
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.sdrl then
                acSdrlVoApi:updateData(sData.data.sdrl)
                self:updateUI()
            end
        end
        socketHelper:sdrl_refresh(realSwitchSubTab)
    end
end

function acSdrlTab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
