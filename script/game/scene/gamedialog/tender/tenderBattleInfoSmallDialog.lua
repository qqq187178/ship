-- 超时空补给舰 战斗界面补给品信息小面板
tenderBattleInfoSmallDialog=smallDialog:new()
function tenderBattleInfoSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function tenderBattleInfoSmallDialog:init(layerNum,propData,closeCallBack)
    local tenderPropCfg = tenderVoApi:getPropCfg(propData.key)
    if tenderPropCfg==nil then
        print("propData is nil",propData.key)
        do return end
    end

    self.layerNum=layerNum
    self.parent = parent
    
    local dialogBg = LuaCCSprite:createWithSpriteFrameName("tender_battle_bg_"..propData.index..".png",function()end)
    -- dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(ccp(self.dialogLayer:getContentSize().width/2,self.dialogLayer:getContentSize().height*3/4))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local bgWidth = dialogBg:getContentSize().width
    local bgHeight = dialogBg:getContentSize().height

    if propData.index==1 then
        local iconSp = CCSprite:createWithSpriteFrameName(tenderPropCfg.icon)
        iconSp:setAnchorPoint(ccp(1,0.5))
        iconSp:setPosition(bgWidth-20,bgHeight/2)
        dialogBg:addChild(iconSp,2)

        local iconBgSp = CCSprite:createWithSpriteFrameName("blueBg.png")
        iconBgSp:setPosition(iconSp:getPositionX()-iconSp:getContentSize().width/2,iconSp:getPositionY())
        dialogBg:addChild(iconBgSp,1)

        local nameLb = GetTTFLabelWrap(getlocal(tenderPropCfg.name),G_t11,CCSizeMake(bgWidth-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,0.5))
        nameLb:setPosition(20,iconSp:getPositionY()+iconSp:getContentSize().height/2)
        nameLb:setColor(G_tenderPropColor[tenderPropCfg.color] or G_ColorWhite)
        dialogBg:addChild(nameLb)

        local strengthLb = GetTTFLabelWrap(getlocal("alliance_boss_degree",{FormatNumber(propData.strength)}),20,CCSizeMake(bgWidth-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        strengthLb:setAnchorPoint(ccp(0,0.5))
        strengthLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY())
        dialogBg:addChild(strengthLb)

        local skillNameStr = tenderVoApi:getSkillNameAndDesc(propData.skill)
        local skillLb = GetTTFLabelWrap(getlocal("superEquip_emailSkill",{skillNameStr}),20,CCSizeMake(bgWidth-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        skillLb:setAnchorPoint(ccp(0,0.5))
        skillLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height/2)
        dialogBg:addChild(skillLb)
    else
        local iconSp = CCSprite:createWithSpriteFrameName(tenderPropCfg.icon)
        iconSp:setAnchorPoint(ccp(0,0.5))
        iconSp:setPosition(20,bgHeight/2)
        dialogBg:addChild(iconSp,2)

        local iconBgSp = CCSprite:createWithSpriteFrameName(tenderPropCfg.iconbg)
        iconBgSp:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width/2,iconSp:getPositionY())
        dialogBg:addChild(iconBgSp,1)

        local nameLb = GetTTFLabelWrap(getlocal(tenderPropCfg.name),G_t11,CCSizeMake(bgWidth-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,0.5))
        nameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+10,iconSp:getPositionY()+iconSp:getContentSize().height/2)
        nameLb:setColor(G_tenderPropColor[tenderPropCfg.color] or G_ColorWhite)
        dialogBg:addChild(nameLb)

        local strengthLb = GetTTFLabelWrap(getlocal("alliance_boss_degree",{FormatNumber(propData.strength)}),20,CCSizeMake(bgWidth-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        strengthLb:setAnchorPoint(ccp(0,0.5))
        strengthLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY())
        dialogBg:addChild(strengthLb)

        local skillNameStr = tenderVoApi:getSkillNameAndDesc(propData.skill)
        local skillLb = GetTTFLabelWrap(getlocal("superEquip_emailSkill",{skillNameStr}),20,CCSizeMake(bgWidth-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        skillLb:setAnchorPoint(ccp(0,0.5))
        skillLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height/2)
        dialogBg:addChild(skillLb)
    end
    local function close( ... )
        self:close()
        if closeCallBack then
            closeCallBack()
        end
    end
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    return self.dialogLayer
end

function tenderBattleInfoSmallDialog:dispose()
    self = nil
end




