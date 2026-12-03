acjtzksdTab2=commonDialog:new()

function acjtzksdTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acjtzksdTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end
function acjtzksdTab2:updateUI()
    local acVo = acjtzksdVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          local recordPoint = self.tv:getRecordPoint()
          self.tv:reloadData()
          self.tv:recoverToRecordPoint(recordPoint)

          local recordPoint2 = self.tv2:getRecordPoint()
          self.tv2:reloadData()
          self.tv2:recoverToRecordPoint(recordPoint2)

          if playerVoApi:getPlayerAid()==0 then
            self.maskSp:setPosition(20,self.tv2:getPositionY())
            self.maskLb:setString(getlocal("ac_anniversary2_text2_4"))
          elseif acVo.rebate<=0 then
            self.maskSp:setPosition(20,self.tv2:getPositionY())
            self.maskLb:setString(getlocal("ac_jtzksd_lab3",{acVo.shopRecharge[1]}))
          else
            self.maskSp:setPosition(9999,0)
          end

          self.titleLb2:setString(getlocal("ac_jtzksd_lab2",{acVo.rebate}))
        end
    end
end

function acjtzksdTab2:initTableView()
  local acVo=acjtzksdVoApi:getAcVo()

  local titleW = G_VisibleSizeWidth-40
    local titleH = 150
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(50,40,1,1),function () end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titleH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titleH -10))
    backSprie:addChild(timeTime,3)
    local vo = acjtzksdVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titleH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,60),getlocal("ac_jtzksd_tab2_desc"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_jtzksd_tab2_info3"),"\n",getlocal("ac_jtzksd_tab2_info2"),"\n",getlocal("ac_jtzksd_tab2_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titleH - 35))
    backSprie:addChild(menuDesc,1)


  self.tvLen1=SizeOfTable(vo.shopList1)
  self.tvLen2=SizeOfTable(vo.shopList2)
  self.tvW1=180
  self.tvH1=250
  self.tvW2=180
  self.tvH2=250*1.2
  local function callBack(...)
    return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-40,self.tvH1),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setAnchorPoint(ccp(0,0))
  self.tv:setPosition(ccp(20,G_VisibleSizeHeight-320-self.tvH1-G_is5x(50,0)))
  self.bgLayer:addChild(self.tv)

  local titleSp = CCSprite:createWithSpriteFrameName("acjtzksd_bkg2.png")
  titleSp:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-320-self.tvH1-G_is5x(50,0)-G_is5x(50,0)-titleSp:getContentSize().height)
  titleSp:setAnchorPoint(ccp(0.5,0))
  self.bgLayer:addChild(titleSp)

  local titleLb = GetTTFLabel(getlocal("ac_jtzksd_lab2",{vo.rebate}),G_getLS(25,18))
  titleLb:setAnchorPoint(ccp(0.5,0.5))
  titleLb:setPosition(titleSp:getContentSize().width*0.5,titleSp:getContentSize().height*0.5)
  titleSp:addChild(titleLb)
  self.titleLb2=titleLb

  local function callBack2(...)
    return self:eventHandler2(...)
  end
  local hd2= LuaEventHandler:createHandler(callBack2)
  self.tv2=LuaCCTableView:createHorizontalWithEventHandler(hd2,CCSizeMake(G_VisibleSizeWidth-40,self.tvH2),nil)
  self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv2:setAnchorPoint(ccp(0,0))
  self.tv2:setPosition(20,titleSp:getPositionY()-10-self.tvH2)
  self.bgLayer:addChild(self.tv2)

  local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 1, 1),function()end)
  maskSp:setTouchPriority(-(self.layerNum-1)*20-10)
  maskSp:setAnchorPoint(ccp(0,0))
  maskSp:setContentSize(CCSizeMake(600,self.tvH2))
  maskSp:setOpacity(180)
  self.bgLayer:addChild(maskSp,10)
  self.maskSp=maskSp

  local maskLb = GetTTFLabel(getlocal("ac_anniversary2_text2_4"),G_getLS(30,18))
  maskLb:setAnchorPoint(ccp(0.5,0.5))
  maskLb:setColor(G_ColorRed)
  maskLb:setPosition(maskSp:getContentSize().width*0.5,maskSp:getContentSize().height*0.5)
  maskSp:addChild(maskLb)
  self.maskLb=maskLb
