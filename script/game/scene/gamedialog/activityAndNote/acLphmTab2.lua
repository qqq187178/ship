acLphmTab2 ={}
function acLphmTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;

end

function acLphmTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acLphmTab2:updateUI()
    local acVo = acLphmVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        else
            if self.tv then
              local recordPoint=self.tv:getRecordPoint()
              self.tv:reloadData()
              self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acLphmTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acLphmTab2:initTableView()
    self:initTitle()

    self.tvH=G_VisibleSizeHeight-320-25
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,self.tvH),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,25))
    self.bgLayer:addChild(self.tv)

    if playerVoApi:getPlayerAid()==0 then
        local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 1, 1),function()end)
        maskSp:setTouchPriority(-(self.layerNum-1)*20-10)
        maskSp:setAnchorPoint(ccp(0,0))
        maskSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-160))
        maskSp:setOpacity(180)
        self.bgLayer:addChild(maskSp,10)

        local maskLb = GetTTFLabel(getlocal("ac_anniversary2_text2_4"),G_getLS(30,18))
        maskLb:setAnchorPoint(ccp(0.5,0.5))
        maskLb:setColor(G_ColorRed)
        maskLb:setPosition(maskSp:getContentSize().width*0.5,maskSp:getContentSize().height*0.5)
        maskSp:addChild(maskLb)
    end

    self:updateUI()
end

