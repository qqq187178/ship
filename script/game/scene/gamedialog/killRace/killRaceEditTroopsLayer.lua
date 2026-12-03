-- 夺海奇兵 编辑布阵界面
killRaceEditTroopsLayer={}

function killRaceEditTroopsLayer:new()
	local nc={
        clayer=nil,            --背景sprite
        layerNum=nil,
        troopType = 0,
        parentLayer=nil,
        touchRect=CCRect(0,115,G_VisibleSizeWidth,G_VisibleSizeHeight-400),
        iconTab={},
        posTab={},
        touchArr={},
        multTouch=false,
        isMoved=false,
        firstOldPos=nil,
        secondOldPos=nil,
        touchedIcon=nil,
        touchedId=0,
        movedType=0, --0 原始 1 准备动  2正在动  3点在空白了
        iconLength=0,
        --移动到的
        movedIcon=nil,
        movedId=0,
        touchedScaleX=1,
        touchedScaleY=1,
        tHeight = G_VisibleSizeHeight/2+240,
        nullTankTb = {},
        isShowTank=1,
        selectCallBack = nil, -- 选择舰队之后的回调
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function killRaceEditTroopsLayer:initLayer(troopType,layer,layerNum,layerHeight,selectCallBack)

    self.layerNum=layerNum
    self.troopType=troopType
    self.parentLayer=layer
    self.selectCallBack = selectCallBack

	self.clayer=CCLayer:create()
	layer:addChild(self.clayer,layerNum*20)

    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.clayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-3,true)
    self.clayer:setTouchPriority(-(self.layerNum-1)*20-3)
    self.clayer:setTouchEnabled(true)

    self.tHeight = layerHeight

    local tHeight = self.tHeight
    
    local troopsBg = LuaCCScale9Sprite:createWithSpriteFrameName("troops_content_bg.png",CCRect(10, 10, 1, 1),function ()end)
    troopsBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-42,480))
    troopsBg:setTag(4534)
    troopsBg:setAnchorPoint(ccp(0.5,1))
    troopsBg:setPosition(ccp(G_VisibleSizeWidth/2,tHeight))
    layer:addChild(troopsBg)

    self:changeHeroOrTank(troopType,1,layer,layerNum)

    local heroSp = CCSprite:createWithSpriteFrameName("troops_no_hero.png")
    heroSp:setAnchorPoint(ccp(1,1))
    heroSp:setPosition(ccp(troopsBg:getContentSize().width-4,troopsBg:getContentSize().height-4))
    troopsBg:addChild(heroSp)

    local equipSp = CCSprite:createWithSpriteFrameName("troops_no_equip.png")
    equipSp:setAnchorPoint(ccp(0,0))
    equipSp:setPosition(ccp(4,4))
    troopsBg:addChild(equipSp)

end

function killRaceEditTroopsLayer:touchBlank(tag,isShowTank)
    if G_checkClickEnable()==false then
        do
            return
        end
    end
    if isShowTank==1 then
        PlayEffect(audioCfg.mouseClick)
        local function callBack(id,num)
            local sp=self.parentLayer:getChildByTag(tag)
            tankVoApi:setTanksByType(self.troopType,tag,id,num)
            self:addTouchSp(self.troopType,sp,id,num,self.layerNum,self.parentLayer,isShowTank)
            -- 刷新部队战斗力
            if self.selectCallBack then
                self.selectCallBack()
            end
        end
        killRaceVoApi:showSelectFleetSmallDialog(self.layerNum+1,callBack,tag)
    end
end


