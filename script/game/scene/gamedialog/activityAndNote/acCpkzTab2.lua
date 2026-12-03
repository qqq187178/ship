acCpkzTab2={}

acCpkzTab2=commonDialog:new()

function acCpkzTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acCpkzTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end
function acCpkzTab2:updateUI()
    local acVo = acCpkzVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            self:close()
          end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          local recordPoint = self.tv:getRecordPoint()
          self.tv:reloadData()
          self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acCpkzTab2:initTableView()
  local acVo=acCpkzVoApi:getAcVo()

  local addH=5
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acCpkzVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local descStr=getlocal("ac_cpkz_desc2")
    if vo.appear and vo.appear==2 then
        descStr=getlocal("ac_cpkz_desc2_v2")
    end
    
    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80),descStr,25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        tabStr={"\n",getlocal("ac_cpkz_tab2_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)

  local function callBack(...)
    return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,backSprie:getPositionY()-backSprie:getContentSize().height-40),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setAnchorPoint(ccp(0,0))
  self.tv:setPosition(ccp(30,35))
  self.tv:setMaxDisToBottomOrTop(120)
  self.bgLayer:addChild(self.tv)

  local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
  topBg:setTouchPriority(-(self.layerNum-1)*20-4)
  local rect=CCSizeMake(640,130)
  topBg:setContentSize(rect)
  topBg:setOpacity(0)
  topBg:setAnchorPoint(ccp(0,0))
  topBg:setPosition(ccp(0,G_VisibleSizeHeight-300))
  self.bgLayer:addChild(topBg)

end

function acCpkzTab2:eventHandler(handler,fn,idx,cel)
  self.cellHeght = 150
  local acVo=acCpkzVoApi:getAcVo()
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acVo.shopList)
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght-5))
    backSprie:setPosition(ccp((G_VisibleSizeWidth-60)/2,self.cellHeght/2))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)

    local acVo=acCpkzVoApi:getAcVo()
    local cfg=acVo.shopList[idx+1]
    local curCostNum=cfg.price
    local preCostNum=cfg.showValue
    local hasCostNum=playerVoApi:getGems()
    local curBuyNum=0
    local maxBuyNum=cfg.limit
    local award = FormatItem(cfg.reward)[1]
    local nameStr=award.name
    if acVo.buyNumTb and acVo.buyNumTb[idx+1] then
        curBuyNum=acVo.buyNumTb[idx+1]
    end

    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        fontSize = 18
    end
    local nameLb=GetTTFLabelWrap(nameStr,fontSize,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    nameLb:setAnchorPoint(ccp(0,0.5))
    nameLb:setColor(G_ColorGreen)
    nameLb:setPosition(ccp(140,self.cellHeght/2+35-5))
    backSprie:addChild(nameLb)

    local exchangeNum = maxBuyNum-curBuyNum
    if exchangeNum < 0 then
        exchangeNum = 0
    end
    local limitLb=GetTTFLabel(getlocal("ac_cpkz_tab2_lab2",{exchangeNum,maxBuyNum}),fontSize)
    limitLb:setAnchorPoint(ccp(0,0.5))
    limitLb:setPosition(ccp(nameLb:getPositionX(),self.cellHeght/2-35+5))
    backSprie:addChild(limitLb)

    local icon,iconScale
    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    icon,iconScale=G_getItemIcon(award,100,true,self.layerNum,checkTvScroll)
    -- end
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setAnchorPoint(ccp(0,0.5))
    icon:setPosition(30,self.cellHeght*0.5)
    backSprie:addChild(icon)
    local numLb=GetTTFLabel("x"..FormatNumber(award.num),25/iconScale)
    numLb:setAnchorPoint(ccp(1,0))
    numLb:setTag(88)
    numLb:setPosition(icon:getContentSize().width-5,5)
    icon:addChild(numLb)

    -- G_showPropDetail2(award.key,icon,nil,nil,self.layerNum,88)

    local lbSx=G_VisibleSizeWidth-200
    local lbSy=70

    local goldSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldSp:setAnchorPoint(ccp(0,0))
    goldSp:setPosition(ccp(lbSx,lbSy+25))
    backSprie:addChild(goldSp)

    local priceLb=GetTTFLabel(preCostNum,25)
    priceLb:setAnchorPoint(ccp(0,0))
    priceLb:setColor(G_ColorRed)
    priceLb:setPosition(ccp(lbSx+40,lbSy+25))
    backSprie:addChild(priceLb)

    local line = CCSprite:createWithSpriteFrameName("redline.jpg")
    line:setScaleX((priceLb:getContentSize().width+20) / line:getContentSize().width)
    line:setAnchorPoint(ccp(0,0))
    line:setPosition(ccp(priceLb:getPositionX()-10,priceLb:getPositionY()+priceLb:getContentSize().height*0.5-2))
    backSprie:addChild(line,2)

    local goldSp2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldSp2:setAnchorPoint(ccp(0,0))
    goldSp2:setPosition(ccp(lbSx,lbSy))
    backSprie:addChild(goldSp2)

    local priceLb2=GetTTFLabel(curCostNum,25)
    priceLb2:setAnchorPoint(ccp(0,0))
    priceLb2:setPosition(ccp(lbSx+40,lbSy))
    backSprie:addChild(priceLb2)

    if hasCostNum<curCostNum then
      priceLb2:setColor(G_ColorRed)
    else
      priceLb2:setColor(G_ColorYellow)
    end

    local function onClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            PlayEffect(audioCfg.mouseClick)
        end

        local function duihuan(useNum)
          local function realSwitchSubTab(fn,data)
              local ret,sData=base:checkServerData(data)
              if ret==true and sData.data.cpkz then
                  local costNum=curCostNum*useNum
                  local diffGems = playerVoApi:getGems()-costNum
                  playerVoApi:setValue("gems",diffGems)

                  FormatItem2(sData.data.cpkz.reward,true,true)
                  acCpkzVoApi:updata(sData.data.cpkz)
                  self:updateUI()
              end
          end
          socketHelper:cpkz_shop(tag,useNum,realSwitchSubTab)
        end
        local maxNum = math.min(exchangeNum,math.floor(hasCostNum/curCostNum))
        smallDialog:showUsePropsDialog("TankInforPanel.png",CCSizeMake(550,550),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,award.key,duihuan,maxNum,true,"ac_cpkz_tab2_lab1",curCostNum,getlocal("buy"),award)
    end
    local buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onClick,cfg.index,getlocal("buy"),25)
    buyItem:setScale(0.8)
    buyItem:setAnchorPoint(ccp(1,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(G_VisibleSizeWidth-80,10))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyBtn)

    if exchangeNum<1 or hasCostNum<curCostNum then
      buyItem:setEnabled(false)
    else
      buyItem:setEnabled(true)
    end

    cell:addChild(backSprie,1)
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acCpkzTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
