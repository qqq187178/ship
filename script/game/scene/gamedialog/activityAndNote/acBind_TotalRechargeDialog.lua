acBind_TotalRechargeDialog=commonDialog:new()

function acBind_TotalRechargeDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.totalMoneyLabel = nil
    self.goldIcon = nil
    self.moneyX = nil
    self.flickTb={}

    G_addFlickerPlist()
    return nc
end

function acBind_TotalRechargeDialog:initTableView()
  local noticeBg =LuaCCScale9Sprite:createWithSpriteFrameName("acBind_totalrecharge_bkg1.png",CCRect(20,20,1,1),function()end)
  noticeBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 30,G_VisibleSizeHeight - 410))
  noticeBg:ignoreAnchorPointForPosition(false)
  noticeBg:setAnchorPoint(ccp(0,0))
  noticeBg:setPosition(15,100)
  self.bgLayer:addChild(noticeBg)

  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
  self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 110))
  self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 20))
 
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight - 460),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(10,110))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setMaxDisToBottomOrTop(120)


  local acCfg = acBind_TotalRechargeVoApi:getAcCfg()
  if acCfg ~= nil and acCfg.reward ~= nil then
    if 120 * SizeOfTable(acCfg.reward) + 20 > G_VisibleSizeHeight - 460 then
      local recordPoint = self.tv:getRecordPoint()
      recordPoint.y = 0
      self.tv:recoverToRecordPoint(recordPoint)
    end
  end 

end