function killRaceEditTroopsLayer:changeHeroOrTank(troopType,isShowTank,layer,layerNum,tanksTb)

    local tHeight = self.tHeight

    self.isShowTank=isShowTank

    -- 排列按钮
    for i=0,1,1 do
        for j=0,2,1 do
            local tag=((j+1)+(i*3))
            local bgSp = tolua.cast(layer:getChildByTag(tag),"CCSprite")
            if bgSp ==nil then
                -- 有舰队或者将领才显示
                bgSp=CCSprite:createWithSpriteFrameName("troops_item_bg.png")
                bgSp:setTag(tag)
                bgSp:setOpacity(0)
                local tankX = 441
                local tankY = 98
                local yOff = 35
                -- 第一行需要向左移
                if j==0 then
                    tankX = 397
                elseif j==2 then -- 第二行需要向右移
                    tankX = 483
                end
                bgSp:setPosition(tankX-(bgSp:getContentSize().width-24)*i,tHeight-tankY-bgSp:getContentSize().height*j-yOff*j)
                layer:addChild(bgSp,2)

                local bgSp1 = CCSprite:createWithSpriteFrameName("troops_item_bg.png")
                bgSp1:setPosition(bgSp:getPositionX(),bgSp:getPositionY())
                layer:addChild(bgSp1,1)

                -- 舰队为空时显示
                local nullTankSp = CCSprite:createWithSpriteFrameName("troops_null_tank.png")
                nullTankSp:setAnchorPoint(ccp(0.5,0.5))
                nullTankSp:setPosition(ccp(bgSp1:getContentSize().width/2,bgSp1:getContentSize().height/2))
                nullTankSp:setVisible(false)
                bgSp1:addChild(nullTankSp,1)
                self.nullTankTb[tag] = nullTankSp

                local queueNum=CCSprite:createWithSpriteFrameName("troops_pos_"..tag..".png")
                queueNum:setAnchorPoint(ccp(1,0))
                queueNum:setPosition(ccp(bgSp1:getContentSize().width-8,8))   --(ccp(bgSp1:getContentSize().width/2,bgSp1:getContentSize().height/2))
                bgSp1:addChild(queueNum,1)

                self.posTab[tag] = ccp(bgSp:getPositionX(),bgSp:getPositionY())
                self.iconTab[tag] = bgSp

                -- 头顶文字背景
                local headNameBg=CCSprite:createWithSpriteFrameName("troops_name_bg.png")
                headNameBg:setAnchorPoint(ccp(0.5,0.5))
                headNameBg:setPosition(ccp(bgSp:getPositionX()-15,bgSp:getPositionY()+bgSp:getContentSize().height/2+headNameBg:getContentSize().height/2))
                headNameBg:setTag(65760+tag)
                layer:addChild(headNameBg,3)
            end

            -- 每次切换需要刷新背景
            bgSp:setOpacity(0)
            -- 移除掉之前add的touchSp,准备添加新的舰队或将领
            if bgSp:getChildByTag(2) then
                local sp2=bgSp:getChildByTag(2)
                if sp2 then
                    sp2:removeFromParentAndCleanup(true)
                end
            end

            --显示舰队
            if isShowTank==1 then
                -- 显示舰队空时的底图
                self.nullTankTb[tag]:setVisible(true)
                -- 舰队图像
                if tanksTb~=nil and SizeOfTable(tanksTb)>0 then
                    if tanksTb[tag]~=nil and SizeOfTable(tanksTb[tag])>0 then
                        local id=tanksTb[tag][1]
                        local num=tanksTb[tag][2]
                        if id~=0 then
                            self:addTouchSp(troopType,bgSp,id,num,layerNum,layer,isShowTank)
                            bgSp:setOpacity(255)
                        end                
                    end
                end
            end
        end
    end

    -- 刷新部队战斗力
    if self.selectCallBack then
        self.selectCallBack()
    end
end

function killRaceEditTroopsLayer:touchSoldier(tag,isShowTank)
    if isShowTank~=1 then
        do return end
    end
    PlayEffect(audioCfg.mouseClick)
    local parent = self.iconTab[tag]
    parent:setOpacity(0)
    tankVoApi:deleteTanksTbByType(self.troopType,tag)
    local spA=parent:getChildByTag(2)
    spA:removeFromParentAndCleanup(true)
    -- 刷新部队战斗力
    if self.selectCallBack then
        self.selectCallBack()
    end
end

