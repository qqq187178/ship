-- 跨服军演 设置部队 总览 对比玩家
crossDrillSetTroopVsTab={}
function crossDrillSetTroopVsTab:new(targetInfo)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	
    nc.targetInfo = targetInfo
    nc.allTroop = {}
    nc.isMoved = false
    nc.movedType = 0
    nc.iconTab = {}
    nc.posTab = {}
    nc.touchEnable = true
    nc.touchArr = {}
    nc.needRefreshFlag = false
    nc.lastTroopOrder = {1,2,3}

	return nc
end

function crossDrillSetTroopVsTab:init(layerNum,parent,selectUserDialog)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
    self.selectUserDialog=selectUserDialog
	self:initTabLayer()

    local function refreshListener(event,data)
        if self.bgLayer and tolua.cast(self.bgLayer,"CCLayer") then
            self.needRefreshFlag = true
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("crossDrill.troopTab.refresh",refreshListener)

	return self.bgLayer
end

function crossDrillSetTroopVsTab:initTabLayer()

    local topBg = CCSprite:createWithSpriteFrameName("crossDrill_vsBg.png")
    topBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90-105)
    self.bgLayer:addChild(topBg)

    local vsSp = CCSprite:createWithSpriteFrameName("crossDrill_3v3.png")
    vsSp:setPosition(getCenterPoint(topBg))
    topBg:addChild(vsSp)

    local paramsMy = {}
    paramsMy.posX = 10
    paramsMy.posY = topBg:getContentSize().height-6.5
    paramsMy.headWidth = 85
    paramsMy.parent = topBg
    paramsMy.pic = playerVoApi:getPic()
    local picOther = playerVoApi:getPicOther()
    paramsMy.border = picOther[1] or {}
    paramsMy.add = picOther[2] or {}
    G_addPhotoCommon(paramsMy)

    local myServerLb = GetTTFLabelWrap(getlocal("crossDrill_serverId",{base.curZoneID}),G_getLS(20,16),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    myServerLb:setAnchorPoint(ccp(0,1))
    myServerLb:setPosition(paramsMy.posX+paramsMy.headWidth+5,paramsMy.posY)
    topBg:addChild(myServerLb)

    local myNameLb = GetTTFLabelWrap(playerVoApi:getPlayerName(),G_getLS(20,16),CCSizeMake(myServerLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    myNameLb:setAnchorPoint(ccp(0,0.5))
    myNameLb:setPosition(myServerLb:getPositionX(),paramsMy.posY-paramsMy.headWidth/2)
    topBg:addChild(myNameLb)

    local powerIcon = CCSprite:createWithSpriteFrameName("crossDrill_fightIcon.png")
    powerIcon:setAnchorPoint(ccp(0,0))
    powerIcon:setPosition(myNameLb:getPositionX(),paramsMy.posY-paramsMy.headWidth-3)
    powerIcon:setScale(0.75)
    topBg:addChild(powerIcon)

    local powerLb = GetTTFLabelWrap(FormatNumber(playerVoApi:getPlayerPower()),G_getLS(20,16),CCSizeMake(myServerLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    powerLb:setAnchorPoint(ccp(0,0.5))
    powerLb:setPosition(powerIcon:getPositionX()+powerIcon:getContentSize().width*powerIcon:getScale()+5,powerIcon:getPositionY()+powerIcon:getContentSize().height*powerIcon:getScale()/2)
    topBg:addChild(powerLb)

    local paramsVs = {}
    paramsVs.posX = topBg:getContentSize().width-10-paramsMy.headWidth
    paramsVs.posY = paramsMy.posY
    paramsVs.headWidth = paramsMy.headWidth
    paramsVs.parent = topBg
    paramsVs.pic = self.targetInfo[8] or 100
    paramsVs.border = self.targetInfo[9] or ""
    paramsVs.add = self.targetInfo[10] or ""
    G_addPhotoCommon(paramsVs)

    local vsServerLb = GetTTFLabelWrap(getlocal("crossDrill_serverId",{self.targetInfo[2]}),G_getLS(20,16),CCSizeMake(120,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
    vsServerLb:setAnchorPoint(ccp(1,1))
    vsServerLb:setPosition(paramsVs.posX-5,paramsVs.posY)
    topBg:addChild(vsServerLb)

    local vsNameLb = GetTTFLabelWrap(crossDrillVoApi:getChallengerName(self.targetInfo[11],self.targetInfo[3]),G_getLS(20,16),CCSizeMake(vsServerLb:getContentSize().width,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
    vsNameLb:setAnchorPoint(ccp(1,0.5))
    vsNameLb:setPosition(vsServerLb:getPositionX(),paramsVs.posY-paramsVs.headWidth/2)
    topBg:addChild(vsNameLb)

    local vsPowerIcon = CCSprite:createWithSpriteFrameName("crossDrill_fightIcon.png")
    vsPowerIcon:setAnchorPoint(ccp(1,0))
    vsPowerIcon:setPosition(vsNameLb:getPositionX(),paramsVs.posY-paramsVs.headWidth-3)
    vsPowerIcon:setScale(0.75)
    topBg:addChild(vsPowerIcon)

    local vsPowerLb = GetTTFLabelWrap(FormatNumber(self.targetInfo[5]),G_getLS(20,16),CCSizeMake(vsServerLb:getContentSize().width,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
    vsPowerLb:setAnchorPoint(ccp(1,0.5))
    vsPowerLb:setPosition(vsPowerIcon:getPositionX()-vsPowerIcon:getContentSize().width*vsPowerIcon:getScale()-5,vsPowerIcon:getPositionY()+vsPowerIcon:getContentSize().height*vsPowerIcon:getScale()/2)
    topBg:addChild(vsPowerLb)

    self.clayer=CCLayer:create()
    self.bgLayer:addChild(self.clayer,(self.layerNum+1)*20)
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.clayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-3,true)
    self.clayer:setTouchPriority(-(self.layerNum-1)*20-3)
    self.clayer:setTouchEnabled(true)

    local function operatorHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:battleHandler()
    end
    local attackItem=GetButtonItem6("newUI_btn2.png",operatorHandler,getlocal("sham_fightTitle"),G_getLS(23,18))
    attackItem:setPosition(G_VisibleSizeWidth/2,80)

    local operatorBtn=CCMenu:createWithItem(attackItem)
    operatorBtn:setPosition(0,0)
    operatorBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(operatorBtn,2)

    local bottomDescLb = GetTTFLabelWrap(getlocal("crossDrill_setTroopBottom"),G_getLS(20,16),CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    bottomDescLb:setAnchorPoint(ccp(0.5,0))
    bottomDescLb:setPosition(G_VisibleSizeWidth/2,10)
    bottomDescLb:setColor(G_strongWarningColor)
    self.bgLayer:addChild(bottomDescLb,2)

    self:initTroops()
end

function crossDrillSetTroopVsTab:initTroops()

    if self.troopLayer ~= nil then
        self.troopLayer:removeFromParentAndCleanup(true)
        self.troopLayer = nil
    end

    self.iconTab = {}
    self.posTab = {}
    self.allTroop = {}

    self.touchedIcon=nil
    self.touchedId=0
    self.movedType=0
    self.movedIcon=nil
    self.movedId=0
    self.touchArr=nil
    self.touchArr={}

    self.troopLayer = CCLayer:create()
    self.bgLayer:addChild(self.troopLayer)

    local startPosY = G_VisibleSizeHeight-80-90-80
    local endPosY = 125
    local cellHeight = (startPosY-endPosY)/3
    self.touchRect = CCRect(0,endPosY,G_VisibleSizeWidth,startPosY)
    local myTroopOrder = self:getTroopOrder()
    for troopIdx = 1, 3, 1 do
        local headBg = CCSprite:createWithSpriteFrameName("newUI_titleBkg1.png")
        headBg:setAnchorPoint(ccp(0.5,1))
        headBg:setPosition(G_VisibleSizeWidth/2,startPosY)
        self.troopLayer:addChild(headBg)
        startPosY = startPosY - cellHeight

        local headLb = GetTTFLabelWrap(getlocal("world_war_battle_num_"..troopIdx),G_getLS(20,16),CCSizeMake(190,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        headLb:setPosition(getCenterPoint(headBg))
        headBg:addChild(headLb)

        local troopBgHeight = cellHeight-headBg:getContentSize().height-10
        for cellIdx = 1, 2, 1 do
            local orderIdx = cellIdx == 1 and myTroopOrder[troopIdx] or troopIdx
            local troopBg = CCSprite:createWithSpriteFrameName("crossDrill_myTroopBg.png")
            troopBg:setAnchorPoint(ccp(0.5,0.5))
            self.troopBgScaleY = 1
            if troopBgHeight < troopBg:getContentSize().height then
                self.troopBgScaleY = troopBgHeight/troopBg:getContentSize().height
                troopBg:setScaleY(self.troopBgScaleY)
            end
            troopBg:setPosition(G_VisibleSizeWidth/2+(troopBg:getContentSize().width/2+10)*math.pow(-1,cellIdx),headBg:getPositionY()-headBg:getContentSize().height-5-troopBg:getContentSize().height*self.troopBgScaleY/2)
            if cellIdx==2 then
                troopBg:setOpacity(0)
            end
            troopBg:setTag(orderIdx)
            if cellIdx == 1 then
                self.iconTab[troopIdx] = troopBg
                self.posTab[troopIdx] = ccp(troopBg:getPositionX(), troopBg:getPositionY())
            end
            self.troopLayer:addChild(troopBg,5)

            local bgWidth = troopBg:getContentSize().width
            local bgHeight = troopBg:getContentSize().height

            if cellIdx == 1 then
                local IdxSp = CCSprite:createWithSpriteFrameName("crossDrill_index"..orderIdx..".png")
                IdxSp:setPosition(32,bgHeight-55)
                troopBg:addChild(IdxSp)

                local exchangeSp = CCSprite:createWithSpriteFrameName("crossDrill_exchange.png")
                exchangeSp:setPosition(IdxSp:getPositionX(),47)
                troopBg:addChild(exchangeSp)
            end

            local fleetPosX = 70
            local fleetPosY = troopBg:getContentSize().height - G_is5x(15,5)
            local fleetInfo = crossDrillVoApi:getTroopFleetInfo(cellIdx ==2 and self.targetInfo[1] or nil,orderIdx)
            if self.allTroop[cellIdx] == nil then
                self.allTroop[cellIdx] = {}
            end
            self.allTroop[cellIdx][troopIdx] = fleetInfo
            local fleetWidth = 70
            for k, v in pairs(fleetInfo) do
                local fleetSp,fleetNumLb = nil, nil
                if v[1] and v[2] then
                    fleetSp = tankVoApi:getFleetPicSp(v[1],nil,4)
                    fleetNumLb = GetTTFLabelWrap(v[2],20,CCSizeMake(fleetWidth,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
                else
                    fleetSp = CCSprite:createWithSpriteFrameName("crossDrill_empty.png")
                end
                fleetSp:setAnchorPoint(ccp(0,1))
                fleetSp:setPosition(fleetPosX+((k-1)%3)*(fleetWidth+7),fleetPosY)
                fleetSp:setScale(fleetWidth/fleetSp:getContentSize().width)
                troopBg:addChild(fleetSp,1)

                if fleetNumLb then
                    fleetNumLb:setAnchorPoint(ccp(1,0))
                    fleetNumLb:setPosition(fleetSp:getPositionX()+fleetSp:getContentSize().width*fleetSp:getScale()-5,fleetSp:getPositionY()-fleetSp:getContentSize().height*fleetSp:getScale()+2)
                    troopBg:addChild(fleetNumLb,2)
                end

                if k == 3 then
                    fleetPosY = fleetPosY - 10 - fleetWidth*self.troopBgScaleY
                end
            end
        end
    end
end

function crossDrillSetTroopVsTab:isHasIconWithPos(x,y,isMoveEnd)
    local tIcon = nil
    local idx = 0
    if isMoveEnd==true then
        for i=1,3,1 do
            local tempIcon = self.iconTab[i]
            local tPos = self.posTab[i]
            local tRect = CCRect(tPos.x-tempIcon:getContentSize().width/2,tPos.y-tempIcon:getContentSize().height*self.troopBgScaleY/2,tempIcon:getContentSize().width,tempIcon:getContentSize().height*self.troopBgScaleY)
            if tRect:containsPoint(ccp(x,y))==true then
                isTouchedSoldier=true
                return tempIcon,i,isTouchedSoldier
            end
        end
    else
        for i=1,3,1 do
            local tempIcon = self.iconTab[i]
            local tPos = self.posTab[i]
            local tRect = CCRect(tPos.x-tempIcon:getContentSize().width/2,tPos.y-tempIcon:getContentSize().height*self.troopBgScaleY/2,tempIcon:getContentSize().width,tempIcon:getContentSize().height*self.troopBgScaleY)
            if tRect:containsPoint(ccp(x,y))==true then
                isTouchedSoldier=true
                return tempIcon,i,isTouchedSoldier
            end
        end
    end
    return tIcon,idx
end

function crossDrillSetTroopVsTab:beginSwitch()
    if self.isMoved==false and self.movedType==1 then
        if self.touchedIcon~=nil then
            self.movedType=2
            self.touchedIcon:setScale(1.15)
            self.troopLayer:reorderChild(self.touchedIcon,8)
        end
    end
end

function crossDrillSetTroopVsTab:touchEvent(fn,x,y,touch)
    -- print("touchEvent",fn,x,y,touch)
    if fn=="began" then
        if self.touchEnable==false or SizeOfTable(self.touchArr)>=1 or self.touchRect:containsPoint(ccp(x,y))==false then
            return 0
        end

        if self.bgLayer:isVisible()==false then
            return 0
        end

        local tIcon,tId,isTouchedSoldier = self:isHasIconWithPos(x,y)
        -- print("vs Tab touch event",tId,isTouchedSoldier)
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
            do return end
        end

        if self.movedType==3 then
            do return end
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
                self.troopLayer:reorderChild(self.touchedIcon,8)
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
                    self.movedIcon=nil
                    self.movedId=0
                end
                if tIcon~=nil and tId~=0 and isTouchedSoldier and tId~=self.movedId and tId~=self.touchedId then
                    self.movedIcon=tIcon
                    self.movedId=tId
                end
            end
        end
    elseif fn=="ended" then
        if self.touchEnable==false then
            do return end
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
                iconPos=self.posTab[tId]
            end
            self:getTroopOrder()
            if iconPos then
                self.touchedIcon:setPosition(iconPos)
                self:shakeIt(self.touchedIcon)
            else 
                self.touchedIcon:setPosition(self.posTab[self.touchedId])
            end
            local function endMove()
                self.touchedIcon:setScale(1)
                self.troopLayer:reorderChild(self.touchedIcon,5)
                self.touchedIcon=nil
                self.touchedId=0
                self.movedType=0
                if self.movedIcon then
                    self.movedIcon=nil
                    self.movedId=0
                end
            end
            endMove()
        end
    else
        if self.touchedIcon then
            self.touchedIcon:setPosition(self.posTab[self.touchedId])
            self.touchedIcon:setScale(1)
            self.troopLayer:reorderChild(self.touchedIcon,5)
        end
        self.touchedIcon=nil
        self.touchedId=0
        self.movedType=0
        if self.movedIcon then
            self.movedIcon=nil
            self.movedId=0
        end
        self.touchArr=nil
        self.touchArr={}
    end
end

function crossDrillSetTroopVsTab:shakeIt(icon)
    local scaleToBig =  CCScaleTo:create(0.1,1.05)
    local scaleToNormal =  CCScaleTo:create(0.1,1)
    local acArr=CCArray:create()
    acArr:addObject(scaleToBig)
    acArr:addObject(scaleToNormal)
    local seq=CCSequence:create(acArr)
    icon:stopAllActions()
    icon:runAction(seq)
end 

function crossDrillSetTroopVsTab:getTroopOrder()
    if self.iconTab and #self.iconTab>0 then
        self.lastTroopOrder = {}
        for k,v in pairs(self.iconTab) do
            table.insert(self.lastTroopOrder, v:getTag())
        end
    end
    return self.lastTroopOrder
end

function crossDrillSetTroopVsTab:battleHandler()
    if crossDrillVoApi:checkCanBattle() == false then
        do return end
    end
    local function battleCallBack()
        if self.selectUserDialog then
            self.selectUserDialog:close()
        end
        self:close()
    end
    local troopInfo = {{},{}}
    local troopOrder = self:getTroopOrder()
    for k,v in pairs(troopOrder) do
        table.insert(troopInfo[1],self.allTroop[1][v])
    end
    troopInfo[2] = self.allTroop[2]
    crossDrillVoApi:requestBattle(battleCallBack,self.targetInfo[3],self.targetInfo[4],troopOrder,self.layerNum+1,troopInfo)
end

function crossDrillSetTroopVsTab:checkRefresh()
    if self.needRefreshFlag == true then
        self.needRefreshFlag = false
        self:initTroops()
    end
end

function crossDrillSetTroopVsTab:close()
    if self and self.parent and self.parent.close then
        self.parent:close()
    end
end

function crossDrillSetTroopVsTab:dispose()

    eventDispatcher:removeEventListener("crossDrill.troopTab.refresh",self.refreshListener)

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
