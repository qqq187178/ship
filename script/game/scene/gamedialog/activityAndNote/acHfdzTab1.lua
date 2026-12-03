acHfdzTab1 ={}
function acHfdzTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;

end

function acHfdzTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acHfdzTab1:initTableView()
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-9)
    local rect=CCSizeMake(640,G_VisibleSizeHeight-160)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(0,0))
    self.bgLayer:addChild(touchDialogBg,10)
    self.touchDialogBg=touchDialogBg

    local fsize = 30
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
    fsize=22
    end

    local endLab = GetTTFLabel(getlocal("activity_banzhangshilian_time_end"),fsize)
    endLab:setAnchorPoint(ccp(0.5,0.5))
    endLab:setPosition(ccp(touchDialogBg:getContentSize().width*0.5,touchDialogBg:getContentSize().height*0.5))
    touchDialogBg:addChild(endLab)

    self:initTitle()

    self:updateUI()
end

function acHfdzTab1:initTitle()
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, 160))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)
    backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(ccc3(243,209,92))
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acHfdzVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt-24*3600)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(ccc3(243,209,92))
    end

    local desLabel,llb = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal("ac_Hfdz_desc"),25,kCCTextAlignmentLeft)
    llb:setColor(ccc3(254,246,206))
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_Hfdz_tab1_info3"),"\n",getlocal("ac_Hfdz_tab1_info2"),"\n",getlocal("ac_Hfdz_tab1_info1"),"\n"}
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

    local vo=acHfdzVoApi:getAcVo()
    self.cellH=SizeOfTable(vo.taskList[1])*165
    self.cellH2=150

    local function callBack2(...)
        return self:eventHandler2(...)
    end
    local hd2= LuaEventHandler:createHandler(callBack2)
    self.tv2=LuaCCTableView:createWithEventHandler(hd2,CCSizeMake(G_VisibleSizeWidth,self.cellH2),nil)
    self.tv2:setAnchorPoint(ccp(0,0))
    self.tv2:setPosition(ccp(0,35))
    self.bgLayer:addChild(self.tv2)

    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,backSprie:getPositionY()-backSprie:getContentSize().height-35-15-self.cellH2),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,35+self.cellH2+15))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acHfdzTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,self.cellH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acHfdzVoApi:getAcVo()

    local titleBkg2 = CCSprite:createWithSpriteFrameName("achfdz_title_bkg.png")
    titleBkg2:setAnchorPoint(ccp(0.5,0.5))
    titleBkg2:setPosition(ccp(G_VisibleSizeWidth*0.5,self.cellH-25))
    cell:addChild(titleBkg2)

    local fsize=22
    if G_isLongLanguage() then
        fsize=18
    end

    local lb1=GetTTFLabelWrap(getlocal("ac_Hfdz_lb1"),fsize,CCSizeMake(620,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lb1:setPosition(ccp(G_VisibleSizeWidth*0.5,self.cellH-25))
    lb1:setAnchorPoint(ccp(0.5,0.5))
    lb1:setColor(ccc3(174,255,0))
    cell:addChild(lb1,11)

    local sy=self.cellH-50
    local cH=self.cellH2
    for k,v in pairs(vo.taskList[1]) do
        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,cH))
        backSprie:setPosition(ccp(30,sy))
        backSprie:setAnchorPoint(ccp(0,1))
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
        backSprie:setOpacity(0)
        cell:addChild(backSprie)

        local backSprie2=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function () end)
        backSprie2:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,118))
        backSprie2:setScaleY((cH-5)/118)
        backSprie2:setPosition(ccp(0,0))
        backSprie2:setAnchorPoint(ccp(0,0))
        backSprie2:setTouchPriority(-(self.layerNum-1)*20-1)
        backSprie:addChild(backSprie2)
        sy=sy-cH

        local titleBkg = CCSprite:createWithSpriteFrameName("achfdz_title_bkg2.png")
        titleBkg:setAnchorPoint(ccp(0,1))
        titleBkg:setPosition(ccp(0,backSprie:getContentSize().height-6))
        backSprie:addChild(titleBkg)
        
        local cmSize=25
        if G_isLongLanguage()==true then
          cmSize=18
        end
        
        local drawEdNum=vo.task[k][2]
        local taskCfg=v
        local maxNum=taskCfg.price
        local limit=taskCfg.limit
        local curNum=vo.task[k][1]%maxNum
        if drawEdNum>=limit then
            curNum=maxNum
        end
        local canDrawNum=math.min(limit-drawEdNum,math.floor(vo.task[k][1]/maxNum-drawEdNum))
        if canDrawNum+drawEdNum>=limit then
            curNum=maxNum
        end
        local titleStr=getlocal("ac_Hfdz_task_"..taskCfg.type,{curNum,maxNum})
        local taskRd=taskCfg.reward

        local titleLb=GetTTFLabel(titleStr,cmSize)
        titleLb:setAnchorPoint(ccp(0, 1))
        titleLb:setColor(ccc3(254,246,206))
        titleLb:setPosition(ccp(2, cH-10))
        backSprie:addChild(titleLb)

        local titleLb2=GetTTFLabel(getlocal("ac_Hfdz_task_lb",{taskCfg.score}),cmSize)
        titleLb2:setAnchorPoint(ccp(1, 1))
        titleLb2:setColor(ccc3(254,246,206))
        titleLb2:setPosition(ccp(backSprie:getContentSize().width-25, cH-10))
        backSprie:addChild(titleLb2)

        local function checkTvScroll()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
        for k2,v2 in pairs(FormatItem(taskRd)) do
          local icon,iconScale
          icon,iconScale=G_getItemIcon(v2,80,true,self.layerNum,checkTvScroll)
          icon:setTouchPriority(-(self.layerNum-1)*20-2)
          icon:setAnchorPoint(ccp(0,0))
          icon:setPosition(20+(k2-1)*90,10)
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
                if sData and sData.data and sData.data.hfdz then
                    acHfdzVoApi:updateData(sData.data.hfdz)
                end
                if ret==true and sData.data and sData.data.hfdz then
                    local rdTb=sData.data.hfdz.reward
                    FormatItem2(rdTb,true,true)
                    self:updateUI()
                    self:daDian(tag,drawEdNum)
                end
            end
            socketHelper:hfdz_task(tag,realSwitchSubTab)
        end

        local function gotoFun(tag,object)
            local vo=acHfdzVoApi:getAcVo()
            local type=vo.taskList[1][tag].type
            G_goToDialog(type,self.layerNum+1,true)
        end

        local buyItem
        if canDrawNum>0 then
            buyItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",onClick,k,getlocal("ac_allianceshare_lab4",{canDrawNum}),25)
            buyItem:setEnabled(true)
            buyItem:setScale(0.8)
        else
            local btnStr=""
            if drawEdNum>=limit then
                btnStr=getlocal("activity_wanshengjiedazuozhan_complete")
                buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",gotoFun,k,btnStr,25)
                buyItem:setEnabled(false)
            else
                btnStr=getlocal("ac_lighttower_tab1_btn2")
                buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",gotoFun,k,btnStr,25)
                buyItem:setEnabled(true)
            end
            buyItem:setScale(0.8)
        end

        buyItem:setAnchorPoint(ccp(0.5,0))
        local buyBtn = CCMenu:createWithItem(buyItem)
        buyBtn:setPosition(ccp(backSprie:getContentSize().width-80,15))
        buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(buyBtn)

        local drawLb=GetTTFLabel(drawEdNum.."/"..limit,22)
        drawLb:setAnchorPoint(ccp(0.5,0))
        drawLb:setPosition(ccp(backSprie:getContentSize().width-80,70))
        backSprie:addChild(drawLb)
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

