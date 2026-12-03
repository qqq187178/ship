acQbqqTab2={}

function acQbqqTab2:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
    nc.proItem = {}
    nc.boxNodeArr = {}
	return nc
end	

function acQbqqTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    G_ap("public/acSrcx/acSrcxImages")
    self:initView()
    self:initTableView()
    return self.bgLayer
end

function acQbqqTab2:initView()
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

    self.vo= acQbqqVoApi:getAcVo()
    -- self.banner = G_addSp(self.bgLayer, ccp(0,0), "ac_fshh_boxf.png", {childNum = 1,anchorCcp=ccp(0,0)})
end

function acQbqqTab2:updateUI()
    self.taskList = acQbqqVoApi:getSortData()
    self.tvNum = #self.taskList
    if self.tv then
        self.tv:reloadData()
    end
end

function acQbqqTab2:initTableView()
    self.taskLayer=CCLayer:create()
    self.taskLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.taskLayer:setPosition(0,0)
    self.bgLayer:addChild(self.taskLayer)

    self.cellHeight = 163
    self.taskList = acQbqqVoApi:getSortData()

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH - 211),nil)
    -- self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setPosition(ccp(0,0))
    self.taskLayer:addChild(self.tv)
end

function acQbqqTab2:eventHandler(handler,fn,idx,cel)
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
        local bkgPic = cellData.type=="lc" and "acSrcx_orderBg2.png" or "acSrcx_orderBg1.png"
        local cellBg = G_addSp(cell,ccp(G_SW/2,self.cellHeight/2),bkgPic,{anchorCcp=ccp(0.5,0.5), noTouch=true})
        --任务状态 当前进度 需要的进度 已完成次数 最大可完成次数
        local taskStatus, taskSchedule,taskNeed,dnum,limit = acQbqqVoApi:checkTaskState(cellData.index)
        
        local canDrawNum = math.floor(taskSchedule / taskNeed)
        -- canDrawNum = math.min(canDrawNum, taskNeed or canDrawNum)

        -- taskSchedule = math.min(taskSchedule, taskNeed)
        -- local cur =  math.floor((taskSchedule - dnum * taskNeed))
        local parm = {FormatNumber(taskSchedule),FormatNumber(taskNeed)}
        if cellData.type and cellData.type == "qbp" then
            parm = {getlocal("ac_qbqq_qb_quality" .. cellData.para1),FormatNumber(taskSchedule),FormatNumber(taskNeed)}
        end
        local taskName = G_getTaskName(cellData.type, parm)
        local titleLb = G_addLb(cellBg, ccp(20, G_getH(cellBg)-21), taskName, G_getLS(20, 16), {anchorCcp=ccp(0,0.5), childNum=1})
        if cellData.limit and cellData.limit > 0 then
            G_addLb(cellBg, ccp(G_getW(cellBg)-98,105),dnum .. "/" .. limit , G_getLS(20, 16), {fColor1=ccc3(168,168,168),anchorCcp=ccp(0.5,0.5), childNum=1})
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
                        if ret==true and sData.data.qbqq then
                            acQbqqVoApi:updateData(sData.data.qbqq)
                            FormatItem2(sData.data.qbqq.reward, true, true)
                            self:updateUI()
                            G_dadian2("ac_qbqq_task_".. cellData.index, 1)
                            if self.parent and self.parent.refreshRedPoint then
                                self.parent:refreshRedPoint()
                            end
                        end
                    end
                    socketHelper:qbqq_receive(cellData.index,realSwitchSubTab)
                elseif taskStatus == 1 then
                    if cellData.type == "qbp" then
                        if self.parent and self.parent.tabClick then
                            self.parent:tabClick(0)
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
            if canDrawNum>1 then
                btnStr = getlocal("ac_redbagback_lb5", {canDrawNum})
            else
                btnStr = getlocal("daily_scene_get")
            end
            btnPic = "newUI_btn6.png"
        elseif taskStatus == 3 then
            btnClick = false
            btnStr = getlocal("activity_hadReward")
        end
        local btnItem = G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg)-20,60), btnStr, btnPic, btnPic, clickHandler, {touchNum=3,anchorCcp=ccp(1,0.5),childNum=1})
        btnItem:setEnabled(btnClick)

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function acQbqqTab2:dispose()
    self.proItem = {}
    self.boxNodeArr = {}
    G_rp("public/acSrcx/acSrcxImages")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
