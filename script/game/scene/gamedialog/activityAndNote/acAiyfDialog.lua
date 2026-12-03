acAiyfDialog=commonDialog:new()

function acAiyfDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.rewardIconTb={}
    self.curShowOrder = {}
    return nc
end 

function acAiyfDialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.aiyf then
            acAiyfVoApi:updateData(sData.data.aiyf)
            
            self:initTitle()
    --         self:updateUI()
        end
    end
    socketHelper:aiyf_refresh(realSwitchSubTab)
end

function acAiyfDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local upBg = CCSprite:create("public/acAiyf_banner.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    upBg:setAnchorPoint(ccp(0.5, 1))
    upBg:setPosition(ccp(G_VisibleSizeWidth/ 2, G_VisibleSizeHeight-80))
    self.bgLayer:addChild(upBg)

    local vo=acAiyfVoApi:getAcVo()
    local cfg=vo.acCfg


    local timeLb1
    local timeLb2
    local timeStr=""
    local anchorCcp=ccp(0.5,1) -- 锚点
    local fColor= G_ColorWhite-- 文字颜色
    local posTb = ccp(upBg:getContentSize().width*0.5+80, upBg:getContentSize().height -10)
    timeLb1 = G_addLb(upBg, posTb, getlocal("activity_timeLabel"), G_getLS(22,18), {anchorCcp=anchorCcp, fColor=fColor})
    posTb.y=posTb.y-timeLb1:getContentSize().height-5
    timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.et)
    timeLb2 = G_addLb(upBg, posTb, timeStr, G_getLS(22,18), {anchorCcp=anchorCcp, fColor=fColor})

    G_addInfoBtn(upBg, self.layerNum, ccp(upBg:getContentSize().width-70, upBg:getContentSize().height-35), 3, "ac_aiyf_info")

    --滑动文字描述
    self.tvTitleW=350
    self.tvTitleH=60
    self.tvTitleLen=1
    -- local cellH=self.tvTitleH
    -- local len=self.tvTitleLen
    local function callFuntvTitle(cell,idx,cellH)
        self:tvTitleHandler(cell,idx,cellH)
    end
    local function callFun2tvTitle(isMoved)
        self.isMoved = isMoved
    end
    self.tvTitle = G_addTv(upBg, ccp(240,140), self.layerNum, CCSizeMake(self.tvTitleW, self.tvTitleH), callFuntvTitle, callFun2tvTitle, self.tvTitleH, self.tvTitleLen)


    local gemsNumLb = GetTTFLabel(getlocal("ac_aiyf_lb2",{acAiyfVoApi:getGemsNum()}),G_getLS(20,16))
    gemsNumLb:setAnchorPoint(ccp(1,1))
    gemsNumLb:setPosition(ccp(upBg:getContentSize().width/2+20,upBg:getContentSize().height-160))
    upBg:addChild(gemsNumLb)
    self.gemsNumLb = gemsNumLb

    local function rechargeFunc(  )
        PlayEffect(audioCfg.mouseClick)
        if G_checkClickEnable()==false then
            do
                return
            end
        end
        G_closeAllCommonDialog()
        vipVoApi:showRechargeDialog(self.layerNum+1)
    end
    local purItem=GetButtonItem("acAiyf_button.png","acAiyf_button_down.png","acAiyf_button_down.png",rechargeFunc,nil,getlocal("activity_fbReward_unlock"),G_getLS(30,26),nil,11)
    purItem:setAnchorPoint(ccp(0,1))
    purItem:setScale(0.7)
    local purBtn=CCMenu:createWithItem(purItem);
    purBtn:setTouchPriority(-(self.layerNum-1)*20-4);
    purBtn:setPosition(ccp(upBg:getContentSize().width/2+40,upBg:getContentSize().height-150))
    upBg:addChild(purBtn)

    local scaleX = 1.7
    local scaleY = 1.4
    
    AddProgramTimer(upBg, ccp(upBg:getContentSize().width/2,40), 101, 102, "", "ac_ryml_proBkg.jpg", "ac_ryml_pro.jpg", 103,scaleX,scaleY)
    local timerSprite = tolua.cast(upBg:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(upBg:getChildByTag(103), "CCProgressTimer")
    timerSprite:setAnchorPoint(ccp(0.5,1))
    timerSpriteBg:setAnchorPoint(ccp(0.5,1))
    timerSpriteBg:setScaleY((scaleY*timerSprite:getContentSize().height)/timerSpriteBg:getContentSize().height)
    self.timerSprite=timerSprite

    local per,numLine = acAiyfVoApi:desLbPercent(  )
    -- local taskTb = (acAiyfVoApi:getTaskTb())[1]
    -- self.curShowOrder = numLine
    -- per=100
    timerSprite:setPercentage(per)

    local beginX = (upBg:getContentSize().width-timerSpriteBg:getContentSize().width*scaleX)/2
    local needRechargeTb = acAiyfVoApi:getNeedRechargeTb()
    local function nilFunction()
    end
    for i=1,#needRechargeTb do
        local numLb = GetTTFLabel(needRechargeTb[i],18)
        numLb:setAnchorPoint(ccp(0.5,0))
        numLb:setColor(G_ColorYellow)
        upBg:addChild(numLb)

        local line=LuaCCScale9Sprite:createWithSpriteFrameName("acAiyf_line.png",CCRect(1, 7, 1, 1),nilFunction)
        line:setAnchorPoint(ccp(0.5,1))
        line:setContentSize(CCSizeMake(line:getContentSize().width,timerSpriteBg:getContentSize().height*scaleY))
        upBg:addChild(line,2)

        -- local desLb = GetTTFLabelWrap(getlocal("ac_aiyf_lb3"),G_getLS(18,14),CCSizeMake(80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        -- desLb:setColor(G_ColorYellowPro)
        -- upBg:addChild(desLb)

        local posX = beginX+timerSpriteBg:getContentSize().width*scaleX/(#needRechargeTb-1)*(i-1)
        numLb:setPosition(ccp(posX,timerSpriteBg:getPositionY()))
        line:setPosition(ccp(posX,timerSpriteBg:getPositionY()))
        -- desLb:setPosition(ccp(posX,30))
    end

    local title1 = GetTTFLabelWrap(getlocal("ac_aiyf_lb1"),G_getLS(20,16),CCSizeMake(G_VisibleSizeWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    title1:setAnchorPoint(ccp(0.5,1))
    title1:setPosition(ccp(G_VisibleSizeWidth/2,upBg:getPositionY() - upBg:getContentSize().height-5))
    title1:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(title1)

    local sy = title1:getPositionY()-title1:getContentSize().height-25
    self.tvW=G_VisibleSizeWidth
    self.tvH=205
    self.tvLen=SizeOfTable(acAiyfVoApi:getTaskRewardList(  ))
    local cellH=self.tvH
    local len=self.tvLen
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,25), self.layerNum, CCSizeMake(G_VisibleSizeWidth, sy-20), callFun, callFun2, cellH, len)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), nilFunction)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight-sy))
    touchDialogBg:setAnchorPoint(ccp(0,1))
    touchDialogBg:setOpacity(0)
    touchDialogBg:setPosition(ccp(0,G_VisibleSizeHeight))
    self.bgLayer:addChild(touchDialogBg, 1)