function acHfdzTab1:eventHandler2(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,self.cellH2)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acHfdzVoApi:getAcVo()
    local cH=self.cellH2
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acRedbagback_bkg.png",CCRect(57,53,1,1),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,cH))
    backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,0))
    backSprie:setAnchorPoint(ccp(0.5,0))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    cell:addChild(backSprie)

    local cmSize=25
    if G_isLongLanguage()==true then
      cmSize=20
    end
    
    local curNum=vo.bn or 0
    local taskCfg=vo.taskList[2][1]
    local maxNum=taskCfg.limit
    local titleStr=getlocal("ac_Hfdz_task_end",{curNum,maxNum})
    local taskRd=taskCfg.reward

    local titleLb=GetTTFLabel(titleStr,cmSize)
    titleLb:setAnchorPoint(ccp(0, 1))
    titleLb:setColor(ccc3(254,246,206))
    titleLb:setPosition(ccp(20, cH-15))
    backSprie:addChild(titleLb)

    local titleLb2=GetTTFLabel(getlocal("ac_Hfdz_task_lb",{taskCfg.score}),cmSize)
    titleLb2:setAnchorPoint(ccp(1, 1))
    titleLb2:setColor(ccc3(254,246,206))
    titleLb2:setPosition(ccp(backSprie:getContentSize().width-25, cH-15))
    backSprie:addChild(titleLb2)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    for k2,v2 in pairs(FormatItem(taskRd)) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v2,80,true,self.layerNum,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0))
      icon:setPosition(20+(k2-1)*90,10)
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

        if taskCfg.price>playerVoApi:getGems() then
            GemsNotEnoughDialog(nil,nil,taskCfg.price-playerVoApi:getGems(),self.layerNum+1,taskCfg.price,nil)
            return
        end

        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if sData and sData.data and sData.data.hfdz then
                acHfdzVoApi:updateData(sData.data.hfdz)
            end
            if ret==true and sData.data and sData.data.hfdz then
                local playerGem=playerVoApi:getGems()
                local costNum=tonumber(taskCfg.price)
                playerVoApi:setGems(playerGem-costNum)

                local rdTb=sData.data.hfdz.reward
                FormatItem2(rdTb,true,true)
                self:updateUI()
                self:daDian(5,1)
            end
        end
        socketHelper:hfdz_buy(realSwitchSubTab)
    end

    local buyItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",onClick,k,getlocal("buy"),25)
    buyItem:setScale(0.8)
    buyItem:setAnchorPoint(ccp(0.5,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(backSprie:getContentSize().width-80,15))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyBtn)

    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setScale(1.2)
    goldIcon1:setPosition(buyItem:getContentSize().width/2+15,buyItem:getContentSize().height+15)
    buyItem:addChild(goldIcon1)

    local costLb1 = GetTTFLabel(taskCfg.price, 25)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setScale(1.2)
    costLb1:setPosition(ccp(buyItem:getContentSize().width/2+5,buyItem:getContentSize().height+15))
    buyItem:addChild(costLb1)

    if playerVoApi:getGems()<taskCfg.price then
        costLb1:setColor(G_ColorRed)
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