function acLphmTab2:initTitle()
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(46, 39, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acLphmVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal("ac_lphm_tab2_desc"),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr = {"\n",getlocal("ac_lphm_tab2_info4"),getlocal("ac_lphm_tab2_info3"),getlocal("ac_lphm_tab2_info2"),getlocal("ac_lphm_tab2_info1"),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)
end

function acLphmTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,self.tvH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acLphmVoApi:getAcVo()
    local titleLb=GetTTFLabel(getlocal("ac_lphm_lab2"),G_getLS(22,18))
    titleLb:setAnchorPoint(ccp(0,1))
    titleLb:setPosition(30,self.tvH)
    cell:addChild(titleLb)

    local titleLb2=GetTTFLabel(vo.sscore,22)
    titleLb2:setAnchorPoint(ccp(0,1))
    titleLb2:setPosition(titleLb:getPositionX()+titleLb:getContentSize().width+5,titleLb:getPositionY())
    titleLb2:setColor(G_ColorYellow)
    cell:addChild(titleLb2)

    local posTb1={ccp(120,580),ccp(320,580),ccp(520,580),ccp(120,250),ccp(320,250),ccp(520,250)}
    local posTb2={ccp(120,450),ccp(320,450),ccp(520,450),ccp(120,200),ccp(320,200),ccp(520,200)}
    local posTb=G_is5x(posTb1,posTb2)

    for i=1,6 do
        self:initCell(cell,i,posTb[i])
    end

    local function onClick1(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                local log=sData.data.report
                if log==nil or log[1]==nil then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_lphm_lab12"),30)
                    do return end
                end
                self:showLog(log)
            end
        end
        socketHelper:lphm_getdetails(realSwitchSubTab)
    end
    local buyItem1 = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",onClick1,1,getlocal("ac_lphm_lab3"),25)
    -- buyItem1:setScale(0.8)
    local buyBtn1 = CCMenu:createWithItem(buyItem1)
    buyBtn1:setAnchorPoint(ccp(0.5,0))
    buyBtn1:setPosition(G_VisibleSizeWidth*0.25,35)
    buyBtn1:setTouchPriority(-(self.layerNum-1)*20-2)
    cell:addChild(buyBtn1)

    local function onClick2(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.lphm then
                G_dadian2("ac_lphm_ywd",1)
                acLphmVoApi:updata(sData.data.lphm)
                FormatItem2(sData.data.lphm.reward,true,true)
                self:updateUI()
            end
        end
        socketHelper:lphm_areward(realSwitchSubTab)
    end
    local buyItem2 = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",onClick2,1,getlocal("ac_lphm_lab4"),25)
    -- buyItem2:setScale(0.8)
    local buyBtn2 = CCMenu:createWithItem(buyItem2)
    buyBtn2:setAnchorPoint(ccp(0.5,0))
    buyBtn2:setPosition(G_VisibleSizeWidth*0.75,35)
    buyBtn2:setTouchPriority(-(self.layerNum-1)*20-2)
    cell:addChild(buyBtn2)

    if vo.xyd<1 then
        buyItem2:setEnabled(false)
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

function acLphmTab2:initCell(cell,isx,pos)
    local bkgW=200
    local bkgH=G_is5x(280,250)
    local bkg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(20, 20, 10, 10),function () end)
    bkg:setContentSize(CCSizeMake(bkgW,bkgH))
    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setPosition(pos)
    cell:addChild(bkg)

    local vo=acLphmVoApi:getAcVo()
    local cfg=vo.shopList[isx]
    local info=vo.shop[isx]
    local rd=FormatItem(cfg.r)[1]
    local iconW=G_is5x(100,80)
    local icon,iconScale=G_getItemIcon(rd,iconW,true,self.layerNum)
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setAnchorPoint(ccp(0.5,1))
    icon:setPosition(bkgW*0.5,bkgH-G_is5x(20,5))
    bkg:addChild(icon)
    local numLb=GetTTFLabel("x"..FormatNumber(rd.num),22/iconScale)
    numLb:setAnchorPoint(ccp(1,0))
    numLb:setPosition(icon:getContentSize().width-5,5)
    icon:addChild(numLb)

    local lastLb = GetTTFLabel(getlocal("ac_allianceshare_lab11",{cfg.limit-info[2],cfg.limit}),22)
    lastLb:setAnchorPoint(ccp(0.5,0.5))
    lastLb:setPosition(bkgW*0.5,icon:getPositionY()-iconW-10)
    bkg:addChild(lastLb)

    local tlab = GetTTFLabelWrap(getlocal("ac_lphm_lab2"),G_getLS(22,16),CCSizeMake(bkgW-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    tlab:setAnchorPoint(ccp(0.5,0.5))
    tlab:setPosition(bkgW*0.5,icon:getPositionY()-iconW-40)
    bkg:addChild(tlab)

    local proNum=info[1]/cfg.scoreNeed*100
    AddProgramTimer(bkg,ccp(bkgW*0.5,tlab:getPositionY()-33), 101, 102, info[1].."/"..cfg.scoreNeed, "AllBarBg.png","AllXpBar.png", 103)
    local timerSprite = tolua.cast(bkg:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(bkg:getChildByTag(103), "CCProgressTimer")
    timerSprite:setPercentage(proNum)
    timerSprite:setScale(0.5)
    timerSpriteBg:setScale(0.5)
    timerLabel:setScale(2)

    local function onClick(tag,object,xx)
        self:showJF(isx)
    end
    local buyItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",onClick,2,getlocal("ac_lphm_lab1"),25)
    buyItem:setScale(0.8)
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(bkgW*0.5,40)
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg:addChild(buyBtn)

    if cfg.limit<=info[2] then
        buyItem:setEnabled(false)
    end
end

function acLphmTab2:showJF(isx)
    if self.jfPanel then
        self.jfPanel:removeFromParentAndCleanup(true)
        self.jfPanel=nil
    end

    local vo=acLphmVoApi:getAcVo()
    local hasNum=vo.sscore
    local tanNum=(vo.shop and vo.shop[isx]) and vo.shop[isx][1] or 0
    local lastNum=vo.shopList[isx].scoreNeed-tanNum
    self.maxNum=math.min(lastNum,hasNum)
    self.curBuyNum=1

    local function closeFun1()
        self.jfPanel:setPosition(9999,0)
    end

    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),closeFun1)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-20)
    blackBkg:setAnchorPoint(ccp(0,0))
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setOpacity(220)
    blackBkg:setPosition(ccp(0,0))
    self.bgLayer:addChild(blackBkg,20)
    self.jfPanel=blackBkg

    local bw=600
    local bh=300
    local bkg1 = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20, 20, 2, 2),function()end)
    bkg1:setContentSize(CCSizeMake(bw,bh))
    bkg1:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5)
    bkg1:setAnchorPoint(ccp(0.5,0.5))
    bkg1:setTouchPriority(-(self.layerNum-1)*20-21)
    self.jfPanel:addChild(bkg1,21)

    local proLb = GetTTFLabel("",22)
    proLb:setAnchorPoint(ccp(0.5,0.5))
    proLb:setPosition(bw*0.5,150)
    bkg1:addChild(proLb)
    self.buyLb1=proLb

    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if self and self.buyLb1 then
            self.curBuyNum=count
            self.buyLb1:setString( getlocal("ac_lphm_lab5",{count,self.maxNum}) )
        end
    end

    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-22);
    slider:setIsSallow(true);
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(1);
    slider:setMaximumValue(self.maxNum);
    slider:setValue(self.maxNum);
    slider:setPosition(ccp(bw*0.5,200))
    bkg1:addChild(slider,2)
    self.slider=slider

    local function touchAdd()
        slider:setValue(slider:getValue()+1);
    end
      
    local function touchMinus()
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1);
        end
    end
      
    local dx=slider:getPositionX()
    local dy=slider:getPositionY()
    local dw=slider:getContentSize().width
    local dh=slider:getContentSize().height
    
    local minusSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png",touchMinus)
    minusSp:setPosition(dx-dw*0.5-5,dy)
    minusSp:setAnchorPoint(ccp(1,0.5))
    bkg1:addChild(minusSp)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
    addSp:setPosition(ccp(dx+dw*0.5+5,dy))
    addSp:setAnchorPoint(ccp(0,0.5))
    bkg1:addChild(addSp)
    addSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local closeBtn1=GetButtonItem("acSjb_exit.png","acSjb_exit.png","acSjb_exit.png",closeFun1,2)
    closeBtn1:setAnchorPoint(ccp(1,1))
    local closeMenu1=CCMenu:createWithItem(closeBtn1);
    closeMenu1:setTouchPriority(-(self.layerNum-1)*20-22);
    closeMenu1:setPosition(ccp(bw,bh))
    bkg1:addChild(closeMenu1)

    local function sureFun()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.lphm then
                if lastNum and self.curBuyNum>=lastNum then
                    G_dadian2("ac_lphm_dj_"..isx,1)
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_lphm_lab13"),30)
                acLphmVoApi:updata(sData.data.lphm)
                self:updateUI()
                closeFun1()
            end
        end
        socketHelper:lphm_inputscore(isx,self.curBuyNum,realSwitchSubTab)
    end
    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sureFun,isx,getlocal("ac_lphm_lab1"),25)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-22);
    btn2:setPosition(ccp(bw*0.5,20))
    bkg1:addChild(btn2)

    if self.maxNum<1 then
        btnItem2:setEnabled(false)
    end
