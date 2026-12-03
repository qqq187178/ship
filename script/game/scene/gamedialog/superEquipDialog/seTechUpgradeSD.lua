
-- 超级装备科技 升级
seTechUpgradeSD=smallDialog:new()
function seTechUpgradeSD:new(class,techId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 550

    nc.class = class
    nc.techId = techId
    nc.upgradeFlag = false

    spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
    return nc
end

function seTechUpgradeSD:init(layerNum,parent)

    self.layerNum = layerNum
    self.parent = parent

    self.dialogHeight = G_getLS(self.dialogHeight,620)
    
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
        self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("upgradeBuild"),G_t4)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    self:refreshContent()

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function seTechUpgradeSD:refreshContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-55-100))
    self.contentBg:setAnchorPoint(ccp(0.5,0))
    self.contentBg:setPosition(ccp(self.dialogWidth/2,100))
    self.bgLayer:addChild(self.contentBg)

    local posX = 30
    local posY = self.contentBg:getContentSize().height-20

    local iconBgSp = CCSprite:createWithSpriteFrameName("equipTree_iconBg2.png")
    iconBgSp:setAnchorPoint(ccp(0,1))
    iconBgSp:setPosition(posX,posY)
    self.contentBg:addChild(iconBgSp)

    local techCfg = redEquipVoApi:getTreeTechCfg(self.class,self.techId)
    if techCfg.icon1 then
        local iconSp1 = CCSprite:createWithSpriteFrameName(techCfg.icon1)
        iconBgSp:addChild(iconSp1,1+techCfg.layer1)
        if techCfg.icon2 then
            iconSp1:setPosition(38,110-42)
            iconSp1:setScale(0.75)
        else
            iconSp1:setPosition(getCenterPoint(iconBgSp))
        end
    end
    if techCfg.icon2 then
        local iconSp2 = CCSprite:createWithSpriteFrameName(techCfg.icon2)
        iconSp2:setPosition(72,110-70)
        iconBgSp:addChild(iconSp2,1+techCfg.layer2)
        iconSp2:setScale(0.75)
    end

    local levelBgSp = CCSprite:createWithSpriteFrameName("equipTree_numBg.png")
    levelBgSp:setAnchorPoint(ccp(0.5,1))
    levelBgSp:setPosition(iconBgSp:getContentSize().width/2,15)
    iconBgSp:addChild(levelBgSp,1)

    local levelLb = GetTTFLabelWrap(redEquipVoApi:getTechLevel(self.class,self.techId).."/"..techCfg.maxLv,G_t5,CCSizeMake(levelBgSp:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    levelLb:setPosition(getCenterPoint(levelBgSp))
    levelBgSp:addChild(levelLb)

    local nameStr = redEquipVoApi:getTreeTechName(self.class,self.techId)
    local nowLv = redEquipVoApi:getTechLevel(self.class,self.techId)
    local checkMaxLevel = false
    local nextLv = nowLv+1
    if nowLv>=techCfg.maxLv then
        checkMaxLevel = true
        nameStr = nameStr.." ("..getlocal("donatePointMax")..")"
    else
        nameStr = nameStr.." "..G_LV()..nowLv.."->"..nextLv
    end

    local nameLb = GetTTFLabelWrap(nameStr,G_t5,CCSizeMake(self.dialogWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(iconBgSp:getPositionX()+iconBgSp:getContentSize().width+15,iconBgSp:getPositionY())
    self.contentBg:addChild(nameLb)

    posY = posY - nameLb:getContentSize().height - 10

    local unLockCfg = redEquipVoApi:getTreeCfg(self.class)
    local rangeLb = GetTTFLabelWrap(getlocal("seTechTree_effectRange"..unLockCfg.effectNeed),G_t5,CCSizeMake(self.dialogWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    rangeLb:setAnchorPoint(ccp(0,1))
    rangeLb:setPosition(nameLb:getPositionX(),posY)
    rangeLb:setColor(G_ColorEquipGreen)
    self.contentBg:addChild(rangeLb)

    posY = posY - rangeLb:getContentSize().height - 10

    local attUp = redEquipVoApi:getTechAttUp(self.class,self.techId)
    local attUpNext = redEquipVoApi:getTechAttUp(self.class,self.techId,1)
    local showAttUp = superEquipVoApi:getEquipAttUpForShow(attUp or {})
    local showAttUpNext = superEquipVoApi:getEquipAttUpForShow(attUpNext or {})
    for k,v in pairs(showAttUp) do
        local attNameLb=GetTTFLabel(getlocal("superEquip_attUp_"..v[1]),G_t4)
        attNameLb:setAnchorPoint(ccp(0,1))
        attNameLb:setPosition(nameLb:getPositionX(),posY)
        self.contentBg:addChild(attNameLb)

        local attLbAdd=GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_t5)
        attLbAdd:setAnchorPoint(ccp(0,1))
        attLbAdd:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width + 5,posY)
        self.contentBg:addChild(attLbAdd)

        if checkMaxLevel~=true then
            local attLbAddNext=GetTTFLabel(" -> "..redEquipVoApi:getEffectValueStr(showAttUpNext[k][1],showAttUpNext[k][2]),G_t5)
            attLbAddNext:setAnchorPoint(ccp(0,1))
            attLbAddNext:setPosition(attLbAdd:getPositionX()+attLbAdd:getContentSize().width + 5,posY)
            attLbAddNext:setColor(G_ColorEquipGreen)
            self.contentBg:addChild(attLbAddNext)
        end

        posY = posY - attNameLb:getContentSize().height - 5
    end
    if posY>(iconBgSp:getPositionY() - iconBgSp:getContentSize().height) then
        posY = iconBgSp:getPositionY() - iconBgSp:getContentSize().height
    end

    posY = posY - G_getLS(50,30)

    local propIconHeight = 80
    local canUpgrade = true
    local nextLv = nowLv+1
    local costProp = checkMaxLevel==true and {} or FormatItem(redEquipVoApi:getTechUpgradeCostProp(self.class,self.techId,nextLv),nil,true)
    local costPropNum = SizeOfTable(costProp)
    local resPosXTb = G_getIconSequencePosx(2,120,self.contentBg:getContentSize().width/2,costPropNum)
        
    local titleBgSp = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
    titleBgSp:setAnchorPoint(ccp(0.5,1))
    titleBgSp:setPosition(self.dialogWidth/2,posY)
    self.contentBg:addChild(titleBgSp)

    posY = posY - titleBgSp:getContentSize().height - 35

    local costFontLb = GetTTFLabelWrap(getlocal("alien_tech_consume_material"),G_t4,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    costFontLb:setAnchorPoint(ccp(0.5,0.5))
    costFontLb:setPosition(titleBgSp:getContentSize().width/2,titleBgSp:getContentSize().height/2+5)
    titleBgSp:addChild(costFontLb) 

    if costPropNum<=0 then
        local noContentLb = GetTTFLabelWrap(getlocal("alliance_info_content"),G_t5,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        noContentLb:setAnchorPoint(ccp(0.5,1))
        noContentLb:setPosition(self.contentBg:getContentSize().width/2,posY)
        self.contentBg:addChild(noContentLb) 
    end

    local useGems = 0
    local costTmp = {}
    for k,v in pairs(costProp) do
        local hasNum = bagVoApi:getItemNumId(v.id)
        local costNum = v.num
        v.num = bagVoApi:getItemNumId(v.id)
        local iconSp = G_getItemIcon(v,propIconHeight,true,self.layerNum+1)
        iconSp:setAnchorPoint(ccp(0.5,1))
        iconSp:setPosition(resPosXTb[k],posY)
        iconSp:setTouchPriority(-(self.layerNum-1)*20-5)
        self.contentBg:addChild(iconSp)

        local numLb = GetTTFLabelWrap(FormatNumber(v.num).."/"..FormatNumber(costNum),20,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        numLb:setAnchorPoint(ccp(0.5,1))
        numLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-propIconHeight-5)
        self.contentBg:addChild(numLb)

        if hasNum<costNum then
            numLb:setColor(G_ColorRedFlower)
            useGems = useGems + bagVoApi:getPropGemCost(v.key)*(costNum-hasNum)
            costTmp[v.key] = hasNum
        else
            costTmp[v.key] = costNum
        end
    end

    if checkMaxLevel==true then
        local maxLvLb = GetTTFLabelWrap(getlocal("alien_tech_level_max_title"),G_t4,CCSizeMake(self.dialogWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        maxLvLb:setAnchorPoint(ccp(0.5,0.5))
        maxLvLb:setPosition(self.dialogWidth/2,-45)
        maxLvLb:setColor(G_notOwnedColor)
        self.contentBg:addChild(maxLvLb)
    else
        local function upgradeHandler()
            PlayEffect(audioCfg.mouseClick)
            if redEquipVoApi:checkTechUnlock(self.class,self.techId)==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30050"),28)
                do return end
            end
            if checkMaxLevel==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30051"),28)
                do return end
            end
            local function upgradeCallBack(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                    for k,v in pairs(costTmp) do
                        bagVoApi:useItemNumId(tonumber(RemoveFirstChar(k)),v)
                    end
                    -- if useGems > 0 then
                    --     playerVoApi:setGems(playerVoApi:getGems() - useGems)
                    -- end
                    self:refreshContent()
                    self.upgradeFlag = true
                end
            end
            local function confirm()
                socketHelper:redEquipTechUpgrade(upgradeCallBack,self.class,self.techId)
            end
            local function cancleHandler()
                self.upgradeFlag = false
                self:close()
                G_goToDialog2New("superEquip",3,true)
                superEquipVoApi:showGetEquipDialog(5,nil,1)
            end
            if useGems>0 then
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cancleHandler,getlocal("dialog_title_prompt"),getlocal("seTechTree_no_prop1"),nil,self.layerNum+1)
                -- smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cancleHandler,getlocal("dialog_title_prompt"),getlocal("seTechTree_no_prop",{useGems}),nil,self.layerNum+1,nil,nil,confirm,getlocal("seTechTree_no_prop_btn"),getlocal("confirm"),true)
            else
                confirm()
            end
        end
        local upgradeItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",upgradeHandler,nil,getlocal("upgradeBuild"),20)
        upgradeItem:setAnchorPoint(ccp(0.5,0.5))
        -- upgradeItem:setScale(0.7)
        upgradeItem:setPosition(ccp(self.dialogWidth/2,-50))
        upgradeItem:setEnabled(canUpgrade)

        local btnMenu=CCMenu:createWithItem(upgradeItem)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
        btnMenu:setPosition(ccp(0,0))
        self.contentBg:addChild(btnMenu)
    end
end

function seTechUpgradeSD:dispose()

    if self.upgradeFlag==true then
        if self.parent and self.parent.initContent then
            self.parent:initContent()
        end
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
end




