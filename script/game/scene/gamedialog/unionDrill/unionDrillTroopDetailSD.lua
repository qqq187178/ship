-- 联合军演 部队信息
unionDrillTroopDetailSD=smallDialog:new()
function unionDrillTroopDetailSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function unionDrillTroopDetailSD:init(layerNum,parent,troopData)

    local troop = troopData.troop or {}

    self.layerNum = layerNum
    self.parent = parent
    self.dialogWidth = 620
    self.dialogHeight = 920

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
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
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("allianceDomain_scout_troop_info"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local attackNameStr = unionDrillVoApi:getMemberDataByKeyAndIdx(troopData.attacker,2)
    local attackPos = unionDrillVoApi:getIslandPos(troopData.attacker)
    attackNameStr = getlocal("unionDrill_attacker",{unionDrillVoApi:getNpcName(troopData.attacker,attackNameStr)}).." ("..attackPos.x..","..attackPos.y..")"
    local attackNameLb = GetTTFLabelWrap(attackNameStr,G_getLS(20,16),CCSizeMake(450,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    attackNameLb:setAnchorPoint(ccp(0,1))
    attackNameLb:setPosition(25,self.dialogHeight-80)
    dialogBg:addChild(attackNameLb)

    local defenseNameStr = unionDrillVoApi:getMemberDataByKeyAndIdx(troopData.targetid,2)
    local defensePos = unionDrillVoApi:getIslandPos(troopData.targetid)
    defenseNameStr = getlocal("unionDrill_defenser",{unionDrillVoApi:getNpcName(troopData.targetid,defenseNameStr)}).." ("..defensePos.x..","..defensePos.y..")"
    local defenseNameLb = GetTTFLabelWrap(defenseNameStr,G_getLS(20,16),CCSizeMake(450,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    defenseNameLb:setAnchorPoint(ccp(0,1))
    defenseNameLb:setPosition(attackNameLb:getPositionX(),attackNameLb:getPositionY()-attackNameLb:getContentSize().height-15)
    dialogBg:addChild(defenseNameLb)

    local statusLb = GetTTFLabelWrap(getlocal("unionDrill_status",{unionDrillVoApi:getTroopStatusStr(troopData.tid)}),G_getLS(20,16),CCSizeMake(450,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    statusLb:setAnchorPoint(ccp(0,1))
    statusLb:setPosition(attackNameLb:getPositionX(),defenseNameLb:getPositionY()-defenseNameLb:getContentSize().height-15)
    dialogBg:addChild(statusLb)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-80-150))
    blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-60-150))
    dialogBg:addChild(blackBg)

    local bgWidth = blackBg:getContentSize().width
    local bgHeight = blackBg:getContentSize().height

    if troop.heroList then
        heroVoApi:setHeroListForDisplay(1006, troop.heroList)
    end
    local function switchTab(flag)
        self.currentShow=flag+1
    end
    G_addSelectTankLayer(1006,blackBg,layerNum,switchTab,nil,nil,true,G_getH(blackBg)-60)
    if troop and troop.troops then
        G_updateSelectTankLayer(1006,blackBg,layerNum,1,troop.troops,troop.heros,troop.equip,troop.plane,troop.equipSkill,troop.aitroops, troop.airship)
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

function unionDrillTroopDetailSD:dispose()
    heroVoApi:setHeroListForDisplay(1006, nil)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
    end
    self.bgLayer = nil
    self = nil

end