function killRaceEditTroopsLayer:addTouchSp(troopType,parent,id,num,layerNum,layer,isShowTank)

    local addLayer=CCLayer:create()
    parent:addChild(addLayer)
    addLayer:setTag(2)

    -- 显示背景
    parent:setOpacity(255)

    --士兵图像
    local touchSp= CCSprite:createWithSpriteFrameName(tankCfg[id].icon)
    touchSp:setPosition(ccp(33+touchSp:getContentSize().width*0.5/2,parent:getContentSize().height/2+5))
    touchSp:setScale(0.5)
    touchSp:setTag(9000+self.isShowTank)
    addLayer:addChild(touchSp,3)
    
    local nls = 20
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" and G_getCurChoseLanguage()~="ja" then
        nls = 16
    end
    local soldiersLbName = GetTTFLabelWrap(getlocal(tankCfg[id].name),nls,CCSizeMake(130,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    soldiersLbName:setAnchorPoint(ccp(0,0.5))
    soldiersLbName:setPosition(ccp(touchSp:getPositionX()+touchSp:getContentSize().width*0.5/2+3,touchSp:getPositionY()+touchSp:getContentSize().height*0.5/2-13))
    addLayer:addChild(soldiersLbName,2)
    
    local soldiersLbNum = GetTTFLabel(num,20)
    soldiersLbNum:setAnchorPoint(ccp(0,0.5))
    soldiersLbNum:setPosition(ccp(touchSp:getPositionX()+touchSp:getContentSize().width*0.5/2+3,touchSp:getPositionY()-touchSp:getContentSize().height*0.5/2+10))
    addLayer:addChild(soldiersLbNum,2)
end

function killRaceEditTroopsLayer:isHasIconWithPos(x,y,isMoveEnd)
    local tIcon = nil
    local idx = 0


    if isMoveEnd==true then
        for i=1,6 do


            local tempIcon = self.iconTab[i]

            local tPos = self.posTab[i]
            local tRect = CCRect(tPos.x-100,tPos.y-tempIcon:getContentSize().height/2,200,tempIcon:getContentSize().height)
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

function killRaceEditTroopsLayer:beginSwitch()
    if self.isMoved==false and self.movedType==1 then
        if self.touchedIcon~=nil then
            print("beginSwitch")
            self.movedType=2
            self.touchedIcon:setScale(1.15)
            self.parentLayer:reorderChild(self.touchedIcon,8)
        end
    end
end

function killRaceEditTroopsLayer:touchEvent(fn,x,y,touch)
    -- print("touchEvent",fn,x,y,touch)
    if fn=="began" then
        if self.touchEnable==false or SizeOfTable(self.touchArr)>=1 or self.touchRect:containsPoint(ccp(x,y))==false then
            return 0
        end

        if self.parentLayer:isVisible()==false then
            return 0
        end

        local tIcon,tId,isTouchedSoldier = self:isHasIconWithPos(x,y)
        print("touch event",self.troopType,tId,isTouchedSoldier)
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
                if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<30 then
                    self.isMoved=false
                    do return end
                end
            end
            if self.movedType==1 then
                self.touchedIcon:stopAllActions()
                self.movedType=2
                self.touchedIcon:setScale(1.2)
                self.parentLayer:reorderChild(self.touchedIcon,8)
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

                if self.isShowTank==1 then
                    tankVoApi:exchangeTanksByType(self.troopType,self.touchedId,tId)
                end
            end

            if iconPos then
                self.touchedIcon:setPosition(iconPos)
                self:shakeIt(self.touchedIcon)
            else 
                self.touchedIcon:setPosition(self.posTab[self.touchedId])
            end

            local function endMove()

                self.touchedIcon:setScale(1)
                self.parentLayer:reorderChild(self.touchedIcon,5)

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

            self:resetQueueNum()
        else

            if self.touchedIcon~=nil and self.touchedId~=0 and (self.movedType==1 or self.movedType==3)then
                self:touchConfig(self.touchedId)
            elseif self.touchedIcon~=nil and self.touchedId~=0 and self.movedType==2 then
                -- self.touchedIcon:setOpacity(0)
                self.touchedIcon:setScale(1)
                self.parentLayer:reorderChild(self.touchedIcon,5)
            end
            self.touchedIcon:stopAllActions()
            self.movedType=0
        end
    else

        if self.touchedIcon then
            self.touchedIcon:setPosition(self.posTab[self.touchedId])
            -- self.touchedIcon:setOpacity(0)
            self.touchedIcon:setScale(1)
            self.parentLayer:reorderChild(self.touchedIcon,5)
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

function killRaceEditTroopsLayer:touchConfig(tId)

    if self.iconTab[tId]:getChildByTag(2) then
        if self.isShowTank==1 then
            self:touchSoldier(tId,1)
        end
    else
        self:touchBlank(tId,self.isShowTank)
    end
end


function killRaceEditTroopsLayer:shakeIt(icon)

    local scaleToBig =  CCScaleTo:create(0.1,1.05)
    local scaleToNormal =  CCScaleTo:create(0.1,1)

    local acArr=CCArray:create()
    acArr:addObject(scaleToBig)
    acArr:addObject(scaleToNormal)
    
    local seq=CCSequence:create(acArr)
    icon:stopAllActions()
    icon:runAction(seq)

end 

function killRaceEditTroopsLayer:resetQueueNum()

    for k,v in pairs(self.iconTab) do
        if v:getChildByTag(2)~=nil and v:getChildByTag(2):getChildByTag(9000+self.isShowTank) then
            v:setOpacity(255)
        else
            v:setOpacity(0)
        end
    end
end

function killRaceEditTroopsLayer:updateSelect(troopType,layer,layerNum,isShowTank,tankTb)
    self:changeHeroOrTank(troopType,isShowTank,layer,layerNum,tankTb)
    self:resetQueueNum()
    do return end
end

function killRaceEditTroopsLayer:dispose()

    self.iconTab={}
    self.posTab={}
    self.selectCallBack = nil
end 
