acCpkznewTab2 = commonDialog:new()

function acCpkznewTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.data = {}
    self.timesLbs = {}
    
    return nc
end

function acCpkznewTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    local acVo = acCpkznewVoApi:getAcVo()
    -- self:initView()
    self:initTableView()
    return self.bgLayer
end

function acCpkznewTab2:initTableView()
    local acVo = acCpkznewVoApi:getAcVo()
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
    
    local acVo = acCpkznewVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_cpkznew_tab2_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local startPointX = 134
    local intervalX = 185
    local startPointY = G_VisibleSizeHeight - 330
    local intervalY = 300
    local itemIdx = 0
    for j = 1, 2 do
        for i = 1, 3 do
            itemIdx = itemIdx + 1
            local curIdx = itemIdx
            if(acVo.shopList[itemIdx])then
            else
                return
            end
            
            -- local downBg = LuaCCScale9Sprite:createWithSpriteFrameName("acSjb_down_bg.png", CCRect(10, 10, 90, 90), function () end)
            local downBg = CCSprite:createWithSpriteFrameName("acCpkznew_item_bg.png")
            -- downBg:setContentSize(CCSizeMake(188, 305))
            downBg:setAnchorPoint(ccp(0.5, 1))
            self.bgLayer:addChild(downBg)
            downBg:setPosition(ccp(startPointX + (i - 1) * intervalX, startPointY - intervalY * (j - 1)))
            
            local originGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
            originGemsSp:setAnchorPoint(ccp(1, 0.5))
            self.bgLayer:addChild(originGemsSp)
            originGemsSp:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 161 - intervalY * (j - 1)))
            
            local originPriceLb = GetTTFLabel(acVo.shopList[curIdx].showValue, 24)
            originPriceLb:setAnchorPoint(ccp(0, 0.5))
            self.bgLayer:addChild(originPriceLb)
            originPriceLb:setColor(G_notOwnedColor)
            originPriceLb:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 161 - intervalY * (j - 1)))
            
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            spriteController:addPlist("boatImage/mainUi/activity/acsuperEquipOff.plist")
            spriteController:addTexture("boatImage/mainUi/activity/acsuperEquipOff.png")
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            local lineSp = CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
            lineSp:setAnchorPoint(ccp(0, 0.5))
            lineSp:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 161 - intervalY * (j - 1)))
            self.bgLayer:addChild(lineSp, 2)
            lineSp:setColor(G_ColorRed)
            lineSp:setScaleX(originPriceLb:getContentSize().width / lineSp:getContentSize().width)
            -------------------------------------------------------------------
            local newGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
            newGemsSp:setAnchorPoint(ccp(1, 0.5))
            self.bgLayer:addChild(newGemsSp)
            newGemsSp:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 189 - intervalY * (j - 1)))
            
            local newPriceLb = GetTTFLabel(acVo.shopList[curIdx].price, 28)
            newPriceLb:setAnchorPoint(ccp(0, 0.5))
            self.bgLayer:addChild(newPriceLb)
            newPriceLb:setColor(G_ownedColor)
            newPriceLb:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 189 - intervalY * (j - 1)))
            -------------------------------------------------------------------
            local itemSp = G_getItemIcon(FormatItem(acVo.shopList[curIdx].reward)[1], 90, true, self.layerNum + 1)
            itemSp:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(itemSp)
            itemSp:setPosition(ccp(startPointX + (i - 1) * intervalX, startPointY - 71 - intervalY * (j - 1)))
            itemSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
            
            local timesLb = GetTTFLabel(getlocal("activity_czzj_tab2_times", {acVo.shop[curIdx], acVo.shopList[curIdx].limit}), G_t5)
            timesLb:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(timesLb)
            timesLb:setPosition(ccp(startPointX + (i - 1) * intervalX, startPointY - 133 - intervalY * (j - 1)))
            self.timesLbs[curIdx] = timesLb
            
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
                if(acVo.shop[curIdx] >= acVo.shopList[curIdx].limit)then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_czzj_tab2_prop_not_enough"), 28)
                    return
                end
                
                -- 钻石是否够用
                if playerVo.gems < acVo.shopList[curIdx].price then
                    local num = acVo.shopList[curIdx].price - playerVo.gems
                    local smallD = smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {acVo.shopList[curIdx].price, playerVo.gems, num}), nil, self.layerNum + 1)
                    return
                end
                
                local function duihuan(useNum)
                    local function realSwitchSubTab(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true and sData.data.cpkznew then
                            print_r(sData, "cpkznew_shop")
                            local acVo = acCpkznewVoApi:getAcVo()
                            acVo:updateSpecialData(sData.data.cpkznew)
                            playerVoApi:setGems(playerVoApi:getGems() - useNum * acVo.shopList[curIdx].price)
                            acCpkznewVoApi:daDian(#acVo.cost+#acVo.charge+curIdx,useNum)

                            local award = FormatItem(sData.data.cpkznew.reward)
                            for k, v in pairs(award) do
                                local obj = v
                                G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                            end
                            G_showRewardTip(award, true)
                            self:updateUI()
                        end
                    end
                    socketHelper:cpkznew_shop(curIdx, useNum, realSwitchSubTab)
                end
                local maxNum = math.min(acVo.shopList[curIdx].limit - acVo.shop[curIdx], math.floor(playerVo.gems / acVo.shopList[curIdx].price))
                smallDialog:showUsePropsDialog2("TankInforPanel.png", CCSizeMake(550, 550), CCRect(0, 0, 400, 350), CCRect(130, 50, 1, 1), true, self.layerNum + 1, FormatItem(acVo.shopList[curIdx].reward)[1], duihuan, maxNum, true, "activity_czzj_need_point", acVo.shopList[curIdx].price,getlocal("buy"))
            end
            local buyBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", touch, nil, getlocal("buy"), 25, 0)
            buyBtn:setAnchorPoint(ccp(0.5, 0.5))
            buyBtn:setScaleX(111 / buyBtn:getContentSize().width)
            buyBtn:setScaleY(48 / buyBtn:getContentSize().height)
            local buyMenu = CCMenu:createWithItem(buyBtn)
            buyMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
            buyMenu:setPosition(ccp(startPointX + (i - 1) * intervalX, startPointY - 236 - intervalY * (j - 1)))
            self.bgLayer:addChild(buyMenu)
        end
    end
end

function acCpkznewTab2:updateUI()
    local acVo = acCpkznewVoApi:getAcVo()
    
    for i = 1, #acVo.shopList do
        self.timesLbs[i]:setString(getlocal("activity_czzj_tab2_times", {acVo.shop[i], acVo.shopList[i].limit}))
    end
end

function acCpkznewTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
