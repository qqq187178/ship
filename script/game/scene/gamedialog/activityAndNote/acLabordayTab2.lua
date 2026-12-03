acLabordayTab2 ={}
function acLabordayTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acLabordayTab2:init(layerNum,callFun)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.callFun=callFun

    self:initTableView()
    return self.bgLayer
end

function acLabordayTab2:initTableView()
    self:initTitle()

    local acVo=acLabordayVoApi:getAcVo()
    self.cellLen=SizeOfTable(acVo.taskList)
    self.cellH=160

    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight-350),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(30,35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:updateUI()
end

function acLabordayTab2:initTitle()
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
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
    local vo = acLabordayVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local descStr="ac_laborday_desc2"
    local version = acLabordayVoApi:getAcVo().cfg
    if version and version>1 and version == 2 then
        descStr="ac_laborday_desc2_v"..version
    end
    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal(descStr),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local tabStr={"\n",getlocal("ac_laborday_tab2_info2",{getlocal("ac_laborday_tab3")}),getlocal("ac_laborday_tab2_info1"),"\n"}
        local version = acLabordayVoApi:getAcVo().cfg
        if version and version>1 and version == 2 then
            tabStr={"\n",getlocal("ac_laborday_tab2_info2",{getlocal("ac_laborday_tab3_v"..version)}),getlocal("ac_laborday_tab2_info1"),"\n"}
        end
        local sd=smallDialog:new()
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

function acLabordayTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth-60,self.cellH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acLabordayVoApi:getAcVo()
    local cfg=vo.taskList[idx+1]
    local maxNum=cfg.price
    local rdTb=FormatItem(cfg.reward,true,true)
    local curDrawNum=vo.task[idx+1][2]
    local maxDrawNum=cfg.limit
    local curNum=vo.task[idx+1][1] - curDrawNum*maxNum
    if curDrawNum>=maxDrawNum then
        curNum=maxNum
    end

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellH-5))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(0,0))
    cell:addChild(backSprie)

    local parObj={curNum, maxNum}
    if cfg.type=="cj" or cfg.type=="ep" then
        parObj={FormatNumber(curNum), FormatNumber(maxNum)}
    end
    local titleStr=getlocal("ac_laborday_tab3_task_"..cfg.type,parObj)
    local titleLb=GetTTFLabelWrap(titleStr,G_getLS(25,18),CCSizeMake(600,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    titleLb:setAnchorPoint(ccp(0, 1))
    titleLb:setPosition(ccp(10, self.cellH-15))
    titleLb:setColor(ccc3(101,227,254))
    backSprie:addChild(titleLb)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    for k,v in pairs(rdTb) do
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

        local vo=acLabordayVoApi:getAcVo()
        local cfg=vo.taskList[tag]
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data and sData.data.laborday then
                acLabordayVoApi:updata(sData.data.laborday)
                FormatItem2(cfg.reward,true,true)
                
                if cfg.type=="gb" then
                    self:daDian(1)
                elseif cfg.type=="xf" then
                    self:daDian(2)
                end
                self:updateUI()
            end
        end
        socketHelper:laborday_treward(cfg.index,1,realSwitchSubTab)
    end

    local function gotoFun(tag,object)
        local vo=acLabordayVoApi:getAcVo()
        local cfg=vo.taskList[tag]
        if cfg.type=="cj" or cfg.type=="fa" then
            G_goToDialog("pp",self.layerNum,true)
        elseif cfg.type=="ep" then
            G_goToDialog("cn",self.layerNum,true)
        -- elseif cfg.type=="fa" then
        --     G_goToDialog("fa",self.layerNum,true)
        elseif cfg.type=="gb" then
            vipVoApi:showRechargeDialog(self.layerNum+1)
        elseif cfg.type=="xt" then
            G_goToDialog("xt",self.layerNum,true)
        elseif cfg.type=="xf" then
            self.callFun()
        end
    end

    if curDrawNum<maxDrawNum then
        if curNum>=maxNum then
            buyItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",onClick,idx+1,getlocal("superEquipLimit_tab1_drawBtn"),25)
        else
            buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",gotoFun,idx+1,getlocal("ac_lighttower_tab1_btn2"),25)
        end
        buyItem:setEnabled(true)
    else 
        buyItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",onClick,idx+1,getlocal("activity_wanshengjiedazuozhan_complete"),25)
        buyItem:setEnabled(false)
    end

    buyItem:setAnchorPoint(ccp(1,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(backSprie:getContentSize().width-10,15))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyBtn)

    local proLb=GetTTFLabel(getlocal("scheduleChapter",{maxDrawNum-curDrawNum,maxDrawNum}),G_getLS(25,20))
    proLb:setAnchorPoint(ccp(0.5, 0))
    proLb:setPosition(ccp(backSprie:getContentSize().width-90, 85))
    -- proLb:setColor(ccc3(101,227,254))
    backSprie:addChild(proLb)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acLabordayTab2:updateUI()
    local vo = acLabordayVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        else
            if self.tv then
              local recordPoint=self.tv:getRecordPoint()
              self.tv:reloadData()
              self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acLabordayTab2:daDian(type)
    -- 完成充值钻石任务的次数（ac_fiveone_1）
    -- 完成消费钻石任务的次数（ac_fiveone_2）
    local events={}
    if type==1 then
        events={ac_fiveone_1={type=1,value=1}}
    elseif type==2 then
        events={ac_fiveone_2={type=1,value=1}}
    end
    statisticsHelper:behaviorEvents(events)
end

function acLabordayTab2:dispose()
end
