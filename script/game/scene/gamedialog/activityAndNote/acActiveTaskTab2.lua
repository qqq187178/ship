acActiveTaskTab2=commonDialog:new()

function acActiveTaskTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acActiveTaskTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acActiveTaskTab2:sortTaskList()
    local acCfg = acActiveTaskVoApi:getCfg()
    local vo = acActiveTaskVoApi:getAcVo()
    local temp1 = {}
    local temp2 = {}
    self.taskList = {}

    for k, v in pairs(acCfg.taskList[2]) do
        local num1 = vo.task2[k][1] - vo.task2[k][2]*v.value--进度
        local num2 = v.value--要求目标
        if num1 > num2 then
            num1 = num2
        end
        if num1 < 0 then
            num1 = 0
        end

        if vo and vo.task2 and vo.task2[k][2] >= v.limit then
            table.insert(temp2,v)
        elseif num1 >= num2 then
            table.insert(self.taskList,v)
        else
            table.insert(temp1,v)
        end
    end

    for k, v in pairs(temp1) do
        table.insert(self.taskList,v)
    end

    for k, v in pairs(temp2) do
        table.insert(self.taskList,v)
    end

end

function acActiveTaskTab2:initTableView()
    local acCfg = acActiveTaskVoApi:getCfg()
    local vo = acActiveTaskVoApi:getAcVo()
    self.openTime = base.serverTime

    self:sortTaskList()

    for k, v in pairs(acCfg.taskList[2]) do
        if v.isReset and v.isReset == 1 then
            G_addLb(self.bgLayer, ccp(G_SW/2,G_SH-385), getlocal("ac_hdlz_lb3"), G_getLS(20,16), {anchorCcp=ccp(0.5,1),fColor=G_ColorYellowPro})
            break
        end
    end
    
    local len=#acCfg.taskList[2]
    local cellH=150
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), self.layerNum, CCSizeMake(G_SW, G_SH-420), callFun, callFun2, cellH, len)
end

function acActiveTaskTab2:tvHandler(cell,idx,cellH)
    local acCfg = acActiveTaskVoApi:getCfg()
    local vo = acActiveTaskVoApi:getAcVo()
    local curTaskCfg = self.taskList[idx+1]
    local taskLimit = 9999
    if curTaskCfg.limit then
        taskLimit = curTaskCfg.limit
    end
    local bgstr = "acCND21_cellBg.png"
    if vo and vo.acCfg.version == 2 then
        bgstr = "acCND21_cellBg_v2.png"
    elseif vo and vo.acCfg.version == 4 then
        bgstr = "acCND21_cellBg_v4.png"
    elseif vo and vo.acCfg.version == 5 then
        bgstr = "acCND21_cellBg_v5.png"
    elseif vo and vo.acCfg.version == 6 then
        bgstr = "acCND21_cellBg_v6.png"
    elseif vo and vo.acCfg.version == 7 then
        bgstr = "acCND21_cellBg_v7.png"
    elseif vo and vo.acCfg.version == 8 then
        bgstr = "acCND21_cellBg_v8.png"
    elseif vo and vo.acCfg.version >= 9 then
        bgstr = "acCND21_cellBg_v"..vo.acCfg.version..".png"
    end
    local backSprie=G_addSp(cell, ccp(G_SW/2,cellH/2), bgstr, {anchorCcp=ccp(0.5,0.5)})

    --任务文本
    local num1 = vo.task2[curTaskCfg.index][1] - vo.task2[curTaskCfg.index][2]*curTaskCfg.value--进度
    local num2 = curTaskCfg.value--要求目标
    if num1 > num2 or (vo and vo.task2 and vo.task2[curTaskCfg.index][2] >= taskLimit) then
        num1 = num2
    end
    if num1 < 0 then
        num1 = 0
    end
    local params = {FormatNumber(num1),FormatNumber(num2)}
    if curTaskCfg.type == "cj3" then
        params = {FormatNumber(num2),curTaskCfg.value2,FormatNumber(num1)}
    end
    if curTaskCfg.type == "sc" then
        params = {FormatNumber(num1),FormatNumber(num2),curTaskCfg.quality}
    end
    if curTaskCfg.type == "jg" then
        params = {FormatNumber(num1),FormatNumber(num2)}
    end
    if curTaskCfg.type == "zw" then
        params = {FormatNumber(num1) .. "/" .. curTaskCfg.value,getlocal("alienArms_shipColor"..curTaskCfg.quality)}
    end
    local taskStr = G_getTaskName(curTaskCfg.type,params)
    G_addLb(backSprie, ccp(15, G_getH(backSprie)-14), taskStr, G_getLS(20,16), {anchorCcp=ccp(0,0.5)})

    --奖励内容
    local rewardTb = FormatItem(curTaskCfg.r,nil,true)
    local curX = 15
    local itemW = 80
    for k, v in pairs(rewardTb) do
        local item = G_addItem(backSprie, self.layerNum, ccp(curX,12), itemW, v, {anchorCcp=ccp(0,0),isShowNum=true})
        if v.type=="p" then
            G_showPropDetail2(v.key,item,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-4)--宝箱
        end
        curX = curX + 10 + itemW
    end

    --领取前往按钮
    local function getReward()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.activeTask then
                acActiveTaskVoApi:updateData(sData.data.activeTask) 

                if sData.data.activeTask.rewards then
                    FormatItem2(sData.data.activeTask.rewards, true, true)
                end
                -- G_dadian2("ac_rcxl3_task_"..(curTaskCfg.index),1)
                self.parent:update()
            end
        end
        socketHelper:activeTask_task(2,curTaskCfg.index,realSwitchSubTab)
    end

    local function goto()
        G_goToDialog(curTaskCfg.type, self.layerNum, true)
    end

    local btnStr = getlocal("ac_zjzb_lb8")
    local btnPic = "newUI_btn1.png"
    local btnCallFun = goto
    local btnEnable = true
    

    if vo and vo.task2 and vo.task2[curTaskCfg.index][2] >= taskLimit then
        btnStr = getlocal("activity_hadReward")
        btnPic = "newUI_btn3.png"
        btnCallFun = getReward
        btnEnable = false
    elseif num1 >= num2 then
        btnStr = getlocal("daily_scene_get")
        btnPic = "newUI_btn3.png"
        btnCallFun = getReward
        btnEnable = true
    end

    local taskBtn = G_addBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-20,G_getH(backSprie)/2), btnStr, btnPic, btnPic, btnCallFun, {anchorCcp=ccp(1,0.5),enabled=btnEnable})
    if curTaskCfg.limit and curTaskCfg.limit > 1 then
        G_addLb(taskBtn, ccp(G_getW(taskBtn)/2,G_getH(taskBtn)+5), (curTaskCfg.limit-vo.task2[curTaskCfg.index][2]).."/"..curTaskCfg.limit, G_getLS(20,18), {anchorCcp=ccp(0.5,0)})
    end

end

function acActiveTaskTab2:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    local vo = acActiveTaskVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then
            if self:checkCanRefresh() == true then
                --在此刷新
                self:sortTaskList()
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acActiveTaskTab2:tick()
    if G_isToday(self.openTime) == false then
        self.openTime = base.serverTime
        self.parent:update()
    end
end

function acActiveTaskTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
