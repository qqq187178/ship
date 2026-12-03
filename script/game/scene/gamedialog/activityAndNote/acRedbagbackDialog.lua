acRedbagbackDialog=commonDialog:new()

function acRedbagbackDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acRedbagbackDialog:socketFirst(callFun)
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.redbagback then
          acRedbagbackVoApi:updata(sData.data.redbagback)
          if callFun then
            callFun()
          else
            self:update()
          end
        end
    end
    socketHelper:redbagback_refresh(realSwitchSubTab)
end

function acRedbagbackDialog:update()
    local acVo = acRedbagbackVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            self:close()
          end
        else
         if self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
              local recordPoint = self.tv:getRecordPoint()
              self.tv:reloadData()
              self.tv:recoverToRecordPoint(recordPoint)
          end
          if self ~= nil and self.tv2 ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
              local recordPoint = self.tv2:getRecordPoint()
              self.tv2:reloadData()
              self.tv2:recoverToRecordPoint(recordPoint)
          end
        end
    end
end

function acRedbagbackDialog:initTableView()
  if self.panelLineBg then
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-90))
    self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSizeHeight-90-20))
  end

  local addY=0
    if G_isIphone5()==false then
        addY=-20
    end
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150+addY
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-5)
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-90))
    self.bgLayer:addChild(backSprie,2)
    -- backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(ccc3(243,209,92))
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acRedbagbackVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(ccc3(243,209,92))
    end

    local desLabel,llb = G_LabelTableView(CCSizeMake(titleW-20,80+addY),getlocal("ac_redbagback_desc"),25,kCCTextAlignmentLeft)
    llb:setColor(ccc3(254,246,206))
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_redbagback_info3"),"\n",getlocal("ac_redbagback_info2"),"\n",getlocal("ac_redbagback_info1"),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-6)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)

  local function callFun()
    local vo=acRedbagbackVoApi:getAcVo()
    self.cellH=SizeOfTable(vo.list1)*200
    self.cellH2=0

    if vo.list2 and #vo.list2>0 then
        self.cellH2=200
      local function callBack2(...)
        return self:eventHandler2(...)
      end
      local hd2= LuaEventHandler:createHandler(callBack2)
      self.tv2=LuaCCTableView:createWithEventHandler(hd2,CCSizeMake(G_VisibleSizeWidth,self.cellH2),nil)
      -- self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
      self.tv2:setAnchorPoint(ccp(0,0))
      self.tv2:setPosition(ccp(0,35))
      -- self.tv2:setMaxDisToBottomOrTop(120)
      self.bgLayer:addChild(self.tv2)
    end

    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,backSprie:getPositionY()-backSprie:getContentSize().height-35-self.cellH2),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,35+self.cellH2))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

  end

  self:socketFirst(callFun)
end

function acRedbagbackDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,self.cellH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acRedbagbackVoApi:getAcVo()

    local lb1=GetTTFLabelWrap(getlocal("ac_redbagback_lb1"),22,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lb1:setPosition(ccp(G_VisibleSizeWidth*0.5,self.cellH-25))
    lb1:setAnchorPoint(ccp(0.5,0.5))
    lb1:setColor(ccc3(174,255,0))
    cell:addChild(lb1,11)

    local sy=self.cellH-50
    local cH=190
    for k,v in pairs(vo.list1) do
        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,cH))
        backSprie:setPosition(ccp(30,sy))
        backSprie:setAnchorPoint(ccp(0,1))
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
        backSprie:setOpacity(0)
        cell:addChild(backSprie)

        local backSprie2=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function () end)
        backSprie2:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,118))
        backSprie2:setScaleY(190/118)
        backSprie2:setPosition(ccp(0,0))
        backSprie2:setAnchorPoint(ccp(0,0))
        backSprie2:setTouchPriority(-(self.layerNum-1)*20-1)
        backSprie:addChild(backSprie2)
        sy=sy-cH

        local cmSize=25
        if G_isLongLanguage()==true then
          cmSize=20
        end
        
        local titleLb=GetTTFLabel(getlocal("ac_redbagback_lb2",{v[1]}),cmSize)
        titleLb:setAnchorPoint(ccp(0, 1))
        titleLb:setColor(ccc3(254,246,206))
        titleLb:setPosition(ccp(20, cH-15))
        backSprie:addChild(titleLb)

        local function checkTvScroll()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
        for k2,v2 in pairs(FormatItem(v[3])) do
          local icon,iconScale
          icon,iconScale=G_getItemIcon(v2,80,true,self.layerNum,checkTvScroll)
          icon:setTouchPriority(-(self.layerNum-1)*20-2)
          icon:setAnchorPoint(ccp(0,0.5))
          icon:setPosition(20+(k2-1)*90,cH*0.5)
          backSprie:addChild(icon)
          local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
          numLb:setAnchorPoint(ccp(1,0))
          numLb:setTag(88)
          numLb:setScale(1/iconScale)
          numLb:setPosition(icon:getContentSize().width-5,5)
          icon:addChild(numLb)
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
                if sData and sData.data and sData.data.redbagback then
                    acRedbagbackVoApi:updata(sData.data.redbagback)
                end
                if ret==true and sData.data and sData.data.redbagback then
                    local rdTb=sData.data.redbagback.reward
                    FormatItem2(rdTb,true,true)
                    self:socketFirst()

                    self:daDian(1)
                end
            end
            socketHelper:redbagback_reward(1,k,realSwitchSubTab)
        end

        local function gotoFun(tag,object)
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end

        local totalDrawNum=math.floor(vo.gem/v[1])
        local drawedNum=vo.gem1[k] or 0
        local lastNum=v[2]-drawedNum
        if v[2]==0 then
            lastNum=999999999
        end
        local canDrawNum=math.min(totalDrawNum-drawedNum,lastNum)
        local buyItem
        if canDrawNum>0 then
            buyItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onClick,idx+1,getlocal("ac_redbagback_lb5",{canDrawNum}),25)
            buyItem:setScale(0.8)
        else
            local btnStr=""
            if drawedNum>=lastNum then
                btnStr=getlocal("activity_wanshengjiedazuozhan_complete")
            else
                btnStr=getlocal("ac_anniversary2_btn_gocharge")
            end
            buyItem = GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",gotoFun,idx+1,btnStr,25)
            buyItem:setScale(0.8)
        end

        buyItem:setAnchorPoint(ccp(0.5,0))
        local buyBtn = CCMenu:createWithItem(buyItem)
        buyBtn:setPosition(ccp(backSprie:getContentSize().width-80,15))
        buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(buyBtn)

        if v[2]~=0 then
            local btnLb=GetTTFLabel(getlocal("ac_redbagback_lb3",{drawedNum,v[2]}),25)
            btnLb:setAnchorPoint(ccp(0.5, 0))
            btnLb:setPosition(ccp(backSprie:getContentSize().width-80,80))
            backSprie:addChild(btnLb)

            if drawedNum>=v[2] then
              buyItem:setEnabled(false)
            else
              buyItem:setEnabled(true)
            end
        end

        local percentStr=(vo.gem%v[1]).."/"..v[1]
        local per=(vo.gem%v[1])/v[1]*100
        if vo.gem>=v[1]*v[2] and v[2]~=0 then
            percentStr=v[1].."/"..v[1]
            per=100
        end
        AddProgramTimer(backSprie,ccp(210,30),11,12,percentStr,"acRedbagback_pro2.png","acRedbagback_pro1.png",13,1,1)
        local timerSpriteLv=backSprie:getChildByTag(11)
        timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
        timerSpriteLv:setPercentage(per)
        local timerSpriteBg=backSprie:getChildByTag(13)
        timerSpriteBg=tolua.cast(timerSpriteBg,"CCSprite")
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

