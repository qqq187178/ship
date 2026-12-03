acSctjgiftDialog = commonDialog:new()

function acSctjgiftDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    
    G_ap("public/acSctjgift", 1, true)
    return nc;
    
end

function acSctjgiftDialog:initTableView()
    if(self.bgLayer == nil)then
        return
    end
    
    self.closeBtnItem:setVisible(false)
    self.panelLineBg:setAnchorPoint(ccp(0.5, 1))
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 90))
    self.panelLineBg:setContentSize(CCSizeMake(600, 850))
    self.panelLineBg:setVisible(false)
    self.bgLayer:setOpacity(0)
    self.titleLabel:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(95, 95))
    self.titleLabel:setFontSize(26)
    self.titleLabel:setColor(G_subTitleColor)
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    local rect = CCSizeMake(64000, G_VisibleSizeHeight * 100)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(255)
    touchDialogBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    touchDialogBg:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(touchDialogBg)
    
    -- local bigBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png", CCRect(168, 86, 10, 10), function()end)
    -- bigBg:setContentSize(CCSizeMake(500, 690))
    local bigBg = CCSprite:createWithSpriteFrameName("acSctjgift_bg.png")
    bigBg:setAnchorPoint(ccp(0.5, 1))
    bigBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(65, 65)))
    -- bigBg:setScaleY((G_VisibleSizeHeight - self:getYPos(78 + 75, 100 + 130)) / bigBg:getContentSize().height)
    self.bgLayer:addChild(bigBg)
    
    local function exitCallback()
        PlayEffect(audioCfg.mouseClick)
        local function closeAnimationCallback()
            self:close()
        end
        local scale = CCScaleTo:create(0.2, 0.1)
        local callFunc = CCCallFunc:create(closeAnimationCallback)
        local acArr = CCArray:create()
        acArr:addObject(scale)
        acArr:addObject(callFunc)
        local seq = CCSequence:create(acArr)
        self.bgLayer:runAction(seq)
    end
    local exitBtn = GetButtonItem("acSctjgift_close_btn1.png", "acSctjgift_close_btn2.png", "acSctjgift_close_btn1.png", exitCallback, 6, "", 22, 7)
    exitBtn:setAnchorPoint(ccp(0.5, 0.5))
    exitBtn:setScale(1.3)
    local exitMenu = CCMenu:createWithItem(exitBtn)
    exitMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    exitMenu:setPosition(ccp(G_VisibleSizeWidth - 30, G_VisibleSizeHeight - self:getYPos(100, 100)))
    self.bgLayer:addChild(exitMenu, 1)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(310, 100), getlocal("activity_sctjgift_desc"), 20, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(230, G_VisibleSizeHeight - self:getYPos(360, 360)))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    -- desLabel:setFontSize(20)
    
    -------------------------------------------------------------------
    
    local function sctjgiftRefreshCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        print_r(sData, "sctjgiftRefreshCallback")
        if ret == true then
            local acVo = acSctjgiftVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.sctjgift)
            self:initSctjgiftDialog()
        end
    end
    socketHelper:sctjgift_refresh(sctjgiftRefreshCallback)
end

function acSctjgiftDialog:getYPos(s4, s5)
    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5 + (G_VisibleSizeHeight - 960) / 2
    else
        return s4
    end
end

