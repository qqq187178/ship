acChunjiepanshengDialog_v2=commonDialog:new()

function acChunjiepanshengDialog_v2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    
    return nc
end

function acChunjiepanshengDialog_v2:initTableView()
    self.panelLineBg:setVisible(false)

    spriteController:addPlist("public/signTotal/signTotalImage.plist")
    spriteController:addTexture("public/signTotal/signTotalImage.pvr.ccz")

    --取配置
    self.cellNum = acChunjiepanshengVoApi:getDailyFinishNum()



    local num=acChunjiepanshengVoApi:getNumOfDay()
    self.selectIdx=acChunjiepanshengVoApi:getNumDayOfActive()
    if self.selectIdx>num then
        self.selectIdx = 1
    end
    self.taskList=acChunjiepanshengVoApi:getDayOfTask(self.selectIdx)

    self:initDown()
    self:initLayer()
    self:updateUI()
end

function acChunjiepanshengDialog_v2:initDown()
    self.taskPoint=acChunjiepanshengVoApi:getTaskPoint()
    self.numberCell = SizeOfTable(self.taskPoint)

    local contentSp = tolua.cast(self.bgLayer:getChildByTag(30),"LuaCCScale9Sprite")
    if contentSp then
        contentSp:removeFromParentAndCleanup(true)
        contentSp = nil
    end

    local contentSp = LuaCCScale9Sprite:createWithSpriteFrameName("acChunjiepansheng_bottomBg.png", CCRect(6,72.5,3,72.5), function()end)
    contentSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,contentSp:getContentSize().height))
    contentSp:setAnchorPoint(ccp(0.5,0))
    contentSp:setPosition(ccp(G_VisibleSizeWidth/2,0))
    self.bgLayer:addChild(contentSp)
    contentSp:setTag(30)

    local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end);
    maskBkg:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    maskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,contentSp:getContentSize().height))
    maskBkg:setOpacity(0)
    maskBkg:setAnchorPoint(ccp(0,0))
    maskBkg:setPosition(0,0)
    contentSp:addChild(maskBkg, 2)

    local vo = acChunjiepanshengVoApi:getAcVo()
    local fontSize = G_getLS(20,18)

    local bgWidth=contentSp:getContentSize().width
    local bgHeight=contentSp:getContentSize().height

    --道具图标展示
    local prop = FormatItem(acChunjiepanshengVoApi:getPropId())
    for k,v in pairs(prop) do
        local icon = G_getItemIcon(v,100,true,self.layerNum+1,checkTvScroll,self.tv)
        icon:setTouchPriority(-(self.layerNum-1)*20-5)
        contentSp:addChild(icon)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(30, bgHeight/2+10)
        local scale=70/icon:getContentSize().width
        icon:setScale(scale)

        local pointNumLb = GetTTFLabel(acChunjiepanshengVoApi:getMyPoint(),22)
        pointNumLb:setAnchorPoint(ccp(0.5,1))
        pointNumLb:setPosition(ccp(icon:getContentSize().width/2*scale+icon:getPositionX(),40))
        contentSp:addChild(pointNumLb)
        -- self.pointNumLb = pointNumLb
    end


    local barWidth=bgWidth-200
    local barX,barY=bgWidth*0.5+50,bgHeight/2

    local barBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    barBgSp:setContentSize(CCSizeMake(barWidth+4,barBgSp:getContentSize().height))
    barBgSp:setPosition(ccp(barX,barY))
    contentSp:addChild(barBgSp)
    
    local len = self.numberCell
    -- local perSingle = 100 / (len-1)
    local per = acChunjiepanshengVoApi:getPercentage2()
    -- local need,needPre = 0,0

    AddProgramTimer(contentSp,ccp(barX,barY),11,12,"","common_bar1.png","common_bar1.png",13,1,0.4,nil,nil,1)
    
    local timerSpriteLv=tolua.cast(contentSp:getChildByTag(11),"CCProgressTimer")
    timerSpriteLv:setPercentage(per)

    local timerSpriteBg=tolua.cast(contentSp:getChildByTag(13),"CCSprite")
    timerSpriteBg:setVisible(false)
    
    

    local function playNextTurnAc()
        if self.playAcFlag == true then
            do return end
        end
        self:updateUI()
    end

    

    local spaceW = barWidth / (len-1)
    local px = (bgWidth - barWidth)*0.5+50
    local py2 = barY + 15
    for i=1,len do
        local function touchReward()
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

                    G_showRewardTip(rewardItem,nil,nil,false)
                    self:initDown()
                end
                local action=1
                local tid=i
                acChunjiepanshengVoApi:getSocketReward(action,nil,tid,callback)
                return
            end
            local desStr2=getlocal("activity_chunjiepansheng_taskRewardBox",{(acChunjiepanshengVoApi:getTaskPoint())[i]})
            acChunjiepanshengVoApi:showSmallDialog(true,true,self.layerNum+1,desStr2,"TankInforPanel.png",CCSizeMake(500,570),CCRect(130, 50, 1, 1),rewardItem)
        end
        local flag = acChunjiepanshengVoApi:taskPointState(i,self.taskPoint)
        if flag then

            local boxPic
            if flag == 1 then
                boxPic = "sign_box_"..i.."_1.png"
            else
                boxPic = "sign_box_"..i.."_0.png"
            end
            local boxSp = LuaCCSprite:createWithSpriteFrameName(boxPic, touchReward)
            boxSp:setAnchorPoint(ccp(0.5, 0.5))
            boxSp:setPosition(ccp(px,py2))
            contentSp:addChild(boxSp,10)
            boxSp:setTag(i)
            boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
            boxSp:setScale(0.7)

            if flag == 2 then
                local pzFrameName="signTotal_light0.png"
                local flickerSp=CCSprite:createWithSpriteFrameName(pzFrameName)
                local pzArr=CCArray:create()
                for kk=0,9 do
                    local nameStr="signTotal_light"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    if frame then
                        pzArr:addObject(frame)
                    end
                end
                local animation=CCAnimation:createWithSpriteFrames(pzArr)
                animation:setDelayPerUnit(0.08)
                local animate=CCAnimate:create(animation)
                flickerSp:setAnchorPoint(ccp(0.5,0.5))
                flickerSp:setPosition(ccp(px+3,py2))
                -- local blendFunc=ccBlendFunc:new()
                -- blendFunc.src=GL_SRC_ALPHA
                -- blendFunc.dst=GL_ONE
                -- flickerSp:setBlendFunc(blendFunc)
                contentSp:addChild(flickerSp,1)
                local repeatForever=CCRepeatForever:create(animate)
                flickerSp:runAction(repeatForever)


                local fadeIn = CCFadeTo:create(0.33,255)
                local fadeOut = CCFadeTo:create(0.33,200)
                local delay = CCDelayTime:create(0.24)
                local fadeArr=CCArray:create()
                fadeArr:addObject(fadeIn)
                fadeArr:addObject(delay)
                fadeArr:addObject(fadeOut)
                local fadeSeq = CCSequence:create(fadeArr)
                boxSp:setOpacity(0)
                boxSp:runAction(CCRepeatForever:create(fadeSeq))

            end

            local progressLb = GetTTFLabel((acChunjiepanshengVoApi:getTaskPoint())[i],22)
            progressLb:setAnchorPoint(ccp(0.5,0.5))
            progressLb:setPosition(ccp(px,barY-40))
            contentSp:addChild(progressLb,11)

            px = px + spaceW
        end
    end

