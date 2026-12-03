acLmzjTaskDialog=commonDialog:new()

function acLmzjTaskDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    G_ap("public/acHwsr")
    return nc
end 

function acLmzjTaskDialog:initTableView(callFun)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.callFun = callFun
    local vo = acLmzjVoApi:getAcVo()
    local acCfg = acLmzjVoApi:getCfg()
    
    local bannerSp = G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-80), "acLmzj_task_titleBkg.png", {anchorCcp = ccp(0.5,1)})
    G_addWrapLb(bannerSp, ccp(220, G_getH(bannerSp)*0.5), getlocal("acLmzj_task_desc"), 20, 220, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left"})

    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.lmzj then
            acLmzjVoApi:updateData(sData.data.lmzj)
            FormatItem2(sData.data.lmzj.reward, true, true)
            if self.drawBtn then
                self.drawBtn:setEnabled(false)
                self.lb:setString(getlocal("activity_hadReward"))
                -- self.drawBtn:removeFromParentAndCleanup(true)
                -- self.drawBtn = nil
            end
        end
    end
    local function callFunxx()
        socketHelper:lmzj_reward(reqCallBack)
    end
    G_addScale9Sp(bannerSp, ccp(0,0), "BlackAlphaBg.png",CCRect(0,0,0,0), CCSizeMake(200, G_getH(bannerSp)), {anchorCcp=ccp(0,0), opacity=0,layerNum=self.layerNum,touchNum=5,callFun=function()
            acLmzjVoApi:showVipSD(self.layerNum+1, callFunxx)
        end})

    local payIdx = acCfg.pay[1]
    local vipNum = acCfg.vippoint[1]
    if G_isGermony() then
        index = acCfg.pay[2]
        vipNum = acCfg.vippoint[2]
    elseif G_checkPlatIsUs()==true then
        index = acCfg.pay[3]
        vipNum = acCfg.vippoint[3]
    end
    local function buyFun()
        acLmzjVoApi:showVipSD(self.layerNum+1, callFunxx)
    end

    local function drawFun()
        acLmzjVoApi:showVipSD(self.layerNum+1, callFunxx)
    end

    if vo.zgFlag==nil or vo.zgFlag~=1 then
        -- local leftBuyStr=G_getMoneyName2(payIdx)
        local btn,xx,lb = G_addBtn(bannerSp,self.layerNum,ccp(G_SW-100, G_getH(bannerSp)*0.5),getlocal("aclmzj_task_btn"),"acLmzj_vipBtn.png","acLmzj_vipBtn.png",buyFun,{anchorCcp=ccp(0.5,0.5), touchNum=5, scale=0.8})
        lb:setFontSize(22)
        lb:setColor(ccc3(64,45,30))
        -- G_addWrapLb(bannerSp, ccp(G_SW-150, 80), getlocal("ac_techPlane_payBtn_desc"), G_getLS(20,18), 260, {anchorCcp=ccp(0.5,0.5), lbType="center"})
        -- local addVipLb=G_addLb(bannerSp, ccp(G_SW-100, 26), vipNum, 20, {anchorCcp=ccp(0,0.5)})
        -- local vipSp=G_addSp(bannerSp, ccp(G_getPx(addVipLb)-5, 26), "vipPoint.png" , {anchorCcp=ccp(1, 0.5), scale=0.4})
    elseif vo.isPayDraw==false then
        local btn,xx,lb = G_addBtn(bannerSp,self.layerNum,ccp(G_SW-100, G_getH(bannerSp)*0.5),getlocal("daily_scene_get"),"acLmzj_vipBtn.png","acLmzj_vipBtn.png",drawFun,{anchorCcp=ccp(0.5,0.5), touchNum=5, scale=0.8})
        lb:setFontSize(22)
        lb:setColor(ccc3(64,45,30))
        self.drawBtn = btn
        self.lb = lb
    else
        local btn,xx,lb = G_addBtn(bannerSp,self.layerNum,ccp(G_SW-100, G_getH(bannerSp)*0.5),getlocal("activity_hadReward"),"acLmzj_vipBtn.png","acLmzj_vipBtn.png",buyFun,{anchorCcp=ccp(0.5,0.5), touchNum=5, scale=0.8})
        lb:setFontSize(22)
        lb:setColor(ccc3(64,45,30))
    end

    self:refreshTaskList()
    local len=#self.taskList
    local cellH=150
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv2(self.bgLayer, ccp(0,0), self.layerNum, CCSizeMake(G_SW, G_SH-80-G_getH(bannerSp)), callFun, callFun2, cellH, len)
end

function acLmzjTaskDialog:refreshTaskList()
    local vo = acLmzjVoApi:getAcVo()
    local acCfg = acLmzjVoApi:getCfg()
    self.taskList = {}
    for k,v in pairs(acCfg.task) do
        for k2,v2 in pairs(v) do
            v2.sortIdx = k*100+v2.index
            self:getSortIdx(v2)
            table.insert(self.taskList, v2)
        end
    end
    table.sort(self.taskList, function(a,b)
        return a.sortIdx<b.sortIdx
    end)
end

function acLmzjTaskDialog:getSortIdx(taskCfg)
    local vo = acLmzjVoApi:getAcVo()

    local isDraw = false
    local isDraw_vip = false
    for k,v in pairs(vo.tr or {}) do
        for k2,v2 in pairs(v[1]) do
            if tonumber(RemoveFirstChar(k))==taskCfg.type and v2==taskCfg.index then
                isDraw = true
            end
        end
        for k2,v2 in pairs(v[2]) do
            if tonumber(RemoveFirstChar(k))==taskCfg.type and v2==taskCfg.index then
                isDraw_vip = true
            end
        end
    end

    local curProNum = 0
    local needProNum = taskCfg.para1
    if taskCfg.type==1 then
        curProNum = vo.b and vo.b[taskCfg.para2] and vo.b[taskCfg.para2][1] or 0
    elseif taskCfg.type==2 then
        curProNum = vo.task and vo.task[taskCfg.para2] or 0
    elseif taskCfg.type==3 then
        curProNum = vo.task and vo.task.f and vo.task.f[taskCfg.para2] or 0
    end
    curProNum = math.min(curProNum, needProNum)

    if curProNum>=needProNum then
        if isDraw==false or (isDraw_vip==false and vo.zgFlag and vo.zgFlag>0) then
            taskCfg.sortIdx = taskCfg.sortIdx-1000
        else
            taskCfg.sortIdx = taskCfg.sortIdx+1000
        end
    end
end

function acLmzjTaskDialog:tvHandler(cell,idx,cellH)
    local vo = acLmzjVoApi:getAcVo()
    local taskCfg = self.taskList[idx + 1]
    local taskBg = G_addSp(cell, ccp(G_SW*0.5, cellH), "ac_hwsr_taskBg.png", {anchorCcp = ccp(0.5,1)})

    local isDraw = false
    local isDraw_vip = false
    for k,v in pairs(vo.tr or {}) do
        for k2,v2 in pairs(v[1]) do
            if tonumber(RemoveFirstChar(k))==taskCfg.type and v2==taskCfg.index then
                isDraw = true
            end
        end
        for k2,v2 in pairs(v[2]) do
            if tonumber(RemoveFirstChar(k))==taskCfg.type and v2==taskCfg.index then
                isDraw_vip = true
            end
        end
    end

    local curProNum = 0
    local needProNum = taskCfg.para1
    if taskCfg.type==1 then
        curProNum = vo.b and vo.b[taskCfg.para2] and vo.b[taskCfg.para2][1] or 0
    elseif taskCfg.type==2 then
        curProNum = vo.task and vo.task[taskCfg.para2] or 0
    elseif taskCfg.type==3 then
        curProNum = vo.task and vo.task.f and vo.task.f[taskCfg.para2] or 0
    end
    curProNum = math.min(curProNum, needProNum)

    local paramStr = getlocal("ac_yurenjie_lab17", {curProNum, needProNum})
    if taskCfg.type==1 then
        paramStr = "("..math.floor(curProNum*100).."/"..(needProNum*100)..")"
    end
    local str2 = taskCfg.para2
    if taskCfg.type==2 then
        str2 = getlocal("acLmzj_item_name_"..taskCfg.para2)
    elseif taskCfg.type==3 then
        str2 = getlocal("acLmzj_color"..taskCfg.para2)
    end
    local taskNameStr = getlocal("acLmzj_task_title"..taskCfg.type, {paramStr, str2})
    G_addLb(taskBg, ccp(10,G_getH(taskBg) - 16), taskNameStr, G_getLS(20,17),{ anchorCcp = ccp(0, 0.5),fColor = G_ColorWhite,childNum=5})

    local startPosX = 63
    local iw = 80
    local itemTb = FormatItem(taskCfg.reward1, true, true)
    for k, v in pairs(itemTb) do
        G_addItem(taskBg, self.layerNum, ccp(startPosX,53), 80, v, {anchorCcp = ccp(0.5,0.5),isShowNum=true,touchNum=3})
        if isDraw==true then
            G_addScale9Sp(taskBg, ccp(startPosX,53), "BlackAlphaBg.png",CCRect(0,0,0,0), CCSizeMake(iw,iw), {anchorCcp=ccp(0.5,0.5), childNum=5})
            G_addSp(taskBg, ccp(startPosX,53), "ac_common_gou.png", {anchorCcp = ccp(0.5,0.5), childNum=5})
        end
        startPosX = startPosX + 96
    end

    local itemTb = FormatItem(taskCfg.reward2, true, true)
    for k, v in pairs(itemTb) do
        local iconSp = G_addSp(taskBg, ccp(startPosX,53), "acLmzj_task_vipItemBkg.png", {anchorCcp = ccp(0.5,0.5), scale=90/110})
        G_addItem(taskBg, self.layerNum, ccp(startPosX,53), 80, v, {anchorCcp = ccp(0.5,0.5),isShowNum=true,touchNum=3})
        if vo.zgFlag==nil or vo.zgFlag<1 then
            G_addScale9Sp(taskBg, ccp(startPosX,53), "BlackAlphaBg.png",CCRect(0,0,0,0), CCSizeMake(iw,iw), {anchorCcp=ccp(0.5,0.5), childNum=5})
            G_addSp(taskBg, ccp(startPosX,53), "acLmzj_task_lock_hert.png", {anchorCcp = ccp(0.5,0.5), childNum=5})
        elseif isDraw_vip==true then
            G_addScale9Sp(taskBg, ccp(startPosX,53), "BlackAlphaBg.png",CCRect(0,0,0,0), CCSizeMake(iw,iw), {anchorCcp=ccp(0.5,0.5), childNum=5})
            G_addSp(taskBg, ccp(startPosX,53), "ac_common_gou.png", {anchorCcp = ccp(0.5,0.5), childNum=5})
        end
        startPosX = startPosX + 96
    end


    local function jumpToTask()
        self:close()
    end
    local function takeReward()
        local function reqCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.lmzj then
                acLmzjVoApi:updateData(sData.data.lmzj)
                FormatItem2(sData.data.lmzj.reward, true, true)
                self:updateUI()
                if self.callFun then
                    self.callFun()
                end
            end
        end
        socketHelper:lmzj_taskreward(taskCfg.type, taskCfg.index, vo.zgFlag, reqCallBack)
    end
    local btnPic1,btnPic2 = "newUI_btn5.png", "newUI_btn5.png"
    local btnStr = getlocal("activity_heartOfIron_goto")
    local btnFunc = jumpToTask
    local btnEnabled = true
    if curProNum>=needProNum then
        if isDraw==false or (isDraw_vip==false and vo.zgFlag and vo.zgFlag>0) then
            btnPic1,btnPic2 = "newUI_btn6.png","newUI_btn6.png"
            btnStr = getlocal("daily_scene_get")
            btnFunc = takeReward
        else
            btnStr = getlocal("activity_hadReward")
            btnEnabled = false
        end
    end

    local rewardBtn = G_addBtn(taskBg, self.layerNum, ccp(530,45), btnStr,btnPic1,btnPic2, btnFunc, {anchorCcp=ccp(0.5,0.5), scale=1,fsize=G_getLS(22,16)/1})
    rewardBtn:setEnabled(btnEnabled)
end

function acLmzjTaskDialog:updateUI()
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

function acLmzjTaskDialog:dispose()
    G_rp("public/acHwsr")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
