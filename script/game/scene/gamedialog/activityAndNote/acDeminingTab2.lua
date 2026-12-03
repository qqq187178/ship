acDeminingTab2 ={}
function acDeminingTab2:new(callFun)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.callFun=callFun
    return nc;

end

function acDeminingTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acDeminingTab2:updateUI()
    local acVo = acDeminingVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            self:close()
          end
        else
            if self.tv then
              local recordPoint=self.tv:getRecordPoint()
              self.tv:reloadData()
              self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acDeminingTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acDeminingTab2:initTableView()
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight-200),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(30,35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acDeminingTab2:eventHandler(handler,fn,idx,cel)
  local cellHeght = 150
  local acVo=acDeminingVoApi:getAcVo()
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acVo.taskList)
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth-60,cellHeght)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,cellHeght-5))
    backSprie:setPosition(ccp((G_VisibleSizeWidth-60)/2,cellHeght/2))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)

    local acVo=acDeminingVoApi:getAcVo()
    local cfg=acVo.taskList[idx+1]
    local award = FormatItem(cfg.reward,true,true)
    local cmSize=25
    if G_isLongLanguage()==true then
      cmSize=20
    end
    
    local titleLb
    local isComplete=false
    local curNum1=math.min(acVo.task[idx+1],cfg.num[1])
    if curNum1>=cfg.num[1] then
        isComplete=true
    end
    if cfg.type=="sl1" then
        titleLb=GetTTFLabel(getlocal("ac_demining_task_lb_sl1",{curNum1,cfg.num[1],cfg.num[2]}),cmSize)
    else
        titleLb=GetTTFLabel(getlocal("ac_demining_task_lb_sl2",{curNum1,cfg.num[1]}),cmSize)
    end
    titleLb:setAnchorPoint(ccp(0, 1))
    titleLb:setPosition(ccp(10, cellHeght-15))
    -- titleLb:setColor(G_ColorYellowPro)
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
      icon:setPosition(10+(k-1)*90,cellHeght*0.5-20)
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
            if sData and sData.data and sData.data.demining then
                acDeminingVoApi:updateData(sData.data.demining)
            end
            if ret==true and sData.data and sData.data.demining then
                local rdTb=sData.data.demining.reward 
                local award={}
                for k,v in pairs(rdTb) do
                  local rd = FormatItem(v,true)[1]
                  if rd.type=="h" then
                     heroVoApi:addSoul(rd.key,rd.num)
                  else
                     G_addPlayerAward(rd.type, rd.key, rd.id,tonumber(rd.num),true,true,true)
                  end
                  table.insert(award,rd)
                end
                G_showRewardTip(award,true)
                -- FormatItem2(award,true,true)
                self:updateUI()
            end
        end
        local acVo=acDeminingVoApi:getAcVo()
        local cfg=acVo.taskList[tag]
        socketHelper:demining_task(cfg.index,realSwitchSubTab)
    end

    local function gotoFun(tag,object)
        if self.callFun then
            self.callFun()
        end
    end

    local vo=acDeminingVoApi:getAcVo()
    local state=vo.support[idx+1]
    local buyItem
    if state==0 and isComplete==true then
        buyItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",onClick,idx+1,getlocal("superEquipLimit_tab1_drawBtn"),25)
        buyItem:setScale(0.8)
    else
        local btnStr=""
        if state==0 and isComplete==false then
            btnStr=getlocal("activity_heartOfIron_goto")
        elseif state==1 then
            btnStr=getlocal("activity_wanshengjiedazuozhan_complete")
        end
        buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",gotoFun,idx+1,btnStr,25)
        buyItem:setScale(0.8)
    end

    buyItem:setAnchorPoint(ccp(0.5,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(G_VisibleSizeWidth-135,15))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyBtn)

    if state==1 then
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