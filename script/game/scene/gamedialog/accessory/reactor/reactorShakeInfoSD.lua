-- 配件反应堆 共振信息介绍
reactorShakeInfoSD = smallDialog:new()
function reactorShakeInfoSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 530
    nc.dialogHeight = 720
    
    return nc
end

function reactorShakeInfoSD:dispose()
    
    self.bgLayer = nil
    self = nil
    
end

function reactorShakeInfoSD:init(layerNum, parent, shakeType)
    self.layerNum = layerNum
    self.parent = parent
    self.shakeType = shakeType
    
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
    
    local titleLb = GetTTFLabel(getlocal("reactor_shake"..self.shakeType), G_getLS(22, 18))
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

function reactorShakeInfoSD:addContentHandler(parent, bgWidth, bgHeight)
    
    local posX = G_getLS(50, 30)
    local posY = bgHeight - 20
    
    local nowLv = reactorVoApi:getShakeLv(self.shakeType)
    if nowLv <= 0 then
        nowLv = 1
    end
    local shakeCfg = reactorVoApi:getConfig("resonanceList")[self.shakeType][nowLv]
    local isShowNext = false
    if shakeCfg.nextLv then
        nowLv = shakeCfg.nextLv
        isShowNext = true
    end
    local shakeEffect, shakeSkill, shakeEffectUnlock = reactorVoApi:getShakeEffect(self.shakeType, nowLv, true)
    local effectKeyList = superEquipVoApi:getEquipAttUpForShow(shakeEffect)
    local num = 0
    for k, v in pairs(effectKeyList) do
        local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]), G_getLS(20, 16), CCSizeMake(G_getLS(70, 100), 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        attNameLb:setAnchorPoint(ccp(0, 1))
        attNameLb:setPosition(posX, posY)
        attNameLb:setColor(G_subTitleColor)
        if parent then
            parent:addChild(attNameLb)
        end
        
        local attType, attValue = v[1], v[2]
        local valueStr = redEquipVoApi:getEffectValueStr(attType, attValue)
        local valueColor = G_ColorWhite
        if isShowNext == true then
            if attValue <= 0 and shakeEffectUnlock and shakeEffectUnlock[attType] then
                local tmpData = shakeEffectUnlock[attType]
                attValue = tmpData[1]
                nowLv = tmpData[2]
            end
            if num == 0 then
                valueStr = getlocal("reactor_shakeLvActive1", {G_LV()..nowLv}) .. redEquipVoApi:getEffectValueStr(attType, attValue)
            else
                valueStr = redEquipVoApi:getEffectValueStr(attType, attValue)
            end
        end
        local valueStrLb = GetTTFLabelWrap(valueStr, G_getLS(18, 16), CCSizeMake(bgWidth - posX * 2 - attNameLb:getContentSize().width - 5, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        valueStrLb:setAnchorPoint(ccp(0, 0.5))
        valueStrLb:setPosition(attNameLb:getPositionX() + attNameLb:getContentSize().width + 5, attNameLb:getPositionY() - attNameLb:getContentSize().height / 2)
        valueStrLb:setColor(valueColor)
        if parent then
            parent:addChild(valueStrLb)
        end
        
        posY = posY - attNameLb:getContentSize().height - 10
        num = num + 1
    end
    
    local skillIdx = 1
    local skillNum = SizeOfTable(reactorVoApi:getConfig("skillList"))
    for i = 1, skillNum do
        local k = "s"..i
        if shakeSkill[k] then
            local v = shakeSkill[k]
            local skillStr = skillIdx.."."..reactorVoApi:getSkillDesc(k, v)
            if isShowNext == true and skillIdx == 1 then
                skillStr = getlocal("reactor_shakeLvActive1", {G_LV()..nowLv}) .. "\n" .. skillStr
            end
            local skillDescLb = GetTTFLabelWrap(skillStr, G_getLS(20, 16), CCSizeMake(bgWidth - posX * 2, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            skillDescLb:setAnchorPoint(ccp(0, 1))
            skillDescLb:setPosition(posX, posY)
            if parent then
                parent:addChild(skillDescLb)
            end
            if v <= 0 then
                skillDescLb:setColor(G_PropertyColor22)
            end
            
            posY = posY - skillDescLb:getContentSize().height - 10
            skillIdx = skillIdx + 1
        end
    end
    posY = posY - 10
    return posY
end

function reactorShakeInfoSD:initContent()
    
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.contentBg:setContentSize(CCSize(self.dialogWidth - 4, self.dialogHeight - 50 - 10))
    self.contentBg:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:setPosition(self.dialogWidth / 2, self.dialogHeight - 50)
    self.bgLayer:addChild(self.contentBg)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height
    
    local tmpCfg = reactorVoApi:getConfig("resonanceList")[self.shakeType]
    local tvNum = SizeOfTable(tmpCfg)
    local cellHeight = G_getLS(50, 70)
    local contentHeight = (tvNum + 1) * cellHeight + G_VisibleSizeHeight * 2 - self:addContentHandler(nil, bgWidth, G_VisibleSizeHeight * 2)
    
    local function tvCallBack(handler, fn, idx, cel)
        if fn == "numberOfCellsInTableView" then
            return 1
        elseif fn == "tableCellSizeForIndex" then
            return CCSizeMake(bgWidth, contentHeight)
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            
            local posY = self:addContentHandler(cell, bgWidth, contentHeight)
            
            local effectTitleBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
            effectTitleBg:setAnchorPoint(ccp(0.5, 1))
            effectTitleBg:setPosition(bgWidth / 2, posY)
            cell:addChild(effectTitleBg)
            
            local lvFontLb = GetTTFLabelWrap(getlocal("reactor_fosterTarget"), G_getLS(20, 16), CCSizeMake(150, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
            lvFontLb:setAnchorPoint(ccp(0.5, 0.5))
            lvFontLb:setPosition(70, effectTitleBg:getContentSize().height / 2)
            lvFontLb:setColor(G_orangeBtnColor)
            effectTitleBg:addChild(lvFontLb)
            
            local needFontLb = GetTTFLabelWrap(getlocal("reactor_activeCondition"), G_getLS(20, 16), CCSizeMake(250, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
            needFontLb:setAnchorPoint(ccp(0.5, 0.5))
            needFontLb:setPosition(305, effectTitleBg:getContentSize().height / 2)
            needFontLb:setColor(G_orangeBtnColor)
            effectTitleBg:addChild(needFontLb)
            
            posY = effectTitleBg:getPositionY() - effectTitleBg:getContentSize().height - 10
            
            for dataIdx = 1, tvNum do
                local cellData = tmpCfg[dataIdx]
                if cellData then
                    
                    local lvLb = GetTTFLabelWrap(G_LV()..cellData.lv, G_getLS(20, 16), CCSizeMake(150, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
                    lvLb:setAnchorPoint(ccp(0.5, 0.5))
                    lvLb:setPosition(70, posY - cellHeight / 2 - (dataIdx - 1) * cellHeight)
                    cell:addChild(lvLb)
                    
                    local paramTb = {}
                    if type(cellData.param) == "table" then
                        paramTb = G_clone(cellData.param)
                        paramTb[1] = getlocal("accessory_quality_"..paramTb[1], {""})
                    else
                        table.insert(paramTb, cellData.param)
                    end
                    
                    local needLb = GetTTFLabelWrap(getlocal("reactor_shakeNeed"..self.shakeType, paramTb), G_getLS(20, 16), CCSizeMake(350, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
                    needLb:setAnchorPoint(ccp(0.5, 0.5))
                    needLb:setPosition(310, lvLb:getPositionY())
                    cell:addChild(needLb)
                end
            end
            
            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    local contentTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(bgWidth, self.contentBg:getContentSize().height - 10), nil)
    contentTv:setAnchorPoint(ccp(0, 0))
    contentTv:setPosition(0, 5)
    contentTv:setMaxDisToBottomOrTop(80)
    contentTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.contentBg:addChild(contentTv)
end
