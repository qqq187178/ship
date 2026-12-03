acCypwTab1=commonDialog:new()

function acCypwTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.isToday1=true
    self.__index=self

    return nc
end 

function acCypwTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.cypw then
            acCypwVoApi:updateData(sData.data.cypw)
            self:initTableView()
        end
    end
    socketHelper:cypw_refresh(realSwitchSubTab)
    
    return self.bgLayer
end

function acCypwTab1:initTableView()
    

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/acCypw_topBg1.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5, 1))
    topBg:setPosition(ccp(G_VisibleSizeWidth/ 2, G_VisibleSizeHeight - 160))
    self.bgLayer:addChild(topBg)

    local topForbidSp1 = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp1:setContentSize(CCSizeMake(topBg:getContentSize().width,topBg:getContentSize().height+160))
    topForbidSp1:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    topForbidSp1:setAnchorPoint(ccp(0.5, 1))
    topForbidSp1:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight)
    topForbidSp1:setVisible(false)
    self.bgLayer:addChild(topForbidSp1)

    local topForbidSp2 = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp2:setContentSize(CCSizeMake(topBg:getContentSize().width,40))
    topForbidSp2:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    topForbidSp2:setAnchorPoint(ccp(0, 0))
    topForbidSp2:setPosition(0,0)
    topForbidSp2:setVisible(false)
    self.bgLayer:addChild(topForbidSp2)

    local vo = acCypwVoApi:getAcVo()
    acCypwVoApi:addTimeDes(self.bgLayer, "cypw_tab1", self.layerNum, 3 , vo.st , vo.et , nil , {sy = G_VisibleSizeHeight - 160,fColor = G_ColorWhite,titleH=60,fsize = G_getLS(22,16),gap = 10},"acCypw_timeDesBg.png",CCRect(15,25,1,1))

    local taskList = acCypwVoApi:getSortTaskList()
    self.tvH=140
    self.tvLen=#taskList
    self.cellWidth = G_VisibleSizeWidth-20
    -- self.cellHeight = 220
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth,G_VisibleSizeHeight-topBg:getContentSize().height-180-30), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(20, 40))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    local desLb = GetTTFLabelWrap(getlocal("ac_hdlz_lb3_v2"),G_getLS(22,16),CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    desLb:setAnchorPoint(ccp(0.5,0))
    desLb:setPosition(ccp(G_VisibleSizeWidth/2,3))
    desLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(desLb)
end

function acCypwTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.tvLen
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.cellWidth,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local taskListIdx = (acCypwVoApi:getSortTaskList())[idx+1]

    local cellW=self.cellWidth - 40
    local cellH=self.tvH-5
    local pic1 = "activity_chunjiepansheng_taskBg.png"
    local pic2 = "achdwy_titleBkg.png"
    local fontColor = G_ColorYellowPro
    if taskListIdx.type=="xf" then
        pic1 = "acCypw_taskBg.png"
        pic2 = "acCypw_titleBkg.png"
        fontColor = G_ColorYellow
    end
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName(pic1, CCRect(10, 10, 1, 1), function () end)
    backSprie:setContentSize(CCSizeMake(cellW, cellH))
    backSprie:setAnchorPoint(ccp(0.5, 0))
    backSprie:setPosition(cellW/2+10,5)
    cell:addChild(backSprie)

    local titleBkg = LuaCCSprite:createWithSpriteFrameName(pic2,function()end)
    titleBkg:setAnchorPoint(ccp(0,1))
    titleBkg:setPosition(2,cellH-2)
    backSprie:addChild(titleBkg)

    local taskName=getlocal("activity_chunjiepansheng_" .. taskListIdx.type .. "_title_v2",{taskListIdx.value1})
    local titleLb = GetTTFLabelWrap(taskName,G_getLS(22,16),CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(10,titleBkg:getContentSize().height*0.5)
    titleBkg:addChild(titleLb)

    local rdTb=FormatItem(taskListIdx.r,true,true)

    for k,v in pairs(rdTb) do
        local icon, iconScale = G_getItemIcon(v, 80, true, self.layerNum)--, nil,nil,nil,nil,nil,true)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(30+(k-1)*90,15)
        cell:addChild(icon)

        local numLabel=GetTTFLabel("x"..FormatNumber(v.num),25)
        numLabel:setAnchorPoint(ccp(1,0))
        numLabel:setPosition(icon:getContentSize().width-10,0)
        icon:addChild(numLabel,1)
        numLabel:setScaleX(0.8/iconScale)
        numLabel:setScaleY(0.8/iconScale)
    end

    
    local finishTb = (acCypwVoApi:getTaskTb())[taskListIdx.index]
    local flag = acCypwVoApi:taskIsFinish( taskListIdx.index )
    local titleStr2=getlocal("schedule_count",{finishTb[2],taskListIdx.limit})
    local fontSize = G_getLS(22,16)
    local btnFontSize = G_getLS(22,16)

    local drawBtn
    local btnScale = 0.8
    local upRechargeNum = acCypwVoApi:taskRechargeNum(taskListIdx.index)
    if flag==3 then
        local finishLb=GetTTFLabelWrap(getlocal("activity_wanshengjiedazuozhan_complete"),fontSize,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        finishLb:setAnchorPoint(ccp(1,0.5))
        finishLb:setPosition(ccp(cellW-30,cellH/2))
        finishLb:setColor(G_ColorEquipGreen)
        backSprie:addChild(finishLb)
    elseif flag==1 then
        local function rewardTiantang()
            PlayEffect(audioCfg.mouseClick)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end

            -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                local function callback()
                    self:refreshUI()
                    if self.parent.acTab2 then
                        self.parent.acTab2:initUp()
                        self.parent.acTab2:refreshUI( )
                    end
                end
                acCypwVoApi:taskSocket( taskListIdx.index,callback ,upRechargeNum ) 
            -- end
        end
        drawBtn=GetButtonItem("ac_common_btn5.png","ac_common_btn6.png","ac_common_btn6.png",rewardTiantang,3,getlocal("ac_anniversary2_btn_get"),btnFontSize)
        drawBtn:setAnchorPoint(ccp(1,0))
        drawBtn:setScale(btnScale)
        local drawMenu=CCMenu:createWithItem(drawBtn);
        drawMenu:setTouchPriority(-(self.layerNum-1)*20-3);
        drawMenu:setPosition(cellW-30,25)
        backSprie:addChild(drawMenu)

        local titleLb2=GetTTFLabel(titleStr2,G_getLS(20,16))
        titleLb2:setAnchorPoint(ccp(0.5,1))
        titleLb2:setPosition(ccp(drawMenu:getPositionX()-drawBtn:getContentSize().width/2*btnScale-5,backSprie:getContentSize().height-5))
        backSprie:addChild(titleLb2)
        titleLb2:setColor(fontColor)

        
        local numLb = GetTTFLabel(getlocal("ac_beerfestival_lab3",{upRechargeNum}),G_getLS(22,16))
        numLb:setAnchorPoint(ccp(0.5,0))
        numLb:setPosition(ccp(drawMenu:getPositionX()-drawBtn:getContentSize().width/2*btnScale,drawMenu:getPositionY()+drawBtn:getContentSize().height*btnScale))
        backSprie:addChild(numLb)
        if upRechargeNum==0 then
            numLb:setVisible(false)
        end
    elseif flag==2 then
        local function goTiantang()
            PlayEffect(audioCfg.mouseClick)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end

            -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if taskListIdx.type == "aj" or taskListIdx.type == "fg" then
                    G_goToDialog2("heroAdjutant", 4, true)
                else
                    G_goToDialog(taskListIdx.type,4,true)
                end
            -- end
        end

        drawBtn=GetButtonItem("ac_common_btn7.png","ac_common_btn8.png","ac_common_btn8.png",goTiantang,3,getlocal("ac_lighttower_tab1_btn2"),btnFontSize)
        drawBtn:setAnchorPoint(ccp(1,0))
        drawBtn:setScale(btnScale)
        local drawMenu=CCMenu:createWithItem(drawBtn);
        drawMenu:setTouchPriority(-(self.layerNum-1)*20-3);
        drawMenu:setPosition(cellW-30,25)
        backSprie:addChild(drawMenu)

        local titleLb2=GetTTFLabel(titleStr2,G_getLS(20,16))
        titleLb2:setAnchorPoint(ccp(0.5,1))
        titleLb2:setPosition(ccp(drawMenu:getPositionX()-drawBtn:getContentSize().width/2*btnScale-5,backSprie:getContentSize().height-5))
        backSprie:addChild(titleLb2)
        titleLb2:setColor(fontColor)
    -- elseif flag==5 then
    --     -- drawBtn=GetButtonItem("common_cy_btn.png","common_cy_btnDown.png","common_cy_btnDown.png",drawFun,3,getlocal("local_war_stage_1"),25)
    --     -- drawBtn:setEnabled(false)
    --     -- local finishLb = GetTTFLabel(getlocal("local_war_stage_1"),fontSize)
    --     local finishLb=GetTTFLabelWrap(getlocal("local_war_stage_1"),fontSize,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    --     finishLb:setAnchorPoint(ccp(1,0.5))
    --     finishLb:setPosition(ccp(cellW-20,cellH/2))
    --     finishLb:setColor(G_ColorEquipGreen)
    --     backSprie:addChild(finishLb)
    -- elseif flag==1 then
    --     local finishLb=GetTTFLabelWrap(getlocal("dailyAnswer_tab1_question_title3"),fontSize,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    --     finishLb:setAnchorPoint(ccp(1,0.5))
    --     finishLb:setPosition(ccp(cellW-20,cellH/2))
    --     finishLb:setColor(G_ColorRed)
    --     backSprie:addChild(finishLb)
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

function acCypwTab1:updateUI()
    local acVo = acCypwVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then
          
        elseif self ~= nil and self.tv ~= nil then
          
        end
    end
end

function acCypwTab1:refreshUI( ... )
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acCypwTab1:tick(  )
    if acCypwVoApi:isToday()==false and self.isToday1==true then
        self.isToday1=false
        
        if self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.cypw then
                acCypwVoApi:updateData(sData.data.cypw)
                acCypwVoApi:refreshTab1()
                if self.tv then
                    local recordPoint = self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                end
                if self.parent.acTab2 then
                    self.parent.acTab2:initUp()
                    self.parent.acTab2:refreshUI( )
                end
            end
        end
        socketHelper:cypw_refresh(realSwitchSubTab)
    end
end

function acCypwTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
