acBind_DayRechargeDialog=commonDialog:new()

function acBind_DayRechargeDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.todayMoneyLabel = nil
    self.flickTb={}

    G_addFlickerPlist()
    return nc
end

function acBind_DayRechargeDialog:initTableView()
--   local noticeBg =LuaCCScale9Sprite:createWithSpriteFrameName("acBind_dayrecharge_bkg1.png",CCRect(20,20,1,1),function()end)
-- noticeBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 30,G_VisibleSizeHeight - 410))
--   noticeBg:ignoreAnchorPointForPosition(false)
--   noticeBg:setAnchorPoint(ccp(0,0))
--   noticeBg:setPosition(15,100)
--   self.bgLayer:addChild(noticeBg)

  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  if self.panelLineBg then
    self.panelLineBg:removeAllChildrenWithCleanup(true)
  end
  -- self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
  -- self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 395))
  -- self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 100))
 
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight - 460),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(10,110))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setMaxDisToBottomOrTop(120)

  -- local recordPoint = self.tv:getRecordPoint()
  -- recordPoint.y = 0
  -- self.tv:recoverToRecordPoint(recordPoint)

  local acCfg = acBind_DayRechargeVoApi:getAcCfg()
  if acCfg ~= nil and acCfg.reward ~= nil then
      if 120 * SizeOfTable(acCfg.reward) + 20 > G_VisibleSizeHeight - 460 then
          local recordPoint = self.tv:getRecordPoint()
          recordPoint.y = 0
          self.tv:recoverToRecordPoint(recordPoint)
      end
  end

end

