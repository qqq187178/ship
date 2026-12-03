acDouble112021BoxSDialog=newSmallDialog:new()

function acDouble112021BoxSDialog:new(cb)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.cb = cb

    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function acDouble112021BoxSDialog:initContent()

    if self:checkCanRefresh() == false then
        do return end
    end

    if tolua.cast(self.contentBg, "CCSprite") == nil then
        do return end
    end
    local vo = acDouble112019VoApi:getAcVo()
    self:updateTaskList()

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local topBg = G_addScale9Sp(self.contentBg, ccp(bgWidth/2,bgHeight-5), "ac_double112021_sdTopBg.png", CCRect(10,10,1,1), CCSizeMake(bgWidth-20,240), {anchorCcp=ccp(0.5,1),layerNum=self.layerNum+1})
    local titleBg = G_addScale9Sp(topBg, ccp(G_getW(topBg)/2,G_getH(topBg)), "ac_double112021_sdTitle.png", CCRect(32,10,1,1), CCSizeMake(bgWidth-20,28), {anchorCcp=ccp(0.5,1)})
    G_addLb(titleBg, ccp(G_getW(titleBg)/2,G_getH(titleBg)/2), getlocal("ac_double112021_sd_toptitle"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})
    G_addInfoBtn(topBg, self.layerNum+3, ccp(G_getW(topBg)-10,G_getH(topBg)+5), 5, "ac_double112021_sdInfo", {anchorCcp=ccp(1,1),touchNum=4})

    local itemPos = {ccp((bgWidth-20)/2-240,150),ccp((bgWidth-20)/2-144,150),ccp((bgWidth-20)/2-48,150),ccp((bgWidth-20)/2+48,150),ccp((bgWidth-20)/2+144,150),ccp((bgWidth-20)/2+240,150),ccp((bgWidth-20)/2-240,55),ccp((bgWidth-20)/2-144,55),ccp((bgWidth-20)/2-48,55),ccp((bgWidth-20)/2+48,55),ccp((bgWidth-20)/2+144,55)}
    self.checkBox = {}
    for k, v in pairs(vo.chooseType) do
        local function chooseType()
            local function getRawardCallback(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.double112019 then
                        acDouble112019VoApi:updateData(sData.data.double112019)
                    end
                    if self.tv then
                        self:updateTaskList()
                        self.tv:reloadData()
                    end
                    self:updateCheckBox()
                end
            end
            socketHelper:double112021Selectdg(v,getRawardCallback)
        end
        local itemBg = G_addSp(topBg, itemPos[k], "ac_double112021_sdItemBg.png", {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum+1,callFun=chooseType,touchNum=4})
        local itemPic = G_addSp(itemBg, ccp(G_getW(itemBg)/2,G_getH(itemBg)/2), "ac_double112021_p"..v..".png", {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum+1,callFun=chooseType,scale=0.6,touchNum=4})
        local checkBox = G_addSp(itemBg, ccp(G_getW(itemBg)-2,2), "ac_double112021_check0.png", {anchorCcp=ccp(1,0),layerNum=self.layerNum+1,callFun=chooseType,scale=0.8,touchNum=4})
        self.checkBox[v] = G_addSp(checkBox, ccp(G_getW(checkBox)/2,G_getH(checkBox)/2), "ac_double112021_check1.png", {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum+1,callFun=chooseType,touchNum=4})
        self:updateCheckBox()
    end

    self.tvW=bgWidth
    self.tvH=145
    self.tvLen=#vo.chargeList
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.contentBg, ccp(0,5), self.layerNum, CCSizeMake(self.tvW, bgHeight-260), callFun, callFun2, self.tvH, self.tvLen)

    --遮罩层
    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(- (self.layerNum - 1) * 20 - 100)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, (G_SH-bgHeight)/2))
    touchDialogBg:setOpacity(250)
    touchDialogBg:setAnchorPoint(ccp(0.5,0))
    touchDialogBg:setPosition(ccp(G_SW/2,0))
    self.dialogLayer:addChild(touchDialogBg,1)
    local touchDialogBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg1:setTouchPriority(- (self.layerNum - 1) * 20 - 100)
    touchDialogBg1:setContentSize(CCSizeMake(G_VisibleSizeWidth, (G_SH-bgHeight)/2))
    touchDialogBg1:setOpacity(250)
    touchDialogBg1:setAnchorPoint(ccp(0.5,1))
    touchDialogBg1:setPosition(ccp(G_SW/2,G_SH))
    self.dialogLayer:addChild(touchDialogBg1,1)
end

function acDouble112021BoxSDialog:updateCheckBox()
    local vo = acDouble112019VoApi:getAcVo()
    for k, v in pairs(self.checkBox) do
        if vo.selectdg and vo.selectdg == k then
            v:setVisible(true)
        else
            v:setVisible(false)
        end
    end
end

