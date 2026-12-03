-- 精英战舰 建筑升级
eliteShipStarRiseSD = smallDialog:new()
function eliteShipStarRiseSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 530
    nc.dialogHeight = 760

    return nc
end

function eliteShipStarRiseSD:init(layerNum,parent,fleetKey,closeCallBack)
    self.layerNum = layerNum
    self.parent = parent
    self.fleetKey = fleetKey
    self.closeCallBack = closeCallBack

    if eliteShipVoApi:checkFleetStarMax(self.fleetKey)==true then
        self.dialogHeight = self.dialogHeight - 180
    end
    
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
        self:closeHandler()
    end
    self.closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil)
    self.closeBtnItem:setAnchorPoint(ccp(0, 0))
    self.closeBtnItem:setPosition(self.dialogWidth - self.closeBtnItem:getContentSize().width, self.dialogHeight - self.closeBtnItem:getContentSize().height)
    
    local closeBtn = CCMenu:createWithItem(self.closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum - 1) * 20 - 5)
    closeBtn:setPosition(0,0)
    dialogBg:addChild(closeBtn)
    
    self.titleLb = GetTTFLabel(G_getFleetName(self.fleetKey), G_getLS(22,18))
    self.titleLb:setColor(ccc3(183, 247, 255))
    self.titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(self.titleLb)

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

