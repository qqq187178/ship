-- 军团海域 个人联动 1=内产 2=战术 3=装备
domainTechPersonFuncDialog=commonDialog:new()

function domainTechPersonFuncDialog:new(showType,closeCallBack)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.showType = showType -- 1=内产 2=战术 3=装备
    nc.closeCallBack = closeCallBack
    nc.jpgList = {}

	return nc
end

function domainTechPersonFuncDialog:dispose()

    if self.closeCallBack then
        self.closeCallBack()
    end
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    for k,v in pairs(self.jpgList) do
        spriteController:removeTexture(v)
    end

    self = nil
end

function domainTechPersonFuncDialog:initTableView()

    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.panelLineBg:setVisible(false)

    local propBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("domainTech_blueBorder.png",CCRect(14, 14, 2, 2),function()end)
    propBgSp:setContentSize(CCSize(G_VisibleSizeWidth-10,60))
    propBgSp:setAnchorPoint(ccp(0.5,1))
    propBgSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90)
    propBgSp:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(propBgSp,2)

    self.propNumLbTb = {}
    local showPropList = FormatItem(domainTechVoApi:getConfig("personCoreProps"))
    local propPosX,propPosY = 20,propBgSp:getContentSize().height/2
    local iconHeight = 40
    for k,v in pairs(showPropList) do
        local iconSp = G_getItemIcon(v,nil,true,self.layerNum+1,nil,nil,nil,nil,nil,nil,nil,nil,true,nil,1)
        local iconScale = iconHeight/iconSp:getContentSize().height
        iconSp:setScale(iconScale)
        iconSp:setAnchorPoint(ccp(0,0.5))
        iconSp:setPosition(propPosX+(iconHeight+90)*(k-1),propPosY)
        iconSp:setTouchPriority(-(self.layerNum-1)*20-7)
        propBgSp:addChild(iconSp)

        local numLb = GetTTFLabelWrap("x"..FormatNumber(bagVoApi:getItemNumId(v.id)),20,CCSizeMake(80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        numLb:setAnchorPoint(ccp(0,0.5))
        numLb:setPosition(iconSp:getPositionX()+iconHeight+10,iconSp:getPositionY())
        numLb.propId = v.id
        propBgSp:addChild(numLb)

        table.insert(self.propNumLbTb,numLb)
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
        local infoType = self.showType==3 and self.showType or 1
        local strTb = {
            getlocal("domainTech_person_info"..infoType.."1"),
            getlocal("domainTech_person_info"..infoType.."2",{domainTechVoApi:getConfig("equipNums")}),
            getlocal("domainTech_person_info"..infoType.."3"),
        }
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("world_scene_info"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(propBgSp:getContentSize().width-propPosX,propPosY)
    infoItem:setScale(0.9)

    local btnMenu = CCMenu:createWithItem(infoItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-7)
    propBgSp:addChild(btnMenu)

    self:refreshContent()

end

function domainTechPersonFuncDialog:refreshPropNum()
    if self.propNumLbTb then
        for k,v in pairs(self.propNumLbTb) do
            v:setString("x"..FormatNumber(bagVoApi:getItemNumId(v.propId)))
        end
    end
end

function domainTechPersonFuncDialog:refreshContent()
    self:refreshPropNum()
    if self.showType==3 then
        self:initEquipLayer()
    else
        self:initTreeLayer()
    end
end

function domainTechPersonFuncDialog:initTreeLayer()

    self.dataList = domainTechVoApi:getPersonTechList(self.showType)
    
    if self.contentBg == nil then

        self.contentBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 2, 2),function()end)
        self.contentBg:setContentSize(CCSize(G_VisibleSizeWidth,G_VisibleSizeHeight-83))
        self.contentBg:setAnchorPoint(ccp(0,0))
        self.contentBg:setPosition(0,0)
        self.contentBg:setOpacity(0)
        self.bgLayer:addChild(self.contentBg)

        self.tvNum = 1
        self.cellWidth = G_VisibleSizeWidth
        self.cellHeight = 1427 + 45

        local function tvCallBack(...)
            return self:eventHandler(...)
        end
        local hd=LuaEventHandler:createHandler(tvCallBack)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.contentBg:getContentSize().width,self.contentBg:getContentSize().height),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        self.tv:setPosition(0,0)
        self.tv:setMaxDisToBottomOrTop(0)
        self.contentBg:addChild(self.tv)

        local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
        topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        topForbidSp:setAnchorPoint(ccp(0.5, 0))
        topForbidSp:setPosition(self.contentBg:getContentSize().width/2,self.contentBg:getContentSize().height+5)
        topForbidSp:setVisible(false)
        self.contentBg:addChild(topForbidSp)

        local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
        bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
        bottomForbidSp:setPosition(self.contentBg:getContentSize().width/2,0)
        bottomForbidSp:setVisible(false)
        self.contentBg:addChild(bottomForbidSp)
    else
        if self.bgLayer and self.tv then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function domainTechPersonFuncDialog:initEquipLayer()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 2, 2),function()end)
    self.contentBg:setContentSize(CCSize(G_VisibleSizeWidth,G_VisibleSizeHeight-170))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)

    self.dataList = domainTechVoApi:getConfig("personCoreEquipList")
    self.tvNum = SizeOfTable(self.dataList)
    self.cellWidth = G_VisibleSizeWidth-25
    self.cellHeight = 190

    local function tvCallBack(...)
        return self:eventHandler2(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,self.contentBg:getContentSize().height-30),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(25/2,45)
    self.tv:setMaxDisToBottomOrTop(50)
    self.contentBg:addChild(self.tv)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(self.contentBg:getContentSize().width/2,self.contentBg:getContentSize().height+5)
    topForbidSp:setVisible(false)
    self.contentBg:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(self.contentBg:getContentSize().width/2,0)
    bottomForbidSp:setVisible(false)
    self.contentBg:addChild(bottomForbidSp)