function acDouble112021BoxSDialog:updateTaskList()

    local vo = acDouble112019VoApi:getAcVo()
    self.taskLisk = {}
    local temp1 = {}
    local temp2 = {}
    for k, v in pairs(vo.chargeList) do
        if vo.chargeTaskList[k] and vo.chargeTaskList[k] == 1 then
            table.insert(temp2,v)
        elseif vo.charge >= v.value then
            table.insert(self.taskLisk,v)
        else
            table.insert(temp1,v)
        end
    end
    for k, v in pairs(temp1) do
        table.insert(self.taskLisk,v)
    end
    for k, v in pairs(temp2) do
        table.insert(self.taskLisk,v)
    end
    
end

function acDouble112021BoxSDialog:tvHandler(cell,idx,cellH)
    local tempItem = {double112019={{p0=1,index=1},{p1=1,index=2},{p2=1,index=3},{p3=1,index=4},{p4=1,index=5},{p5=1,index=6},{p6=1,index=7},{p7=1,index=8},{p8=1,index=9},{p9=1,index=10},{p10=1,index=11}}}
    local vo = acDouble112019VoApi:getAcVo()
    local taskBg = G_addScale9Sp(cell, ccp(10,0), "newCellBg.png", CCRect(14,14,14,14), CCSizeMake(self.tvW-20,135), {anchorCcp=ccp(0,0)})
    local taskNameBg = G_addSp(taskBg, ccp(5,G_getH(taskBg)-5), "ac_double112021_tasknameBg.png", {anchorCcp=ccp(0,1)})

    local taskCfg = self.taskLisk[idx+1]
    local taskName = G_getTaskName(taskCfg.task,{FormatNumber(vo.charge),FormatNumber(taskCfg.value),taskCfg.value2})
    local taskNameLb = G_addWrapLb(taskNameBg, ccp(10, G_getH(taskNameBg) - 15), taskName, G_getLS(20,14), G_getW(taskNameBg) - 10, {anchorCcp=ccp(0, 0.5), lbType="left"})

    local itemBg = G_addSp(taskBg, ccp(45,45), "ac_double112021_sdItemBg.png", {anchorCcp=ccp(0.5,0.5)})
    
    if vo.selectdg then
        -- G_addSp(itemBg, ccp(G_getW(itemBg)/2,G_getH(itemBg)/2), "ac_double112021_p"..vo.selectdg..".png", {anchorCcp=ccp(0.5,0.5),scale=0.6})
        local showItem = FormatItem(tempItem,nil,true)[vo.selectdg+1]
        if vo.scratchTb and vo.scratchTb["g"..vo.selectdg] ~= nil then
            showItem.num = vo.scratchTb["g"..vo.selectdg]
        else
            showItem.num = 0
        end
        G_addItem(itemBg, self.layerNum+1, ccp(G_getW(itemBg)/2,G_getH(itemBg)/2), 80, showItem, {isNoBg=true,anchorCcp=ccp(0.5,0.5)})
    end
    local startPosX = 45+90
    for k, v in pairs(FormatItem(taskCfg.r,nil,true)) do
        G_addItem(taskBg, self.layerNum+1, ccp(startPosX,45), 80, v, {anchorCcp=ccp(0.5,0.5),isShowNum=true})
        startPosX = startPosX + 90
    end
    G_addLb(itemBg, ccp(G_getW(itemBg),0), "x"..FormatNumber(taskCfg.nums), 18, {anchorCcp=ccp(1,0)})

    local function getReward()
        if vo.selectdg == nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_double112021_chooseDG"),30)
            return
        end
        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.double112019 then
                    acDouble112019VoApi:updateData(sData.data.double112019)
                    FormatItem2(sData.data.double112019.r, nil, true)
                    G_dadian2("ac_d112021_task_"..taskCfg.index.."_"..vo.selectdg,1)
                end
                if self.tv then
                    self:updateTaskList()
                    self.tv:reloadData()
                end
                if self.cb then
                    self.cb()
                end
            end
        end
        socketHelper:double112021TaskReward(taskCfg.index,getRawardCallback)
    end
    local function gotoTask()
        G_closeAllCommonDialog()
        G_closeAllSmallDialog()
        vipVoApi:showRechargeDialog(self.layerNum)
    end
    local btnStr = getlocal("daily_scene_get")
    local btnPic = "newUI_btn2.png"
    local btnFun = getReward
    local enabled = true
    if vo.chargeTaskList[taskCfg.index] and vo.chargeTaskList[taskCfg.index] == 1 then
        enabled = false
        btnStr = getlocal("activity_hadReward")
    elseif vo.charge >= taskCfg.value then
    else
        btnStr = getlocal("activity_heartOfIron_goto")
        btnPic = "newUI_btn1.png"
        btnFun = gotoTask
    end
    G_addBtn(taskBg, self.layerNum, ccp(G_getW(taskBg)-10,G_getH(taskBg)/2), btnStr, btnPic, btnPic, btnFun, {anchorCcp=ccp(1,0.5),enabled=enabled})
    
end