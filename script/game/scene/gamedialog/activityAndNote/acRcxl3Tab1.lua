acRcxl3Tab1=commonDialog:new()

function acRcxl3Tab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acRcxl3Tab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acRcxl3Tab1:initTableView()
    local acCfg = acRcxl3VoApi:getCfg()
    local vo=acRcxl3VoApi:getAcVo()

    self.openTime = base.serverTime
    self:sortTaskList()
    self:acIsStopForbid()

    if acCfg and acCfg.isReset == 1 then
        G_addLb(self.bgLayer, ccp(G_SW/2,G_SH-385), getlocal("ac_hdlz_lb3"), G_getLS(20,16), {anchorCcp=ccp(0.5,1),fColor=G_tabTitleColorSelected})
    end

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.st, vo.acEt - 86400, ccp(G_SW/2, G_SH - 170), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb1:setColor(G_attributeColor)
    timeLb2:setColor(G_attributeColor)
    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 3, "ac_rcxl3_infoT",{touchNum=5, scale=1})

    local tvY = 5
    local len=#acCfg.taskList[vo.group]
    local cellH=150
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,tvY), self.layerNum, CCSizeMake(G_SW, G_SH-420), callFun, callFun2, cellH, len)
end

function acRcxl3Tab1:sortTaskList()
    local acCfg = acRcxl3VoApi:getCfg()
    local vo = acRcxl3VoApi:getAcVo()
    self.taskList = {}
    local group = vo.group
    local temp1 = {}--未完成任务
    local temp2 = {}--已领取奖励
    for k, v in pairs(acCfg.taskList[group]) do
        if vo and vo.task and vo.task[k][2] > 0 then
            table.insert(temp2,v)
        elseif vo and vo.task and vo.task[k][1] < acCfg.taskList[vo.group][k].value1 then
            table.insert(temp1,v)
        else
            table.insert(self.taskList,v)
        end
    end
    for k, v in pairs(temp1) do
        table.insert(self.taskList,v)
    end
    for k, v in pairs(temp2) do
        table.insert(self.taskList,v)
    end
end

function acRcxl3Tab1:tvHandler(cell,idx,cellH)
    local acCfg = acRcxl3VoApi:getCfg()
    local vo=acRcxl3VoApi:getAcVo()

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acRcxl3_cell.png",CCRect(25, 25, 5, 5),function()end)
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth,140))
    backSprie:setPosition(ccp((G_VisibleSizeWidth)/2,cellH))
    cell:addChild(backSprie,1)

    --任务文本
    local taskStrBkg = G_addSp(backSprie, ccp(5,G_getH(backSprie)-5), "acRcxl3_titleBg.png", {anchorCcp=ccp(0,1)})

    local num1 = vo.task[self.taskList[idx+1].index][1]--进度
    local num2 = self.taskList[idx+1].value1--要求目标
    if num1 > num2 then
        num1 = num2
    end
    local params = {FormatNumber(num1),FormatNumber(num2)}
    if self.taskList[idx+1].type == "cj3" then
        params = {FormatNumber(num2),self.taskList[idx+1].value2,FormatNumber(num1)}
    end
    local taskStr = G_getTaskName(self.taskList[idx+1].type,params)
    G_addLb(taskStrBkg, ccp(15, G_getH(taskStrBkg)/2), taskStr, G_getLS(20,16), {anchorCcp=ccp(0,0.5)})

    local iconW = 80
    local iconPosX = 15
    for k, v in pairs(FormatItem(self.taskList[idx+1].r)) do
        local temp = G_addItem(backSprie, self.layerNum, ccp(iconPosX,G_getH(backSprie)/2-15), iconW, v, {anchorCcp=ccp(0,0.5),isHideHasNum=true,isShowNum=true})
        iconPosX = iconPosX + iconW + 15
        if v.type=="p" then
            G_showPropDetail2(v.key,temp,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-4)--宝箱
        end
    end


    local function getReward()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.rcxl3 then
                acRcxl3VoApi:updateData(sData.data.rcxl3) 

                if sData.data.rcxl3.reward then
                    FormatItem2(sData.data.rcxl3.reward, true, true)
                end
                G_dadian2("ac_rcxl3_task_"..(self.taskList[idx+1].index),1)
                self.parent:update()
            end
        end
        socketHelper:rcxl3_reward(self.taskList[idx+1].index,realSwitchSubTab)
    end

    local function goto()
        G_goToDialog(self.taskList[idx+1].type, self.layerNum, true)
    end

    local btnStr = getlocal("ac_zjzb_lb8")
    local btnPic = "newUI_btn1.png"
    local btnCallFun = goto
    local btnEnable = true

    if vo and vo.task and vo.task[self.taskList[idx+1].index][2] > 0 then
        btnStr = getlocal("activity_hadReward")
        btnPic = "newUI_btn3.png"
        btnCallFun = getReward
        btnEnable = false
    elseif vo and vo.task and vo.task[self.taskList[idx+1].index][1] >= self.taskList[idx+1].value1 then
        btnStr = getlocal("daily_scene_get")
        btnPic = "newUI_btn3.png"
        btnCallFun = getReward
        btnEnable = true
    end
    if (vo.acEt - base.serverTime < 86400) then
        btnStr = getlocal("activity_heartOfIron_over")
        btnEnable = false
    end

    G_addBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-20,G_getH(backSprie)/2), btnStr, btnPic, btnPic, btnCallFun, {anchorCcp=ccp(1,0.5),enabled=btnEnable})

end

function acRcxl3Tab1:tick()
    if G_isToday(self.openTime) == false then
        self.openTime = base.serverTime
        self:updateUI()
        -- self:acIsStopForbid()
    end
    self:acIsStopForbid()
end

function acRcxl3Tab1:acIsStopForbid()
    local vo = acRcxl3VoApi:getAcVo()
    if (vo.acEt - base.serverTime < 86400) and self.forbid1 == nil then
        self.forbid1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
        self.forbid1:setTouchPriority(-(self.layerNum-1)*20-8)
        self.forbid1:setContentSize(CCSizeMake(G_SW,G_SH-150))
        self.forbid1:setVisible(true)
        self.forbid1:setAnchorPoint(ccp(0,0))
        self.forbid1:setPosition(0,0)--150
        self.bgLayer:addChild(self.forbid1,6)
        G_addWrapLb(self.forbid1, getCenterPoint(self.forbid1), getlocal("ac_rcxl3_tab1Forbid"), G_getLS(30,18), G_SW-30,{anchorCcp=ccp(0.5,0.5),lbType="center",fColor=G_notOwnedColor})
    end
end

function acRcxl3Tab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    local vo = acRcxl3VoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then
            if acRcxl3Tab1:checkCanRefresh() == true then
                --在此刷新
                self:sortTaskList()
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acRcxl3Tab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
