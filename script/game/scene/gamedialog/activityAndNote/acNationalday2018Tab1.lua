acNationalday2018Tab1={}

function acNationalday2018Tab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.bgLayer=nil
	self.layerNum=nil
	self.isToday=nil
    self.height = 120
	return nc
end

function acNationalday2018Tab1:init(layerNum)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
    self.appear = acNationalday2018VoApi:getAppear()
	self:initLayer1()
    self:initTableView()

	return self.bgLayer
end

function acNationalday2018Tab1:initLayer1()
    local bkg1,rewardBg
    local rewardBgY = G_VisibleSizeHeight-160
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    if self.appear > 1 then
        rewardBg=CCSprite:create("public/acn_nationalday2018_bkg2_v"..self.appear..".jpg")
        rewardBgY = G_VisibleSizeHeight-160-rewardBg:getContentSize().height
        if G_isIphoneX() == false and G_isIphone5() == false then
            rewardBgY = rewardBgY + 60
        end

        bkg1=CCSprite:create("public/ac_nationalday2018_bkg_v"..self.appear..".jpg")
        bkg1:setScaleY((rewardBgY-30)/bkg1:getContentSize().height)
    else
        rewardBg=CCSprite:create("public/acn_nationalday2018_bkg2.jpg")
        rewardBgY = G_VisibleSizeHeight-160-rewardBg:getContentSize().height

        bkg1=CCSprite:create("public/ac_nationalday2018_bkg.jpg")
        bkg1:setScaleY((G_VisibleSizeHeight-320)/bkg1:getContentSize().height)
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bkg1:setScaleX((G_VisibleSizeWidth-40)/bkg1:getContentSize().width)
    bkg1:setAnchorPoint(ccp(0,0))
    bkg1:setPosition(20,30)
    self.bgLayer:addChild(bkg1)

    rewardBg:setAnchorPoint(ccp(0,0))
    rewardBg:setPosition(20,rewardBgY)
    self.bgLayer:addChild(rewardBg)

    local vo=acNationalday2018VoApi:getAcVo()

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
            tabStr = {"\n",getlocal("ac_nationalday2018_tab1_info3"),getlocal("ac_nationalday2018_tab1_info2"),getlocal("ac_nationalday2018_tab1_info1"),"\n"}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,{nil,G_ColorRed,nil,nil,nil,nil})
            sceneGame:addChild(dialog,self.layerNum+1)
        end
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,1))
    menuItemDesc:setScale(0.8)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(bkgW-10, bkgH-5))
    rewardBg:addChild(menuDesc)

    local fontSize,fontSize2 = 25,22
    local timeLbX,timeLbY,timeLbColor1,timeLbColor2 = bkgW*0.5,bkgH,G_ColorGreen,G_ColorWhite
    local desW,desH,desX,desY,desColor = bkgW-30, 60, 15,bkgH-115,ccc3(101,227,254)
    if self.appear > 1 then
        fontSize,fontSize2 = 20,20
        timeLbX,timeLbY,timeLbColor1,timeLbColor2 = timeLbX+170,135,G_ColorYellow,G_ColorYellow
        desW,desH,desX,desY,desColor = 280, 60, 310,10,G_ColorWhite
    end
  
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),fontSize)
    acLabel:setAnchorPoint(ccp(0.5,1))
    acLabel:setPosition(ccp(timeLbX, timeLbY))
    rewardBg:addChild(acLabel)
    acLabel:setColor(timeLbColor1)

    local acVo = acNationalday2018VoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt-24*3600)
    local messageLabel=GetTTFLabel(timeStr,fontSize)
    messageLabel:setAnchorPoint(ccp(0.5,1))
    messageLabel:setPosition(ccp(timeLbX, timeLbY-30))
    rewardBg:addChild(messageLabel)
    messageLabel:setColor(timeLbColor2)

    local upLb=getlocal("ac_nationalday2018_tab1_desc")
    local desTv, desLabel = G_LabelTableView(CCSizeMake(desW,desH),upLb,fontSize)
    rewardBg:addChild(desTv)
    desTv:setPosition(ccp(desX,desY))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(120)
    desLabel:setColor(desColor)

    local myPoint=acNationalday2018VoApi:getMyPoint()
    local myTaskPointStr=getlocal("ac_nationalday2018_lb6",{myPoint})
    local myTaskPointLb=GetTTFLabelWrap(myTaskPointStr,fontSize2,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    myTaskPointLb:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(myTaskPointLb,1)
    self.myTaskPointLb=myTaskPointLb

    local myTaskPointLb2=GetTTFLabelWrap(getlocal("ac_nationalday2018_lb5",{vo.nd_a2}),fontSize2,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    myTaskPointLb2:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(myTaskPointLb2,1)
    self.myTaskPointLb2=myTaskPointLb2

    if self.appear > 1 then
        local lineSp = CCSprite:createWithSpriteFrameName("acNationalday2018_line.png")
        lineSp:setAnchorPoint(ccp(0.5,0.5))
        lineSp:setPosition(ccp(timeLbX+10,messageLabel:getPositionY()-messageLabel:getContentSize().height-3))
        rewardBg:addChild(lineSp)

        local pointLbY=rewardBgY - 30
        myTaskPointLb:setPosition(ccp(G_VisibleSizeWidth*0.25,pointLbY))
        myTaskPointLb2:setPosition(ccp(G_VisibleSizeWidth*0.75,pointLbY))
        myTaskPointLb:setColor(G_ColorYellow)
        myTaskPointLb2:setColor(G_ColorYellow)
    else
        local addY=-20
        myTaskPointLb:setPosition(ccp(G_VisibleSizeWidth*0.25,self.bgLayer:getContentSize().height-345+2+addY))
        myTaskPointLb2:setPosition(ccp(G_VisibleSizeWidth*0.75,self.bgLayer:getContentSize().height-345+2+addY))
        local pointBg=CCSprite:createWithSpriteFrameName("acNationalday2018_bkg3.png")
        pointBg:setPosition(ccp(G_VisibleSizeWidth*0.25,self.bgLayer:getContentSize().height-345+addY))
        self.bgLayer:addChild(pointBg)

        local pointBg2=CCSprite:createWithSpriteFrameName("acNationalday2018_bkg3.png")
        pointBg2:setPosition(G_VisibleSizeWidth*0.75,self.bgLayer:getContentSize().height-345+addY)
        self.bgLayer:addChild(pointBg2)
    end
end

function acNationalday2018Tab1:initTableView()
    local vo=acNationalday2018VoApi:getAcVo()
    self.taskPoint=vo.stepList
    self.numberCell = SizeOfTable(self.taskPoint)

    self:PlayEffectxx()
    if self.appear > 1 then
        local function callback( ... )
            return self:eventHandler2(...)
        end
        local startY=30
        if G_isIphone5() == true then
            startY = startY + 100
        elseif G_isIphoneX() == true then
            startY = startY + 160
        end
        local hd= LuaEventHandler:createHandler(callback)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,585),nil)
        self.tv:setPosition(ccp(0,startY))
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.bgLayer:addChild(self.tv,1)
        self.tv:setMaxDisToBottomOrTop(20)
    else
        local function callback( ... )
            return self:eventHandler(...)
        end
        local hd= LuaEventHandler:createHandler(callback)
        local tvH = self.height*self.numberCell-100
        local tvY=35
        if G_isIphone5()==true or G_isIphoneX()==true then
            tvY=80
            tvH=self.height*self.numberCell+20
        end
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-60,tvH),nil)
        self.tv:setPosition(ccp(30,tvY))
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.bgLayer:addChild(self.tv,1)
        self.tv:setMaxDisToBottomOrTop(120)
    end
