-- 精英战舰 技能详情
eliteShipSkillInfoSD = smallDialog:new()
function eliteShipSkillInfoSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 530
    nc.dialogHeight = 865

    return nc
end

function eliteShipSkillInfoSD:init(layerNum,skillKey,targetGroup,parent)
    self.layerNum = layerNum
    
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
    closeBtnItem:setPosition(self.dialogWidth - closeBtnItem:getContentSize().width, self.dialogHeight - closeBtnItem:getContentSize().height+2)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum - 1) * 20 - 7)
    closeBtn:setPosition(0,0)
    dialogBg:addChild(closeBtn)
    
    local titleLb = GetTTFLabel(getlocal("skill_detail_title"), G_getLS(22,18))
    titleLb:setColor(ccc3(183, 247, 255))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(titleLb)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        eliteShipVoApi:showSkillDetailSD(self.layerNum+1,skillKey)
    end
    local infoItem = GetButtonItem("eliteShip_info1.png","eliteShip_info2.png","eliteShip_info2.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(self.dialogWidth-14,-99999)

    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(0,0)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    dialogBg:addChild(infoMenu)

    local iconBgSp = CCSprite:createWithSpriteFrameName("ai_tp_bkg2.jpg")
    iconBgSp:setAnchorPoint(ccp(0,1))
    iconBgSp:setPosition(25,self.dialogHeight - 77)
    dialogBg:addChild(iconBgSp)

    local iconSp = CCSprite:createWithSpriteFrameName(eliteShipVoApi:getSkillIconPic(skillKey))
    iconSp:setPosition(getCenterPoint(iconBgSp))
    iconBgSp:addChild(iconSp)

    local nameLb = GetTTFLabelWrap(eliteShipVoApi:getSkillNameStr(skillKey),G_getLS(24,20),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(iconBgSp:getPositionX()+iconBgSp:getContentSize().width+15,iconBgSp:getPositionY()+10)
    nameLb:setColor(G_orangeBtnColor)
    dialogBg:addChild(nameLb)
    infoItem:setPositionY(nameLb:getPositionY()-nameLb:getContentSize().height/2)

    local baseLv = eliteShipVoApi:getSkillBaseLevel(skillKey)
    local baseLvFontLb = GetTTFLabel(getlocal("eliteShip_skillBaseLv",{""}),G_getLS(20,16))
    baseLvFontLb:setAnchorPoint(ccp(0,1))
    baseLvFontLb:setPosition(nameLb:getPositionX(),nameLb:getPositionY()-nameLb:getContentSize().height-10)
    dialogBg:addChild(baseLvFontLb)

    local baseLvLb = GetTTFLabel(baseLv,G_getLS(20,16))
    baseLvLb:setAnchorPoint(ccp(0,0.5))
    baseLvLb:setPosition(baseLvFontLb:getPositionX()+baseLvFontLb:getContentSize().width+10,baseLvFontLb:getPositionY()-baseLvFontLb:getContentSize().height/2)
    dialogBg:addChild(baseLvLb)

    -- 达到最高基础等级
    if baseLv>=eliteShipVoApi:getFleetStarMax() then
        local maxSp = CCSprite:createWithSpriteFrameName("eliteShip_max.png")
        maxSp:setAnchorPoint(ccp(0,0.5))
        maxSp:setPosition(baseLvLb:getPositionX()+baseLvLb:getContentSize().width+10,baseLvLb:getPositionY())
        dialogBg:addChild(maxSp)
        baseLvLb:setColor(G_PropertyColor26)
    end

    local skillDescLb = G_LabelTableView(CCSizeMake(350,baseLvFontLb:getPositionY()-baseLvFontLb:getContentSize().height-5-(iconBgSp:getPositionY()-iconBgSp:getContentSize().height-15)),eliteShipVoApi:getSkillDescStr(skillKey),G_getLS(20,16),kCCTextAlignmentLeft)
    skillDescLb:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    skillDescLb:setMaxDisToBottomOrTop(30)
    skillDescLb:setAnchorPoint(ccp(0,0))
    skillDescLb:setPosition(nameLb:getPositionX(),iconBgSp:getPositionY()-iconBgSp:getContentSize().height-15)
    dialogBg:addChild(skillDescLb)

    local equipStr = nil
    local equipColor = G_ColorRedFlower
    if eliteShipVoApi:checkSkillUnlock(skillKey)==true then
        local equipGroup = eliteShipVoApi:getSkillEquipTypeAndGroup(skillKey)
        equipStr = equipGroup==nil and getlocal("alliance_info_content") or getlocal("eliteShip_group_"..equipGroup)
        equipStr = getlocal("eliteShip_skillEquip",{equipStr})
        equipColor = G_subTitleColor
    else
        equipStr = getlocal("alien_tech_used_status_3")
    end
    local equipStatusLb = GetTTFLabelWrap(equipStr,G_getLS(22,18),CCSizeMake(self.dialogWidth-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    equipStatusLb:setAnchorPoint(ccp(0,1))
    equipStatusLb:setPosition(iconBgSp:getPositionX(),iconBgSp:getPositionY()-iconBgSp:getContentSize().height-25)
    equipStatusLb:setColor(equipColor)
    dialogBg:addChild(equipStatusLb)

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,1))
    local menuHeight = targetGroup==nil and 90 or 10
    contentBg:setContentSize(CCSize(self.dialogWidth - 4,equipStatusLb:getPositionY()-equipStatusLb:getContentSize().height-10-menuHeight))
    contentBg:setPosition(self.dialogWidth / 2, equipStatusLb:getPositionY()-equipStatusLb:getContentSize().height-10)
    dialogBg:addChild(contentBg)

    local bgWidth = contentBg:getContentSize().width
    local bgHeight = contentBg:getContentSize().height

    local rowHeight = 146
    -- 显示装备到某系列上的效果
    if targetGroup then

        local subTitleLb = GetTTFLabelWrap(getlocal("eliteShip_skillEquipEffect"),G_getLS(24,20),CCSizeMake(bgWidth-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        subTitleLb:setAnchorPoint(ccp(0,1))
        subTitleLb:setPosition(23,bgHeight-15)
        subTitleLb:setColor(G_orangeBtnColor)
        contentBg:addChild(subTitleLb)
        
        local groupCfg = eliteShipCfg.group[targetGroup]
        for k,v in pairs(groupCfg.ship) do
            local fleetSp = tankVoApi:getFleetPicSp(v,function()end,4,true)
            fleetSp:setAnchorPoint(ccp(0,1))
            fleetSp:setPosition(subTitleLb:getPositionX(),subTitleLb:getPositionY()-subTitleLb:getContentSize().height-15-(k-1)*rowHeight)
            fleetSp:setScale((rowHeight-15)/fleetSp:getContentSize().height)
            contentBg:addChild(fleetSp)

            local fleetNameLb = GetTTFLabelWrap(G_getFleetName(v),G_getLS(20,16),CCSizeMake(bgWidth-(fleetSp:getPositionX()+fleetSp:getContentSize().width*fleetSp:getScale()+15),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            fleetNameLb:setAnchorPoint(ccp(0,1))
            fleetNameLb:setPosition(fleetSp:getPositionX()+fleetSp:getContentSize().width*fleetSp:getScale()+15,fleetSp:getPositionY())
            contentBg:addChild(fleetNameLb)

            local skillLv = baseLv + eliteShipVoApi:getFleetStar(v)
            local skillLvLb = GetTTFLabel(getlocal("powerGuide_skillPercent",{skillLv}),G_getLS(20,16))
            skillLvLb:setAnchorPoint(ccp(0,1))
            skillLvLb:setPosition(fleetNameLb:getPositionX(),fleetNameLb:getPositionY()-fleetNameLb:getContentSize().height-10)
            contentBg:addChild(skillLvLb)

            local descPosY = fleetSp:getPositionY()-fleetSp:getContentSize().height*fleetSp:getScale()
            local descHeight = skillLvLb:getPositionY()-skillLvLb:getContentSize().height-5 - descPosY
            local skillDescLb = G_LabelTableView(CCSizeMake(fleetNameLb:getContentSize().width,descHeight),eliteShipVoApi:getSkillDescStr(skillKey,skillLv),G_getLS(20,16),kCCTextAlignmentLeft)
            skillDescLb:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
            skillDescLb:setMaxDisToBottomOrTop(30)
            skillDescLb:setAnchorPoint(ccp(0,0))
            skillDescLb:setPosition(skillLvLb:getPositionX(),descPosY)
            contentBg:addChild(skillDescLb)
        end

    else -- 显示同系战舰星级

        local posX = 23
        local posY = bgHeight-15
        if baseLv<eliteShipVoApi:getFleetStarMax() then
            local fleetGroup = eliteShipVoApi:getFleetGroupBySkillKey(skillKey)
            local groupLv = eliteShipVoApi:getGroupLevel(fleetGroup)
            local fleetGroupLvLb = GetTTFLabel(getlocal("eliteShip_group_"..fleetGroup).." "..G_LV()..groupLv,G_getLS(20,16))
            fleetGroupLvLb:setAnchorPoint(ccp(0,1))
            fleetGroupLvLb:setPosition(posX,posY)
            contentBg:addChild(fleetGroupLvLb)

            local levelArrowSp = CCSprite:createWithSpriteFrameName("eliteShip_arrow.png")
            levelArrowSp:setAnchorPoint(ccp(0,0.5))
            levelArrowSp:setPosition(fleetGroupLvLb:getPositionX()+fleetGroupLvLb:getContentSize().width+10,fleetGroupLvLb:getPositionY()-fleetGroupLvLb:getContentSize().height/2)
            contentBg:addChild(levelArrowSp)

            local nextLevelLb = GetTTFLabel(G_LV()..(groupLv+1),G_getLS(20,16))
            nextLevelLb:setAnchorPoint(ccp(0,0.5))
            nextLevelLb:setPosition(levelArrowSp:getPositionX()+levelArrowSp:getContentSize().width+10,levelArrowSp:getPositionY())
            contentBg:addChild(nextLevelLb)

            local starNum,needStarNum = eliteShipVoApi:getFleetGroupLevelUpNeed(fleetGroup,groupLv+1)
            local upgradeNeedLb = GetTTFLabelWrap(getlocal("eliteShip_prompt11",{starNum,needStarNum}),G_getLS(20,16),CCSizeMake(bgWidth-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            upgradeNeedLb:setAnchorPoint(ccp(0,1))
            upgradeNeedLb:setPosition(fleetGroupLvLb:getPositionX(),fleetGroupLvLb:getPositionY()-fleetGroupLvLb:getContentSize().height-10)
            contentBg:addChild(upgradeNeedLb)

            posY = upgradeNeedLb:getPositionY()-upgradeNeedLb:getContentSize().height-15
        else
            local subTitleLb = GetTTFLabelWrap(getlocal("eliteShip_skillFleetStar"),G_getLS(24,20),CCSizeMake(bgWidth-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            subTitleLb:setAnchorPoint(ccp(0,1))
            subTitleLb:setPosition(posX,posY)
            subTitleLb:setColor(G_orangeBtnColor)
            contentBg:addChild(subTitleLb)

            posY = subTitleLb:getPositionY()-subTitleLb:getContentSize().height-15
        end

        rowHeight = 110

        local fleetList = eliteShipVoApi:getSkillGroupFleetKey(skillKey)
        for k,v in pairs(fleetList) do
            local fleetSp = tankVoApi:getFleetPicSp(v,function()end,4)
            fleetSp:setAnchorPoint(ccp(0,1))
            fleetSp:setPosition(posX,posY-(k-1)*rowHeight)
            fleetSp:setScale((rowHeight-25)/fleetSp:getContentSize().height)
            contentBg:addChild(fleetSp)

            local fleetNameLb = GetTTFLabelWrap(G_getFleetName(v),G_getLS(24,20),CCSizeMake(bgWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            fleetNameLb:setAnchorPoint(ccp(0,1))
            fleetNameLb:setPosition(fleetSp:getPositionX()+fleetSp:getContentSize().width*fleetSp:getScale()+15,fleetSp:getPositionY()-6)
            contentBg:addChild(fleetNameLb)

            local starNum = eliteShipVoApi:getFleetStar(v)
            local starMax = eliteShipVoApi:getFleetStarMax()
            local posXTb = G_getIconSequencePosx(1,35,fleetNameLb:getPositionX(),starMax)
            for k=1,starMax do
                local starIdx = k<=starNum and 2 or 1
                local starSp = CCSprite:createWithSpriteFrameName("eliteShip_star"..starIdx..".png")
                starSp:setAnchorPoint(ccp(0,0))
                starSp:setPosition(posXTb[k],fleetSp:getPositionY()-fleetSp:getContentSize().height*fleetSp:getScale()+6)
                contentBg:addChild(starSp)
            end
        end

        if baseLv>=eliteShipVoApi:getFleetStarMax() then
            local maxLevelLb = GetTTFLabelWrap(getlocal("show_tip_maxlevel"),G_t4,CCSizeMake(self.dialogWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            maxLevelLb:setAnchorPoint(ccp(0.5,0.5))
            maxLevelLb:setPosition(self.dialogWidth/2, 45)
            self.bgLayer:addChild(maxLevelLb)
        else
            local function operateHandler()
                PlayEffect(audioCfg.mouseClick)
                self:close()
                if parent and parent.close then
                    parent:close()
                    local fleetList = eliteShipVoApi:getSkillGroupFleetKey(skillKey)
                    local tabIndex = eliteShipVoApi:getFleetStrenType(fleetList[1])
                    local fleetGroup = eliteShipVoApi:getFleetGroup(fleetList[1])
                    eliteShipVoApi:showMainDialog(layerNum-1,tabIndex-1,fleetGroup)
                end
            end

            local operateItem = GetButtonItem("common_cy_btn.png", "common_cy_btnDown.png", "common_cy_btnDown.png",operateHandler,11,getlocal("eliteShip_starRise"),G_getLS(22,16))
            operateItem:setPosition(self.dialogWidth/2, 45)

            local btnMenu = CCMenu:createWithItem(operateItem)
            btnMenu:setPosition(0,0)
            btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
            self.bgLayer:addChild(btnMenu)
        end
    end
    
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

function eliteShipSkillInfoSD:dispose()
    
    self.bgLayer = nil
    self = nil

end
