championshipWarDialog = commonDialog:new()

function championshipWarDialog:new(layerNum)
    local nc = {
        layerNum = layerNum
    }
    setmetatable(nc, self)
    self.__index = self
    --acc_yellow_light_bg.png
    G_ap("boatImage/pressedPkg/accessoryNew/accessoryImage5")
    return nc
end

function championshipWarDialog:initData()
    self.itemData = {
        {
            title = getlocal("championshipWar_personal"),
            image = "champ_personal.jpg",
            isOpen = function (isShowTips)
                local state, time = championshipWarVoApi:getWarState()
                if state ~= 10 then
                    if isShowTips then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_notin_personalwar"), 30)
                    end
                    do return false end
                end
                return true
            end,
            onClick = function()
                championshipWarVoApi:showPersonalDialog(self.layerNum + 1)
            end
        },
        {
            title = getlocal("market"),
            image = "champ_shop.jpg",
            isOpen = true,
            onClick = function()
                championshipWarVoApi:showShopDialog(self.layerNum + 1)
            end
        },
        {
            title = getlocal("championshipWar_alliance"),
            image = "champ_alliance.jpg",
            onGiftBoxClick = function()
                championshipWarVoApi:showRankRewardDialog(self.layerNum + 1)
            end,
            isOpen = function(isShowTips)
                local state, time, time2 = championshipWarVoApi:getWarState()
                if state > 10 and state < 40 then
                    if state == 20 then
                        if isShowTips == true then
                            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_battle_listouting",{GetTimeForItemStrState(time2)}), 30)
                        end
                        return false
                    else
                        if championshipWarVoApi:isAllianceCanJoinBattle() == false then --军团未到参赛资格
                            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_check_alliancewar_disable"), 30)
                            return false
                        end
                    end
                    return true
                end
                if isShowTips == true then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_allianceWar_nostart"), 30)
                end
                return false
            end,
            onClick = function()
                local function realShow()
                    championshipWarVoApi:showAllianceWarDialog(self.layerNum + 1)
                end
                championshipWarVoApi:championshipWarScheduleGet(realShow)
            end
        },
    }
end

