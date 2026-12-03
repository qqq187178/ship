-- 平台战 展示入场券
platWarDisplayTicketSD = smallDialog:new()
function platWarDisplayTicketSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 500
    nc.dialogHeight = 500
    
    spriteController:addPlist("public/platWar/platWarActionImage3.plist")
    spriteController:addTexture("public/platWar/platWarActionImage3.pvr.ccz")
    return nc
end

function platWarDisplayTicketSD:init(layerNum, parent)
    
    self.layerNum = layerNum
    self.parent = parent
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("blueBg.png", CCRect(45, 45, 5, 5), function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    dialogBg:setOpacity(0)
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
    
    local spList = {}
    
    local labelSp = CCSprite:createWithSpriteFrameName("platWar_action_label.png")
    labelSp:setAnchorPoint(ccp(0.5, 1))
    labelSp:setPosition(self.dialogWidth / 2, self.dialogHeight-70)
    labelSp:setOpacity(0)
    dialogBg:addChild(labelSp, 10)
    table.insert(spList, labelSp)
    
    local descLb = GetTTFLabelWrap(getlocal("platWar_ticket_desc"), G_getLS(22, 16), CCSizeMake(self.dialogWidth - 60, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom, "Helvetica-Bold")
    descLb:setAnchorPoint(ccp(0.5, 0))
    descLb:setPosition(self.dialogWidth / 2, 115)
    descLb:setOpacity(0)
    dialogBg:addChild(descLb, 10)
    table.insert(spList, descLb)
    
    local okItem = GetButtonItem("ac_common_btn3.png", "ac_common_btn4.png", "ac_common_btn4.png", close, nil, getlocal("confirm"), G_getLS(22, 16))
    okItem:setAnchorPoint(ccp(0.5, 1))
    okItem:setPosition(self.dialogWidth / 2, 0)
    okItem:setOpacity(0)
    table.insert(spList, okItem)
    
    local btnMenu = CCMenu:createWithItem(okItem)
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    btnMenu:setPosition(ccp(0, 0))
    dialogBg:addChild(btnMenu, 10)
    
    local actionSpList = {}
    for k = 0, 6 do
        
        local actionSp = CCSprite:createWithSpriteFrameName("platWar_action_sp"..k..".png")
        actionSp:setPosition(self.dialogWidth / 2, self.dialogHeight / 2)
        actionSp:setScale(0)
        dialogBg:addChild(actionSp, 10 - k)
        table.insert(actionSpList, actionSp)
        
        if k == 0 or k == 2 then
            G_setBlendFunc(actionSp, GL_SRC_ALPHA, GL_ONE)
        end
    end
    
    for k, v in pairs(actionSpList) do
        local time1 = 0.13
        if k == 1 then
            time1 = 0.1
        elseif k == 2 then
            time1 = 0
        end
        local delay1 = CCDelayTime:create(time1)
        
        if k == 1 then
            local scale1 = CCScaleTo:create(0.17, 4.5, 4.5)
            local scale2 = CCScaleTo:create(0.27, 0, 0)
            local seq = G_getActionSequence({delay1, scale1, scale2})
            v:runAction(seq)
        elseif k == 2 then
            local scale1 = CCScaleTo:create(0.3, 3, 3)
            local scale2 = CCScaleTo:create(0.3, 1, 1)
            local seq = G_getActionSequence({delay1, scale1, scale2})
            v:runAction(seq)
        elseif k == 3 then
            local scale1 = CCScaleTo:create(0.33, 3.5, 3.5)
            local scale2 = CCScaleTo:create(0.3, 1, 1)
            local seq1 = G_getActionSequence({delay1, scale1, scale2})
            local fade1 = CCFadeTo:create(0.5,100)
            local fade2 = CCFadeTo:create(0.5,0)
            local seq2 = G_getActionSequence({CCDelayTime:create(time1), fade1, fade2})
            local spawn1 = G_getActionSpawn({seq1, seq2})
            v:runAction(spawn1)
        elseif k == 4 then
            local scale1 = CCScaleTo:create(0.33, 3.5, 3.5)
            local scale2 = CCScaleTo:create(0.3, 1, 1)
            local seq = G_getActionSequence({delay1, scale1, scale2})
            v:runAction(seq)
        elseif k == 5 then
            local scale1 = CCScaleTo:create(0.2, 1.5, 1.5)
            local scale2 = CCScaleTo:create(0.33, 1, 1)
            local seq = G_getActionSequence({delay1, scale1, scale2})
            v:runAction(seq)
            local rotate1 = CCRotateBy:create(6, -90)
            local rotateForever = CCRepeatForever:create(rotate1)
            v:runAction(rotateForever)
        elseif k == 6 then
            local scale1 = CCScaleTo:create(0.27, 1.5, 1.5)
            local scale2 = CCScaleTo:create(0.33, 1, 1)
            local seq = G_getActionSequence({delay1, scale1, scale2})
            v:runAction(seq)
            local rotate1 = CCRotateBy:create(6, 90)
            local rotateForever = CCRepeatForever:create(rotate1)
            v:runAction(rotateForever)
        elseif k == 7 then
            local scale1 = CCScaleTo:create(0.2, 1, 0.1)
            local scale2 = CCScaleTo:create(0.2, 1, 1)
            local seq = G_getActionSequence({scale1, scale2})
            v:runAction(seq)
        end
    end
    
    for k, v in pairs(spList) do
        local acDelayTime = CCDelayTime:create(0.43)
        local fadeIn = CCFadeIn:create(0.2)
        local seq = G_getActionSequence({acDelayTime, fadeIn})
        v:runAction(seq)
    end
    
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(5, 5, 1, 1), close)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    touchDialogBg:setOpacity(200)
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
end

function platWarDisplayTicketSD:dispose()
    self = nil
    
    spriteController:removePlist("public/platWar/platWarActionImage3.plist")
    spriteController:removeTexture("public/platWar/platWarActionImage3.pvr.ccz")
end
