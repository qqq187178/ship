acZsbbxTab2=commonDialog:new()

function acZsbbxTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acZsbbxTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acZsbbxTab2:initTableView()
    local vo = acZsbbxVoApi:getAcVo()

    --屏蔽层
    local topForbidBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    topForbidBg2:setTouchPriority(-(self.layerNum-1)*20-3)
    topForbidBg2:setContentSize(CCSizeMake(G_SW,291+80))
    topForbidBg2:setVisible(false)
    topForbidBg2:setAnchorPoint(ccp(1,1))
    topForbidBg2:setPosition(G_SW,G_SH)--150
    self.bgLayer:addChild(topForbidBg2,6)

    --tv容器
    self.cellH=150
    self.tvLen=#vo.acCfg.taskList
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,30), self.layerNum, CCSizeMake(G_SW, G_SH-30-291-90), callFun, callFun2, self.cellH, self.tvLen)

    local positionLb = G_addLb(self.bgLayer, ccp(G_SW/2, 5), getlocal("ac_hdlz_lb3"), G_getLS(20,16), {anchorCcp=ccp(0.5,0)})

end

function acZsbbxTab2:tvHandler(cell,idx,cellH)
    local vo = acZsbbxVoApi:getAcVo()
    idx = idx + 1
    local taskIdx = {}
    local tempTb1 = {}--已完成可领取的任务idx
    local tempTb2 = {}--未完成的任务idx
    local tempTb3 = {}--已领取的任务idx
    for k, v in pairs(vo.task) do
        if v[2] ~= 0 then
            table.insert(tempTb3, k)
        else
            if v[1] >= vo.acCfg.taskList[k].taskPara1 then
                table.insert(tempTb1, k)
            else
                table.insert(tempTb2, k)
            end
        end
    end
    local function tableConcat(a,b)
        for k, v in pairs(b) do
            table.insert(a, v)
        end
    end
    tableConcat(taskIdx,tempTb1)
    tableConcat(taskIdx,tempTb2)
    tableConcat(taskIdx,tempTb3)

    local curTask = vo.acCfg.taskList[taskIdx[idx]]
    local taskPro = vo.task[taskIdx[idx]][1]
    local taskState = 1 --1 可完成 2 可领取 3 已领取
    local storeItem = FormatItem(vo.acCfg.saveProp)[1]
    if (vo.task[taskIdx[idx]][2] ~= 0) or (math.floor((base.serverTime-vo.st)/24/3600)+1 > vo.acCfg.storeDays)  then
        taskState = 3
    elseif (taskPro >= curTask.taskPara1) then
        taskState = 2
    end

    local cellBkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_zsbbx_taskBkg.png",CCRect(30, 30, 1, 1),function()end)
    cellBkg:setContentSize(CCSizeMake(G_SW-10,140))
    cellBkg:setAnchorPoint(ccp(0.5,0))
    cellBkg:setPosition(G_SW/2,5)--150 
    cell:addChild(cellBkg)
    local tStrBkg = G_addSp(cellBkg, ccp(5,G_getH(cellBkg)-5), "ac_zsbbx_taskName.png", {anchorCcp=ccp(0,1)})

    local taskStr = G_getTaskName(curTask.taskType,{FormatNumber(taskPro),FormatNumber(curTask.taskPara1)},"",nil)
    local taskName = G_addLb(tStrBkg, ccp(5,G_getH(tStrBkg)/2), taskStr, G_getLS(20,16), {anchorCcp=ccp(0,0.5)})

    --任务按钮
    local btnPic = "BtnOkSmall.png"
    local btnPicDown = "BtnOkSmall_Down.png"
    local btnStr = getlocal("activity_heartOfIron_goto")
    local btnEnable = true
    if curTask.taskType == "dl2" then
        btnStr = getlocal("local_war_incomplete")
        btnEnable = false
    end
    if taskState == 2 then
        btnPic = "BtnRechargeSmall.png"
        btnPicDown = "BtnRechargeSmall_Down.png"
        btnStr = getlocal("daily_scene_get")
        btnEnable = true
    elseif taskState == 3 then
        btnStr = getlocal("activity_hadReward")
        btnEnable = false
    end

    local function taskBtn()
        if taskState == 1 then
            if curTask.taskType ~= "sd" then
                G_goToDialog(curTask.taskType, self.layerNum, true)
            else
                self.parent:tabClick(0)
            end
        elseif taskState == 2 then
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.zsbbx then
                    acZsbbxVoApi:updateData(sData.data.zsbbx) 
                    self.parent:update()
                    FormatItem2(curTask.r,false,true)
                    G_dadian2("ac_zzbbx_task_"..taskIdx[idx],1)
                end
            end
            socketHelper:zsbbx_task(taskIdx[idx],realSwitchSubTab)
        elseif taskState == 3 then
            return
        end
    end

    if (math.floor((base.serverTime-vo.st)/24/3600)+1 <= vo.acCfg.storeDays) then
        G_addBtn(cellBkg, self.layerNum, ccp(G_getW(cellBkg)-10,G_getH(cellBkg)/2), btnStr, btnPicDown, btnPic, taskBtn, {enabled=btnEnable,anchorCcp=ccp(1,0.5)})
    end

    --任务奖励
    local taskReward = FormatItem(curTask.r,nil,true)
    local posX = 10
    local posY = 10
    local iconW = 85
    for k, v in pairs(taskReward) do
        local rewardItem = G_addItem(cellBkg, self.layerNum, ccp(posX,posY), iconW, v, {isHideHasNum=true,anchorCcp=ccp(0,0),addDesc=nil})
        posX = posX + 10 + iconW
        local numBg = G_addSp(rewardItem, ccp(G_getW(rewardItem),0), "acZsbbx_numBg.png", {anchorCcp=ccp(1,0),scaleY=0.8})
        local lb = G_addLb(numBg, ccp(G_getW(numBg)-5,G_getH(numBg)/2), "x"..v.num, 18, {anchorCcp=ccp(1,0.5)})
        lb:setScaleY(1/0.8)
    end
end

function acZsbbxTab2:updateUI()
    local vo = acZsbbxVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then
            if acZsbbxTab2:checkCanRefresh() == true then
                --在此刷新
                if self.tv ~= nil then
                    local recordPoint=self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                end
            end
        end
    end
end

function acZsbbxTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
