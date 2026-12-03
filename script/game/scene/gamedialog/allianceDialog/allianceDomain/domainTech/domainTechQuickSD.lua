
-- 海域科技 快捷操作小面板
domainTechQuickSD=smallDialog:new()
function domainTechQuickSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = G_VisibleSizeWidth
    nc.dialogHeight = 725

    nc.showType = 0 -- 当前显示状态 0-隐藏 1-显示

    spriteController:addPlist("public/fireLand/fireLandImage.plist")
    spriteController:addTexture("public/fireLand/fireLandImage.pvr.ccz")
    return nc
end

function domainTechQuickSD:dispose()

    eventDispatcher:removeEventListener("domainTech.quick.refresh",self.refreshListener)

    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    
    spriteController:removePlist("public/fireLand/fireLandImage.plist")
    spriteController:removeTexture("public/fireLand/fireLandImage.pvr.ccz")
end

function domainTechQuickSD:init(layerNum,parent,landVo)

    self.layerNum=layerNum
    self.parent = parent

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(0,0))
    sceneGame:addChild(self.dialogLayer,self.layerNum)

    local function hideOrShowHandler()

        if self.bgLayer==nil or self.layerMoving==true then
            do return end
        end

        self.layerMoving = true
        self.bgLayer:stopAllActions()

        local targetPosY = 0
        if self.showType==1 then
            targetPosY = -680
            self.touchDialogBg:setOpacity(0)
        else
            self.contentBg:setVisible(true)
            self.touchDialogBg:setOpacity(100)
        end

        local function actionEndHandler()
            self.showType = 1 - self.showType
            if self.arrowSp then 
                if self.showType==0 then
                    self.arrowSp:setFlipY(false)
                else
                    self.arrowSp:setFlipY(true)
                end
            end
            if self.showType==0 then
                self.contentBg:setVisible(false)
            end
            if self.touchDialogBg then 
                if self.showType==1 then
                    self.touchDialogBg:setContentSize(CCSizeMake(self.touchDialogBg:getContentSize().width,G_VisibleSizeHeight-self.dialogHeight))
                else
                    self.touchDialogBg:setContentSize(CCSizeMake(self.touchDialogBg:getContentSize().width,10))
                end
                self.touchDialogBg:setPosition(0,self.bgLayer:getPositionY()+self.dialogHeight)
            end
            self.layerMoving = nil
        end
        local actionEndFunc=CCCallFunc:create(actionEndHandler)
        local moveTo=CCMoveTo:create(0.2,CCPointMake(0,targetPosY))
        local seq=G_getActionSequence({moveTo,actionEndFunc})
        self.bgLayer:runAction(seq)
    end

    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,1,1),function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer:setAnchorPoint(ccp(0,0))
    self.bgLayer:setPosition(0,-680)
    self.bgLayer:setOpacity(0)
    self.dialogLayer:addChild(self.bgLayer,2)

    --遮罩层
    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 1, 1),hideOrShowHandler)
    self.touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,10))
    self.touchDialogBg:setOpacity(0)
    self.touchDialogBg:setAnchorPoint(ccp(0,0))
    self.touchDialogBg:setPosition(0,self.bgLayer:getPositionY()+self.dialogHeight)
    self.touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:addChild(self.touchDialogBg,1)

    table.insert(G_SmallDialogDialogTb,self)

    base:cancleWait()

    self.topHeaderSp = LuaCCSprite:createWithSpriteFrameName("domainTech_border.png",hideOrShowHandler)
    self.topHeaderSp:setAnchorPoint(ccp(0.5,1))
    self.topHeaderSp:setPosition(self.dialogWidth/2,self.dialogHeight)
    self.topHeaderSp:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(self.topHeaderSp,2)

    self.arrowSp = CCSprite:createWithSpriteFrameName("domainTech_arrowUp.png")
    self.arrowSp:setAnchorPoint(ccp(0.5,1))
    self.arrowSp:setPosition(self.topHeaderSp:getContentSize().width/2,self.topHeaderSp:getContentSize().height+20)
    self.topHeaderSp:addChild(self.arrowSp)

    local moveUp = CCMoveTo:create(0.5,ccp(self.arrowSp:getPositionX(),self.arrowSp:getPositionY()+5))
    local moveDown = CCMoveTo:create(0.5,ccp(self.arrowSp:getPositionX(),self.arrowSp:getPositionY()-5))
    local seq = G_getActionSequence({moveUp,moveDown})
    local moveRepeat = CCRepeatForever:create(seq)
    self.arrowSp:runAction(moveRepeat)

    self:refreshContent()

    base:addNeedRefresh(self)

    local function refreshListener(event,data)
        self:refreshContent()
    end
    self.refreshListener = refreshListener
    if(eventDispatcher:hasEventHandler("domainTech.quick.refresh",refreshListener)==false) then
        eventDispatcher:addEventListener("domainTech.quick.refresh",refreshListener)
    end