end

function acAiyfDialog:tvTitleHandler(cell,idx,cellH)
    local desLb = GetTTFLabelWrap(getlocal("ac_aiyf_desc"),G_getLS(22,18),CCSizeMake(self.tvTitleW-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    desLb:setAnchorPoint(ccp(0,1))
    desLb:setPosition(5, cellH)
    -- desLb:setColor(G_ColorGray2)
    cell:addChild(desLb)
end

function acAiyfDialog:tvHandler(cell,idx,cellH)
    local index = idx+1
    local state,schedule = acAiyfVoApi:tashFinishState(index)

    local cellBg = CCSprite:createWithSpriteFrameName("acAiyf_cellBg.jpg")
    cellBg:setAnchorPoint(ccp(0.5,0))
    cellBg:setPosition(ccp(self.tvW/2,2))
    cell:addChild(cellBg)

    
    local curShowOrder = acAiyfVoApi:showOrder( index )
    table.insert(self.curShowOrder,curShowOrder)

    local taskRewardList = acAiyfVoApi:getTaskRewardList(  )[index]
    local taskName=getlocal("activity_chunjiepansheng_" .. taskRewardList.type .. "_title_v2",{taskRewardList.value1})
    local cellTitle = GetTTFLabelWrap(taskName,G_getLS(20,16),CCSizeMake(G_VisibleSizeWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    cellTitle:setAnchorPoint(ccp(0,1))
    cellTitle:setPosition(ccp(10,cellBg:getContentSize().height-5))
    cellTitle:setColor(G_ColorYellow)
    cellBg:addChild(cellTitle)

    local bgPosX = 90
    local bgPosY = 8
    local gap = 20
    local rewardIconTbIdx = {}
    local needRechargeTb = acAiyfVoApi:getNeedRechargeTb()
    local bg
    local lbStr
    for i=1,2 do
        local picName = "acAiyf_RewardBg1.png"
        local order = curShowOrder
        if i==1 then
            if state==1 or state == 2 then
                lbStr = getlocal("canReward")
            elseif state == 4 then
                lbStr = getlocal("alien_tech_used_status_3")
            else
                lbStr = getlocal("activity_hadReward")
            end
        else
            if state == 3 then
                lbStr = getlocal("ac_aiyf_lb7")
            else
                lbStr = getlocal("ac_aiyf_lb3")
            end
        end



        if i == 1 then
            if curShowOrder == #needRechargeTb then
                order = curShowOrder-1
                lbStr = getlocal("activity_hadReward")
            end
        end
        if i == 2 then
            picName = "acAiyf_RewardBg2.png"
            if curShowOrder ~= #needRechargeTb then
                order = curShowOrder+1
            end
        end
        bg = CCSprite:createWithSpriteFrameName(picName)
        bg:setAnchorPoint(ccp(0,0))
        bg:setPosition(ccp(bgPosX,bgPosY))
        cellBg:addChild(bg)

        local rewardIcon = self:createIcon(cellBg,index,order,ccp(0.5,0.5),ccp(bg:getContentSize().width/2+bgPosX,bg:getContentSize().height/2+bgPosY))
        rewardIconTbIdx[i] = rewardIcon

        
        
        local lb = GetTTFLabelWrap(lbStr,G_getLS(20,16),CCSizeMake(bg:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        lb:setAnchorPoint(ccp(0.5,1))
        lb:setPosition(ccp(bg:getContentSize().width/2,bg:getContentSize().height-5))
        lb:setColor(ccc3(150,31,14))
        bg:addChild(lb)

        bgPosX = bgPosX+bg:getContentSize().width+gap
    end
    self.rewardIconTb[index] = rewardIconTbIdx
    -- table.insert( self.rewardIconTb, rewardIconTbIdx )
    local nextBg = CCSprite:createWithSpriteFrameName("acAiyf_RewardBg3.png")
    nextBg:setAnchorPoint(ccp(0,0))
    nextBg:setPosition(ccp(bgPosX,bgPosY))
    cellBg:addChild(nextBg)

    local function touch(  )
        require "luascript/script/game/scene/gamedialog/activityAndNote/rewardShowSmallDialog"
        local td = rewardShowSmallDialog:new()
        local params = {
            dialogWidth = 540,
            dialogHeight = 650,
            rewardTb = taskRewardList.r,
            needRechargeTb = acAiyfVoApi:getNeedRechargeTb(),
            titleParams = acAiyfVoApi:getGemsNum(),
        }
        local dialog = td:init(self.layerNum+1,params)
        sceneGame:addChild(dialog, self.layerNum+1)
    end
    local arrow = LuaCCSprite:createWithSpriteFrameName("acAiyf_arrow.png",touch)
    arrow:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    arrow:setAnchorPoint(ccp(0.5,0.5))
    arrow:setPosition(ccp(nextBg:getContentSize().width/2,nextBg:getContentSize().height/2))
    nextBg:addChild(arrow)

    --按钮
    local function goTiantang()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if taskRewardList.type == "aj" or taskRewardList.type == "fg" then
                G_goToDialog2("heroAdjutant", 4, true)
            else
                G_goToDialog(taskRewardList.type,4,true)
            end
        -- end
    end

    local function getReward( )
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        local function callback()
            if curShowOrder == (#needRechargeTb-1) or curShowOrder == (#needRechargeTb) then
                self:updateUI()
            else
                self:showPlayEffect(index,cellBg)
            end
            
        end
        acAiyfVoApi:taskSocket( index,callback )
    end

    
    local btnScale = 0.8
    local btnName1 = "ac_common_btn7.png"
    local btnName2 = "ac_common_btn8.png"
    local btnStr = getlocal("activity_heartOfIron_goto")
    local btnFunction = goTiantang
    if state == 2 then
        btnName1 = "ac_common_btn5.png"
        btnName2 = "ac_common_btn6.png"
        btnStr = getlocal("daily_scene_get")
        btnFunction = getReward
    end
    local btnItem=GetButtonItem(btnName1,btnName2,btnName2,btnFunction,nil,btnStr,G_getLS(22,18))
    btnItem:setAnchorPoint(ccp(0.5,0.5))
    btnItem:setScale(btnScale)
    local btn=CCMenu:createWithItem(btnItem)
    btn:setTouchPriority(-(self.layerNum-1)*20-2)
    btn:setPosition(ccp(cellBg:getContentSize().width-60, cellBg:getContentSize().height/2-20))
    cellBg:addChild(btn)

    local scheduleLb = GetTTFLabel(getlocal("activity_fqdzz_num",{schedule,(acAiyfVoApi:getTaskRewardList())[index].value1}),18)
    scheduleLb:setAnchorPoint(ccp(0.5,0))
    scheduleLb:setPosition(ccp(btn:getPositionX(),btn:getPositionY()+btnItem:getContentSize().height/2*btnScale+5))
    cellBg:addChild(scheduleLb)

    local finishLb = GetTTFLabelWrap(getlocal("activity_jinjiezhuangbei_2"),G_getLS(22,18),CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    finishLb:setAnchorPoint(ccp(0.5,0.5))
    finishLb:setPosition(btn:getPositionX(), btn:getPositionY())
    finishLb:setColor(G_ColorEquipGreen)
    cellBg:addChild(finishLb)

    local lockLb = GetTTFLabelWrap(getlocal("ac_aiyf_lb4"),G_getLS(22,18),CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lockLb:setAnchorPoint(ccp(0.5,0.5))
    lockLb:setPosition(btn:getPositionX(), btn:getPositionY())
    lockLb:setColor(G_ColorGray2)
    cellBg:addChild(lockLb)

    if state == 1 then
        finishLb:setVisible(false)
        lockLb:setVisible(false)
    elseif state == 2 then
        finishLb:setVisible(false)
        lockLb:setVisible(false)
        scheduleLb:setVisible(false)
    elseif state == 3 then
        btn:setEnabled(false)
        btn:setVisible(false)
        lockLb:setVisible(false)
        scheduleLb:setVisible(false)
    else
        btn:setEnabled(false)
        btn:setVisible(false)
        finishLb:setVisible(false)
        scheduleLb:setVisible(false)
    end

end

function acAiyfDialog:createIcon( parent,index,order,anchor,pos,scale )
    local taskRewardList = (acAiyfVoApi:getTaskRewardList()[index].r)[order]
    local iconSize = 85
    
    local icon = G_getItemIcon(FormatItem(taskRewardList,nil,true)[1],iconSize,true,self.layerNum+1,nil)
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    parent:addChild(icon)
    icon:setAnchorPoint(anchor)
    icon:setPosition(pos)
    local scale=iconSize/icon:getContentSize().width

    local numLabel=GetTTFLabel("x"..FormatNumber(FormatItem(taskRewardList,nil,true)[1].num),22)
    numLabel:setAnchorPoint(ccp(1,0))
    numLabel:setPosition(icon:getContentSize().width-5, 5)
    numLabel:setScale(1/scale)
    icon:addChild(numLabel,1)
    return icon
end

function acAiyfDialog:showPlayEffect( index,parent )

    local icon1 = tolua.cast(self.rewardIconTb[index][1],"CCSprite")
    local icon2 = tolua.cast(self.rewardIconTb[index][2],"CCSprite")
    local iconSize = 85
    local pos1 = ccp(icon1:getPositionX(),icon1:getPositionY())
    local pos2 = ccp(icon2:getPositionX(),icon2:getPositionY())
    local icon3 = self:createIcon(parent,index,self.curShowOrder[index]+1,ccp(0.5,0.5),pos2)
    icon3:setVisible(false)
    icon3:setScale(1.5)
    self.rewardIconTb[index][2] = icon3


     --遮罩层
    local function stopFunction(  )
        local icon1 = tolua.cast(self.rewardIconTb[index][1],"CCSprite")
        local icon2 = tolua.cast(self.rewardIconTb[index][2],"CCSprite")
        local metalSp = tolua.cast(self.bgLayer:getChildByTag(3),"CCSprite")
        local sp = tolua.cast(self.bgLayer:getChildByTag(4),"CCSprite")
        local last = tolua.cast(self.bgLayer:getChildByTag(5),"CCSprite")
        local metalSp3 = tolua.cast(self.bgLayer:getChildByTag(6),"CCSprite")
        if icon1 then
            icon1:stopAllActions()
        end
        if icon2 then
            icon2:stopAllActions()
        end
        if icon3 then
            icon3:stopAllActions()
        end
        if metalSp then
            metalSp:stopAllActions()
            metalSp:removeFromParentAndCleanup(true)
            metalSp = nil
        end
        if sp then
            sp:stopAllActions()
            sp:removeFromParentAndCleanup(true)
            sp = nil
        end
        if last then
            last:stopAllActions()
            last:removeFromParentAndCleanup(true)
            last = nil
        end
        if metalSp3 then
            metalSp3:stopAllActions()
            metalSp3:removeFromParentAndCleanup(true)
            metalSp3 = nil
        end

        self:updateUI()
        local touchDialogBg = tolua.cast(self.bgLayer:getChildByTag(2),"LuaCCScale9Sprite")
        if touchDialogBg then
            touchDialogBg:removeFromParentAndCleanup(true)
            touchDialogBg = nil
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), stopFunction)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setAnchorPoint(ccp(0,1))
    touchDialogBg:setOpacity(0)
    touchDialogBg:setPosition(ccp(0,G_VisibleSizeHeight))
    self.bgLayer:addChild(touchDialogBg, 6)
    touchDialogBg:setTag(2)


    local metalSp=CCSprite:createWithSpriteFrameName("acAiyf_fade_1.png")
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_ONE
    blendFunc.dst = GL_ONE
    metalSp:setBlendFunc(blendFunc)

    local pzArr=CCArray:create()
    for kk=1,11 do
        local nameStr="acAiyf_fade_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr:addObject(frame)
    end
    
    local animation=CCAnimation:createWithSpriteFrames(pzArr)
    animation:setDelayPerUnit(0.05)
    local animate=CCAnimate:create(animation)
    metalSp:setAnchorPoint(ccp(0.5,0.5))
    metalSp:setPosition(icon1:getParent():convertToWorldSpace(ccp(icon1:getPositionX(), icon1:getPositionY())))
    self.bgLayer:addChild(metalSp,5)
    metalSp:setTag(3)
    metalSp:runAction(animate)

    local function setIconVisible( ... )
        icon1:setVisible(false)
        -- icon1:getParent():setOpacity(0)
    end 
    local function removeFun()
        if icon1 then
            icon1:removeFromParentAndCleanup(true)
            icon1 = nil
        end
        if metalSp then
            metalSp:removeFromParentAndCleanup(true)
            metalSp = nil
        end
        self.rewardIconTb[index][1] = icon2
        self.curShowOrder[index] = self.curShowOrder[index]+1
        local needRecharge = acAiyfVoApi:getNeedRechargeTb(  )
        if self.curShowOrder[index]>#needRecharge  then
            self.curShowOrder[index] = #needRecharge
        end
    end
    local fade1 = CCFadeOut:create(0.1)
    local delay1 = CCDelayTime:create(0.5)
    local func11=CCCallFuncN:create(setIconVisible)
    local func12=CCCallFuncN:create(removeFun)
    local acArr1 = CCArray:create()
    acArr1:addObject(fade1)
    acArr1:addObject(func11)
    acArr1:addObject(delay1)
    acArr1:addObject(func12)
    local seq1 = CCSequence:create(acArr1)
    icon1:runAction(seq1)

    
    local function createIcon3(  )
        -- local icon3 = self:createIcon(parent,index,self.curShowOrder[index]+1,ccp(0.5,0.5),pos2)
        icon3:setVisible(true)
        -- icon3:setScale(1.5)
        -- self.rewardIconTb[index][2] = icon3
        local pos = icon3:getParent():convertToWorldSpace(ccp(icon3:getPositionX(), icon3:getPositionY()))

        local sp=CCSprite:createWithSpriteFrameName("acAiyf_down.png")
        sp:setBlendFunc(blendFunc)
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(pos)
        self.bgLayer:addChild(sp,4)
        sp:setTag(4)
        sp:setScale(6)
        -- local scaleSp = CCScaleTo:create(0.2,0.8)
        local function refresh( ... )
            if sp then
                sp:removeFromParentAndCleanup(true)
                sp = nil
            end
            local touchDialogBg = tolua.cast(self.bgLayer:getChildByTag(2),"LuaCCScale9Sprite")
            if touchDialogBg then
                touchDialogBg:removeFromParentAndCleanup(true)
                touchDialogBg = nil
            end
            self:updateUI()
        end
        -- icon3 = tolua.cast(self.rewardIconTb[index][2],"CCSprite")
        local scale31 = CCScaleTo:create(0.2,0.8)
        local scale32 = CCScaleTo:create(0.1,1)
        local func3=CCCallFuncN:create(refresh)
        local acArr3 = CCArray:create()
        acArr3:addObject(scale31)
        acArr3:addObject(scale32)
        acArr3:addObject(func3)
        local seq3 = CCSequence:create(acArr3)
        sp:runAction(seq3)


        local metalSp3=CCSprite:createWithSpriteFrameName("acAiyf_down_1.png")
        metalSp3:setBlendFunc(blendFunc)

        local pzArr3=CCArray:create()
        for kk=1,14 do
            local nameStr="acAiyf_down_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr3:addObject(frame)
        end

        local function callback3( )
            local last = CCSprite:createWithSpriteFrameName("acAiyf_down_14.png")
            last:setAnchorPoint(ccp(0.5,0.5))
            last:setPosition(pos)
            self.bgLayer:addChild(last,5)
            last:setTag(5)

            local function removeLast( ... )
                if last then
                    last:removeFromParentAndCleanup(true)
                    last = nil
                end
                if metalSp3 then
                    metalSp3:removeFromParentAndCleanup(true)
                    metalSp3 = nil
                end
            end

            local fade5 = CCFadeOut:create(0.2)
            local func5=CCCallFuncN:create(removeLast)
            local acArr4 = CCArray:create()
            acArr4:addObject(fade5)
            acArr4:addObject(func5)
            local seq5 = CCSequence:create(acArr4)
            last:runAction(seq5)
        end
        
        local animation3=CCAnimation:createWithSpriteFrames(pzArr3)
        animation3:setDelayPerUnit(0.07)
        local animate3=CCAnimate:create(animation3)
        local delay3= CCDelayTime:create(0.4)
        local func4=CCCallFuncN:create(callback3)
        local acArrMetalSp = CCArray:create()
        acArrMetalSp:addObject(delay3)
        acArrMetalSp:addObject(animate3)
        acArrMetalSp:addObject(func4)
        local seqMetalSp = CCSequence:create(acArrMetalSp)

        metalSp3:setAnchorPoint(ccp(0.5,0.5))
        metalSp3:setPosition(pos)
        self.bgLayer:addChild(metalSp3,5)
        metalSp3:setTag(6)
        metalSp3:runAction(seqMetalSp)
        
    end
    local delay2= CCDelayTime:create(0.4)
    local moveTo2 = CCMoveTo:create(0.5,pos1)
    local func2=CCCallFuncN:create(createIcon3)
    local acArr2 = CCArray:create()
    acArr2:addObject(delay2)
    acArr2:addObject(moveTo2)
    acArr2:addObject(func2)
    local seq2 = CCSequence:create(acArr2)
    icon2:runAction(seq2)

    
    
end

function acAiyfDialog:updateUI()
    local vo = acAiyfVoApi:getAcVo()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end

    -- if tolua.cast(self.gemsNumLb,"CCLabelTTF") then
    --     self.gemsNumLb:setString(getlocal("ac_aiyf_lb2",{acAiyfVoApi:getGemsNum()}))
    -- end

    -- local per,numLine = acAiyfVoApi:desLbPercent(  )
    -- if self.timerSprite then
    --     self.timerSprite:setPercentage(per)
    -- end
    -- self.curShowOrder = numLine
end

function acAiyfDialog:dispose()
    
end