function acBind_TotalRechargeDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local acCfg = acBind_TotalRechargeVoApi:getAcCfg()
    if acCfg ~= nil and acCfg.reward ~= nil then
      return  CCSizeMake(G_VisibleSizeWidth - 20,120 * SizeOfTable(acCfg.reward) + 20)
    end
    return  CCSizeMake(G_VisibleSizeWidth - 20,120)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local rewardLabelH = 20
    local barH = 120

    local totalH  -- 总高度

    local acCfg = acBind_TotalRechargeVoApi:getAcCfg()
    if acCfg ~= nil and acCfg.reward ~= nil then
      totalH = barH * SizeOfTable(acCfg.reward)
    else
      totalH = barH
    end

    local totalW = G_VisibleSizeWidth - 20
    local leftW = 150
    local rightW = totalW * 0.7
     
    
    local totalMoney = acBind_TotalRechargeVoApi:getTotalMoney()


    local per = 0
    local perWidth = 0
    local addContinue = true
    if acCfg ~= nil and acCfg.reward ~= nil then
      local rewardLen = SizeOfTable(acCfg.reward)
      if rewardLen ~= nil and rewardLen > 0 then
          for i=1,rewardLen do

            local h = barH * (rewardLen - i) -- 每条奖励信息的y坐标起始位置

            local award=FormatItem(acBind_TotalRechargeVoApi:getRewardById(rewardLen - i + 1),true,true)
            local flickList=acCfg.flick[rewardLen - i + 1].p[1]
            
            if award ~= nil then
               for k,v in pairs(award) do
                local icon, iconScale = G_getItemIcon(v, 80, true, self.layerNum)
                icon:ignoreAnchorPointForPosition(false)
                icon:setAnchorPoint(ccp(0,0.5))
                icon:setPosition(ccp((k-1)*82 + leftW ,h+barH/2))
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
                  numLabel:setScaleX(1/iconScale)
                  numLabel:setScaleY(1/iconScale)
                end
              end
            end
            

            local canReward = acBind_TotalRechargeVoApi:checkIfCanRewardById(rewardLen - i + 1)
            if canReward == true then
              local hadReward = acBind_TotalRechargeVoApi:checkIfHadRewardById(rewardLen - i + 1)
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
                local drawBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",rewardHandler,index,getlocal("daily_scene_get"),25)
                drawBtn:setAnchorPoint(ccp(1, 0.5))
                local drawMenu=CCMenu:createWithItem(drawBtn)
                drawMenu:setPosition(ccp(totalW - 10,h+barH/2))
                drawMenu:setTouchPriority(-(self.layerNum-1)*20-2)
                cell:addChild(drawMenu,1) 
                drawBtn:setScale(0.8)
              end

            else
              local noLabel = GetTTFLabelWrap(getlocal("activity_totalRecharge_no"),25,CCSizeMake(25*4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
              noLabel:setAnchorPoint(ccp(1,0.5))
              noLabel:setPosition(ccp(totalW - 20,h+barH/2))
              cell:addChild(noLabel,1)
            end

            local keduSp = CCSprite:createWithSpriteFrameName("acBind_totalrecharge_line.png")
            keduSp:setAnchorPoint(ccp(0.5,0.5))
            keduSp:setPosition(50,h+barH)
            -- keduSp:setScaleY(2)
            cell:addChild(keduSp,3)

            local greenLineSp=CCSprite:createWithSpriteFrameName("acBind_totalrecharge_propArr.png")
            greenLineSp:setAnchorPoint(ccp(1,1))
            cell:addChild(greenLineSp)
            greenLineSp:setPosition(leftW,h+barH)
            greenLineSp:setScale(0.7)

            local needMoney = self:initNeedMoney(rewardLen - i + 1)
            needMoney:setAnchorPoint(ccp(1,1))
            needMoney:setPosition(ccp(leftW-3,h+barH))
            cell:addChild(needMoney,2)
            

            local lineSprite = CCSprite:createWithSpriteFrameName("LineCross.png")
            lineSprite:setScaleX((totalW + 35)/lineSprite:getContentSize().width)
            lineSprite:setPosition(ccp((totalW + 30)/2 + 35,h + barH))
            cell:addChild(lineSprite,5)
            if i == rewardLen then
              local lineSprite2 = CCSprite:createWithSpriteFrameName("LineCross.png")
              lineSprite2:setScaleX((totalW + 30)/lineSprite:getContentSize().width)
              lineSprite2:setPosition(ccp((totalW + 30)/2 + 30,h))
              cell:addChild(lineSprite2,5)
            end

          end
      end

      for j=1,rewardLen do
        local money = acBind_TotalRechargeVoApi:getNeedMoneyById(j) -- 当前需要的金币
        if addContinue == true then
          if tonumber(totalMoney) >= tonumber(money) then
            perWidth = perWidth + barH
          else
            local lastMoney
            if j == 1 then
              lastMoney = 0
            else
              lastMoney = acBind_TotalRechargeVoApi:getNeedMoneyById(j - 1)
            end
            perWidth = perWidth + barH * ((totalMoney - lastMoney) / (money - lastMoney))
            addContinue = false
          end
        end
      end

    end    
    local function click(hd,fn,idx)
    end
    local barSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acBind_totalrecharge_propbkg2.png", CCRect(43,43,1,1),click)
    barSprie:setContentSize(CCSizeMake(86, totalH+25))
    -- barSprie:setRotation(90)
    barSprie:setPosition(ccp(50,totalH/2))
    cell:addChild(barSprie,1)

    AddProgramTimer(cell,ccp(50,totalH/2),11,12,nil,"acBind_totalrecharge_propbkg.png","acBind_totalrecharge_propbkg3.png",13,1,1)
    local per = tonumber(perWidth)/tonumber(totalH) * 100
    local timerSpriteLv = cell:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per)
    timerSpriteLv:setRotation(-90)
    timerSpriteLv:setScaleX(totalH/timerSpriteLv:getContentSize().width)
    local bg = cell:getChildByTag(13)
    -- bg:setVisible(false)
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

function acBind_TotalRechargeDialog:getReward(idx)
  if acBind_TotalRechargeVoApi:canReward() == true then
    local function getRawardCallback(fn,data)
      if base:checkServerData(data)==true then
          if self==nil or self.tv==nil then
              do return end
          end
          local currentCanGetReward = acBind_TotalRechargeVoApi:getRewardById(idx)
          local reward = FormatItem(currentCanGetReward, true)
          for k,v in pairs(reward) do
            G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num), nil, true)
          end
          G_showRewardTip(reward,true)

          local ret,sData=base:checkServerData(data)
          acBind_TotalRechargeVoApi:afterGetReward(sData.data.bindTotalRecharge)
          
          -- 刷新tv后tv仍然停留在当前位置
          local recordPoint = self.tv:getRecordPoint()
          self.tv:reloadData()
          self.tv:recoverToRecordPoint(recordPoint)
          
      end
    end
    socketHelper:getBindTotalRechargeReward(idx,getRawardCallback)
  end