end

function acjtzksdTab2:buyHandler(type,costNum,index,rebate)
      local function realSwitchSubTab(fn,data)
          local ret,sData=base:checkServerData(data)
          if ret==true and sData.data.jtzksd then
              playerVoApi:setGems(playerVoApi:getGems()-costNum)

              acjtzksdVoApi:updateData(sData.data.jtzksd)
              FormatItem2(sData.data.jtzksd.r,true,true)
              self:updateUI()
          end
      end

      local function sureFun()
          socketHelper:jtzksd_shop(type,index,rebate,realSwitchSubTab)
          if type==2 then
              G_dadian2("ac_jtzksd_zk"..index,1)
          else
              G_dadian2("ac_jtzksd_yj"..index,1)
          end
      end
      
     smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),getlocal("ac_jhxg_lb4",{costNum}),nil,self.layerNum+1)
end

function acjtzksdTab2:eventHandler(handler,fn,idx,cel)
  local acVo=acjtzksdVoApi:getAcVo()
  if fn=="numberOfCellsInTableView" then
    return self.tvLen1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.tvW1,self.tvH1)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acjtzksdVoApi:getAcVo()
    local cfg=vo.shopList1[idx+1]
    local itemInfo=FormatItem(cfg.r,true,true)[1]
    local canBuyNum=vo.bnum1[idx+1]

    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)
        

        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            self:buyHandler(1,cfg.price,cfg.index,vo.rebate)
        end
    end

    local cardUpbg = "acjtzksd_bkg.png"
    local sellBtn=GetButtonItem(cardUpbg,cardUpbg,cardUpbg,function()end,idx+1)
    local sellMenu=CCMenu:createWithItem(sellBtn)
    sellMenu:setPosition(self.tvW1*0.5,self.tvH1*0.5)
    sellMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    cell:addChild(sellMenu)

    local icon, iconScale = G_getItemIcon(itemInfo, 90, true, self.layerNum+1,nil,nil,nil,nil,nil,true)
    icon:setAnchorPoint(ccp(0.5,1))
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setPosition(self.tvW1*0.5,self.tvH1-15)
    cell:addChild(icon,1)

    local picNumsStr = GetTTFLabel("x"..itemInfo.num,22)
    picNumsStr:setAnchorPoint(ccp(1,0))
    picNumsStr:setPosition(ccp(icon:getPositionX()+40,icon:getPositionY()-40))
    icon:addChild(picNumsStr,2)

    local sy=135
    local lastNumLb = GetTTFLabel(getlocal("ac_allianceshare_lab11",{canBuyNum,cfg.limit}),22)
    lastNumLb:setAnchorPoint(ccp(0.5,0.5))
    lastNumLb:setPosition(self.tvW1*0.5,sy)
    cell:addChild(lastNumLb)
    
    local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon:setScale(0.8)
    goldIcon:setAnchorPoint(ccp(0,0.5))
    goldIcon:setPosition(icon:getPositionX()-50,sy-50)
    cell:addChild(goldIcon,1)

    local costStr = GetTTFLabel(cfg.price,25)
    costStr:setAnchorPoint(ccp(0,0.5))
    costStr:setPosition(goldIcon:getPositionX()+35,goldIcon:getPositionY())
    cell:addChild(costStr,1)
    costStr:setColor(G_ColorGreen)

    local btnItem1=GetButtonItem("acPdd_btn3.png","acPdd_btn4.png","acPdd_btn4.png",touch,idx+1,getlocal("buy"),25)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    -- btnItem1:setScale(0.6)
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-2);
    btn1:setPosition(ccp(self.tvW1*0.5,15))
    cell:addChild(btn1)

    if canBuyNum<1 then
      btnItem1:setEnabled(false)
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

