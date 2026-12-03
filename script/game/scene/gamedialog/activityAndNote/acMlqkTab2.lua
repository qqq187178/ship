acMlqkTab2=commonDialog:new()

function acMlqkTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acMlqkTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end
function acMlqkTab2:updateUI()
    local acVo = acMlqkVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          
        elseif self ~= nil and self.tv2 ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          
          local recordPoint2 = self.tv2:getRecordPoint()
          self.tv2:reloadData()
          self.tv2:recoverToRecordPoint(recordPoint2)

          self.titleLb2:setString(getlocal("ac_mlqk_lab1",{acVo.rebate}))
        end
    end
end

function acMlqkTab2:initTableView()
  local acVo=acMlqkVoApi:getAcVo()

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
    local vo = acMlqkVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titleH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,60),getlocal("ac_Mlqk_tab2_desc"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_Mlqk_tab2_info2"),"\n",getlocal("ac_Mlqk_tab2_info1")}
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


  self.tvLen2=SizeOfTable(vo.shopList)
  self.tvW2=180
  self.tvH2=250
  local function callBack2(...)
    return self:eventHandler2(...)
  end
  local hd2= LuaEventHandler:createHandler(callBack2)
  self.tv2=LuaCCTableView:createWithEventHandler(hd2,CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight-380-35),nil)
  self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv2:setAnchorPoint(ccp(0,0))
  self.tv2:setPosition(10,35)
  self.bgLayer:addChild(self.tv2)
  self.tv2:setMaxDisToBottomOrTop(120)

  local titleSp = CCSprite:createWithSpriteFrameName("acjtzksd_bkg2.png")
  titleSp:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-320)
  titleSp:setAnchorPoint(ccp(0.5,1))
  self.bgLayer:addChild(titleSp)

  local titleLb = GetTTFLabel("",G_getLS(25,18))
  titleLb:setAnchorPoint(ccp(0.5,0.5))
  titleLb:setPosition(titleSp:getContentSize().width*0.5,titleSp:getContentSize().height*0.5)
  titleSp:addChild(titleLb)
  self.titleLb2=titleLb

  self:updateUI()
end

function acMlqkTab2:buyHandler(type,costNum,index)
      local vo=acMlqkVoApi:getAcVo()
      local function realSwitchSubTab(fn,data)
          local ret,sData=base:checkServerData(data)
          if ret==true and sData.data.mlqk then
              playerVoApi:setGems(playerVoApi:getGems()-costNum)

              G_dadian2("ac_mlqk_gm"..index,1)
              acMlqkVoApi:updata(sData.data.mlqk)
              FormatItem2(sData.data.mlqk.r,true,true)
              self:updateUI()
          end
      end

      local function sureFun()
          socketHelper:mlqk_shop(index,1,vo.rebate,realSwitchSubTab)
      end
      
     smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),getlocal("ac_jhxg_lb4",{costNum}),nil,self.layerNum+1)
end

function acMlqkTab2:eventHandler2(handler,fn,idx,cel)
  local acVo=acMlqkVoApi:getAcVo()
  if fn=="numberOfCellsInTableView" then
    return math.ceil(self.tvLen2/3)
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.tvW2,self.tvH2)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local tw=G_VisibleSizeWidth-20
    local posTb={tw*0.2,tw*0.5,tw*0.8}
    for i=1,3 do
      local ixs=idx*3+i-1
      if ixs<self.tvLen2 then
      else
        return cell
      end

      local cellSp = LuaCCSprite:createWithSpriteFrameName("acjtzksd_bkg.png",function()end)
      cellSp:setAnchorPoint(ccp(0.5,0))
      -- cellSp:setOpacity(0)
      cellSp:setPosition(posTb[i],0)
      cell:addChild(cellSp)
      self:initCell(cellSp,ixs)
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

function acMlqkTab2:initCell(cell,idx)
    local vo=acMlqkVoApi:getAcVo()
    local cfg=vo.shopList[idx+1]
    local itemInfo=FormatItem(cfg.r,true,true)[1]
    local canBuyNum=vo.bnum[idx+1]
    local zheNum=vo.rebate
    local ix=1
    for k,v in pairs(vo.discount) do
      if zheNum==v then
        ix=k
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
            self:buyHandler(2,curPrice,idx+1)
        end
    end

    local icon, iconScale = G_getItemIcon(itemInfo, 80, true, self.layerNum)
    icon:setAnchorPoint(ccp(0.5,1))
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setPosition(self.tvW2*0.5,self.tvH2-15)
    cell:addChild(icon,1)

    local picNumsStr = GetTTFLabel("x"..itemInfo.num,25)
    picNumsStr:setAnchorPoint(ccp(1,0))
    picNumsStr:setPosition(ccp(icon:getPositionX()+40,icon:getPositionY()-80))
    cell:addChild(picNumsStr,2)

    local sy=160
    local lastNumLb = GetTTFLabel(getlocal("ac_allianceshare_lab11",{canBuyNum,cfg.limit}),25)
    lastNumLb:setAnchorPoint(ccp(0.5,0.5))
    lastNumLb:setPosition(self.tvW2*0.5,sy-25)
    cell:addChild(lastNumLb)
    
    local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon:setScale(1.2)
    goldIcon:setAnchorPoint(ccp(0,0.5))
    goldIcon:setPosition(icon:getPositionX()-60,sy-75)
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
    btn1:setPosition(ccp(self.tvW2*0.5,8))
    cell:addChild(btn1)

    if canBuyNum<1 then
      btnItem1:setEnabled(false)
    end

    local sellIcon = CCSprite:createWithSpriteFrameName("ac_double112018_zhe.png")
    sellIcon:setPosition(0,self.tvH2-8)
    sellIcon:ignoreAnchorPointForPosition(false)
    sellIcon:setAnchorPoint(ccp(0,1))
    cell:addChild(sellIcon,10)

    local saleNumStr = GetTTFLabel("-"..zheNum.."%",25)
    saleNumStr:setAnchorPoint(ccp(0.5,0.5))
    saleNumStr:setPosition(sellIcon:getContentSize().width-50,sellIcon:getContentSize().height-25)
    saleNumStr:setRotation(-45)
    sellIcon:addChild(saleNumStr)
end

function acMlqkTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