end

function acBind_TotalRechargeDialog:getAwardStr(reward)
  local awardTab = reward
  local str = getlocal("daily_lotto_tip_10")
  if awardTab then
    for k,v in pairs(awardTab) do
      if k==SizeOfTable(awardTab) then
        str = str .. v.name .. "x" .. v.num
      else
        str = str .. v.name .. "x" .. v.num .. ","
      end
    end
  end
  return str
end


function acBind_TotalRechargeDialog:initNeedMoney(id)
  local needMoney = acBind_TotalRechargeVoApi:getNeedMoneyById(id)
  local needMoneyLabel=GetTTFLabel(tostring(needMoney),18)
  -- needMoneyLabel:setColor(G_ColorGreen)
  return needMoneyLabel
end

function acBind_TotalRechargeDialog:doUserHandler()
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local acBkg=CCSprite:create("public/activite_top_bkg.jpg")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  acBkg:setAnchorPoint(ccp(0.5,1))
  acBkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-102))
  self.bgLayer:addChild(acBkg)


  local function cellClick(hd,fn,index)
  end
  
  local w = G_VisibleSizeWidth - 20 -- 背景框的宽度
  local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),cellClick)
  backSprie:setContentSize(CCSizeMake(w, 200))
  backSprie:setAnchorPoint(ccp(0,0))
  backSprie:setPosition(ccp(10, G_VisibleSizeHeight - 290))
  self.bgLayer:addChild(backSprie,2)
  backSprie:setOpacity(0)
  
  local function touch(tag,object)
    self:openInfo()
  end

  w = w - 10 -- 按钮的x坐标
  local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
  menuItemDesc:setAnchorPoint(ccp(1,0.5))
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
  menuDesc:setPosition(ccp(w, backSprie:getContentSize().height-50))
  backSprie:addChild(menuDesc)
  
  w = w - menuItemDesc:getContentSize().width

  local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),25)
  acLabel:setAnchorPoint(ccp(0.5,1))
  acLabel:setPosition(ccp((G_VisibleSizeWidth - 20)*0.26, 100))
  backSprie:addChild(acLabel)
  acLabel:setColor(G_ColorYellowPro)

  local acVo = acBind_TotalRechargeVoApi:getAcVo()
  local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
  local messageLabel=GetTTFLabel(timeStr,25)
  messageLabel:setAnchorPoint(ccp(0.5,1))
  messageLabel:setPosition(ccp((G_VisibleSizeWidth - 20)*0.26, 70))
  backSprie:addChild(messageLabel)
  messageLabel:setColor(G_ColorYellowPro)


   local desLabel = GetTTFLabelWrap(getlocal("activity_totalRecharge_des"),23,CCSizeMake(w, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
  desLabel:setAnchorPoint(ccp(0,0.5))
  desLabel:setPosition(ccp(15, 20))
  backSprie:addChild(desLabel)


  local rechargeLabel = GetTTFLabel(getlocal("activity_totalRecharge_totalMoney"),25)
  rechargeLabel:setAnchorPoint(ccp(0,0))
  rechargeLabel:setPosition(ccp(15, -60))
  backSprie:addChild(rechargeLabel)
  
  self.moneyX = 20 + rechargeLabel:getContentSize().width
  self.totalMoneyLabel = GetTTFLabel(tostring(acBind_TotalRechargeVoApi:getTotalMoney()), 30)
  self.totalMoneyLabel:setAnchorPoint(ccp(0,0))
  self.totalMoneyLabel:setPosition(ccp(self.moneyX, -60))
  self.totalMoneyLabel:setColor(G_ColorYellowPro)
  backSprie:addChild(self.totalMoneyLabel)

  self.goldIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
  self.goldIcon:setAnchorPoint(ccp(0,0))
  self.goldIcon:setPosition(ccp(self.moneyX + self.totalMoneyLabel:getContentSize().width + 20,-60))
  backSprie:addChild(self.goldIcon)

 
  -- local totalW = G_VisibleSizeWidth - 20

  -- local backSprie2 = LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(60, 20, 1, 1),cellClick)
  -- backSprie2:setContentSize(CCSizeMake(totalW, 40))
  -- backSprie2:setAnchorPoint(ccp(0.5,0.5))
  -- backSprie2:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 320))
  -- self.bgLayer:addChild(backSprie2)

  -- local goldLabel=GetTTFLabel(getlocal("gem"),25)
  -- goldLabel:setPosition(ccp(100 ,20))
  -- goldLabel:setColor(G_ColorGreen)
  -- backSprie2:addChild(goldLabel)

  -- local rewardLabel=GetTTFLabel(getlocal("award"),25)
  -- rewardLabel:setPosition(ccp(totalW - 180,20))
  -- rewardLabel:setColor(G_ColorGreen)
  -- backSprie2:addChild(rewardLabel)  


  local function rewardHandler(tag,object)
      PlayEffect(audioCfg.mouseClick)
      vipVoApi:showRechargeDialog(self.layerNum+1)
    end

    local rewardBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",rewardHandler,0,getlocal("recharge"),25)
    rewardBtn:setAnchorPoint(ccp(0.5, 0))
    local menuAward=CCMenu:createWithItem(rewardBtn)
    menuAward:setPosition(ccp(G_VisibleSizeWidth/2,25))
    menuAward:setTouchPriority(-(self.layerNum-1)*20-4)

    self.bgLayer:addChild(menuAward,1) 
