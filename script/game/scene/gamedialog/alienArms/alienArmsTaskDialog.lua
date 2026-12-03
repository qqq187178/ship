alienArmsTaskDialog = commonDialog:new()

function alienArmsTaskDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function alienArmsTaskDialog:initTableView()
    self.panelLineBg:setVisible(false)

    -- G_addSp_noPlist(self.bgLayer,"public/alienArms/alienTowerMainBg.jpg",ccp(320,G_SH-80),{anchorCcp=ccp(0.5,1)})

    G_addLb(self.bgLayer,ccp(320,G_SH-95),getlocal("alienArms_taskRefresh"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(227,139,105)})

    self.task = alienArmsVoApi:getTask()
    
    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer,ccp(10,10),self.layerNum,CCSizeMake(620,G_SH-120),callfun,callfun2,150,#alienArmsCfg.taskList,{anchorCcp=ccp(0,0)})
end

function alienArmsTaskDialog:tvHandler(cell,idx,cellH)
    G_addSp(cell,ccp(310,0),"alienArms_taskBg.png",{anchorCcp=ccp(0.5,0)})

    local taskvo = self.task[idx+1]
    local taskCfg = alienArmsCfg.taskList[idx+1]

    local num1 = taskvo[1] or 0--进度
    local num2 = taskCfg.need--要求目标
    if num1 > num2 then
        num1 = num2
    end
    if num1 < 0 then
        num1 = 0
    end

    local params = {FormatNumber(num1),FormatNumber(num2)}
    local taskName = G_getTaskName(taskCfg.type,params)

    G_addLb(cell,ccp(20,cellH-17),taskName,G_getLS(20,16),{anchorCcp=ccp(0,1)})

    local reward = FormatItem(taskCfg.r,nil,true)

    for k,v in pairs(reward) do
        G_addItem(cell,self.layerNum,ccp(60+100*(k-1),50),80,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
    end

    local gotoFunc = function()
        G_goToDialog(taskCfg.type, self.layerNum, true)
    end

    local getReward1 = function ()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.alienarms then
                alienArmsVoApi:formatData(sData.data.alienarms)
                if sData.data.reward then
                    FormatItem2(sData.data.reward,true,true)
                end
                self.task = alienArmsVoApi:getTask()
                self.tv:reloadData()
                eventDispatcher:dispatchEvent("alienTower.hello.refresh",{})
                G_dadian2("alienArms_task"..(idx+1),1)
            end
        end
        socketHelper:alienArms_taskReward(cb,idx+1)
    end

    local btnStr = getlocal("ac_zjzb_lb8")
    local btnPic = "newUI_btn5.png"
    local btnCallFun = gotoFunc
    local btnEnable = true

    if taskvo and taskvo[2] >= 1 then
        btnStr = getlocal("activity_hadReward")
        btnPic = "newUI_btn6.png"
        btnCallFun = getReward1
        btnEnable = false
    elseif num1 >= num2 then
        btnStr = getlocal("ac_activeTask_btnLb")
        btnPic = "newUI_btn6.png"
        btnCallFun = getReward1
        btnEnable = true
    end

    local taskBtn = G_addBtn(cell, self.layerNum, ccp(600,50), btnStr, btnPic, btnPic, btnCallFun, {anchorCcp=ccp(1,0.5),enabled=btnEnable})
end