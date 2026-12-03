acBsjyTab2 = commonDialog:new()

function acBsjyTab2:new(gotoTab2Func)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.page = 1
    self.gotoTab2Func = gotoTab2Func
    
    return nc
end

function acBsjyTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    local acVo = acBsjyVoApi:getAcVo()
    self:initView()
    self:initTableView()
    return self.bgLayer
end

function acBsjyTab2:initView()
    local acVo = acBsjyVoApi:getAcVo()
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
    
    local acVo = acBsjyVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_bsjy_tab2_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    ------------------------------------------------
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_commonBg.png", CCRect(24, 24, 54, 4), function () end)
    backSprie:setContentSize(CCSizeMake(590, 110))
    backSprie:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 280-3))
    backSprie:setAnchorPoint(ccp(0.5, 1))
    backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.bgLayer:addChild(backSprie)
    
    local stoneSp = CCSprite:createWithSpriteFrameName("alien_stone_icon_5_4.png")
    stoneSp:setAnchorPoint(ccp(0.5, 0.5))
    stoneSp:setPosition(ccp(85, G_VisibleSizeHeight - 335-3))
    self.bgLayer:addChild(stoneSp)
    
    local stoneLb = GetTTFLabelWrap(getlocal("activity_bsjy_tab2_mid_desc",{acVo.rateUp*100}), G_t23, CCSizeMake(290, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    stoneLb:setPosition(162, G_VisibleSizeHeight - 335-3)
    stoneLb:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(stoneLb)
    
    local function goBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        
        G_closeAllCommonDialog()
        alienWeaponStoneVoApi:showAlienStoneDialog(self.layerNum)
    end
    local btnItem = GetButtonItem("BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", "BtnRechargeSmall_Down.png", goBtnCallback, nil, getlocal("jumpButton"), G_t8)
    btnItem:setScaleX(120 / btnItem:getContentSize().width)
    btnItem:setScaleY(57 / btnItem:getContentSize().height)
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(530, G_VisibleSizeHeight - 335-3))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(btnMenu)
end

function acBsjyTab2:initTableView()
    local acVo = acBsjyVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv1 = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 60, G_VisibleSizeHeight-390-20-10), nil)
    self.tv1:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv1:setAnchorPoint(ccp(0, 0))
    self.tv1:setPosition(ccp(30, 20))
    self.tv1:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv1)
end

