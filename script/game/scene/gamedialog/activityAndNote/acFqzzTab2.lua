acFqzzTab2 = commonDialog:new()

function acFqzzTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acFqzzTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()

    return self.bgLayer
end

function acFqzzTab2:initTableView()
    local vo = acFqzzVoApi:getAcVo()
    local cfg = vo.acCfg
    local banner = "public/acFqzz/acFqzz_bg2.jpg"
    if cfg.version == 2 then
        banner = "public/acFqzz/acFqzz_bg2_2.png"
    end
    G_addSp_noPlist(self.bgLayer,banner,ccp(G_SW/2,G_SH-160),{anchorCcp=ccp(0.5,1),touchNum=10,layerNum=self.layerNum})
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-160),getlocal("activity_timeLabel"),20,{anchorCcp=ccp(0.5,1)})
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-180),timeStr,20,{anchorCcp=ccp(0.5,1)})

    local infoStr = "ac_fqzz_info"
    if cfg.version >= 2 then
        infoStr = "ac_fqzz_v"..cfg.version.."_info"
    end

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-180), 4, infoStr,{anchorCcp=ccp(0.5,0.5),touchNum=11})

    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer,ccp(0,0),self.layerNum,CCSizeMake(G_SW,G_SH-480),callFun,callFun2,150,#cfg.taskList)
end

function acFqzzTab2:tvHandler(cell,idx,cellH)
    local vo = acFqzzVoApi:getAcVo()
    local cfg = vo.acCfg
    local curTaskCfg = cfg.taskList[idx+1]
    local taskLimit = 9999
    if curTaskCfg.taskLimit then
        taskLimit = curTaskCfg.taskLimit
    end
    local backSprie=G_addSp(cell, ccp(G_SW/2,cellH/2), "ac_fqzz_taskBg.png", {anchorCcp=ccp(0.5,0.5)})
    local num1 = 0
    if vo and vo.task[curTaskCfg.index] then
        num1 = vo.task[curTaskCfg.index][1]
    end
    local num2 = curTaskCfg.value--要求目标
    if cfg.version == 3 then
        num2 = curTaskCfg.quality
    end
    local rewardNum = math.min(math.floor(num1/num2),taskLimit)
    if num1 > num2 or (vo and vo.task1 and vo.task1[curTaskCfg.index][2] >= taskLimit) then
        num1 = num2
    end
    if num1 < 0 then
        num1 = 0
    end
    local params
    if curTaskCfg.type == "pj1" then
        params = {getlocal("help4_t1_t"..curTaskCfg.shipType),getlocal("alienArms_shipColor"..curTaskCfg.quality),FormatNumber(num1),FormatNumber(num2)}
    elseif curTaskCfg.type == "pj2" then
        params = {getlocal("help4_t1_t"..curTaskCfg.shipType),FormatNumber(num1),FormatNumber(num2)}
    elseif curTaskCfg.type == "eqp1" then
        params = {FormatNumber(num1),FormatNumber(num2),"+"..curTaskCfg.level}
        if curTaskCfg.level == 0 then
            params = {FormatNumber(num1),FormatNumber(num2),""}
        end
    elseif curTaskCfg.type == "airs1" then
        params = {getlocal("warAirShip_airShip_name_a"..curTaskCfg.aid),getlocal("plane2_color_"..curTaskCfg.quality)}
    end
    
    local taskStr = G_getTaskName(curTaskCfg.type,params)
    G_addWrapLb(backSprie, ccp(50, G_getH(backSprie)-5), taskStr, G_getLS(20,16), 400,{anchorCcp=ccp(0,1)})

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

    local function getReward()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.fqzz then
                acFqzzVoApi:updateData(sData.data.fqzz) 
                if sData.data.rewards then
                    FormatItem2(sData.data.rewards, true, true)
                end
                -- self.parent:update()
                self.parent.redPoint:setVisible(acFqzzVoApi:canReward())
                self.parent.acTab1:refreshBtn()
                self.tv:reloadData()
                G_dadian2("ac_fqzz_task_"..curTaskCfg.index,1)
            end
        end
        socketHelper:fqzz_task(realSwitchSubTab,curTaskCfg.index)
    end

    local function goTo()
        G_goToDialog(curTaskCfg.type, self.layerNum, true,{air=acFqzzVoApi:getCenterShipType()})
    end

    local btnStr = getlocal("ac_zjzb_lb8")
    local btnPic = "newUI_btn1.png"
    local btnCallFun = goTo
    local btnEnable = true
    
    if vo and vo.task and vo.task[curTaskCfg.index] and vo.task[curTaskCfg.index][2] >= taskLimit then
        btnStr = getlocal("activity_hadReward")
        btnPic = "newUI_btn3.png"
        btnCallFun = getReward
        btnEnable = false
    elseif num1 >= num2 then
        btnStr = getlocal("ac_activeTask_btnLb",{rewardNum})
        btnPic = "newUI_btn3.png"
        btnCallFun = getReward
        btnEnable = true
    end

    local taskBtn = G_addBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-20,G_getH(backSprie)/2-25), btnStr, btnPic, btnPic, btnCallFun, {anchorCcp=ccp(1,0.5),enabled=btnEnable})
    if curTaskCfg.taskLimit and curTaskCfg.taskLimit > 1 then
        G_addLb(taskBtn, ccp(G_getW(taskBtn)/2,G_getH(taskBtn)+5), (curTaskCfg.taskLimit-vo.task[curTaskCfg.index][2]).."/"..curTaskCfg.taskLimit, G_getLS(20,18), {anchorCcp=ccp(0.5,0)})
    end
end