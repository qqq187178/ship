acZjzbTab2=commonDialog:new()

function acZjzbTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acZjzbTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acZjzbTab2:initTableView()
    local vo=acZjzbVoApi:getAcVo()
    local acVo=acZjzbVoApi:getAcVo()
    local cfg=vo.acCfg

    local titleW = G_VisibleSizeWidth-20
    local titleH = 150
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(50,40,1,1),function () end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titleH))
    backSprie:setPosition(ccp(10, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titleH -10))
    backSprie:addChild(timeTime,3)
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titleH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,60),getlocal("ac_zjzb_tab2_desc"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    -- local function touch(tag,object)
    --     local sd=smallDialog:new()
    --     local tabStr={"\n",getlocal("ac_hdlz_tab2_info2"),"\n",getlocal("ac_hdlz_tab2_info1")}
    --     local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
    --     sceneGame:addChild(dialogLayer,self.layerNum+1)
    --     dialogLayer:setPosition(ccp(0,0))
    -- end
    -- local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    -- menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    -- local menuDesc=CCMenu:createWithItem(menuItemDesc)
    -- menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    -- menuDesc:setPosition(ccp(titleW - 50, titleH - 35))
    -- backSprie:addChild(menuDesc,1)

    local addH=0
    for k1,v1 in pairs(cfg.taskList) do
        addH=addH+40
        for k2,v2 in pairs(v1) do
            addH=addH+50
        end
    end
    self.tvH=addH
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 320 - 30), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, 30))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acZjzbTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acZjzbVoApi:getAcVo()
    local cfg=vo.acCfg
    local curY=self.tvH
    local bigH=40
    local smallH=50
    local numTb=vo.p or {0,0,0}

    for k1,v1 in pairs(cfg.taskList) do
        curY=curY-10
        local titleBkg=CCSprite:createWithSpriteFrameName("ac_zjzb_titleBkg"..k1..".png")
        titleBkg:setAnchorPoint(ccp(0.5,1))
        -- titleBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, bigH))
        titleBkg:setPosition(G_VisibleSizeWidth*0.5, curY)
        cell:addChild(titleBkg)

        local titleLb = GetTTFLabel(getlocal("ac_zjzb_lb"..k1,{numTb[k1]}),22)
        titleLb:setAnchorPoint(ccp(0.5, 0.5))
        titleLb:setPosition(titleBkg:getContentSize().width*0.5, titleBkg:getContentSize().height*0.5)
        titleBkg:addChild(titleLb)

        curY=curY-bigH

        for k2,v2 in pairs(v1) do
            local contentBkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
            contentBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 30, smallH))
            contentBkg:setAnchorPoint(ccp(0, 1))
            contentBkg:setPosition(15,curY)
            cell:addChild(contentBkg)
            contentBkg:setOpacity(0)

            local lineSp =LuaCCScale9Sprite:createWithSpriteFrameName("ac_ryml_img2.png",CCRect(39, 1, 1, 1),function()end)
            lineSp:setContentSize(CCSizeMake(600,lineSp:getContentSize().height))
            lineSp:setAnchorPoint(ccp(0.5,0))
            lineSp:setPosition(contentBkg:getContentSize().width*0.5,0)
            contentBkg:addChild(lineSp)

            local centerY=contentBkg:getContentSize().height*0.5
            local taskCfg=cfg.taskList[k1][k2]
            local curNum=vo.task[k1][k2][2]
            local maxNum=taskCfg.limit
            local curPro=vo.task[k1][k2][1]
            local maxPro=taskCfg.num
            curPro=curPro%maxPro
            if curNum>=maxNum then
                curPro=maxPro
            end

            local limitLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{curNum,maxNum}),22)
            limitLb:setAnchorPoint(ccp(0, 0.5))
            limitLb:setPosition(10, centerY)
            contentBkg:addChild(limitLb)

            local taskLb = GetTTFLabelWrap(G_getTaskName(taskCfg.type,{curPro,maxPro}), G_getLS(22,18), CCSizeMake(360, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            taskLb:setAnchorPoint(ccp(0, 0.5))
            taskLb:setPosition(80, centerY)
            contentBkg:addChild(taskLb)

            local jifenLb = GetTTFLabel(getlocal("ac_zjzb_lb4",{taskCfg.score}),22)
            jifenLb:setAnchorPoint(ccp(1, 0.5))
            jifenLb:setPosition(contentBkg:getContentSize().width-10, centerY)
            contentBkg:addChild(jifenLb)

            curY=curY-smallH
        end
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

function acZjzbTab2:updateUI()
    local acVo = acZjzbVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acZjzbTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
