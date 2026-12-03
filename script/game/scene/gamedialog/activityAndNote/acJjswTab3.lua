acJjswTab3=commonDialog:new()

function acJjswTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acJjswTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    G_ap("public/acXwlk/acXwlkImage")
    G_ap("public/acSrcx/acSrcxImages")

    self:initTableView()
    return self.bgLayer
end

function acJjswTab3:initTableView()
    local vo = acJjswVoApi:getAcVo()
    local cfg = acJjswVoApi:getAcCfg()
    local tvY = 15
    local tvH = G_SH-220
    self.cellHeight = 163
    self.taskList = self:getSortTaskList()
    self.tvNum = #self.taskList

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(G_SW, tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(50)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(self.tv,2)

    G_addLb(self.bgLayer, ccp(G_SW*0.5, 35), getlocal("ac_hdlz_lb3_v3"), G_getLS(20, 16), {anchorCcp=ccp(0.5,0.5), childNum=11, fColor=G_ColorYellow})
end

function acJjswTab3:getSortTaskList()
    local list = G_clone(acJjswVoApi:getAcCfg("task")[2])
    local function sortFunc(a, b)
        if a and b and a.index and b.index then
            local as = acJjswVoApi:getTaskStatus(2, a)
            local bs = acJjswVoApi:getTaskStatus(2, b)
            as = (as + 1) % 3
            bs = (bs + 1) % 3
            if as == bs then
                return a.index < b.index
            else
                return as > bs
            end
        end
        return false
    end
    table.sort(list, sortFunc)
    local list2 = G_clone(acJjswVoApi:getAcCfg("task")[1])
    for k,v in pairs(list) do
        table.insert(list2, v)
    end
    return list2
end

function acJjswTab3:eventHandler(handler,fn,idx,cel)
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
        local bkgPic = cellData.task=="gb" and "acSrcx_orderBg2.png" or "acSrcx_orderBg1.png"
        local cellBg = G_addSp(cell,ccp(G_SW/2,self.cellHeight/2),bkgPic,{anchorCcp=ccp(0.5,0.5), noTouch=true})
        local taskNeed = cellData.value1
        local taskStatus, leftTimes, taskSchedule = acJjswVoApi:getTaskStatus(idx==0 and 1 or 2, cellData)
        -- 任务描述
        if taskStatus == 2 then
            taskSchedule = taskNeed
        end
        local canDrawNum = math.floor(taskSchedule/taskNeed)
        canDrawNum = math.min(canDrawNum, leftTimes or canDrawNum)
        taskSchedule = math.min(taskSchedule, taskNeed)
        local parm = {FormatNumber(taskSchedule),FormatNumber(taskNeed)}
        local taskName = G_getTaskName(cellData.task, parm)
        local titleLb = G_addLb(cellBg, ccp(20, G_getH(cellBg)-21), taskName, G_getLS(20, 16), {anchorCcp=ccp(0,0.5), childNum=1})

        if cellData.time and cellData.time > 0 and leftTimes then
            G_addLb(cellBg, ccp(G_getW(cellBg)-15, G_getPy(titleLb)), getlocal("ac_jsct_task_pro",{leftTimes,cellData.time}), G_getLS(20, 16), {fColor=ccc3(168,168,168),anchorCcp=ccp(1,0.5), childNum=1})
        end

        -- 奖励
        local rd = FormatItem(cellData.r, nil, true) or {}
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
                        if ret==true and sData.data.jjsw then
                            acJjswVoApi:updateData(sData.data.jjsw)
                            FormatItem2(sData.data.reward, true, true)
                            self:refreshTv()
                            G_dadian2("acjjsw_task_"..((idx==0 and 1 or 2).."_"..cellData.index), 1)
                        end
                    end
                    socketHelper:jjsw_reward(idx==0 and 1 or 2, cellData.index, canDrawNum, realSwitchSubTab)
                elseif taskStatus == 0 then
                    G_goToDialog(cellData.task, 3, true)
                end
            end
        end
        local btnStr = getlocal("activity_heartOfIron_goto")
        local btnPic = "newUI_btn5.png"
        local btnClick = true
        if taskStatus == 1 then
            if canDrawNum>1 then
                btnStr = getlocal("ac_redbagback_lb5", {canDrawNum})
            else
                btnStr = getlocal("daily_scene_get")
            end
            btnPic = "newUI_btn6.png"
        elseif taskStatus == 2 then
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

function acJjswTab3:refreshTv()
    if self.parent and  self.parent:checkCanRefresh() == true and self.tv then
        G_showLoginLoading()
        self.taskList = self:getSortTaskList()
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
        G_cancleLoginLoading()
    end
end

function acJjswTab3:updateUI()
    self:refreshTv()
end

function acJjswTab3:dispose()
    G_rp("public/acXwlk/acXwlkImage")
    G_rp("public/acSrcx/acSrcxImages")
    self.layerNum = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

