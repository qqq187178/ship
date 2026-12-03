oceanExpeditionFormationDialog=commonDialog:new()

function oceanExpeditionFormationDialog:new(formationId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.formationId = 1
    nc.teamIdxTb = {}

    nc.touchEnable = true
    nc.touchRect=CCRect(0,200,G_VisibleSizeWidth,G_VisibleSizeHeight-400)
    nc.iconTab={}
    nc.posTab={}
    nc.touchArr={}
    nc.multTouch=false
    nc.isMoved=false
    nc.firstOldPos=nil
    nc.secondOldPos=nil
    nc.touchedIcon=nil
    nc.touchedId=0
    nc.movedType=0  --0 原始 1 准备动  2正在动  3点在空白了
    nc.iconLength=0
    --移动到的
    nc.movedIcon=nil
    nc.movedId=0
    nc.touchedScaleX=1
    nc.touchedScaleY=1

    return nc
end

--设置或修改每个Tab页签
function oceanExpeditionFormationDialog:resetTab()
    
    -- 当前阵型
    self.formationId = oceanExpeditionVoApi:getFormationId()
    -- 当前队伍序列
    self.teamIdxTb = G_clone(oceanExpeditionVoApi:getTeamIdxTb())

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-200))

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local mapSp = CCSprite:create("public/oceanExpedition/oceanExpeditionSeaBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    mapSp:setScaleX((G_VisibleSizeWidth-45)/mapSp:getContentSize().width)
    mapSp:setScaleY((self.panelLineBg:getContentSize().height-4)/mapSp:getContentSize().height)
    mapSp:setAnchorPoint(ccp(0.5,1))
    mapSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-92)
    self.bgLayer:addChild(mapSp,1)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.touchEnable==false then
            do return end
        end
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("oceanExpedition_formation_info_3",{oceanExpeditionCfg.noLineupTime}),getlocal("oceanExpedition_formation_info_2"),getlocal("oceanExpedition_formation_info_1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23,nil,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,1))
    infoItem:setPosition(G_VisibleSizeWidth-60,G_VisibleSizeHeight-115)

    local function saveHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.touchEnable==false then
            do return end
        end
        local checkFlag,param = oceanExpeditionVoApi:checkCanSetTroops()
        if checkFlag>0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_setTroop_prompt_"..checkFlag,{param}),28)
            self:tabClickColor(self.oldSelectedTabIndex)
            do return end
        end
        local function saveCallBack()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("BossBattle_saveOk"),28)
            self:close()
            eventDispatcher:dispatchEvent("oe.waitBattle.refresh")
        end
        oceanExpeditionVoApi:requestSaveFormation(saveCallBack,self.formationId,self.teamIdxTb)
    end
    local saveItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",saveHandler,nil,getlocal("collect_border_save"),26)
    saveItem:setAnchorPoint(ccp(0.5,0.5))
    saveItem:setPosition(G_VisibleSizeWidth/2,60)
    saveItem:setScale(0.85)

    self.selectSp = CCSprite:createWithSpriteFrameName("oe_formation_btn_2.png")
    self.selectSp:setAnchorPoint(ccp(0.5,0.5))
    self.selectSp:setPosition(-9999,-9999)
    self.bgLayer:addChild(self.selectSp,11)

    local allMenu = CCMenu:createWithItem(infoItem)

    local formationPosY = 160
    if G_VisibleSizeHeight==960 then
        formationPosY = formationPosY + 320
    else
        formationPosY = formationPosY + 430
    end
    local btnTb = {}
    local function changeHander(tag)
        if self.touchEnable==false then
            do return end
        end
        if self.formationId==tag then
            do return end
        end
        self.formationId = tag
        for k,v in pairs(btnTb) do
            if k==tag then
                v:setEnabled(false)
                if self.selectSp then
                    self.selectSp:setPosition(v:getPositionX(),v:getPositionY()+v:getContentSize().height/2)
                end
            else
                v:setEnabled(true)
            end
        end
        self:refreshFormation()
    end
    local formationTb = oceanExpeditionCfg.formation
    local formationNum = SizeOfTable(formationTb)
    local posXTb = G_getIconSequencePosx(2,115,G_VisibleSizeWidth/2,formationNum)
    local touchPosYMin = formationPosY
    for k,v in pairs(formationTb) do
        local formationItem = GetButtonItem4("oe_formation_btn_1.png","oe_formation_btn_1.png","oe_formation_"..k..".png",changeHander)
        formationItem:setAnchorPoint(ccp(0.5,0))
        formationItem:setPosition(posXTb[k],formationPosY)

        allMenu:addChild(formationItem)
        formationItem:setTag(k)
        btnTb[k] = formationItem

        if k==self.formationId and self.selectSp then
            self.selectSp:setPosition(formationItem:getPositionX(),formationItem:getPositionY()+formationItem:getContentSize().height/2)
            formationItem:setEnabled(false)
        end
        touchPosYMin = formationPosY + formationItem:getContentSize().height + 10
    end
    
    allMenu:addChild(saveItem)
    allMenu:setPosition(0,0)
    allMenu:setTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(allMenu,10)

    self.touchRect = CCRect(0,touchPosYMin,G_VisibleSizeWidth,G_VisibleSizeHeight-100)
