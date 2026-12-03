acJxydsTab2 = commonDialog:new()

function acJxydsTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    -- self.btns = {}
    self.timesLbs = {}
    
    return nc
end

function acJxydsTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    local acVo = acJxydsVoApi:getAcVo()
    -- self:initView()
    self:initTableView()
    return self.bgLayer
end

function acJxydsTab2:getCurShopRecharge()
    local acVo = acJxydsVoApi:getAcVo()
    for k, v in pairs(acVo.shopRecharge) do
        print(k,acVo.gem,v)
        if(acVo.gem < v)then
            return k
        end
    end
    return #acVo.shopRecharge
end

function acJxydsTab2:getCurLv()
    local acVo = acJxydsVoApi:getAcVo()
    for k, v in pairs(acVo.shopRecharge) do
        print(k,acVo.gem,v)
        if(acVo.gem < v)then
            return k
        end
    end
    return #acVo.shopRecharge + 1
end

function acJxydsTab2:initTableView()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local function bgClick(...)
    end
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acJxydsVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local shopRechargeTb = {}
    for i = 1, 7 do
        if(acVo.shopRecharge[i] and i == #acVo.shopRecharge)then
            table.insert(shopRechargeTb, tostring(acVo.shopRecharge[i]))
        elseif(acVo.shopRecharge[i])then
            table.insert(shopRechargeTb, tostring(acVo.shopRecharge[i]) .. ",")
        else
            table.insert(shopRechargeTb, "")
        end
    end
    table.insert(shopRechargeTb, tostring(acVo.discount[1]))
    
    local descStr = ""
    if(acVo.shopType == 1)then
        descStr = getlocal("activity_jxyds_tab2_desc1", shopRechargeTb)
    else
        descStr = getlocal("activity_jxyds_tab2_desc2", shopRechargeTb)
    end
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), descStr, G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    -------------------------------------------------------------------
    
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_commonBg.png", CCRect(24, 24, 54, 4), function () end)
    backSprie:setContentSize(CCSizeMake(590, 110))
    backSprie:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 280 - 3 - yPosOffset / 4))
    backSprie:setAnchorPoint(ccp(0.5, 1))
    backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.bgLayer:addChild(backSprie)
    
    local midStr = ""
    if(acVo.shopType == 1)then
        midStr = getlocal("activity_jxyds_tab2_mid_desc1", {acVo.discount[1], acVo.discount[2]})
    else
        midStr = getlocal("activity_jxyds_tab2_mid_desc2", {acVo.discount[1]})
    end
    -- local midDescLb = GetTTFLabelWrap(midStr, G_getLS(20,18), CCSizeMake(420, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    -- midDescLb:setAnchorPoint(ccp(0, 0.5))
    -- midDescLb:setPosition(ccp(45, G_VisibleSizeHeight - 325 - yPosOffset / 4))
    -- self.bgLayer:addChild(midDescLb)

    local midDescLb, xx = G_LabelTableView(CCSizeMake(420, 55), midStr, 20, kCCTextAlignmentLeft)
    self.bgLayer:addChild(midDescLb)
    midDescLb:setAnchorPoint(ccp(0, 0.5))
    midDescLb:setPosition(ccp(45, G_VisibleSizeHeight - 325 - yPosOffset / 4-28))
    midDescLb:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    midDescLb:setMaxDisToBottomOrTop(50)
    
    AddProgramTimer(self.bgLayer, ccp(240, G_VisibleSizeHeight - 360 - yPosOffset / 4 -G_getLS(5,10)), 101, 102, acVo.gem .. "/"..acVo.shopRecharge[self:getCurShopRecharge()], "acPjdhk_bar2.png", "acPjdhk_bar1.png", 103)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(103), "CCProgressTimer")
    timerSprite:setPercentage(acVo.gem / acVo.shopRecharge[self:getCurShopRecharge()] * 100)
    timerSprite:setScaleX(395 / timerSprite:getContentSize().width)
    timerSprite:setScaleY(20 / timerSprite:getContentSize().height)
    timerSpriteBg:setScaleX(395 / timerSpriteBg:getContentSize().width)
    timerSpriteBg:setScaleY(20 / timerSpriteBg:getContentSize().height)
    timerLabel:setScaleX(1 / (395 / timerSprite:getContentSize().width))
    timerLabel:setScaleY(1 / (20 / timerSprite:getContentSize().height))
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        G_closeAllCommonDialog()
        vipVoApi:showRechargeDialog(self.layerNum + 1)
    end
    local rechargeBtn = GetButtonItem("BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", "BtnRechargeSmall_Down.png", touch, nil, getlocal("recharge"), 25, 0)
    rechargeBtn:setAnchorPoint(ccp(0.5, 0.5))
    rechargeBtn:setScaleX(111 / rechargeBtn:getContentSize().width)
    rechargeBtn:setScaleY(48 / rechargeBtn:getContentSize().height)
    local rechargeMenu = CCMenu:createWithItem(rechargeBtn)
    rechargeMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    rechargeMenu:setPosition(ccp(540, G_VisibleSizeHeight - 340 - yPosOffset / 4))
    self.bgLayer:addChild(rechargeMenu)
    
    -------------------------------------------------------------------
    -- print("self:getCurLv()",self:getCurLv())
    local startPointX = 120
    local intervalX = 200
    local startPointY = G_VisibleSizeHeight - 400 - yPosOffset / 2
    local intervalY = 275 + yPosOffset / 4
    local itemIdx = 0
    local colors = {ccc3(63, 155, 108), ccc3(43, 128, 175), ccc3(124, 75, 143), ccc3(158, 98, 60), ccc3(164, 76, 73), ccc3(195, 158, 42)}
    for j = 1, 2 do
        for i = 1, 3 do
            itemIdx = itemIdx + 1
            local curIdx = itemIdx
            if(acVo.shopList[itemIdx])then
            else
                return
            end
            
            -- local lightBg = LuaCCScale9Sprite:createWithSpriteFrameName("acSjb_down_bg.png", CCRect(10, 10, 90, 90), function () end)
            local lightBg = CCSprite:createWithSpriteFrameName("acJxyds_down_bg.png")
            -- lightBg:setContentSize(CCSizeMake(188, 305))
            lightBg:setAnchorPoint(ccp(0.5, 0.5))
            lightBg:setScaleX(204 / lightBg:getContentSize().width)
            lightBg:setScaleY(285 / lightBg:getContentSize().height)
            self.bgLayer:addChild(lightBg)
            lightBg:setPosition(ccp(startPointX + (i - 1) * intervalX, startPointY - intervalY * (j - 1) + 7 - lightBg:getContentSize().height / 2))
            local colorIdx = math.min(acVo.shopList[curIdx].beginColor + self:getCurLv() - 1, #acVo.shopList[curIdx].value)
            print("colorIdx", colorIdx)
            lightBg:setColor(colors[colorIdx])
            
            -- local downBg = LuaCCScale9Sprite:createWithSpriteFrameName("acSjb_down_bg.png", CCRect(10, 10, 90, 90), function () end)
            local downBg = CCSprite:createWithSpriteFrameName("acCpkznew_item_bg.png")
            -- downBg:setContentSize(CCSizeMake(188, 305))
            downBg:setAnchorPoint(ccp(0.5, 0.5))
            downBg:setScaleX(186 / downBg:getContentSize().width)
            downBg:setScaleY(267 / downBg:getContentSize().height)
            self.bgLayer:addChild(downBg)
            downBg:setPosition(ccp(startPointX + (i - 1) * intervalX, startPointY - intervalY * (j - 1) - downBg:getContentSize().height / 2))
            
            local originGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
            originGemsSp:setAnchorPoint(ccp(1, 0.5))
            self.bgLayer:addChild(originGemsSp)
            originGemsSp:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 123 - intervalY * (j - 1)))
            
            local originPriceLb = GetTTFLabel(acVo.shopList[curIdx].price, 24)
            originPriceLb:setAnchorPoint(ccp(0, 0.5))
            self.bgLayer:addChild(originPriceLb)
            originPriceLb:setColor(G_notOwnedColor)
            originPriceLb:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 123 - intervalY * (j - 1)))
            
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            spriteController:addPlist("boatImage/mainUi/activity/acsuperEquipOff.plist")
            spriteController:addTexture("boatImage/mainUi/activity/acsuperEquipOff.png")
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            local lineSp = CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
            lineSp:setAnchorPoint(ccp(0, 0.5))
            lineSp:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 123 - intervalY * (j - 1)))
            self.bgLayer:addChild(lineSp, 2)
            lineSp:setColor(G_ColorRed)
            lineSp:setScaleX(originPriceLb:getContentSize().width / lineSp:getContentSize().width)
            -------------------------------------------------------------------
            local newGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
            newGemsSp:setAnchorPoint(ccp(1, 0.5))
            self.bgLayer:addChild(newGemsSp)
            newGemsSp:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 151 - intervalY * (j - 1)))
            
            local newPriceLb = GetTTFLabel(acVo.shopList[curIdx].value[self:getCurLv()], 28)
            newPriceLb:setAnchorPoint(ccp(0, 0.5))
            self.bgLayer:addChild(newPriceLb)
            newPriceLb:setColor(G_ownedColor)
            newPriceLb:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 151 - intervalY * (j - 1)))
            -------------------------------------------------------------------
            -- if(acVo.shopList[curIdx].value[self:getCurLv() + 1])then
            --     local nextGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
            --     nextGemsSp:setAnchorPoint(ccp(1, 0.5))
            --     self.bgLayer:addChild(nextGemsSp)
            --     nextGemsSp:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 179 - intervalY * (j - 1)))
            
            --     local nextPriceLb = GetTTFLabel(acVo.shopList[curIdx].value[self:getCurLv() + 1], 24)
            --     nextPriceLb:setAnchorPoint(ccp(0, 0.5))
            --     self.bgLayer:addChild(nextPriceLb)
            --     -- nextPriceLb:setColor(G_ownedColor)
            --     nextPriceLb:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 179 - intervalY * (j - 1)))
            -- end
            
            local timesLb = GetTTFLabel(getlocal("activity_czzj_tab2_times"), G_t5)
            timesLb:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(timesLb)
            timesLb:setPosition(ccp(startPointX + (i - 1) * intervalX, startPointY - 179 - intervalY * (j - 1)))
            self.timesLbs[curIdx] = timesLb
            -------------------------------------------------------------------
            local itemSp, iconScale = G_getItemIcon(FormatItem(acVo.shopList[curIdx].reward)[1], 90, true, self.layerNum + 1)
            itemSp:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(itemSp)
            itemSp:setPosition(ccp(startPointX + (i - 1) * intervalX, startPointY - 61 - intervalY * (j - 1)))
            itemSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
            
            local numLabel = GetTTFLabel("x"..FormatNumber(FormatItem(acVo.shopList[curIdx].reward)[1].num), 18 / iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(itemSp:getContentSize().width - 10, 0)
            itemSp:addChild(numLabel, 1)
            
            local zheSp = CCSprite:createWithSpriteFrameName("acGerrecall_zhe.png")
            zheSp:setAnchorPoint(ccp(1, 1))
            self.bgLayer:addChild(zheSp)
            zheSp:setPosition(ccp(startPointX + (i - 1) * intervalX + (downBg:getContentSize().width * (190 / downBg:getContentSize().width)) / 2, startPointY - intervalY * (j - 1)))
            
            local zheLb = GetTTFLabel("-" .. acVo.shopList[curIdx].discount[self.getCurLv()] .. "%", 28)
            zheLb:setAnchorPoint(ccp(1, 1))
            self.bgLayer:addChild(zheLb)
            zheLb:setRotation(45)
            zheLb:setPosition(ccp(startPointX + (i - 1) * intervalX + (downBg:getContentSize().width * (190 / downBg:getContentSize().width)) / 2 + 10, startPointY - intervalY * (j - 1) - (zheSp:getContentSize().height * 0.95) / 2))
            
            local function touch(tag, object)
                PlayEffect(audioCfg.mouseClick)
                
                local function buyGems()
                    G_closeAllCommonDialog()
                    vipVoApi:showRechargeDialog(self.layerNum + 1)
                end
                
                -- -- 是否有权限购买
                -- if(acVo.gem < acVo.rechargeNum)then
                --     local num = acVo.rechargeNum - acVo.gem
                --     local smallD = smallDialog:new()
                --     smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("activity_czzj_tab2_gems_not_enough", {num}), nil, self.layerNum + 1)
                --     return
                -- end
                
                -- 是否有存货
                if(acVo.s[curIdx] >= acVo.shopList[curIdx].limit)then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_czzj_tab2_prop_not_enough"), 28)
                    return
                end
                
                -- 钻石是否够用
                if playerVo.gems < acVo.shopList[curIdx].value[self:getCurLv()] then
                    local num = acVo.shopList[curIdx].value[self:getCurLv()] - playerVo.gems
                    local smallD = smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {acVo.shopList[curIdx].value[self:getCurLv()], playerVo.gems, num}), nil, self.layerNum + 1)
                    return
                end
                
                local function duihuan(useNum)
                    local function realSwitchSubTab(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true and sData.data.jxyds then
                            print_r(sData, "jxyds_shop")
                            local acVo = acJxydsVoApi:getAcVo()
                            acVo:updateSpecialData(sData.data.jxyds)
                            playerVoApi:setGems(playerVoApi:getGems() - useNum * acVo.shopList[curIdx].value[self:getCurLv()])
                            acJxydsVoApi:daDian(#acVo.rechargeList + self:getCurLv(), num)
                            acJxydsVoApi:daDian(#acVo.rechargeList + #acVo.shopList + curIdx, num)
                            
                            local award = FormatItem(sData.data.jxyds.reward)
                            for k, v in pairs(award) do
                                local obj = v
                                G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                            end
                            G_showRewardTip(award, true)
                            self:updateUI()
                        end
                    end
                    socketHelper:jxyds_shop(curIdx, acVo.shopList[curIdx].value[self:getCurLv()]*useNum, useNum, realSwitchSubTab)
                end
                local maxNum = math.min(acVo.shopList[curIdx].limit - acVo.s[curIdx], math.floor(playerVo.gems / acVo.shopList[curIdx].value[self:getCurLv()]))
                smallDialog:showUsePropsDialog2("TankInforPanel.png", CCSizeMake(550, 550), CCRect(0, 0, 400, 350), CCRect(130, 50, 1, 1), true, self.layerNum + 1, FormatItem(acVo.shopList[curIdx].reward)[1], duihuan, maxNum, true, "activity_czzj_need_point", acVo.shopList[curIdx].value[self:getCurLv()])
            end
            local buyBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", touch, nil, getlocal("buy"), 25, curIdx + 1000)
            buyBtn:setAnchorPoint(ccp(0.5, 0.5))
            buyBtn:setScaleX(111 / buyBtn:getContentSize().width)
            buyBtn:setScaleY(48 / buyBtn:getContentSize().height)
            -- self.btns[curIdx] = buyBtn
            local buyMenu = CCMenu:createWithItem(buyBtn)
            buyMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
            buyMenu:setPosition(ccp(startPointX + (i - 1) * intervalX, startPointY - 220 - intervalY * (j - 1)))
            self.bgLayer:addChild(buyMenu)
        end
    end
end

function acJxydsTab2:updateUI()
    local acVo = acJxydsVoApi:getAcVo()
    
    for i = 1, #acVo.shopList do
        -- local lb = tolua.cast(self.btns[i]:getChildByTag(i + 1000), "CCLabelTTF")
        -- lb:setString(getlocal("buy")..getlocal("activity_czzj_tab2_times", {acVo.s[i], acVo.shopList[i].limit}))
        self.timesLbs[i]:setString(getlocal("activity_czzj_tab2_times", {acVo.s[i], acVo.shopList[i].limit}))
    end
    
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101), "CCProgressTimer")
    timerSprite:setPercentage(acVo.gem / acVo.shopRecharge[self:getCurShopRecharge()] * 100)
end

function acJxydsTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