end

function acNationalday2018Tab1:PlayEffectxx()
    local vo=acNationalday2018VoApi:getAcVo()
    local numberCell = SizeOfTable(vo.stepList)

    local isOk1=self.taskPoint[numberCell].num<=acNationalday2018VoApi:getMyPoint()
    local flag = acNationalday2018VoApi:taskPointState(numberCell)
    if isOk1 and flag==2 then
        self:playParticlesForWorldCup()
    end
end


function acNationalday2018Tab1:eventHandler(handler,fn,idx,cel)
  	if fn=="numberOfCellsInTableView" then
  		return 1
  	elseif fn=="tableCellSizeForIndex" then
    	return  CCSizeMake(G_VisibleSizeWidth - 60,self.height*self.numberCell+20)
  	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
        local totalH = self.height*self.numberCell
        local addH=-60
        local strSize2 = G_getLS(22,15)
        local strSize3 = G_getLS(25,18)
        
        for i=1,self.numberCell do
            local capInSet = CCRect(32, 10, 2, 2)
            local function cellClick()
            end
            local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acNationalday2018_bkg2.png",capInSet,cellClick)
            backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-280, 74))
            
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
                

                    local flag = acNationalday2018VoApi:taskPointState(i)
                    local reward = acNationalday2018VoApi:getTaskPointReward(i)
                    local rewardItem=FormatItem(reward,nil,true)

                    if flag==2 then
                        local function rewardCallback(fn,data)
                            local ret,sData = base:checkServerData(data)
                            if ret==true then
                                if sData and sData.data and sData.data.nationalday2018 then
                                    acNationalday2018VoApi:update(sData.data.nationalday2018)
                                end
                                FormatItem2(sData.data.nationalday2018.reward,true,true)

                                self:refresh()
                            end
                        end
                        socketHelper:nationalday2018_gxreward(i,rewardCallback)
                    else
                        local desStr2=getlocal("activity_nationalday2018_taskReward" .. i)
                        acNationalday2018VoApi:showSmallDialog(true,true,self.layerNum+1,desStr2,"TankInforPanel.png",CCSizeMake(500,570),CCRect(130, 50, 1, 1),rewardItem)
                    end
                end
            end
            local rewardPic = "acNationalday2018_gift.png"
            local scale=0.6
            local scale2=0.8
            if i==self.numberCell then
                scale=0.8
                scale2=1

                backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acNationalday2018_bkg1.png",capInSet,cellClick)
                backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-280, 114))
                
                backSprie:setAnchorPoint(ccp(0,0.5))
                backSprie:setPosition(220,0+i*self.height+addH)
                

                local guangSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
                guangSp1:setPosition(-45,backSprie:getContentSize().height/2)
                backSprie:addChild(guangSp1)
                guangSp1:setScale(0.8)

                local rotateBy = CCRotateBy:create(4,360)
                local reverseBy = rotateBy:reverse()
                guangSp1:runAction(CCRepeatForever:create(rotateBy))
                -- guangSp2:runAction(CCRepeatForever:create(reverseBy))
            end
            local rewardSp = LuaCCSprite:createWithSpriteFrameName(rewardPic,touchReward)
            rewardSp:setTouchPriority(-(self.layerNum-1)*20-2)
            rewardSp:setPosition(180,i*self.height+addH)
            cell:addChild(rewardSp,3)
            rewardSp:setScale(scale)

            cell:addChild(backSprie,1)

            local flag = acNationalday2018VoApi:taskPointState(i)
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
                color=G_ColorRed
            end

            local libaoLb=GetTTFLabelWrap(libaoStr,strSize2,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            libaoLb:setAnchorPoint(ccp(0.5,0.5))
            libaoLb:setColor(color)
            libaoLb:setPosition(ccp(rewardSp:getContentSize().width/2,0))
            rewardSp:addChild(libaoLb,2)
            libaoLb:setScale(1/scale)

            -- 描述
            local desStr1=getlocal("ac_nationalday2018_lb6",{self.taskPoint[i].num})
            local desLb1=GetTTFLabelWrap(desStr1,25,CCSizeMake(G_VisibleSizeWidth-300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            desLb1:setAnchorPoint(ccp(0.5,0.5))
            desLb1:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height/4*3))
            backSprie:addChild(desLb1)

            local desStr2=getlocal("activity_nationalday2018_taskReward" .. i)
            local canGet=getlocal("activity_vipAction_get")
            local desLb2=GetTTFLabelWrap(canGet .. desStr2,strSize3,CCSizeMake(G_VisibleSizeWidth-300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            desLb2:setAnchorPoint(ccp(0.5,0.5))
            desLb2:setPosition(ccp(backSprie:getContentSize().width/2+10,backSprie:getContentSize().height/4*1))
            backSprie:addChild(desLb2)
            desLb2:setColor(G_ColorGreen)

            if i==self.numberCell then
                desLb2:setColor(G_ColorYellowPro)
            end

            -- 刻度线
            local keduSp = CCSprite:createWithSpriteFrameName("acBind_totalrecharge_line.png")
            keduSp:setPosition(30,i*self.height+addH)
            cell:addChild(keduSp,3)

            -- 数字背景
            if i<=self.numberCell then
                local numBgSp = CCSprite:createWithSpriteFrameName("acBind_totalrecharge_propArr.png")
                numBgSp:setAnchorPoint(ccp(0,0.5))
                numBgSp:setPosition(45,i*self.height+addH-10)
                cell:addChild(numBgSp,3)

                local numLb=GetTTFLabel(self.taskPoint[i].num,22)
                numLb:setPosition(numBgSp:getContentSize().width/2,numBgSp:getContentSize().height/2)
                numBgSp:addChild(numLb)
            end
        end

        local barSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acBind_totalrecharge_propbkg2.png", CCRect(43,43,1,1),function()end)
        barSprie:setContentSize(CCSizeMake(86, totalH))
        barSprie:setPosition(ccp(30,totalH/2))
        cell:addChild(barSprie,1)

        AddProgramTimer(cell,ccp(30,totalH/2),11,12,nil,"acBind_totalrecharge_propbkg.png","acBind_totalrecharge_propbkg3.png",13,1,1)
        local per = acNationalday2018VoApi:getPercentage()
        local timerSpriteLv = cell:getChildByTag(11)
        timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
        timerSpriteLv:setPercentage(per)
        timerSpriteLv:setRotation(-90)
        timerSpriteLv:setScaleX(totalH/timerSpriteLv:getContentSize().width)
        local bg = cell:getChildByTag(13)
        bg:setRotation(-90)
        bg:setScaleX(totalH/bg:getContentSize().width)

		return cell
  	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
  	elseif fn=="ccTouchMoved" then
		self.isMoved=true
  	elseif fn=="ccTouchEnded"  then

  	end
end

function acNationalday2018Tab1:eventHandler2(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_VisibleSizeWidth,585)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local startX,startY=60,0

        local barSprie = CCSprite:createWithSpriteFrameName("acNationalday2018_barBg.png")
        local totalH = barSprie:getContentSize().height
        barSprie:setAnchorPoint(ccp(0.5,0))
        barSprie:setPosition(ccp(startX,startY))
        cell:addChild(barSprie)

        local per = acNationalday2018VoApi:getPercentageByAppear(self.appear)
        
        local fontSize = G_getLS(22,18)
        local posTb = {70,175,290,410,530}
        local function cellClick()
        end
        local function touchReward(hd,fn,idx)
            print("~~~~~~~touchReward: ", idx)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
        
            local i = idx-10
            local reward = acNationalday2018VoApi:getTaskPointReward(i)
            local rewardItem=FormatItem(reward,nil,true)
            local desStr2=getlocal("activity_nationalday2018_taskReward" .. i)
            acNationalday2018VoApi:showSmallDialog(true,true,self.layerNum+1,desStr2,"TankInforPanel.png",CCSizeMake(500,570),CCRect(130, 50, 1, 1),rewardItem)
        end
        --[[]]
        local function getReward(tag,object)
            print("~~~~~~~go to getReward: ", tag)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
        
            local i = tag-20
            local flag = acNationalday2018VoApi:taskPointState(i)
            if flag==2 then
                local function rewardCallback(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        if sData and sData.data and sData.data.nationalday2018 then
                            acNationalday2018VoApi:update(sData.data.nationalday2018)
                        end
                        FormatItem2(sData.data.nationalday2018.reward,true,true)

                        self:refresh()
                    end
                end
                socketHelper:nationalday2018_gxreward(i,rewardCallback)
            end
        end
        for i=1,self.numberCell do
            local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName(i%2==0 and "acNationalday2018_bg_blue.png" or "acNationalday2018_bg_gold.png",CCRect(160, 55, 1, 1),cellClick)
            backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-150, math.max(backSprie:getContentSize().height,100)))
            backSprie:setAnchorPoint(ccp(0,0.5))
            backSprie:setPosition(120,startY+posTb[i])
            -- 礼包
            local rewardPic = "acNationalday2018_box_"..math.min(i,5)..".png"
            if i==self.numberCell then
                local guangSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
                guangSp1:setPosition(45,backSprie:getContentSize().height/2)
                backSprie:addChild(guangSp1)
                guangSp1:setScale(0.6)

                local rotateBy = CCRotateBy:create(4,360)
                local reverseBy = rotateBy:reverse()
                guangSp1:runAction(CCRepeatForever:create(rotateBy))
            end
            local rewardSp = LuaCCSprite:createWithSpriteFrameName(rewardPic,touchReward)
            rewardSp:setTouchPriority(-(self.layerNum-1)*20-2)
            rewardSp:setScale(0.8)
            rewardSp:setPosition(45,backSprie:getContentSize().height/2)
            backSprie:addChild(rewardSp)
            rewardSp:setTag(10+i)

            cell:addChild(backSprie)

            local flag = acNationalday2018VoApi:taskPointState(i)
            local btnStr,btnEnabled
            if flag==3 then
                btnStr = getlocal("daily_scene_get")
                btnEnabled = false
            elseif flag==2 then
                self:particleAction(rewardSp)

                btnStr = getlocal("daily_scene_get")
                btnEnabled = true
            elseif flag==1 then
                btnStr=getlocal("activity_hadReward")
                btnEnabled = false
            end

            local rewardBtn=GetButtonItem("common_sy2_btn.png","common_sy2_btnDown.png","common_sy2_btnDown.png",getReward,20+i,btnStr,fontSize)
            rewardBtn:setAnchorPoint(ccp(1,0))
            rewardBtn:setEnabled(btnEnabled)
            local rewardMenu=CCMenu:createWithItem(rewardBtn)
            rewardMenu:setPosition(ccp(backSprie:getContentSize().width-5,5))
            rewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:addChild(rewardMenu)

            -- 描述
            local desStr1=getlocal("ac_nationalday2018_lb6",{self.taskPoint[i].num})
            local desLb1=GetTTFLabel(desStr1,fontSize)
            desLb1:setAnchorPoint(ccp(1,0.5))
            desLb1:setPosition(ccp(backSprie:getContentSize().width-10,backSprie:getContentSize().height-14))
            backSprie:addChild(desLb1)

            local desStr2=getlocal("activity_nationalday2018_taskReward" .. i)
            local canGet=getlocal("activity_vipAction_get")
            local desLb2=GetTTFLabelWrap(canGet .. desStr2,fontSize,CCSizeMake(backSprie:getContentSize().width-220,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            desLb2:setAnchorPoint(ccp(0.5,0.5))
            desLb2:setPosition(ccp(90+(backSprie:getContentSize().width-220)*0.5,(backSprie:getContentSize().height-28)*0.5))
            backSprie:addChild(desLb2)
            desLb2:setColor(i%2==0 and G_ColorGreen or G_ColorYellowPro)
            -- 箭头
            local arrowSp = CCSprite:createWithSpriteFrameName("acNationalday2018_arrow.png")
            arrowSp:setAnchorPoint(ccp(1,0.5))
            arrowSp:setPosition(backSprie:getPositionX(),backSprie:getPositionY())
            cell:addChild(arrowSp)
        end
        

        AddProgramTimer(cell,ccp(startX,startY+totalH/2),101,102,nil,"acNationalday2018_bar.png","acNationalday2018_bar.png",103)
        local timerSpriteLv=tolua.cast(cell:getChildByTag(101),"CCProgressTimer")
        timerSpriteLv:setPercentage(per)
        timerSpriteLv:setRotation(-90)
        local bg = cell:getChildByTag(103)
        bg:setVisible(false)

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
function acNationalday2018Tab1:canRewardAction(scale1,scale2)
    local scaleTo1=CCScaleTo:create(0.5,scale2)
    local scaleTo2=CCScaleTo:create(0.5,scale1)
    local array=CCArray:create()
    array:addObject(scaleTo1)
    array:addObject(scaleTo2)
    local seq=CCSequence:create(array)
    local everAction=CCRepeatForever:create(seq)
    return everAction
end

function acNationalday2018Tab1:particleAction(rewardSp)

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

--世界杯期间播放烟花效果
function acNationalday2018Tab1:playParticlesForWorldCup()
    if self.worldCupLiHuaTb == nil then
        self.worldCupLiHuaTb = {}
    end
    local pIndex = 0
    local posCfg = {
                    ccp(536,-541),
                    ccp(191,-493),
                    ccp(501,-346),

                    ccp(358,-422),
                    ccp(170,-341),
                    ccp(490,-439),
                    ccp(449,-520),
                    ccp(301,-309),
                }
    local scaleCfg = {0.9,1.85,1.5,2,1,0.8,1.14,2}
    local lihuaCfg = {"hong","huang","huang","lan","hong","hong","lan","huang"}
    local timeCfg = {0,0.067,0.3,0.43,0.667,0.8,0.967,1.1}
    local function playParticle()
        if self.worldCupLiHuaTb then
            pIndex = pIndex + 1
            local lihua_worldCup = CCSprite:createWithSpriteFrameName("worldCup_lihua_"..lihuaCfg[pIndex].."0.png")
            lihua_worldCup:setAnchorPoint(ccp(0.5,0.5))
            lihua_worldCup:setPosition(posCfg[pIndex].x,G_VisibleSizeHeight+posCfg[pIndex].y)
            lihua_worldCup:setScale(scaleCfg[pIndex])
            local blendFunc = ccBlendFunc:new()
            blendFunc.src = GL_SRC_ALPHA
            blendFunc.dst = GL_ONE
            lihua_worldCup:setBlendFunc(blendFunc)
            local animArr=CCArray:create()
            for kk=0,19 do
                nameStr="worldCup_lihua_"..lihuaCfg[pIndex]..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            local animation=CCAnimation:createWithSpriteFrames(animArr)
            animation:setDelayPerUnit(0.05)
            local animate=CCAnimate:create(animation)
            local function removeSp()
                if lihua_worldCup then

                    lihua_worldCup:stopAllActions()
                    deviceHelper:luaPrint("worldCup_lihua stopAllActions")
                    lihua_worldCup:removeFromParentAndCleanup(true)
                    deviceHelper:luaPrint("worldCup_lihua removeFromParentAndCleanup")
                    lihua_worldCup = nil
                end
            end
            local callFunc=CCCallFunc:create(removeSp)
            local seq = CCSequence:createWithTwoActions(animate,callFunc)
            lihua_worldCup:runAction(seq)
            sceneGame:addChild(lihua_worldCup,99)
            if self.worldCupLiHuaTb then
                table.insert(self.worldCupLiHuaTb,lihua_worldCup)
            end
        end
    end
    local callFunc=CCCallFuncN:create(playParticle)
    local acArr=CCArray:create()
    for i=1,8 do
        acArr:addObject(callFunc)
        if i < 8 then
            acArr:addObject(CCDelayTime:create(timeCfg[i+1]-timeCfg[i]))
        end
    end
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function acNationalday2018Tab1:refresh()
    if self.myTaskPointLb then
        local vo=acNationalday2018VoApi:getAcVo()
        local myPoint=acNationalday2018VoApi:getMyPoint()
        local myTaskPointStr=getlocal("ac_nationalday2018_lb6",{myPoint})
        self.myTaskPointLb:setString(myTaskPointStr)

        self.myTaskPointLb2:setString(getlocal("ac_nationalday2018_lb5",{vo.nd_a2}))
    end
    
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acNationalday2018Tab1:tick()
end

function acNationalday2018Tab1:dispose()
    self.appear = nil
    if self.bgLayer then
        self.bgLayer:stopAllActions()
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    -- eventDispatcher:removeEventListener("Nationalday2018.addTaskPoint",self.addTaskPointListener)
end