end

function oceanExpeditionFormationDialog:resetTouchParams()
    self.iconTab={}
    self.posTab={}
    self.touchArr={}
    self.multTouch=false
    self.isMoved=false
    self.firstOldPos=nil
    self.secondOldPos=nil
    self.touchedIcon=nil
    self.touchedId=0
    self.movedType=0  --0 原始 1 准备动  2正在动  3点在空白了
    self.iconLength=0
    --移动到的
    self.movedIcon=nil
    self.movedId=0
    self.touchedScaleX=1
    self.touchedScaleY=1
end

-- 刷新阵型
function oceanExpeditionFormationDialog:refreshFormation()
    self.touchEnable = false
    self:resetTouchParams()
    self:initContent()
    self.touchEnable = true
end

function oceanExpeditionFormationDialog:initContent()
        
    if self.topLayer~=nil then
        self.topLayer:removeFromParentAndCleanup(true)
        self.topLayer = nil
    end

    self.topLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    self.topLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.topLayer:setAnchorPoint(ccp(0.5,0.5))
    self.topLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.topLayer:setOpacity(0)
    self.bgLayer:addChild(self.topLayer,2)

    if self.clayer then
        self.clayer:removeFromParentAndCleanup(true)
        self.clayer = nil
    end

    self.clayer=CCLayer:create()
    self.bgLayer:addChild(self.clayer,self.layerNum*20)

    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.clayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-3,true)
    self.clayer:setTouchPriority(-(self.layerNum-1)*20-3)
    self.clayer:setTouchEnabled(true)

    local posTb = oceanExpeditionVoApi:getFormationPos()
    local posYDiff = G_VisibleSizeHeight/2+110
    if G_VisibleSizeHeight>960 then
        posYDiff = posYDiff + 50
    end

    
    for k,v in pairs(posTb[self.formationId]) do

        local cellBg = CCSprite:createWithSpriteFrameName("oe_formation_bg_1.png")
        cellBg:setAnchorPoint(ccp(0.5,0.5))
        cellBg:setPosition(v.x,v.y+posYDiff)
        self.topLayer:addChild(cellBg,1)

        local indexSp = CCSprite:createWithSpriteFrameName("oe_index_"..k..".png")
        indexSp:setAnchorPoint(ccp(1,0.5))
        indexSp:setPosition(cellBg:getContentSize().width-6,cellBg:getContentSize().height/2-1)
        cellBg:addChild(indexSp,2)

        local fleetSp = CCSprite:createWithSpriteFrameName("oe_formation_fleet.png")
        fleetSp:setAnchorPoint(ccp(0.5,0.5))
        fleetSp:setPosition(cellBg:getPosition())
        self.topLayer:addChild(fleetSp,5)

        self.posTab[k] = ccp(fleetSp:getPositionX(),fleetSp:getPositionY())
        self.iconTab[k] = fleetSp

        local flagPic = "oe_team_id_bg.png"
        if self.teamIdxTb[k]==0 then
            flagPic = "oe_job_1.png"
        end

        local flagSp = CCSprite:createWithSpriteFrameName(flagPic)
        flagSp:setAnchorPoint(ccp(0.5,0))
        flagSp:setPosition(fleetSp:getContentSize().width/2,fleetSp:getContentSize().height+5)
        flagSp:setTag(2)
        fleetSp:addChild(flagSp)

        if self.teamIdxTb[k] and self.teamIdxTb[k]>0 then
            local teamIdLb = GetTTFLabelWrap(self.teamIdxTb[k],G_t5,CCSizeMake(flagSp:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            teamIdLb:setAnchorPoint(ccp(0.5,0.5))
            teamIdLb:setPosition(flagSp:getContentSize().width/2,flagSp:getContentSize().height/2+2)
            flagSp:addChild(teamIdLb)
        end
    end

    self:initFormationDesc()
end

function oceanExpeditionFormationDialog:initFormationDesc()

    if self.descLayer~=nil then
        self.descLayer:removeFromParentAndCleanup(true)
        self.descLayer = nil
    end

    self.descLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    self.descLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.descLayer:setAnchorPoint(ccp(0.5,0.5))
    self.descLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.descLayer:setOpacity(0)
    self.bgLayer:addChild(self.descLayer,2)

    local blackBgHeight = 400
    local fontDiffY = 25

    if G_VisibleSizeHeight==960 then
        blackBgHeight = 300
        fontDiffY = 10
    end

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setContentSize(CCSize(G_VisibleSizeWidth-50,blackBgHeight))
    blackBg:setPosition(G_VisibleSizeWidth/2,115)
    self.descLayer:addChild(blackBg)

    local promptLb = GetTTFLabelWrap(getlocal("oceanExpedition_formation_prompt"),G_t5,CCSizeMake(blackBg:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    promptLb:setAnchorPoint(ccp(0.5,0))
    promptLb:setPosition(blackBg:getContentSize().width/2,blackBg:getContentSize().height+15)
    blackBg:addChild(promptLb)

    local headerBg = CCSprite:createWithSpriteFrameName("killRace_header_bg_2.png")
    headerBg:setAnchorPoint(ccp(0.5,1))
    headerBg:setPosition(blackBg:getContentSize().width/2,blackBg:getContentSize().height)
    blackBg:addChild(headerBg)

    local formationInfo = oceanExpeditionVoApi:getFormationInfo(self.formationId)

    local formationLb = GetTTFLabelWrap(formationInfo.name,G_t5,CCSizeMake(headerBg:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    formationLb:setAnchorPoint(ccp(0.5,0.5))
    formationLb:setPosition(headerBg:getContentSize().width/2,headerBg:getContentSize().height/2)
    headerBg:addChild(formationLb)

    local fontWidth = blackBg:getContentSize().width-60

    local formationLikeLb = GetTTFLabelWrap(getlocal("oceanExpedition_formation_son",{formationInfo.sonName}),G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    formationLikeLb:setAnchorPoint(ccp(0,1))
    formationLikeLb:setPosition(30,headerBg:getPositionY()-headerBg:getContentSize().height-fontDiffY)
    formationLikeLb:setColor(G_ColorEquipGreen)
    blackBg:addChild(formationLikeLb)

    local formationFearLb = GetTTFLabelWrap(getlocal("oceanExpedition_formation_dad",{formationInfo.dadName}),G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    formationFearLb:setAnchorPoint(ccp(0,1))
    formationFearLb:setPosition(formationLikeLb:getPositionX(),formationLikeLb:getPositionY()-formationLikeLb:getContentSize().height-fontDiffY)
    formationFearLb:setColor(G_ColorRedFlower)
    blackBg:addChild(formationFearLb)

    local formationDescLb = GetTTFLabelWrap(getlocal("oceanExpedition_formation_buff"),G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    formationDescLb:setAnchorPoint(ccp(0,1))
    formationDescLb:setPosition(formationFearLb:getPositionX(),formationFearLb:getPositionY()-formationFearLb:getContentSize().height-fontDiffY)
    formationDescLb:setColor(G_ColorGreen)
    blackBg:addChild(formationDescLb)

    for k,v in pairs(formationInfo.buff) do
        local effectLb = GetTTFLabelWrap(v,G_t5,CCSizeMake((fontWidth-30)/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        effectLb:setAnchorPoint(ccp(0,1))
        effectLb:setPosition(formationDescLb:getPositionX()+((k-1)%2)*((fontWidth-30)/2+30),formationDescLb:getPositionY()-formationDescLb:getContentSize().height-fontDiffY-math.floor((k-1)/2)*(30+fontDiffY))
        blackBg:addChild(effectLb)
    end
end

--设置对话框里的tableView
function oceanExpeditionFormationDialog:initTableView()
    self:initContent()
end

function oceanExpeditionFormationDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function oceanExpeditionFormationDialog:isHasIconWithPos(x,y,isMoveEnd)
    local tIcon = nil
    local idx = 0
    if isMoveEnd==true then
        for i=1,6 do
            local tempIcon = self.iconTab[i]
            local tPos = self.posTab[i]
            local tRect = CCRect(tPos.x-tempIcon:getContentSize().width/2,tPos.y-tempIcon:getContentSize().height/2,tempIcon:getContentSize().width,tempIcon:getContentSize().height)
            if tRect:containsPoint(ccp(x,y))==true then
                local isTouchedSoldier = false
                if tempIcon:getChildByTag(2) then
                    isTouchedSoldier=true
                end
                return tempIcon,i,isTouchedSoldier
            end
        end
    else
        for i=1,6 do
            local tempIcon = self.iconTab[i]
            local tPos = self.posTab[i]        
            local tRect = CCRect(tPos.x-tempIcon:getContentSize().width/2,tPos.y-tempIcon:getContentSize().height/2,tempIcon:getContentSize().width,tempIcon:getContentSize().height)
            if tRect:containsPoint(ccp(x,y))==true then
                local isTouchedSoldier = false
                if tempIcon:getChildByTag(2) then
                    isTouchedSoldier=true
                end
                return tempIcon,i,isTouchedSoldier
            end
        end
    end
    return tIcon,idx
end

function oceanExpeditionFormationDialog:beginSwitch()
    if self.isMoved==false and self.movedType==1 then
        if self.touchedIcon~=nil then
            self.movedType=2
            self.touchedIcon:setScale(1.15)
            if self.topLayer then
                self.topLayer:reorderChild(self.touchedIcon,8)
            end
        end
    end
end

function oceanExpeditionFormationDialog:shakeIt(icon)

    local scaleToBig =  CCScaleTo:create(0.1,1.05)
    local scaleToNormal =  CCScaleTo:create(0.1,1)

    local acArr=CCArray:create()
    acArr:addObject(scaleToBig)
    acArr:addObject(scaleToNormal)
    
    local seq=CCSequence:create(acArr)
    icon:stopAllActions()
    icon:runAction(seq)
end 

function oceanExpeditionFormationDialog:touchEvent(fn,x,y,touch)
    if fn=="began" then
        if self.touchEnable==false or SizeOfTable(self.touchArr)>=1 or self.touchRect:containsPoint(ccp(x,y))==false then
            return 0
        end

        if self.bgLayer:isVisible()==false then
            return 0
        end

        local tIcon,tId,isTouchedSoldier = self:isHasIconWithPos(x,y)
        if tIcon==nil or tId==0 then
            return 0
        end

        self.touchedIcon=tIcon
        self.touchedId=tId

        if isTouchedSoldier==true then
            local function startMove()
                self:beginSwitch()
            end
            local callFuncS = CCCallFunc:create(startMove)
            local delayAction=CCDelayTime:create(1.0)
            local seq=CCSequence:createWithTwoActions(delayAction,callFuncS)
            self.touchedIcon:runAction(seq)
            self.movedType=1

        else
            self.movedType=3

        end

        self.isMoved=false
        self.touchArr[touch]=touch
        local touchIndex=0
        for k,v in pairs(self.touchArr) do
            local temTouch= tolua.cast(v,"CCTouch")
            if self and temTouch then
                if touchIndex==0 then
                     self.firstOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                else
                     self.secondOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                end
            end
            touchIndex=touchIndex+1
        end
        if touchIndex==1 then
            self.secondOldPos=nil
            self.lastTouchDownPoint=self.firstOldPos
        end
        if SizeOfTable(self.touchArr)>1 then
            self.multTouch=true
        else
            self.multTouch=false
        end
        return 1
    elseif fn=="moved" then
        if self.touchEnable==false then
             do
                return
             end
        end

        if self.movedType==3 then
             do
                return
             end
        end

        self.isMoved=true
        if self.multTouch==true then --双点触摸

        else --单点触摸

            local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
            local moveDisPos=ccpSub(curPos,self.firstOldPos)
            -- 部分安卓设备可能存在灵敏度问题
            local moveDisTmp=ccpSub(curPos,self.lastTouchDownPoint)
            if G_isIOS()==false then
                if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<13 then
                    self.isMoved=false
                    do return end
                end
            else
                if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<50 then
                    self.isMoved=false
                    do return end
                end
            end
            if self.movedType==1 then
                self.touchedIcon:stopAllActions()
                self.movedType=2
                self.touchedIcon:setScale(1.2)
                if self.topLayer then
                    self.topLayer:reorderChild(self.touchedIcon,8)
                end
            end

            if self.movedType==2 then
                self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x)*3,(curPos.y-self.firstOldPos.y)*3)
                local tmpPos=ccpAdd(ccp(self.touchedIcon:getPosition()),ccp(moveDisPos.x,moveDisPos.y))
                self.touchedIcon:setPosition(tmpPos)
                self.firstOldPos=curPos
                self.isMoving=true

                -- 移动到的
                local tIcon,tId,isTouchedSoldier  = self:isHasIconWithPos(self.touchedIcon:getPositionX(),self.touchedIcon:getPositionY(),true)
                if tId~=self.movedId and self.movedIcon then

                    local tempSp = nil
                    if self.movedIcon and self.movedIcon:getChildByTag(2) then
                        tempSp = tolua.cast(self.movedIcon:getChildByTag(2):getChildByTag(12),"CCSprite")
                    end
                    if tempSp then
                        tempSp:setOpacity(255)
                    end
                    self.movedIcon=nil
                    self.movedId=0
                    
                end

                if tIcon~=nil and tId~=0 and isTouchedSoldier and tId~=self.movedId and tId~=self.touchedId then
                    self.movedIcon=tIcon
                    local tempSp = nil
                    if tIcon:getChildByTag(2) then
                        tempSp = tolua.cast(tIcon:getChildByTag(2):getChildByTag(12),"CCSprite")
                    end
                    if tempSp then
                        tempSp:setOpacity(100)
                    end
                    self.movedId=tId
                end
            end
        end
    elseif fn=="ended" then
        if self.touchEnable==false then
             do
                return
             end
        end
        if self.touchArr[touch]~=nil then
           self.touchArr[touch]=nil
           local touchIndex=0
            for k,v in pairs(self.touchArr) do
                if touchIndex==0 then
                     self.firstOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                else
                     self.secondOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                end
                touchIndex=touchIndex+1
            end
            if touchIndex==1 then
                self.secondOldPos=nil
            end
            if SizeOfTable(self.touchArr)>1 then
                self.multTouch=true
            else
                self.multTouch=false
            end
        end
        if self.isMoving==true then
            self.isMoving=false

            local tmpToPos=ccp(self.touchedIcon:getPosition())

            local positionY = G_VisibleSizeHeight/2-10-32+5

            local positionX=120+(self.touchedId-1)*200

            local XL = 0

            --优化拖动
            if (x-positionX > 30 and x-positionX <100) then
                XL=100
            end
            if (x-positionX > -100 and x-positionX < -30) then
                XL=-100
            end

            local tIcon,tId = self:isHasIconWithPos(self.touchedIcon:getPositionX(),self.touchedIcon:getPositionY(),true)

            local iconPos = nil


            if tIcon~=nil and tId~=0 and tId~=self.touchedId then

                tIcon:setPosition(self.posTab[self.touchedId])
                self:shakeIt(tIcon)
                self.iconTab[self.touchedId]=tIcon
                self.iconTab[tId]=self.touchedIcon

                tIcon:setTag(self.touchedId)
                self.touchedIcon:setTag(tId)

                iconPos=self.posTab[tId]

                self:exchangeTeamId(self.touchedId,tId)
            end

            if iconPos then
                self.touchedIcon:setPosition(iconPos)
                self:shakeIt(self.touchedIcon)
            else 
                self.touchedIcon:setPosition(self.posTab[self.touchedId])
            end

            local function endMove()
                self.touchedIcon:setScale(1)
                if self.topLayer then
                    self.topLayer:reorderChild(self.touchedIcon,5)
                end

                self.touchedIcon=nil
                self.touchedId=0
                self.movedType=0

                if self.movedIcon and self.movedIcon:getChildByTag(2) and self.movedIcon:getChildByTag(2):getChildByTag(12) then
                    local tempSp = tolua.cast(self.movedIcon:getChildByTag(2):getChildByTag(12),"CCSprite")
                    if tempSp then
                        tempSp:setOpacity(255)
                    end
                    
                    self.movedIcon=nil
                    self.movedId=0
                end

            end
            endMove()
        else

            if self.touchedIcon~=nil and self.touchedId~=0 and (self.movedType==1 or self.movedType==3)then
            elseif self.touchedIcon~=nil and self.touchedId~=0 and self.movedType==2 then
                self.touchedIcon:setScale(1)
                if self.topLayer then
                    self.topLayer:reorderChild(self.touchedIcon,5)
                end
            end
            self.touchedIcon:stopAllActions()
            self.movedType=0
        end
    else

        if self.touchedIcon then
            self.touchedIcon:setPosition(self.posTab[self.touchedId])
            self.touchedIcon:setScale(1)
            if self.topLayer then
                self.topLayer:reorderChild(self.touchedIcon,5)
            end
        end

        self.touchedIcon=nil
        self.touchedId=0
        self.movedType=0

        if self.movedIcon then
            local tempSp = tolua.cast(self.movedIcon:getChildByTag(2):getChildByTag(12),"CCSprite")
             if tempSp then
                tempSp:setOpacity(255)
            end
            self.movedIcon=nil
            self.movedId=0
        end
        self.touchArr=nil
        self.touchArr={}
    end
end

function oceanExpeditionFormationDialog:exchangeTeamId(oldIdx,newIdx)
    local tmpId = self.teamIdxTb[oldIdx]
    self.teamIdxTb[oldIdx] = self.teamIdxTb[newIdx]
    self.teamIdxTb[newIdx] = tmpId
end

function oceanExpeditionFormationDialog:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil    

    G_displayAllCommonDialog()
end


    