end

function domainTechQuickSD:refreshContent()

    self.pauseTick = true

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSize(self.dialogWidth,self.topHeaderSp:getPositionY()-self.topHeaderSp:getContentSize().height))
    self.contentBg:setAnchorPoint(ccp(0.5,1))
    self.contentBg:setPosition(self.dialogWidth/2,self.topHeaderSp:getPositionY()-self.topHeaderSp:getContentSize().height)
    if self.showType==1 then
        self.contentBg:setVisible(true)
    else
        self.contentBg:setVisible(false)
    end
    self.bgLayer:addChild(self.contentBg,1)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp =CCSprite:create("public/domainTech/domainTech_bottomBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5,0))
    jpgBgSp:setPosition(G_VisibleSizeWidth/2,0)
    self.contentBg:addChild(jpgBgSp)

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local posY = bgHeight-7
    self.leftTimeTb = {}
    for k=1,2 do
        local skillTitleLb = GetTTFLabelWrap(getlocal("domainTech_operate"..k),G_t23,CCSizeMake(bgWidth-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        skillTitleLb:setAnchorPoint(ccp(0,1))
        skillTitleLb:setPosition(25,posY)
        self.contentBg:addChild(skillTitleLb)

        posY = posY - skillTitleLb:getContentSize().height - 7
        
        local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("domainTech_textBg.png",CCRect(15,15,2,2),function()end)
        blackBg:setContentSize(CCSizeMake(610,k==1 and 270 or 310))
        blackBg:setAnchorPoint(ccp(0.5,1))
        blackBg:setPosition(bgWidth/2,posY)
        self.contentBg:addChild(blackBg)

        posY = posY - blackBg:getContentSize().height - 7

        local cellWidth = blackBg:getContentSize().width-20
        local cellHeight = 180
        local rowNum = 3
        local posXTb = G_getIconSequencePosx(2,190,cellWidth/2,rowNum)
        if k==1 then -- 技能
            local dataList = domainTechVoApi:getCanUseSkillList()
            local techNum = SizeOfTable(dataList)
            if techNum>0 then
                local cellNum = math.ceil(techNum/rowNum)
                local listTv
                -- 显示部队列表
                local function showTvCallBack(handler,fn,idx,cel)
                    if fn=="numberOfCellsInTableView" then
                        return cellNum
                    elseif fn=="tableCellSizeForIndex" then
                        return CCSizeMake(cellWidth,cellHeight)
                    elseif fn=="tableCellAtIndex" then
                        local cell=CCTableViewCell:new()
                        cell:autorelease()

                        for kk = 1, rowNum do
                            local cellIdx = idx * rowNum + kk
                            local techKey = dataList[cellIdx]
                            if techKey then
                                local function clickTechIcon()
                                    if self and listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                                        if G_checkClickEnable()==false then
                                            do return end
                                        else
                                            base.setWaitTime=G_getCurDeviceMillTime()
                                        end
                                        PlayEffect(audioCfg.mouseClick)
                                        domainTechVoApi:showTeckActiveSmallDialog(self.layerNum+1,self,techKey)
                                    end
                                end
                                local iconSp,centerIconSp = domainTechVoApi:getIconSp(techKey,clickTechIcon,true)
                                iconSp:setAnchorPoint(ccp(0.5,1))
                                iconSp:setPosition(posXTb[kk],cellHeight-5)
                                iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                                cell:addChild(iconSp)

                                local nameLb = GetTTFLabelWrap(domainTechVoApi:getTechNameStr(techKey),G_getLS(20,16),CCSizeMake(185,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                                nameLb:setAnchorPoint(ccp(0.5,1))
                                nameLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height-7)
                                cell:addChild(nameLb)

                                local cdLeftTime,cdStatus,cdTotalTime = domainTechVoApi:getTechCdTime(techKey)
                                if cdLeftTime>0 then
                                    local cdTimeLb = GetTTFLabelWrap(GetTimeStrForFleetSlot(cdLeftTime),G_getLS(20,16),CCSizeMake(nameLb:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                                    cdTimeLb:setAnchorPoint(ccp(0.5,1))
                                    cdTimeLb:setPosition(nameLb:getPositionX(),nameLb:getPositionY()-nameLb:getContentSize().height-7)
                                    cell:addChild(cdTimeLb)
                                    cdTimeLb.techKey = techKey
                                    table.insert(self.leftTimeTb,cdTimeLb)

                                    if cdStatus==1 then
                                        G_addRectFlicker(iconSp,1.37,1.37)
                                        cdTimeLb:setColor(G_ColorEquipGreen)
                                    else
                                        G_addIconCdAction(iconSp,cdLeftTime,cdTotalTime)
                                    end
                                end
                            end
                        end
                        return cell
                    elseif fn=="ccTouchBegan" then
                        return true
                    elseif fn=="ccTouchMoved" then
                    elseif fn=="ccTouchEnded"  then
                    end
                end
                local hd1= LuaEventHandler:createHandler(showTvCallBack)
                listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,blackBg:getContentSize().height-20),nil)
                listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
                listTv:setPosition(10,10)
                listTv:setMaxDisToBottomOrTop(80)
                blackBg:addChild(listTv)
            else
                local noCellLb=GetTTFLabelWrap(getlocal("seTechTree_skillNo"),G_t4,CCSizeMake(cellWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                noCellLb:setPosition(cellWidth/2,(blackBg:getContentSize().height-20)/2)
                blackBg:addChild(noCellLb,2)
            end
        else
            local function clickEquipSlot(p1,p2,tag)
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if domainTechVoApi:getEquipSlotKey(tag)==0 and domainTechVoApi:getEquipedNum() >= domainTechVoApi:getConfig("equipNums") then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("domainTech_equipPrompt",{domainTechVoApi:getConfig("equipNums")}), 28)
                    do return end
                end
                domainTechVoApi:showSelectEquipSmallDialog(self.layerNum+1,self,tag)
            end
            -- 六个装备位
            for kk=1,domainTechVoApi:getEquipSlotNum() do
                
                local equipSlotSp = LuaCCSprite:createWithSpriteFrameName("fireLand_selectShip.png",clickEquipSlot)
                equipSlotSp:setAnchorPoint(ccp(0.5,1))
                equipSlotSp:setPosition(posXTb[(kk-1)%rowNum+1],blackBg:getContentSize().height-13-math.floor((kk-1)/rowNum)*(145-10))
                equipSlotSp:setTouchPriority(-(self.layerNum-1)*20-6)
                equipSlotSp:setTag(kk)
                equipSlotSp:setScale(100/equipSlotSp:getContentSize().height)
                blackBg:addChild(equipSlotSp)

                local equipKey = domainTechVoApi:getEquipSlotKey(kk)
                if equipKey==0 then
                    local numIdxSp = CCSprite:createWithSpriteFrameName("troops_pos_"..kk..".png")
                    numIdxSp:setPosition(getCenterPoint(equipSlotSp))
                    numIdxSp:setScale(1/equipSlotSp:getScale())
                    equipSlotSp:addChild(numIdxSp)
                else
                    local iconSp = domainTechVoApi:getIconSp(equipKey)
                    iconSp:setPosition(getCenterPoint(equipSlotSp))
                    iconSp:setScale(1/equipSlotSp:getScale())
                    equipSlotSp:addChild(iconSp)
                end
            end

            local descLb = GetTTFLabelWrap(getlocal("domainTech_equipReplace"),G_getLS(20,16),CCSizeMake(blackBg:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
            descLb:setAnchorPoint(ccp(0.5,0))
            descLb:setPosition(blackBg:getContentSize().width/2,5)
            descLb:setColor(G_subTitleColor)
            blackBg:addChild(descLb)
        end
    end
    self.pauseTick = nil
end

function domainTechQuickSD:tick()
    if self.pauseTick==true then
        do return end
    end
    if self.leftTimeTb then
        for k,v in pairs(self.leftTimeTb) do
            local cdLeftTime = domainTechVoApi:getTechCdTime(v.techKey)
            if cdLeftTime==nil or cdLeftTime<0 then
                self:refreshContent()
                do return end
            else
                v:setString(GetTimeStrForFleetSlot(cdLeftTime))
            end
        end
    end
end

