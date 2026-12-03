-- 军装  升级or升阶  如果升到10级 自动换成升阶界面 升阶后再换成升级界面
armyUniformDevelopDialogTab1 = {}

function armyUniformDevelopDialogTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    spriteController:addPlist("public/acTthq/acTthqImage.plist")
    spriteController:addTexture("public/acTthq/acTthqImage.pvr.ccz")
    
    spriteController:addPlist("public/armyUniform/armyUniformImage2.plist")
    spriteController:addTexture("public/armyUniform/armyUniformImage2.pvr.ccz")
    return nc
end

function armyUniformDevelopDialogTab1:dispose()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self = nil
    
    spriteController:removePlist("public/acTthq/acTthqImage.plist")
    spriteController:removeTexture("public/acTthq/acTthqImage.pvr.ccz")
    
    spriteController:removePlist("public/armyUniform/armyUniformImage2.plist")
    spriteController:removeTexture("public/armyUniform/armyUniformImage2.pvr.ccz")

    G_rj("public/armyUniform/armyUniform_upgradeBg.jpg")
    G_rj("public/armyUniform/armyUniformTech_bkg3.png")
end

function armyUniformDevelopDialogTab1:init(layerNum, parent, uKey)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self.uKey = uKey -- 唯一id
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp = CCSprite:create("public/armyUniform/armyUniform_upgradeBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5, 1))
    jpgBgSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 83)
    self.bgLayer:addChild(jpgBgSp)
    
    self:refreshContent()
    
    return self.bgLayer
end

function armyUniformDevelopDialogTab1:refreshContent()
    
    self.uniformVo = armyUniformVoApi:getUniformVo(self.uKey)
    
    if armyUniformVoApi:getUniformLvStatus(self.uniformVo) == 1 then
        self:initBreakContent()
    else
        self:initUpgradeContent()
    end
end