function acSctjgiftDialog:initSctjgiftDialog()
    local acVo = acSctjgiftVoApi:getAcVo()
    
    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("acSctjgift_bg" .. acVo.gift[acVo.gid].bg .. ".png", CCRect(5, 38, 25, 5), function()end)
    -- local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("acSctjgift_bg1.png", CCRect(68, 68, 4, 4), function()end)
    bottomBg:setContentSize(CCSizeMake(500, 248))
    bottomBg:setPosition(ccp(G_VisibleSizeWidth / 2 + 10, G_VisibleSizeHeight - self:getYPos(385, 385)))
    bottomBg:setAnchorPoint(ccp(0.5, 1))
    self.bgLayer:addChild(bottomBg)
    
    local valueLb = GetTTFLabel(getlocal("ac_zhff_goldLb"), G_t5)
    valueLb:setAnchorPoint(ccp(1, 0.5))
    valueLb:setPosition(ccp(142, G_VisibleSizeHeight - self:getYPos(403, 403)))
    self.bgLayer:addChild(valueLb)
    
    local goldSp = CCSprite:createWithSpriteFrameName("acSctjgift_gold.png")
    goldSp:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(goldSp)
    goldSp:setScale(0.8)
    goldSp:setPosition(ccp(140, G_VisibleSizeHeight - self:getYPos(398, 398)))
    
    local numBMLb = GetBMLabel(tostring(acVo.gift[acVo.gid].price), G_GoldFontSrc2)
    -- numBMLb:setScale(0.5)
    numBMLb:setAnchorPoint(ccp(0, 0.5))
    numBMLb:setPosition(215, G_VisibleSizeHeight - self:getYPos(405, 405))
    self.bgLayer:addChild(numBMLb)
    numBMLb:setScale(0.6)
    
    local itemData = FormatItem(acVo.gift[acVo.gid].gift, true, true)
    local startPointX = 120
    local intervalX = 112
    local startPointY = G_VisibleSizeHeight - self:getYPos(437, 437)
    local intervalY = 95
    local iconSize = 86
    if(#itemData <= 4)then
        startPointY = G_VisibleSizeHeight - self:getYPos(465, 465)
        iconSize = 100
        intervalX = 115
        startPointX = 105
    end
    local index = 1
    for i = 1, 2 do
        for j = 1, 4 do
            if(itemData[index])then
                -- print_r(itemData[index])
                local localSize = iconSize
                local posX, posY = 0, 0
                if(itemData[index].type == "h" and itemData[index].eType == "h")then
                    localSize = localSize * 0.85
                    posX = (iconSize - localSize) / 2
                end
                
                if itemData[index].type == "p" and itemData[index].id ~= nil and (itemData[index].id >= 446 and itemData[index].id <= 450) then
                    localSize = localSize + 10
                    posX = 5
                    posY = 5
                end
                
                local iconSp, scaleSp = G_getItemIcon(itemData[index], localSize, true, self.layerNum + 1)
                iconSp:setAnchorPoint(ccp(0, 1))
                self.bgLayer:addChild(iconSp)
                iconSp:setPosition(ccp(startPointX + (j - 1) * intervalX + posX, startPointY - (i - 1) * intervalY - posY))
                iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                
                local numLabel = GetTTFLabel("x"..itemData[index].num, 18)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(iconSp:getPositionX() + iconSp:getContentSize().width * scaleSp - 5, iconSp:getPositionY() - iconSp:getContentSize().height * scaleSp)
                self.bgLayer:addChild(numLabel, 1)
            end
            
            index = index + 1
        end
    end
    
    local descLb = GetTTFLabelWrap(getlocal("activity_sctjgift_recharge_desc", {acVo.gift[acVo.gid].rechargeNum}), G_getLS(G_t5,18),CCSizeMake(500,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5, 0.5))
    descLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(660, 660)))
    self.bgLayer:addChild(descLb)
    
    AddProgramTimer(self.bgLayer, ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(682 + 20, 682 + 20)), 101, 102, acVo.ch .. "/"..acVo.gift[acVo.gid].rechargeNum, "acSctjgift_bar2.png", "acSctjgift_bar1.png", 103)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(103), "CCProgressTimer")
    timerSprite:setPercentage(acVo.ch / acVo.gift[acVo.gid].rechargeNum * 100)
    timerSprite:setScaleX(425 / timerSprite:getContentSize().width)
    -- timerSprite:setScaleY(25 / timerSprite:getContentSize().height)
    timerSpriteBg:setScaleX(425 / timerSpriteBg:getContentSize().width)
    -- timerSpriteBg:setScaleY(25 / timerSpriteBg:getContentSize().height)
    timerLabel:setScaleX(1 / (425 / timerSprite:getContentSize().width))
    -- timerLabel:setScaleY(1 / (25 / timerSprite:getContentSize().height))
    -- timerSprite:setScaleX(timerSpriteBg:getContentSize().width / timerSprite:getContentSize().width)
    -- timerLabel:setString(acVo.gems.. "/" ..acVo.rechargeNum)
    
    local timeLb = GetTTFLabel(getlocal("acCD"), G_t4)
    timeLb:setAnchorPoint(ccp(0.5, 0.5))
    timeLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(727 + 20, 727 + 20)))
    self.bgLayer:addChild(timeLb)
    self.timeLb = timeLb
    
    local btnStr = getlocal("activity_lxxf_right_btn_text")
    if(acVo.ch >= acVo.gift[acVo.gid].rechargeNum and acVo.r == 1)then
        btnStr = getlocal("newGiftsReward")
    end
    
    local function goRechargeCallback()
        PlayEffect(audioCfg.mouseClick)
        self.closeCallback = nil
        
        if(acVo.ch >= acVo.gift[acVo.gid].rechargeNum and acVo.r == 1)then
            local function sctjgiftRewardCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "sctjgiftRewardCallback")
                if ret == true then
                    acVo:updateSpecialData(sData.data.sctjgift)
                    -- self:daDian(2)
                    local award = {}
                    for k, v in pairs(FormatItem(sData.data.sctjgift.reward)) do
                        local obj = v--FormatItem(v)[1]
                        table.insert(award, obj)
                        G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                    end
                    G_showRewardTip(award, true)
                    self:close()
                end
            end
            socketHelper:sctjgift_reward(sctjgiftRewardCallback)
        else
            -- self:daDian(1)
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
    end
    local goRechargeBtn = GetButtonItem("acSctjgift_recharg_btn1.png", "acSctjgift_recharg_btn2.png", "acSctjgift_recharg_btn1.png", goRechargeCallback, 6, btnStr, 22, 7)
    goRechargeBtn:setAnchorPoint(ccp(0.5, 0.5))
    -- goRechargeBtn:setScaleX(220 / goRechargeBtn:getContentSize().width)
    -- goRechargeBtn:setScaleY(50 / goRechargeBtn:getContentSize().height)
    local goRechargeMenu = CCMenu:createWithItem(goRechargeBtn)
    goRechargeMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    goRechargeMenu:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(787 + 20, 787 + 20)))
    self.bgLayer:addChild(goRechargeMenu)
    
    self:updateUI()
