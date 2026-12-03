acYfqhTab2=commonDialog:new()

function acYfqhTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acYfqhTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local vo = acYfqhVoApi:getAcVo()
    local acCfg = acYfqhVoApi:getCfg()
    self.appear = vo.appear

    local banner = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), "ac_yfqh_banner2.png", {anchorCcp=ccp(0.5,1),childNum=-1})
    local lb1,lb2 = G_addAcTime(banner, vo.st, vo.acEt, ccp(G_getW(banner)/2,G_getH(banner)-100+G_getLS(14,11)), {anchorCcp=ccp(0.5,0.5),type=1})
    lb1:setColor(G_textColor)
    lb2:setColor(G_textColor)
    local infoStr = "ac_yfqh_info"
    if self.appear > 1 then
        infoStr = "ac_yfqh_v2_info"
    end
    G_addInfoBtn(banner, self.layerNum, ccp(G_getW(banner)-20,G_getH(banner)-100), 6, infoStr, {anchorCcp=ccp(0.5,0.5),touchNum=9})

    self:initTableView()
    return self.bgLayer
end

function acYfqhTab2:refreshTaskList()
    local vo=acYfqhVoApi:getAcVo()
    local cfg = acYfqhVoApi:getCfg()
    -- self.taskList = cfg.taskList
    self.taskList={{},{},{},{},{}}
    
    for k, v in pairs(cfg.taskList) do
        self.numBg[k]:setVisible(false)
        for m, n in pairs(v) do
            local temp1={}
            local temp2={}
            local temp3={}
            if self.curDay == k then
                self.subNumBg[m]:setVisible(false)
            end
            for x, y in pairs(n) do
                local taskPro = vo.task[k][m][x][1] -- 任务进度
                if vo.task[k][m][x][2] == 1 then
                    table.insert(temp3,y)
                elseif taskPro < y.value1 then
                    table.insert(temp2,y)
                else
                    self.numBg[k]:setVisible(true)
                    if self.curDay == k then
                        self.subNumBg[m]:setVisible(true)
                    end
                    table.insert(temp1,y)
                end
            end
            for x, y in pairs(temp2) do
                table.insert(temp1,y)
            end
            for x, y in pairs(temp3) do
                table.insert(temp1,y)
            end
            self.taskList[k][m]=temp1
        end
    end
end

function acYfqhTab2:initTableView()
    local acVo = acYfqhVoApi:getAcVo()
    -- 任务数据
    self.curDay = acYfqhVoApi:getCurDay() -- 当前展示第几天
    local cfg = acYfqhVoApi:getCfg()
    if self.curDay > #cfg.taskList then
        self.curDay = #cfg.taskList
    end
    self.subIdx = 1
    self.dayBtn = {}
    self.subBtn = {}
    self.dayLb = {}
    self.subLb = {}
    self.numBg={}
    self.subNumBg={}
    local btnPos = {ccp(G_SW/2-214,G_SH-250),ccp(G_SW/2-107,G_SH-250),ccp(G_SW/2,G_SH-250),ccp(G_SW/2+107,G_SH-250),ccp(G_SW/2+214,G_SH-250)}
    local subBtnPos = {ccp(G_SW/2-215,G_SH-325),ccp(G_SW/2,G_SH-325),ccp(G_SW/2+215,G_SH-325)}

    for i = 1, 5, 1 do
        local function dayBtnFun()
            if i <= acYfqhVoApi:getCurDay() then
                self.curDay = i
                self:updateUI(true)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jntt_lb4",{i}),30)
            end
        end
        self.appear = acVo.appear
        local lb5 = "ac_yfqh_lb5"
        local str = "ac_yfqh_dayBtn1.png"
        local str2 = "ac_yfqh_dayBtn0.png"
        if self.appear > 1 then
            lb5 = "ac_yfqh_lb5_v"..self.appear
            str = "ac_yfqh_dayBtn1_v"..self.appear..".png"
            str2 = "ac_yfqh_dayBtn0_v"..self.appear..".png"
        end
        self.dayBtn[i] = GetButtonItem(str,str2,str2,dayBtnFun,nil,nil,nil,nil,nil,nil,nil,true)
        local moveMenu=CCMenu:createWithItem(self.dayBtn[i])
        moveMenu:setPosition(btnPos[i])
        moveMenu:setTouchPriority(-(self.layerNum-1)*20-7)
        self.bgLayer:addChild(moveMenu)
        self.numBg[i] = G_addSp(self.dayBtn[i], ccp(60, 60), "newNumBg.png", {anchorCcp=ccp(0, 0), scale=1})
        self.dayLb[i] = G_addLb(self.dayBtn[i], ccp(G_getW(self.dayBtn[i])/2,G_getH(self.dayBtn[i])/2+10), getlocal(lb5,{i}), G_getLS(20,14), {anchorCcp=ccp(0.5,0.5)})
    end

    for i = 1, 3, 1 do
        local function dayBtnFun()
            self.subIdx = i
            self:updateUI(true)
        end
        self.subBtn[i] = GetButtonItem("ac_yfqh_taskBtn1.png","ac_yfqh_taskBtn0.png","ac_yfqh_taskBtn0.png",dayBtnFun,nil,nil,nil,nil,nil,nil,nil,true)
        local moveMenu=CCMenu:createWithItem(self.subBtn[i])
        moveMenu:setPosition(subBtnPos[i])
        moveMenu:setTouchPriority(-(self.layerNum-1)*20-7)
        self.bgLayer:addChild(moveMenu)
        self.subNumBg[i] = G_addSp(self.subBtn[i], ccp(190, 30), "newNumBg.png", {anchorCcp=ccp(0, 0), scale=1})
        local lbStr = getlocal("ac_yfqh".."_"..self.curDay.."_"..i)
        if acVo and acVo.version == 4 and (self.curDay == 3 or self.curDay == 5) and (i==1) then
            lbStr = getlocal("ac_yfqh"..acVo.version.."_"..self.curDay.."_"..i)
        end
        self.subLb[i] = G_addLb(self.subBtn[i], getCenterPoint(self.subBtn[i]), lbStr, G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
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
        return #cfg.taskList[self.curDay][self.subIdx]
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,10), self.layerNum, CCSizeMake(G_SW, G_SH-360), callFun, callFun2, cellH, len, {getLenFun=lenFun})
end