end

function acLphmTab2:showLog(info)

    if self.logPanel then
        self.logPanel:removeFromParentAndCleanup(true)
        self.logPanel=nil
        return
    end

    local vo=acLphmVoApi:getAcVo()
    self.tvLen2=#info
    self.info2=info

    local function closeFun1()
        self.logPanel:setPosition(9999,0)
    end

    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),closeFun1)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-20)
    blackBkg:setAnchorPoint(ccp(0,0))
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setOpacity(220)
    blackBkg:setPosition(ccp(0,0))
    self.bgLayer:addChild(blackBkg,20)
    self.logPanel=blackBkg

    local bw=600
    local bh=500
    local bkg1 = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20, 20, 2, 2),function()end)
    bkg1:setContentSize(CCSizeMake(bw,bh))
    bkg1:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5)
    bkg1:setAnchorPoint(ccp(0.5,0.5))
    bkg1:setTouchPriority(-(self.layerNum-1)*20-21)
    self.logPanel:addChild(bkg1,21)

    local titleLb = GetTTFLabel(getlocal("ac_lphm_lab6"),G_getLS(22,18))
    titleLb:setAnchorPoint(ccp(0.5,1))
    titleLb:setPosition(bw*0.5,bh-10)
    bkg1:addChild(titleLb)

    local closeBtn1=GetButtonItem("acSjb_exit.png","acSjb_exit.png","acSjb_exit.png",closeFun1,2)
    closeBtn1:setAnchorPoint(ccp(1,1))
    local closeMenu1=CCMenu:createWithItem(closeBtn1);
    closeMenu1:setTouchPriority(-(self.layerNum-1)*20-22);
    closeMenu1:setPosition(ccp(bw,bh))
    bkg1:addChild(closeMenu1)

    -- local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",closeFun1,2,getlocal("confirm"),25)
    -- btnItem2:setAnchorPoint(ccp(0.5,0))
    -- local btn2=CCMenu:createWithItem(btnItem2);
    -- btn2:setTouchPriority(-(self.layerNum-1)*20-22);
    -- btn2:setPosition(ccp(bw*0.5,20))
    -- bkg1:addChild(btn2)

    self.tvH2=bh-100
    local function callBack2(...)
      return self:eventHandler2(...)
    end
    local hd2= LuaEventHandler:createHandler(callBack2)
    self.tv2=LuaCCTableView:createWithEventHandler(hd2,CCSizeMake(bw,self.tvH2),nil)
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-30)
    self.tv2:setMaxDisToBottomOrTop(80)
    self.tv2:setAnchorPoint(ccp(0,0))
    self.tv2:setPosition(ccp(0,10))
    bkg1:addChild(self.tv2)
end

function acLphmTab2:eventHandler2(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.tvLen2+1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(600,G_getLS(35,50))
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    if idx==0 then
        local nameLb=GetTTFLabel(getlocal("ac_lphm_lab7"),G_getLS(22,18))
        nameLb:setAnchorPoint(ccp(0.5,0))
        nameLb:setPosition(100,5)
        cell:addChild(nameLb)

        local juanLb=GetTTFLabel(getlocal("ac_lphm_lab8"),G_getLS(22,18))
        juanLb:setAnchorPoint(ccp(0.5,0))
        juanLb:setPosition(300,5)
        cell:addChild(juanLb)

        local timeLb=GetTTFLabel(getlocal("ac_lphm_lab9"),G_getLS(22,18))
        timeLb:setAnchorPoint(ccp(0.5,0))
        timeLb:setPosition(500,5)
        cell:addChild(timeLb)
    else
        local info=self.info2[idx]
        local nameLb=GetTTFLabel(info[2],G_getLS(22,16))
        nameLb:setAnchorPoint(ccp(0.5,0))
        nameLb:setPosition(100,5)
        cell:addChild(nameLb)

        local vo=acLphmVoApi:getAcVo()
        local cfg=vo.shopList[info[3]]
        local rd=FormatItem(cfg.r)[1]

        local juanLb=GetTTFLabelWrap(rd.name,G_getLS(22,16),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        juanLb:setAnchorPoint(ccp(0.5,0))
        juanLb:setPosition(300,5)
        cell:addChild(juanLb)

        local timeStr=G_getDataTimeStr(info[1])
        local timeLb=GetTTFLabel(timeStr,G_getLS(22,18))
        timeLb:setAnchorPoint(ccp(0.5,0))
        timeLb:setPosition(500,5)
        cell:addChild(timeLb)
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