function acBsjyTab2:eventHandler1(handler, fn, idx, cel)
    local acVo = acBsjyVoApi:getAcVo()
    if fn == "numberOfCellsInTableView" then
        return #acVo.shopList
    elseif fn == "tableCellSizeForIndex" then
        local data = acVo.shopList[idx + 1]
        if(data.type == 1)then
            return CCSizeMake(G_VisibleSizeWidth - 60, 48)
        elseif(data.type == 2)then
            return CCSizeMake(G_VisibleSizeWidth - 60, 150)
        end
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local cellData = acVo.shopList[idx + 1]
        if(cellData.type == 1)then
            local title1Bg = CCSprite:createWithSpriteFrameName("acBsjy_title".. cellData.color ..".jpg")
            title1Bg:setAnchorPoint(ccp(0, 0.5))
            title1Bg:setPosition(ccp(0, 48/2))
            cell:addChild(title1Bg)
            
            local title1Lb = GetTTFLabelWrap(getlocal("activity_bsjy_tab2_title1_desc", {acVo.gem, cellData.costNum}), G_getLS(20,18), CCSizeMake(580, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
            title1Lb:setPosition((G_VisibleSizeWidth-60)/2, 48/2)
            title1Lb:setAnchorPoint(ccp(0.5, 0.5))
            cell:addChild(title1Lb)
        elseif(cellData.type == 2)then
            local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
            backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60, 150))
            backSprie:setPosition(ccp(0, 150 / 2))
            backSprie:setAnchorPoint(ccp(0, 0.5))
            backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
            cell:addChild(backSprie)
            -- backSprie:setOpacity(0)

            local originGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
            originGemsSp:setAnchorPoint(ccp(1, 0.5))
            cell:addChild(originGemsSp)
            originGemsSp:setPosition(ccp(510 - 10 - 10, 128))
            
            local originPriceLb = GetTTFLabel(cellData.yuanjia, 24)
            originPriceLb:setAnchorPoint(ccp(0, 0.5))
            cell:addChild(originPriceLb)
            originPriceLb:setColor(G_notOwnedColor)
            originPriceLb:setPosition(ccp(510 - 10 - 10, 128))
            
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            spriteController:addPlist("boatImage/mainUi/activity/acsuperEquipOff.plist")
            spriteController:addTexture("boatImage/mainUi/activity/acsuperEquipOff.png")
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            local lineSp = CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
            lineSp:setAnchorPoint(ccp(0, 0.5))
            lineSp:setPosition(ccp(510 - 10 - 10, 128))
            cell:addChild(lineSp, 2)
            lineSp:setColor(G_ColorRed)
            lineSp:setScaleX(originPriceLb:getContentSize().width / lineSp:getContentSize().width)
            -------------------------------------------------------------------
            local newGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
            newGemsSp:setAnchorPoint(ccp(1, 0.5))
            cell:addChild(newGemsSp)
            newGemsSp:setPosition(ccp(510 - 10 - 10, 94))
            
            local newPriceLb = GetTTFLabel(cellData.value, 28)
            newPriceLb:setAnchorPoint(ccp(0, 0.5))
            cell:addChild(newPriceLb)
            newPriceLb:setColor(G_ownedColor)
            newPriceLb:setPosition(ccp(510 - 10 - 10, 94))
            -------------------------------------------------------------------
            local itemSp = G_getItemIcon(FormatItem(cellData.reward)[1], 100, true, self.layerNum + 1)
            itemSp:setAnchorPoint(ccp(0.5, 0.5))
            cell:addChild(itemSp)
            itemSp:setPosition(ccp(73, 78))
            itemSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)

            local numLabel = GetTTFLabel("x"..FormatNumber(FormatItem(cellData.reward)[1].num), 20)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(itemSp:getContentSize().width - 10, 0)
            itemSp:addChild(numLabel, 1)
            
            local timesLb = GetTTFLabel(getlocal("activity_czzj_tab2_times", {acVo.s[cellData.shop]["i"..cellData.index], cellData.limit}), G_t5)
            timesLb:setAnchorPoint(ccp(0, 0.5))
            cell:addChild(timesLb)
            timesLb:setPosition(ccp(135, 60))
            
            local nameLb = GetTTFLabel(FormatItem(cellData.reward)[1].name, G_t5)
            nameLb:setAnchorPoint(ccp(0, 0.5))
            cell:addChild(nameLb)
            nameLb:setPosition(ccp(135, 92))
            
            local function touch(tag, object)
                PlayEffect(audioCfg.mouseClick)
                
                local function buyGems()
                    G_closeAllCommonDialog()
                    vipVoApi:showRechargeDialog(self.layerNum + 1)
                end
                
                -- 是否有权限购买
                if(acVo.gem < cellData.costNum)then
                    local num = cellData.costNum - acVo.gem
                    local smallD = smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, getlocal("dialog_title_prompt"), getlocal("activity_bsjy_tab2_gems_not_enough", {num}), nil, self.layerNum + 1)
                    return
                end
                
                -- 是否有存货
                if(acVo.s[cellData.shop]["i"..cellData.index] >= cellData.limit)then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_czzj_tab2_prop_not_enough"), 28)
                    return
                end
                
                -- 钻石是否够用
                if playerVo.gems < cellData.value then
                    local num = cellData.value - playerVo.gems
                    local smallD = smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {cellData.value, playerVo.gems, num}), nil, self.layerNum + 1)
                    return
                end
                
                local function duihuan(useNum)
                    local function realSwitchSubTab(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true and sData.data.bsjy then
                            print_r(sData, "bsjy_buy")
                            local acVo = acBsjyVoApi:getAcVo()
                            acVo:updateSpecialData(sData.data.bsjy)
                            playerVoApi:setGems(playerVoApi:getGems() - useNum * cellData.value)
                            
                            local award = FormatItem(sData.data.bsjy.reward)
                            for k, v in pairs(award) do
                                local obj = v
                                G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                            end
                            G_showRewardTip(award, true)
                            self:updateUI()
                        end
                    end
                    socketHelper:bsjy_shop(cellData.shop,"i"..cellData.index,useNum, realSwitchSubTab)
                end
                local maxNum = math.min(cellData.limit - acVo.s[cellData.shop]["i"..cellData.index], math.floor(playerVo.gems / cellData.value))
                smallDialog:showUsePropsDialog2("TankInforPanel.png", CCSizeMake(550, 550), CCRect(0, 0, 400, 350), CCRect(130, 50, 1, 1), true, self.layerNum + 1, FormatItem(cellData.reward)[1], duihuan, maxNum, true, "activity_czzj_need_point", cellData.value)
            end
            local buyBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", touch, nil, getlocal("buy"), 25, 0)
            buyBtn:setAnchorPoint(ccp(0.5, 0.5))
            buyBtn:setScaleX(124 / buyBtn:getContentSize().width)
            buyBtn:setScaleY(56 / buyBtn:getContentSize().height)
            local buyMenu = CCMenu:createWithItem(buyBtn)
            buyMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
            buyMenu:setPosition(ccp(515 - 10, 47))
            cell:addChild(buyMenu)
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

function acBsjyTab2:updateUI()
    local acVo = acBsjyVoApi:getAcVo()
    
    local recordPoint = self.tv1:getRecordPoint()
    self.tv1:reloadData()
    self.tv1:recoverToRecordPoint(recordPoint)
    
    -- local recordPoint = self.tv2:getRecordPoint()
    -- self.tv2:reloadData()
    -- self.tv2:recoverToRecordPoint(recordPoint)
    
    -- self.title1Lb:setString(getlocal("activity_bsjy_tab2_title1_desc", {acVo.gem, acVo.costNum[1]}))
    -- self.title2Lb:setString(getlocal("activity_bsjy_tab2_title2_desc", {acVo.gem, acVo.costNum[2]}))
end

function acBsjyTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