function acjtzksdTab2:eventHandler2(handler,fn,idx,cel)
  local acVo=acjtzksdVoApi:getAcVo()
  if fn=="numberOfCellsInTableView" then
    return self.tvLen2
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.tvW2,self.tvH2)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acjtzksdVoApi:getAcVo()
    local cfg=vo.shopList2[idx+1]
    local itemInfo=FormatItem(cfg.r,true,true)[1]
    local canBuyNum=vo.bnum2[idx+1]
    local zheNum=vo.rebate
    local ix=1
    for k,v in pairs(vo.discount) do
      if zheNum==v then
        ix=k+1
      end
    end
    local curPrice=cfg.value[ix]

    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)
        

        if self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==false then
            self:buyHandler(2,curPrice,idx+1,vo.rebate)
        end
    end

    local cardUpbg = "acjtzksd_bkg.png"
    local sellBtn=GetButtonItem(cardUpbg,cardUpbg,cardUpbg,function()end,idx+1)
    sellBtn:setScaleY(1.2)
    local sellMenu=CCMenu:createWithItem(sellBtn)
    sellMenu:setPosition(self.tvW2*0.5,self.tvH2*0.5)
    sellMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    cell:addChild(sellMenu)

    local icon, iconScale = G_getItemIcon(itemInfo, 100, true, self.layerNum,nil,nil,nil,nil,nil,true)
    icon:setAnchorPoint(ccp(0.5,1))
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setPosition(self.tvW2*0.5,self.tvH2-15)
    cell:addChild(icon,1)

    local picNumsStr = GetTTFLabel("x"..itemInfo.num,22)
    picNumsStr:setAnchorPoint(ccp(1,0))
    picNumsStr:setPosition(ccp(icon:getPositionX()+40,icon:getPositionY()-40))
    icon:addChild(picNumsStr,2)

    local sy=160
    local lastNumLb = GetTTFLabel(getlocal("ac_allianceshare_lab11",{canBuyNum,cfg.limit}),25)
    lastNumLb:setAnchorPoint(ccp(0.5,0.5))
    lastNumLb:setPosition(self.tvW2*0.5,sy+2)
    cell:addChild(lastNumLb)
    
    local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon:setScale(1.2)
    goldIcon:setAnchorPoint(ccp(0,0.5))
    goldIcon:setPosition(icon:getPositionX()-50,sy-55)
    cell:addChild(goldIcon,1)

    local costStr = GetTTFLabel(cfg.price,25)
    costStr:setAnchorPoint(ccp(0,0.5))
    costStr:setPosition(goldIcon:getPositionX()+35,goldIcon:getPositionY()+15)
    cell:addChild(costStr,1)
    costStr:setColor(G_ColorRed)

    local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
    rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
    rline:setPosition(ccp(costStr:getPositionX(),costStr:getPositionY()))
    rline:setAnchorPoint(ccp(0,0.5))
    cell:addChild(rline)

    local costStr2 = GetTTFLabel(curPrice,22)
    costStr2:setAnchorPoint(ccp(0,0.5))
    costStr2:setPosition(goldIcon:getPositionX()+35,goldIcon:getPositionY()-10)
    cell:addChild(costStr2,1)
    costStr2:setColor(G_ColorGreen)

    local btnItem1=GetButtonItem("acPdd_btn1.png","acPdd_btn2.png","acPdd_btn2.png",touch,idx+1,getlocal("buy"),25)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    -- btnItem1:setScale(0.8)
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-2);
    btn1:setPosition(ccp(self.tvW2*0.5,15))
    cell:addChild(btn1)

    if canBuyNum<1 then
      btnItem1:setEnabled(false)
    end

    local sellIcon = CCSprite:createWithSpriteFrameName("ac_double112018_zhe.png")
    sellIcon:setPosition(5,self.tvH2-5)
    sellIcon:ignoreAnchorPointForPosition(false)
    sellIcon:setAnchorPoint(ccp(0,1))
    cell:addChild(sellIcon,10)

    local saleNumStr = GetTTFLabel("-"..zheNum.."%",25)
    saleNumStr:setAnchorPoint(ccp(0.5,0.5))
    saleNumStr:setPosition(sellIcon:getContentSize().width-50,sellIcon:getContentSize().height-25)
    saleNumStr:setRotation(-45)
    sellIcon:addChild(saleNumStr)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acjtzksdTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