function eliteShipStarRiseSD:initContent(levelUp)

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.closeBtnItem:setPosition(self.dialogWidth - self.closeBtnItem:getContentSize().width, self.dialogHeight - self.closeBtnItem:getContentSize().height)
    self.titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/eliteShip/eliteShip_starRiseBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(5, 5, 1, 1), function()end)
    self.contentBg:setContentSize(CCSizeMake(topBg:getContentSize().width,topBg:getContentSize().height))
    self.contentBg:setAnchorPoint(ccp(0.5,1))
    self.contentBg:setPosition(self.dialogWidth / 2, self.dialogHeight - 51)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)

    topBg:setAnchorPoint(ccp(0,0))
    topBg:setPosition(0,0)
    self.contentBg:addChild(topBg)

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local shipHeight = 150
    local shipSp
    shipSp,self.plistTb,self.effectPlist = tankVoApi:getFleetPicSp(self.fleetKey,function()end,3)
    shipSp:setAnchorPoint(ccp(0.5,0.5))
    shipSp:setPosition(bgWidth/2,bgHeight-120)
    shipSp:setScale(shipHeight/shipSp:getContentSize().height)
    self.contentBg:addChild(shipSp)

    local starNum = eliteShipVoApi:getFleetStar(self.fleetKey)
    local starMax = eliteShipVoApi:getFleetStarMax()
    local posXTb = G_getIconSequencePosx(1,42,bgWidth/2-(starMax/2)*42,starMax)
    for k=1,starMax do

        local starBgSp = CCSprite:createWithSpriteFrameName("eliteShip_blackStar.png")
        starBgSp:setAnchorPoint(ccp(0,0.5))
        starBgSp:setPosition(posXTb[k],bgHeight-223)
        self.contentBg:addChild(starBgSp)

        if k<=starNum then
            if k==starNum and levelUp==true then
            else
                local starSp = CCSprite:createWithSpriteFrameName("eliteShip_star3.png")
                starSp:setAnchorPoint(ccp(0,0.5))
                starSp:setPosition(starBgSp:getPositionX(),starBgSp:getPositionY())
                self.contentBg:addChild(starSp)
            end
        end
    end

    local skillBgPic,skillIconPic,eliteSkillStr,skillStrColor,equipSkillFlag,equipSkillKey = eliteShipVoApi:getFleetSkillSmallIconInfo(self.fleetKey)

    local eliteSkillLb = GetTTFLabelWrap(eliteSkillStr,G_getLS(20,16),CCSizeMake(bgWidth-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    eliteSkillLb:setAnchorPoint(ccp(0,1))
    eliteSkillLb:setPosition(10,bgHeight-5)
    eliteSkillLb:setColor(skillStrColor)
    self.contentBg:addChild(eliteSkillLb)

    if equipSkillFlag==1 then
        local function showSkillDesc()
            G_showInfoTvSmallDialog(self.layerNum+1,{"",eliteShipVoApi:getSkillDescStr(equipSkillKey,eliteShipVoApi:getFleetEquipSkillLevel(self.fleetKey,equipSkillKey)),""},nil,150)
        end
        -- 显示当前战舰装备的精锐技能
        local eliteSkillBg = LuaCCSprite:createWithSpriteFrameName(skillBgPic,showSkillDesc)
        eliteSkillBg:setAnchorPoint(ccp(0,1))
        eliteSkillBg:setPosition(eliteSkillLb:getPositionX(),eliteSkillLb:getPositionY()-eliteSkillLb:getContentSize().height-3)
        eliteSkillBg:setTouchPriority(-(self.layerNum-1)*20-6)
        self.contentBg:addChild(eliteSkillBg)

        local eliteSkillIcon = CCSprite:createWithSpriteFrameName(skillIconPic)
        eliteSkillIcon:setPosition(getCenterPoint(eliteSkillBg))
        eliteSkillIcon:setScale((eliteSkillBg:getContentSize().height)/eliteSkillIcon:getContentSize().height)
        eliteSkillBg:addChild(eliteSkillIcon)
    end

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/componet/tankInfoDialog"
        tankInfoDialog:create(nil, tonumber(RemoveFirstChar(self.fleetKey)), self.layerNum + 1)
    end
    local infoItem = GetButtonItem("eliteShip_info1.png","eliteShip_info2.png","eliteShip_info2.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0))
    infoItem:setPosition(bgWidth-15,bgHeight-185)
    infoItem:setScale(1.3)

    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(0,0)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(infoMenu)

    local riseEffectLb = GetTTFLabelWrap(getlocal("eliteShip_starRiseEffect"),G_getLS(24,18),CCSizeMake(G_getLS(140,bgWidth-260),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    riseEffectLb:setAnchorPoint(ccp(0.5,0))
    riseEffectLb:setPosition(self.dialogWidth/2,bgHeight-G_getLS(310,295))
    riseEffectLb:setColor(G_PropertyColor23)
    self.contentBg:addChild(riseEffectLb)

    local leftLineSp = CCSprite:createWithSpriteFrameName("eliteShip_starFontBg.png")
    leftLineSp:setAnchorPoint(ccp(1,0))
    leftLineSp:setFlipX(true)
    leftLineSp:setPosition(riseEffectLb:getPositionX()-riseEffectLb:getContentSize().width/2,riseEffectLb:getPositionY())
    self.contentBg:addChild(leftLineSp)

    local rightLineSp = CCSprite:createWithSpriteFrameName("eliteShip_starFontBg.png")
    rightLineSp:setAnchorPoint(ccp(0,0))
    rightLineSp:setPosition(riseEffectLb:getPositionX()+riseEffectLb:getContentSize().width/2,riseEffectLb:getPositionY())
    self.contentBg:addChild(rightLineSp)

    local shipStarFontLb = GetTTFLabelWrap(getlocal("eliteShip_star"),G_getLS(20,16),CCSizeMake((bgWidth-55)/2,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
    shipStarFontLb:setAnchorPoint(ccp(1,1))
    shipStarFontLb:setPosition(self.dialogWidth/2-10,riseEffectLb:getPositionY()-15)
    self.contentBg:addChild(shipStarFontLb)

    local buildAddFontLb = GetTTFLabelWrap(getlocal("eliteShip_addEffect"),G_getLS(20,16),CCSizeMake(shipStarFontLb:getContentSize().width,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
    buildAddFontLb:setAnchorPoint(ccp(1,1))
    buildAddFontLb:setPosition(shipStarFontLb:getPositionX(),shipStarFontLb:getPositionY()-shipStarFontLb:getContentSize().height-15)
    self.contentBg:addChild(buildAddFontLb)

    local ringSkillFontLb = GetTTFLabelWrap(eliteShipVoApi:getFleetRingSkillName(self.fleetKey),G_getLS(20,16),CCSizeMake(shipStarFontLb:getContentSize().width,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
    ringSkillFontLb:setAnchorPoint(ccp(1,1))
    ringSkillFontLb:setPosition(shipStarFontLb:getPositionX(),buildAddFontLb:getPositionY()-buildAddFontLb:getContentSize().height-15)
    self.contentBg:addChild(ringSkillFontLb)

    -- 当前星级
    local nowStarNumLb = GetTTFLabel(starNum,G_getLS(22,18))
    nowStarNumLb:setAnchorPoint(ccp(0,0.5))
    nowStarNumLb:setPosition(self.dialogWidth/2+20,shipStarFontLb:getPositionY()-shipStarFontLb:getContentSize().height/2)
    self.contentBg:addChild(nowStarNumLb)

    local nowStarSp = CCSprite:createWithSpriteFrameName("eliteShip_star3.png")
    nowStarSp:setAnchorPoint(ccp(0,0.5))
    nowStarSp:setPosition(nowStarNumLb:getPositionX()+nowStarNumLb:getContentSize().width+5,nowStarNumLb:getPositionY())
    nowStarSp:setScale(nowStarNumLb:getContentSize().height/nowStarSp:getContentSize().height)
    self.contentBg:addChild(nowStarSp)

    local nowAttUp = eliteShipVoApi:getFleetBuildAttUp(self.fleetKey,starNum)
    -- 当前建筑加成
    local nowAttUpLb = GetTTFLabel("+"..redEquipVoApi:getEffectValueStr("",nowAttUp,true),G_getLS(22,18))
    nowAttUpLb:setAnchorPoint(ccp(0,0.5))
    nowAttUpLb:setPosition(nowStarNumLb:getPositionX(),buildAddFontLb:getPositionY()-buildAddFontLb:getContentSize().height/2)
    self.contentBg:addChild(nowAttUpLb)

    -- 当前光环技能加成
    local nowSkillLb = GetTTFLabel(eliteShipVoApi:getFleetRingSkillValue(self.fleetKey,starNum),G_getLS(22,18))
    nowSkillLb:setAnchorPoint(ccp(0,0.5))
    nowSkillLb:setPosition(nowStarNumLb:getPositionX(),ringSkillFontLb:getPositionY()-ringSkillFontLb:getContentSize().height/2)
    self.contentBg:addChild(nowSkillLb)

    if eliteShipVoApi:checkFleetStarMax(self.fleetKey)==false then -- 未升满星

        local starArrowSp = CCSprite:createWithSpriteFrameName("eliteShip_arrow.png")
        starArrowSp:setAnchorPoint(ccp(0,0.5))
        starArrowSp:setPosition(nowStarSp:getPositionX()+nowStarSp:getContentSize().width*nowStarSp:getScale()+10,nowStarSp:getPositionY())
        self.contentBg:addChild(starArrowSp)

        local nextStarNumLb = GetTTFLabel(starNum+1,G_getLS(22,18))
        nextStarNumLb:setAnchorPoint(ccp(0,0.5))
        nextStarNumLb:setPosition(starArrowSp:getPositionX()+starArrowSp:getContentSize().width+10,starArrowSp:getPositionY())
        nextStarNumLb:setColor(G_ColorEquipGreen)
        self.contentBg:addChild(nextStarNumLb)

        local nextStarSp = CCSprite:createWithSpriteFrameName("eliteShip_star3.png")
        nextStarSp:setAnchorPoint(ccp(0,0.5))
        nextStarSp:setPosition(nextStarNumLb:getPositionX()+nextStarNumLb:getContentSize().width+5,nextStarNumLb:getPositionY())
        nextStarSp:setScale(nowStarNumLb:getContentSize().height/nextStarSp:getContentSize().height)
        self.contentBg:addChild(nextStarSp)

        local attArrowSp = CCSprite:createWithSpriteFrameName("eliteShip_arrow.png")
        attArrowSp:setAnchorPoint(ccp(0,0.5))
        attArrowSp:setPosition(nowAttUpLb:getPositionX()+nowAttUpLb:getContentSize().width+10,nowAttUpLb:getPositionY())
        self.contentBg:addChild(attArrowSp)

        local nextAttUp = eliteShipVoApi:getFleetBuildAttUp(self.fleetKey,starNum+1)
        local nextAttUpLb = GetTTFLabel("+"..redEquipVoApi:getEffectValueStr("",nextAttUp,true),G_getLS(22,18))
        nextAttUpLb:setAnchorPoint(ccp(0,0.5))
        nextAttUpLb:setPosition(attArrowSp:getPositionX()+attArrowSp:getContentSize().width+10,attArrowSp:getPositionY())
        nextAttUpLb:setColor(G_ColorEquipGreen)
        self.contentBg:addChild(nextAttUpLb)

        local skillArrowSp = CCSprite:createWithSpriteFrameName("eliteShip_arrow.png")
        skillArrowSp:setAnchorPoint(ccp(0,0.5))
        skillArrowSp:setPosition(nowSkillLb:getPositionX()+nowSkillLb:getContentSize().width+10,nowSkillLb:getPositionY())
        self.contentBg:addChild(skillArrowSp)

        local nextSkillLb = GetTTFLabel(eliteShipVoApi:getFleetRingSkillValue(self.fleetKey,starNum+1),G_getLS(22,18))
        nextSkillLb:setAnchorPoint(ccp(0,0.5))
        nextSkillLb:setPosition(skillArrowSp:getPositionX()+skillArrowSp:getContentSize().width+10,skillArrowSp:getPositionY())
        nextSkillLb:setColor(G_ColorEquipGreen)
        self.contentBg:addChild(nextSkillLb)

        local posY = -55
        local propNeedTb = eliteShipVoApi:getFleetStarRiseNeed(self.fleetKey,starNum+1)
        local propNeedNum = SizeOfTable(propNeedTb)
        local posXTb = G_getIconSequencePosx(2,150,self.contentBg:getContentSize().width/2,propNeedNum)
        local iconHeight = 80
        local resOk = true
        local btnPosY = posY
        for k,v in pairs(propNeedTb) do

            local iconSp = G_getItemIcon(v,nil,true,self.layerNum+1)
            local iconScale = iconHeight/iconSp:getContentSize().height
            iconSp:setScale(iconScale)
            iconSp:setAnchorPoint(ccp(0.5,0.5))
            iconSp:setPosition(posXTb[k],posY)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
            self.contentBg:addChild(iconSp)

            local resNameLb = GetTTFLabelWrap(v.name,G_getLS(20,16),CCSizeMake(105,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            resNameLb:setAnchorPoint(ccp(0.5,1))
            resNameLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-iconHeight/2-5)
            self.contentBg:addChild(resNameLb)

            local resNum = eliteShipVoApi:getPropNum(v.key)
            local numLb = GetTTFLabel(FormatNumber(resNum).."/"..FormatNumber(v.num),G_getLS(20,18))
            numLb:setAnchorPoint(ccp(0.5,1))
            numLb:setPosition(resNameLb:getPositionX(),resNameLb:getPositionY()-resNameLb:getContentSize().height-2)
            self.contentBg:addChild(numLb)
            if resNum<v.num then
                numLb:setColor(G_ColorRedFlower)
                resOk = false
            else
                numLb:setColor(G_ColorEquipGreen)
            end
            btnPosY = math.min(btnPosY,numLb:getPositionY()-numLb:getContentSize().height - 20)
        end
        
        btnPosY = math.max(-210,btnPosY)

        local function upgradeFun()
            PlayEffect(audioCfg.mouseClick)
            if eliteShipVoApi:checkFleetStarMax(self.fleetKey)==true then
                do return end
            end
            if resOk==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_produce_not_enough"),30)
                do return end
            end
            -- 星级受建筑等级限制
            local starLimit,needBuildLv = eliteShipVoApi:getFleetStarLimit(self.fleetKey)
            if starLimit<=starNum then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("eliteShip_prompt1",{starLimit,needBuildLv}),30)
                do return end
            end
            local function requestCallBack(unlockSkillKey)
                self.upgradeFlag = true
                if eliteShipVoApi:checkFleetStarMax(self.fleetKey)==true then
                    self.dialogHeight = self.dialogHeight - 180
                    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
                end
                self:initContent(true)
                self:showStarAction(starNum+1)
                if unlockSkillKey and eliteShipVoApi:checkSkillUnlock(unlockSkillKey)==true then
                    eliteShipVoApi:addNewUnlcokSkill(unlockSkillKey,1) -- 添加新解锁标记
                    eliteShipVoApi:showSkillUnlockSmallDialog(self.layerNum+1,unlockSkillKey)
                end
                if self.parent and self.parent.parent and self.parent.parent.initTopPropNum then
                    self.parent.parent:initTopPropNum()
                end
            end
            eliteShipVoApi:riseStar(requestCallBack,self.fleetKey)
        end
        
        local riseItem = GetButtonItem("common_cy_btn.png", "common_cy_btnDown.png", "common_cy_btnDown.png",upgradeFun,11,getlocal("eliteShip_starRise"),G_getLS(22,16))
        riseItem:setAnchorPoint(ccp(0.5,1))
        riseItem:setPosition(self.dialogWidth/2, btnPosY)
        riseItem:setEnabled(resOk)

        local btnMenu = CCMenu:createWithItem(riseItem)
        btnMenu:setPosition(0,0)
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        self.contentBg:addChild(btnMenu)
    else
        local posX = math.max(nowStarSp:getPositionX()+nowStarSp:getContentSize().width*nowStarSp:getScale()+25,nowAttUpLb:getPositionX()+nowAttUpLb:getContentSize().width+25)
        posX = math.max(posX,nowSkillLb:getPositionX()+nowSkillLb:getContentSize().width+25)
        for k=1,3 do
            local maxSp = CCSprite:createWithSpriteFrameName("eliteShip_max.png")
            maxSp:setAnchorPoint(ccp(0,0.5))
            if k==1 then
                maxSp:setPosition(posX,nowStarSp:getPositionY())
            elseif k==2 then
                maxSp:setPosition(posX,nowAttUpLb:getPositionY())
            elseif k==3 then
                maxSp:setPosition(posX,nowSkillLb:getPositionY())
            end
            self.contentBg:addChild(maxSp)
        end

        local maxStarLb = GetTTFLabelWrap(getlocal("eliteShip_prompt10"),G_t4,CCSizeMake(self.dialogWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        maxStarLb:setAnchorPoint(ccp(0.5,1))
        maxStarLb:setPosition(self.dialogWidth/2,-25)
        self.contentBg:addChild(maxStarLb)

    end
    
end

-- 升星特效
function eliteShipStarRiseSD:showStarAction(starIdx)

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local starMax = eliteShipVoApi:getFleetStarMax()
    local posXTb = G_getIconSequencePosx(1,42,bgWidth/2-(starMax/2)*42,starMax)
    local posY = bgHeight - 223
    local posX = posXTb[starIdx]

    local starSp = CCSprite:createWithSpriteFrameName("eliteShip_star3.png")
    starSp:setPosition(posX+starSp:getContentSize().width/2,posY)
    starSp:setScale(7)
    starSp:setOpacity(0)
    self.contentBg:addChild(starSp,1)

    -- 星星爆炸特效
    local function addStarBombFunc(object)
        local starSp = tolua.cast(object, "CCSprite")
        local bombParticle = CCParticleSystemQuad:create("public/btnParticle/starBombParticle.plist")
        bombParticle:setPositionType(kCCPositionTypeGrouped)
        bombParticle:setPosition(ccp(starSp:getContentSize().width / 2, starSp:getContentSize().height / 2))
        bombParticle:setScale(0.5)
        starSp:addChild(bombParticle, 1)
        
        local lightParticle = CCParticleSystemQuad:create("public/btnParticle/starBgParticle.plist")
        lightParticle:setPositionType(kCCPositionTypeGrouped)
        lightParticle:setPosition(ccp(starSp:getContentSize().width / 2, starSp:getContentSize().height / 2))
        lightParticle:setScale(0.5)
        starSp:addChild(lightParticle, -1)
    end

    local function playMusic()
        PlayEffect(audioCfg.battle_star)
    end

    local starTime = 0.1

    local spcArr = CCArray:create()
    for kk = 1, 5 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("eliteShip_star3.png")
        spcArr:addObject(frame)
    end
    
    local animation = CCAnimation:createWithSpriteFrames(spcArr)
    animation:setRestoreOriginalFrame(true)
    animation:setDelayPerUnit(0.7)
    local animate = CCAnimate:create(animation)

    local scaleTo = CCScaleTo:create(0, 1)
    local scaleBy = CCScaleTo:create(starTime, 0.8)
    local fadeTo = CCFadeTo:create(starTime, 255)
    
    local carray = CCArray:create()
    carray:addObject(animate)
    carray:addObject(scaleTo)
    local spa = CCSpawn:create(carray)
    
    local carray1 = CCArray:create()
    carray1:addObject(scaleBy)
    carray1:addObject(fadeTo)
    local spa2 = CCSpawn:create(carray1)
    local block1 = CCScaleTo:create(0, 1)
    local block2 = CCFadeTo:create(0, 255)

    local addStarBombCall = CCCallFuncN:create(addStarBombFunc)
    local callFuncmusic = CCCallFunc:create(playMusic)
    local carray3 = CCArray:create()
    carray3:addObject(spa)
    carray3:addObject(addStarBombCall)
    carray3:addObject(callFuncmusic)
    local spa3 = CCSpawn:create(carray3)

    local hideFade = CCFadeTo:create(0.01, 0)

    local acArr = CCArray:create()
    acArr:addObject(spa2)
    acArr:addObject(block2)
    acArr:addObject(spa3)
    acArr:addObject(block1)
    local seq = CCSequence:create(acArr)
    starSp:runAction(seq)
end

function eliteShipStarRiseSD:closeHandler()
    if self.closeCallBack then
        self.closeCallBack(self.upgradeFlag)
    end
    self:close()
end

function eliteShipStarRiseSD:dispose()
        
    if self.plistTb then
        spriteController:removePlist(self.plistTb.plist)
        spriteController:removeTexture(self.plistTb.png)
        self.plistTb = nil
    end

    if self.effectPlist then
        spriteController:removePlist(self.effectPlist.plist)
        spriteController:removeTexture(self.effectPlist.png)
        self.effectPlist = nil
    end

    self.bgLayer = nil
    self = nil

    spriteController:removeTexture("public/eliteShip/eliteShip_starRiseBg.jpg")
end