function acYfqhTab2:tvHandler(cell,idx,cellH)
    local vo=acYfqhVoApi:getAcVo()
    for k, v in pairs(self.dayBtn) do
        if k == self.curDay then
            v:setEnabled(false)
            self.dayLb[k]:setColor(ccc3(253,239,190))
        else
            v:setEnabled(true)
            self.dayLb[k]:setColor(ccc3(145,184,199))
        end
    end
    for k, v in pairs(self.subBtn) do
        if k == self.subIdx then
            v:setEnabled(false)
            self.subLb[k]:setColor(ccc3(253,239,190))
        else
            v:setEnabled(true)
            self.subLb[k]:setColor(ccc3(145,184,199))
        end
        local lbStr = getlocal("ac_yfqh".."_"..self.curDay.."_"..k)
        if vo and vo.version == 4 and (self.curDay == 3 or self.curDay == 5) and (k==1) then
            lbStr = getlocal("ac_yfqh"..vo.version.."_"..self.curDay.."_"..k)
        end
        self.subLb[k]:setString(lbStr)
    end

    local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("newCellBg_gray1.png",CCRect(13, 13, 1, 1),function ()end)
    backSprite:setContentSize(CCSizeMake(G_SW-20, 125))
    backSprite:setAnchorPoint(ccp(0.5,0.5))
    backSprite:setPosition(G_SW/2,cellH/2)
    cell:addChild(backSprite)
    G_addSp(backSprite, ccp(5,G_getH(backSprite)-5), "newTextBg_gray.png", {anchorCcp=ccp(0,1),childNum=0})

    local cfg = acYfqhVoApi:getCfg()
    local taskIndex = idx + 1
    local taskCfg = self.taskList[self.curDay][self.subIdx][taskIndex]
    -- 任务名字
    local taskName = G_getTaskName(taskCfg.task,{FormatNumber(vo.task[self.curDay][self.subIdx][taskCfg.index][1]),FormatNumber(taskCfg.value1),taskCfg.value2})
    local taskNameLb = G_addWrapLb(backSprite, ccp(15, G_getH(backSprite) - 20), taskName, G_getLS(20,16), G_getW(backSprite) - 10, {anchorCcp=ccp(0, 0.5), lbType="left"})

    --任务奖励
    local posX = 10
    for k, v in pairs(FormatItem(taskCfg.reward,nil,true)) do
        G_addItem(backSprite, self.layerNum, ccp(posX,15), 65, v, {anchorCcp=ccp(0,0),isShowNum=true,numSize=17})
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
            if ret==true and sData.data.yfqh then
                acYfqhVoApi:updateData(sData.data.yfqh) 
                FormatItem2(sData.data.yfqh.rewards, true, true)
                G_dadian2("ac_yfqh_task_"..self.curDay.."_"..self.subIdx.."_"..taskCfg.index,1)
                self.parent:update()
                self:updateUI()
            end
        end
        socketHelper:yfqh_task(self.curDay,self.subIdx,taskCfg.index,realSwitchSubTab)
    end
    local btnStr = getlocal("daily_scene_get")
    local btnPic = "newUI_btn2.png"
    local btnFun = getReward
    local enable = true
    if (vo.task[self.curDay][self.subIdx][taskCfg.index][2] == 1) or (taskCfg.task == "login" and vo.task[self.curDay][self.subIdx][taskCfg.index][1] < taskCfg.value1) then
        if (vo.task[self.curDay][self.subIdx][taskCfg.index][2] == 1) then
            btnStr = getlocal("activity_hadReward")
        end
        enable = false
    elseif vo.task[self.curDay][self.subIdx][taskCfg.index][1] < taskCfg.value1 then
        btnStr = getlocal("activity_heartOfIron_goto")
        btnPic = "newUI_btn1.png"
        btnFun = goto
        enable = true
    end
    G_addBtn(cell, self.layerNum+1, ccp(G_SW-20,cellH/2), btnStr, btnPic, btnPic, btnFun,{anchorCcp=ccp(1,0.5),touchNum=15,childNum=9,enabled=enable})
end

function acYfqhTab2:updateUI(clickTab)
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    self:refreshTaskList()
    local vo = acYfqhVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then
            if acYfqhTab2:checkCanRefresh() == true then
                --在此刷新
                if clickTab == true then
                    self.tv:reloadData()
                else
                    local recordPoint=self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                end
            end
        end
    end
end

function acYfqhTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
