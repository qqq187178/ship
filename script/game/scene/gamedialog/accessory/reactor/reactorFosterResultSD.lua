-- 配件反应堆 培养结果
reactorFosterResultSD = smallDialog:new()
function reactorFosterResultSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 530
    nc.dialogHeight = G_getLS(760, 810)
    
    return nc
end

function reactorFosterResultSD:dispose()
    
    self.bgLayer = nil
    self = nil
    
end

function reactorFosterResultSD:init(layerNum, parent, resultData)
    self.layerNum = layerNum
    self.parent = parent
    self.resultData = resultData
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer = dialogBg
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil)
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum - 1) * 20 - 5)
    closeBtn:setPosition(ccp(self.dialogWidth - closeBtnItem:getContentSize().width, self.dialogHeight - closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)
    
    local titleLb = GetTTFLabel(getlocal("reactor_foster"), G_getLS(22, 18))
    titleLb:setColor(ccc3(183, 247, 255))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(titleLb)
    
    self:initContent()
    
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
end

function reactorFosterResultSD:initContent()
    
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.contentBg:setContentSize(CCSize(self.dialogWidth - 4, self.dialogHeight - 50 - 80))
    self.contentBg:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:setPosition(self.dialogWidth / 2, self.dialogHeight - 50)
    self.bgLayer:addChild(self.contentBg)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height
    
    local diffY = G_getLS(20, 10)
    
    local effectTitleBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
    effectTitleBg:setAnchorPoint(ccp(0.5, 1))
    effectTitleBg:setPosition(bgWidth / 2, bgHeight - 5)
    self.contentBg:addChild(effectTitleBg)
    
    local effectTitleLb = GetTTFLabelWrap(getlocal("reactor_fosterTarget"), G_getLS(22, 18), CCSizeMake(effectTitleBg:getContentSize().width - 40, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    effectTitleLb:setAnchorPoint(ccp(0.5, 0.5))
    effectTitleLb:setPosition(getCenterPoint(effectTitleBg))
    effectTitleLb:setColor(G_orangeBtnColor)
    effectTitleBg:addChild(effectTitleLb)
    
    local posX = G_getLS(50, 25)
    local posY = effectTitleBg:getPositionY() - effectTitleBg:getContentSize().height - diffY - 20
    local attKeyList = superEquipVoApi:getEquipAttUpForShow(self.resultData)
    local numIdx = 0
    for k, v in pairs(attKeyList) do
        
        local buffCfg = G_getBuffEffectCfgByKey(v[1])
        
        local attIconSp = CCSprite:createWithSpriteFrameName(buffCfg.iconNew)
        attIconSp:setAnchorPoint(ccp(0, 0.5))
        attIconSp:setPosition(posX + (numIdx % 2) * bgWidth / 2, posY)
        attIconSp:setScale(50 / attIconSp:getContentSize().height)
        self.contentBg:addChild(attIconSp)
        
        local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]), G_getLS(20, 16), CCSizeMake(150, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        attNameLb:setAnchorPoint(ccp(0, 0.5))
        attNameLb:setPosition(attIconSp:getPositionX() + attIconSp:getContentSize().width * attIconSp:getScale() + 10, attIconSp:getPositionY())
        self.contentBg:addChild(attNameLb)
        
        numIdx = numIdx + 1
        if (numIdx % 2 == 0) and (k ~= #attKeyList) then
            posY = posY - 50
        end
    end
    
    local upNeedTitleBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
    upNeedTitleBg:setAnchorPoint(ccp(0.5, 1))
    upNeedTitleBg:setPosition(effectTitleBg:getPositionX(), posY - diffY - 20)
    self.contentBg:addChild(upNeedTitleBg)
    
    local upNeedTitleLb = GetTTFLabelWrap(getlocal("reactor_fosterResult"), G_getLS(22, 18), CCSizeMake(upNeedTitleBg:getContentSize().width - 40, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    upNeedTitleLb:setAnchorPoint(ccp(0.5, 0.5))
    upNeedTitleLb:setPosition(getCenterPoint(upNeedTitleBg))
    upNeedTitleLb:setColor(G_orangeBtnColor)
    upNeedTitleBg:addChild(upNeedTitleLb)
    
    posY = upNeedTitleBg:getPositionY() - upNeedTitleBg:getContentSize().height - 5 - 50
    
    for k, v in pairs(attKeyList) do
        
        local buffCfg = G_getBuffEffectCfgByKey(v[1])
        
        local attIconSp = CCSprite:createWithSpriteFrameName(buffCfg.iconNew)
        attIconSp:setAnchorPoint(ccp(0, 0.5))
        attIconSp:setPosition(posX, posY)
        attIconSp:setScale(50 / attIconSp:getContentSize().height)
        self.contentBg:addChild(attIconSp)
        
        local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]), G_getLS(20, 16), CCSizeMake(G_getLS(80, 100), 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        attNameLb:setAnchorPoint(ccp(0, 0.5))
        attNameLb:setPosition(attIconSp:getPositionX() + attIconSp:getContentSize().width * attIconSp:getScale() + 10, attIconSp:getPositionY())
        self.contentBg:addChild(attNameLb)
        
        local oldAttValueStr = redEquipVoApi:getEffectValueStr(v[1], v[2][4] or 0, true, nil, 6)
        local newAttValueStr = redEquipVoApi:getEffectValueStr(v[1], v[2][3] or 0, nil, nil, 6)
        local attValueLb = GetTTFLabelWrap(oldAttValueStr .. " -> " .. newAttValueStr, G_getLS(20, 16), CCSizeMake(350, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentBottom)
        attValueLb:setAnchorPoint(ccp(0, 0))
        attValueLb:setPosition(attNameLb:getPositionX() + attNameLb:getContentSize().width + 10, attNameLb:getPositionY() + 5)
        if v[2][2] > 0 then
            attValueLb:setColor(G_PropertyColor18)
        end
        self.contentBg:addChild(attValueLb)
        
        local fosterTimesLb = GetTTFLabelWrap(getlocal("reactor_fosterSuccess", {v[2][1], v[2][2]}), G_getLS(20, 16), CCSizeMake(350, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentBottom)
        fosterTimesLb:setAnchorPoint(ccp(0, 1))
        fosterTimesLb:setPosition(attValueLb:getPositionX(), attNameLb:getPositionY() - 5)
        fosterTimesLb:setColor(G_subTitleColor)
        self.contentBg:addChild(fosterTimesLb)
        
        posY = posY - 100
    end
    
    local function upgradeFun()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    
    local createItem = GetButtonItem("dailyTask3_btn.png", "dailyTask3_btnDown.png", "dailyTask3_btnDown.png", upgradeFun, 11, getlocal("confirm"), G_getLS(22, 16))
    createItem:setPosition(self.dialogWidth / 2, -40)
    
    local createMenu = CCMenu:createWithItem(createItem)
    createMenu:setPosition(0, 0)
    createMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.contentBg:addChild(createMenu)
end
