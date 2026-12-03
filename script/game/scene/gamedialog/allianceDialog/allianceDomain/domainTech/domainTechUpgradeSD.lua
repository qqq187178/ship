
-- 海域科技 个人科技 升级
domainTechUpgradeSD=smallDialog:new()
function domainTechUpgradeSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 650

    spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
    return nc
end

function domainTechUpgradeSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
end

function domainTechUpgradeSD:init(layerNum,parent,techKey)

    self.layerNum = layerNum
    self.parent = parent
    self.techKey = techKey
    self.isUseMoveAmi = true
    self.closeUseAmi = true
    self.bgSize = nil
        
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    local function close()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        self:closeNew()
    end
    self.closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    self.closeBtnItem:setPosition(0,0)
    self.closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(self.closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.dialogWidth-self.closeBtnItem:getContentSize().width,self.dialogHeight-self.closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)
    
    self.titleLb=GetTTFLabel(domainTechVoApi:getTechNameStr(self.techKey),G_getLS(22,18))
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

    self:show()
end

function domainTechUpgradeSD:initContent()

    if self.blackBg then
        self.blackBg:removeFromParentAndCleanup(true)
        self.blackBg = nil
    end

    local techLv = domainTechVoApi:getTechLevel(self.techKey)
    local techCfg = domainTechVoApi:getTechCfg(self.techKey)
    local isMaxLv = techLv >= techCfg.maxLv and true or false

    if isMaxLv==true then
        self.dialogHeight = 320
        self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
        self.closeBtn:setPosition(ccp(self.dialogWidth-self.closeBtnItem:getContentSize().width,self.dialogHeight-self.closeBtnItem:getContentSize().height))
        self.titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    end

    self.blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-90-50))
    self.blackBg:setAnchorPoint(ccp(0.5,1))
    self.blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-50))
    self.blackBg:setOpacity(0)
    self.bgLayer:addChild(self.blackBg)

    local bgWidth = self.blackBg:getContentSize().width
    local bgHeight = self.blackBg:getContentSize().height

    local iconSp = domainTechVoApi:getIconSp(self.techKey,nil,true)
    iconSp:setAnchorPoint(ccp(0,1))
    iconSp:setPosition(20,bgHeight-(isMaxLv==true and 30 or 15))
    self.blackBg:addChild(iconSp)

    local levelLb = GetTTFLabel(techLv.."/"..techCfg.maxLv,G_getLS(20,16))
    levelLb:setAnchorPoint(ccp(0.5,1))
    levelLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width/2,iconSp:getPositionY()-iconSp:getContentSize().height-10)
    self.blackBg:addChild(levelLb)

    local techDescLb = GetTTFLabelWrap(domainTechVoApi:getTechDescStr(self.techKey,techLv),G_getLS(20,16),CCSizeMake(bgWidth-(iconSp:getPositionX()+iconSp:getContentSize().width+20),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    techDescLb:setAnchorPoint(ccp(0,1))
    techDescLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+10,iconSp:getPositionY())
    self.blackBg:addChild(techDescLb)

    local effectFontLb = GetTTFLabelWrap(getlocal("domainTech_upgradeEffect"),G_getLS(20,16),CCSizeMake(G_getLS(100,130),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    effectFontLb:setAnchorPoint(ccp(0,0))
    effectFontLb:setPosition(techDescLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height)
    self.blackBg:addChild(effectFontLb)

    local nowEffectLb = GetTTFLabel(domainTechVoApi:getTechEffectStr(self.techKey,techLv),G_getLS(20,16))
    nowEffectLb:setAnchorPoint(ccp(0,0.5))
    nowEffectLb:setPosition(effectFontLb:getPositionX()+effectFontLb:getContentSize().width+10,effectFontLb:getPositionY()+effectFontLb:getContentSize().height/2)
    self.blackBg:addChild(nowEffectLb)

    if isMaxLv==false then
        local arrowSp = CCSprite:createWithSpriteFrameName("eliteShip_arrow.png")
        arrowSp:setAnchorPoint(ccp(0,0.5))
        arrowSp:setPosition(nowEffectLb:getPositionX()+nowEffectLb:getContentSize().width+10,nowEffectLb:getPositionY())
        self.blackBg:addChild(arrowSp)

        local nextLvLb = GetTTFLabel(domainTechVoApi:getTechEffectStr(self.techKey,techLv+1),G_getLS(20,16))
        nextLvLb:setAnchorPoint(ccp(0,0.5))
        nextLvLb:setPosition(arrowSp:getPositionX()+arrowSp:getContentSize().width+10,arrowSp:getPositionY())
        self.blackBg:addChild(nextLvLb)
    else
        local maxSp = CCSprite:createWithSpriteFrameName("eliteShip_max.png")
        maxSp:setAnchorPoint(ccp(0,0.5))
        maxSp:setPosition(nowEffectLb:getPositionX()+nowEffectLb:getContentSize().width+20,nowEffectLb:getPositionY())
        self.blackBg:addChild(maxSp)
    end

    if techCfg.initUesCd then
        local effectUpgradeLb = GetTTFLabelWrap(getlocal("domainTech_cdTime2",{GetTimeStr(domainTechVoApi:getPersonTechCdTime(self.techKey))}),G_getLS(20,16),CCSizeMake(techDescLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        effectUpgradeLb:setAnchorPoint(ccp(0,1))
        effectUpgradeLb:setPosition(techDescLb:getPositionX(),levelLb:getPositionY())
        self.blackBg:addChild(effectUpgradeLb)
    end

    if isMaxLv==false then
        local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
        contentBg:setContentSize(CCSize(bgWidth,levelLb:getPositionY()-levelLb:getContentSize().height-20))
        contentBg:setAnchorPoint(ccp(0.5,1))
        contentBg:setPosition(bgWidth/2,levelLb:getPositionY()-levelLb:getContentSize().height-20)
        self.blackBg:addChild(contentBg)

        local teamTitleBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
        teamTitleBg:setAnchorPoint(ccp(0.5,1))
        teamTitleBg:setPosition(contentBg:getContentSize().width/2,contentBg:getContentSize().height-1)
        contentBg:addChild(teamTitleBg)

        local upgradeNeedLb = GetTTFLabelWrap(getlocal("domainTech_upgradeNeed"),G_getLS(22,18),CCSizeMake(teamTitleBg:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        upgradeNeedLb:setAnchorPoint(ccp(0.5,0.5))
        upgradeNeedLb:setPosition(teamTitleBg:getContentSize().width/2,teamTitleBg:getContentSize().height/2)
        teamTitleBg:addChild(upgradeNeedLb)

        local upgradeNeedTb = domainTechVoApi:getPersonTechUpgradeNeed(self.techKey)
        local iconHeight = 60
        local cellWidth = contentBg:getContentSize().width
        local cellHeight = #upgradeNeedTb*(iconHeight+30)
        local posX, posY = 20, cellHeight-10
        local needOk = true
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return 1
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(cellWidth,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local function addGotoBtn(goType, key, tPosX, tPosY)
                    local function gotoHandler()
                        if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            if goType=="tech" then
                                if domainTechVoApi:getType(key)=="t" then
                                    self:close()
                                    G_closeAllCommonDialog()
                                    domainTechVoApi:showDomainTechMainDialog(3)
                                else
                                    local layerNum = self.layerNum
                                    parent = self.parent
                                    self:close()
                                    domainTechVoApi:showTechUpgradeSmallDialog(layerNum,parent,key)
                                end
                            else
                                self:close()
                                G_closeAllCommonDialog()
                                fireLandVoApi:showFireLandMainDialog(3)
                            end
                        end
                    end

                    local clickBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),gotoHandler)
                    clickBgSp:setContentSize(CCSize(cellWidth,iconHeight+30))
                    clickBgSp:setAnchorPoint(ccp(0,1))
                    clickBgSp:setPosition(tPosX, tPosY)
                    clickBgSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                    clickBgSp:setOpacity(0)
                    cell:addChild(clickBgSp)

                    local gotoSp=CCSprite:createWithSpriteFrameName("alienArms_arrow1.png")
                    gotoSp:setAnchorPoint(ccp(1,0.5))
                    gotoSp:setPosition(clickBgSp:getContentSize().width-35,clickBgSp:getContentSize().height/2+15)
                    clickBgSp:addChild(gotoSp)
                end

                for k,v in pairs(upgradeNeedTb) do
                    if v[1]=="total" then -- 此类型科技总等级
                        local iconSp = CCSprite:createWithSpriteFrameName("domainTech_treeIcon"..v[2]..".png")
                        iconSp:setAnchorPoint(ccp(0,1))
                        iconSp:setPosition(posX,posY)
                        iconSp:setScale(iconHeight/iconSp:getContentSize().height)
                        cell:addChild(iconSp,2)

                        local iconBgSp = CCSprite:createWithSpriteFrameName("domainTech_techBg.png")
                        iconBgSp:setAnchorPoint(ccp(0.5,0.5))
                        iconBgSp:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconSp:getScale()/2,iconSp:getPositionY()-iconSp:getContentSize().height*iconSp:getScale()/2)
                        iconBgSp:setScale(iconHeight/iconBgSp:getContentSize().height)
                        cell:addChild(iconBgSp,1)

                        local nameLb = GetTTFLabelWrap(getlocal("domainTech_needTechTotal",{getlocal("domainTech_person_btn"..v[2])}),G_getLS(19,16),CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                        nameLb:setAnchorPoint(ccp(0,0.5))
                        nameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconSp:getScale()+20,iconSp:getPositionY()-iconSp:getContentSize().height*iconSp:getScale()/2)
                        cell:addChild(nameLb)

                        local numLb = GetTTFLabelWrap(v[5].."/"..v[3],G_getLS(18,16),CCSizeMake(90,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                        numLb:setAnchorPoint(ccp(0,0.5))
                        numLb:setPosition(nameLb:getPositionX()+nameLb:getContentSize().width+20,nameLb:getPositionY())
                        cell:addChild(numLb)

                        local checkSp = nil
                        if v[4]==true then
                            checkSp = CCSprite:createWithSpriteFrameName("aD_iconCheck.png")
                        else
                            numLb:setColor(G_ColorRedFlower)
                            needOk = false
                            checkSp = CCSprite:createWithSpriteFrameName("aD_iconFault.png")
                        end
                        checkSp:setAnchorPoint(ccp(0,0.5))
                        checkSp:setPosition(numLb:getPositionX()+numLb:getContentSize().width+20,nameLb:getPositionY())
                        cell:addChild(checkSp)

                    elseif v[1]=="tech" then -- 科技
                        local iconSp = domainTechVoApi:getIconSp(v[2],nil,true)
                        iconSp:setAnchorPoint(ccp(0,1))
                        iconSp:setPosition(posX,posY)
                        iconSp:setScale(iconHeight/iconSp:getContentSize().height)
                        cell:addChild(iconSp)

                        local nameLb = GetTTFLabelWrap(domainTechVoApi:getTechNameStr(v[2]),G_getLS(19,16),CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                        nameLb:setAnchorPoint(ccp(0,0.5))
                        nameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconSp:getScale()+20,iconSp:getPositionY()-iconSp:getContentSize().height*iconSp:getScale()/2)
                        cell:addChild(nameLb)

                        local levelLb = GetTTFLabelWrap(G_LV()..v[3],G_getLS(18,16),CCSizeMake(90,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                        levelLb:setAnchorPoint(ccp(0,0.5))
                        levelLb:setPosition(nameLb:getPositionX()+nameLb:getContentSize().width+20,nameLb:getPositionY())
                        cell:addChild(levelLb)

                        local checkSp = nil
                        if v[4]==true then
                            checkSp = CCSprite:createWithSpriteFrameName("aD_iconCheck.png")
                        else
                            levelLb:setColor(G_ColorRedFlower)
                            needOk = false
                            checkSp = CCSprite:createWithSpriteFrameName("aD_iconFault.png")

                            addGotoBtn(v[1], v[2], posX, posY)
                        end
                        checkSp:setAnchorPoint(ccp(0,0.5))
                        checkSp:setPosition(levelLb:getPositionX()+levelLb:getContentSize().width+20,nameLb:getPositionY())
                        cell:addChild(checkSp)
                    else -- 道具材料
                        local iconSp = G_getItemIcon(v[2],nil,true,self.layerNum+1)
                        local iconScale = iconHeight/iconSp:getContentSize().height
                        iconSp:setScale(iconScale)
                        iconSp:setAnchorPoint(ccp(0,1))
                        iconSp:setPosition(posX,posY)
                        iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                        cell:addChild(iconSp)

                        local nameLb = GetTTFLabelWrap(v[2].name,G_getLS(19,16),CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                        nameLb:setAnchorPoint(ccp(0,0.5))
                        nameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconSp:getScale()+20,iconSp:getPositionY()-iconSp:getContentSize().height*iconSp:getScale()/2)
                        cell:addChild(nameLb)

                        local resNum = bagVoApi:getItemNumId(v[2].id)
                        local numLb = GetTTFLabelWrap(FormatNumber(resNum).."/"..FormatNumber(v[2].num),G_getLS(18,16),CCSizeMake(90,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                        numLb:setAnchorPoint(ccp(0,0.5))
                        numLb:setPosition(nameLb:getPositionX()+nameLb:getContentSize().width+20,nameLb:getPositionY())
                        cell:addChild(numLb)

                        local checkSp = nil
                        if v[4]==false then
                            numLb:setColor(G_ColorRedFlower)
                            needOk = false
                            checkSp = CCSprite:createWithSpriteFrameName("aD_iconFault.png")

                            addGotoBtn("prop", nil, posX, posY)
                        else
                            checkSp = CCSprite:createWithSpriteFrameName("aD_iconCheck.png")
                        end
                        checkSp:setAnchorPoint(ccp(0,0.5))
                        checkSp:setPosition(numLb:getPositionX()+numLb:getContentSize().width+20,nameLb:getPositionY())
                        cell:addChild(checkSp)
                    end

                    local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("ladder_rank_cell_line.png",CCRect(39, 1, 1, 1),function()end)
                    lineSp:setContentSize(CCSizeMake(cellWidth,lineSp:getContentSize().height))
                    lineSp:setAnchorPoint(ccp(0.5,0))
                    lineSp:setPosition(cellWidth/2,posY-iconHeight-15)
                    cell:addChild(lineSp)

                    posY = posY - iconHeight - 30
                end
                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd=LuaEventHandler:createHandler(tvCallBack)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,teamTitleBg:getPositionY()-teamTitleBg:getContentSize().height-10),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        self.tv:setPosition(0,5)
        contentBg:addChild(self.tv)
        self.tv:setMaxDisToBottomOrTop(80)

        local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
        topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        topForbidSp:setAnchorPoint(ccp(0.5, 0))
        topForbidSp:setPosition(contentBg:getContentSize().width/2,contentBg:getContentSize().height-25)
        topForbidSp:setVisible(false)
        contentBg:addChild(topForbidSp)

        local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
        bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
        bottomForbidSp:setPosition(contentBg:getContentSize().width/2,0)
        bottomForbidSp:setVisible(false)
        contentBg:addChild(bottomForbidSp)

        local function close()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            self:closeNew()
        end
        local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), close)
        topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        topForbidSp:setAnchorPoint(ccp(0.5, 0))
        topForbidSp:setPosition(self.blackBg:getContentSize().width/2,self.blackBg:getContentSize().height+55)
        topForbidSp:setVisible(false)
        self.blackBg:addChild(topForbidSp)

        local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), close)
        bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
        bottomForbidSp:setPosition(self.blackBg:getContentSize().width/2,-90)
        bottomForbidSp:setVisible(false)
        self.blackBg:addChild(bottomForbidSp)

        local function operateHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    self.upgradeFlag = true
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                    self:initContent()
                end
            end
            socketHelper:domainTechPersonLevelUp(requestCallBack,self.techKey)
        end
        local operateItem = GetButtonItem("dailyTask3_btn.png", "dailyTask3_btnDown.png", "dailyTask3_btnDown.png",operateHandler,11,getlocal("upgradeBuild"),G_getLS(22,16))
        operateItem:setAnchorPoint(ccp(0.5,1))
        operateItem:setPosition(contentBg:getContentSize().width/2, -20)
        operateItem:setEnabled(needOk)

        local operateMenu = CCMenu:createWithItem(operateItem)
        operateMenu:setPosition(0,0)
        operateMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        contentBg:addChild(operateMenu)
    else
        local isMaxPromptLb = GetTTFLabelWrap(getlocal("show_tip_maxlevel"),25,CCSizeMake(bgWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        isMaxPromptLb:setAnchorPoint(ccp(0.5,0.5))
        isMaxPromptLb:setPosition(bgWidth/2,-35)
        isMaxPromptLb:setColor(G_ColorRedFlower)
        self.blackBg:addChild(isMaxPromptLb)
    end
end

function domainTechUpgradeSD:closeNew()
    if self.upgradeFlag==true then
        if self.parent and self.parent.refreshContent then
            self.parent:refreshContent()
        end
        eventDispatcher:dispatchEvent("domainTech.quick.refresh",{})
    end
    self:close()
end