function acBind_DayRechargeDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local acCfg = acBind_DayRechargeVoApi:getAcCfg()
    if acCfg ~= nil and acCfg.reward ~= nil then
      return  CCSizeMake(G_VisibleSizeWidth - 20,125 * SizeOfTable(acCfg.reward))
    end
    return  CCSizeMake(G_VisibleSizeWidth - 20,125)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local rewardLabelH = 20
    local rewardBtnH = 0
    local barH = 125

    local totalH  -- 总高度

    local acCfg = acBind_DayRechargeVoApi:getAcCfg()
    if acCfg ~= nil and acCfg.reward ~= nil then
      totalH = barH * SizeOfTable(acCfg.reward)
    else
      totalH = barH
    end

    local totalW = G_VisibleSizeWidth - 20
    local leftW = 135
    local rightW = totalW * 0.7

    if acCfg ~= nil and acCfg.reward ~= nil then
      local rewardLen = SizeOfTable(acCfg.reward)
      if rewardLen ~= nil and rewardLen > 0 then
          for i=1,rewardLen do

            local h = barH * (rewardLen - i) + rewardBtnH -- 每条奖励信息的y坐标起始位置

            local award=FormatItem(acBind_DayRechargeVoApi:getRewardById(rewardLen - i + 1),true,true)
            local flickList=acBind_DayRechargeVoApi:getFlickCfg()[rewardLen - i + 1].p or {}

            local backSprie = G_addSp(cell, ccp(5,h + barH), "acBindBaseLeveling_cellBkg.png", {anchorCcp=ccp(0,1), childNum=1})

            if award ~= nil then
               for k,v in pairs(award) do
                local pic=v.pic
                local icon, iconScale = G_getItemIcon(v, 80, true, self.layerNum)
                icon:ignoreAnchorPointForPosition(false)
                icon:setAnchorPoint(ccp(0,0.5))
                icon:setPosition(ccp(10+(k-1)*82 + leftW ,h+barH/2))
                icon:setIsSallow(false)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                cell:addChild(icon,1)
                icon:setTag(k)

                for x,y in pairs(flickList) do
                  if x==v.key then
                    G_addRectFlicker2(icon,1/iconScale,1/iconScale,y,"b",nil,10)
                    table.insert(self.flickTb, icon)
                  end
                end

                if tostring(v.name)~=getlocal("honor") then
                  local numLabel=GetTTFLabel("x"..v.num,25)
                  numLabel:setAnchorPoint(ccp(1,0))
                  numLabel:setPosition(icon:getContentSize().width-10,0)
                  icon:addChild(numLabel,1)
                  numLabel:setScale(1/iconScale)
                  -- numLabel:setScaleX(1/iconScaleX)
                  -- numLabel:setScaleY(1/iconScaleY)
                end
              end
            end

            local canReward = acBind_DayRechargeVoApi:checkIfCanRewardById(rewardLen - i + 1)
            if canReward == true then
              local hadReward = acBind_DayRechargeVoApi:checkIfHadRewardById(rewardLen - i + 1)
              if hadReward == true then 
                local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
                rightIcon:setAnchorPoint(ccp(1,0.5))
                rightIcon:setPosition(ccp(totalW - 10,h+barH/2))
                cell:addChild(rightIcon,1)
              else
                local function rewardHandler(tag,object)
                  PlayEffect(audioCfg.mouseClick)
                  self:getReward(tag)
                end

                local index = rewardLen-i+1
                local drawBtn=GetButtonItem("ac_common_btn17.png","ac_common_btn18.png","ac_common_btn18.png",rewardHandler,index,getlocal("daily_scene_get"),25)
                drawBtn:setAnchorPoint(ccp(1, 0.5))
                local drawMenu=CCMenu:createWithItem(drawBtn)
                drawMenu:setPosition(ccp(totalW - 10,h+barH/2))
                drawMenu:setTouchPriority(-(self.layerNum-1)*20-2)
                cell:addChild(drawMenu,1) 
                drawBtn:setScale(0.8)
              end

            else
              local noLabel = GetTTFLabelWrap(getlocal("activity_dayRecharge_no"),G_getLS(22,16),CCSizeMake(25*4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
              noLabel:setAnchorPoint(ccp(1,0.5))
              noLabel:setPosition(ccp(totalW - 20,h+barH/2))
              cell:addChild(noLabel,1)
            end

            local needMoney = self:initNeedMoney(rewardLen - i + 1)
            needMoney:setAnchorPoint(ccp(0,1))
            needMoney:setPosition(ccp(15,h+barH-20))
            cell:addChild(needMoney,2)

          end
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

function acBind_DayRechargeDialog:getReward(idx)
  if acBind_DayRechargeVoApi:canReward() == true then
    local function getRawardCallback(fn,data)
      if base:checkServerData(data)==true then
          if self==nil or self.tv==nil then
              do return end
          end
          local currentCanGetReward,index = acBind_DayRechargeVoApi:getRewardById(idx)
          local reward = FormatItem(currentCanGetReward, true)
          for k,v in pairs(reward) do
            G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
          end
          G_showRewardTip(reward,true)

          local ret,sData=base:checkServerData(data)
          acBind_DayRechargeVoApi:afterGetReward(sData.data.bindDayRecharge)
          
          -- 刷新tv后tv仍然停留在当前位置
          local recordPoint = self.tv:getRecordPoint()
          self.tv:reloadData()
          self.tv:recoverToRecordPoint(recordPoint)
          
      end
    end
    socketHelper:getBindDayRechargeReward(idx,getRawardCallback)
  end
end

function acBind_DayRechargeDialog:getAwardStr(reward)
  local awardTab = reward
  local str = getlocal("daily_lotto_tip_10")
  if awardTab then
    for k,v in pairs(awardTab) do
      if k==SizeOfTable(awardTab) then
        str = str .. v.name .. " x" .. v.num
      else
        str = str .. v.name .. " x" .. v.num .. ","
      end
    end
  end
  return str
end


function acBind_DayRechargeDialog:initNeedMoney(id)
  local hadReward = acBind_DayRechargeVoApi:checkIfHadRewardById(id)
  local money = acBind_DayRechargeVoApi:getNeedMoneyById(id) -- 当前需要的金币

  local acCfg = acBind_DayRechargeVoApi:getAcCfg()
  local rewardLen = SizeOfTable(acCfg.reward)
  local goldName="acBind_dayrecharge_gold.png"
  -- if id==1 then
  --   goldName="acBind_dayRecharge_gold1.png"
  -- elseif id==rewardLen then
  --   goldName="acBind_dayRecharge_gold3.png"
  -- end

  local goldSp
  
  -- if hadReward == true then 
    -- goldSp = GraySprite:createWithSpriteFrameName(goldName)
  -- else
    goldSp = CCSprite:createWithSpriteFrameName(goldName)
  -- end

  goldSp:setAnchorPoint(ccp(0,0))
  goldSp:setPosition(ccp(0,0))

  local lab = GetBMLabel(money,G_GoldFontSrc2)
  lab:setScale(0.6)
  lab:setAnchorPoint(ccp(0.5,0))
  lab:setPosition(goldSp:getContentSize().width*0.5, -20)
  goldSp:addChild(lab)

  local arrSp = CCSprite:createWithSpriteFrameName("acBind_dayRecharge_arrow.png")
  arrSp:setAnchorPoint(ccp(0,0.5))
  arrSp:setPosition(100,goldSp:getContentSize().height*0.5-10)
  goldSp:addChild(arrSp)

  return goldSp
end

function acBind_DayRechargeDialog:doUserHandler()

  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local acBkg=CCSprite:create("public/activite_top_bkg3.jpg")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  acBkg:setAnchorPoint(ccp(0.5,1))
  acBkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-80))
  self.bgLayer:addChild(acBkg)
  
  G_addSp(acBkg, ccp(260,100), "acBind_dayrecharge_line.png", {anchorCcp=ccp(0,0), childNum=1})
  local goldSp=G_addSp(acBkg, ccp(10,0), "acBind_dayrecharge_box.png", {anchorCcp=ccp(0,0), childNum=1})
  G_addOneEff(goldSp, ccp(G_getW(goldSp)*0.5-5, G_getH(goldSp)*0.5-35), 10, "acBind_dayRecharge_effGold" ,{delay=0.1, scale=1.25, isblend=true})
  -- G_addSp(goldSp, ccp(0,0), "acBind_dayrecharge_box.png", {anchorCcp=ccp(0,0), childNum=1})
  G_addOneEff(goldSp, ccp(G_getW(goldSp)*0.5-25, G_getH(goldSp)*0.5-10), 13, "acBind_dayRecharge_eff" ,{delay=0.15, scale=1.25})

  self.imgSp2=G_addSp(acBkg, ccp(0,0), "acBind_dayRecharge_sg.png", {anchorCcp=ccp(1,0), scale=2, childNum=20})
  local function moveFun()
      self.imgSp2:setPosition(0,0)
  end
  local mvTo=CCMoveTo:create(3,ccp(G_SW+G_getW(self.imgSp2),0))
  local callFunc=CCCallFunc:create(moveFun)
  local seq=CCSequence:createWithTwoActions(mvTo,callFunc)
  self.imgSp2:runAction(CCRepeatForever:create(seq))
  
  
  local function touch(tag,object)
    self:openInfo()
  end

  local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
  menuItemDesc:setAnchorPoint(ccp(1,0.5))
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
  menuDesc:setPosition(ccp(G_SW - 28, acBkg:getContentSize().height-50))
  acBkg:addChild(menuDesc)

  local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),20)
  acLabel:setAnchorPoint(ccp(0.5,1))
  acLabel:setPosition(ccp((G_VisibleSizeWidth - 20)*0.7, 200))
  acBkg:addChild(acLabel)
  -- acLabel:setColor(G_ColorYellowPro)

  local acVo = acBind_DayRechargeVoApi:getAcVo()
  local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
  local messageLabel=GetTTFLabel(timeStr,20)
  messageLabel:setAnchorPoint(ccp(0.5,1))
  messageLabel:setPosition(ccp((G_VisibleSizeWidth - 20)*0.7, 172))
  acBkg:addChild(messageLabel)
  -- messageLabel:setColor(G_ColorYellowPro)

  local desLb = getlocal("activity_dayRecharge_des")
  local version = acBind_DayRechargeVoApi:getVersion()
  if version ==3 then
      desLb = getlocal("activity_dayRecharge_des_c")
  end
  local desLabel = GetTTFLabelWrap(desLb,22,CCSizeMake(320, 0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
  desLabel:setAnchorPoint(ccp(1,0.5))
  desLabel:setPosition(ccp(G_VisibleSizeWidth-50, 90))
  acBkg:addChild(desLabel)


  local rechargeLabel = GetTTFLabel(getlocal("activity_dayRecharge_todayMoney"),20)
  rechargeLabel:setAnchorPoint(ccp(0,0.5))
  rechargeLabel:setPosition(ccp(15, -20))
  acBkg:addChild(rechargeLabel)

  self.todayMoneyLabel = GetTTFLabel(tostring(acBind_DayRechargeVoApi:getTodayMoney()), 22)
  self.todayMoneyLabel:setAnchorPoint(ccp(0,0.5))
  self.todayMoneyLabel:setPosition(ccp(20 + rechargeLabel:getContentSize().width, -20))
  self.todayMoneyLabel:setColor(G_ColorYellowPro)
  acBkg:addChild(self.todayMoneyLabel)

  local function rewardHandler(tag,object)
      PlayEffect(audioCfg.mouseClick)
      vipVoApi:showRechargeDialog(self.layerNum+1)
    end

    rewardBtn=GetButtonItem("ac_common_btn3.png","ac_common_btn4.png","ac_common_btn4.png",rewardHandler,0,getlocal("recharge"),25)
    rewardBtn:setAnchorPoint(ccp(0.5, 0))
    local menuAward=CCMenu:createWithItem(rewardBtn)
    menuAward:setPosition(ccp(G_VisibleSizeWidth/2,20))
    menuAward:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(menuAward,1) 
end

-- 更新今日充值金额
function acBind_DayRechargeDialog:updateTodayMoneyLabel()
  if self == nil then
    do 
     return
    end
  end

  if self.todayMoneyLabel ~= nil then
    self.todayMoneyLabel:setString(tostring(acBind_DayRechargeVoApi:getTodayMoney()))
  end

end

function acBind_DayRechargeDialog:openInfo()
  local td=smallDialog:new()
  local tabStr = {"\n",getlocal("activity_dayRecharge_detail3"),"\n",getlocal("activity_dayRecharge_detail2"),"\n", getlocal("activity_dayRecharge_detail1"),"\n"}
  local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,28,nil)
  sceneGame:addChild(dialog,self.layerNum+1)
end

function acBind_DayRechargeDialog:tick()
  
end

function acBind_DayRechargeDialog:update()
  local acVo = acBind_DayRechargeVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
      if self ~= nil then
        self:close()
      end
    elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
      self:updateTodayMoneyLabel()
      local recordPoint = self.tv:getRecordPoint()
      self.tv:reloadData()
      self.tv:recoverToRecordPoint(recordPoint)
    end
  end
end

function acBind_DayRechargeDialog:dispose()
  G_removeFlickerPlist()
  for i=1,#self.flickTb do
      G_removeFlicker2(self.flickTb)
  end
  self.flickTb={}
  self.todayMoneyLabel = nil
  self=nil
end