end

function acChunjiepanshengDialog_v2:initLayer()

    self.tvH=100
    local tvCellW=G_VisibleSizeWidth
    local tvLen=#acChunjiepanshengVoApi:getDayOfTaskTb( )
    self.tvW=tvLen*(tvCellW+5)
    local msy=G_VisibleSizeHeight-80

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(tvCellW,self.tvH), nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.tv:setPosition(ccp(0, msy-self.tvH))
    -- self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local towerBg=CCSprite:create("public/acChunJiePanShengBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    towerBg:setAnchorPoint(ccp(0.5,1))
    towerBg:setPosition(G_VisibleSizeWidth*0.5,msy - self.tvH)
    self.bgLayer:addChild(towerBg,3)
    self.towerBg=towerBg

    local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end);
    maskBkg:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    maskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,self.tvH+towerBg:getContentSize().height))
    maskBkg:setOpacity(0)
    maskBkg:setAnchorPoint(ccp(0,1))
    maskBkg:setPosition(0,msy)
    self.bgLayer:addChild(maskBkg, 2)

    msy = towerBg:getPositionY()-towerBg:getContentSize().height

    local vo = acChunjiepanshengVoApi:getAcVo()
    -- local cfg = vo.acCfg
    local bkgW=towerBg:getContentSize().width
    local bkgH=towerBg:getContentSize().height

    local cx=bkgW-100
    local cy=bkgH/2

    local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
    lightSp:setAnchorPoint(ccp(0.5,0.5))
    lightSp:setPosition(ccp(cx,cy))
    towerBg:addChild(lightSp)
    -- lightSp:setScale(0.8)

    
    lightSp:setVisible(false)
    self.lightSp = lightSp

    -- local function showFun()
    --     -- require "luascript/script/game/scene/gamedialog/activityAndNote/acChunjiepanshengSelectDialog"
    --     -- local td = acChunjiepanshengSelectDialog:new()
    --     -- td:init(self.layerNum+1,self.selectIdx)
    --     local rewardItem = FormatItem(acChunjiepanshengVoApi:getDayOfTaskReward(self.selectIdx),nil,true)
    --     local desStr=getlocal("ac_chunjiepansheng_lab",{self.selectIdx})
    --     acChunjiepanshengVoApi:showSmallDialog(true,true,self.layerNum+1,desStr,"TankInforPanel.png",CCSizeMake(500,570),CCRect(130, 50, 1, 1),rewardItem)
    -- end

    local function touchReward()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        
        local flag = acChunjiepanshengVoApi:isCanGetCurReward(self.selectIdx,self.cellNum)

        local rewardItem = FormatItem(acChunjiepanshengVoApi:getDayOfTaskReward(self.selectIdx),nil,true)

        if flag==2 then
            local function callback()
                acChunjiepanshengVoApi:showSmallDialog(true,true,self.layerNum+1,getlocal("activity_chunjiepansheng_getReward"),"TankInforPanel.png",CCSizeMake(500,570),CCRect(130, 50, 1, 1),rewardItem,true)
                for k,v in pairs(rewardItem) do
                    if v.type~="p" then
                        G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                    end
                end

                self.lightSp:setVisible(false)
                self.lightSp:stopAllActions()
                -- G_showRewardTip(rewardItem,nil,nil,false)

                self:refreshLibaoLb()
            end
            local action=3
            local day=self.selectIdx
            acChunjiepanshengVoApi:getSocketReward(action,day,nil,callback)
            return
        end
        
        acChunjiepanshengVoApi:showSmallDialog(true,true,self.layerNum+1,getlocal("ac_chunjiepansheng_lab",{self.selectIdx}),"TankInforPanel.png",CCSizeMake(500,570),CCRect(130, 50, 1, 1),rewardItem)
    end
    local boxSp = LuaCCSprite:createWithSpriteFrameName("acChunjiepansheng_box.png",touchReward)
    boxSp:setTouchPriority(-(self.layerNum-1)*20-5)
    boxSp:setAnchorPoint(ccp(0.5,0.5))
    boxSp:setPosition(cx,cy)
    towerBg:addChild(boxSp)

    local lbScale = 1.2
    local boxLbBg = CCSprite:createWithSpriteFrameName("acChunjiepansheng_boxLbBg.png")
    boxLbBg:setAnchorPoint(ccp(0.5,0))
    boxLbBg:setPosition(ccp(boxSp:getContentSize().width/2,5))
    boxLbBg:setScaleX(lbScale)
    boxSp:addChild(boxLbBg)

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
            tabStr = {"\n",getlocal("activity_chunjiepansheng_tip5_ver3"),getlocal("activity_chunjiepansheng_tip4_ver3"),getlocal("activity_chunjiepansheng_tip3_ver3"),getlocal("activity_chunjiepansheng_tip2_ver3"),getlocal("activity_chunjiepansheng_tip1_ver3"),"\n"}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,{nil,G_ColorRed,nil,nil,nil,nil})
            sceneGame:addChild(dialog,self.layerNum+1)
        end
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info.png","ac_common_info.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,1))
    menuItemDesc:setScale(0.7)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(bkgW, bkgH))
    towerBg:addChild(menuDesc)

    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    local timeLb = GetTTFLabelWrap(getlocal("activity_timeLabel").."\n"..timeStr, 18,CCSizeMake(500,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    timeLb:setAnchorPoint(ccp(0.5, 1))
    timeLb:setPosition(G_VisibleSizeWidth/2,towerBg:getContentSize().height)
    towerBg:addChild(timeLb)

    local num=acChunjiepanshengVoApi:getNumOfDay()
    local day = acChunjiepanshengVoApi:getNumDayOfActive()
    if day>num then
        day = 1
    end

    local numTaskOfOver=acChunjiepanshengVoApi:getTaskProgress(day)
    local taskStr=numTaskOfOver .. "/" .. self.cellNum
    local progressStr=getlocal("activity_chunjiepansheng_taskProgress_v3",{taskStr})

    -- local progressLb=GetTTFLabelWrap(taskStr,25,CCSizeMake(G_VisibleSizeWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    local progressLb = GetTTFLabel(progressStr,G_getLS(22,16))
    progressLb:setAnchorPoint(ccp(0.5,0.5))
    progressLb:setPosition(ccp(boxLbBg:getContentSize().width/2,boxLbBg:getContentSize().height/2))
    progressLb:setScaleX(1/lbScale)
    boxLbBg:addChild(progressLb)
    self.progressLb=progressLb

    self.tvH2=160
    self.tvLen2=SizeOfTable(acChunjiepanshengVoApi:getDayOfTask(self.selectIdx))
    local bottomBg = tolua.cast(self.bgLayer:getChildByTag(30),"LuaCCScale9Sprite")

    local function callBack2(...)
        return self:eventHandler2(...)
    end
    local hd2 = LuaEventHandler:createHandler(callBack2)
    self.tv2 = LuaCCTableView:createWithEventHandler(hd2, CCSizeMake(600,msy-10-bottomBg:getContentSize().height), nil)
    self.tv2:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv2:setPosition(ccp(20, bottomBg:getContentSize().height))
    self.tv2:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv2)
end

function acChunjiepanshengDialog_v2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.tvW,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo = acChunjiepanshengVoApi:getAcVo()
    local cfg = acChunjiepanshengVoApi:getDayOfTaskTb()
    local btnScale=1

    local len=SizeOfTable(cfg)

    for k,v in pairs(cfg) do
        local btnY = 10
        local isLock=(k>acChunjiepanshengVoApi:getNumDayOfActive())
        local function clkFun(a,b,c)
            local tag=c
            if tag==self.selectIdx or isLock==true then
                return
            end
            self.selectIdx=tag
            self.taskList=acChunjiepanshengVoApi:getDayOfTask(self.selectIdx)
            self:updateUI()
        end

        local btnPic=""
        local fcolor=ccc3(255,255,255)
        local btnLby=8
        if isLock==true then
            btnPic="achdwy_btn3.png"
            fcolor=ccc3(107,116,121)
        else
            if k==self.selectIdx then
                btnLby=8
                btnY = 0
                btnPic="acChunjiepansheng_btn2.png"
                fcolor=ccc3(255,255,255)
            else
                btnPic="achdwy_btn1.png"
                fcolor=ccc3(47,135,212)
            end
        end
        local btn = LuaCCSprite:createWithSpriteFrameName(btnPic,clkFun)
        local btnW=85
        local btnX=G_VisibleSizeWidth/(len+1)*k

        btn:setAnchorPoint(ccp(0.5,0))
        btn:setTag(k)
        -- btn:setScaleX(btnScale)
        btn:setTouchPriority(-(self.layerNum-1)*20-5)
        btn:setPosition(btnX, btnY)
        cell:addChild(btn)

        if k==self.selectIdx and isLock==false then
            local btnLight = CCSprite:createWithSpriteFrameName("acChunjiepansheng_btn2_light.png")
            btnLight:setAnchorPoint(ccp(0.5,1))
            btnLight:setPosition(btn:getContentSize().width/2,btn:getContentSize().height)
            btn:addChild(btnLight)
        end

        local btnLb = GetTTFLabel(getlocal("ac_hqwy_lab8",{k}),G_getLS(20,16))
        btnLb:setAnchorPoint(ccp(0.5,0))
        btnLb:setPosition(btn:getPositionX(),25+btnLby)
        btnLb:setColor(fcolor)
        cell:addChild(btnLb,2)

        local canDraw,canDrawTb=acChunjiepanshengVoApi:getCanDrawTb()

        local tipSp = CCSprite:createWithSpriteFrameName("IconTip.png")
        tipSp:setAnchorPoint(CCPointMake(0,1))
        tipSp:setScale(0.6)
        tipSp:setPosition(btnX-40,80)
        cell:addChild(tipSp)
        tipSp:setVisible(canDrawTb[k]>0)

        local lockSp = CCSprite:createWithSpriteFrameName("achdwy_lock.png")
        lockSp:setAnchorPoint(CCPointMake(1,1))
        lockSp:setPosition(btnX+40,80)
        cell:addChild(lockSp)
        lockSp:setVisible(isLock)
    end

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acChunjiepanshengDialog_v2:eventHandler2(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.tvLen2
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(600,self.tvH2)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    

    local cellW=600
    local cellH=self.tvH2-5
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("activity_chunjiepansheng_taskBg.png", CCRect(21, 69, 1, 60), function () end)
    backSprie:setContentSize(CCSizeMake(cellW, cellH))
    backSprie:setAnchorPoint(ccp(0, 0))
    backSprie:setPosition(0,5)
    cell:addChild(backSprie)

    local titleBkg = LuaCCSprite:createWithSpriteFrameName("achdwy_titleBkg.png",function()end)
    titleBkg:setAnchorPoint(ccp(0,1))
    titleBkg:setPosition(2,cellH-2)
    backSprie:addChild(titleBkg)
    titleBkg:setTag(22)

    if idx==0 then
        self:cellIdx0(backSprie,idx+1)
    else
        self:cellNotIdx0(backSprie,idx+1)
    end

    

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acChunjiepanshengDialog_v2:cellIdx0(backSprie,index)
    local titleBkg = tolua.cast(backSprie:getChildByTag(22),"LuaCCSprite")
    local cellW=600
    local cellH=self.tvH2-5
    local fontSize = G_getLS(25,18)

    local desH=cellH/2
    local desW=130
    local titleStr
    titleStr=getlocal("activity_chunjiepansheng_taskTitle_ver3")

    local titleLb=GetTTFLabelWrap(titleStr,G_getLS(22,16),CCSizeMake(580,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(10,titleBkg:getContentSize().height*0.5)
    titleBkg:addChild(titleLb)

    local rewardItem=FormatItem(self.taskList[index][3],nil,true)

    for k,v in pairs(rewardItem) do
        local icon, iconScale = G_getItemIcon(v, 80, true, self.layerNum)--, nil,nil,nil,nil,nil,true)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(10+(k-1)*90,15)
        backSprie:addChild(icon)

        local numLabel=GetTTFLabel("x"..FormatNumber(v.num),25)
        numLabel:setAnchorPoint(ccp(1,0))
        numLabel:setPosition(icon:getContentSize().width-10,0)
        icon:addChild(numLabel,1)
        numLabel:setScaleX(0.8/iconScale)
        numLabel:setScaleY(0.8/iconScale)
    end

    local cost = self.taskList[index][4]
    local typeTb=self.taskList[index][1]
    -- return 1:已结束 2:能领取 3:已领取 4:前往
    local flag = acChunjiepanshengVoApi:getTaskState(self.selectIdx,index,typeTb[1],typeTb[2])

    if flag==4 or flag==2 then
        local function purLibao()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end

            if playerVoApi:getGems()<cost then
                GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost)
                return
            end

            local function buyHandler()
                local action=2
                local day=self.selectIdx
                local tid=index
                local function callback()
                    acChunjiepanshengVoApi:showSmallDialog(true,true,self.layerNum+1,getlocal("activity_chunjiepansheng_getReward"),"TankInforPanel.png",CCSizeMake(500,570),CCRect(130, 50, 1, 1),rewardItem,true)
                    for k,v in pairs(rewardItem) do
                        if v.type~="p" then
                            G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                        end
                    end

                    G_showRewardTip(rewardItem,nil,nil,false)

                    playerVoApi:setGems(playerVoApi:getGems()-cost)
                    self:updateUI()
                end
                acChunjiepanshengVoApi:getSocketReward(action,day,tid,callback)
            end

            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyHandler,getlocal("dialog_title_prompt"),getlocal("alien_shop_buy_shelf_prompt",{cost,titleStr}),nil,self.layerNum+1)
        end
        local btnScale = 0.8
        local purItem=GetButtonItem("common_cy_btn.png","common_cy_btnDown.png","common_cy_btnDown.png",purLibao,nil,getlocal("buy"),25)
        purItem:setAnchorPoint(ccp(1,0))
        purItem:setScale(btnScale)
        local purBtn=CCMenu:createWithItem(purItem);
        purBtn:setTouchPriority(-(self.layerNum-1)*20-3);
        purBtn:setPosition(ccp(cellW-20,25))
        backSprie:addChild(purBtn)

        
        local costLabel = GetTTFLabel(getlocal("activity_ljczsjb_list_desc1",{cost}),G_getLS(20,18))
        costLabel:setAnchorPoint(ccp(0.5,0))
        costLabel:setPosition(purItem:getContentSize().width/2,purItem:getContentSize().height+10)
        purItem:addChild(costLabel)
        costLabel:setScale(1/0.8)

    elseif flag==3 then
        local alreadyLb=GetTTFLabelWrap(getlocal("hasBuy"),fontSize,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        alreadyLb:setAnchorPoint(ccp(1,0.5))
        alreadyLb:setColor(G_ColorEquipGreen)
        alreadyLb:setPosition(ccp(cellW-20,desH))
        backSprie:addChild(alreadyLb)
    elseif flag==1 then
        local endLb=GetTTFLabelWrap(getlocal("dailyAnswer_tab1_question_title3"),fontSize,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        endLb:setAnchorPoint(ccp(1,0.5))
        endLb:setColor(G_ColorRed)
        endLb:setPosition(ccp(cellW-20,desH))
        backSprie:addChild(endLb)
    elseif flag==5 then
        local noStartLb=GetTTFLabelWrap(getlocal("local_war_stage_1"),fontSize,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noStartLb:setAnchorPoint(ccp(1,0.5))
        noStartLb:setColor(G_ColorEquipGreen)
        noStartLb:setPosition(ccp(cellW-20,desH))
        backSprie:addChild(noStartLb)
    end
    
end

function acChunjiepanshengDialog_v2:cellNotIdx0(backSprie,index)

    local titleBkg = tolua.cast(backSprie:getChildByTag(22),"LuaCCSprite")

    local cellW=600
    local cellH=self.tvH2-5
    local fontSize = G_getLS(25,18)

    local vo = acChunjiepanshengVoApi:getAcVo()
    local cfg = vo.acCfg
    local taskCfg=vo.taskList[self.selectIdx][index]
    local taskInfo=acChunjiepanshengVoApi:getTypeTaskProgress(self.selectIdx,taskCfg[1][1])
    local typeTb=self.taskList[index][1]

    local maxNum=typeTb[2]
    local curNum=acChunjiepanshengVoApi:getTypeTaskProgress(self.selectIdx,typeTb[1])

    local flag,flag2 = acChunjiepanshengVoApi:getTaskState(self.selectIdx,index,typeTb[1],typeTb[2])

    if curNum>maxNum then
        curNum = maxNum
    end
    local titleStr2=getlocal("schedule_count",{curNum,typeTb[2]})

    local taskName=getlocal("activity_chunjiepansheng_" .. typeTb[1] .. "_title_v2",{typeTb[2]})
    local titleLb = GetTTFLabelWrap(taskName,G_getLS(22,16),CCSizeMake(580,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(10,titleBkg:getContentSize().height*0.5)
    -- titleLb:setColor(ccc3(101,227,254))
    titleBkg:addChild(titleLb)

    local bsH = backSprie:getContentSize().height+15

    local rdTb=FormatItem(taskCfg[3],nil,true)

    for k,v in pairs(rdTb) do
        local icon, iconScale = G_getItemIcon(v, 80, true, self.layerNum)--, nil,nil,nil,nil,nil,true)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(10+(k-1)*90,15)
        backSprie:addChild(icon)

        local numLabel=GetTTFLabel("x"..FormatNumber(v.num),25)
        numLabel:setAnchorPoint(ccp(1,0))
        numLabel:setPosition(icon:getContentSize().width-10,0)
        icon:addChild(numLabel,1)
        numLabel:setScaleX(0.8/iconScale)
        numLabel:setScaleY(0.8/iconScale)
    end

    local drawBtn
    local btnScale = 0.8
    if flag==3 then
        local finishLb=GetTTFLabelWrap(getlocal("backstage30309"),fontSize,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        finishLb:setAnchorPoint(ccp(1,0.5))
        finishLb:setPosition(ccp(cellW-30,cellH/2))
        finishLb:setColor(G_ColorEquipGreen)
        backSprie:addChild(finishLb)
    elseif flag==2 then
        local function rewardTiantang()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end

            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                local action=2
                local day=self.selectIdx
                local tid=index
                local function callback()
                    for k,v in pairs(rdTb) do
                        if v.type~="p" then
                            G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                        end
                    end
                    G_showRewardTip(rdTb,nil,nil,false)
                    self:updateUI()
                end
                acChunjiepanshengVoApi:getSocketReward(action,day,tid,callback,flag2)   
            end
        end
        drawBtn=GetButtonItem("common_cy_btn.png","common_cy_btnDown.png","common_cy_btnDown.png",rewardTiantang,3,getlocal("ac_anniversary2_btn_get"),25)
        drawBtn:setAnchorPoint(ccp(1,0))
        drawBtn:setScale(btnScale)
        local drawMenu=CCMenu:createWithItem(drawBtn);
        drawMenu:setTouchPriority(-(self.layerNum-1)*20-3);
        drawMenu:setPosition(cellW-30,25)
        backSprie:addChild(drawMenu)

        local titleLb2=GetTTFLabel(titleStr2,G_getLS(20,16))
        titleLb2:setAnchorPoint(ccp(0.5,0))
        titleLb2:setPosition(ccp(drawMenu:getPositionX()-drawBtn:getContentSize().width/2*btnScale-5,drawMenu:getPositionY()+drawBtn:getContentSize().height*btnScale+10))
        backSprie:addChild(titleLb2)
    elseif flag==4 then
        local function goTiantang()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end

            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if typeTb[1] == "aj" or typeTb[1] == "fg" then
                    G_goToDialog2("heroAdjutant", 4, true)
                else
                    G_goToDialog(typeTb[1],4,true)
                end
            end
        end

        drawBtn=GetButtonItem("common_cb_btn.png","common_cb_btnDown.png","common_cb_btnDown.png",goTiantang,3,getlocal("ac_lighttower_tab1_btn2"),25)
        drawBtn:setAnchorPoint(ccp(1,0))
        drawBtn:setScale(btnScale)
        local drawMenu=CCMenu:createWithItem(drawBtn);
        drawMenu:setTouchPriority(-(self.layerNum-1)*20-3);
        drawMenu:setPosition(cellW-30,25)
        backSprie:addChild(drawMenu)

        local titleLb2=GetTTFLabel(titleStr2,G_getLS(20,16))
        titleLb2:setAnchorPoint(ccp(0.5,0))
        titleLb2:setPosition(ccp(drawMenu:getPositionX()-drawBtn:getContentSize().width/2*btnScale-5,drawMenu:getPositionY()+drawBtn:getContentSize().height*btnScale+10))
        backSprie:addChild(titleLb2)
    elseif flag==5 then
        -- drawBtn=GetButtonItem("common_cy_btn.png","common_cy_btnDown.png","common_cy_btnDown.png",drawFun,3,getlocal("local_war_stage_1"),25)
        -- drawBtn:setEnabled(false)
        -- local finishLb = GetTTFLabel(getlocal("local_war_stage_1"),fontSize)
        local finishLb=GetTTFLabelWrap(getlocal("local_war_stage_1"),fontSize,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        finishLb:setAnchorPoint(ccp(1,0.5))
        finishLb:setPosition(ccp(cellW-30,cellH/2))
        finishLb:setColor(G_ColorEquipGreen)
        backSprie:addChild(finishLb)
    elseif flag==1 then
        local finishLb=GetTTFLabelWrap(getlocal("dailyAnswer_tab1_question_title3"),fontSize,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        finishLb:setAnchorPoint(ccp(1,0.5))
        finishLb:setPosition(ccp(cellW-30,cellH/2))
        finishLb:setColor(G_ColorRed)
        backSprie:addChild(finishLb)
    end
    
end

function acChunjiepanshengDialog_v2:updateUI()
    local vo = acChunjiepanshengVoApi:getAcVo()
    local cfg = vo.acCfg


    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)

    self.tvLen2=SizeOfTable(acChunjiepanshengVoApi:getDayOfTask(self.selectIdx))
    self.tv2:reloadData()

    local num=acChunjiepanshengVoApi:getNumOfDay()
    local day = acChunjiepanshengVoApi:getNumDayOfActive()
    if day>num then
        day = 1
    end

    local numTaskOfOver=acChunjiepanshengVoApi:getTaskProgress(day)
    local taskStr=numTaskOfOver .. "/".. self.cellNum
    local version=acChunjiepanshengVoApi:getVersion()
    local progressStr=getlocal("activity_chunjiepansheng_taskProgress_v3",{taskStr})

    
    self.progressLb:setString(progressStr)

    -- self.pointNumLb:setString(acChunjiepanshengVoApi:getMyPoint())
    self:initDown()
    self:refreshLibaoLb()
end

function acChunjiepanshengDialog_v2:refreshLibaoLb( ... )
    local flag = acChunjiepanshengVoApi:isCanGetCurReward(self.selectIdx,self.cellNum)

    if flag==2 then
        self.lightSp:setVisible(true)
        local acRotate = CCRotateBy:create(1,90)
        local acForever = CCRepeatForever:create(acRotate)
        self.lightSp:runAction(CCRepeatForever:create(acForever))
    end
end

function acChunjiepanshengDialog_v2:tick( ... )
    local vo=acChunjiepanshengVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end

end

function acChunjiepanshengDialog_v2:dispose()
    spriteController:removePlist("public/signTotal/signTotalImage.plist")
    spriteController:removeTexture("public/signTotal/signTotalImage.pvr.ccz")
    self.tv = nil
    self.tvLen2 = nil
    self.tv2 = nil
    self.progressLb = nil
    self.tvH = nil
    self.tvW= nil
    self.selectIdx = nil
    self.cellNum = nil
    self.taskPoint = nil
    self.lightSp = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end