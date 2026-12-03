acChdlTab2 ={}
function acChdlTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acChdlTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acChdlTab2:initTableView()
    local vo = acChdlVoApi:getAcVo()
    local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(46, 39, 1, 1),function()end)
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 160))
    backSprite:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, 120))
    self.bgLayer:addChild(backSprite)
    
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("ac_chdl_tab2_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local leiNum1=vo.exUpNum[1]
        local leiNum2=vo.exUpNum[2]
        local leiNum3=vo.exUpNum[3]
        local addNum1=vo.upValue[1]
        local addNum2=vo.upValue[2]
        local addNum3=vo.upValue[3]
        local tabStr = {" ", getlocal("ac_chdl_tab2_info3",{leiNum1,leiNum2,leiNum3,addNum1,addNum2,addNum3}), " ", getlocal("ac_chdl_tab2_info2"), " ", getlocal("ac_chdl_tab2_info1"), " "}
        local tabColor = {nil, nil, nil, nil, nil, nil, nil, nil, nil}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    menuItemDesc:setScale(0.8)
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 200 + 10))
    self.bgLayer:addChild(menuDesc)

    ---------------------------------------------------

    self.tvH=G_VisibleSizeHeight-280
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,self.tvH),nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv)
    -- self.tv:setMaxDisToBottomOrTop(120)
end

function acChdlTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    
    local vo=acChdlVoApi:getAcVo()
    local tickLb = GetTTFLabel(vo.tickNum, 25)
    tickLb:setAnchorPoint(ccp(1, 0.5))
    tickLb:setPosition(G_VisibleSizeWidth-30,self.tvH-35)
    cell:addChild(tickLb)

    local item = FormatItem({chdl={chdl_a1=1}})[1]
    local tickIcon =  G_getItemIcon(item, 100, true, self.layerNum)
    tickIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
    tickIcon:setScale(0.5)
    tickIcon:setAnchorPoint(ccp(1, 0.5))
    tickIcon:setPosition(ccp(tickLb:getPositionX()-tickLb:getContentSize().width, tickLb:getPositionY())) 
    cell:addChild(tickIcon)
    local tickIconBG=tickIcon:getChildByTag(1501)
    if tickIconBG then
        tickIconBG:setVisible(false)
    end

    local descLb = GetTTFLabelWrap(getlocal("ac_chdl_lb2"), G_getLS(25,20),CCSizeMake(580,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5, 0))
    descLb:setPosition(ccp(G_VisibleSizeWidth*0.5, self.tvH-150))
    cell:addChild(descLb)

    local leftNoticeLb = GetTTFLabel(getlocal("activity_cleanmirror_tab2_click"), G_getLS(22,18))
    leftNoticeLb:setAnchorPoint(ccp(0.5, 0))
    cell:addChild(leftNoticeLb)
    leftNoticeLb:setPosition(ccp(190, descLb:getPositionY()-150))
    
    local rightNoticeLb = GetTTFLabel(getlocal("activity_cleanmirror_tab2_can_get"), G_getLS(22,18))
    rightNoticeLb:setAnchorPoint(ccp(0.5, 0))
    cell:addChild(rightNoticeLb)
    rightNoticeLb:setPosition(ccp(G_VisibleSizeWidth - 190, leftNoticeLb:getPositionY()))

    local midNoticeLb = GetTTFLabel(getlocal("activity_cleanmirror_tab2_scale"), G_getLS(22,18))
    midNoticeLb:setAnchorPoint(ccp(0.5, 0.5))
    cell:addChild(midNoticeLb)
    midNoticeLb:setPosition(G_VisibleSizeWidth*0.5, leftNoticeLb:getPositionY()-80)
    
    local t1,eidx=acChdlVoApi:getExchangeGroup(self.sLeftId)
    local scaleLb = GetTTFLabel("1 : "..vo.exchangeNumTb[eidx], G_getLS(22,18))
    scaleLb:setAnchorPoint(ccp(0.5, 0.5))
    cell:addChild(scaleLb)
    scaleLb:setPosition(ccp(G_VisibleSizeWidth*0.5, midNoticeLb:getPositionY()-30))

    local function showSmallDialog()
        local function callBack(id,num)
            self.sLeftId=tonumber(id)
            local gTb=acChdlVoApi:getExchangeGroup(self.sLeftId)
            if tonumber(id)==tonumber(gTb[1]) then
                self.sRightId=tonumber(gTb[2])
            else
                self.sRightId=tonumber(gTb[1])
            end
            self:updateUI()
        end
        tankVoApi.showTanks=acChdlVoApi:getAllGroup()
        acChdlVoApi:showSelectDialog(100,self.layerNum+1,callBack)
    end
    local leftIconBg = LuaCCSprite:createWithSpriteFrameName("Icon_BG.png", showSmallDialog)
    leftIconBg:setAnchorPoint(ccp(0.5,1))
    leftIconBg:setScale(120 / leftIconBg:getContentSize().width)
    leftIconBg:setPosition(ccp(leftNoticeLb:getPositionX(), leftNoticeLb:getPositionY()-5))
    leftIconBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
    cell:addChild(leftIconBg)

    local leftCenterX=leftIconBg:getContentSize().width*0.5
    local leftCenterY=leftIconBg:getContentSize().height*0.5
    if self.sLeftId and tankCfg[self.sLeftId] then
        local leftBoatSp = LuaCCSprite:createWithSpriteFrameName(tankCfg[self.sLeftId].icon, function()end)
        leftBoatSp:setScale(leftCenterX*2/leftBoatSp:getContentSize().width)
        leftBoatSp:setAnchorPoint(ccp(0.5,0.5))
        leftBoatSp:setPosition(leftCenterX,leftCenterY)
        leftIconBg:addChild(leftBoatSp)

        local function leftInfoFun(tag, object)
            tankInfoDialog:create(nil, self.sLeftId, self.layerNum + 1)
        end
        local leftInfoBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", leftInfoFun, 8, getlocal("world_scene_info"), 25, 9)
        leftInfoBtn:setAnchorPoint(ccp(0.5, 1))
        leftInfoBtn:setScale(120 / leftInfoBtn:getContentSize().width)
        local leftInfoMenu = CCMenu:createWithItem(leftInfoBtn)
        leftInfoMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        leftInfoMenu:setPosition(leftIconBg:getPositionX(),leftIconBg:getPositionY()-leftIconBg:getContentSize().height-50)
        cell:addChild(leftInfoMenu)
    else
        local plusSp = CCSprite:createWithSpriteFrameName("acCleanmirror_plus.png")
        plusSp:setPosition(ccp(leftCenterX,leftCenterY))
        plusSp:setAnchorPoint(ccp(0.5,0.5))
        leftIconBg:addChild(plusSp)
    end
    
    local function changeRightIcon()
        if self.sLeftId==nil then
            do return end
        end
        local function callBack(id,num)
            self.sRightId=tonumber(id)
            self:updateUI()
        end
        tankVoApi.showTanks=acChdlVoApi:getExchangeGroup(self.sLeftId)
        acChdlVoApi:showSelectDialog(100,self.layerNum+1,callBack,tankVoApi.showTanks)
    end
    local rightIconBg = LuaCCSprite:createWithSpriteFrameName("Icon_BG.png", changeRightIcon)
    rightIconBg:setScale(120 / rightIconBg:getContentSize().width)
    rightIconBg:setAnchorPoint(ccp(0.5,1))
    rightIconBg:setPosition(ccp(rightNoticeLb:getPositionX(), rightNoticeLb:getPositionY()-5))
    rightIconBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
    cell:addChild(rightIconBg)

    local rightCenterX=rightIconBg:getContentSize().width*0.5
    local rightCenterY=rightIconBg:getContentSize().height*0.5
    if self.sRightId and tankCfg[self.sRightId] then
        local rightBoatSp = LuaCCSprite:createWithSpriteFrameName(tankCfg[self.sRightId].icon, function()end)
        rightBoatSp:setAnchorPoint(ccp(0.5,0.5))
        rightBoatSp:setScale(rightCenterX*2/rightBoatSp:getContentSize().width)
        rightBoatSp:setPosition(rightCenterX,rightCenterY)
        rightIconBg:addChild(rightBoatSp)

        local switchSp = CCSprite:createWithSpriteFrameName("acCleanmirror_switch.png")
        switchSp:setAnchorPoint(ccp(1, 0))
        switchSp:setPosition(rightCenterX*2,0)
        rightIconBg:addChild(switchSp)
        switchSp:setScale(0.5)

        local function rightInfoFun(tag, object)
            tankInfoDialog:create(nil, self.sRightId, self.layerNum + 1)
        end
        local rightInfoBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", rightInfoFun, 8, getlocal("world_scene_info"), 25, 9)
        rightInfoBtn:setAnchorPoint(ccp(0.5, 1))
        rightInfoBtn:setScale(120 / rightInfoBtn:getContentSize().width)
        local rightInfoMenu = CCMenu:createWithItem(rightInfoBtn)
        rightInfoMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        rightInfoMenu:setPosition(rightIconBg:getPositionX(),rightIconBg:getPositionY()-rightIconBg:getContentSize().height-50)
        cell:addChild(rightInfoMenu)
    end

    -- local lastNumLb1 = GetTTFLabel(getlocal("ac_chdl_lb3",{vo.A}), G_getLS(22,18))
    -- lastNumLb1:setAnchorPoint(ccp(0.5, 0.5))
    -- lastNumLb1:setPosition(ccp(G_VisibleSizeWidth*0.5+20, rightIconBg:getPositionY()-rightIconBg:getContentSize().height-80))
    -- cell:addChild(lastNumLb1)

    -- local lastNumLb2 = GetTTFLabel(getlocal("ac_chdl_lb3",{vo.B}), G_getLS(22,18))
    -- lastNumLb2:setAnchorPoint(ccp(0.5, 0.5))
    -- lastNumLb2:setPosition(lastNumLb1:getPositionX(),lastNumLb1:getPositionY()-35)
    -- cell:addChild(lastNumLb2)

    -- local lastNumLb3 = GetTTFLabel(getlocal("ac_chdl_lb3",{vo.C}), G_getLS(22,18))
    -- lastNumLb3:setAnchorPoint(ccp(0.5, 0.5))
    -- lastNumLb3:setPosition(lastNumLb1:getPositionX(),lastNumLb2:getPositionY()-35)
    -- cell:addChild(lastNumLb3)

    -- local lastIcon1 = CCSprite:createWithSpriteFrameName("Icon_BG.png")
    -- lastIcon1:setScale(0.5)
    -- lastIcon1:setAnchorPoint(ccp(1, 0.5))
    -- lastIcon1:setPosition(ccp(lastNumLb1:getPositionX()-lastNumLb1:getContentSize().width*0.5, lastNumLb1:getPositionY())) 
    -- cell:addChild(lastIcon1)

    -- local lastIcon2 = CCSprite:createWithSpriteFrameName("Icon_BG.png")
    -- lastIcon2:setScale(0.5)
    -- lastIcon2:setAnchorPoint(ccp(1, 0.5))
    -- lastIcon2:setPosition(ccp(lastNumLb2:getPositionX()-lastNumLb2:getContentSize().width*0.5, lastNumLb2:getPositionY())) 
    -- cell:addChild(lastIcon2)

    -- local lastIcon3 = CCSprite:createWithSpriteFrameName("Icon_BG.png")
    -- lastIcon3:setScale(0.5)
    -- lastIcon3:setAnchorPoint(ccp(1, 0.5))
    -- lastIcon3:setPosition(ccp(lastNumLb3:getPositionX()-lastNumLb3:getContentSize().width*0.5, lastNumLb3:getPositionY())) 
    -- cell:addChild(lastIcon3)

    ---------------------------------------------------
    local costGoldNum1,costTickNum1=acChdlVoApi:getCost(self.sLeftId,1)
    local oneGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(1, 0.5))
    cell:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(165, 125))
    
    local oneCostLb = GetTTFLabel(costGoldNum1, 22)
    oneCostLb:setAnchorPoint(ccp(0, 0.5))
    oneCostLb:setColor(ccc3(255, 255, 255))
    cell:addChild(oneCostLb)
    oneCostLb:setPosition(ccp(165, 125))

    local leftTickIcon = CCSprite:createWithSpriteFrameName("ac_chdl_itemIcon.png")
    leftTickIcon:setScale(0.5)
    leftTickIcon:setAnchorPoint(ccp(1, 0.5))
    leftTickIcon:setPosition(oneGemsSp:getPositionX(),oneGemsSp:getPositionY()+30) 
    cell:addChild(leftTickIcon)

    local leftTickLb = GetTTFLabel(costTickNum1, 22)
    leftTickLb:setAnchorPoint(ccp(0, 0.5))
    leftTickLb:setPosition(leftTickIcon:getPositionX(),leftTickIcon:getPositionY())
    cell:addChild(leftTickLb)
    
    local function oneCost()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        
        -- local function buyGems()
        --     G_closeAllCommonDialog()
        --     vipVoApi:showRechargeDialog(self.layerNum + 1)
        -- end
        
        -- local function touchBuy()
            
        -- end
        
        -- if playerVo.gems < tonumber(curNeed) then
        --     local num = tonumber(curNeed) - playerVo.gems
        --     local smallD = smallDialog:new()
        --     smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(curNeed), playerVo.gems, num}), nil, self.layerNum + 1)
        -- else
        --     touchBuy()
        -- end

        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.chdl then
                acChdlVoApi:updata(sData.data.chdl)

                local diffGems = playerVoApi:getGems()-costGoldNum1
                playerVoApi:setValue("gems",diffGems)

                FormatItem2(sData.data.chdl.reward,false,true)
                self.sLeftId=nil
                self.sRightId=nil
                self:updateUI()
            end
        end
        local t1,eix=acChdlVoApi:getExchangeGroup(self.sLeftId)
        local gObj={"A","B","C"}
        local gStr=gObj[eix]
        self:daDian(eix+10,1)
        socketHelper:chdl_exchange(1,gStr,self.sLeftId,self.sRightId,realSwitchSubTab)
    end
    local oneCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", oneCost, 6, getlocal("activity_cleanmirror_exchange_one"), 22, 7)
    oneCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    local oneCostMenu = CCMenu:createWithItem(oneCostBtn)
    oneCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    oneCostMenu:setPosition(ccp(170, 75))
    cell:addChild(oneCostMenu)

    if costGoldNum1==0 then
        oneCostBtn:setEnabled(false)
    end
    if playerVo.gems<costGoldNum1 then
        oneCostLb:setColor(G_ColorRed)
        oneCostBtn:setEnabled(false)
    end
    if vo.tickNum<costTickNum1 then
        leftTickLb:setColor(G_ColorRed)
        oneCostBtn:setEnabled(false)
    end

    --------------------------

    -- local costGoldNum2,costTickNum2=acChdlVoApi:getCost(self.sLeftId,self.eNum)
    -- local tenGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    -- tenGemsSp:setAnchorPoint(ccp(1, 0.5))
    -- cell:addChild(tenGemsSp)
    -- tenGemsSp:setPosition(ccp(470, 125))
    
    -- local tenCostLb = GetTTFLabel(costGoldNum2, 22)
    -- tenCostLb:setAnchorPoint(ccp(0, 0.5))
    -- tenCostLb:setColor(ccc3(255, 255, 255))
    -- cell:addChild(tenCostLb)
    -- tenCostLb:setPosition(ccp(470, 125))

    -- local rightTickIcon = CCSprite:createWithSpriteFrameName("Icon_BG.png")
    -- rightTickIcon:setScale(0.5)
    -- rightTickIcon:setAnchorPoint(ccp(1, 0.5))
    -- rightTickIcon:setPosition(tenGemsSp:getPositionX(),tenGemsSp:getPositionY()+25) 
    -- cell:addChild(rightTickIcon)

    -- local rightTickLb = GetTTFLabel(costTickNum2, 22)
    -- rightTickLb:setAnchorPoint(ccp(0, 0.5))
    -- rightTickLb:setPosition(rightTickIcon:getPositionX(),rightTickIcon:getPositionY())
    -- cell:addChild(rightTickLb)
    
    local function multiCost()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        -- local function buyGems()
        --     G_closeAllCommonDialog()
        --     vipVoApi:showRechargeDialog(self.layerNum + 1)
        -- end
        
        -- local function touchBuy()
            
        -- end
        
        -- if playerVo.gems < tonumber(gemsNeedNum) then
        --     local num = tonumber(gemsNeedNum) - playerVo.gems
        --     local smallD = smallDialog:new()
        --     smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(gemsNeedNum), playerVo.gems, num}), nil, self.layerNum + 1)
        -- else
        --     touchBuy()
        -- end


        local t1,eix=acChdlVoApi:getExchangeGroup(self.sLeftId)
        local function exchageFun(exchageNum,costTenNum)
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.chdl then
                    acChdlVoApi:updata(sData.data.chdl)

                    local diffGems = playerVoApi:getGems()-costTenNum
                    playerVoApi:setValue("gems",diffGems)

                    FormatItem2(sData.data.chdl.reward,false,true)
                    self.sLeftId=nil
                    self.sRightId=nil
                    self:updateUI()
                end
            end
            local gObj={"A","B","C"}
            local gStr=gObj[eix]
            self:daDian(eix+10,tonumber(exchageNum))
            socketHelper:chdl_exchange(exchageNum,gStr,self.sLeftId,self.sRightId,realSwitchSubTab)
        end

        local td = acChdlExchangeDialog:new()
        td:init(self.layerNum+1,exchageFun,eix,self.sLeftId,self.sRightId)
    end
    local multiCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", multiCost, 8, getlocal("ac_chdl_lb3"), 22, 9)
    multiCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    local multiCostMenu = CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    multiCostMenu:setPosition(ccp(480, 75))
    cell:addChild(multiCostMenu)

    if self.sLeftId==nil or self.sRightId==nil then
        oneCostBtn:setEnabled(false)
        multiCostBtn:setEnabled(false)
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

function acChdlTab2:updateUI()
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acChdlTab2:dispose()
    self.sLeftId=nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acChdlTab2:daDian(type,value)
    local events={}
    local oneKey="ac_canhaidalao_"..type
    events[oneKey]={type=2,value=value}
    G_dadian(events)
end