
-- 异能塔 部队信息
alienTowerTroopInfoSD=smallDialog:new()
function alienTowerTroopInfoSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function alienTowerTroopInfoSD:init(layerNum,parent,troop,closeCallBack)

    self.layerNum = layerNum
    self.parent = parent
    self.dialogWidth = 620
    self.dialogHeight = 860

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
        if closeCallBack then
            closeCallBack()
        end
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width-8,self.dialogHeight-closeBtnItem:getContentSize().height-8))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("allianceDomain_scout_troop_info"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local difficult = alienArmsVoApi:getSelectedDifficult()
    local flagSp = CCSprite:createWithSpriteFrameName("alienArms_difficult_"..difficult..".png")
    flagSp:setAnchorPoint(ccp(0,1))
    flagSp:setPosition(40,self.dialogHeight-60)
    dialogBg:addChild(flagSp)

    local diffLvLb=GetTTFLabelWrap(getlocal("alienTower_difficult"..difficult),G_t5,CCSizeMake(self.dialogWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    diffLvLb:setAnchorPoint(ccp(0,1))
    diffLvLb:setPosition(flagSp:getPositionX()+flagSp:getContentSize().width+20,flagSp:getPositionY())
    dialogBg:addChild(diffLvLb)

    local powerLb=GetTTFLabelWrap(getlocal("alienTower_proposePower",{FormatNumber(alienArmsVoApi:getTowerProposePower())}),G_t5,CCSizeMake(self.dialogWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    powerLb:setAnchorPoint(ccp(0,0))
    powerLb:setPosition(diffLvLb:getPositionX(),flagSp:getPositionY()-flagSp:getContentSize().height)
    dialogBg:addChild(powerLb)

    local starSp = CCSprite:createWithSpriteFrameName("alienArms_star.png")
    starSp:setAnchorPoint(ccp(1,0.5))
    starSp:setPosition(flagSp:getPositionX()+flagSp:getContentSize().width/2,flagSp:getPositionY()-flagSp:getContentSize().height-starSp:getContentSize().height/2+8)
    dialogBg:addChild(starSp)

    local starNumLb = GetTTFLabel("x"..difficult,G_t5)
    starNumLb:setAnchorPoint(ccp(0,0.5))
    starNumLb:setPosition(starSp:getPositionX()+7,starSp:getPositionY())
    dialogBg:addChild(starNumLb)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-210))
    blackBg:setPosition(ccp(self.dialogWidth/2,20))
    dialogBg:addChild(blackBg)

    local bgWidth = blackBg:getContentSize().width
    local bgHeight = blackBg:getContentSize().height

    local function switchTab(flag)
        self.currentShow=flag+1
    end
    G_addSelectTankLayer(1003,blackBg,layerNum,switchTab,nil,nil,true,G_getH(blackBg)-60)

    if troop and troop.troops then
        G_updateSelectTankLayer(1003,blackBg,layerNum,1,troop.troops,troop.hero,troop.equip,troop.plane)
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
end

function alienTowerTroopInfoSD:dispose()
    heroVoApi:setHeroListForDisplay(1003, nil)

    self.bgLayer = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
    end
    self.bgLayer = nil
    self = nil
end




