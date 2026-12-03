-- 宝石精准转置 宝石详情弹板
acBsjzzzStoneInfoChooseDialog=smallDialog:new()

function acBsjzzzStoneInfoChooseDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogHeight=450
    nc.dialogWidth=500

    return nc
end

function acBsjzzzStoneInfoChooseDialog:init(layerNum, stoneVo, closeCallBack)
    self.layerNum = layerNum
    self.stoneVo = stoneVo
	local function nilFunc()
	end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(0,0))
    self:show()
    local function close()
        PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-5)
	self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
	dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("aw_stone_info_title"),26)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)
    titleLb:setColor(ccc3(183,247,255))

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    local selectBg =LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    selectBg:setContentSize(CCSizeMake(self.dialogWidth-4,self.dialogHeight-160))
    selectBg:ignoreAnchorPointForPosition(false)
    selectBg:setAnchorPoint(ccp(0.5,1))
    selectBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-70))
    selectBg:setOpacity(180)
    dialogBg:addChild(selectBg)

    local stoneCfg = alienWeaponStoneVoApi:getStoneCfgById(self.stoneVo.id)

    local iconSp = alienWeaponStoneVoApi:getStoneIcon(function()end,self.stoneVo,true)
    iconSp:setPosition(ccp(70+iconSp:getContentSize().width/2,self.dialogWidth/2+40))
    dialogBg:addChild(iconSp,2)

    local iconBgSp = CCSprite:createWithSpriteFrameName("alien_stone_icon_bg.png")
    iconBgSp:setPosition(iconSp:getPosition())
    dialogBg:addChild(iconBgSp,1)

    local fontSize = 23
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 20
    end

    local nameStr = alienWeaponStoneVoApi:getStoneNameStr(self.stoneVo.id)
    local nameLb = GetTTFLabelWrap(nameStr,fontSize,CCSizeMake(dialogBg:getContentSize().width/2+40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(ccp(iconSp:getPositionX()+iconSp:getContentSize().width/2+15,iconSp:getPositionY()+iconSp:getContentSize().height/2))
    nameLb:setColor(G_alienStoneColorTb[stoneCfg.color] or G_ColorWhite)
    dialogBg:addChild(nameLb)

    local fitLb = GetTTFLabelWrap(getlocal("aw_stone_equip_fit",{alienStoneCfg.others.levelLimit[stoneCfg.level]}),fontSize,CCSizeMake(dialogBg:getContentSize().width/2+40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    fitLb:setAnchorPoint(ccp(0,0))
    fitLb:setPosition(ccp(nameLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height/2+2))
    dialogBg:addChild(fitLb)

    local lineSp = CCSprite:createWithSpriteFrameName("battle_result_line.png")
    lineSp:setScale((self.dialogWidth-80)/lineSp:getContentSize().width)
    lineSp:setPosition(self.dialogWidth/2,iconSp:getPositionY()-iconSp:getContentSize().height/2-30)
    dialogBg:addChild(lineSp)

    local effectLb = GetTTFLabelWrap(getlocal("aw_stone_wash_effect_1")..alienWeaponStoneVoApi:getStoneEffectById(self.stoneVo.id),fontSize,CCSizeMake(dialogBg:getContentSize().width/2-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    effectLb:setAnchorPoint(ccp(0.5,0.5))
    effectLb:setPosition(ccp(self.dialogWidth/2,lineSp:getPositionY()-55))
    dialogBg:addChild(effectLb)

    if self.stoneVo.tid then

        effectLb:setPositionX(self.dialogWidth/4)

        local skillStr,color = alienWeaponStoneVoApi:getStoneSkillById(self.stoneVo.tid)
        local skillLb = GetTTFLabelWrap(getlocal("aw_stone_wash_effect_2")..skillStr,fontSize,CCSizeMake(dialogBg:getContentSize().width/2-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        skillLb:setAnchorPoint(ccp(0.5,0.5))
        skillLb:setPosition(ccp(self.dialogWidth*3/4,effectLb:getPositionY()))
        dialogBg:addChild(skillLb)

        color = G_AccessoryColorTb[color] or G_ColorWhite
        skillLb:setColor(color)
    end

    local function operateHandler()
        if closeCallBack then
            closeCallBack()
        end
        close()
    end
    local btnStr = getlocal("dailyAnswer_tab1_btn")
    local picName = "ac_common_btn15.png"
    local picNameDown = "ac_common_btn16.png"
    local operateItem = GetButtonItem(picName,picNameDown,picNameDown,operateHandler,nil,btnStr,25)
    operateItem:setPosition(ccp(self.dialogWidth/2,45))

    local btnMenu = CCMenu:createWithItem(operateItem)
    btnMenu:setPosition(ccp(0,0))
    btnMenu:setTouchPriority(-(layerNum-1)*20-5)
    dialogBg:addChild(btnMenu)

    return self.dialogLayer
end

function acBsjzzzStoneSelectDialog:dispose()
    self.stoneVo = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end


