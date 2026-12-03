acTyczsdTab2 = commonDialog:new()

function acTyczsdTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.data = {}
    self.timesLbs = {}
    
    return nc
end

function acTyczsdTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    local acVo = acTyczsdVoApi:getAcVo()
    -- self:initView()
    self:initTableView()
    return self.bgLayer
end

function acTyczsdTab2:initTableView()
    local acVo = acTyczsdVoApi:getAcVo()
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
    
    local acVo = acTyczsdVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_tyczsd_tab2_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 1, 1), function () end)
    backSprie:setAnchorPoint(ccp(0.5, 1))
    backSprie:setContentSize(CCSizeMake(598, 630+yPosOffset/2))
    backSprie:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 305 - yPosOffset/4))
    self.bgLayer:addChild(backSprie)
    
    local listBg = CCSprite:createWithSpriteFrameName("acFightRank_header.png")
    listBg:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(listBg)
    listBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 320 - yPosOffset/4))
    
    local midLb = GetTTFLabelWrap(getlocal("activity_tyczsd_tab2_mid_title"), G_getLS(G_t21,18),CCSize(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    midLb:setAnchorPoint(ccp(0.5, 0.5))
    midLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 315 - yPosOffset/4))
    self.bgLayer:addChild(midLb)
    
    local startPointX = 134
    local intervalX = 185
    local startPointY = G_VisibleSizeHeight - 360 - yPosOffset/2
    local intervalY = 280
    local itemIdx = 0
    for j = 1, 2 do
        for i = 1, 3 do
            itemIdx = itemIdx + 1
            local curIdx = itemIdx
            local cellData = acVo.shopList["i"..itemIdx]
            if(cellData)then
            else
                return
            end
            
            -- local downBg = LuaCCScale9Sprite:createWithSpriteFrameName("acSjb_down_bg.png", CCRect(10, 10, 90, 90), function () end)
            local downBg = CCSprite:createWithSpriteFrameName("acCpkznew_item_bg.png")
            -- downBg:setContentSize(CCSizeMake(188, 305))
            downBg:setScaleX(176 / downBg:getContentSize().width)
            downBg:setAnchorPoint(ccp(0.5, 1))
            self.bgLayer:addChild(downBg)
            downBg:setPosition(ccp(startPointX + (i - 1) * intervalX, startPointY - intervalY * (j - 1)))
            
            local originGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
            originGemsSp:setAnchorPoint(ccp(1, 0.5))
            self.bgLayer:addChild(originGemsSp)
            originGemsSp:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 161 - intervalY * (j - 1)))
            
            local originPriceLb = GetTTFLabel(cellData.yuanjia, 24)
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
            
            local newPriceLb = GetTTFLabel(cellData.price, 28)
            newPriceLb:setAnchorPoint(ccp(0, 0.5))
            self.bgLayer:addChild(newPriceLb)
            newPriceLb:setColor(G_ownedColor)
            newPriceLb:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 189 - intervalY * (j - 1)))
            -------------------------------------------------------------------
            local itemSp,iconScale = G_getItemIcon(FormatItem(cellData.r)[1], 90, true, self.layerNum + 1)
            itemSp:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(itemSp)
            itemSp:setPosition(ccp(startPointX + (i - 1) * intervalX, startPointY - 71 + 10 - intervalY * (j - 1)))
            itemSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
            local numLabel = GetTTFLabel("x"..FormatNumber(FormatItem(cellData.r)[1].num), 18 / iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(itemSp:getContentSize().width - 10, 0)
            itemSp:addChild(numLabel, 1)
            
            local timesLb = GetTTFLabel(getlocal("activity_czzj_tab2_times", {acVo.shop["i"..curIdx], cellData.limit}), G_t5)
            timesLb:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(timesLb)
            timesLb:setPosition(ccp(startPointX + (i - 1) * intervalX, startPointY - 133 + 10 - intervalY * (j - 1)))
            self.timesLbs[curIdx] = timesLb
            
            local function touch(tag, object)
                PlayEffect(audioCfg.mouseClick)
                
                local function buyGems()
                    G_closeAllCommonDialog()
                    vipVoApi:showRechargeDialog(self.layerNum + 1)
                end
                
                -- 是否有权限购买
                if(acVo.sq < 1)then
                    local smallD = smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("activity_tyczsd_go_but_money"), nil, self.layerNum + 1)
                    return
                end
                
                -- 是否有存货
                if(acVo.shop["i"..curIdx] >= cellData.limit)then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_czzj_tab2_prop_not_enough"), 28)
                    return
                end
                
                -- 钻石是否够用
                if playerVo.gems < cellData.price then
                    local num = cellData.price - playerVo.gems
                    local smallD = smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {cellData.price, playerVo.gems, num}), nil, self.layerNum + 1)
                    return
                end
                
                local function duihuan(useNum)
                    if(useNum == nil)then
                        useNum = 1
                    end

                    local function realSwitchSubTab(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true and sData.data.tyczsd then
                            print_r(sData, "tyczsd_shop")
                            local acVo = acTyczsdVoApi:getAcVo()
                            acVo:updateSpecialData(sData.data.tyczsd)
                            playerVoApi:setGems(playerVoApi:getGems() - useNum * cellData.price)
                            
                            FormatItem2(sData.data.tyczsd.reward,true,true)
                            -- local award = FormatItem(sData.data.tyczsd.reward)
                            -- for k, v in pairs(award) do
                            --     local obj = v
                            --     G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                            -- end
                            -- G_showRewardTip(award, true)
                            self:updateUI()
                            acTyczsdVoApi:daDian(1,useNum)
                            acTyczsdVoApi:daDian(curIdx+1,useNum)
                        end
                    end
                    socketHelper:tyczsd_shop("i"..curIdx, useNum, realSwitchSubTab)
                end
                smallDialog:new():initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), duihuan, getlocal("dialog_title_prompt"), getlocal("activity_tyczsd_confirm_buy"), nil, self.layerNum + 1)
                -- local maxNum = math.min(cellData.limit - acVo.shop[curIdx], math.floor(playerVo.gems / cellData.price))
                -- smallDialog:showUsePropsDialog2("TankInforPanel.png", CCSizeMake(550, 550), CCRect(0, 0, 400, 350), CCRect(130, 50, 1, 1), true, self.layerNum + 1, FormatItem(cellData.reward)[1], duihuan, maxNum, true, "activity_czzj_need_point", cellData.price,getlocal("buy"))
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

function acTyczsdTab2:updateUI()
    local acVo = acTyczsdVoApi:getAcVo()
    
    for i,v in pairs(acVo.shopList) do
        self.timesLbs[tonumber(RemoveFirstChar(i))]:setString(getlocal("activity_czzj_tab2_times", {acVo.shop[i], acVo.shopList[i].limit}))
    end
end

function acTyczsdTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
