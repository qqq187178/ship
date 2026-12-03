-- 配件反应堆 共振效果
reactorShakeDialog = commonDialog:new()

function reactorShakeDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
    return nc
end

function reactorShakeDialog:dispose()
    
    G_displayAllCommonDialog()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self = nil
    
    spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
end

function reactorShakeDialog:initTableView()
    
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    
    self.panelLineBg:setVisible(false)
    
    self:initAllEffectContent()
    
    self:initTabContent()
    
end

function reactorShakeDialog:initAllEffectContent()
    
    if self.attContentBg ~= nil then
        self.attContentBg:removeFromParentAndCleanup(true)
        self.attContentBg = nil
    end
    
    self.attContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    self.attContentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, 450))
    self.attContentBg:setAnchorPoint(ccp(0.5, 1))
    self.attContentBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 85)
    self.attContentBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.attContentBg:setOpacity(0)
    self.bgLayer:addChild(self.attContentBg)
    
    local function addContentHandler(parent, bgWidth, bgHeight)
        
        local effectTitleBg1 = CCSprite:createWithSpriteFrameName("reactor_headerBg.png")
        effectTitleBg1:setAnchorPoint(ccp(0.5, 1))
        effectTitleBg1:setPosition(bgWidth / 2, bgHeight - 5)
        if parent then
            parent:addChild(effectTitleBg1)
        end
        
        local effectTitleLb1 = GetTTFLabelWrap(getlocal("reactor_shakeAttAll"), G_getLS(22, 18), CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        effectTitleLb1:setAnchorPoint(ccp(0.5, 0.5))
        effectTitleLb1:setPosition(getCenterPoint(effectTitleBg1))
        effectTitleBg1:addChild(effectTitleLb1)
        
        local attList = reactorVoApi:getAllShakeAtt()
        local attKeyList = superEquipVoApi:getEquipAttUpForShow(attList)
        local posX = G_getLS(50, 30)
        local posY = effectTitleBg1:getPositionY() - effectTitleBg1:getContentSize().height - 10
        local numIdx = 1
        for k, v in pairs(attKeyList) do
            local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]), G_getLS(20, 16), CCSizeMake(G_getLS(70, 120), 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            attNameLb:setAnchorPoint(ccp(0, 1))
            attNameLb:setPosition(posX + ((numIdx - 1) % 2) * bgWidth / 2, posY)
            attNameLb:setColor(G_subTitleColor)
            if parent then
                parent:addChild(attNameLb)
            end
            
            local valueStrLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1], v[2], nil, nil, 6), G_getLS(18, 16))
            valueStrLb:setAnchorPoint(ccp(0, 0.5))
            valueStrLb:setPosition(attNameLb:getPositionX() + attNameLb:getContentSize().width + 5, attNameLb:getPositionY() - attNameLb:getContentSize().height / 2)
            if parent then
                parent:addChild(valueStrLb)
            end
            
            if numIdx % 2 == 0 then
                posY = posY - attNameLb:getContentSize().height - 10
            end
            numIdx = numIdx + 1
        end
        
        local effectTitleBg2 = CCSprite:createWithSpriteFrameName("reactor_headerBg.png")
        effectTitleBg2:setAnchorPoint(ccp(0.5, 1))
        effectTitleBg2:setPosition(bgWidth / 2, posY)
        if parent then
            parent:addChild(effectTitleBg2)
        end
        
        local effectTitleLb2 = GetTTFLabelWrap(getlocal("reactor_shakeEffectAll"), G_getLS(22, 18), CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        effectTitleLb2:setAnchorPoint(ccp(0.5, 0.5))
        effectTitleLb2:setPosition(getCenterPoint(effectTitleBg2))
        effectTitleBg2:addChild(effectTitleLb2)
        
        local shakeEffect, shakeSkill = reactorVoApi:getAllShakeEffect()
        local effectKeyList = superEquipVoApi:getEquipAttUpForShow(shakeEffect)
        posY = effectTitleBg2:getPositionY() - effectTitleBg2:getContentSize().height - 10
        
        if SizeOfTable(shakeEffect) == 0 and SizeOfTable(shakeSkill) == 0 then
            
            posY = posY - 50
            
            local noPromptLb = GetTTFLabelWrap(getlocal("reactor_shakeEffectNo"), G_getLS(G_t4, 16), CCSizeMake(bgWidth - 50, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
            noPromptLb:setAnchorPoint(ccp(0.5, 0.5))
            noPromptLb:setPosition(bgWidth / 2, posY)
            if parent then
                parent:addChild(noPromptLb)
            end
            
            posY = posY - 60
        else
            local numIdx = 1
            for k, v in pairs(effectKeyList) do
                local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]), G_getLS(20, 16), CCSizeMake(G_getLS(70, 120), 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                attNameLb:setAnchorPoint(ccp(0, 1))
                attNameLb:setPosition(posX + ((numIdx - 1) % 2) * bgWidth / 2, posY)
                attNameLb:setColor(G_subTitleColor)
                if parent then
                    parent:addChild(attNameLb)
                end
                
                local valueStrLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1], v[2]), G_getLS(18, 16))
                valueStrLb:setAnchorPoint(ccp(0, 0.5))
                valueStrLb:setPosition(attNameLb:getPositionX() + attNameLb:getContentSize().width + 5, attNameLb:getPositionY() - attNameLb:getContentSize().height / 2)
                if parent then
                    parent:addChild(valueStrLb)
                end
                
                if numIdx % 2 == 0 then
                    posY = posY - attNameLb:getContentSize().height - 10
                end
                numIdx = numIdx + 1
            end
            
            posY = effectTitleBg2:getPositionY() - effectTitleBg2:getContentSize().height - 10 - 22 - 10
            
            local skillIdx = 1
            local skillNum = SizeOfTable(reactorVoApi:getConfig("skillList"))
            for i = 1, skillNum do
                local k = "s"..i
                if shakeSkill[k] then
                    local v = shakeSkill[k]
                    local skillDescLb = GetTTFLabelWrap(skillIdx.."."..reactorVoApi:getSkillDesc(k, v), G_getLS(20, 16), CCSizeMake(bgWidth - posX * 2, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                    skillDescLb:setAnchorPoint(ccp(0, 1))
                    skillDescLb:setPosition(posX, posY)
                    if parent then
                        parent:addChild(skillDescLb)
                    end
                    
                    skillIdx = skillIdx + 1
                    posY = posY - skillDescLb:getContentSize().height - 10
                end
            end
        end
        
        return posY
    end
    
    local bgWidth = self.attContentBg:getContentSize().width
    local bgHeight = self.attContentBg:getContentSize().height
    
    local tmpSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    tmpSp:setContentSize(CCSizeMake(bgWidth, G_VisibleSizeHeight * 2))
    local tvHeight = tmpSp:getContentSize().height - addContentHandler(tmpSp, tmpSp:getContentSize().width, tmpSp:getContentSize().height)
    local function tvCallBack(handler, fn, idx, cel)
        if fn == "numberOfCellsInTableView" then
            return 1
        elseif fn == "tableCellSizeForIndex" then
            return CCSizeMake(bgWidth, tvHeight)
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            
            addContentHandler(cell, bgWidth, tvHeight)
            
            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    local contentTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(bgWidth, bgHeight), nil)
    contentTv:setAnchorPoint(ccp(0, 0))
    contentTv:setPosition(0, 0)
    contentTv:setMaxDisToBottomOrTop(80)
    contentTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.attContentBg:addChild(contentTv)
    
end

function reactorShakeDialog:initTabContent()
    
    if self.shakeContentBg ~= nil then
        self.shakeContentBg:removeFromParentAndCleanup(true)
        self.shakeContentBg = nil
    end
    
    local bgWidth = G_VisibleSizeWidth - 25
    local bgHeight = G_VisibleSizeHeight - 85 - 450
    
    self.shakeContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    self.shakeContentBg:setContentSize(CCSizeMake(bgWidth, bgHeight))
    self.shakeContentBg:setAnchorPoint(ccp(0.5, 1))
    self.shakeContentBg:setPosition(G_VisibleSizeWidth / 2, bgHeight)
    self.shakeContentBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    -- self.shakeContentBg:setOpacity(0)
    self.bgLayer:addChild(self.shakeContentBg)
    
    local btnMenu = CCMenu:create()
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    btnMenu:setPosition(0, 0)
    self.shakeContentBg:addChild(btnMenu, 3)
    
    local function initLayerContent(layer, tabIdx)
        
        local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("reactor_shakeBg.png", CCRect(24, 24, 2, 2), function()end)
        contentBg:setContentSize(layer:getContentSize())
        contentBg:setAnchorPoint(ccp(0.5, 0.5))
        contentBg:setPosition(getCenterPoint(layer))
        layer:addChild(contentBg)
        
        local titleBg = CCSprite:createWithSpriteFrameName("reactor_shakeTitle"..tabIdx..".png")
        titleBg:setAnchorPoint(ccp(0.5, 1))
        titleBg:setPosition(contentBg:getContentSize().width / 2, contentBg:getContentSize().height)
        contentBg:addChild(titleBg)
        
        local titleLb = GetTTFLabelWrap(getlocal("reactor_shakeTitle"..tabIdx, {(tabIdx == 1) and reactorVoApi:getAccessoryPower() or reactorVoApi:getSuccinctPower()}), G_getLS(24, 20), CCSizeMake(tabIdx == 2 and 170 or (bgWidth - 100), 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        titleLb:setAnchorPoint(ccp(0, 0.5))
        titleLb:setPosition(tabIdx == 2 and 20 or 75, titleBg:getContentSize().height / 2)
        titleBg:addChild(titleLb)
        
        if tabIdx == 2 then -- 显示红橙紫品质的配件数量
            local tmpPosX = titleLb:getPositionX() + titleLb:getContentSize().width
            for k = accessoryVoApi:getMaxQuality(), 3, -1 do
                
                local iconSp = CCSprite:createWithSpriteFrameName("reactor_accIcon"..k..".png")
                iconSp:setAnchorPoint(ccp(0, 0.5))
                iconSp:setPosition(tmpPosX, titleLb:getPositionY())
                titleBg:addChild(iconSp)
                
                local numLb = GetTTFLabel(accessoryVoApi:getQualityNums(k), G_getLS(20, 16))
                numLb:setAnchorPoint(ccp(0, 0.5))
                numLb:setPosition(iconSp:getPositionX() + iconSp:getContentSize().width + 5, iconSp:getPositionY())
                titleBg:addChild(numLb)

                tmpPosX = numLb:getPositionX() + numLb:getContentSize().width + 30
            end
        end
        
        local function showInfoHandler()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            reactorVoApi:showShakeInfoSmallDialog(self.layerNum + 1, self, tabIdx)
        end
        
        local infoItem = GetButtonItem("new_info_btn.png", "new_info_btn_down.png", "new_info_btn_down.png", showInfoHandler)
        infoItem:setAnchorPoint(ccp(1, 0.5))
        infoItem:setPosition(titleBg:getContentSize().width - 10, titleBg:getContentSize().height / 2)

        local function operateHandler(tag)
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if self.parent and self.parent.close then
                self.parent:close()
            end
            self:close()
            accessoryVoApi:showAccessoryDialog(sceneGame, self.layerNum - 1)
        end
        
        local gotoItem = GetButtonItem("eliteShip_goldBtn.png", "eliteShip_goldBtnDown.png", "eliteShip_goldBtnDown.png", operateHandler, nil, getlocal("reactor_goToAccessory"), G_getLS(20, 16))
        gotoItem:setAnchorPoint(ccp(1, 1))
        gotoItem:setPosition(titleBg:getContentSize().width - 10, -10)
        
        local btnMenu = CCMenu:createWithItem(gotoItem)
        btnMenu:addChild(infoItem)
        btnMenu:setPosition(0, 0)
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        titleBg:addChild(btnMenu)
        
        local function addContentHandler(parent, bgWidth, bgHeight)
            
            local posX = 20
            local posY = bgHeight - 5
            
            for k = 1, 3 do
                local subTitleBg1 = CCSprite:createWithSpriteFrameName("reactor_shakeTitleBg.png")
                subTitleBg1:setAnchorPoint(ccp(0, 1))
                subTitleBg1:setPosition(5, posY)
                if parent then
                    parent:addChild(subTitleBg1)
                end
                
                local subTitleLb1 = GetTTFLabelWrap(getlocal("reactor_shake"..tabIdx), G_getLS(22, 18), CCSizeMake(subTitleBg1:getContentSize().width, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
                subTitleLb1:setAnchorPoint(ccp(0, 0.5))
                subTitleLb1:setPosition(10, subTitleBg1:getContentSize().height / 2)
                subTitleBg1:addChild(subTitleLb1)
                
                posY = posY - subTitleBg1:getContentSize().height - 10
                
                local nowLv, lvLimit = reactorVoApi:getShakeLv(tabIdx)
                local maxLevel = reactorVoApi:getShakeMaxLv(tabIdx)
                if k == 1 then -- 共振等级
                    posY = posY - 10
                    
                    local nowLvLb = GetTTFLabel(getlocal("reactor_shakeActiveLv", {G_LV()..nowLv}), G_getLS(20, 16))
                    nowLvLb:setAnchorPoint(ccp(0, 1))
                    nowLvLb:setPosition(posX, posY)
                    if parent then
                        parent:addChild(nowLvLb)
                    end
                    
                    posY = posY - nowLvLb:getContentSize().height - 10
                    
                    if nowLv < maxLevel then
                        local nextLvLb = GetTTFLabel(getlocal("ac_zjdz_lab5", {nowLv + 1}), G_getLS(20, 16))
                        nextLvLb:setAnchorPoint(ccp(0, 0.5))
                        nextLvLb:setPosition(nowLvLb:getPositionX() + nowLvLb:getContentSize().width + 10, nowLvLb:getPositionY() - nowLvLb:getContentSize().height / 2)
                        nextLvLb:setColor(G_PropertyColor18)
                        if parent then
                            parent:addChild(nextLvLb)
                        end
                    else
                        local maxLvLb = GetTTFLabel(getlocal("donatePointMax"), G_getLS(20, 16))
                        maxLvLb:setAnchorPoint(ccp(0, 0.5))
                        maxLvLb:setPosition(nowLvLb:getPositionX() + nowLvLb:getContentSize().width + 10, nowLvLb:getPositionY() - nowLvLb:getContentSize().height / 2)
                        maxLvLb:setColor(G_PropertyColor18)
                        if parent then
                            parent:addChild(maxLvLb)
                        end

                        nowLvLb:setColor(G_PropertyColor18)
                    end
                    
                    posY = posY - 10

                    local lvLimitLb = GetTTFLabel(getlocal("reactor_shakeLvLimit", {G_LV()..lvLimit}), G_getLS(20, 16))
                    lvLimitLb:setAnchorPoint(ccp(0, 1))
                    lvLimitLb:setPosition(nowLvLb:getPositionX(), posY)
                    if parent then
                        parent:addChild(lvLimitLb)
                    end
                    
                    posY = posY - lvLimitLb:getContentSize().height - 10
                    
                elseif k == 2 then -- 共振属性
                    
                    posY = posY - 10
                    
                    local attListNow = reactorVoApi:getShakeAtt(tabIdx, nowLv)
                    
                    if SizeOfTable(attListNow) == 0 then
                        
                        posY = posY - 20
                        
                        local noPromptLb = GetTTFLabelWrap(getlocal("reactor_shakeEffectNo"), G_getLS(20, 16), CCSizeMake(bgWidth - 50, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
                        noPromptLb:setAnchorPoint(ccp(0, 0.5))
                        noPromptLb:setPosition(posX, posY)
                        noPromptLb:setColor(G_subTitleColor)
                        if parent then
                            parent:addChild(noPromptLb)
                        end
                        
                        posY = posY - 30
                    else
                        local attListNext = nowLv < maxLevel and reactorVoApi:getShakeAtt(tabIdx, nowLv + 1) or nil
                        local attKeyList = superEquipVoApi:getEquipAttUpForShow(attListNow)
                        local numIdx = 1
                        for k, v in pairs(attKeyList) do
                            local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]), G_getLS(20, 16), CCSizeMake(G_getLS(70, 120), 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                            attNameLb:setAnchorPoint(ccp(0, 1))
                            attNameLb:setPosition(posX + ((numIdx - 1) % 2) * bgWidth / 2, posY)
                            attNameLb:setColor(G_subTitleColor)
                            if parent then
                                parent:addChild(attNameLb)
                            end
                            
                            local valueStrLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1], v[2], nil, nil, 6), G_getLS(18, 16))
                            valueStrLb:setAnchorPoint(ccp(0, 0.5))
                            valueStrLb:setPosition(attNameLb:getPositionX() + attNameLb:getContentSize().width + 5, attNameLb:getPositionY() - attNameLb:getContentSize().height / 2)
                            if parent then
                                parent:addChild(valueStrLb)
                            end
                            
                            if attListNext and attListNext[v[1]] then
                                local nextValueStrLb = GetTTFLabel("("..redEquipVoApi:getEffectValueStr(v[1], attListNext[v[1]], nil, nil, 6) .. ")", G_getLS(18, 16))
                                nextValueStrLb:setAnchorPoint(ccp(0, 0.5))
                                nextValueStrLb:setPosition(valueStrLb:getPositionX() + valueStrLb:getContentSize().width + 5, valueStrLb:getPositionY())
                                nextValueStrLb:setColor(G_PropertyColor18)
                                if parent then
                                    parent:addChild(nextValueStrLb)
                                end
                            end
                            
                            if numIdx % 2 == 0 and k ~= #attKeyList then
                                posY = posY - attNameLb:getContentSize().height - 10
                            end
                            numIdx = numIdx + 1
                        end
                        
                        posY = posY - 22 - 10
                    end
                    
                    posY = posY - 10
                    
                elseif k == 3 then -- 共振效果
                    
                    posY = posY - 10

                    local shakeEffect, shakeSkill, shakeEffectUnlock = reactorVoApi:getShakeEffect(tabIdx, nowLv, true)
                    local effectKeyList = superEquipVoApi:getEquipAttUpForShow(shakeEffect)
                    for k, v in pairs(effectKeyList) do
                        local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]), G_getLS(20, 16), CCSizeMake(G_getLS(70, 120), 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                        attNameLb:setAnchorPoint(ccp(0, 1))
                        attNameLb:setPosition(posX, posY)
                        attNameLb:setColor(G_subTitleColor)
                        if parent then
                            parent:addChild(attNameLb)
                        end
                        
                        local valueStr = redEquipVoApi:getEffectValueStr(v[1], v[2])
                        local valueColor = G_ColorWhite
                        if v[2] <= 0 and shakeEffectUnlock and shakeEffectUnlock[v[1]] then
                            local tmpData = shakeEffectUnlock[v[1]]
                            valueColor = G_PropertyColor22
                            valueStr = redEquipVoApi:getEffectValueStr(v[1], tmpData[1]) .. "  " .. getlocal("ac_zjdz_lab5", {getlocal("reactor_shakeLvActive", {G_LV()..tmpData[2]})})
                        end
                        local valueStrLb = GetTTFLabel(valueStr, G_getLS(18, 16))
                        valueStrLb:setAnchorPoint(ccp(0, 0.5))
                        valueStrLb:setPosition(attNameLb:getPositionX() + attNameLb:getContentSize().width + 5, attNameLb:getPositionY() - attNameLb:getContentSize().height / 2)
                        valueStrLb:setColor(valueColor)
                        if parent then
                            parent:addChild(valueStrLb)
                        end
                        
                        posY = posY - attNameLb:getContentSize().height - 10
                    end
                    
                    local skillIdx = 1
                    local skillNum = SizeOfTable(reactorVoApi:getConfig("skillList"))
                    for i = 1, skillNum do
                        local k = "s"..i
                        if shakeSkill[k] then
                            local v = shakeSkill[k]
                            local skillDescLb = GetTTFLabelWrap(skillIdx.."."..reactorVoApi:getSkillDesc(k, v), G_getLS(20, 16), CCSizeMake(bgWidth - posX * 2, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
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
                end
            end
            return posY
        end
        
        local tmpSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
        tmpSp:setContentSize(CCSizeMake(contentBg:getContentSize().width, G_VisibleSizeHeight * 2))
        local tvHeight = tmpSp:getContentSize().height - addContentHandler(tmpSp, tmpSp:getContentSize().width, tmpSp:getContentSize().height)
        local function tvCallBack(handler, fn, idx, cel)
            if fn == "numberOfCellsInTableView" then
                return 1
            elseif fn == "tableCellSizeForIndex" then
                return CCSizeMake(bgWidth, tvHeight)
            elseif fn == "tableCellAtIndex" then
                local cell = CCTableViewCell:new()
                cell:autorelease()
                
                addContentHandler(cell, bgWidth, tvHeight)
                
                return cell
            elseif fn == "ccTouchBegan" then
                return true
            elseif fn == "ccTouchMoved" then
            elseif fn == "ccTouchEnded" then
            end
        end
        local hd = LuaEventHandler:createHandler(tvCallBack)
        local contentTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(contentBg:getContentSize().width, titleBg:getPositionY() - titleBg:getContentSize().height), nil)
        contentTv:setAnchorPoint(ccp(0, 0))
        contentTv:setPosition(0, 0)
        contentTv:setMaxDisToBottomOrTop(80)
        contentTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
        contentBg:addChild(contentTv)
    end
    
    local layerTb = {}
    local tabItemTb = {}
    local selectTabIdx = 0
    local function clickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        for k, v in pairs(tabItemTb) do
            if v:getTag() == tag then
                v:setEnabled(false)
                selectTabIdx = tag
                local tabBtnLabel = tolua.cast(v:getChildByTag(31), "CCLabelTTF")
                tabBtnLabel:setColor(G_tabTitleColorSelected)
            else
                v:setEnabled(true)
                local tabBtnLabel = tolua.cast(v:getChildByTag(31), "CCLabelTTF")
                tabBtnLabel:setColor(G_tabTitleColorUnselected)
            end
            
            for kk, vv in pairs(layerTb) do
                if kk == tag then
                    vv:setVisible(true)
                else
                    vv:setVisible(false)
                end
            end
        end
    end
    local picName, picNameDown = "reactor_tabBtn1.png", "reactor_tabBtn2.png"
    local posXTb = G_getIconSequencePosx(2, bgWidth / 3, bgWidth / 2, 3)
    for k = 1, 3 do
        local tabItem = CCMenuItemImage:create(picName, picNameDown, picNameDown)
        tabItem:setAnchorPoint(ccp(0.5, 0))
        tabItem:setPosition(posXTb[k], G_is5x(40, 15))
        tabItem:registerScriptTapHandler(clickTab)
        btnMenu:addChild(tabItem)
        tabItem:setTag(k)
        tabItemTb[k] = tabItem
        
        local lb = GetTTFLabelWrap(getlocal("reactor_shake"..k), G_getLS(22, 18), CCSizeMake(tabItem:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        lb:setPosition(getCenterPoint(tabItem))
        tabItem:addChild(lb, 1)
        lb:setTag(31)
        
        local layer = CCLayer:create()
        layer:setContentSize(CCSizeMake(bgWidth, bgHeight - (tabItem:getPositionY() + tabItem:getContentSize().height)))
        layer:setAnchorPoint(ccp(0, 0))
        layer:setPosition(0, tabItem:getPositionY() + tabItem:getContentSize().height - 6)
        self.shakeContentBg:addChild(layer, 2)
        table.insert(layerTb, layer)
        
        initLayerContent(layer, k)
    end
    
    clickTab(1)
    
end

function reactorShakeDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function reactorShakeDialog:tick()
    
end
