acjtzksdTab1=commonDialog:new()

function acjtzksdTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acjtzksdTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acjtzksdTab1:initTableView()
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
    local vo = acjtzksdVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titleH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,60),getlocal("ac_jtzksd_tab1_desc"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_jtzksd_tab1_info4"),"\n",getlocal("ac_jtzksd_tab1_info3"),"\n",getlocal("ac_jtzksd_tab1_info2"),"\n",getlocal("ac_jtzksd_tab1_info1")}
        if vo.cfg == 2 then
            tabStr={"\n",getlocal("ac_jtzksd_tab1_info5"),"\n",getlocal("ac_jtzksd_tab1_info4"),"\n",getlocal("ac_jtzksd_tab1_info3"),"\n",getlocal("ac_jtzksd_tab1_info2"),"\n",getlocal("ac_jtzksd_tab1_info1")}
        end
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

    ---------

    local rechargeLabel = GetTTFLabel(getlocal("ac_jtzksd_lab1"),25)
    rechargeLabel:setAnchorPoint(ccp(0,0))
    rechargeLabel:setPosition(ccp(15, -50))
    backSprie:addChild(rechargeLabel)

    local moneyX = 20 + rechargeLabel:getContentSize().width
    self.totalMoneyLabel = GetTTFLabel(vo.legion, 30)
    self.totalMoneyLabel:setAnchorPoint(ccp(0,0))
    self.totalMoneyLabel:setPosition(ccp(moneyX, rechargeLabel:getPositionY()))
    self.totalMoneyLabel:setColor(G_ColorYellowPro)
    backSprie:addChild(self.totalMoneyLabel)

    -- local noticeBg =LuaCCScale9Sprite:createWithSpriteFrameName("acBind_totalrecharge_bkg1.png",CCRect(20,20,1,1),function()end)
    -- noticeBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 30,G_VisibleSizeHeight - 410))
    -- noticeBg:ignoreAnchorPointForPosition(false)
    -- noticeBg:setAnchorPoint(ccp(0,0))
    -- noticeBg:setPosition(15,100)
    -- self.bgLayer:addChild(noticeBg)

    local vo=acjtzksdVoApi:getAcVo()
    self.tvH=150*SizeOfTable(vo.shopRecharge)+20

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight - 480),nil)
    self.bgLayer:addChild(self.tv)
    self.tv:setPosition(ccp(10,110))
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(120)

    local recordPoint = self.tv:getRecordPoint()
    -- recordPoint.y=0
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)

    local function rewardHandler(tag,object)
      vipVoApi:showRechargeDialog(self.layerNum+1)
    end

    local rewardBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",rewardHandler,0,getlocal("recharge"),25)
    rewardBtn:setAnchorPoint(ccp(0.5, 0))
    local menuAward=CCMenu:createWithItem(rewardBtn)
    menuAward:setPosition(ccp(G_VisibleSizeWidth/2,35))
    menuAward:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(menuAward,1) 
end

function acjtzksdTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth-20,self.tvH+25)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acjtzksdVoApi:getAcVo()
    local barH = 150
    local totalH = self.tvH
    local totalW = G_VisibleSizeWidth - 20
    local leftW = 150
    local rightW = totalW * 0.7
    local totalMoney = vo.legion


    local per = 0
    local perWidth = 0
    local addContinue = true
    local rewardLen = SizeOfTable(vo.giftList)
    for i=1,rewardLen do
        local cfg=vo.giftList[i]
        local h = barH * (i-1) -- 每条奖励信息的y坐标起始位置
        local award=FormatItem(cfg.r,true,true)
        if award ~= nil then
        for k,v in pairs(award) do
            local icon, iconScale = G_getItemIcon(v, 80, true, self.layerNum)
            icon:ignoreAnchorPointForPosition(false)
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(ccp((k-1)*82 + leftW ,h+barH/2-20))
            icon:setIsSallow(false)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(icon,1)
            icon:setTag(k)

            local numLabel=GetTTFLabel("x"..FormatNumber(v.num),25)
            numLabel:setAnchorPoint(ccp(1,0))
            numLabel:setPosition(icon:getContentSize().width-10,0)
            icon:addChild(numLabel,1)
            numLabel:setScaleX(1/iconScale)
            numLabel:setScaleY(1/iconScale)
            end
        end

        local titleBkg = CCSprite:createWithSpriteFrameName("acjtzksd_titleBkg.png")
        titleBkg:setAnchorPoint(ccp(0,0.5))
        titleBkg:setPosition(leftW,h+barH-25)
        cell:addChild(titleBkg)

        local titleLb = GetTTFLabelWrap(getlocal("ac_jtzksd_lab4",{vo.discount[i],vo.rlimit[i],vo.rGetLimit}),G_getLS(22,18),CCSizeMake(560,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        titleLb:setAnchorPoint(ccp(0,0.5))
        titleLb:setPosition(titleBkg:getPositionX()+5,titleBkg:getPositionY())
        cell:addChild(titleLb)

        local stateNum=vo.task[cfg.index]
        if stateNum==1 then
            local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
            rightIcon:setAnchorPoint(ccp(1,0.5))
            rightIcon:setPosition(ccp(totalW - 10,h+barH/2))
            cell:addChild(rightIcon,1)
        elseif stateNum==0 and vo.legion>=cfg.rechargeNum and vo.rlimit[i]>0 then
            local function rewardHandler(tag,object)
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    local function realSwitchSubTab(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true and sData.data.jtzksd then
                            G_dadian2("ac_jtzksd_"..i,1)
                            acjtzksdVoApi:updateData(sData.data.jtzksd)
                            FormatItem2(sData.data.jtzksd.r,true,true)
                            self:updateUI()
                        end
                    end
                    socketHelper:jtzksd_reward(cfg.index,realSwitchSubTab)
                end
            end
            local drawBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",rewardHandler,i,getlocal("daily_scene_get"),25)
            drawBtn:setAnchorPoint(ccp(1, 0.5))
            local drawMenu=CCMenu:createWithItem(drawBtn)
            drawMenu:setPosition(ccp(totalW - 10,h+barH/2))
            drawMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(drawMenu,1) 
            drawBtn:setScale(0.8)
        else
            local str="activity_totalRecharge_no"
            if vo.rlimit[i]<1 then
                str="notEnoughNow"
            end
            local noLabel = GetTTFLabelWrap(getlocal(str),25,CCSizeMake(25*4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            noLabel:setAnchorPoint(ccp(1,0.5))
            noLabel:setPosition(ccp(totalW - 20,h+barH/2))
            cell:addChild(noLabel,1)
        end

        local keduSp = CCSprite:createWithSpriteFrameName("acBind_totalrecharge_line.png")
        keduSp:setAnchorPoint(ccp(0.5,0.5))
        keduSp:setPosition(50,h+barH)
        cell:addChild(keduSp,3)

        local greenLineSp=CCSprite:createWithSpriteFrameName("acBind_totalrecharge_propArr.png")
        greenLineSp:setAnchorPoint(ccp(1,1))
        cell:addChild(greenLineSp)
        greenLineSp:setPosition(leftW,h+barH)
        greenLineSp:setScale(0.7)

        local needMoneyLabel=GetTTFLabel(cfg.rechargeNum,18)
        needMoneyLabel:setAnchorPoint(ccp(1,1))
        needMoneyLabel:setPosition(ccp(leftW-3,h+barH))
        cell:addChild(needMoneyLabel,2)


        local lineSprite = CCSprite:createWithSpriteFrameName("LineCross.png")
        lineSprite:setScaleX((totalW + 35)/lineSprite:getContentSize().width)
        lineSprite:setPosition(ccp((totalW + 30)/2 + 35,h + barH))
        cell:addChild(lineSprite,5)
        if i == rewardLen then
            local lineSprite2 = CCSprite:createWithSpriteFrameName("LineCross.png")
            lineSprite2:setScaleX((totalW + 30)/lineSprite:getContentSize().width)
            lineSprite2:setPosition(ccp((totalW + 30)/2 + 30,h))
            cell:addChild(lineSprite2,5)
        elseif i == 1 then
            local lineSprite2 = CCSprite:createWithSpriteFrameName("LineCross.png")
            lineSprite2:setScaleX((totalW + 30)/lineSprite:getContentSize().width)
            lineSprite2:setPosition(ccp((totalW + 30)/2 + 30,5))
            cell:addChild(lineSprite2,5)
        end
    end

    for j=1,rewardLen do
        local money = vo.giftList[j].rechargeNum -- 当前需要的金币
        if addContinue == true then
            if tonumber(totalMoney) >= tonumber(money) then
                perWidth = perWidth + barH
            else
                local lastMoney
                if j == 1 then
                    lastMoney = 0
                else
                    lastMoney = vo.giftList[j-1].rechargeNum
                end
                perWidth = perWidth + barH * ((totalMoney - lastMoney) / (money - lastMoney))
                addContinue = false
            end
        end
    end

    local barSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acBind_totalrecharge_propbkg2.png", CCRect(43,43,1,1),function()end)
    barSprie:setContentSize(CCSizeMake(86, totalH+25))
    barSprie:setAnchorPoint(ccp(0.5,0.5))
    barSprie:setPosition(ccp(50,barSprie:getContentSize().height*0.5))
    cell:addChild(barSprie,1)

    AddProgramTimer(cell,ccp(barSprie:getPositionX(),barSprie:getPositionY()),11,12,nil,"acBind_totalrecharge_propbkg.png","acBind_totalrecharge_propbkg3.png",13,1,1)
    local per = tonumber(perWidth)/tonumber(totalH) * 100-2.5
    local timerSpriteLv = cell:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per)
    timerSpriteLv:setRotation(-90)
    timerSpriteLv:setScaleX(totalH/timerSpriteLv:getContentSize().width)
    local bg = cell:getChildByTag(13)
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

function acjtzksdTab1:updateUI()
    local acVo = acjtzksdVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)

            if self.totalMoneyLabel ~= nil then
                self.totalMoneyLabel:setString(acVo.legion)
            end
        end
    end
end

function acjtzksdTab1:dispose()
end





