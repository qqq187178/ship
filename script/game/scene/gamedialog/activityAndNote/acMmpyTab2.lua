acMmpyTab2={}

function acMmpyTab2:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
    nc.proItem = {}
    nc.boxNodeArr = {}
	return nc
end	

function acMmpyTab2:dispose()
    self.proItem = {}
    self.boxNodeArr = {}
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acMmpyTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self:initView()
    self:initTableView()
    return self.bgLayer
end

function acMmpyTab2:initView()
    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_SH - 205)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth/2,115)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

    self.vo =  acMmpyVoApi:getAcVo()

    local timeTips=GetTTFLabel(getlocal("activity_timeLabel"),G_getLS(20,16))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(G_SW / 2,G_SH - 165))
    timeTips:setColor(G_ColorBlue)
    self.bgLayer:addChild(timeTips,4)

    local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et - 86400)
    local timeLabel=GetTTFLabel(timeStr,G_getLS(20,16))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2, G_SH - 185))
    self.bgLayer:addChild(timeLabel,4)
    self.timeLabel = timeLabel
    local tb = {paramTb = {},anchorCcp = ccp(1, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 15, G_SH-175), 6, "ac_mmpy_info_v".. self.vo.appear .. "_des",tb)
end

function acMmpyTab2:updateUI()
    self.taskList = acMmpyVoApi:getSortData()
    self.tvNum = #self.taskList
    if self.tv then
        self.tv:reloadData()
    end
end

function acMmpyTab2:initTableView()
    self.taskLayer=CCLayer:create()
    self.taskLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.taskLayer:setPosition(0,0)
    self.bgLayer:addChild(self.taskLayer)

    self.cellHeight = 163
    self.taskList = acMmpyVoApi:getSortData()

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH - 211),nil)
    -- self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,0))
    self.taskLayer:addChild(self.tv)
end

function acMmpyTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgH = self.cellHeight - 5
        local cellIdx = idx + 1
        local cellData = self.taskList[cellIdx]
  
        -- 背景
        -- local cellBg = G_addScale9Sp(cell, ccp(G_SW/2, self.cellHeight-5), "bagItemBg2.png", CCRect(285, 100, 10, 5), CCSizeMake(G_SW-20, self.cellHeight-5), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=1, layerNum=self.layerNum})
        -- G_addSp(cellBg, ccp(G_getW(cellBg),0), "bagItemBg3.png", {anchorCcp=ccp(1,0), childNum=1})
        -- local taskTitleBkg = G_addSp(cellBg, ccp(2, G_getH(cellBg)-3), "ac_zhp_taskTitleBg.png", {anchorCcp=ccp(0, 1), childNum=2})
        -- local bkgW=G_getW(cellBg)
        -- local bkgH=G_getH(cellBg)

        local bkgPic = cellData.type=="gb" and "acSrcx_orderBg2.png" or "acSrcx_orderBg1.png"
        local cellBg = G_addSp(cell,ccp(G_SW/2,self.cellHeight/2),bkgPic,{anchorCcp=ccp(0.5,0.5), noTouch=true})
        --任务状态 当前进度 需要的进度 已完成次数 最大可完成次数
        local taskStatus, taskSchedule,taskNeed,dnum,limit = acMmpyVoApi:checkTaskState(cellData.index)
        
        local canDrawNum = math.floor(taskSchedule / taskNeed)
        -- canDrawNum = math.min(canDrawNum, taskNeed or canDrawNum)

        taskSchedule = math.min(taskSchedule, taskNeed)
        -- local cur =  math.floor((taskSchedule - dnum * taskNeed))
        local parm = {FormatNumber(taskSchedule),FormatNumber(taskNeed)}
       
        local taskName = G_getTaskName(cellData.type, parm)

        if cellData.type and cellData.type == "gb" then
            taskName = getlocal("activity_generalRecall_lb_t1", parm)
        end

        local titleLb = G_addLb(cellBg, ccp(10, G_getH(cellBg)-20), taskName, G_getLS(20, 16), {anchorCcp=ccp(0,0.5), childNum=1})
        if cellData.limit and cellData.limit > 0 then
            local clb = getlocal("ac_hdlz_lb1", {dnum,limit})
            G_addLb(cellBg, ccp(G_getW(cellBg)-100,90),clb, G_getLS(20, 16), {fColor1=ccc3(168,168,168),anchorCcp=ccp(0.5,0.5), childNum=1})
        end

        -- 奖励
        local rd = FormatItem(cellData.reward, nil, true) or {}
        local itemW1 = 90
        local posXTb = G_getIconSequencePosx(1,100,20,#rd)
        for k,v in pairs(rd) do
            local showFangDaJing, touchPriority = G_checkItemIsShowFdj(v)
            G_addItem(cellBg, self.layerNum, ccp(posXTb[k],60), itemW1, v, {showFdj=showFangDaJing, touchNum=touchPriority, anchorCcp=ccp(0,0.5),touchNum=2,isShowNum=true})
        end
        
        local function clickHandler()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if canDrawNum > 0 then
                    local function realSwitchSubTab(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true and sData.data.mmpy then
                            acMmpyVoApi:updateData(sData.data.mmpy)
                            FormatItem2(sData.data.reward, true, true)
                            self:updateUI()
                            G_dadian2("ac_mmpy_task_".. cellData.index, 1)
                            if self.parent and self.parent.refreshRedPoint then
                                self.parent:refreshRedPoint()
                            end
                        end
                    end
                    socketHelper:mmpy_task(cellData.index,canDrawNum,realSwitchSubTab)
                elseif taskStatus == 1 then
                    if cellData.type == "ml" or cellData.type == "md" then
                        if self.parent and self.parent.tabClick then
                            self.parent:tabClick(0)
                            self.parent:tabClickColor(0)
                        end
                    else
                        G_goToDialog(cellData.type, 3, true)
                    end
                end
            end
        end
        local btnStr = getlocal("activity_heartOfIron_goto")
        local btnPic = "newUI_btn5.png"
        local btnClick = true
        if taskStatus == 2 then
            -- if canDrawNum>1 then
            --     btnStr = getlocal("limitBuy2", {canDrawNum})
            -- else
                btnStr = getlocal("daily_scene_get")
            -- end
            btnPic = "newUI_btn6.png"
        elseif taskStatus == 3 then
            btnClick = false
            btnStr = getlocal("activity_hadReward")
        end
        local btnItem = G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg)-20,45), btnStr, btnPic, btnPic, clickHandler, {fsize=G_getLS(20, 18),touchNum=3,anchorCcp=ccp(1,0.5),childNum=1})
        btnItem:setEnabled(btnClick)

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end


