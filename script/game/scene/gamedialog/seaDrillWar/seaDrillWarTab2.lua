seaDrillWarTab2 = commonDialog:new()

function seaDrillWarTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc    
end

function seaDrillWarTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function seaDrillWarTab2:initTableView()
    base:addNeedRefresh(self)
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    local week = seaDrillWarVoApi:getCfg("openWeek")
    local curWeek = G_getFormatWeekDay(base.serverTime)
    if week ~= curWeek then
        self:initNotStart()
    else
        self:initTask()
    end
    
end

function seaDrillWarTab2:initNotStart()
    self.bgLayer:removeAllChildrenWithCleanup(true)
    G_addSp_noPlist(self.bgLayer,"public/seaDrillWar/seaDrillWar_noStartBg.jpg",ccp(320,G_SH-80),{anchorCcp=ccp(0.5,1)})
    -- G_addSp(self.bgLayer,ccp(320,G_SH-250),"seaDrillWar_notStartBoard.png",{anchorCcp=ccp(0.5,1)})
    G_addSp_noPlist(self.bgLayer,"public/seaDrillWar/seaDrillWar_notStartBoard.png",ccp(320,G_SH-250),{anchorCcp=ccp(0.5,1)})

    G_addInfoBtn(self.bgLayer,self.layerNum,ccp(G_SW-50,G_SH-160),6,"seaDrillWar_tab1_info",{anchorCcp=ccp(0.5,0.5), paramTb={{},{seaDrillWarVoApi:getCfg("changeModeWin")},{},{seaDrillWarVoApi:getCfg("finishWinNums")}}})
    
    local openTime = seaDrillWarVoApi:getCfg("openTime")
    local timeStr = function(hour,min)
        if hour < 10 then
            hour = "0"..hour
        end
        if min < 10 then
            min = "0" ..min
        end
        return hour..":"..min
    end
    local openTimeStr = timeStr(openTime[1][1],openTime[1][2]).."~"..timeStr(openTime[2][1],openTime[2][2])
    -- G_addWrapLb(self.bgLayer,ccp(140,G_SH-350),getlocal("seaDrillWar_desc_tab1",{getlocal("week_day_"..seaDrillWarVoApi:getCfg("openWeek")),openTimeStr,seaDrillWarVoApi:getCfg("loseNumsLimit")}),G_getLS(18,16),360,{anchorCcp=ccp(0,1),fColor=ccc3(63,61,59)})
    local content = {
        getlocal("seaDrillWar_desc_tab1_1",{getlocal("week_day_"..seaDrillWarVoApi:getCfg("openWeek")),openTimeStr}),
        getlocal("seaDrillWar_desc_tab1_2"),
        getlocal("seaDrillWar_desc_tab1_3",{seaDrillWarVoApi:getCfg("loseNumsLimit")}),
    }
    G_addLabelView(self.bgLayer,self.layerNum,ccp(140,G_SH-570),CCSizeMake(340,270),content,{anchorCcp=ccp(0,0),fontsize=G_getLS(20,16),fColor=ccc3(63,61,59)})

    G_addLb(self.bgLayer,ccp(400,G_SH-570),getlocal("ac_ryml_tab1"),G_getLS(22,18),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(63,61,59)})
    local reward = FormatItem(seaDrillWarVoApi:getCfg("showProp"),nil,true)
    for k,v in pairs(reward) do
        G_addItem(self.bgLayer,self.layerNum,ccp(200+100*k,G_SH-640),90,v,{anchorCcp=ccp(0.5,0.5),isHideInfoPanelNum=true})
    end

    local startFunc = function()
        local state = seaDrillWarVoApi:getData("curState")
        if state == 1 or state == 2 then
            seaDrillWarVoApi:showSelectShip(self.layerNum+1)
        elseif state == 3 then
            seaDrillWarVoApi:showSelectSea(self.layerNum+1)
        elseif state == 7 then
            seaDrillWarVoApi:showEnd(self.layerNum+1,self)
        end
    end
    self.startBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(400,G_SH-750),getlocal("seaDrillWar_createTeam"),"newUI_btn4.png","newUI_btn4.png",startFunc,{anchorCcp=ccp(0.5,0.5)})
    self.timeLb = G_addLb(self.bgLayer,ccp(400,G_SH-800),G_getCountdownTimeStr(seaDrillWarVoApi:nextOpenTime() - base.serverTime),18,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(194,83,23)})
    if seaDrillWarVoApi:isOpen() == false then
        self.startBtn:setEnabled(false)
    else
        self.timeLb:setVisible(false)
    end
end