function acRedbagbackDialog:eventHandler2(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,self.cellH2)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acRedbagbackVoApi:getAcVo()

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acRedbagback_bkg.png",CCRect(57,53,1,1),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellH2))
    backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,0))
    backSprie:setAnchorPoint(ccp(0.5,0))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    cell:addChild(backSprie)

    local cfg=vo.list2[1]
    local rd=FormatItem(cfg[3])[1]
    local lb1=GetTTFLabelWrap(getlocal("ac_redbagback_lb4",{vo.preGems,cfg[1],rd.name,rd.num}),22,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lb1:setPosition(ccp(backSprie:getContentSize().width*0.5,backSprie:getContentSize().height-15))
    lb1:setAnchorPoint(ccp(0.5,1))
    lb1:setColor(ccc3(140,221,255))
    backSprie:addChild(lb1,11)

    local curNum=math.max(vo.gem-vo.preGems,0)%cfg[1]
    local percentStr=curNum.."/"..cfg[1]
    local per=curNum/cfg[1]*100
    AddProgramTimer(backSprie,ccp(backSprie:getContentSize().width*0.5,100),11,12,percentStr,"acRedbagback_pro2.png","acRedbagback_pro1.png",13,1,1)
    local timerSpriteLv=backSprie:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per)
    local timerSpriteBg=backSprie:getChildByTag(13)
    timerSpriteBg=tolua.cast(timerSpriteBg,"CCSprite")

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
            if sData and sData.data and sData.data.redbagback then
                acRedbagbackVoApi:updata(sData.data.redbagback)
            end
            if ret==true and sData.data and sData.data.redbagback then
                local rdTb=sData.data.redbagback.reward
                FormatItem2(rdTb,true,true)
                self:socketFirst()

                self:daDian(2)
            end
        end
        socketHelper:redbagback_reward(2,1,realSwitchSubTab)
    end

    local function gotoFun(tag,object)
        vipVoApi:showRechargeDialog(self.layerNum+1)
    end
    local canDrawNum=math.max(math.floor(math.max(vo.gem-vo.preGems,0)/cfg[1])-vo.gem2[1],0)
    local buyItem
    if canDrawNum>0 then
        buyItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onClick,1,getlocal("ac_redbagback_lb5",{canDrawNum}),25)
        buyItem:setScale(0.8)
    else
        local btnStr=getlocal("ac_anniversary2_btn_gocharge")
        buyItem = GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",gotoFun,1,btnStr,25)
        buyItem:setScale(0.8)
    end

    buyItem:setAnchorPoint(ccp(0.5,0))
    local exChangeMenu = CCMenu:createWithItem(buyItem)
    exChangeMenu:setPosition(ccp(backSprie:getContentSize().width*0.5,10))
    exChangeMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(exChangeMenu)
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acRedbagbackDialog:tick()
    local zeroTime=G_getWeeTs(base.serverTime)
    local hour=math.floor((base.serverTime - zeroTime)/3600)
    local curMin=math.floor(((base.serverTime - zeroTime)%3600)/60)
    local curSec=(base.serverTime - zeroTime)%60
    if hour==23 and curMin==59 and curSec==59 then
        self:socketFirst()
    end
end

function acRedbagbackDialog:daDian(type)
    -- 完成的档位对应的次数。（ac_hongbaohuikui_1）
    -- 领取循环的次数。（ac_hongbaohuikui_2）

    local events={}
    if type==1 then
        events={ac_hongbaohuikui_1={type=1,value=1}}
    elseif type==2 then
        events={ac_hongbaohuikui_2={type=1,value=1}}
    end
    statisticsHelper:behaviorEvents(events)
end

function acRedbagbackDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
