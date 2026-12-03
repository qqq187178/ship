acWyjzTab2=commonDialog:new()

function acWyjzTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acWyjzTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acWyjzTab2:initTableView()
    local vo = acWyjzVoApi:getAcVo()

    G_addLb(self.bgLayer, ccp(G_SW/2,G_SH-452), getlocal("ac_wyjz_lb2"), G_getLS(20,14), {anchorCcp=ccp(0.5,1),fColor=G_PropertyColor23})

    --tv容器
    self.tvW=G_SW
    self.cellH=160
    self.tvLen=math.ceil(#vo.acCfg.taskList)
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,10), self.layerNum, CCSizeMake(self.tvW, G_SH - 490), callFun, callFun2, self.cellH, self.tvLen)
end

function acWyjzTab2:tvHandler(cell,idx,cellH)
    local vo = acWyjzVoApi:getAcVo()
    idx = idx + 1
    local taskPro = vo.task[idx][1]-vo.task[idx][2]*vo.acCfg.taskList[idx].value
    local taskTar = vo.acCfg.taskList[idx].value
    if taskPro > taskTar then
        taskPro = taskTar
    end

    local cellBg = G_addSp(cell, ccp(G_SW/2,5), "ac_wyjz_TextBg.png", {anchorCcp=ccp(0.5,0)})

    local taskStr = G_getTaskName(vo.acCfg.taskList[idx].type,{FormatNumber(taskPro),FormatNumber(taskTar)})
    G_addLb(cellBg, ccp(15, G_getH(cellBg)-5), taskStr, G_getLS(20,16), {anchorCcp=ccp(0,1)})

    for k, v in pairs(FormatItem(vo.acCfg.taskList[idx].r,nil,true)) do
        G_addItem(cell, self.layerNum, ccp(25+(k-1)*90,20), 80,v, {anchorCcp=ccp(0,0),touchNum=2,isShowNum=true})
    end

    local function state1()
        if vo.acCfg.taskList[idx].type == "dl2" then
            
        else
            G_goToDialog(vo.acCfg.taskList[idx].type, self.layerNum, true)
        end
    end

    local function state2()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.wyjz then
                acWyjzVoApi:updateData(sData.data.wyjz) 
                FormatItem2(sData.data.wyjz.reward,true,true)
                if sData.data.wyjz.reward.wyjz then
                    for key, value in pairs(sData.data.wyjz.reward.wyjz) do
                        G_dadian2("ac_wyjz_item_"..key,value)
                    end
                end
                self.parent:update()
                self.parent:resetTip2()
            end
        end
        socketHelper:wyjz_task(idx,realSwitchSubTab)
    end

    local goToBtn = state1
    local btnLb = getlocal("activity_heartOfIron_goto")
    local enable = true
    local btnPic1 = "BtnOkSmall.png"
    local btnPic2 = "BtnOkSmall_Down.png"
    if vo.acCfg.taskList[idx].type == "dl2" then
        enable = false
        btnLb = getlocal("daily_scene_get")
    end
    if taskPro == taskTar then
        goToBtn = state2
        btnLb = getlocal("daily_scene_get")
        enable = true
        btnPic1 = "BtnRechargeSmall.png"
        btnPic2 = "BtnRechargeSmall_Down.png"
    end
    if vo.task[idx][2] == vo.acCfg.taskList[idx].limit then
        btnLb = getlocal("activity_jinjiezhuangbei_2")
        enable = false
    end

    G_addLb(cellBg, ccp(G_SW-130, 85), getlocal("ac_qgjz_lb15",{vo.task[idx][2],vo.acCfg.taskList[idx].limit}), G_getLS(20,16), {anchorCcp=ccp(0.5,0)})
    G_addBtn(cellBg, self.layerNum, ccp(G_SW-50, 10), btnLb, btnPic1, btnPic2, goToBtn, {enabled=enable,anchorCcp=ccp(1,0),touchNum=2})
end

function acWyjzTab2:updateUI()
    local vo = acWyjzVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          --在此刷新
            if acWyjzTab2:checkCanRefresh() == true then
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acWyjzTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
