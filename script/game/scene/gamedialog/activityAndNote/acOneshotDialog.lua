acOneshotDialog=commonDialog:new()

function acOneshotDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acOneshotDialog:showDialog(layerNum)
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.oneshot then
            acOneshotVoApi:updata(sData.data.oneshot)
            if sData.data.activeCfg then
                acOneshotVoApi:updata(sData.data.activeCfg)
            end
            self.isToday=acOneshotVoApi:isToday()

            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/taskTab3Img.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acSjb.plist")
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

            local openDialog=acOneshotDialog:new()
            local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("activity_oneshot_title"),true,layerNum);
            -- local vd=openDialog:initTableView(layerNum)
            sceneGame:addChild(vd,layerNum)
        end
    end

    socketHelper:oneshot_refresh(realSwitchSubTab)
end

function acOneshotDialog:show()
    local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    local function callBack()
        base:cancleWait()

        -- show的动画完成后，需要执行的代码
        if self and self.showCompleted then
            self:showCompleted()
        end
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)
    local callFunc=CCCallFunc:create(callBack)
    local acArr = CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function acOneshotDialog:initTableView()

    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-2)
    blackBkg:setAnchorPoint(ccp(0,0))
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setOpacity(220)
    blackBkg:setPosition(ccp(0,0))
    self.bgLayer:addChild(blackBkg)

    local bkg = CCSprite:createWithSpriteFrameName("acSjb_bg.png")
    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    self.bgLayer:addChild(bkg)

    self.bkgW=bkg:getContentSize().width
    self.bkgH=bkg:getContentSize().height

    -- local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("aconeshot_bkg.png",CCRect(309,81,1,1),function () end)
    -- bkg:setContentSize(CCSizeMake(self.bkgW, self.bkgH))
    -- bkg:setAnchorPoint(ccp(0.5,0.5))
    -- bkg:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight*0.5))
    -- self.bgLayer:addChild(bkg)
    self.bkg=bkg

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.bgLayer:setOpacity(0)
    self.closeBtn:setOpacity(0)
    self.titleLabel:setString("")

    local tlb = GetTTFLabel(getlocal("activity_oneshot_title"),G_getLS(G_mainTitleSize,20))
    tlb:setAnchorPoint(ccp(0.5,1))
    tlb:setPosition(ccp(self.bkgW*0.5,self.bkgH-15))
    self.bkg:addChild(tlb)

    local function cfun()
        self:close()
    end
    local cBtnItem=GetButtonItem("acSjb_exit.png","acSjb_exit.png","acSjb_exit.png",cfun)
    cBtnItem:setAnchorPoint(ccp(1,1))
    local cBtn = CCMenu:createWithItem(cBtnItem)
    cBtn:setPosition(self.bkgW+20,self.bkgH+10)
    cBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg:addChild(cBtn,2)

    local logoSp = CCSprite:createWithSpriteFrameName("acSjb_logo.png")
    logoSp:setAnchorPoint(ccp(0,1))
    logoSp:setPosition(ccp(-20, self.bkgH+60))
    bkg:addChild(logoSp,10)

    self:initTitle()

    return self.bgLayer
end

function acOneshotDialog:initTitle()
    local backSprie = CCSprite:createWithSpriteFrameName("acSjb_up_bg.jpg")
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setPosition(ccp(5, self.bkgH-60))
    self.bkg:addChild(backSprie,2)

    local titleW = backSprie:getContentSize().width-20
    local titileH = backSprie:getContentSize().height

    -- local lineSp=CCSprite:createWithSpriteFrameName("aconeshot_line.png")
    -- lineSp:setScale(self.bkgW/lineSp:getContentSize().width)
    -- lineSp:setPosition(ccp(self.bkgW/2,backSprie:getPositionY()-backSprie:getContentSize().height-5))
    -- self.bkg:addChild(lineSp)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    -- timeTime:setColor(ccc3(243,209,92))
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acOneshotVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.et)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      -- timeLb:setColor(ccc3(243,209,92))
    end

    local desLabel,llb = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal("ac_oneshot_desc"),G_getLS(25,20),kCCTextAlignmentLeft)
    llb:setColor(ccc3(254,246,206))
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_oneshot_info2"),"\n",getlocal("ac_oneshot_info1"),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("acSjb_info.png","acSjb_info_down.png","acSjb_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)

    self.cellH=160
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bkgW,backSprie:getPositionY()-backSprie:getContentSize().height-25),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,15))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bkg:addChild(self.tv)
end

function acOneshotDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 4
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(self.bkgW,self.cellH)
    if idx==3 then
        tmpSize = CCSizeMake(self.bkgW,self.cellH)
    end
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acOneshotVoApi:getAcVo()
    local curDay=vo.curDay
    local getNumLimitTb={10,11,12,13}
    local iconStrTb={"taskTab3_fb.png","taskTab3_zbts.png","taskTab3_cjzb.png","acSjb_box.png"}
    local curNum=vo.task[idx+1]
    local maxNumTb={vo.numLimit1,vo.numLimit2,vo.numLimit3,vo.giftLimit}
    
    local mTb=maxNumTb[idx+1]
    local maxNum=mTb[vo.curDay] or mTb[#mTb]

    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10,10,1,1),function () end)
    bkg:setContentSize(CCSizeMake(self.bkgW, self.cellH-10))
    bkg:setOpacity(0)
    bkg:setAnchorPoint(ccp(0.5,0))
    bkg:setPosition(ccp(self.bkgW*0.5,5))
    cell:addChild(bkg)

    local bkg2=LuaCCScale9Sprite:createWithSpriteFrameName("acSjb_list_bg.png",CCRect(10,10,1,1),function () end)
    bkg2:setContentSize(CCSizeMake(self.bkgW-20, self.cellH-10))
    bkg2:setAnchorPoint(ccp(0.5,0))
    bkg2:setPosition(ccp(self.bkgW*0.5,5))
    bkg:addChild(bkg2)

    local function touch( ... )
        if idx>2 then
            G_showReward(vo.gift,self.layerNum+1,CCSizeMake(600,700),true,getlocal("ac_oneshot_lb2"),"")
        end
    end
    local iconSp = LuaCCSprite:createWithSpriteFrameName(iconStrTb[idx+1],touch)
    iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
    iconSp:setAnchorPoint(ccp(0,0.5))
    iconSp:setPosition(ccp(20,self.cellH*0.5-5))
    bkg:addChild(iconSp,2)

    if idx>2 then
        iconSp:setPosition(ccp(25,self.cellH*0.5-5))
        local iconSp = LuaCCSprite:createWithSpriteFrameName("Icon_BG.png",function()end)
        -- iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
        iconSp:setScale(1.2)
        iconSp:setAnchorPoint(ccp(0,0.5))
        iconSp:setPosition(ccp(20,self.cellH*0.5-5))
        bkg:addChild(iconSp)
    end

    local itemName=FormatItem(vo.candyGet)[1].name
    local parmTb={vo.consumeNum,maxNum}
    if idx<3 then
        parmTb={itemName}
    end
    local titleLb=GetTTFLabelWrap(getlocal("ac_oneshot_task"..(idx+1),parmTb),G_getLS(22,16),CCSizeMake(280,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(ccp(135,self.cellH*0.5))
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setColor(ccc3(101,227,254))
    bkg:addChild(titleLb)
    if idx==3 then
        curNum=vo.dg
        bkg:setContentSize(CCSizeMake(self.bkgW, self.cellH-10+20))
        bkg2:setContentSize(CCSizeMake(self.bkgW-20, self.cellH-10))
        titleLb:setPosition(ccp(135,self.cellH*0.6))

        local curPro=vo.ch%vo.consumeNum
        local maxPro=vo.consumeNum
        local percentStr=curPro.."/"..maxPro
        local per=(curPro/maxPro)*100

        AddProgramTimer(bkg,ccp(280,35),11,12,percentStr,"player_barBgGreen.png","player_barGreen.png",13,1,1)
        local timerSpriteLv=tolua.cast(bkg:getChildByTag(11),"CCProgressTimer")
        progressLb=tolua.cast(timerSpriteLv:getChildByTag(12),"CCLabelTTF")
        local loadingBarBg = tolua.cast(bkg:getChildByTag(13),"CCSprite")
        timerSpriteLv:setPercentage(per)
    end

    local getLb=GetTTFLabel(getlocal("ac_oneshot_lb1",{curNum,maxNum}),G_getLS(20,16))
    getLb:setAnchorPoint(ccp(0.5,0))
    getLb:setPosition(bkg:getContentSize().width-100,self.cellH*0.5+10)
    bkg:addChild(getLb)
    if curNum>=maxNum then
        getLb:setColor(G_ColorRed)
    end

    local drawNum=math.min(math.floor(vo.ch/vo.consumeNum),maxNum)-vo.dg
    local drawLb2=GetTTFLabel(getlocal("ac_redbagback_lb5",{drawNum}),20)
    drawLb2:setAnchorPoint(ccp(0.5,0))
    drawLb2:setPosition(bkg:getContentSize().width-100,self.cellH*0.5+10)
    bkg:addChild(drawLb2)

    local function drawHandler()
        local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.oneshot then
            acOneshotVoApi:updata(sData.data.oneshot) 
            FormatItem2(sData.data.oneshot.reward,true,true)
            self:update()
            self:daDian(1,drawNum)
        end
    end
    socketHelper:oneshot_gift(drawNum,curDay,realSwitchSubTab)
    end

    local function gotoFun()
        G_goToDialog("pp",self.layerNum,true)
    end

    local buyItem2
    if idx>2 then
        buyItem2=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",drawHandler,1,getlocal("superEquipLimit_tab1_drawBtn"),25)
        if drawNum<1 then
            drawLb2:setString("")
            buyItem2:setEnabled(false)
        else
            getLb:setPosition(bkg:getContentSize().width-100,self.cellH*0.5+40)
        end
    else
        drawLb2:setString("")
        buyItem2=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",gotoFun,1,getlocal("ac_lighttower_tab1_btn2"),25)
    end
    buyItem2:setScale(0.85)
    buyItem2:setAnchorPoint(ccp(0.5,1))
    local buyBtn2 = CCMenu:createWithItem(buyItem2)
    buyBtn2:setPosition(ccp(drawLb2:getPositionX(),drawLb2:getPositionY()))
    buyBtn2:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg:addChild(buyBtn2)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acOneshotDialog:update()
    if self.tv then
        self.tv:reloadData()
    end
end

function acOneshotDialog:refreshUI()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.oneshot then
            acOneshotVoApi:updata(sData.data.oneshot) 
            if sData.data.activeCfg then
                acOneshotVoApi:updata(sData.data.activeCfg)
            end
            self:update()
        end
    end
    socketHelper:oneshot_refresh(realSwitchSubTab)
end

function acOneshotDialog:tick()
    local vo=acOneshotVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    else
        if self.isToday~=acOneshotVoApi:isToday() then
            self.isToday=acOneshotVoApi:isToday()
            self:refreshUI()
        end
    end
end

function acOneshotDialog:daDian(type,num)
    -- 礼包的领取数量。（ac_yiqiuchengming_1）
    -- 将领试炼获得的足球数（ac_yiqiuchengming_2）
    local events={}
    if type==1 then
        events={ac_yiqiuchengming_1={type=2,value=num}}
    elseif type==2 then
        events={ac_yiqiuchengming_2={type=2,value=num}}
    end
    statisticsHelper:behaviorEvents(events)
end

function acOneshotDialog:dispose()
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acTopBkg.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/taskTab3Img.plist")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end





