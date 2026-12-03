-- 精英战舰 建筑升级
eliteShipBuildUpgradeSD = smallDialog:new()
function eliteShipBuildUpgradeSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 550
    nc.dialogHeight = 830

    G_ap("public/allianceDomain/allianceDomainImage2")

    return nc
end

function eliteShipBuildUpgradeSD:init(layerNum,parent)
    self.layerNum = layerNum
    self.parent = parent
    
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
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil)
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum - 1) * 20 - 5)
    closeBtn:setPosition(ccp(self.dialogWidth - closeBtnItem:getContentSize().width, self.dialogHeight - closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)
    
    local titleLb = GetTTFLabel(getlocal("ac_sjhx_scope_1"), G_getLS(22,18))
    titleLb:setColor(ccc3(183, 247, 255))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(titleLb)

    local buildBgSp = CCSprite:createWithSpriteFrameName("blueBg.png")
    buildBgSp:setPosition(72,self.dialogHeight-125)
    dialogBg:addChild(buildBgSp,1)

    local buildIconSp = CCSprite:createWithSpriteFrameName(buildingCfg[eliteShipVoApi:getBuildType()].icon)
    buildIconSp:setAnchorPoint(ccp(0.5,0.5))
    buildIconSp:setPosition(getCenterPoint(buildBgSp))
    buildIconSp:setScale(math.min(buildBgSp:getContentSize().width/buildIconSp:getContentSize().width,buildBgSp:getContentSize().height/buildIconSp:getContentSize().height))
    buildBgSp:addChild(buildIconSp,1)

    local nameLb = GetTTFLabelWrap(getlocal(buildingCfg[eliteShipVoApi:getBuildType()].buildName).." "..G_LV()..eliteShipVoApi:getBuildLv(),G_getLS(22,16),CCSizeMake(self.dialogWidth-50-buildBgSp:getContentSize().width-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(buildBgSp:getPositionX()+buildBgSp:getContentSize().width/2+20,buildBgSp:getPositionY()+buildBgSp:getContentSize().height/2+G_getLS(0,6))
    nameLb:setColor(G_subTitleColor)
    dialogBg:addChild(nameLb)

    local fontSize = G_getLS(22,16)
    if G_getCurChoseLanguage()=="ja" then
        fontSize = 18
    end
    local descLb = GetTTFLabelWrap(getlocal(buildingCfg[eliteShipVoApi:getBuildType()].buildDescription),fontSize,CCSizeMake(nameLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    descLb:setAnchorPoint(ccp(0,0))
    descLb:setPosition(nameLb:getPositionX(),buildBgSp:getPositionY()-buildBgSp:getContentSize().height/2-G_getLS(0,6))
    dialogBg:addChild(descLb)

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setContentSize(CCSize(self.dialogWidth - 4,descLb:getPositionY() - 30 - 250))
    contentBg:setPosition(ccp(self.dialogWidth / 2, descLb:getPositionY() - 30))
    self.bgLayer:addChild(contentBg)

    local bgWidth = contentBg:getContentSize().width
    local bgHeight = contentBg:getContentSize().height

    local riseEffectLb = GetTTFLabelWrap(getlocal("nbSkill_upgradeEffectStr"),G_getLS(24,20),CCSizeMake(bgWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop,"Helvetica-Bold")
    riseEffectLb:setAnchorPoint(ccp(0.5,1))
    riseEffectLb:setPosition(bgWidth/2,bgHeight-10)
    riseEffectLb:setColor(G_PropertyColor26)
    contentBg:addChild(riseEffectLb)

    local lineSp = CCSprite:createWithSpriteFrameName("eliteShip_goldLine.png")
    lineSp:setAnchorPoint(ccp(0.5,1))
    lineSp:setPosition(bgWidth/2,riseEffectLb:getPositionY()-riseEffectLb:getContentSize().height-5)
    contentBg:addChild(lineSp)

    local nowLevelLb = GetTTFLabelWrap(G_LV()..eliteShipVoApi:getBuildLv(),23,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    nowLevelLb:setAnchorPoint(ccp(1,1))
    nowLevelLb:setPosition(bgWidth/2-5,lineSp:getPositionY()-lineSp:getContentSize().height-7)
    contentBg:addChild(nowLevelLb)

    local nextArrowSp = CCSprite:createWithSpriteFrameName("eliteShip_arrow2.png")
    nextArrowSp:setAnchorPoint(ccp(0.5,0.5))
    nextArrowSp:setPosition(bgWidth/2,nowLevelLb:getPositionY()-nowLevelLb:getContentSize().height/2)
    contentBg:addChild(nextArrowSp)

    local nextLevelLb = GetTTFLabelWrap(G_LV()..(eliteShipVoApi:getBuildLv()+1),23,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    nextLevelLb:setAnchorPoint(ccp(0,1))
    nextLevelLb:setPosition(bgWidth/2,nowLevelLb:getPositionY())
    nextLevelLb:setColor(G_ColorEquipGreen)
    contentBg:addChild(nextLevelLb)

    -- 升级是否解锁升星等级上限
    local starLimitStr = eliteShipVoApi:getBuildUnlockStarLimit(eliteShipVoApi:getBuildLv()+1)
    if starLimitStr then
        local starLimitLb = GetTTFLabelWrap(starLimitStr,G_getLS(22,16),CCSizeMake(bgWidth-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        starLimitLb:setAnchorPoint(ccp(0.5,0))
        starLimitLb:setPosition(bgWidth/2,10)
        starLimitLb:setColor(G_ColorEquipGreen)
        contentBg:addChild(starLimitLb)
    end

    local posY = bgHeight - 90
    local nowAttTb = eliteShipVoApi:getBuildProperty(true)
    local nextAttTb = eliteShipVoApi:getBuildProperty(true,eliteShipVoApi:getBuildLv()+1)
    local rowHeight = 80
    for k,v in pairs(nowAttTb) do

        local buffKey = v[1]
        local buffValue = v[2]
        local cfg = tenderVoApi:getBuffEffectCfgByAttKey(buffKey)
        local iconSp = CCSprite:createWithSpriteFrameName(cfg.iconNew)
        local iconScale = (rowHeight)/iconSp:getContentSize().height
        iconSp:setScale(iconScale)
        iconSp:setPosition(G_getLS(15,5)+(rowHeight/2)+((k-1)%2)*(bgWidth/2-G_getLS(5,15)),posY-rowHeight/2)
        contentBg:addChild(iconSp)

        local attNameLb = GetTTFLabelWrap(getlocal(cfg.name),G_getLS(20,16),CCSizeMake((bgWidth-180)/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        attNameLb:setAnchorPoint(ccp(0,0))
        attNameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconScale/2+5,iconSp:getPositionY()+3)
        contentBg:addChild(attNameLb)
        
        local valueStr = redEquipVoApi:getEffectValueStr(buffKey,buffValue)
        local attValueLb = GetTTFLabel(valueStr,G_getLS(20,16))
        attValueLb:setAnchorPoint(ccp(0,1))
        attValueLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconScale/2+5,iconSp:getPositionY()-3)
        contentBg:addChild(attValueLb)

        local nextArrowSp = CCSprite:createWithSpriteFrameName("eliteShip_arrow.png")
        nextArrowSp:setAnchorPoint(ccp(0,0.5))
        nextArrowSp:setPosition(attValueLb:getPositionX()+attValueLb:getContentSize().width+5,attValueLb:getPositionY()-attValueLb:getContentSize().height/2)
        contentBg:addChild(nextArrowSp)

        local nextValueStr = redEquipVoApi:getEffectValueStr(buffKey,nextAttTb[k][2])
        local nextAttValueLb = GetTTFLabel(nextValueStr,G_getLS(20,16))
        nextAttValueLb:setAnchorPoint(ccp(0,0.5))
        nextAttValueLb:setPosition(nextArrowSp:getPositionX()+nextArrowSp:getContentSize().width+5,nextArrowSp:getPositionY())
        nextAttValueLb:setColor(G_ColorEquipGreen)
        contentBg:addChild(nextAttValueLb)

        if k%2==0 then
            posY = posY-rowHeight
        end
    end

    posY = contentBg:getPositionY() - contentBg:getContentSize().height - 55

    local propNeedTb = eliteShipVoApi:getBuildUpgradeNeedProp(eliteShipVoApi:getBuildLv()+1)
    local propNeedNum = SizeOfTable(propNeedTb)
    local posXTb = G_getIconSequencePosx(2,105,self.dialogWidth/2,propNeedNum)
    local iconHeight = 80
    local resOk = true
    for k,v in pairs(propNeedTb) do

        local iconSp = G_getItemIcon(v,nil,true,self.layerNum+1)
        local iconScale = iconHeight/iconSp:getContentSize().height
        iconSp:setScale(iconScale)
        iconSp:setAnchorPoint(ccp(0.5,0.5))
        iconSp:setPosition(posXTb[k],posY)
        iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
        dialogBg:addChild(iconSp)

        local resNameLb = GetTTFLabelWrap(v.name,G_getLS(20,16),CCSizeMake(105,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        resNameLb:setAnchorPoint(ccp(0.5,1))
        resNameLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-iconHeight/2-5)
        dialogBg:addChild(resNameLb)

        local resNum = eliteShipVoApi:getResNumNow(v.key)
        local numLb = GetTTFLabelWrap(FormatNumber(resNum).."/"..FormatNumber(v.num),18,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        numLb:setAnchorPoint(ccp(0.5,1))
        numLb:setPosition(resNameLb:getPositionX(),resNameLb:getPositionY()-resNameLb:getContentSize().height-2)
        dialogBg:addChild(numLb)
        if resNum<v.num then
            numLb:setColor(G_ColorRedFlower)
            resOk = false
        else
            numLb:setColor(G_ColorEquipGreen)
        end
    end
    
    local bvo=buildingVoApi:getBuildiingVoByBId(eliteShipVoApi:getBuildBid())
    local function upgradeFun()
        PlayEffect(audioCfg.mouseClick)
        if resOk==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_produce_not_enough"),30)
            do return end
        end
        local function requestCallBack(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if buildingVoApi:upgrade(eliteShipVoApi:getBuildBid(),bvo.type) then
                    if self.parent and self.parent.refreshUpgradeProgress then
                        self.parent:refreshUpgradeProgress()
                    end
                    self:close()
                end
            end
        end
        local checkResult=buildingVoApi:checkUpgradeBeforeSendServer(eliteShipVoApi:getBuildBid(),eliteShipVoApi:getBuildType())
        if(checkResult==0)then
            socketHelper:upgradeBuild(eliteShipVoApi:getBuildBid(),eliteShipVoApi:getBuildType(),requestCallBack)
        elseif(checkResult==1 and G_vipQueueOpen())then
            local function onSpeed()
                socketHelper:upgradeBuild(eliteShipVoApi:getBuildBid(),eliteShipVoApi:getBuildType(),requestCallBack)
            end
            vipVoApi:showQueueFullDialog(1,self.layerNum+1,onSpeed)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("eliteShip_buildUpgradePrompt1"),28)
        end
    end
    
    local createItem = GetButtonItem("common_cy_btn.png", "common_cy_btnDown.png", "common_cy_btnDown.png",upgradeFun,11,getlocal("upgradeBuild"),G_getLS(22,16))
    createItem:setPosition(self.dialogWidth/2, 37)
    createItem:setEnabled(resOk)

    local createMenu = CCMenu:createWithItem(createItem)
    createMenu:setPosition(0,0)
    createMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(createMenu)
    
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

function eliteShipBuildUpgradeSD:dispose()
    
    self.bgLayer = nil
    self = nil

    G_rp("public/allianceDomain/allianceDomainImage2")

end