end

function acSctjgiftDialog:updateUI()
    local acVo = acSctjgiftVoApi:getAcVo()
    
end

function acSctjgiftDialog:tick()
    local acVo = acSctjgiftVoApi:getAcVo()
    if(activityVoApi:isStart(acVo)==false)then
        self:close()
    elseif(self.timeLb and base.serverTime - acVo.ct <= acVo.gift[acVo.gid].lastTime)then -- 未过期则刷新倒计时
        self.timeLb:setString(getlocal("acCD") .. ":"..GetTimeStrForFleetSlot(acVo.gift[acVo.gid].lastTime - (base.serverTime - acVo.ct)))
        -- print(acVo.gift[acVo.gid].lastTime , base.serverTime , acVo.ct)
    elseif(base.serverTime - acVo.ct > acVo.gift[acVo.gid].lastTime and acVo.r == 1)then -- 过期且可领取则啥都不做
        self.timeLb:setString(getlocal("acCD") .. ":"..GetTimeStrForFleetSlot(0))
    elseif(acVo.show == 0 or acVo.r == 2)then
        self:close()
    end
end

function acSctjgiftDialog:setCloseCallback(callback)
    self.closeCallback = callback
end

function acSctjgiftDialog:dispose()
    if self.bgLayer then
        
        self.award = {}
        if(self.closeCallback)then
            self.closeCallback()
        end
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    G_rp("public/acSctjgift")
end

function acSctjgiftDialog:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_deguoshouchong_"..type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end

function acSctjgiftDialog:show()
    
    -- self.bgLayer:setScaleY(100/self.bgLayer:getContentSize().height)
    -- local moveTo = CCMoveTo:create(0.2, CCPointMake(G_VisibleSize.width / 2, G_VisibleSize.height / 2))
    local function callBack()
        -- if self and self.isCloseing==false then
        --     if portScene.clayer~=nil then
        --         if sceneController.curIndex==0 then
        --             portScene:setHide()
        --         elseif sceneController.curIndex==1 then
        --             mainLandScene:setHide()
        --         elseif sceneController.curIndex==2 then
        --             worldScene:setHide()
        --         end
        --         mainUI:setHide()
        --         self:getDataByType() --只有Email使用这个方法
        --     end
        -- end
        base:cancleWait()
        
        -- show的动画完成后，需要执行的代码
        if self and self.showCompleted then
            self:showCompleted()
        end
    end
    base.allShowedCommonDialog = base.allShowedCommonDialog + 1
    table.insert(base.commonDialogOpened_WeakTb, self)
    
    self.bgLayer:setPosition(G_VisibleSize.width / 2, G_VisibleSize.height / 2)
    local scale1 = CCScaleTo:create(0.2, 1.1)
    local scale2 = CCScaleTo:create(0.1, 0.9)
    local scale3 = CCScaleTo:create(0.1, 1)
    local callFunc = CCCallFunc:create(callBack)
    local acArr = CCArray:create()
    acArr:addObject(scale1)
    acArr:addObject(scale2)
    acArr:addObject(scale3)
    acArr:addObject(callFunc)
    local seq = CCSequence:create(acArr)
    -- local scaleTo = CCScaleTo:create(0.15,1,1)
    -- local seq = CCSequence:createWithTwoActions(scaleTo,callFunc)
    self.bgLayer:runAction(seq)
end
