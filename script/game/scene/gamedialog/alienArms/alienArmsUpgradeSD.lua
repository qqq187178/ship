
-- 异星军备 主干战略升级小面板
alienArmsUpgradeSD=smallDialog:new()
function alienArmsUpgradeSD:new(armsId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 680

    nc.armsId = armsId
    nc.upgradeFlag = false

    spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
    return nc
end

function alienArmsUpgradeSD:init(layerNum,parent,closeCallBack)

    self.layerNum=layerNum
    self.closeCallBack = closeCallBack
    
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
        self:closeNew()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(alienArmsVoApi:getArmsName(self.armsId),G_t4)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    self:refreshContent()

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

function alienArmsUpgradeSD:refreshContent()

    if self.blackBg then
        self.blackBg:removeFromParentAndCleanup(true)
        self.blackBg = nil
    end

    self.blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-90-50))
    self.blackBg:setAnchorPoint(ccp(0.5,1))
    self.blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-50))
    self.blackBg:setOpacity(0)
    self.bgLayer:addChild(self.blackBg)

    local bgWidth = self.blackBg:getContentSize().width
    local bgHeight = self.blackBg:getContentSize().height

    local diffY = 10
    local posX = 30
    local posY = bgHeight - diffY*2

    local iconBgSp=CCSprite:createWithSpriteFrameName(alienArmsVoApi:getArmsIconBgPicName(self.armsId))
    iconBgSp:setAnchorPoint(ccp(0,1))
    iconBgSp:setPosition(posX,posY)
    self.blackBg:addChild(iconBgSp,1)

    local iconSp=CCSprite:createWithSpriteFrameName(alienArmsVoApi:getArmsIconPicName(self.armsId))
    iconSp:setPosition(getCenterPoint(iconBgSp))
    iconBgSp:addChild(iconSp,1)

    posY = posY - iconBgSp:getContentSize().height - diffY*2

    local level = alienArmsVoApi:getArmsLevel(self.armsId)

    local levelStr = G_LV()..level
    local checkMaxLevel = alienArmsVoApi:checkArmsMaxLevel(self.armsId)
    if checkMaxLevel==true then
        levelStr = levelStr.." ("..getlocal("donatePointMax")..")"
    else
        levelStr = levelStr.." -> "..G_LV()..(level+1)
    end
    local lvUpLb = GetTTFLabelWrap(levelStr,G_t5,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    lvUpLb:setAnchorPoint(ccp(0,0.5))
    lvUpLb:setPosition(iconBgSp:getPositionX()+iconBgSp:getContentSize().width+15,iconBgSp:getPositionY()-iconBgSp:getContentSize().height/2)
    self.blackBg:addChild(lvUpLb)

    local armsCfg = alienArmsVoApi:getArmsCfg(self.armsId)
    if armsCfg==nil then
        do return end
    end
    if alienArmsVoApi:getArmsIsUnlock(self.armsId)==false then
        lvUpLb:setPositionY(iconBgSp:getPositionY()-lvUpLb:getContentSize().height/2)

        local needStr = alienArmsVoApi:getStepUnlockNeedStr(armsCfg)
        for k,v in pairs(needStr) do
            local needStrLb = GetTTFLabelWrap(v.text,G_getLS(G_t5,16),CCSizeMake(bgWidth-posX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            needStrLb:setAnchorPoint(ccp(0,1))
            needStrLb:setPosition(lvUpLb:getPositionX(),lvUpLb:getPositionY()-lvUpLb:getContentSize().height/2-diffY*k-(k-1)*needStrLb:getContentSize().height)
            needStrLb:setColor(G_ColorRedFlower)
            self.blackBg:addChild(needStrLb)
            if v.flag==true then
                needStrLb:setColor(G_ColorEquipGreen)
            else
                needStrLb:setColor(G_ColorRedFlower)
            end
        end
    end

    local tvHeight = posY
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    tvBg:setContentSize(CCSize(bgWidth,tvHeight))
    tvBg:setAnchorPoint(ccp(0.5,1))
    tvBg:setPosition(bgWidth/2,posY)
    self.blackBg:addChild(tvBg)

    local posXTb = {bgWidth/3,bgWidth*2/3}
    local widthTb = {bgWidth/2,bgWidth/2}
    local strTb = {getlocal("newhero_hero_detail"),getlocal("accessory_attChange")}
    for k,v in pairs(strTb) do
        local strLb  = GetTTFLabelWrap(v,G_t4,CCSizeMake(widthTb[k],0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        strLb:setAnchorPoint(ccp(0.5,1))
        strLb:setPosition(posXTb[k],tvHeight - 7)
        tvBg:addChild(strLb,1)
    end

    posY = posY - tvHeight - diffY 
    
    local cellWidth = bgWidth-posX*2
    local cellHeight = 65
    local cellNum = SizeOfTable(armsCfg.attType)
    local diffX = 8
    local listTv
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local index = idx + 1
            local buffId = armsCfg.attType[index]
            local buffCfg = buffEffectCfg[buffId]
            if buffCfg then
                if buffId == 302 or buffId == 303 or buffId == 225 or buffId == 226 then
                    G_addSp(cell,ccp(posX,cellHeight/2),"purpleBg.png",{anchorCcp=ccp(0,0.5),scale=0.5,childNum=0})
                end

                local iconSp = CCSprite:createWithSpriteFrameName(buffCfg.icon)
                iconSp:setAnchorPoint(ccp(0,0.5))
                iconSp:setPosition(posX,cellHeight/2)
                iconSp:setScale(50/iconSp:getContentSize().height)
                cell:addChild(iconSp)

                local nameLb  = GetTTFLabelWrap(getlocal(buffCfg.name),G_t5,CCSizeMake(widthTb[1]/2,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                nameLb:setAnchorPoint(ccp(0.5,0.5))
                nameLb:setPosition(posXTb[1],cellHeight/2)
                cell:addChild(nameLb)

                if alienArmsVoApi:checkArmsMaxLevel(self.armsId)==true then
                    local maxValueStr = alienArmsVoApi:getArmsAttValue(self.armsId,level,index)
                    local maxValueLb  = GetTTFLabelWrap(alienArmsVoApi:getBuffValueStr(buffId,maxValueStr).." ("..getlocal("donatePointMax")..")",G_t5,CCSizeMake(widthTb[1]/2,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    maxValueLb:setAnchorPoint(ccp(0.5,0.5))
                    maxValueLb:setPosition(posXTb[2],cellHeight/2)
                    maxValueLb:setColor(G_ColorEquipGreen)
                    cell:addChild(maxValueLb)
                else

                    local arrowSp = CCSprite:createWithSpriteFrameName("alienTechArrow.png")
                    arrowSp:setAnchorPoint(ccp(0.5,0.5))
                    arrowSp:setPosition(posXTb[2]+2,cellHeight/2)
                    cell:addChild(arrowSp)
                    
                    local oldValueStr = alienArmsVoApi:getArmsAttValue(self.armsId,level,index)
                    local oldValueLb  = GetTTFLabelWrap(alienArmsVoApi:getBuffValueStr(buffId,oldValueStr),G_t5,CCSizeMake((widthTb[1]-arrowSp:getContentSize().width-diffX*2)/2,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
                    oldValueLb:setAnchorPoint(ccp(1,0.5))
                    oldValueLb:setPosition(arrowSp:getPositionX()-arrowSp:getContentSize().width/2-diffX,cellHeight/2)
                    cell:addChild(oldValueLb)

                    local nextValueStr = alienArmsVoApi:getArmsAttValue(self.armsId,level+1,index)
                    local nextValueLb  = GetTTFLabelWrap(alienArmsVoApi:getBuffValueStr(buffId,nextValueStr),G_t5,CCSizeMake((widthTb[1]-arrowSp:getContentSize().width-diffX*2)/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    nextValueLb:setAnchorPoint(ccp(0,0.5))
                    nextValueLb:setPosition(arrowSp:getPositionX()+arrowSp:getContentSize().width/2+diffX,cellHeight/2)
                    cell:addChild(nextValueLb)
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(tvBg:getContentSize().width,170),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(0,tvBg:getContentSize().height-220)
    listTv:setMaxDisToBottomOrTop(80)
    tvBg:addChild(listTv)

    local propIconHeight = 80
    local canUpgrade = true
    local costProp = checkMaxLevel==true and {} or FormatItem(alienArmsVoApi:getUpgradeCostProp(self.armsId,level))
    local costPropNum = SizeOfTable(costProp)
    local resPosXTb = G_getIconSequencePosx(1,120,posX+propIconHeight/2,costPropNum)
        
    local titleBgSp = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
    titleBgSp:setAnchorPoint(ccp(0.5,1))
    titleBgSp:setPosition(bgWidth/2,propIconHeight+30+50+diffY)
    tvBg:addChild(titleBgSp)

    local costFontLb = GetTTFLabelWrap(getlocal("alien_tech_consume_material"),G_t4,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    costFontLb:setAnchorPoint(ccp(0.5,0.5))
    costFontLb:setPosition(titleBgSp:getContentSize().width/2,titleBgSp:getContentSize().height/2+5)
    titleBgSp:addChild(costFontLb) 

    if costPropNum<=0 then
        local noContentLb = GetTTFLabelWrap(getlocal("alliance_info_content"),G_t5,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noContentLb:setAnchorPoint(ccp(0.5,0.5))
        noContentLb:setPosition(tvBg:getContentSize().width/2,propIconHeight)
        tvBg:addChild(noContentLb) 
    end

    for k,v in pairs(costProp) do
        local costNum = v.num
        v.num = alienArmsVoApi:getResNumFromBg(v.key)
        local iconSp = G_getItemIcon(v,propIconHeight,true,self.layerNum+1)
        iconSp:setAnchorPoint(ccp(0.5,1))
        iconSp:setPosition(resPosXTb[k],titleBgSp:getPositionY()-titleBgSp:getContentSize().height - diffY-5)
        iconSp:setTouchPriority(-(self.layerNum-1)*20-5)
        tvBg:addChild(iconSp)

        local numLb = GetTTFLabelWrap(FormatNumber(v.num).."/"..FormatNumber(costNum),20,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        numLb:setAnchorPoint(ccp(0.5,1))
        numLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-propIconHeight-5)
        tvBg:addChild(numLb)

        if v.num<costNum then
            numLb:setColor(G_ColorRedFlower)
            canUpgrade = false
        end
    end

    if alienArmsVoApi:checkArmsMaxLevel(self.armsId)==true then
        local maxLvLb = GetTTFLabelWrap(getlocal("alien_tech_level_max_title"),G_t4,CCSizeMake(self.dialogWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        maxLvLb:setAnchorPoint(ccp(0.5,0.5))
        maxLvLb:setPosition(self.dialogWidth/2,-45)
        maxLvLb:setColor(G_notOwnedColor)
        self.blackBg:addChild(maxLvLb)
    else
        local function upgradeHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if alienArmsVoApi:getArmsIsUnlock(self.armsId)==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30050"),28)
                do return end
            end
            if checkMaxLevel==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30051"),28)
                do return end
            end
            if canUpgrade==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30053"),28)
                do return end
            end
            local function upgradeCallBack(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                    self.upgradeFlag = true
                    if armsCfg.step~=nil and alienArmsVoApi:checkUnlockBranch(armsCfg.group)==true then
                        eventDispatcher:dispatchEvent("guid.alienArms.start")
                        self:closeNew()
                    else
                        self:refreshContent()
                    end
                end
            end
            if armsCfg.step~=nil then
                socketHelper:alienArmsUpgrade(upgradeCallBack,armsCfg.group,self.armsId,armsCfg.step)
            else
                socketHelper:alienArmsBranchUpgrade(upgradeCallBack,armsCfg.group,self.armsId)
            end
        end
        local upgradeItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",upgradeHandler,nil,getlocal("upgradeBuild"),G_getLS(22,18))
        upgradeItem:setAnchorPoint(ccp(0.5,0.5))
        upgradeItem:setPosition(ccp(self.dialogWidth/2,-45))
        upgradeItem:setEnabled(canUpgrade)

        local btnMenu=CCMenu:createWithItem(upgradeItem)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
        btnMenu:setPosition(ccp(0,0))
        self.blackBg:addChild(btnMenu)
    end
end

function alienArmsUpgradeSD:closeNew()
    if self.closeCallBack and self.upgradeFlag==true then
        self.closeCallBack()
    end
    self:close()
end

function alienArmsUpgradeSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
end




