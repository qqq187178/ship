acChunjiepanshengTab1={}

function acChunjiepanshengTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.bgLayer=nil
	self.layerNum=nil
	self.isToday=nil
    self.height = 120
	return nc
end

function acChunjiepanshengTab1:init(layerNum)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self:initLayer1()
    self:initTableView()

	return self.bgLayer
end

function acChunjiepanshengTab1:initLayer1()
    local version=acChunjiepanshengVoApi:getVersion()
    if version and version==1 then
        local leftBkg=LuaCCSprite:createWithSpriteFrameName("acChunjiepansheng_light_left.png",function()end)
        leftBkg:setAnchorPoint(ccp(0,1))
        leftBkg:setPosition(ccp(20,G_VisibleSizeHeight-160))
        self.bgLayer:addChild(leftBkg)

        local rightBkg=LuaCCSprite:createWithSpriteFrameName("acChunjiepansheng_light_right.png",function()end)
        rightBkg:setAnchorPoint(ccp(1,1))
        rightBkg:setPosition(ccp(G_VisibleSizeWidth-20,G_VisibleSizeHeight-160))
        self.bgLayer:addChild(rightBkg)
    end

    local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("acChunjiepansheng_top_bkg.png",CCRect(20, 20, 2, 2),function()end)
    rewardBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,120))
    rewardBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-170))
    rewardBg:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(rewardBg)
    
    local bkgW = rewardBg:getContentSize().width
    local bkgH = rewardBg:getContentSize().height

    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
            PlayEffect(audioCfg.mouseClick)
            local tabStr={};
            local tabColor ={};
            local td=smallDialog:new()
            tabStr = {"\n",getlocal("activity_chunjiepansheng_tip5"),getlocal("activity_chunjiepansheng_tip4"),getlocal("activity_chunjiepansheng_tip3"),getlocal("activity_chunjiepansheng_tip2"),getlocal("activity_chunjiepansheng_tip1"),"\n"}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,{nil,G_ColorRed,nil,nil,nil,nil})
            sceneGame:addChild(dialog,self.layerNum+1)
        end
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,1))
    -- menuItemDesc:setScale(0.8)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(bkgW-10, bkgH))
    rewardBg:addChild(menuDesc)
  
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),25)
    acLabel:setAnchorPoint(ccp(0.5,1))
    acLabel:setPosition(ccp(bkgW*0.5, bkgH))
    rewardBg:addChild(acLabel)
    acLabel:setColor(G_ColorGreen)

    local acVo = acChunjiepanshengVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(timeStr,25)
    messageLabel:setAnchorPoint(ccp(0.5,1))
    messageLabel:setPosition(ccp(bkgW*0.5, bkgH-30))
    rewardBg:addChild(messageLabel)

    local upLb=getlocal("activity_chunjiepansheng_taskDesc")
    local desTv, desLabel = G_LabelTableView(CCSizeMake(bkgW-10, 60),upLb,25)
    rewardBg:addChild(desTv)
    desTv:setPosition(ccp(5,bkgH-115))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(120)
    -- desLabel:setColor(G_ColorOrange)

    local myPoint=acChunjiepanshengVoApi:getMyPoint()
    local myTaskPointStr=getlocal("activity_chunjiepansheng_myTaskPoint") .. ":" .. myPoint
    local myTaskPointLb=GetTTFLabelWrap(myTaskPointStr,25,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    myTaskPointLb:setAnchorPoint(ccp(0.5,0.5))
    myTaskPointLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-345+7+20))
    self.bgLayer:addChild(myTaskPointLb,1)
    self.myTaskPointLb=myTaskPointLb

    local picStr="acChunjiepansheng_caidai.png"
    local pointBg=LuaCCScale9Sprite:createWithSpriteFrameName(picStr,CCRect(85,26,2,2),function()end)
    pointBg:setContentSize(CCSizeMake(400,60))
    pointBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-345+20))
    self.bgLayer:addChild(pointBg)

end

function acChunjiepanshengTab1:initTableView()
    self.taskPoint=acChunjiepanshengVoApi:getTaskPoint()
    self.numberCell = SizeOfTable(self.taskPoint)

    local function callback( ... )
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callback)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-60,G_VisibleSizeHeight-400),nil)
    self.tv:setPosition(ccp(30,40))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(self.tv,1)
    self.tv:setMaxDisToBottomOrTop(120)

    -- local recordPoint = self.tv:getRecordPoint()
    -- recordPoint.y = 0
    -- self.tv:recoverToRecordPoint(recordPoint)
