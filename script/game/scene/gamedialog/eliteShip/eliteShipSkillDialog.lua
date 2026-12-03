-- 精英战舰 精锐技能 图鉴界面
eliteShipSkillDialog=commonDialog:new()

function eliteShipSkillDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/mergedShopImages.plist")
    spriteController:addTexture("public/mergedShopImages.pvr.ccz")
    return nc
end

function eliteShipSkillDialog:initTableView()

    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)

    local topBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("mergedShop_topBg.png",CCRect(45, 30, 10, 10), function()end)
    topBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-30, 90))
    topBgSp:setAnchorPoint(ccp(0.5,1))
    topBgSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90)
    self.bgLayer:addChild(topBgSp, 1)

    local topDescLb = GetTTFLabelWrap(getlocal("eliteShip_skillTopDesc"),G_getLS(20,16),CCSizeMake(topBgSp:getContentSize().width-15-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    topDescLb:setAnchorPoint(ccp(0,0.5))
    topDescLb:setPosition(15,topBgSp:getContentSize().height/2)
    topBgSp:addChild(topDescLb,1)

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-30,topBgSp:getPositionY()-topBgSp:getContentSize().height-5-20))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,topBgSp:getPositionY()-topBgSp:getContentSize().height-5)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {getlocal("eliteShip_skillDesc1"),getlocal("eliteShip_skillDesc2"),getlocal("eliteShip_skillDesc3"),getlocal("eliteShip_skillDesc4")," ",getlocal("eliteShip_skillDesc5")," ",getlocal("eliteShip_skillDesc6")," ",getlocal("eliteShip_skillDesc7"),}
        table.insert(strTb," ")
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("eliteShip_info1.png","eliteShip_info2.png","eliteShip_info2.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(topBgSp:getContentSize().width-15,topBgSp:getContentSize().height/2)

    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(0,0)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    topBgSp:addChild(infoMenu)
    
    local skillList = eliteShipVoApi:getAllSkill()
    local rowNum = 3
    local cellNum = math.ceil((#skillList)/rowNum)
    local cellWidth = G_VisibleSizeWidth-40
    local cellHeight = 235
    local posXTb = G_getIconSequencePosx(2,cellWidth/rowNum,cellWidth/2,rowNum)
    local tableView
    
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            for index=1,rowNum do

                local cellIdx = idx*rowNum + index
                local skillKey = skillList[cellIdx]
                if skillKey then

                    local redFlagSp
                    local function showInfoHandler(p1,p2,tag)
                        if self and tableView then
                            if tableView:getScrollEnable()==true and tableView:getIsScrolled()==false then
                                PlayEffect(audioCfg.mouseClick)
                                eliteShipVoApi:showSkillInfoSmallDialog(self.layerNum+1,skillKey,nil,self)
                                if redFlagSp then
                                    redFlagSp:removeFromParentAndCleanup(true)
                                    redFlagSp = nil
                                    eliteShipVoApi:removeNewUnlcokSkill(skillKey)
                                end
                            end
                        end
                    end

                    local cellBg = LuaCCSprite:createWithSpriteFrameName("eliteShip_skillBg.jpg", showInfoHandler)
                    cellBg:setAnchorPoint(ccp(0.5, 0.5))
                    cellBg:setPosition(posXTb[index],cellHeight/2)
                    cellBg:setTag(100+cellIdx)
                    cellBg:setTouchPriority(-(self.layerNum-1)*20-3)
                    cell:addChild(cellBg)

                    local bgWidth = cellBg:getContentSize().width
                    local bgHeight = cellBg:getContentSize().height

                    if eliteShipVoApi:getNewUnlockSkill(skillKey)==true then
                        redFlagSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
                        redFlagSp:setAnchorPoint(ccp(1,1))
                        redFlagSp:setPosition(bgWidth-1,bgHeight-2)
                        cellBg:addChild(redFlagSp,10)
                    end

                    local unlockFlag = eliteShipVoApi:checkSkillUnlock(skillKey)
                    -- 技能未解锁，遮黑
                    if unlockFlag==false then
                        local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
                        blackBg:setContentSize(CCSizeMake(bgWidth, bgHeight))
                        blackBg:setOpacity(180)
                        blackBg:setPosition(getCenterPoint(cellBg))
                        cellBg:addChild(blackBg,5)
                    end

                    local equipType,equipGroup = eliteShipVoApi:getSkillEquipTypeAndGroup()
                    if equipType then
                        local equipBgSp = CCSprite:createWithSpriteFrameName("eliteShip_equip.png")
                        equipBgSp:setAnchorPoint(ccp(0.5,0))
                        equipBgSp:setPosition(bgWidth/2,bgHeight-125)
                        cellBg:addChild(equipBgSp,2)

                        local equipLb = GetTTFLabelWrap(getlocal("playerPhoto_used"),G_getLS(20,16),CCSizeMake(equipBgSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        equipLb:setPosition(getCenterPoint(equipBgSp))
                        equipBgSp:addChild(equipLb,1)
                    end

                    local iconBgSp = CCSprite:createWithSpriteFrameName(eliteShipVoApi:getSkillIconPic(skillKey))
                    iconBgSp:setPosition(bgWidth/2,bgHeight-80)
                    cellBg:addChild(iconBgSp,1)

                    local nameLb = GetTTFLabelWrap(eliteShipVoApi:getSkillNameStr(skillKey),G_getLS(20,16),CCSizeMake(bgWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    nameLb:setAnchorPoint(ccp(0.5,0.5))
                    nameLb:setPosition(bgWidth/2,bgHeight-150)
                    cellBg:addChild(nameLb,1)

                    local baseLvStr = unlockFlag==true and getlocal("eliteShip_skillBaseLv",{eliteShipVoApi:getSkillBaseLevel(skillKey)}) or getlocal("alien_tech_used_status_3")
                    local baseLvLb = GetTTFLabelWrap(baseLvStr,G_getLS(20,16),CCSizeMake(bgWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    baseLvLb:setAnchorPoint(ccp(0.5,0.5))
                    baseLvLb:setPosition(bgWidth/2,30)
                    if unlockFlag==true then
                        baseLvLb:setColor(G_subTitleColor)
                    else
                        baseLvLb:setColor(G_ColorRedFlower)
                    end
                    cellBg:addChild(baseLvLb,1)

                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,self.panelLineBg:getContentSize().height-10),nil)
    tableView:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tableView:setPosition(20,25)
    self.bgLayer:addChild(tableView)
    tableView:setMaxDisToBottomOrTop(50)

end

function eliteShipSkillDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function eliteShipSkillDialog:dispose()

    G_displayAllCommonDialog()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/mergedShopImages.plist")
    spriteController:removeTexture("public/mergedShopImages.pvr.ccz")
end