-- 初始化升级界面
function armyUniformDevelopDialogTab1:initUpgradeContent()
    
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(5, 5, 1, 1), function()end)
    self.contentBg:setContentSize(CCSize(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0.5, 0.5))
    self.contentBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height
    
    local status = armyUniformVoApi:getUniformLvStatus(self.uniformVo)
    
    local yDiff = 10
    
    local iconSp = armyUniformVoApi:getIconSp(self.uniformVo, {bg = 1})
    iconSp:setAnchorPoint(ccp(0.5, 1))
    iconSp:setPosition(bgWidth / 2, bgHeight - 290)
    self.contentBg:addChild(iconSp)
    
    local uniformCfg = armyUniformVoApi:getUniformCfg(self.uniformVo.key)
    
    local nameLb = GetTTFLabelWrap(armyUniformVoApi:getUniformNameStr(self.uniformVo, true), G_getLS(20, 16), CCSizeMake(400, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
    nameLb:setAnchorPoint(ccp(0.5, 1))
    nameLb:setPosition(iconSp:getPositionX(), iconSp:getPositionY() - iconSp:getContentSize().height - G_is5x(55, 20))
    nameLb:setColor(G_AccessoryColorTb[uniformCfg.quality])
    self.contentBg:addChild(nameLb)
    
    local powerLb = GetTTFLabelWrap(getlocal("alliance_boss_degree", {armyUniformVoApi:getUniformPower(self.uniformVo, true)}), G_getLS(20, 16), CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    powerLb:setAnchorPoint(ccp(0.5, 1))
    powerLb:setPosition(nameLb:getPositionX(), nameLb:getPositionY() - nameLb:getContentSize().height - 10)
    self.contentBg:addChild(powerLb)
    
    local centerInfoBg = G_addSp_noPlist(self.contentBg, "public/armyUniform/armyUniformTech_bkg3.png", ccp(G_VisibleSizeWidth / 2, powerLb:getPositionY() - powerLb:getContentSize().height - G_is5x(35, 20)), {anchorCcp=ccp(0.5, 1), childNum=1})
    
    -- 升级信息
    local upgradeTitleLb = GetTTFLabelWrap(getlocal("armyUniform_developTitle1"), G_getLS(20, 16), CCSizeMake(220, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    upgradeTitleLb:setAnchorPoint(ccp(0.5, 0.5))
    upgradeTitleLb:setPosition(centerInfoBg:getContentSize().width / 2, centerInfoBg:getContentSize().height - 16)
    centerInfoBg:addChild(upgradeTitleLb)
    
    local xDiff = G_getLS(20, 10)
    local yDiff = G_is5x(30, 15)
    local posX = bgWidth / 2 - 50
    local posY = upgradeTitleLb:getPositionY() - upgradeTitleLb:getContentSize().height - yDiff
    
    --属性文字
    local levelFontLb = GetTTFLabelWrap(getlocal("armyUniform_developLevel"), G_getLS(20, 16), CCSizeMake(200, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentTop)
    levelFontLb:setAnchorPoint(ccp(1, 1))
    levelFontLb:setPosition(posX, posY)
    centerInfoBg:addChild(levelFontLb)
    
    posY = levelFontLb:getPositionY() - levelFontLb:getContentSize().height - yDiff
    
    local fixAttNameStr, fixAttValueStr = armyUniformVoApi:getFixAttUp(self.uniformVo, true)
    local fixAttNameLb = GetTTFLabelWrap(fixAttNameStr, G_getLS(20, 16), CCSizeMake(levelFontLb:getContentSize().width, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentTop)
    fixAttNameLb:setAnchorPoint(ccp(1, 1))
    fixAttNameLb:setPosition(posX, posY)
    centerInfoBg:addChild(fixAttNameLb)
    
    posY = fixAttNameLb:getPositionY() - fixAttNameLb:getContentSize().height - yDiff
    
    local powerFontLb = GetTTFLabelWrap(getlocal("plane_power"), G_getLS(20, 16), CCSizeMake(levelFontLb:getContentSize().width, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentTop)
    powerFontLb:setAnchorPoint(ccp(1, 1))
    powerFontLb:setPosition(levelFontLb:getPositionX(), posY)
    centerInfoBg:addChild(powerFontLb)
    
    local xAlignment = kCCTextAlignmentCenter
    -- 属性值
    local nowLevelLb = GetTTFLabelWrap(G_LV()..self.uniformVo.lv, G_getLS(20, 16), CCSizeMake(100, 0), xAlignment, kCCVerticalTextAlignmentCenter)
    nowLevelLb:setAnchorPoint(ccp(0, 0.5))
    nowLevelLb:setPosition(posX + 30, levelFontLb:getPositionY() - levelFontLb:getContentSize().height / 2)
    centerInfoBg:addChild(nowLevelLb)
    
    local nowAttValueLb = GetTTFLabelWrap(fixAttValueStr, G_getLS(20, 16), CCSizeMake(nowLevelLb:getContentSize().width, 0), xAlignment, kCCVerticalTextAlignmentCenter)
    nowAttValueLb:setAnchorPoint(ccp(0, 0.5))
    nowAttValueLb:setPosition(nowLevelLb:getPositionX(), fixAttNameLb:getPositionY() - fixAttNameLb:getContentSize().height / 2)
    centerInfoBg:addChild(nowAttValueLb)
    
    local nowPowerLb = GetTTFLabelWrap(armyUniformVoApi:getUniformPower(self.uniformVo), G_getLS(20, 16), CCSizeMake(nowLevelLb:getContentSize().width, 0), xAlignment, kCCVerticalTextAlignmentCenter)
    nowPowerLb:setAnchorPoint(ccp(0, 0.5))
    nowPowerLb:setPosition(nowLevelLb:getPositionX(), powerFontLb:getPositionY() - powerFontLb:getContentSize().height / 2)
    centerInfoBg:addChild(nowPowerLb)
    
    if armyUniformVoApi:getUniformLvStatus(self.uniformVo) == 2 then -- 已满级
        for k = 1, 3 do
            local maxSp = CCSprite:createWithSpriteFrameName("eliteShip_max.png")
            maxSp:setAnchorPoint(ccp(0, 0.5))
            if k == 1 then
                maxSp:setPosition(nowLevelLb:getPositionX() + nowLevelLb:getContentSize().width + xDiff, nowLevelLb:getPositionY())
            elseif k == 2 then
                maxSp:setPosition(nowAttValueLb:getPositionX() + nowAttValueLb:getContentSize().width + xDiff, nowAttValueLb:getPositionY())
            elseif k == 3 then
                maxSp:setPosition(nowPowerLb:getPositionX() + nowPowerLb:getContentSize().width + xDiff, nowPowerLb:getPositionY())
            end
            centerInfoBg:addChild(maxSp)
        end
    else
        local nextArrowSp = CCSprite:createWithSpriteFrameName("newUI_arrow2.png")
        nextArrowSp:setAnchorPoint(ccp(0, 0.5))
        nextArrowSp:setPosition(nowLevelLb:getPositionX() + nowLevelLb:getContentSize().width + xDiff, nowLevelLb:getPositionY())
        nextArrowSp:setScale(0.5)
        centerInfoBg:addChild(nextArrowSp)
        
        local nextLevelLb = GetTTFLabelWrap(G_LV() .. (self.uniformVo.lv + 1), G_getLS(20, 16), CCSizeMake(nowLevelLb:getContentSize().width, 0), xAlignment, kCCVerticalTextAlignmentCenter)
        nextLevelLb:setAnchorPoint(ccp(0, 0.5))
        nextLevelLb:setPosition(nextArrowSp:getPositionX() + nextArrowSp:getContentSize().width*nextArrowSp:getScale() + xDiff, nextArrowSp:getPositionY())
        nextLevelLb:setColor(G_ColorEquipGreen)
        centerInfoBg:addChild(nextLevelLb)
        
        nextArrowSp = CCSprite:createWithSpriteFrameName("newUI_arrow2.png")
        nextArrowSp:setAnchorPoint(ccp(0, 0.5))
        nextArrowSp:setPosition(nowAttValueLb:getPositionX() + nowAttValueLb:getContentSize().width + xDiff, nowAttValueLb:getPositionY())
        nextArrowSp:setScale(0.5)
        centerInfoBg:addChild(nextArrowSp)
        
        local newVo = G_clone(self.uniformVo)
        newVo.lv = newVo.lv + 1
        local nextAttNameStr, nextAttValueStr = armyUniformVoApi:getFixAttUp(newVo, true)
        local nextAttValueLb = GetTTFLabelWrap(nextAttValueStr, G_getLS(20, 16), CCSizeMake(nowLevelLb:getContentSize().width, 0), xAlignment, kCCVerticalTextAlignmentCenter)
        nextAttValueLb:setAnchorPoint(ccp(0, 0.5))
        nextAttValueLb:setPosition(nextArrowSp:getPositionX() + nextArrowSp:getContentSize().width*nextArrowSp:getScale() + xDiff, nextArrowSp:getPositionY())
        nextAttValueLb:setColor(G_ColorEquipGreen)
        centerInfoBg:addChild(nextAttValueLb)
        
        nextArrowSp = CCSprite:createWithSpriteFrameName("newUI_arrow2.png")
        nextArrowSp:setAnchorPoint(ccp(0, 0.5))
        nextArrowSp:setPosition(nowPowerLb:getPositionX() + nowPowerLb:getContentSize().width + xDiff, nowPowerLb:getPositionY())
        nextArrowSp:setScale(0.5)
        centerInfoBg:addChild(nextArrowSp)
        
        local nextPowerLb = GetTTFLabelWrap(armyUniformVoApi:getUniformPower(newVo), G_getLS(20, 16), CCSizeMake(nowLevelLb:getContentSize().width, 0), xAlignment, kCCVerticalTextAlignmentCenter)
        nextPowerLb:setAnchorPoint(ccp(0, 0.5))
        nextPowerLb:setPosition(nextArrowSp:getPositionX() + nextArrowSp:getContentSize().width*nextArrowSp:getScale() + xDiff, nextArrowSp:getPositionY())
        nextPowerLb:setColor(G_ColorEquipGreen)
        centerInfoBg:addChild(nextPowerLb)
        
        -- 升级按钮
        local function operateHandler()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if self.pauseClick == true then
                do return end
            end
            self.pauseClick = true
            local function requestCallBack(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    self.parent:setOperateFlag()
                    self:showAction(1)
                end
            end
            socketHelper:armyUniformUpgrade(requestCallBack, self.uniformVo.id)
        end
        local operateItem = GetButtonItem("ac_common_btn1.png", "ac_common_btn2.png", "ac_common_btn2.png", operateHandler, nil, getlocal("upgradeBuild"), G_getLS(22, 16))
        operateItem:setAnchorPoint(ccp(0.5, 0.5))
        operateItem:setPosition(centerInfoBg:getContentSize().width / 2, G_is5x(-150, -110))
        
        local operateMenu = CCMenu:createWithItem(operateItem)
        operateMenu:setPosition(0, 0)
        operateMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        centerInfoBg:addChild(operateMenu)
        
        local propItem = armyUniformVoApi:getLvUpProp(newVo.lv)
        local costPropIcon = G_getItemIcon(propItem, 50, true, self.layerNum + 1, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
        costPropIcon:setAnchorPoint(ccp(1, 0))
        costPropIcon:setPosition(operateItem:getPositionX()-40, operateItem:getPositionY() + operateItem:getContentSize().height / 2 + 5)
        costPropIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        centerInfoBg:addChild(costPropIcon)
        
        local costNumLb = GetTTFLabel(FormatNumber(armyUniformVoApi:getPropList(propItem.key)).."/"..FormatNumber(propItem.num), 22)
        costNumLb:setAnchorPoint(ccp(0, 0.5))
        costNumLb:setPosition(costPropIcon:getPositionX() + 5, costPropIcon:getPositionY() + 25)
        if armyUniformVoApi:getPropList(propItem.key) < propItem.num then
            costNumLb:setColor(G_ColorRedFlower)
            operateItem:setEnabled(false)
        else
            costNumLb:setColor(G_ColorEquipGreen)
        end
        centerInfoBg:addChild(costNumLb)
    end
end

-- 初始化升阶界面
function armyUniformDevelopDialogTab1:initBreakContent()
    
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(5, 5, 1, 1), function()end)
    self.contentBg:setContentSize(CCSize(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0.5, 0.5))
    self.contentBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height
    
    local status = armyUniformVoApi:getUniformLvStatus(self.uniformVo)
    
    local yDiff = 10
    
    local iconSp = armyUniformVoApi:getIconSp(self.uniformVo, {bg = 1})
    iconSp:setAnchorPoint(ccp(0.5, 1))
    iconSp:setPosition(bgWidth / 2, bgHeight - 290)
    self.contentBg:addChild(iconSp)
    
    local nameLb = GetTTFLabelWrap(armyUniformVoApi:getUniformNameStr(self.uniformVo, true), G_getLS(20, 16), CCSizeMake(400, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
    nameLb:setAnchorPoint(ccp(0.5, 1))
    nameLb:setPosition(iconSp:getPositionX(), iconSp:getPositionY() - iconSp:getContentSize().height - G_is5x(55, 20))
    self.contentBg:addChild(nameLb)
    
    local powerLb = GetTTFLabelWrap(getlocal("alliance_boss_degree", {armyUniformVoApi:getUniformPower(self.uniformVo, true)}), G_getLS(20, 16), CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    powerLb:setAnchorPoint(ccp(0.5, 1))
    powerLb:setPosition(nameLb:getPositionX(), nameLb:getPositionY() - nameLb:getContentSize().height - 10)
    self.contentBg:addChild(powerLb)
    
    local uniformCfg = armyUniformVoApi:getUniformCfg(self.uniformVo.key)
    
    local centerInfoBg = LuaCCScale9Sprite:createWithSpriteFrameName("acTthq_highCell.png", CCRect(178, 66, 2, 2), function()end)
    centerInfoBg:setContentSize(CCSizeMake(bgWidth - 20, 350))
    centerInfoBg:setAnchorPoint(ccp(0.5, 1))
    centerInfoBg:setPosition(G_VisibleSizeWidth / 2, powerLb:getPositionY() - powerLb:getContentSize().height - G_is5x(35, 20))
    self.contentBg:addChild(centerInfoBg, 1)
    
    -- 升级信息
    local upgradeTitleLb = GetTTFLabelWrap(getlocal("armyUniform_developTitle2"), G_getLS(20, 16), CCSizeMake(220, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    upgradeTitleLb:setAnchorPoint(ccp(0.5, 0.5))
    upgradeTitleLb:setPosition(centerInfoBg:getContentSize().width / 2, centerInfoBg:getContentSize().height - 16)
    centerInfoBg:addChild(upgradeTitleLb)
    
    local xDiff = G_getLS(20, 10)
    local yDiff = G_is5x(30, 15)
    local posX = bgWidth / 2 - 50
    local posY = upgradeTitleLb:getPositionY() - upgradeTitleLb:getContentSize().height - yDiff
    
    -- 品质文字
    local colorFontLb = GetTTFLabelWrap(getlocal("armyUniform_developColor"), G_getLS(20, 16), CCSizeMake(200, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentTop)
    colorFontLb:setAnchorPoint(ccp(1, 1))
    colorFontLb:setPosition(posX, posY)
    centerInfoBg:addChild(colorFontLb)
    
    posY = colorFontLb:getPositionY() - colorFontLb:getContentSize().height - yDiff
    
    -- 军装等级上限
    local limitFontLb = GetTTFLabelWrap(getlocal("armyUniform_developColor"), G_getLS(20, 16), CCSizeMake(colorFontLb:getContentSize().width, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentTop)
    limitFontLb:setAnchorPoint(ccp(1, 1))
    limitFontLb:setPosition(posX, posY)
    centerInfoBg:addChild(limitFontLb)
    
    posY = limitFontLb:getPositionY() - limitFontLb:getContentSize().height - yDiff
    
    -- 属性描述文字
    local fixAttNameStr, fixAttValueStr = armyUniformVoApi:getFixAttUp(self.uniformVo, true)
    local fixAttNameLb = GetTTFLabelWrap(fixAttNameStr, G_getLS(20, 16), CCSizeMake(colorFontLb:getContentSize().width, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentTop)
    fixAttNameLb:setAnchorPoint(ccp(1, 1))
    fixAttNameLb:setPosition(posX, posY)
    centerInfoBg:addChild(fixAttNameLb)
    
    posY = fixAttNameLb:getPositionY() - fixAttNameLb:getContentSize().height - yDiff
    
    -- 强度文字
    local powerFontLb = GetTTFLabelWrap(getlocal("plane_power"), G_getLS(20, 16), CCSizeMake(colorFontLb:getContentSize().width, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentTop)
    powerFontLb:setAnchorPoint(ccp(1, 1))
    powerFontLb:setPosition(colorFontLb:getPositionX(), posY)
    centerInfoBg:addChild(powerFontLb)
    
    posY = powerFontLb:getPositionY() - powerFontLb:getContentSize().height - yDiff
    
    -- 增加随机属性文字
    local addRandAttFontLb = GetTTFLabelWrap(getlocal("armyUniform_addRandAtt"), G_getLS(20, 16), CCSizeMake(colorFontLb:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    addRandAttFontLb:setAnchorPoint(ccp(0.5, 1))
    addRandAttFontLb:setPosition(bgWidth / 2, posY)
    addRandAttFontLb:setColor(G_ColorRedFlower)
    centerInfoBg:addChild(addRandAttFontLb)
    
    local xAlignment = kCCTextAlignmentCenter
    -- 当前品质
    local nowColorLb = GetTTFLabelWrap(armyUniformVoApi:getColorStr(uniformCfg.quality), G_getLS(20, 16), CCSizeMake(100, 0), xAlignment, kCCVerticalTextAlignmentCenter)
    nowColorLb:setAnchorPoint(ccp(0, 0.5))
    nowColorLb:setPosition(posX + 30, colorFontLb:getPositionY() - colorFontLb:getContentSize().height / 2)
    nowColorLb:setColor(G_AccessoryColorTb[uniformCfg.quality])
    centerInfoBg:addChild(nowColorLb)
    
    local colorCfg = armyUniformVoApi:getConfig("qualityUpList")[uniformCfg.quality]
    
    -- 当前等级上限
    local maxLv = armyUniformVoApi:getLvLimitByQuality(uniformCfg.quality,self.uniformVo)
    local nowLimitLb = GetTTFLabelWrap(maxLv, G_getLS(20, 16), CCSizeMake(nowColorLb:getContentSize().width, 0), xAlignment, kCCVerticalTextAlignmentCenter)
    nowLimitLb:setAnchorPoint(ccp(0, 0.5))
    nowLimitLb:setPosition(nowColorLb:getPositionX(), limitFontLb:getPositionY() - limitFontLb:getContentSize().height / 2)
    centerInfoBg:addChild(nowLimitLb)
    
    -- 当前固定属性值
    local nowAttValueLb = GetTTFLabelWrap(fixAttValueStr, G_getLS(20, 16), CCSizeMake(nowColorLb:getContentSize().width, 0), xAlignment, kCCVerticalTextAlignmentCenter)
    nowAttValueLb:setAnchorPoint(ccp(0, 0.5))
    nowAttValueLb:setPosition(nowColorLb:getPositionX(), fixAttNameLb:getPositionY() - fixAttNameLb:getContentSize().height / 2)
    centerInfoBg:addChild(nowAttValueLb)
    
    -- 当前强度
    local nowPowerLb = GetTTFLabelWrap(armyUniformVoApi:getUniformPower(self.uniformVo), G_getLS(20, 16), CCSizeMake(nowColorLb:getContentSize().width, 0), xAlignment, kCCVerticalTextAlignmentCenter)
    nowPowerLb:setAnchorPoint(ccp(0, 0.5))
    nowPowerLb:setPosition(nowColorLb:getPositionX(), powerFontLb:getPositionY() - powerFontLb:getContentSize().height / 2)
    centerInfoBg:addChild(nowPowerLb)
    
    -------- 升阶后 --------
    local nextUniformCfg = armyUniformVoApi:getUniformCfg(uniformCfg.nextuid)
    local nextArrowSp = CCSprite:createWithSpriteFrameName("eliteShip_arrow2.png")
    nextArrowSp:setAnchorPoint(ccp(0, 0.5))
    nextArrowSp:setPosition(nowColorLb:getPositionX() + nowColorLb:getContentSize().width + xDiff, nowColorLb:getPositionY())
    centerInfoBg:addChild(nextArrowSp)
    
    local nextColorLb = GetTTFLabelWrap(armyUniformVoApi:getColorStr(nextUniformCfg.quality), G_getLS(20, 16), CCSizeMake(nowColorLb:getContentSize().width, 0), xAlignment, kCCVerticalTextAlignmentCenter)
    nextColorLb:setAnchorPoint(ccp(0, 0.5))
    nextColorLb:setPosition(nextArrowSp:getPositionX() + nextArrowSp:getContentSize().width + xDiff, nextArrowSp:getPositionY())
    nextColorLb:setColor(G_AccessoryColorTb[nextUniformCfg.quality])
    centerInfoBg:addChild(nextColorLb)
    
    nextArrowSp = CCSprite:createWithSpriteFrameName("eliteShip_arrow2.png")
    nextArrowSp:setAnchorPoint(ccp(0, 0.5))
    nextArrowSp:setPosition(nowLimitLb:getPositionX() + nowLimitLb:getContentSize().width + xDiff, nowLimitLb:getPositionY())
    centerInfoBg:addChild(nextArrowSp)
    
    local nextColorCfg = armyUniformVoApi:getConfig("qualityUpList")[nextUniformCfg.quality]
    local maxLv_next = armyUniformVoApi:getLvLimitByQuality(nextUniformCfg.quality,self.uniformVo)
    local nextLimitLb = GetTTFLabelWrap(maxLv_next, G_getLS(20, 16), CCSizeMake(nowColorLb:getContentSize().width, 0), xAlignment, kCCVerticalTextAlignmentCenter)
    nextLimitLb:setAnchorPoint(ccp(0, 0.5))
    nextLimitLb:setPosition(nextArrowSp:getPositionX() + nextArrowSp:getContentSize().width + xDiff, nextArrowSp:getPositionY())
    nextLimitLb:setColor(G_ColorEquipGreen)
    centerInfoBg:addChild(nextLimitLb)
    
    nextArrowSp = CCSprite:createWithSpriteFrameName("eliteShip_arrow2.png")
    nextArrowSp:setAnchorPoint(ccp(0, 0.5))
    nextArrowSp:setPosition(nowAttValueLb:getPositionX() + nowAttValueLb:getContentSize().width + xDiff, nowAttValueLb:getPositionY())
    centerInfoBg:addChild(nextArrowSp)
    
    local newVo = G_clone(self.uniformVo)
    newVo.key = nextUniformCfg.uid
    newVo.lv = nextColorCfg.needLv
    local nextAttNameStr, nextAttValueStr = armyUniformVoApi:getFixAttUp(newVo, true)
    local nextAttValueLb = GetTTFLabelWrap(nextAttValueStr, G_getLS(20, 16), CCSizeMake(nowColorLb:getContentSize().width, 0), xAlignment, kCCVerticalTextAlignmentCenter)
    nextAttValueLb:setAnchorPoint(ccp(0, 0.5))
    nextAttValueLb:setPosition(nextArrowSp:getPositionX() + nextArrowSp:getContentSize().width + xDiff, nextArrowSp:getPositionY())
    nextAttValueLb:setColor(G_ColorEquipGreen)
    centerInfoBg:addChild(nextAttValueLb)
    
    nextArrowSp = CCSprite:createWithSpriteFrameName("eliteShip_arrow2.png")
    nextArrowSp:setAnchorPoint(ccp(0, 0.5))
    nextArrowSp:setPosition(nowPowerLb:getPositionX() + nowPowerLb:getContentSize().width + xDiff, nowPowerLb:getPositionY())
    centerInfoBg:addChild(nextArrowSp)
    
    local nextPowerLb = GetTTFLabelWrap(armyUniformVoApi:getUniformPower(newVo), G_getLS(20, 16), CCSizeMake(nowColorLb:getContentSize().width, 0), xAlignment, kCCVerticalTextAlignmentCenter)
    nextPowerLb:setAnchorPoint(ccp(0, 0.5))
    nextPowerLb:setPosition(nextArrowSp:getPositionX() + nextArrowSp:getContentSize().width + xDiff, nextArrowSp:getPositionY())
    nextPowerLb:setColor(G_ColorEquipGreen)
    centerInfoBg:addChild(nextPowerLb)
    
    -- 升阶
    local function operateHandler()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.pauseClick == true then
            do return end
        end
        self.pauseClick = true
        local function requestCallBack(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                self.parent:setOperateFlag()
                self:showAction(2)
            end
        end
        socketHelper:armyUniformBreak(requestCallBack, self.uniformVo.id)
    end
    local operateItem = GetButtonItem("ac_common_btn3.png", "ac_common_btn4.png", "ac_common_btn4.png", operateHandler, nil, getlocal("tactical_main_sub1_upRank"), G_getLS(22, 16))
    operateItem:setAnchorPoint(ccp(0.5, 0.5))
    operateItem:setPosition(centerInfoBg:getContentSize().width / 2, G_is5x(-150, -110))
    
    local operateMenu = CCMenu:createWithItem(operateItem)
    operateMenu:setPosition(0, 0)
    operateMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    centerInfoBg:addChild(operateMenu)
    
    local propItem = FormatItem(nextColorCfg.needProp)[1]
    local costPropIcon = G_getItemIcon(propItem, 50, true, self.layerNum + 1, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    costPropIcon:setAnchorPoint(ccp(1, 0))
    costPropIcon:setPosition(operateItem:getPositionX(), operateItem:getPositionY() + operateItem:getContentSize().height / 2 + 5)
    costPropIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    centerInfoBg:addChild(costPropIcon)
    
    local costNumLb = GetTTFLabel(FormatNumber(armyUniformVoApi:getPropList(propItem.key)).."/"..FormatNumber(propItem.num), 22)
    costNumLb:setAnchorPoint(ccp(0, 0.5))
    costNumLb:setPosition(costPropIcon:getPositionX() + 5, costPropIcon:getPositionY() + 25)
    if armyUniformVoApi:getPropList(propItem.key) < propItem.num then
        costNumLb:setColor(G_ColorRedFlower)
        operateItem:setEnabled(false)
    else
        costNumLb:setColor(G_ColorEquipGreen)
    end
    centerInfoBg:addChild(costNumLb)
    
end

function armyUniformDevelopDialogTab1:showAction(idx)
    
    self.pauseClick = true
    
    local sp = CCSprite:createWithSpriteFrameName("aum_effect_"..idx.."_1.png")
    sp:setAnchorPoint(ccp(0.5, 0.5))
    sp:setPosition(self.contentBg:getContentSize().width / 2, self.contentBg:getContentSize().height - 290 - 65 + (idx == 2 and 130 or 0))
    sp:setScale(1 / 0.6)
    self.contentBg:addChild(sp)
    
    G_setBlendFunc(sp, GL_SRC_ALPHA, GL_ONE)
    
    local animate = G_getImageSequenceAnimate("aum_effect_"..idx.."_", 1, (idx == 1 and 23 or 18))
    local function endHandler()
        sp = nil
        self:refreshContent()
        self.pauseClick = nil
    end
    local endFunc = CCCallFunc:create(endHandler)
    local seq = G_getActionSequence({animate, endFunc})
    sp:runAction(seq)
end