end


function acChunjiepanshengTab1:eventHandler(handler,fn,idx,cel)
    local version = acChunjiepanshengVoApi:getVersion()
    local strSize2 = 15
    local strSize3 = 18
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strSize2 =22
        strSize3 =25
    end
  	if fn=="numberOfCellsInTableView" then
  		return 1
  	elseif fn=="tableCellSizeForIndex" then
    	return  CCSizeMake(G_VisibleSizeWidth - 60,self.height*self.numberCell+self.height)
  	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
        local totalH = self.height*self.numberCell
        local addH=30

        
        for i=1,self.numberCell do
            local capInSet = CCRect(32, 10, 2, 2)
            local function cellClick()
            end
            local backSprie
            if version and version==1 then
                backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acChunjiepansheng_right_desc_bkg_ver1.png",capInSet,cellClick)
                backSprie:setContentSize(CCSizeMake(347, 92))
            else
                backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acChunjiepansheng_right_desc_bkg.png",capInSet,cellClick)
                backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-280, 74))
            end
            
            backSprie:setAnchorPoint(ccp(0,0.5))
            backSprie:setPosition(220,0+i*self.height+addH)

            -- 礼包
            local function touchReward()
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                

                    local flag = acChunjiepanshengVoApi:taskPointState(i,self.taskPoint)
                    local reward = acChunjiepanshengVoApi:getTaskPointReward(i)
                    local rewardItem=FormatItem(reward,nil,true)

                    if flag==2 then
                        local function callback()
                            acChunjiepanshengVoApi:showSmallDialog(true,true,self.layerNum+1,getlocal("activity_chunjiepansheng_getReward"),"TankInforPanel.png",CCSizeMake(500,570),CCRect(130, 50, 1, 1),rewardItem,true)
                            for k,v in pairs(rewardItem) do
                                if v.type~="p" then
                                    G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                                end
                            end

                            -- G_showRewardTip(rewardItem,nil,nil,false)

                            local recordPoint=self.tv:getRecordPoint()
                            self.tv:reloadData()
                            self.tv:recoverToRecordPoint(recordPoint)
                        end
                        local action=1
                        local tid=i
                        acChunjiepanshengVoApi:getSocketReward(action,nil,tid,callback)
                        return
                    end
                    local desStr2=getlocal("activity_chunjiepansheng_taskReward" .. i)
                    acChunjiepanshengVoApi:showSmallDialog(true,true,self.layerNum+1,desStr2,"TankInforPanel.png",CCSizeMake(500,570),CCRect(130, 50, 1, 1),rewardItem)
                   
                end
            end
            local rewardPic = "giftBox.png"
            local scale=0.6
            local scale2=0.8
            if i==self.numberCell then
                rewardPic = "giftBox.png"
                scale=0.8
                scale2=1

                if version and version==1 then
                    backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acChunjiepansheng_right_desc_bkg2_ver1.png",capInSet,cellClick)
                    backSprie:setContentSize(CCSizeMake(343, 116))
                else
                    backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acChunjiepansheng_right_desc_bkg2.png",capInSet,cellClick)
                    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-280, 114))
                end
                -- backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acChunjiepansheng_right_desc_bkg2.png",capInSet,cellClick)
                
                backSprie:setAnchorPoint(ccp(0,0.5))
                backSprie:setPosition(220,0+i*self.height+addH)
                

                local guangSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
                guangSp1:setPosition(-60,backSprie:getContentSize().height/2)
                backSprie:addChild(guangSp1)
                guangSp1:setScale(0.8)

                -- local guangSp2 = CCSprite:createWithSpriteFrameName("giftBox.png")
                -- guangSp2:setPosition(-60,backSprie:getContentSize().height/2)
                -- backSprie:addChild(guangSp2)

                local rotateBy = CCRotateBy:create(4,360)
                local reverseBy = rotateBy:reverse()
                guangSp1:runAction(CCRepeatForever:create(rotateBy))
                -- guangSp2:runAction(CCRepeatForever:create(reverseBy))
            end
            local rewardSp = LuaCCSprite:createWithSpriteFrameName(rewardPic,touchReward)
            rewardSp:setTouchPriority(-(self.layerNum-1)*20-2)
            rewardSp:setPosition(170,i*self.height+addH)
            cell:addChild(rewardSp,3)
            rewardSp:setScale(scale)

            cell:addChild(backSprie,1)

            local flag = acChunjiepanshengVoApi:taskPointState(i,self.taskPoint)
            local libaoStr=""
            local color=G_ColorWhite
            if flag==3 then
                libaoStr=getlocal("activity_chunjiepansheng_click_kan")
                color=G_ColorWhite
            elseif flag==2 then
                -- rewardSp:runAction(self:canRewardAction(scale,scale2))
                self:particleAction(rewardSp)

                libaoStr=getlocal("canReward")
                color=G_ColorGreen
            elseif flag==1 then
                libaoStr=getlocal("activity_hadReward")
                color=G_ColorWhite
            end

            local libaoLb=GetTTFLabelWrap(libaoStr,strSize2,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            libaoLb:setAnchorPoint(ccp(0.5,0.5))
            libaoLb:setColor(color)
            libaoLb:setPosition(ccp(rewardSp:getContentSize().width/2,0))
            rewardSp:addChild(libaoLb,2)
            libaoLb:setScale(1/scale)

            -- local titleBg=CCSprite:createWithSpriteFrameName("giftBox.png")
            -- titleBg:setScaleX(120/titleBg:getContentSize().width*1/scale)
            -- titleBg:setScaleY(1/scale)
            -- titleBg:setPosition(ccp(rewardSp:getContentSize().width/2,0))
            -- titleBg:setOpacity(160)
            -- rewardSp:addChild(titleBg)

            -- 描述
            local desStr1=getlocal("activity_chunjiepansheng_taskPoint",{self.taskPoint[i]})
            local desLb1=GetTTFLabelWrap(desStr1,25,CCSizeMake(G_VisibleSizeWidth-300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            desLb1:setAnchorPoint(ccp(0.5,0.5))
            desLb1:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height/4*3))
            backSprie:addChild(desLb1)

            local desStr2=getlocal("activity_chunjiepansheng_taskReward" .. i)
            local canGet=getlocal("activity_vipAction_get")
            local desLb2=GetTTFLabelWrap(canGet .. desStr2,strSize3,CCSizeMake(G_VisibleSizeWidth-300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            desLb2:setAnchorPoint(ccp(0.5,0.5))
            desLb2:setPosition(ccp(backSprie:getContentSize().width/2+10,backSprie:getContentSize().height/4*1))
            backSprie:addChild(desLb2)
            desLb2:setColor(G_ColorGreen)

            if i==self.numberCell then
                desLb2:setColor(G_ColorYellowPro)
            end

            -- 渐变线条
            local lineSp = CCSprite:createWithSpriteFrameName("LineCross.png")
            backSprie:addChild(lineSp)
            lineSp:setScaleX(0.6)
            lineSp:setPosition(backSprie:getContentSize().width/2,backSprie:getContentSize().height/2)
            -- lineSp:setVisible(false)
            if version and version==1 then
                lineSp:setVisible(false)
            end

            -- 刻度线
            local keduSp = CCSprite:createWithSpriteFrameName("acChunjiepansheng_fengexian.png")
            -- if version and version==1 then
            --     keduSp = CCSprite:createWithSpriteFrameName("acChunjiepansheng_fengexian.png")
            -- else
            --     keduSp = CCSprite:createWithSpriteFrameName("acChunjiepansheng_fengexian.png")
            -- end
            keduSp:setPosition(44,i*self.height+addH)
            cell:addChild(keduSp,3)

            -- local per=self.taskPoint[i]/self.taskPoint[self.numberCell]
            -- keduSp:setPosition(44,self.numberCell*self.height*per+addH)

            -- 数字背景
            if i~=self.numberCell then
                local numBgSp = CCSprite:createWithSpriteFrameName("acChunjiepansheng_numBg.png")
                -- if version and version==1 then
                --     numBgSp = CCSprite:createWithSpriteFrameName("acChunjiepansheng_numBg.png")
                -- else
                --     numBgSp = CCSprite:createWithSpriteFrameName("acChunjiepansheng_numBg.png")
                -- end
                numBgSp:setAnchorPoint(ccp(0,0.5))
                numBgSp:setPosition(53,i*self.height+addH)
                cell:addChild(numBgSp,3)
                -- numBgSp:setPosition(53,self.numberCell*self.height*per+addH)

                local numLb=GetTTFLabel(self.taskPoint[i],22)
                numLb:setPosition(numBgSp:getContentSize().width/2,numBgSp:getContentSize().height/2)
                numBgSp:addChild(numLb)
            end
            


        end

        local barWidth = totalH
        local function click(hd,fn,idx)
        end
        local barSprie
        local dingSp
        local barSpStr,barBgStr
        -- if version and version==1 then
            barSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acChunjiepansheng_progressBg.png",CCRect(42,42,1,1),click)
            barSprie:setContentSize(CCSizeMake(86, barWidth+25))
            barSprie:setPosition(ccp(44,barWidth/2+addH))

            dingSp=CCSprite:createWithSpriteFrameName("acChunjiepansheng_limit.png")
            barSpStr,barBgStr="acChunjiepansheng_progress1.png","acChunjiepansheng_progress2.png"
        -- else
        --     barSprie = LuaCCScale9Sprite:createWithSpriteFrameName("HelpBgBottom.png",CCRect(21,21,1,1),click)
        --     barSprie:setContentSize(CCSizeMake(40, barWidth+25))
        --     barSprie:setPosition(ccp(45,barWidth/2+addH))

        --     dingSp=CCSprite:createWithSpriteFrameName("acChunjiepansheng_limit.png")
        --     barSpStr,barBgStr="acChunjiepansheng_progress1.png","AllBarBg.png"
        -- end
        
        cell:addChild(barSprie,1)

        dingSp:setAnchorPoint(ccp(0.5,0))
        dingSp:setPosition(barSprie:getContentSize().width/2,barSprie:getContentSize().height-10)
        barSprie:addChild(dingSp)

        local numLb=GetTTFLabel(self.taskPoint[self.numberCell],22)
        numLb:setPosition(dingSp:getContentSize().width/2,dingSp:getContentSize().height/2+3)
        dingSp:addChild(numLb)

        AddProgramTimer(cell,ccp(44,barWidth/2+addH),11,12,nil,barBgStr,barSpStr,13,1,1,nil,ccp(0,1))
        local per = acChunjiepanshengVoApi:getPercentage()
        local timerSpriteLv = cell:getChildByTag(11)
        timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
        timerSpriteLv:setPercentage(per)
        -- timerSpriteLv:setScaleY(2)
        timerSpriteLv:setRotation(-90)
        timerSpriteLv:setScaleX(barWidth/timerSpriteLv:getContentSize().width)
        local bg = cell:getChildByTag(13)
        bg:setRotation(-90)
        bg:setScaleX(barWidth/bg:getContentSize().width)
        -- bg:setScaleY(2)

        -- if version and version~=1 then
        --     bg:setOpacity(0)
        -- end

		return cell
  	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
  	elseif fn=="ccTouchMoved" then
		self.isMoved=true
  	elseif fn=="ccTouchEnded"  then

  	end
end

-- scale1:初始大小
function acChunjiepanshengTab1:canRewardAction(scale1,scale2)
    local scaleTo1=CCScaleTo:create(0.5,scale2)
    local scaleTo2=CCScaleTo:create(0.5,scale1)
    local array=CCArray:create()
    array:addObject(scaleTo1)
    array:addObject(scaleTo2)
    local seq=CCSequence:create(array)
    local everAction=CCRepeatForever:create(seq)
    return everAction
end

function acChunjiepanshengTab1:particleAction(rewardSp)
    -- local p = CCParticleSystemQuad:create("public/xingxing.plist")
    -- p.positionType = kCCPositionTypeFree
    -- p:setPosition(ccp(rewardSp:getContentSize().width/2,rewardSp:getContentSize().height/2))
    -- rewardSp:addChild(p,3)
    -- p:setScale(0.7)

    local sx = rewardSp:getContentSize().width/2
    local sy = rewardSp:getContentSize().height/2

    local oneParticle1 = CCParticleSystemQuad:create("public/rewardcenter1.plist")
    oneParticle1:setPositionType(kCCPositionTypeGrouped)
    oneParticle1:setPosition(ccp(sx,sy))
    rewardSp:addChild(oneParticle1)

    local oneParticle2 = CCParticleSystemQuad:create("public/rewardcenter2.plist")
    oneParticle2:setPositionType(kCCPositionTypeGrouped)
    oneParticle2:setPosition(ccp(sx,sy))
    rewardSp:addChild(oneParticle2)

end

function acChunjiepanshengTab1:refresh()
    if self.myTaskPointLb then
        local myPoint=acChunjiepanshengVoApi:getMyPoint()
        local myTaskPointStr=getlocal("activity_chunjiepansheng_myTaskPoint") .. ":" .. myPoint
        self.myTaskPointLb:setString(myTaskPointStr)
    end
    
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acChunjiepanshengTab1:tick()
end

function acChunjiepanshengTab1:dispose()
    -- eventDispatcher:removeEventListener("chunjiepansheng.addTaskPoint",self.addTaskPointListener)
end