acHwsrTab2=commonDialog:new()

function acHwsrTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acHwsrTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local vo = acHwsrVoApi:getAcVo()
    local acCfg = acHwsrVoApi:getCfg()
    self.appear = vo.appear

    local infoStr = "ac_hwsr_info"
    local lb1,lb2 = G_addAcTime(self.bgLayer, vo.st, vo.acEt, ccp(G_SW/2,G_SH-170), {anchorCcp=ccp(0.5,0.5),type=0,childNum=99})
    lb1:setColor(G_textColor)
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-5,G_SH-170), 4, infoStr, {anchorCcp=ccp(1,0.5),touchNum=9,childNum=99})

    self:initTableView()
    return self.bgLayer
end

function acHwsrTab2:refreshTaskList()
    local vo = acHwsrVoApi:getAcVo()
    local acCfg = acHwsrVoApi:getCfg()
    local temp = G_clone(acCfg.task)
    local result,temp1,temp2 = {},{},{}

    for k, v in pairs(temp) do
        local taskState = acHwsrVoApi:getTaskState(v.index)
        if taskState == 0 then
            table.insert(temp1,temp[k])
        elseif taskState == 1 then
            table.insert(result,temp[k])
        else
            table.insert(temp2,temp[k])
        end
    end
    for k, v in pairs(temp1) do
        table.insert(result,temp1[k])
    end
    for k, v in pairs(temp2) do
        table.insert(result,temp2[k])
    end
    
    self.taskList = result
end

function acHwsrTab2:initTableView()
    local vo = acHwsrVoApi:getAcVo()
    local acCfg = acHwsrVoApi:getCfg()
    
    self:refreshTaskList()

    local len=#self.taskList
    local cellH=150
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv2(self.bgLayer, ccp(0,80), self.layerNum, CCSizeMake(G_SW, G_SH-280), callFun, callFun2, cellH, len)
end

function acHwsrTab2:tvHandler(cell,idx,cellH)
    local vo = acHwsrVoApi:getAcVo()
    local taskBg = G_addSp(cell, ccp(G_SW/2, cellH/2), "ac_hwsr_taskBg.png", {anchorCcp = ccp(0.5,0.5)})

    local taskCfg = self.taskList[idx + 1]
    local curValue = acHwsrVoApi:getTaskProgress(taskCfg.index)
    local taskState,getNum = acHwsrVoApi:getTaskState(taskCfg.index)
    if taskState == 2 then
        curValue = taskCfg.para
    end
    G_addLb(taskBg, ccp(10,G_getH(taskBg) - 16), G_getTaskName(taskCfg.key,{FormatNumber(curValue),FormatNumber(taskCfg.para)}), G_getLS(20,17),{ anchorCcp = ccp(0, 0.5),fColor = G_ColorWhite,childNum=5})

    local startPosX = 15
    for k, v in pairs(FormatItem(taskCfg.reward)) do
        G_addItem(taskBg, self.layerNum, ccp(startPosX,53), 90, v, {anchorCcp = ccp(0,0.5),isShowNum=true,touchNum=3})
        startPosX = startPosX + 100
    end


    local function jumpToTask()
        G_goToDialog(taskCfg.key,4,true)
    end
    local function takeReward()
        if getNum then
            local function callBack()
                self.parent:updateUI()
                G_dadian2("ac_hwsr_task_"..(taskCfg.index), 1)
            end
            acHwsrVoApi:reward(taskCfg.index,getNum,callBack)
        end
    end
    local btnPic1,btnPic2 = "newUI_btn5.png", "newUI_btn5.png"
    local btnStr = getlocal("activity_heartOfIron_goto")
    local btnFunc = jumpToTask
    if taskState == 1 then
        btnPic1,btnPic2 = "newUI_btn6.png","newUI_btn6.png"
        btnStr = getlocal("daily_scene_get")
        btnFunc = takeReward
        if getNum > 1 then
            btnStr = getlocal("acJhsz_rechargeGet",{getNum})
        end
    elseif taskState == 2 then
        btnStr = getlocal("activity_hadReward")
    end

    local rewardBtn = G_addBtn(taskBg, self.layerNum, ccp(530,45), btnStr,btnPic1,btnPic2, btnFunc, {anchorCcp=ccp(0.5,0.5), scale=1,fsize=G_getLS(22,16)/1})
    if taskState == 2 then
        rewardBtn:setEnabled(false)
    end

    local rt = 0
	if vo.taskLog and vo.taskLog[taskCfg.key] then
		rt = vo.taskLog[taskCfg.key]
	end
    G_addLb(taskBg, ccp(530,87), rt.."/"..taskCfg.lim, 20,{ anchorCcp = ccp(0.5, 0.5),fColor = G_ColorWhite,childNum=5})

end

function acHwsrTab2:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end

    if self and self.tv then
        self:refreshTaskList()
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acHwsrTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