function seaDrillWarTab2:initTask()
    self.bgLayer:removeAllChildrenWithCleanup(true)
    G_addInfoBtn(self.bgLayer,self.layerNum,ccp(G_SW-50,G_SH-160),2,"seaDrillWar_tab2_info",{anchorCcp=ccp(0.5,0.5)})

    self.timeLb2 = G_addLb(self.bgLayer,ccp(320,G_SH-160),getlocal("seaDrillWar_timeLb2",{G_getCountdownTimeStr(seaDrillWarVoApi:closeTime() - base.serverTime)}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    if seaDrillWarVoApi:closeTime() <= base.serverTime then
        self.timeLb2:setString(getlocal("seaDrillWar_yxEnd"))
    end

    self.taskList = seaDrillWarVoApi:getData("task")
    
    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end

    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end

    self.part1Len = 0
    for k,v in pairs(seaDrillWarVoApi:getCfg("taskList")[1]) do
        self.part1Len = self.part1Len + 1
    end

    local heightfun = function(idx)
        if idx == 0 or idx == self.part1Len then
            return 190
        else
            return 130
        end
    end

    local lenfunc = function()
        local len = 0
        for k,v in pairs(self.taskList) do
            len = len+1
        end
        return len
    end
    self.tv = G_addTv(self.bgLayer,ccp(7,10),self.layerNum,CCSizeMake(626,G_SH-190),callfun,callfun2,169,#self.taskList,{anchorCcp=ccp(0,0),getCellHFun=heightfun,getLenFun=lenfunc,touchNum=12})

    local function refreshEventListener1(event,data)
        if self:checkCanRefresh() == false then
            do return end
        end
        self:refresh()
    end
    self.eventListener1 = refreshEventListener1
    eventDispatcher:addEventListener("seaDrillWar.task",refreshEventListener1)
end

function seaDrillWarTab2:tvHandler(cell,idx,cellH)
    if idx == 0 then
        G_addSp(cell,ccp(313,155),"seaDrillWar_taskTitle.png",{anchorCcp=ccp(0.5,0.5)})
        G_addLb(cell,ccp(313,155),getlocal("allianceDomain_task_person"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end
    if idx == self.part1Len then
        G_addSp(cell,ccp(313,155),"seaDrillWar_taskTitle2.png",{anchorCcp=ccp(0.5,0.5)})
        G_addLb(cell,ccp(313,155),getlocal("allianceDomain_task_alliance"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end

    local cfg = seaDrillWarVoApi:getCfg("taskList")
    local taskData = self.taskList["t"..idx+1]
    local taskCfg
    if idx < self.part1Len then
        taskCfg = cfg[1]["t"..(idx+1)][taskData[1]]
    else
        taskCfg = cfg[2]["t"..(idx+1)][taskData[1]]
    end

    G_addSp(cell,ccp(0,0),"seaDrillWar_taskBg.png",{anchorCcp=ccp(0,0)})
    G_addLb(cell,ccp(20,105),G_getTaskName("t"..(idx+1),{math.min(taskData[2],taskCfg.value),taskCfg.value}),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})

    local reward = FormatItem(taskCfg.r,nil,true)
    for k,v in pairs(reward) do
        G_addItem(cell,self.layerNum,ccp(80*k-30,45),70,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
    end

    local gotoFunc = function()
        self.parent:tabClick(0)
    end

    local lqFunc = function()
        local week = seaDrillWarVoApi:getCfg("openWeek")
        local curWeek = G_getFormatWeekDay(base.serverTime)
        if week ~= curWeek then
            G_showTipsDialog(getlocal("acOver"))
            self:initNotStart()
            do return end
        end
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                seaDrillWarVoApi:onRefreshData(sData.data.seadrillwar)
                -- self.taskList = seaDrillWarVoApi:getData("task")
                -- self.tv:reloadData()
                if sData.data.reward then
                    FormatItem2(sData.data.reward,true,true)
                end
                G_dadian2("seaDrillWar_task"..(idx+1),1)
                eventDispatcher:dispatchEvent("seaDrillWar.task",{})
            end
        end
        socketHelper:seaDrillWar_taskReward(cb,"t"..(idx+1))
    end

    local btnPic = "newUI_btn5.png"
    local btnLb = getlocal("ac_zjzb_lb8")
    local callFunc = gotoFunc
    local btnEnabled = true

    if taskData[3] == 1 then
        btnLb = getlocal("activity_hadReward")
        btnEnabled = false
    elseif taskData[2] >= taskCfg.value then
        btnPic = "newUI_btn6.png"
        btnLb = getlocal("daily_scene_get")
        callFunc = lqFunc
        btnEnabled = true
    end

    local btn = G_addBtn(cell,self.layerNum,ccp(520,60),btnLb,btnPic,btnPic,callFunc,{anchorCcp=ccp(0.5,0.5)})
    btn:setEnabled(btnEnabled)
end

function seaDrillWarTab2:tick()
    if self.timeLb ~= nil then
        self.timeLb:setString(G_getCountdownTimeStr(seaDrillWarVoApi:nextOpenTime() - base.serverTime))
    end
    if self.timeLb2 ~= nil then
        self.timeLb2:setString(getlocal("seaDrillWar_timeLb2",{G_getCountdownTimeStr(seaDrillWarVoApi:closeTime() - base.serverTime)}))
        if seaDrillWarVoApi:closeTime() <= base.serverTime then
            self.timeLb2:setString(getlocal("seaDrillWar_yxEnd"))
        end
    end
end

function seaDrillWarTab2:refresh()
    self.taskList = seaDrillWarVoApi:getData("task")
    self.tv:reloadData()
end

function seaDrillWarTab2:dispose()
    base:removeFromNeedRefresh(self)
    eventDispatcher:removeEventListener("seaDrillWar.task",self.eventListener1)
end