function acHfdzTab1:socketFirst(callFun)
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hfdz then
          acHfdzVoApi:updateData(sData.data.hfdz)
          if callFun then
            callFun()
          else
            self:updateUI()
          end
        end
    end
    socketHelper:hfdz_refresh(realSwitchSubTab)
end

function acHfdzTab1:tick()
    local zeroTime=G_getWeeTs(base.serverTime)
    local hour=math.floor((base.serverTime - zeroTime)/3600)
    local curMin=math.floor(((base.serverTime - zeroTime)%3600)/60)
    local curSec=(base.serverTime - zeroTime)%60
    if hour==23 and curMin==59 and curSec==59 then
        self:socketFirst()
    end
end

function acHfdzTab1:daDian(type,value)
    -- 完成活跃1任务的次数。（ac_hefudazhan_1）
    -- 完成活跃2任务的次数。（ac_ hefudazhan_2）
    -- 完成活跃3任务的次数。（ac_ hefudazhan_3）
    -- 完成充值任务的次数。（ac_ hefudazhan_4）
    -- 完成礼包购买任务的次数。（ac_ hefudazhan_5）
    -- 完成军团积分奖励的军团数。（ac_ hefudazhan_6）
    -- 完成排名第一军团的充值积分。（ac_ hefudazhan_7）
    -- 完成排名第一军团的礼包积分。（ac_ hefudazhan_8）

    local events={}
    if type==1 then
        events={ac_hefudazhan_1={type=2,value=value}}
    elseif type==2 then
        events={ac_hefudazhan_2={type=2,value=value}}
    elseif type==3 then
        events={ac_hefudazhan_3={type=2,value=value}}
    elseif type==4 then
        events={ac_hefudazhan_4={type=2,value=value}}
    elseif type==5 then
        events={ac_hefudazhan_5={type=2,value=value}}
    elseif type==6 then
        events={ac_hefudazhan_6={type=2,value=value}}
    elseif type==7 then
        events={ac_hefudazhan_7={type=2,value=value}}
    elseif type==8 then
        events={ac_hefudazhan_8={type=2,value=value}}
    end
    statisticsHelper:behaviorEvents(events)
end

function acHfdzTab1:updateUI()
    local vo = acHfdzVoApi:getAcVo()
    local acVo = acHfdzVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            -- self:close()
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

            if acHfdzVoApi:acIsStop()==true then
                self.touchDialogBg:setPosition(ccp(0,0))
            else
                self.touchDialogBg:setPosition(ccp(9999,0))
            end
        end
    end
end

function acHfdzTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
