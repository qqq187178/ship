-- 福利折扣 任务页签
acCwzjTab2=commonDialog:new()

function acCwzjTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acCwzjTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    G_ap("public/acXwlk/acXwlkImage")
    G_ap("public/acSrcx/acSrcxImages")

    self:initTableView()
    return self.bgLayer
end

function acCwzjTab2:initTableView()
    local vo = acCwzjVoApi:getAcVo()
    local cfg = acCwzjVoApi:getAcCfg()
    local tvY = 15
    local tvH = G_SH-220
    self.cellHeight = 163
    self.taskList = self:getSortTaskList()
    self.tvNum = #self.taskList

    self.selectRdTb = {}
    local cacheStr=G_getCache("ac_cwzj_task_select_idx"..vo.st or "")
    if cacheStr and cacheStr~="" then
        self.selectRdTb = G_Json.decode(cacheStr)
    end
    

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(G_SW, tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(50)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(self.tv,2)

end

function acCwzjTab2:getSortTaskList()
    local list = G_clone(acCwzjVoApi:getCfg("taskList2"))
    local function sortFunc(a, b)
        if a and b and a.index and b.index then
            local as = acCwzjVoApi:getTaskStatus(a.type)
            local bs = acCwzjVoApi:getTaskStatus(b.type)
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
    return list
end

function acCwzjTab2:eventHandler(handler,fn,idx,cel)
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
        local bkgPic = cellData.type=="gs" and "acSrcx_orderBg2.png" or "acSrcx_orderBg1.png"
        local cellBg = G_addSp(cell,ccp(G_SW/2,self.cellHeight/2),bkgPic,{anchorCcp=ccp(0.5,0.5), noTouch=true})

        local taskSchedule = acCwzjVoApi:getTaskSchedule(cellData.type, cellData.value)
        local taskNeed = cellData.value

        local taskStatus, leftTimes = acCwzjVoApi:getTaskStatus(cellData.type)
        -- 任务描述
        local param3 = "" --cellData.value2 ~= nil and getlocal("acXwlk_task_aicDesc"..cellData.value2) or ""
        if taskStatus == 2 then
            taskSchedule = taskNeed
        end
        local canDrawNum = math.floor(taskSchedule/taskNeed)
        canDrawNum = math.min(canDrawNum, leftTimes or canDrawNum)
        -- taskSchedule = math.min(taskSchedule, taskNeed)
        local parm = {FormatNumber(taskSchedule),FormatNumber(taskNeed),param3}
        if cellData.type=="gs" then
            parm = {taskSchedule,taskNeed,param3}
        end
        local taskName = G_getTaskName(cellData.type, parm)
        local titleLb = G_addLb(cellBg, ccp(20, G_getH(cellBg)-21), taskName, G_getLS(20, 16), {anchorCcp=ccp(0,0.5), childNum=1})

        if cellData.time and cellData.time > 1 and leftTimes then
            local taskNumLb = G_addLb(cellBg, ccp(G_getW(cellBg)-15, G_getPy(titleLb)), getlocal("ac_jsct_task_pro",{leftTimes,cellData.time}), G_getLS(20, 16), {fColor=ccc3(168,168,168),anchorCcp=ccp(1,0.5), childNum=1})
        end

        -- 奖励
        local rd = FormatItem(cellData.r1, nil, true) or {}
        local itemW1 = 90
        local posXTb = G_getIconSequencePosx(1,100,20,#rd)
        for k,v in pairs(rd) do
            local showFangDaJing, touchPriority = G_checkItemIsShowFdj(v)
            G_addItem(cellBg, self.layerNum, ccp(posXTb[k],60), itemW1, v, {showFdj=showFangDaJing, touchNum=touchPriority, anchorCcp=ccp(0,0.5),touchNum=2,isShowNum=true})
        end

        local rd2={}
        if cellData.r2 then
            rd2 = FormatItem(cellData.r2, nil, true)
            local itemW1 = 90
            local rdLen = #rd
            local posXTb = G_getIconSequencePosx(1,100,20,rdLen+#rd2)
            for k,v in pairs(rd2) do
                local showFangDaJing, touchPriority = G_checkItemIsShowFdj(v)
                G_addItem(cellBg, self.layerNum, ccp(posXTb[rdLen+k],60), itemW1, v, {showFdj=showFangDaJing, touchNum=touchPriority, anchorCcp=ccp(0,0.5),touchNum=2,isShowNum=true})
            end
        end

        local function callRefreshFun(taskIdx, selectReward)
            local vo = acCwzjVoApi:getAcVo()
            self.selectRdTb[taskIdx] = selectReward
            local cjson=G_Json.encode(self.selectRdTb)
            G_setCache("ac_cwzj_task_select_idx"..vo.st or "", cjson)
            self:refreshTv()
        end

        if cellData.pool then
            local function clkCellFun3(a,b,c)
                local cfg = acCwzjVoApi:getAcCfg()
                local rdTb = {}
                for k,v in pairs(cellData.pool) do
                    local tb = FormatItem(cfg.reward[v], nil, true)
                    for k2,v2 in pairs(tb) do
                        v2.index = k2
                        table.insert(rdTb, v2)
                    end
                end
                acCwzjVoApi:openTaskSelectGift(self.layerNum+1, cellData.index, rdTb, callRefreshFun)
            end
            if leftTimes==0 then
                -- 领取完成奖励后，不显示可选位置
            elseif self.selectRdTb[cellData.index] then
                local rd3 = self.selectRdTb[cellData.index]
                local itemW1 = 90
                local rdLen = tonumber(#rd+#rd2+1)
                local posXTb = G_getIconSequencePosx(1,100,20,rdLen)

                -- for k,v in pairs(rd3) do
                    local showFangDaJing, touchPriority = G_checkItemIsShowFdj(rd3)
                    local itemIcon=G_addItem(cellBg, self.layerNum, ccp(posXTb[#rd+#rd2+1],60), itemW1, rd3, {showFdj=showFangDaJing, touchNum=touchPriority, anchorCcp=ccp(0,0.5),touchNum=2,isShowNum=true})
                -- end
                local refreshSp = G_addSp(itemIcon, ccp(0, 0), "ac_cwzj_refresh.png", {anchorCcp=ccp(0, 0), layerNum=self.layerNum, touchNum=5, callFun=clkCellFun3})
            else
                local rdLen = tonumber(#rd+#rd2+1)
                local posXTb = G_getIconSequencePosx(1,100,20,rdLen)
                local bkg = G_addSp(cellBg, ccp(posXTb[rdLen]+50,60), "iconBg_blue.png", {anchorCcp=ccp(0.5, 0.5)})
                bkg:setScale(90/G_getW(bkg))
                local plusSp = G_addSp(bkg, ccp(G_getW(bkg)*0.5, G_getH(bkg)*0.5), "ac_cwzj_plus.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=5, callFun=clkCellFun3})
                local refreshSp = G_addSp(bkg, ccp(0, 0), "ac_cwzj_refresh.png", {anchorCcp=ccp(0, 0), layerNum=self.layerNum, touchNum=5, callFun=clkCellFun3})

                -- 忽隐忽现
                local fade1 = CCFadeTo:create(1,55)
                local fade2 = CCFadeTo:create(1,255)
                local seq = CCSequence:createWithTwoActions(fade1,fade2)
                local repeatEver = CCRepeatForever:create(seq)
                plusSp:runAction(repeatEver)
            end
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
                    local function requestCallBack(fn,data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true then
                            acCwzjVoApi:getAcVo():updateSpecialData(sData.data.cwzj)
                            FormatItem2(sData.data.cwzj.reward, true, true)
                            self:refreshTv()

                        end
                    end
                    if cellData.pool then
                        if self.selectRdTb[cellData.index] then
                            -- 这里有个问题，任务列表拆成了2个，后端是1个，tasklist1里面是元taskList里的第一个任务，这里是tasklist2发给后端的任务下标需要+1
                            socketHelper:cwzj_task(cellData.index+1, 1, {self.selectRdTb[cellData.index].index}, requestCallBack)
                            G_dadian2("ac_cwzj_task_"..cellData.index, 1)
                        else
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qhpd_lb7"),30)
                        end
                    else
                        G_dadian2("ac_cwzj_task_"..cellData.index, canDrawNum)
                        socketHelper:cwzj_task(cellData.index+1, canDrawNum, nil, requestCallBack)
                    end
                elseif taskStatus == 0 then
                    if string.sub(cellData.type, 0, 2)=="cw" then
                        if self.parent then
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
        if taskStatus == 1 then
            btnStr = getlocal("daily_scene_get")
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

function acCwzjTab2:refreshTv()
    if self.parent and  self.parent:checkCanRefresh() == true then
        G_showLoginLoading()
        self.taskList = self:getSortTaskList()
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
        G_cancleLoginLoading()
    end
end

function acCwzjTab2:updateUI()
    self:refreshTv()
end

function acCwzjTab2:dispose()
    G_rp("public/acXwlk/acXwlkImage")
    G_rp("public/acSrcx/acSrcxImages")
    self.layerNum = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

