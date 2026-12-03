-- 解锁新的精锐技能小面板
eliteShipSkillUnlockSD = smallDialog:new()
function eliteShipSkillUnlockSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 380
    nc.dialogHeight = 250

    return nc
end

function eliteShipSkillUnlockSD:init(layerNum,skillKey)

    self.layerNum = layerNum
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png", CCRect(168, 86, 10, 10), function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer = dialogBg
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local skillNameLb = GetTTFLabelWrap(getlocal("eliteShip_prompt9",{eliteShipVoApi:getSkillNameStr(skillKey)}),G_getLS(22,18),CCSizeMake(self.dialogWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    skillNameLb:setAnchorPoint(ccp(0.5,1))
    skillNameLb:setPosition(self.dialogWidth/2,self.dialogHeight-25)
    skillNameLb:setColor(G_subTitleColor)
    dialogBg:addChild(skillNameLb)

    local skillIconSp = CCSprite:createWithSpriteFrameName(eliteShipVoApi:getSkillIconPic(skillKey))
    skillIconSp:setAnchorPoint(ccp(0.5,1))
    skillIconSp:setPosition(skillNameLb:getPositionX(),skillNameLb:getPositionY()-skillNameLb:getContentSize().height-15)
    dialogBg:addChild(skillIconSp)

    local promptLb = GetTTFLabelWrap(getlocal("eliteShip_prompt7"),G_getLS(20,16),CCSizeMake(self.dialogWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    promptLb:setAnchorPoint(ccp(0.5,1))
    promptLb:setPosition(skillIconSp:getPositionX(),skillIconSp:getPositionY()-skillIconSp:getContentSize().height-15)
    dialogBg:addChild(promptLb)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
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

function eliteShipSkillUnlockSD:dispose()
    
    self.bgLayer = nil
    self = nil

end
