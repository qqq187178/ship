acShootTab2 ={}
function acShootTab2:new(callFun)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.callFun=callFun
    return nc;

end

function acShootTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acShootTab2:updateUI()
    local acVo = acShootVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            -- self:close()
          end
        else
            if self.tv then
              local acVo=acShootVoApi:getAcVo()
              self.cellLen=SizeOfTable(acVo.taskList)

              local recordPoint=self.tv:getRecordPoint()
              self.tv:reloadData()
              self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acShootTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acShootTab2:initTableView()
  local acVo=acShootVoApi:getAcVo()
  self.cellLen=SizeOfTable(acVo.taskList)
  self.cellH=160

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

function acShootTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth-60,self.cellH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellH-5))
    backSprie:setPosition(ccp((G_VisibleSizeWidth-60)/2,self.cellH/2))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)

    local vo=acShootVoApi:getAcVo()
    local cfg=vo.taskList[idx+1]
    local award = FormatItem(cfg.reward,true,true)
    local cmSize=25
    if G_isLongLanguage()==true then
      cmSize=20
    end
    
    local titleLb
    local isComplete=false
    local curNum1=0
    if cfg.type=="s1" then
        curNum1=math.min(vo.s1,cfg.num)
        titleLb=GetTTFLabel(getlocal("activity_shoot_task_s1",{curNum1,cfg.num}),cmSize)
    elseif cfg.type=="s2" then
        curNum1=math.min(vo.s2,cfg.num)
        titleLb=GetTTFLabel(getlocal("activity_shoot_task_s2",{curNum1,cfg.num}),cmSize)
    elseif cfg.type=="s3" then
        curNum1=math.min(vo.s3,cfg.num)
        titleLb=GetTTFLabel(getlocal("activity_shoot_task_s3",{curNum1,cfg.num}),cmSize)
    elseif cfg.type=="s4" then
        curNum1=math.min(vo.s4,cfg.num)
        titleLb=GetTTFLabel(getlocal("activity_shoot_task_s4",{curNum1,cfg.num}),cmSize)
    elseif cfg.type=="s5" then
        curNum1=math.min(vo.s5,cfg.num)
        titleLb=GetTTFLabel(getlocal("activity_shoot_task_s5",{curNum1,cfg.num}),cmSize)
    end
    titleLb:setAnchorPoint(ccp(0, 1))
    titleLb:setPosition(ccp(10, self.cellH-15))
    titleLb:setColor(ccc3(101,227,254))
    backSprie:addChild(titleLb)

    if curNum1>=cfg.num then
        isComplete=true
    end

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
      icon:setPosition(10+(k-1)*90,self.cellH*0.5-20)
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
            if ret==true and sData.data and sData.data.shoot then
                acShootVoApi:daDian(cfg.index+2)
                acShootVoApi:updateData(sData.data.shoot)
                FormatItem2(sData.data.shoot.reward,true,true)
                self:updateUI()
            end
        end
        local vo=acShootVoApi:getAcVo()
        local cfg=vo.taskList[tag]
        socketHelper:shoot_taskgift(cfg.index,realSwitchSubTab)
    end

    local function gotoFun(tag,object)
        if self.callFun then
            self.callFun()
        end
    end

    local state=vo.task[idx+1]
    local buyItem
    if state==0 and isComplete==true then
        buyItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",onClick,idx+1,getlocal("superEquipLimit_tab1_drawBtn"),25)
        buyItem:setScale(0.8)
    else
        local btnStr=""
        if state==0 and isComplete==false then
            btnStr=getlocal("ac_lighttower_tab1_btn2")
        elseif state==1 then
            btnStr=getlocal("activity_wanshengjiedazuozhan_complete")
        end
        buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",gotoFun,idx+1,btnStr,25)
        buyItem:setScale(0.8)
    end

    buyItem:setAnchorPoint(ccp(0.5,0.5))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(G_VisibleSizeWidth-135,self.cellH*0.5))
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

