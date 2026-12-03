acHygdTab2=commonDialog:new()

function acHygdTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acHygdTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acHygdTab2:refreshTaskList()
    local vo=acHygdVoApi:getAcVo()
    local cfg = acHygdVoApi:getCfg()
    self.taskList={}
    
    for k, v in pairs(cfg.taskList) do
        local temp1={}
        local temp2={}
        local temp3={}
        self.numBg[k]:setVisible(false)
        for m, n in pairs(v) do
            local taskPro = vo.task[k][m][1] -- 任务进度
            if vo.task[k][m][2] == 1 then
                table.insert(temp3,n)
            elseif taskPro < n.value1 then
                table.insert(temp2,n)
            else
                self.numBg[k]:setVisible(true)
                table.insert(temp1,n)
            end
        end
        for m, n in pairs(temp2) do
            table.insert(temp1,n)
        end
        for m, n in pairs(temp3) do
            table.insert(temp1,n)
        end
        self.taskList[k]=temp1
    end
end

function acHygdTab2:initTableView()
    G_addSp_noPlist(self.bgLayer, "public/acHygd/ac_hygd_banner2.jpg", ccp(G_SW/2,G_SH-150), {anchorCcp=ccp(0.5,1)})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 15, G_SH-170), 2, "ac_hygd_info2_",{anchorCcp=ccp(1,0.5), touchNum=7, scale=1,paramTb={}, childNum=99999})

    -- 任务数据
    self.curDay = acHygdVoApi:getCurDay() -- 当前展示第几天
    local cfg = acHygdVoApi:getCfg()
    if self.curDay > #cfg.taskList then
        self.curDay = #cfg.taskList
    end
    self.dayBtn = {}
    self.dayLb = {}
    self.numBg={}
    local btnPos = {ccp(G_SW/2-214,G_SH-400),ccp(G_SW/2-107,G_SH-400),ccp(G_SW/2,G_SH-400),ccp(G_SW/2+107,G_SH-400),ccp(G_SW/2+214,G_SH-400)}

    for i = 1, 5, 1 do
        local function dayBtnFun()
            if i <= acHygdVoApi:getCurDay() then
                self.curDay = i
                self:updateUI(true)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jntt_lb4",{i}),30)
            end
        end
        self.dayBtn[i] = GetButtonItem("ac_hygd_dayBg2.png","ac_hygd_dayBg1.png","ac_hygd_dayBg1.png",dayBtnFun,nil,nil,nil,nil,nil,nil,nil,true)
        local moveMenu=CCMenu:createWithItem(self.dayBtn[i])
        moveMenu:setPosition(btnPos[i])
        moveMenu:setTouchPriority(-(self.layerNum-1)*20-7)
        self.bgLayer:addChild(moveMenu)
        self.numBg[i] = G_addSp(self.dayBtn[i], ccp(60, 60), "NumBg.png", {anchorCcp=ccp(0, 0), scale=1})
        self.dayLb[i] = G_addLb(self.dayBtn[i], getCenterPoint(self.dayBtn[i]), getlocal("ac_jntt_lb5",{i}), G_getLS(20,14), {anchorCcp=ccp(0.5,0.5)})
    end
    self:refreshTaskList()

    local cellH = 135
    local len=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    local function lenFun()
        return #cfg.taskList[self.curDay]
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,10), self.layerNum, CCSizeMake(G_SW, G_SH-500), callFun, callFun2, cellH, len, {getLenFun=lenFun})
end

function acHygdTab2:tvHandler(cell,idx,cellH)
    local vo=acHygdVoApi:getAcVo()
    for k, v in pairs(self.dayBtn) do
        if k == self.curDay then
            v:setEnabled(false)
            self.dayLb[k]:setColor(ccc3(253,239,190))
        else
            v:setEnabled(true)
            self.dayLb[k]:setColor(ccc3(145,184,199))
        end
    end
    local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("newCellBg_gray1.png",CCRect(13, 13, 1, 1),function ()end)
    backSprite:setContentSize(CCSizeMake(G_SW-20, 125))
    backSprite:setAnchorPoint(ccp(0.5,0.5))
    backSprite:setPosition(G_SW/2,cellH/2)
    cell:addChild(backSprite)
    G_addSp(backSprite, ccp(5,G_getH(backSprite)-5), "newTextBg_gray.png", {anchorCcp=ccp(0,1),childNum=0})

    local cfg = acHygdVoApi:getCfg()
    local taskIndex = idx + 1
    local taskCfg = self.taskList[self.curDay][taskIndex]
    -- 任务名字
    local taskName = G_getTaskName(taskCfg.task,{FormatNumber(vo.task[self.curDay][taskCfg.index][1]),FormatNumber(taskCfg.value1),taskCfg.value2})
    local taskNameLb = G_addWrapLb(backSprite, ccp(15, G_getH(backSprite) - 20), taskName, G_getLS(20,14), G_getW(backSprite) - 10, {anchorCcp=ccp(0, 0.5), lbType="left"})

    --任务奖励
    local posX = 10
    for k, v in pairs(FormatItem(taskCfg.r,nil,true)) do
        G_addItem(backSprite, self.layerNum, ccp(posX,15), 65, v, {anchorCcp=ccp(0,0),isShowNum=true})
        posX = posX + 75
    end

    local function goto()
        if taskCfg.task == "xf" then
            self.parent:close()
        else
            G_goToDialog(taskCfg.task, self.layerNum + 1, true)
        end
    end
    local function getReward()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.hygd then
                acHygdVoApi:updateData(sData.data.hygd) 
                FormatItem2(sData.data.hygd.rewards, true, true)
                self.parent:update()
                self:updateUI()
            end
        end
        socketHelper:hygd_getTaskReward(self.curDay,taskCfg.index,realSwitchSubTab)
    end
    local btnStr = getlocal("daily_scene_get")
    local btnPic = "newUI_btn2.png"
    local btnFun = getReward
    local enable = true
    if (vo.task[self.curDay][taskCfg.index][2] == 1) or (taskCfg.task == "login" and vo.task[self.curDay][taskCfg.index][1] < taskCfg.value1) then
        enable = false
    elseif vo.task[self.curDay][taskCfg.index][1] < taskCfg.value1 then
        btnStr = getlocal("activity_heartOfIron_goto")
        btnPic = "newUI_btn1.png"
        btnFun = goto
        enable = true
    end
    G_addBtn(cell, self.layerNum+1, ccp(G_SW-20,cellH/2), btnStr, btnPic, btnPic, btnFun,{anchorCcp=ccp(1,0.5),touchNum=15,childNum=9,enabled=enable})
end

function acHygdTab2:updateUI(clickTab)
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    self:refreshTaskList()
    if clickTab == true then
        self.tv:reloadData()
    else
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acHygdTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