function championshipWarDialog:initTableView()
    self.panelLineBg:setVisible(false)    
    local topBgHeight,allianceScale = 170,0.4
    if G_isIphone5()==true then
        topBgHeight = 240
        allianceScale = 0.5
    elseif G_isIphoneX() == true then
        topBgHeight = 300
        allianceScale = 0.6
    end
    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("HeaderBg.png",CCRect(17, 17, 2, 2), function()end)
    topBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, topBgHeight))
    topBg:setAnchorPoint(ccp(0.5, 1))
    topBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 92)
    self.bgLayer:addChild(topBg)
    topBg:setOpacity(0)

    local titleBgSp=CCSprite:createWithSpriteFrameName("ladder_title_bg.png")
    titleBgSp:setPosition(ccp(topBg:getContentSize().width / 2,topBgHeight))
    titleBgSp:setAnchorPoint(ccp(0.5,1))
    topBg:addChild(titleBgSp)
    
    local nameStr = getlocal("championshipWar_gradeMatch", {championshipWarVoApi:getCurrentSeasonGrade()})
    local nameLb = GetTTFLabelWrap(nameStr, G_t5, CCSizeMake(G_VisibleSizeWidth-60, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter, "Helvetica-bold")
    nameLb:setAnchorPoint(ccp(0.5, 0.5))
    nameLb:setPosition(topBg:getContentSize().width / 2, topBgHeight - titleBgSp:getContentSize().height/2)
    topBg:addChild(nameLb)

    local topContentH = topBg:getContentSize().height - titleBgSp:getContentSize().height
    
    local allianceIcon
    local alliance = allianceVoApi:getSelfAlliance()
    if base.allianceFlagSwitch == 1 then
        local allianceSp,aIcon = allianceFlagVoApi:getCurFlagAndIcon()
        aIcon:setAnchorPoint(ccp(0.5,0.5))
        aIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
        allianceSp:addChild(aIcon,1)

        local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
        pole:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height+12)
        pole:setAnchorPoint(ccp(0.5,1))
        allianceSp:addChild(pole,-1)

        allianceSp:setScale(allianceScale)
        allianceIcon = allianceSp
    else
        allianceIcon = CCSprite:createWithSpriteFrameName("helpAlliance.png")         
    end
    allianceIcon:setAnchorPoint(ccp(0.5,0.5))
    allianceIcon:setPosition(10 + allianceIcon:getContentSize().width * allianceIcon:getScale() / 2, topContentH/2)
    topBg:addChild(allianceIcon)

    local allianceNameLbW = allianceIcon:getContentSize().width * allianceIcon:getScale() + 20
    local allianceName = GetTTFLabelWrap(alliance.name, 24, CCSizeMake(allianceNameLbW, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    allianceName:setAnchorPoint(ccp(0.5, 1))
    allianceName:setPosition(allianceIcon:getPositionX(), allianceIcon:getPositionY() - allianceIcon:getContentSize().height * allianceIcon:getScale() / 2 + 5)
    topBg:addChild(allianceName)
    
    local function touchSearchHandler()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        championshipWarVoApi:showRankDialog(self.layerNum + 1)
    end
    local searchBtn = GetButtonItem("champ_personal_btn.png","champ_personal_btnDown.png","champ_personal_btnDown.png", touchSearchHandler)
    local searchMenu = CCMenu:createWithItem(searchBtn)
    searchMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    searchMenu:setPosition(topBg:getContentSize().width - 20 - searchBtn:getContentSize().width / 2, topContentH / 2)
    topBg:addChild(searchMenu)
    
    local barWidth = topBg:getContentSize().width - allianceIcon:getContentSize().width * allianceIcon:getScale() - searchBtn:getContentSize().width - 50 - 6
    local barHeight = 26
    local progressBar = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("AllXpBar.png"))
    progressBar:setMidpoint(ccp(0, 1))
    progressBar:setBarChangeRate(ccp(1, 0))
    progressBar:setType(kCCProgressTimerTypeBar)
    progressBar:setScaleX(barWidth / progressBar:getContentSize().width)
    progressBar:setScaleY(barHeight / progressBar:getContentSize().height)

    local progressBarBg = LuaCCScale9Sprite:createWithSpriteFrameName("AllBarBg.png", CCRect(124, 14, 2, 1), function()end)
    progressBarBg:setContentSize(CCSizeMake(barWidth + 6, barHeight + 5))
    progressBarBg:setAnchorPoint(ccp(0, 0.5))
    progressBarBg:setPosition(allianceIcon:getPositionX() + allianceIcon:getContentSize().width * allianceIcon:getScale() / 2 + 5, topContentH / 2 - 15)
    progressBar:setPosition(progressBarBg:getContentSize().width / 2, progressBarBg:getContentSize().height / 2)
    progressBarBg:addChild(progressBar)
    topBg:addChild(progressBarBg)

    local cfg = championshipWarVoApi:getWarCfg()
    local apply = championshipWarVoApi:getApply()
    progressBar:setPercentage(apply / cfg.allianceJoinNum * 100)

    local progressLb = GetTTFLabel(apply .. "/" .. cfg.allianceJoinNum, 22)
    progressLb:setPosition(progressBarBg:getContentSize().width / 2, progressBarBg:getContentSize().height / 2)
    progressBarBg:addChild(progressLb, 1)

    local descStr, descLbColor = getlocal("championshipWar_dissatisfy_apply"), G_ColorWhite
    if apply >= cfg.allianceJoinNum then
        descStr = getlocal("championshipWar_sureJoinMatch")
        descLbColor = G_ColorYellowPro2
        progressLb:setColor(descLbColor)
    end
    local descLbBottomSpace = 0
    if G_isIphone5()==true then
        descLbBottomSpace = 15
    elseif G_isIphoneX() == true then
        descLbBottomSpace = 20
    end
    local descLb = GetTTFLabelWrap(descStr, 24, CCSizeMake(progressBarBg:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
    descLb:setAnchorPoint(ccp(0.5, 0))
    descLb:setPosition(topBg:getContentSize().width/2, progressBarBg:getPositionY() + progressBarBg:getContentSize().height / 2 + descLbBottomSpace)
    descLb:setColor(descLbColor)
    topBg:addChild(descLb)
    
    self.eventListener = function(evetn, data)
        local apply = championshipWarVoApi:getApply()
        progressBar:setPercentage(apply / cfg.allianceJoinNum * 100)
        progressLb:setString(apply .. "/" .. cfg.allianceJoinNum)
        local descStr = getlocal("championshipWar_dissatisfy_apply")
        if apply >= cfg.allianceJoinNum then
            descStr = getlocal("championshipWar_sureJoinMatch")
            progressLb:setColor(G_ColorRed)
            descLb:setColor(G_ColorRed)
        end
        descLb:setString(descStr)
        if self and self.battleLb then
            if championshipWarVoApi:isApplyAllianceWar() == true then
                self.battleLb:setString(getlocal("championshipWar_grantGoldTips"))
                self.battleLb:setColor(G_ColorYellowPro2)
                if self.goldSp then
                    self.goldSp:setVisible(false)
                end
            end
        end
    end
    eventDispatcher:addEventListener("championshipWarDialog.refreshApplyInfo", self.eventListener)
    
    self:initCenter(topBg)
    
    self:initBottom()
    
    self.popFlag = false
end

function championshipWarDialog:initCenter(topBg) 
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local centerBg = CCSprite:create("public/championshipWar/champ_personBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    centerBg:setAnchorPoint(ccp(0.5, 1))
    centerBg:setPosition(G_VisibleSizeWidth / 2, topBg:getPositionY() - topBg:getContentSize().height - 15)
    self.bgLayer:addChild(centerBg)

    local centerSize = centerBg:getContentSize()

    local state, time = championshipWarVoApi:getWarState()
    local lbStr = ""
    if state == 10 then
        lbStr = getlocal("championshipWar_startSurplusTime")
    elseif state == 21 then
        lbStr = getlocal("championshipWar_rankTime", {8})
    elseif state == 22 then
        lbStr = getlocal("championshipWar_rankTime", {4})
    elseif state == 23 then
        lbStr = getlocal("championshipWar_rankTime", {2})
    elseif state == 24 then
        lbStr = getlocal("championshipWar_championTime")
    elseif state == 30 or state == 20 then
        lbStr = getlocal("championshipWar_endSurplusTime")
    end
    local timeLb = GetTTFLabel(GetTimeStrForFleetSlot(time), G_t5)
    timeLb:setAnchorPoint(ccp(0.5,0))
    timeLb:setPosition(centerSize.width/2, centerSize.height-60)
    centerBg:addChild(timeLb)

    local timeTitleLb = GetTTFLabel(lbStr, G_t4)
    timeTitleLb:setAnchorPoint(ccp(0.5, 1))
    timeTitleLb:setPosition(centerSize.width/2, centerSize.height-5)
    centerBg:addChild(timeTitleLb)

    self.timeTitleLb = timeTitleLb
    self.timeLb = timeLb
    
    local function onTouchInfo()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local warCfg = championshipWarVoApi:getWarCfg()
        -- print("cjl -------->>> 详情")
        local args = {
            [1] = {(warCfg.attrReduceRate * 100) .. "%%"},
            [2] = {tostring(1) .. ":"..warCfg.tankeTransRate},
            [4] = {warCfg.warGradeLevel},
            [5] = {warCfg.warGradelvlUp[2] - warCfg.warGradelvlUp[1] + 1, warCfg.warGradeLvlDown[2] - warCfg.warGradeLvlDown[1] + 1},
            [7] = {warCfg.winScore},
        }
        local textFormatTb = {
            [1] = {richFlag = true, richColor = nil},
            [2] = {richFlag = true, richColor = nil},
            [4] = {richFlag = true, richColor = nil},
            [5] = {richFlag = true, richColor = nil},
            [7] = {richFlag = true, richColor = nil},
        }
        local tabStr = {}
        for k = 1, 12 do
            local str = getlocal("championshipWar_tip"..k, args[k])
            table.insert(tabStr, str)
        end
        local titleStr = getlocal("activity_baseLeveling_ruleTitle")
        require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
        tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, titleStr, tabStr, nil, 25, textFormatTb)
    end
    local infoBtn = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png", onTouchInfo)
    infoBtn:setAnchorPoint(ccp(0.5,0.5))
    local infoMenu = CCMenu:createWithItem(infoBtn)
    infoMenu:setPosition(ccp(centerSize.width - 30, centerSize.height - 30))
    infoMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    centerBg:addChild(infoMenu)
    
    centerSize.height = centerSize.height-120
    local function createCard(imageName)
        local cardSize = CCSizeMake(480, 300)
        local function touchHandler()
        end
        local personalBg=LuaCCScale9Sprite:createWithSpriteFrameName("champ_contentBg.png", CCRect(118, 120, 1, 1),touchHandler)
        personalBg:setContentSize(cardSize)
        local titleBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
        titleBg:setAnchorPoint(ccp(0.5,1))
        titleBg:setPosition(cardSize.width/2,cardSize.height)
        personalBg:addChild(titleBg)
        titleBg:setFlipY(true)

        local titleLb=GetTTFLabelWrap("",G_t5,CCSizeMake(cardSize.width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
        titleLb:setPosition(getCenterPoint(titleBg))
        titleBg:addChild(titleLb)

        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local jpgBg = CCSprite:create("public/championshipWar/"..imageName) --CCSprite:createWithSpriteFrameName(imageName)
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        jpgBg:setAnchorPoint(ccp(0.5, 1))
        jpgBg:setPosition(personalBg:getContentSize().width / 2, personalBg:getContentSize().height - 50)
        jpgBg:setTag(111)
        personalBg:addChild(jpgBg,1)

        local giftBox = CCSprite:createWithSpriteFrameName("champ_giftBox.png")
        giftBox:setAnchorPoint(ccp(1, 1))
        giftBox:setPosition(personalBg:getContentSize().width-10, personalBg:getContentSize().height-10)
        giftBox:setTag(112)
        personalBg:addChild(giftBox,2)

        local shadeSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function ()end)
        shadeSp:setContentSize(personalBg:getContentSize())
        shadeSp:setPosition(personalBg:getContentSize().width / 2, personalBg:getContentSize().height / 2)
        shadeSp:setTag(110)
        personalBg:addChild(shadeSp, 10)
        return personalBg, titleLb
    end
    
    local touchLayer = CCLayer:create()
    -- local touchLayer = CCLayerColor:create(ccc4(255, 0, 0, 100))
    touchLayer:setContentSize(centerSize)
    touchLayer:setPosition(ccp(0,50))
    
    local clipper = CCClippingNode:create()
    clipper:setContentSize(CCSizeMake(centerSize.width - 6, centerSize.height - 6))
    clipper:setAnchorPoint(ccp(0.5, 0.5))
    clipper:setStencil(CCDrawNode:getAPolygon(clipper:getContentSize(), 1, 1))
    clipper:setPosition(centerBg:getPositionX(), centerBg:getPositionY() - centerBg:getContentSize().height / 2 - 10)
    self.bgLayer:addChild(clipper)
    
    local itemSpace = 130
    local itemScale = 0.77
    local itemOpacity = 185
    local midPosY = clipper:getContentSize().height / 2
    local upPosY = midPosY + itemSpace
    local downPosY = midPosY - itemSpace
    
    local upSp, upTitleLb = createCard("champ_personal.jpg")
    clipper:addChild(upSp)
    local midSp, midTitleLb = createCard("champ_personal.jpg")
    clipper:addChild(midSp)
    local downSp, downTitleLb = createCard("champ_personal.jpg")
    clipper:addChild(downSp)
    
    local state, time = championshipWarVoApi:getWarState()
    if state >= 20 and state <= 30 then --军团战期间
        self.currentShowIndex = 3
    else --个人战期间
        self.currentShowIndex = 1
    end
    self:initData()
    local itemSize = SizeOfTable(self.itemData)
    
    local function resetItem()
        local midData = self.itemData[self.currentShowIndex]
        local upData = self.itemData[self.currentShowIndex - 1]
        if self.currentShowIndex - 1 <= 0 then
            upData = self.itemData[itemSize]
        end
        local downData = self.itemData[self.currentShowIndex + 1]
        if self.currentShowIndex + 1 > itemSize then
            downData = self.itemData[1]
        end
        
        local upGiftBox = upSp:getChildByTag(112)
        local midGiftBox = midSp:getChildByTag(112)
        local downGiftBox = downSp:getChildByTag(112)
        if upData.onGiftBoxClick then
            upGiftBox:setVisible(true)
        else
            upGiftBox:setVisible(false)
        end
        if midData.onGiftBoxClick then
            midGiftBox:setVisible(true)
        else
            midGiftBox:setVisible(false)
        end
        if downData.onGiftBoxClick then
            downGiftBox:setVisible(true)
        else
            downGiftBox:setVisible(false)
        end
        
        upTitleLb:setString(upData.title)
        midTitleLb:setString(midData.title)
        downTitleLb:setString(downData.title)
        local upJpgBg = upSp:getChildByTag(111)
        local midJpgBg = midSp:getChildByTag(111)
        local downJpgBg = downSp:getChildByTag(111)
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        if upJpgBg then
            upJpgBg:removeFromParentAndCleanup(true)
            upJpgBg = nil

            upJpgBg = CCSprite:create("public/championshipWar/"..upData.image)
            upJpgBg:setAnchorPoint(ccp(0.5, 1))
            upJpgBg:setPosition(upSp:getContentSize().width / 2, upSp:getContentSize().height - 50)
            upJpgBg:setTag(111)
            upSp:addChild(upJpgBg,1)
            
            -- upJpgBg = tolua.cast(upJpgBg, "CCSprite")
            -- upJpgBg:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(upData.image))
        end
        if midJpgBg then
            midJpgBg:removeFromParentAndCleanup(true)
            midJpgBg = nil
            
            midJpgBg = CCSprite:create("public/championshipWar/"..midData.image)
            midJpgBg:setAnchorPoint(ccp(0.5, 1))
            midJpgBg:setPosition(midSp:getContentSize().width / 2, midSp:getContentSize().height - 50)
            midJpgBg:setTag(111)
            midSp:addChild(midJpgBg,1)

            -- midJpgBg = tolua.cast(midJpgBg, "CCSprite")
            -- midJpgBg:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(midData.image))
        end
        if downJpgBg then
            downJpgBg:removeFromParentAndCleanup(true)
            downJpgBg = nil
            
            downJpgBg = CCSprite:create("public/championshipWar/"..downData.image)
            downJpgBg:setAnchorPoint(ccp(0.5, 1))
            downJpgBg:setPosition(downSp:getContentSize().width / 2, downSp:getContentSize().height - 50)
            downJpgBg:setTag(111)
            downSp:addChild(downJpgBg,1)

            -- downJpgBg = tolua.cast(downJpgBg, "CCSprite")
            -- downJpgBg:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(downData.image))
        end
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        
        midSp:setPosition(clipper:getContentSize().width / 2, clipper:getContentSize().height / 2)
        upSp:setPosition(clipper:getContentSize().width / 2, midSp:getPositionY() + itemSpace)
        downSp:setPosition(clipper:getContentSize().width / 2, midSp:getPositionY() - itemSpace)
        midSp:setScale(1)
        upSp:setScale(itemScale)
        downSp:setScale(itemScale)
        local upShade = upSp:getChildByTag(110)
        local midShade = midSp:getChildByTag(110)
        local downShade = downSp:getChildByTag(110)
        if midShade then
            midShade = tolua.cast(midShade, "CCSprite")
            midShade:setOpacity(0)
        end
        if upShade then
            upShade = tolua.cast(upShade, "CCSprite")
            upShade:setOpacity(itemOpacity)
        end
        if downShade then
            downShade = tolua.cast(downShade, "CCSprite")
            downShade:setOpacity(itemOpacity)
        end
        clipper:reorderChild(upSp, 1)
        clipper:reorderChild(midSp, 3)
        clipper:reorderChild(downSp, 1)
    end
    resetItem()
    
    local giftBoxIsClick = false
    local isRunningAction = false
    local isClick = false
    local touchArray = {}
    local beganPos, movedPos
    local isMoved = nil
    local function touchHandler(fn, x, y, touch)
        if fn == "began" then
            if isRunningAction == true then
                return false
            end
            local pos = touchLayer:getParent():convertToWorldSpace(ccp(touchLayer:getPositionX(), touchLayer:getPositionY()))
            if x >= pos.x and x <= pos.x + touchLayer:getContentSize().width and y >= pos.y and y <= pos.y + touchLayer:getContentSize().height then
                table.insert(touchArray, touch)
                if SizeOfTable(touchArray) > 1 then
                    touchArray = {}
                    return false
                else
                    if isClick == false and x >= pos.x + (touchLayer:getContentSize().width - midSp:getContentSize().width) / 2 and
                        x <= pos.x + midSp:getPositionX() + midSp:getContentSize().width / 2 and
                        y >= pos.y + (touchLayer:getContentSize().height - midSp:getContentSize().height) / 2 and
                        y <= pos.y + midPosY + midSp:getContentSize().height / 2 then
                        isClick = true
                        local giftBox = midSp:getChildByTag(112)
                        if giftBox and x >= pos.x + (touchLayer:getContentSize().width - midSp:getContentSize().width) / 2 + (midSp:getContentSize().width - giftBox:getContentSize().width) and
                            y >= pos.y + (touchLayer:getContentSize().height - midSp:getContentSize().height) / 2 + (midSp:getContentSize().height - giftBox:getContentSize().height) then
                            giftBoxIsClick = true
                        end
                    end
                    beganPos = ccp(x, y)
                    -- print("cjl ------->>>  began", x, y)
                    return true
                end
            end
            return false
        elseif fn == "moved" then
            -- if not (beganPos.x == x and beganPos.y == y and isMoved == nil) then
            if (not (beganPos.x == x and beganPos.y == y and isMoved == nil)) and math.abs(y - beganPos.y) > 3 then --针对安卓某些机型做的3像素偏移
                isMoved = true
                isClick = false
                local pos = touchLayer:getParent():convertToWorldSpace(ccp(touchLayer:getPositionX(), touchLayer:getPositionY()))
                if x >= pos.x and x <= pos.x + touchLayer:getContentSize().width and y >= pos.y and y <= pos.y + touchLayer:getContentSize().height then
                    -- print("cjl ------->>>  moved", x, y)
                    
                    if movedPos == nil then
                        movedPos = beganPos
                    end
                    local moveDis = ccpSub(ccp(x, y), movedPos)
                    
                    if math.abs(y - beganPos.y) >= itemSpace then
                        moveDis.y = 0
                    end
                    
                    upSp:setPositionY(upSp:getPositionY() + moveDis.y)
                    midSp:setPositionY(midSp:getPositionY() + moveDis.y)
                    downSp:setPositionY(downSp:getPositionY() + moveDis.y)
                    local midMoveDis = midSp:getPositionY() - midPosY
                    local upMoveDis = upSp:getPositionY() - upPosY
                    local downMoveDis = downSp:getPositionY() - downPosY
                    local midScale = math.abs(midMoveDis) / itemSpace * (1 - itemScale)
                    local upScale = upMoveDis / itemSpace * (1 - itemScale)
                    local downScale = downMoveDis / itemSpace * (1 - itemScale)
                    midSp:setScale(1 - midScale)
                    upSp:setScale(itemScale - upScale)
                    downSp:setScale(itemScale + downScale)
                    
                    local upShade = upSp:getChildByTag(110)
                    local midShade = midSp:getChildByTag(110)
                    local downShade = downSp:getChildByTag(110)
                    if midShade then
                        midShade = tolua.cast(midShade, "CCSprite")
                        midShade:setOpacity(math.abs(midMoveDis) / itemSpace * itemOpacity)
                    end
                    if upShade then
                        upShade = tolua.cast(upShade, "CCSprite")
                        upShade:setOpacity(math.abs(itemOpacity - math.abs(upMoveDis) / itemSpace * itemOpacity))
                    end
                    if downShade then
                        downShade = tolua.cast(downShade, "CCSprite")
                        downShade:setOpacity(math.abs(itemOpacity - math.abs(downMoveDis) / itemSpace * itemOpacity))
                    end
                    
                    if math.abs(midMoveDis) > itemSpace / 2 then
                        if midMoveDis > 0 then --往上滑
                            clipper:reorderChild(upSp, 1)
                            clipper:reorderChild(midSp, 2)
                            clipper:reorderChild(downSp, 3)
                        else --往下滑
                            clipper:reorderChild(upSp, 3)
                            clipper:reorderChild(midSp, 2)
                            clipper:reorderChild(downSp, 1)
                        end
                    else
                        clipper:reorderChild(upSp, 1)
                        clipper:reorderChild(midSp, 3)
                        clipper:reorderChild(downSp, 1)
                    end
                    
                    movedPos = ccp(x, y)
                end
            end
        elseif fn == "ended" then
            -- print("cjl ------->>>  ended", x, y)
            
            isMoved = nil
            touchArray = {}
            movedPos = nil
            
            if isClick == true then
                if giftBoxIsClick == true and type(self.itemData[self.currentShowIndex].onGiftBoxClick) == "function" then
                    self.itemData[self.currentShowIndex].onGiftBoxClick()
                else
                    if (type(self.itemData[self.currentShowIndex].isOpen) == "function" and self.itemData[self.currentShowIndex].isOpen(true) == true) or self.itemData[self.currentShowIndex].isOpen == true then
                        if type(self.itemData[self.currentShowIndex].onClick) == "function" then
                            self.itemData[self.currentShowIndex].onClick()
                        end
                    end
                end
            else
                local moveDis = midSp:getPositionY() - midPosY
                if moveDis == 0 then
                    resetItem()
                else
                    isRunningAction = true
                    local upMovePosY, midMovePosY, downMovePosY
                    if math.abs(moveDis) > itemSpace / 2 then
                        if moveDis > 0 then --往上滑
                            self.currentShowIndex = self.currentShowIndex + 1
                            if self.currentShowIndex > itemSize then
                                self.currentShowIndex = 1
                            end
                            upMovePosY = upPosY + itemSpace
                            midMovePosY = midPosY + itemSpace
                            downMovePosY = downPosY + itemSpace
                        else --往下滑
                            self.currentShowIndex = self.currentShowIndex - 1
                            if self.currentShowIndex <= 0 then
                                self.currentShowIndex = itemSize
                            end
                            upMovePosY = upPosY - itemSpace
                            midMovePosY = midPosY - itemSpace
                            downMovePosY = downPosY - itemSpace
                        end
                    else
                        upMovePosY, midMovePosY, downMovePosY = upPosY, midPosY, downPosY
                    end
                    
                    local speed = 1000 --速度
                    local upTime = math.abs((upMovePosY - upSp:getPositionY()) / speed)
                    local midTime = math.abs((midMovePosY - midSp:getPositionY()) / speed)
                    local downTime = math.abs((downMovePosY - downSp:getPositionY()) / speed)
                    local upMoveTo = CCMoveTo:create(upTime, CCPointMake(upSp:getPositionX(), upMovePosY))
                    local midMoveTo = CCMoveTo:create(midTime, CCPointMake(midSp:getPositionX(), midMovePosY))
                    local downMoveTo = CCMoveTo:create(downTime, CCPointMake(downSp:getPositionX(), downMovePosY))
                    local function updateFunc()
                        upSp:stopAllActions()
                        midSp:stopAllActions()
                        downSp:stopAllActions()
                        resetItem()
                        isRunningAction = false
                    end
                    upSp:runAction(upMoveTo)
                    midSp:runAction(CCSequence:createWithTwoActions(midMoveTo, CCCallFunc:create(updateFunc)))
                    downSp:runAction(downMoveTo)
                end
            end
            isClick = false
            giftBoxIsClick = false
        else
            -- print("cjl ------->>>  fn", fn)
        end
    end
    touchLayer:setTouchEnabled(true)
    touchLayer:setBSwallowsTouches(true)
    touchLayer:registerScriptTouchHandler(touchHandler, false, -(self.layerNum - 1) * 20 - 3, true)
    centerBg:addChild(touchLayer)
end

function championshipWarDialog:initBottom()
    local btnBottomSpace = 40
    if G_isIphone5()==true then
        btnBottomSpace = 65
    elseif G_isIphoneX() == true then
        btnBottomSpace = 75
    end
    local function touchShopHandler()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- print("cjl --------->>> 商店")
        championshipWarVoApi:showShopDialog(self.layerNum + 1)
    end
    local btnScale = 1
    local shopBtn = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png", touchShopHandler, nil, getlocal("market"), 24 / btnScale)
    shopBtn:setScale(btnScale)
    local shopMenu = CCMenu:createWithItem(shopBtn)
    shopMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    shopMenu:setPosition(G_VisibleSizeWidth / 2 - shopBtn:getContentSize().width * btnScale / 2 - 50, btnBottomSpace + shopBtn:getContentSize().height * btnScale / 2)
    self.bgLayer:addChild(shopMenu)
    
    local function touchBattleHandler()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local state, _ = championshipWarVoApi:getWarState()
        if state == 30 then
            -- print("cjl --------->>> 领奖")
            local flag, rewardState = championshipWarVoApi:isCanReceiveAllianceWarReward()
            if flag == true or (flag == false and rewardState == 3) then
                championshipWarVoApi:showSettleDialog(self.layerNum + 1)
            else
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_reward_disable"), 30)
            end
        else
            if state ~= 10 then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_notset_troop"), 30)
                do return end
            end
            -- print("cjl --------->>> 征战 设置部队，报名军团战")
            championshipWarVoApi:showAllianceWarTroopDialog(self.layerNum + 1)
        end
    end
    local battleBtn = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png", touchBattleHandler, nil, getlocal("championshipWar_campaign"), 24 / btnScale, 10)
    battleBtn:setScale(btnScale)
    local battleMenu = CCMenu:createWithItem(battleBtn)
    battleMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    battleMenu:setPosition(G_VisibleSizeWidth / 2 + battleBtn:getContentSize().width * btnScale / 2 + 50, btnBottomSpace + battleBtn:getContentSize().height * btnScale / 2)
    self.bgLayer:addChild(battleMenu)
    self.battleBtn = battleBtn

    local glod = 0
    local cfgWar = championshipWarVoApi:getWarCfg()
    local rewardItem = FormatItem(cfgWar.settingTroopsReward[2])
    if rewardItem and rewardItem[1] and rewardItem[1].num then
        glod = rewardItem[1].num
    end
    if glod > 0 then
        local goldSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        local battleLb = GetTTFLabel(getlocal("championshipWar_settingTroopTips")..tostring(glod), 20)
        if championshipWarVoApi:isApplyAllianceWar() == true then
            battleLb:setString(getlocal("championshipWar_grantGoldTips"))
            battleLb:setColor(G_ColorYellowPro2)
            goldSp:setVisible(false)
        else
            battleLb:setColor(G_ColorYellowPro2)
        end
        battleLb:setAnchorPoint(ccp(0.5, 1))
        battleLb:setPosition(battleMenu:getPositionX(), battleMenu:getPositionY() - battleBtn:getContentSize().height / 2 - 5)
        self.bgLayer:addChild(battleLb)
        goldSp:setAnchorPoint(ccp(0, 0.5))
        goldSp:setPosition(battleLb:getPositionX() + battleLb:getContentSize().width / 2, battleLb:getPositionY() - battleLb:getContentSize().height / 2)
        self.bgLayer:addChild(goldSp)
        self.battleLb = battleLb
        self.goldSp = goldSp
    end

    local state, time = championshipWarVoApi:getWarState()
    if state == 30 then
        local btnLb = tolua.cast(self.battleBtn:getChildByTag(10), "CCLabelTTF")
        btnLb:setString(getlocal("activity_continueRecharge_reward"))
        if self.battleLb then
            self.battleLb:setVisible(false)
        end
        if self.goldSp then
            self.goldSp:setVisible(false)
        end
    end
end

function championshipWarDialog:tick()
    if self then
        if self.timeLb and self.timeTitleLb and tolua.cast(self.timeLb, "CCLabelTTF") and tolua.cast(self.timeTitleLb, "CCLabelTTF") then
            local timeLb = tolua.cast(self.timeLb, "CCLabelTTF")
            local timeTitleLb = tolua.cast(self.timeTitleLb, "CCLabelTTF")
            local state, time = championshipWarVoApi:getWarState()
            local lbStr = ""
            if state == 10 then
                lbStr = getlocal("championshipWar_startSurplusTime")
            elseif state == 21 then
                lbStr = getlocal("championshipWar_rankTime", {8})
            elseif state == 22 then
                lbStr = getlocal("championshipWar_rankTime", {4})
            elseif state == 23 then
                lbStr = getlocal("championshipWar_rankTime", {2})
            elseif state == 24 then
                lbStr = getlocal("championshipWar_championTime")
            elseif state == 30 or state == 20 then
                lbStr = getlocal("championshipWar_endSurplusTime")
            end
            timeTitleLb:setString(lbStr)
            if lbStr == "" then
                timeLb:setString("")
            else
                timeLb:setString(GetTimeStr(time))
            end
            if state == 30 and self.battleBtn then
                local btnLb = tolua.cast(self.battleBtn:getChildByTag(10), "CCLabelTTF")
                btnLb:setString(getlocal("activity_continueRecharge_reward"))
                if self.battleLb then
                    self.battleLb:setVisible(false)
                end
                if self.goldSp then
                    self.goldSp:setVisible(false)
                end
            end
        end
        if self.popFlag == false and championshipWarVoApi:isCanReceiveAllianceWarReward() == true then
            local state = championshipWarVoApi:getWarState()
            if state == 30 then --已到结算期
                local function callback()
                    self.popFlag = true
                    championshipWarVoApi:showSettleDialog(self.layerNum + 4)
                end
                championshipWarVoApi:championshipWarGet(callback, false)
            end
        end
    end
end

function championshipWarDialog:dispose()
    championshipWarVoApi:clearReport()

    G_rp("boatImage/pressedPkg/accessoryNew/accessoryImage5")

    eventDispatcher:removeEventListener("championshipWarDialog.refreshApplyInfo", self.eventListener)
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/championshipWar/champ_alliance.jpg")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/championshipWar/champ_personal.jpg")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/championshipWar/champ_shop.jpg")
    self.popFlag = false
    self = nil
    
end
