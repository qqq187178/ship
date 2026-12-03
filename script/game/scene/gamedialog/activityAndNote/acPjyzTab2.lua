acPjyzTab2=commonDialog:new()

function acPjyzTab2:new(gotoHandler)
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.gotoHandler=gotoHandler
    return nc
end 

function acPjyzTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end
function acPjyzTab2:updateUI()
    local acVo = acPjyzVoApi:getAcVo()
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

function acPjyzTab2:initTableView()
  local function callBack(...)
    return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight - 200),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setAnchorPoint(ccp(0,0))
  self.tv:setPosition(ccp(30,35))
  self.tv:setMaxDisToBottomOrTop(120)
  self.bgLayer:addChild(self.tv)

  -- local tipsLb=GetTTFLabel(getlocal("ac_Pjyz_desc_tab2"),25)
  -- tipsLb:setAnchorPoint(ccp(0.5,0))
  -- tipsLb:setPosition(G_VisibleSizeWidth*0.5,35)
  -- tipsLb:setColor(G_ColorYellowPro)
  -- self.bgLayer:addChild(tipsLb)
end

function acPjyzTab2:eventHandler(handler,fn,idx,cel)
  self.cellHeght = 150
  local acVo=acPjyzVoApi:getAcVo()
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acVo.taskList)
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

    local acVo=acPjyzVoApi:getAcVo()
    local taskListCfg=acVo.taskList[idx+1]
    local award = FormatItem(taskListCfg.reward)

    local titleLb=GetTTFLabel(self:getTaskTitle(idx+1),25)
    titleLb:setAnchorPoint(ccp(0, 1))
    titleLb:setPosition(ccp(10, self.cellHeght-15))
    backSprie:addChild(titleLb)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    for k,v in pairs(award) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v,80,true,self.layerNum,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0.5))
      icon:setPosition(10+(k-1)*90,self.cellHeght*0.5-20)
      backSprie:addChild(icon)
      local numLb=GetTTFLabel("x"..FormatNumber(v.num),20)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setTag(88)
      numLb:setScale(1/iconScale)
      numLb:setPosition(icon:getContentSize().width-5,5)
      icon:addChild(numLb)
      -- G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88)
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

        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                local award = FormatItem(sData.data.reward,true)
                for k,v in pairs(award) do
                  if v.type=="h" then
                     heroVoApi:addSoul(v.key,v.num)
                  else
                     G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                  end
                end
                G_showRewardTip(award,true)
                local function realSwitchSubTab(fn,data)
                  local ret,sData=base:checkServerData(data)
                  if ret==true and sData.data.pjyz then
                      acPjyzVoApi:updata(sData.data.pjyz)   
                      self:updateUI()
                  end
                end
                socketHelper:pjyz_refresh(realSwitchSubTab)
            end
        end
        local acVo=acPjyzVoApi:getAcVo()
        local tkCfg=acVo.tk[tag]
        socketHelper:pjyz_taskreward(tkCfg.index,realSwitchSubTab)
    end

    local function gotoFun(tag,object)
        self.gotoHandler()
    end

    local function clkHandler(tag,object)
      local tkCfg=acVo.tk[tag]
      if tkCfg.r==0 then
          gotoFun(tag,object)
      elseif tkCfg.r==1 then
          onClick(tag,object)
      end
    end

    local tkCfg=acVo.tk[idx+1]
    local btnStr=""
    if tkCfg.r==0 then
        btnStr=getlocal("activity_heartOfIron_goto")
    elseif tkCfg.r==1 then
        btnStr=getlocal("superEquipLimit_tab1_drawBtn")
    elseif tkCfg.r==2 then
        btnStr=getlocal("activity_wanshengjiedazuozhan_complete")
    end
    local buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",clkHandler,idx+1,btnStr,25)
    buyItem:setScale(0.8)
    buyItem:setAnchorPoint(ccp(0.5,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(G_VisibleSizeWidth-135,15))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyBtn)

    local rewardBtn=GetButtonItem("newUI_reward_btn.png","newUI_reward_btn_down.png","newUI_reward_btn_down.png",clkHandler,idx+1)
    rewardBtn:setAnchorPoint(ccp(0.5,0))
    rewardBtn:setScale(0.8)
    local rewardMenu=CCMenu:createWithItem(rewardBtn)
    rewardMenu:setPosition(ccp(G_VisibleSizeWidth-135,15))
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(rewardMenu)

    if tkCfg.r==1 then
        buyBtn:setVisible(false)
    else
        rewardMenu:setVisible(false)
    end

    if tkCfg.r==2 then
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

function acPjyzTab2:getTaskTitle(idx)
    local acVo=acPjyzVoApi:getAcVo()
    local tkCfg=acVo.tk[idx]
    local curNum=tkCfg.cur
    local maxNum=tkCfg.con
    if curNum>maxNum then
      curNum=maxNum
    end
    return getlocal("ac_pjyz_tab1_task"..tkCfg.index, {curNum.."/"..maxNum})
end

function acPjyzTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
