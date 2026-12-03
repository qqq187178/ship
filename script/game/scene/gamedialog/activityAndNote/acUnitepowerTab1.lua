acUnitepowerTab1 ={}
function acUnitepowerTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acUnitepowerTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acUnitepowerTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acUnitepowerTab1:initTableView()
    self:initTitle()
end

function acUnitepowerTab1:initTitle()
    local vo = acUnitepowerVoApi:getAcVo()

    local bannerBkg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), "ac_unitepower_tab1.png", {anchorCcp=ccp(0.5,1),childNum=0})
    local bw = G_getW(bannerBkg)
    local bh = G_getH(bannerBkg)

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.st, vo.acEt, ccp(G_SW/2, G_SH - 160), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb1:setColor(G_ColorBlue)
    timeLb2:setColor(G_attributeColor)

    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 3, "ac_unitepower_tab1_info",{touchNum=9, scale=1})

    local item=FormatItem({unitepower={{unitepower_a1=1, index=1},{unitepower_a2=1, index=2}}}, nil, true)
    local iconBkg_down = G_addSp(bannerBkg, ccp(bw-10, 10), "ac_jtzg_item_bkg.png", {anchorCcp=ccp(1,0)})
    local iconSp = G_addItem(iconBkg_down, self.layerNum, ccp(5, G_getH(iconBkg_down)*0.5), 40, item[1], {isNoBg=true,isShowNum=false,anchorCcp=ccp(0, 0.5)})
    self.leftLb = G_addLb(iconBkg_down, ccp(55, G_getH(iconBkg_down)*0.5), vo.jf_zj, 20, {anchorCcp=ccp(0,0.5)})

    local iconBkg_up = G_addSp(bannerBkg, ccp(bw-10, 50), "ac_jtzg_item_bkg.png", {anchorCcp=ccp(1,0)})
    local iconSp = G_addItem(iconBkg_up, self.layerNum, ccp(5, G_getH(iconBkg_up)*0.5), 40, item[2], {isNoBg=true,isShowNum=false,anchorCcp=ccp(0, 0.5)})
    self.rightLb = G_addLb(iconBkg_up, ccp(55, G_getH(iconBkg_up)*0.5), vo.jf_jt, 20, {anchorCcp=ccp(0,0.5)})

    self.cellLen=SizeOfTable(vo.taskList)
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_SH-420),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:updateUI()
end

function acUnitepowerTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,150)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local cH=145
    local bkg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_bbw_rank_bkg4.png",CCRect(10, 10, 1, 1),function () end)
    bkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,cH))
    bkg:setPosition(ccp(10,0))
    bkg:setAnchorPoint(ccp(0,0))
    bkg:setTouchPriority(-(self.layerNum-1)*20-1)
    cell:addChild(bkg)

    local cmSize=G_getLS(25,20)
    local vo=acUnitepowerVoApi:getAcVo()
    local cfg=vo.taskList[idx+1]
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height

    local curProNum=vo.task[idx+1][1]
    local maxProNum=cfg.num
    local curLimitNum=vo.task[idx+1][2]
    local maxLimitNum=cfg.limit
    local canDrawNum=math.min(math.floor(curProNum/maxProNum), maxLimitNum)-curLimitNum
    local showCurPorNum=curProNum-curLimitNum*maxProNum
    if curLimitNum>=maxLimitNum then
        showCurPorNum=maxProNum
        curLimitNum=maxLimitNum
    end

    local parm={showCurPorNum,maxProNum}
    if idx==2 then
        parm={FormatNumber(showCurPorNum),FormatNumber(maxProNum)}
    end

    local titleBkg = LuaCCSprite:createWithSpriteFrameName("ac_jtzg_title_bkg2.png",function()end)
    titleBkg:setAnchorPoint(ccp(0,1))
    titleBkg:setPosition(5,bkg:getContentSize().height-5)
    bkg:addChild(titleBkg)

    -- local titleLb=GetTTFLabelWrap(getlocal("ac_unitepower_task_"..cfg.type,parm),G_getLS(22,16),CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    -- titleLb:setPosition(ccp(20,bkgH-30))
    -- titleLb:setAnchorPoint(ccp(0,0.5))
    -- titleLb:setColor(ccc3(101,227,254))
    -- bkg:addChild(titleLb)

    local titleLb = GetTTFLabel(getlocal("ac_unitepower_task_"..cfg.type,parm),G_getLS(20,18))
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(ccp(5, titleBkg:getContentSize().height*0.5+3))
    titleBkg:addChild(titleLb)

    local getLb=GetTTFLabel(getlocal("ac_oneshot_lb1",{curLimitNum,maxLimitNum}),G_getLS(20,16))
    getLb:setAnchorPoint(ccp(0.5,0))
    getLb:setPosition(bkg:getContentSize().width-100,bkgH*0.5+10)
    bkg:addChild(getLb)

    local function drawHandler()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.unitepower then
                acUnitepowerVoApi:updata(sData.data.unitepower) 
                FormatItem2(sData.data.unitepower.reward,true,true)
                self:updateUI()
            end
        end
        self:daDian(cfg.index)
        socketHelper:unitepower_treward(cfg.index,realSwitchSubTab)
    end

    local function gotoFun()
        if idx==0 then
            G_goToDialog("ad",self.layerNum,true)
        elseif idx==3 then
            G_goAllianceFunctionDialog("alliance_help",self.layerNum)
        elseif idx==2 or idx==1 then
            G_goToDialog("pp",self.layerNum,true)
        else
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end
    end

    local buyItem2
    if canDrawNum>0 and curLimitNum<maxLimitNum then
        buyItem2=GetButtonItem("newUI_btn3.png","newUI_btn3.png","newUI_btn3.png",drawHandler,1,getlocal("ac_allianceshare_lab4",{canDrawNum}),25)
    else
        buyItem2=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",gotoFun,1,getlocal("ac_lighttower_tab1_btn2"),25)
    end
    -- buyItem2:setScale(0.85)
    buyItem2:setAnchorPoint(ccp(0.5,0))
    local buyBtn2 = CCMenu:createWithItem(buyItem2)
    buyBtn2:setPosition(ccp(getLb:getPositionX(),20))
    buyBtn2:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg:addChild(buyBtn2)

    if curLimitNum>=maxLimitNum then
        getLb:setColor(G_ColorRed)
        buyItem2:setEnabled(false)
    end

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    local rd=cfg.reward
    for k2,v2 in pairs(FormatItem(rd,true,true)) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v2,80,true,self.layerNum,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0))
      icon:setPosition(20+(k2-1)*90,10)
      bkg:addChild(icon)
      local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setScale(1/iconScale)
      numLb:setPosition(icon:getContentSize().width-5,0)
      icon:addChild(numLb)
      if v2.type=="p" then
        G_showPropDetail2(v2.key,icon,nil,nil,self.layerNum, nil, 0)
      end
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

function acUnitepowerTab1:updateUI()
    local vo = acUnitepowerVoApi:getAcVo()
    self.leftLb:setString(vo.jf_zj or 0)
    self.rightLb:setString(vo.jf_jt or 0)

    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acUnitepowerTab1:daDian(type)
    -- 完成任务1-5。（ac_tuanjiezhili_1~5）
    local events={}
    events["ac_tuanjiezhili_"..type]={type=1,value=1}
    statisticsHelper:behaviorEvents(events)
end