end

-- 更新今日充值金额
function acBind_TotalRechargeDialog:updatetotalMoneyLabel()
  if self == nil then
    do 
     return
    end
  end

  if self.totalMoneyLabel ~= nil then
    self.totalMoneyLabel:setString(tostring(acBind_TotalRechargeVoApi:getTotalMoney()))
    if self.moneyX ~= nil and self.goldIcon ~= nil then
      self.goldIcon:setPosition(ccp(self.moneyX + self.totalMoneyLabel:getContentSize().width + 20,-60))
    end
  end

end

function acBind_TotalRechargeDialog:openInfo()
  local td=smallDialog:new()
  local tabStr = {"\n",getlocal("activity_totalRecharge_detail3"),"\n",getlocal("activity_totalRecharge_detail2"),"\n", getlocal("activity_totalRecharge_detail1"),"\n"}
  local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil)
  sceneGame:addChild(dialog,self.layerNum+1)
end

function acBind_TotalRechargeDialog:tick()
  
end

function acBind_TotalRechargeDialog:update()
  local acVo = acBind_TotalRechargeVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
      if self ~= nil then
        self:close()
      end
    elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
      self:updatetotalMoneyLabel()
      local recordPoint = self.tv:getRecordPoint()
      self.tv:reloadData()
      self.tv:recoverToRecordPoint(recordPoint)
    end
  end
end

function acBind_TotalRechargeDialog:dispose()
  G_removeFlickerPlist()
  self.totalMoneyLabel = nil
  self.goldIcon = nil
  self.moneyX = nil
  for i=1,#self.flickTb do
      G_removeFlicker2(self.flickTb)
  end
  self.flickTb={}
  self=nil
end





