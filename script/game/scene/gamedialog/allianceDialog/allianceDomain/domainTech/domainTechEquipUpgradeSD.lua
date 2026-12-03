
-- 海域科技 核心装备升级
domainTechEquipUpgradeSD=smallDialog:new()
function domainTechEquipUpgradeSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 670

    return nc
end

function domainTechEquipUpgradeSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

end

function domainTechEquipUpgradeSD:init(layerNum,parent,equipKey)

    self.layerNum=layerNum
    self.parent = parent
    self.equipKey = equipKey
        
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
        if self.upgradeFlag==true then
            if self.parent and self.parent.refreshContent then
                self.parent:refreshContent()
            end
            eventDispatcher:dispatchEvent("domainTech.quick.refresh",{})
        end
        self:close()
    end
    self.closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    self.closeBtnItem:setPosition(0,0)
    self.closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(self.closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.dialogWidth-self.closeBtnItem:getContentSize().width,self.dialogHeight-self.closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)
    
    self.titleLb=GetTTFLabel(domainTechVoApi:getTechNameStr(self.equipKey),G_getLS(22,18))
    self.titleLb:setColor(ccc3(183,247,255))
    self.titleLb:setAnchorPoint(ccp(0.5,0.5))
    self.titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(self.titleLb)

    self:initContent()

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

end

