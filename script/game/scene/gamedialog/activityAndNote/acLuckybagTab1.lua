acLuckybagTab1 ={}
function acLuckybagTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    G_addFlickerPlist()
    return nc;

end

function acLuckybagTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acLuckybagTab1:initTableView()
    self:initTitle()

    local vo=acLuckybagVoApi:getAcVo()
    self.cellLen=SizeOfTable(vo.taskList)
    self.cellH=180

    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-360),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acLuckybagTab1:initTitle()
    local addY=0
    if G_isIphone5()==false then
        addY=-20
    end
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150+addY
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)
    -- backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acLuckybagVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80+addY),getlocal("ac_luckybag_desc"),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr = {"\n",getlocal("ac_luckybag_info2"),"\n",getlocal("ac_luckybag_info1"),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)
end

function acLuckybagTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth-60,self.cellH+10)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellH-10))
    backSprie:setPosition(ccp(30,5))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    cell:addChild(backSprie,1)

    local acVo=acLuckybagVoApi:getAcVo()
    local cfg=acVo.taskList[idx+1]
    local maxNum=cfg.limit
    local award = FormatItem(cfg.reward,true,true)
    local cmSize=25
    local drawNum=acVo.task[idx+1][2]
    local drawEdNum=acVo.task[idx+1][3]
    local canDrawNum=drawNum-drawEdNum
    if G_isLongLanguage()==true then
      cmSize=20
    end

    local isComplete=false
    local curNum1=math.min(acVo.task[idx+1][1],cfg.num)
    if curNum1>=cfg.num then
        isComplete=true
    end
    local titleLb=GetTTFLabelWrap(getlocal("ac_luckybag_task_title"..(idx+1),{curNum1,cfg.num}),cmSize,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    titleLb:setAnchorPoint(ccp(0, 1))
    titleLb:setPosition(ccp(10, self.cellH-20))
    titleLb:setColor(G_ColorYellowPro)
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
      icon:setAnchorPoint(ccp(0,0))
      icon:setPosition(10+(k-1)*90,10)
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
            if ret==true and sData.data and sData.data.luckybag then
                acLuckybagVoApi:updateData(sData.data.luckybag)
                local rdTb=sData.data.luckybag.reward 
                G_dadian2("ac_luckybag_tk_"..cfg.index,1)
                FormatItem2(rdTb,true,true)
                self:updateUI()
            end
        end
        local acVo=acLuckybagVoApi:getAcVo()
        local cfg=acVo.taskList[tag]
        socketHelper:luckybag_task(cfg.index,realSwitchSubTab)
    end

    local vo=acLuckybagVoApi:getAcVo()
    local buyItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",onClick,idx+1,getlocal("ac_allianceshare_lab4",{canDrawNum}),25)
    buyItem:setScale(0.8)
    buyItem:setAnchorPoint(ccp(0.5,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(G_VisibleSizeWidth-135,15))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyBtn)

    local titleLb2=GetTTFLabelWrap(getlocal("ac_luckybag_lab1",{maxNum-drawEdNum,maxNum}),cmSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    titleLb2:setAnchorPoint(ccp(1, 1))
    titleLb2:setPosition(ccp(G_VisibleSizeWidth-35, self.cellH-50))
    backSprie:addChild(titleLb2)

    if canDrawNum>0 then
      buyItem:setEnabled(true)
    else
      buyItem:setEnabled(false)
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

function acLuckybagTab1:updateUI()
    local vo = acLuckybagVoApi:getAcVo()
    local acVo = acLuckybagVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            -- self:close()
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

function acLuckybagTab1:daDian(type)
    -- 完成活跃1任务的人数。（ac_kuanianfudai_1）
    -- 完成活跃2任务的人数。（ac_kuanianfudai_2）
    -- 完成消费任务的人数。（ac_kuanianfudai_3）
    -- 完成充值任务的人数。（ac_kuanianfudai_4）
    -- 福袋升至2级的人数。（ac_kuanianfudai_5）
    -- 福袋升至3级的人数。（ac_kuanianfudai_6）

    local events={}
    if type==1 then
        events={ac_saoleidazuozhan_1={type=1,value=1}}
    elseif type==2 then
        events={ac_saoleidazuozhan_2={type=1,value=1}}
    elseif type==3 then
        events={ac_saoleidazuozhan_3={type=1,value=1}}
    elseif type==4 then
        events={ac_saoleidazuozhan_4={type=1,value=1}}
    elseif type==5 then
        events={ac_saoleidazuozhan_5={type=1,value=1}}
    elseif type==6 then
        events={ac_saoleidazuozhan_6={type=1,value=1}}
    end
    statisticsHelper:behaviorEvents(events)
end

function acLuckybagTab1:dispose()
    G_removeFlickerPlist()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