end

function domainTechPersonFuncDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local jpgPosY = self.cellHeight
        for k=1,2 do
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            local jpgBgSp =CCSprite:create("public/domainTech/domainTech_tree"..self.showType..k..".jpg")
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            jpgBgSp:setAnchorPoint(ccp(0.5,1))
            jpgBgSp:setPosition(self.cellWidth/2,jpgPosY)
            cell:addChild(jpgBgSp)
            self.jpgList[k] = "public/domainTech/domainTech_tree"..self.showType.."k"..".jpg"

            jpgPosY = jpgPosY - jpgBgSp:getContentSize().height
        end

        local posX, posY = self.cellWidth/4, 100
        local num = 1
        for k,v in pairs(self.dataList) do
            local function clickIcon()
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    domainTechVoApi:showTechUpgradeSmallDialog(self.layerNum+1,self,v.cid)
                end
            end
            local iconSp = domainTechVoApi:getTreeTechIconBg(v.cid,clickIcon)
            iconSp:setAnchorPoint(ccp(0.5,0.5))
            iconSp:setPosition(v.location[1],v.location[2]+46)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(iconSp)

            local tmp1,tmp2,flag = domainTechVoApi:getPersonTechUpgradeNeed(v.cid)
            if flag==true then
                G_addIconRedTipSp(iconSp,nil,ccp(iconSp:getContentSize().width-10,iconSp:getContentSize().height-40))
            end

            local nameLb = GetTTFLabelWrap(domainTechVoApi:getTechNameStr(v.cid,domainTechVoApi:getTechLevel(v.cid)),G_getLS(20,16),CCSizeMake(G_getLS(200,170),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom,"Helvetica-Bold")
            nameLb:setAnchorPoint(ccp(0.5,0))
            nameLb:setPosition(iconSp:getContentSize().width/2,-20)
            iconSp:addChild(nameLb)

            if num%2==0 then
                posY = posY + 150
            end
            num = num + 1
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function domainTechPersonFuncDialog:eventHandler2(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local equipKey = "e"..cellIdx
        local cellData = self.dataList[equipKey][domainTechVoApi:getEquipLv(equipKey)+1]

        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("common_cellBkg.png", CCRect(12, 12, 96, 96),function()end)
        backSprie:setContentSize(CCSizeMake(self.cellWidth,self.cellHeight-5))
        backSprie:setAnchorPoint(ccp(0.5,0.5))
        backSprie:setPosition(self.cellWidth/2,self.cellHeight/2)
        cell:addChild(backSprie)

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height

        local iconSp = domainTechVoApi:getIconSp(equipKey,nil,true)
        iconSp:setAnchorPoint(ccp(0,1))
        iconSp:setPosition(20,bgHeight-15)
        backSprie:addChild(iconSp)

        if domainTechVoApi:checkEquipCanUpgrade(equipKey)==true then
            G_addIconRedTipSp(iconSp,nil,ccp(10,iconSp:getContentSize().height-10))
        end

        local nameLb = GetTTFLabelWrap(domainTechVoApi:getTechNameStr(equipKey,domainTechVoApi:getEquipLv(equipKey)),G_getLS(20,16),CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        nameLb:setAnchorPoint(ccp(0,1))
        nameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+10,iconSp:getPositionY())
        backSprie:addChild(nameLb)

        local attPosX, attPosY = nameLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height/2
        for k,v in pairs(cellData.attType) do
            local attNameLb = GetTTFLabel(getlocal("superEquip_attUp_"..v),G_getLS(20,16))
            attNameLb:setAnchorPoint(ccp(0,0.5))
            attNameLb:setPosition(attPosX,attPosY)
            attNameLb:setColor(G_subTitleColor)
            backSprie:addChild(attNameLb)

            local attValueLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(v,cellData.param[k]),G_getLS(20,16))
            attValueLb:setAnchorPoint(ccp(0,0.5))
            attValueLb:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width+5,attNameLb:getPositionY())
            backSprie:addChild(attValueLb)

            attPosX = attValueLb:getPositionX() + attValueLb:getContentSize().width + G_getLS(60,30) 
        end

        local equipPointLb = GetTTFLabelWrap(getlocal("domainTech_equip_point",{cellData.equipPoints}),G_getLS(20,16),CCSizeMake(nameLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        equipPointLb:setAnchorPoint(ccp(0,0))
        equipPointLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+10,iconSp:getPositionY()-iconSp:getContentSize().height)
        backSprie:addChild(equipPointLb)

        local skillNameLb = GetTTFLabel(domainTechVoApi:getTechNameStr(cellData.unlockSkill[1],cellData.unlockSkill[2]),G_getLS(20,18))
        skillNameLb:setAnchorPoint(ccp(0,1))
        skillNameLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height-22)
        skillNameLb:setColor(G_subTitleColor)
        backSprie:addChild(skillNameLb)

        local infoSp = CCSprite:createWithSpriteFrameName("eliteShip_info1.png")
        infoSp:setAnchorPoint(ccp(0,0.5))
        infoSp:setPosition(skillNameLb:getPositionX()+skillNameLb:getContentSize().width+15,skillNameLb:getPositionY()-skillNameLb:getContentSize().height/2)
        backSprie:addChild(infoSp)

        local clickWidth = infoSp:getPositionX()+infoSp:getContentSize().width+20

        if cellData.unlockSkill[2]<=0 then -- 提示解锁等级
            local equipUnlockLb = GetTTFLabelWrap(getlocal("domainTech_equipUnlock",{domainTechVoApi:getTechNameStr(equipKey),G_LV()..domainTechVoApi:getEquipSkillUnlockLv(equipKey)}),G_getLS(20,18),CCSizeMake(bgWidth-(infoSp:getPositionX()+infoSp:getContentSize().width+10),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            equipUnlockLb:setAnchorPoint(ccp(0,0.5))
            equipUnlockLb:setPosition(infoSp:getPositionX()+infoSp:getContentSize().width+10,infoSp:getPositionY())
            equipUnlockLb:setColor(G_ColorRedFlower)
            backSprie:addChild(equipUnlockLb)

            clickWidth = equipUnlockLb:getPositionX()+equipUnlockLb:getContentSize().width+20 
        end

        local function showSkillDescHandler()
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local tabStr={"\n",domainTechVoApi:getTechDescStr(cellData.unlockSkill[1],cellData.unlockSkill[2]<=0 and domainTechVoApi:getSkillShowLv(equipKey) or cellData.unlockSkill[2]),"\n"}
                local td=smallDialog:new()
                local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23,nil)
                sceneGame:addChild(dialog,self.layerNum+1)
            end
        end

        local skillClickBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9, 9, 2, 2),showSkillDescHandler)
        skillClickBg:setContentSize(CCSizeMake(clickWidth,50))
        skillClickBg:setAnchorPoint(ccp(0,0.5))
        skillClickBg:setPosition(skillNameLb:getPositionX(),infoSp:getPositionY())
        skillClickBg:setOpacity(0)
        skillClickBg:setTouchPriority(-(self.layerNum-1)*20-3)
        backSprie:addChild(skillClickBg)

        local function attackHandler()
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                domainTechVoApi:showEquipUpgradeSmallDialog(self.layerNum+1,self,equipKey)
            end
        end
        local attackItem=GetButtonItem("dailyTask3_btn.png","dailyTask3_btnDown.png","dailyTask3_btnDown.png",attackHandler,nil,getlocal("alliance_list_scene_operator"),G_getLS(22,16))
        attackItem:setAnchorPoint(ccp(1,0))
        attackItem:setPosition(bgWidth-iconSp:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height)

        local btnMenu=CCMenu:createWithItem(attackItem)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        btnMenu:setPosition(ccp(0,0))
        backSprie:addChild(btnMenu)

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end