function domainTechEquipUpgradeSD:initContent()

    if self.blackBg then
        self.blackBg:removeFromParentAndCleanup(true)
        self.blackBg = nil
    end

    local equipLv = domainTechVoApi:getEquipLv(self.equipKey)
    local equipCfg = domainTechVoApi:getEquipCfg(self.equipKey,equipLv)
    local nextLvCfg = domainTechVoApi:getEquipCfg(self.equipKey,equipLv+1)
    local isMaxLv = equipLv >= equipCfg.maxLv and true or false

    if isMaxLv==true then
        self.dialogHeight = 520
        self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
        self.closeBtn:setPosition(ccp(self.dialogWidth-self.closeBtnItem:getContentSize().width,self.dialogHeight-self.closeBtnItem:getContentSize().height))
        self.titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    end

    self.blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-50))
    self.blackBg:setAnchorPoint(ccp(0.5,1))
    self.blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-50))
    self.blackBg:setOpacity(0)
    self.bgLayer:addChild(self.blackBg)

    local bgWidth = self.blackBg:getContentSize().width
    local bgHeight = self.blackBg:getContentSize().height

    local iconSp = domainTechVoApi:getIconSp(self.equipKey,nil,true)
    iconSp:setAnchorPoint(ccp(0,1))
    iconSp:setPosition(20,bgHeight-15)
    self.blackBg:addChild(iconSp)

    local levelFontLb = GetTTFLabel(getlocal("world_war_level",{G_LV()..equipLv}),G_getLS(20,16))
    levelFontLb:setAnchorPoint(ccp(0,0.5))
    levelFontLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+15,iconSp:getPositionY()-iconSp:getContentSize().height/4)
    self.blackBg:addChild(levelFontLb)

    -- 装备点
    local equipPointLb = GetTTFLabel(getlocal("domainTech_equip_point",{equipCfg.equipPoints}),G_getLS(20,16))
    equipPointLb:setAnchorPoint(ccp(0,0.5))
    equipPointLb:setPosition(levelFontLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height*3/4)
    self.blackBg:addChild(equipPointLb)

    for k=1,2 do
        local targetLb = k==1 and levelFontLb or equipPointLb
        if isMaxLv==false and nextLvCfg then
            local arrowSp = CCSprite:createWithSpriteFrameName("eliteShip_arrow.png")
            arrowSp:setAnchorPoint(ccp(0,0.5))
            arrowSp:setPosition(targetLb:getPositionX()+targetLb:getContentSize().width+G_getLS(20,10),targetLb:getPositionY())
            self.blackBg:addChild(arrowSp)

            local nextLvLb = GetTTFLabel(k==1 and (G_LV()..(equipLv+1)) or nextLvCfg.equipPoints,G_getLS(20,16))
            nextLvLb:setAnchorPoint(ccp(0,0.5))
            nextLvLb:setPosition(arrowSp:getPositionX()+arrowSp:getContentSize().width+G_getLS(20,10),arrowSp:getPositionY())
            nextLvLb:setColor(G_ColorEquipGreen)
            self.blackBg:addChild(nextLvLb)
        else
            local maxSp = CCSprite:createWithSpriteFrameName("eliteShip_max.png")
            maxSp:setAnchorPoint(ccp(0,0.5))
            maxSp:setPosition(targetLb:getPositionX()+targetLb:getContentSize().width+G_getLS(20,10),targetLb:getPositionY())
            self.blackBg:addChild(maxSp)
        end
    end

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    contentBg:setContentSize(CCSize(bgWidth,250))
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setPosition(bgWidth/2,iconSp:getPositionY()-iconSp:getContentSize().height-15)
    self.blackBg:addChild(contentBg)

    local effectUpgradeBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
    effectUpgradeBg:setAnchorPoint(ccp(0.5,1))
    effectUpgradeBg:setPosition(contentBg:getContentSize().width/2,contentBg:getContentSize().height-1)
    contentBg:addChild(effectUpgradeBg)

    local effectUpgradeLb = GetTTFLabelWrap(getlocal("attribute_add"),G_getLS(20,16),CCSizeMake(effectUpgradeBg:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    effectUpgradeLb:setAnchorPoint(ccp(0.5,0.5))
    effectUpgradeLb:setPosition(getCenterPoint(effectUpgradeBg))
    effectUpgradeBg:addChild(effectUpgradeLb)

    local attPosX, attPosY = iconSp:getPositionX(),effectUpgradeBg:getPositionY()-effectUpgradeBg:getContentSize().height-15
    for k,v in pairs(equipCfg.attType) do
        local attNameLb = GetTTFLabel(getlocal("superEquip_attUp_"..v),G_getLS(20,16))
        attNameLb:setAnchorPoint(ccp(0,1))
        attNameLb:setPosition(attPosX,attPosY)
        attNameLb:setColor(G_subTitleColor)
        contentBg:addChild(attNameLb)

        local attValueLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(v,equipCfg.param[k]),G_getLS(20,16))
        attValueLb:setAnchorPoint(ccp(0,0.5))
        attValueLb:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width+G_getLS(20,10),attNameLb:getPositionY()-attNameLb:getContentSize().height/2)
        contentBg:addChild(attValueLb)

        attPosY = attPosY - attNameLb:getContentSize().height - 15

        if isMaxLv==false and nextLvCfg then
            local arrowSp = CCSprite:createWithSpriteFrameName("eliteShip_arrow.png")
            arrowSp:setAnchorPoint(ccp(0,0.5))
            arrowSp:setPosition(attValueLb:getPositionX()+attValueLb:getContentSize().width+G_getLS(20,10),attValueLb:getPositionY())
            contentBg:addChild(arrowSp)

            local attValueLbNext = GetTTFLabel(redEquipVoApi:getEffectValueStr(v,nextLvCfg.param[k]),G_getLS(20,16))
            attValueLbNext:setAnchorPoint(ccp(0,0.5))
            attValueLbNext:setPosition(arrowSp:getPositionX()+arrowSp:getContentSize().width+G_getLS(20,10),arrowSp:getPositionY())
            attValueLbNext:setColor(G_ColorEquipGreen)
            contentBg:addChild(attValueLbNext)
        else
            local maxSp = CCSprite:createWithSpriteFrameName("eliteShip_max.png")
            maxSp:setAnchorPoint(ccp(0,0.5))
            maxSp:setPosition(attValueLb:getPositionX()+attValueLb:getContentSize().width+G_getLS(20,10),attValueLb:getPositionY())
            contentBg:addChild(maxSp)
        end
    end

    local skillNameLb = GetTTFLabel(getlocal("domainTech_ownSkill"),G_getLS(20,16))
    skillNameLb:setAnchorPoint(ccp(0,1))
    skillNameLb:setPosition(attPosX,attPosY)
    skillNameLb:setColor(G_subTitleColor)
    contentBg:addChild(skillNameLb)

    attPosY = attPosY - skillNameLb:getContentSize().height - 10

    local skillLvLb = GetTTFLabel(G_LV()..equipCfg.unlockSkill[2],G_getLS(20,16))
    skillLvLb:setAnchorPoint(ccp(0,0.5))
    skillLvLb:setPosition(skillNameLb:getPositionX()+skillNameLb:getContentSize().width+G_getLS(20,10),skillNameLb:getPositionY()-skillNameLb:getContentSize().height/2)
    contentBg:addChild(skillLvLb)

    if isMaxLv==false and nextLvCfg then
        local arrowSp = CCSprite:createWithSpriteFrameName("eliteShip_arrow.png")
        arrowSp:setAnchorPoint(ccp(0,0.5))
        arrowSp:setPosition(skillLvLb:getPositionX()+skillLvLb:getContentSize().width+G_getLS(20,10),skillLvLb:getPositionY())
        contentBg:addChild(arrowSp)

        local nextLvLb = GetTTFLabel(G_LV()..nextLvCfg.unlockSkill[2],G_getLS(20,16))
        nextLvLb:setAnchorPoint(ccp(0,0.5))
        nextLvLb:setPosition(arrowSp:getPositionX()+arrowSp:getContentSize().width+G_getLS(20,10),arrowSp:getPositionY())
        nextLvLb:setColor(G_ColorEquipGreen)
        contentBg:addChild(nextLvLb)
    else
        local maxSp = CCSprite:createWithSpriteFrameName("eliteShip_max.png")
        maxSp:setAnchorPoint(ccp(0,0.5))
        maxSp:setPosition(skillLvLb:getPositionX()+skillLvLb:getContentSize().width+G_getLS(20,10),skillLvLb:getPositionY())
        contentBg:addChild(maxSp)
    end

    local skillDescStr
    local skillDescColor = G_ColorWhite
    if isMaxLv==false and nextLvCfg then
        skillDescStr = domainTechVoApi:getTechDescStr(nextLvCfg.unlockSkill[1],nextLvCfg.unlockSkill[2])
        skillDescColor = G_ColorEquipGreen
    else
        skillDescStr = domainTechVoApi:getTechDescStr(equipCfg.unlockSkill[1],equipCfg.unlockSkill[2])
    end
    G_addLabelView(contentBg, self.layerNum, 
        ccp(attPosX,2), 
        CCSizeMake(contentBg:getContentSize().width-attPosX*2,attPosY-2), 
        skillDescStr, {fontsize=G_getLS(20,16), fColor=skillDescColor})

    if isMaxLv==false then

        local needTitleBg = CCSprite:createWithSpriteFrameName("fireLand_shipNameBg.png")
        needTitleBg:setAnchorPoint(ccp(0,1))
        needTitleBg:setPosition(2,contentBg:getPositionY()-contentBg:getContentSize().height-2)
        self.blackBg:addChild(needTitleBg)

        local needTitleLb = GetTTFLabelWrap(getlocal("alien_tech_consume_material"),G_getLS(20,16),CCSizeMake(needTitleBg:getContentSize().width-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        needTitleLb:setAnchorPoint(ccp(0,0.5))
        needTitleLb:setPosition(attPosX,needTitleBg:getContentSize().height/2)
        needTitleBg:addChild(needTitleLb)

        local propNeedTb = FormatItem(nextLvCfg.needNums)
        local propNeedNum = SizeOfTable(propNeedTb)
        local posXTb = G_getIconSequencePosx(2,120,bgWidth/2,propNeedNum)
        local iconHeight = 80
        local resOk = true
        for k,v in pairs(propNeedTb) do
            
            local iconSp = G_getItemIcon(v,nil,true,self.layerNum+1)
            local iconScale = iconHeight/iconSp:getContentSize().height
            iconSp:setScale(iconScale)
            iconSp:setAnchorPoint(ccp(0.5,0.5))
            iconSp:setPosition(posXTb[k],needTitleBg:getPositionY()-needTitleBg:getContentSize().height-15-iconHeight/2)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
            self.blackBg:addChild(iconSp)

            local resNum = bagVoApi:getItemNumId(v.id)
            local numLb = GetTTFLabelWrap(FormatNumber(resNum).."/"..FormatNumber(v.num),20,CCSizeMake(bgWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            numLb:setAnchorPoint(ccp(0.5,1))
            numLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-iconHeight/2-5)--resNameLb:getPositionX(),resNameLb:getPositionY()-resNameLb:getContentSize().height-2)
            self.blackBg:addChild(numLb)
            if resNum<v.num then
                numLb:setColor(G_ColorRedFlower)
                resOk = false
            end
        end

        local function operateHandler()
            PlayEffect(audioCfg.mouseClick)
            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    self.upgradeFlag = true
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                    self:initContent()
                end
            end
            socketHelper:domainTechPersonEquipUp(requestCallBack,self.equipKey)
        end
        local btnStr = equipLv<=0 and getlocal("activity_fbReward_unlock") or getlocal("upgradeBuild")
        local operateItem = GetButtonItem("dailyTask3_btn.png", "dailyTask3_btnDown.png", "dailyTask3_btnDown.png",operateHandler,11,btnStr,G_getLS(22,16))
        operateItem:setAnchorPoint(ccp(0.5,0.5))
        operateItem:setPosition(bgWidth/2, 40)
        operateItem:setEnabled(resOk)

        local operateMenu = CCMenu:createWithItem(operateItem)
        operateMenu:setPosition(0,0)
        operateMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        self.blackBg:addChild(operateMenu)
    else
        local isMaxPromptLb = GetTTFLabelWrap(getlocal("show_tip_maxlevel"),25,CCSizeMake(bgWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        isMaxPromptLb:setAnchorPoint(ccp(0.5,0.5))
        isMaxPromptLb:setPosition(bgWidth/2,45)
        isMaxPromptLb:setColor(G_ColorRedFlower)
        self.blackBg:addChild(isMaxPromptLb)
    end
end




