
-- 异能塔 当前buff加成
alienTowerBuffInfoSD=smallDialog:new()
function alienTowerBuffInfoSD:new(armsId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 0

    return nc
end

function alienTowerBuffInfoSD:init(layerNum,parent)

    self.layerNum=layerNum

    local buffList = alienArmsVoApi:getAllBuffList()
    local buffNum = SizeOfTable(buffList)
    local cellNum = math.ceil(buffNum/2)
    if cellNum<2 then
        cellNum = 2
    end
    local cellHeight = 90
    self.dialogHeight = 55 + cellHeight*cellNum + 60 + 20
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268,50,1,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()

    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width-8,self.dialogHeight-closeBtnItem:getContentSize().height-8))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("alienTower_allBuff"),G_t4)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local leftStarLb  = GetTTFLabel(getlocal("killRace_shop_buy_permit",{FormatNumber(alienArmsVoApi:getStarNum())}),G_t5)
    leftStarLb:setAnchorPoint(ccp(0,1))
    leftStarLb:setPosition(20,self.dialogHeight-60)
    dialogBg:addChild(leftStarLb)

    local leftStarSp = CCSprite:createWithSpriteFrameName("alienArms_star.png")
    leftStarSp:setAnchorPoint(ccp(0,0.5))
    leftStarSp:setPosition(leftStarLb:getPositionX()+leftStarLb:getContentSize().width+8,leftStarLb:getPositionY()-leftStarLb:getContentSize().height/2)
    dialogBg:addChild(leftStarSp)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-55-60))
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setPosition(ccp(self.dialogWidth/2,20))
    self.bgLayer:addChild(blackBg)
    
    -- local titleBgSp = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
    -- titleBgSp:setAnchorPoint(ccp(0.5,1))
    -- titleBgSp:setPosition(blackBg:getContentSize().width/2,blackBg:getContentSize().height-15)
    -- blackBg:addChild(titleBgSp)

    -- local layerLb = GetTTFLabelWrap(getlocal("alienTower_hasRush",{alienArmsVoApi:getTowerLayerNum()-1}),G_t5,CCSizeMake(titleBgSp:getContentSize().width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- layerLb:setAnchorPoint(ccp(0.5,0.5))
    -- layerLb:setPosition(titleBgSp:getContentSize().width/2,titleBgSp:getContentSize().height/2+5)
    -- titleBgSp:addChild(layerLb)

    if buffNum>0 then
        local iconHeight = 70
        local posX = 20
        local posY = blackBg:getContentSize().height-10
        for k=1,buffNum do
            local buffData = buffList[k]
            if buffData then
                local buffCfg = buffEffectCfg[buffData.key]
                local iconSp = CCSprite:createWithSpriteFrameName(buffCfg.icon)
                iconSp:setAnchorPoint(ccp(0,1))
                iconSp:setPosition(posX+((k-1)%2)*blackBg:getContentSize().width/2,posY - math.floor((k-1)/2)*(iconHeight+20))
                iconSp:setScale(iconHeight/iconSp:getContentSize().height)
                blackBg:addChild(iconSp)

                local nameLb = GetTTFLabelWrap(getlocal(buffCfg.name),G_t4,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                nameLb:setAnchorPoint(ccp(0,1))
                nameLb:setPosition(iconSp:getPositionX()+iconHeight+10,iconSp:getPositionY())
                blackBg:addChild(nameLb)

                local effectLb = GetTTFLabelWrap(alienArmsVoApi:getBuffValueStr(buffData.key,buffData.value),G_t5,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                effectLb:setAnchorPoint(ccp(0,0))
                effectLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY()-iconHeight)
                blackBg:addChild(effectLb)
            end
        end
    else
        local noCellLb=GetTTFLabelWrap(getlocal("alienTower_allBuff_no"),G_t4,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noCellLb:setPosition(CCPointMake(blackBg:getContentSize().width/2,blackBg:getContentSize().height/2))
        blackBg:addChild(noCellLb,2)
    end

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function alienTowerBuffInfoSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

end




