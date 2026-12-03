-- 活动天外来敌 抗击任务
acTwldTaskSD=newSmallDialog:new()

function acTwldTaskSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acTwldTaskSD:disposeOther()
    base:removeFromNeedRefresh(self)
end


function acTwldTaskSD:initContent()
    self:initBoxSchedule()
    self:initTaskInfo()
end

function acTwldTaskSD:initBoxSchedule()
    
    if G_isNull(self.boxLayer) == false then
        self.boxLayer:removeFromParentAndCleanup(true)
        self.boxLayer = nil
    end

    self.boxLayer = CCLayer:create()
    self.boxLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.boxLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.boxLayer, 1)

    local topBgSp = G_addSp(self.boxLayer, ccp(self.dialogWidth/2, self.dialogHeight-50), "acTwld_taskTopBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=0})
    
    local cur = acTwldVoApi:getMyDmg()

    self.boxScheduleBar = AddProgramTimer(self.boxLayer,ccp(self.dialogWidth/2,self.dialogHeight-125),11,12, nil,"acTwld_taskBar1.png","acTwld_taskBar2.png",13)
    self.boxScheduleBar:setPercentage(0)

    local dmgBgSp = G_addSp(self.boxLayer, ccp(G_getPx(self.boxScheduleBar)-G_getW(self.boxScheduleBar)/2+23, G_getPy(self.boxScheduleBar)+8), "acTwld_taskDmgBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10})

    G_addWrapLb(dmgBgSp, ccp(G_getW(dmgBgSp)/2, 27), cur, 18, G_getW(dmgBgSp), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=ccc3(248,219,101)})

    G_addWrapLb(dmgBgSp, ccp(G_getW(dmgBgSp)/2-35, -5), getlocal("ac_twld_taskMyDmg"), G_getLS(20,16), 200, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})

    local boxCfg = acTwldVoApi:getCfg("progressList")

    local function clickHandler(p1,p2,tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local idx = tag - 100

        if acTwldVoApi:checkBoxCanReward(idx) == false then
            local cfg = boxCfg[idx]
            G_showReward5(self.layerNum+1, CCSizeMake(530, 200), nil, cfg.r, getlocal("ac_zbjlds_rewardDisplay"), 4, {showProNum=true})
            do return end
        end

        local function rCallBack()
            self:initBoxSchedule()
        end
        acTwldVoApi:requestBoxReward(rCallBack)
    end

    local posXTb = {120,210,300,390,470}

    for k, v in pairs(boxCfg) do
        
        local boxPic = "acTwld_taskBox1.png"
        if cur >= v.n and acTwldVoApi:checkBoxCanReward(k) == false then
            boxPic = "acTwld_taskBox2.png"
        end
        local boxSp = G_addSp(self.boxScheduleBar, ccp(posXTb[k], G_getH(self.boxScheduleBar)/2), boxPic, {touchNum=6, layerNum=self.layerNum, callFun=clickHandler, anchorCcp=ccp(0.8,0.2), childNum=3, tag=100+k})

        local needNumBgSp = G_addSp(self.boxScheduleBar, ccp(G_getPx(boxSp)+G_getW(boxSp)*0.2+5, G_getPy(boxSp)-G_getH(boxSp)*0.2+7), "acTwld_taskNumBg.png", {noTouch=true, anchorCcp=ccp(1,0.5), childNum=5})

        G_addWrapLb(needNumBgSp, ccp(G_getW(needNumBgSp)-4, G_getH(needNumBgSp)/2), v.n, 18, G_getW(needNumBgSp), {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})

        if cur >= v.n then
            self.boxScheduleBar:setPercentage(posXTb[k]/G_getW(self.boxScheduleBar)*100)

            if acTwldVoApi:checkBoxCanReward(k) == true then
                G_addShake(boxSp)
            end
        end
    end

end

function acTwldTaskSD:initTaskInfo()

    local leftTime = G_getWeeTs(base.serverTime + 86400) - base.serverTime
    self.timeLeftLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-210), getlocal("ac_hdsg_taskLeftTime",{GetTimeStrForFleetSlot(leftTime)}), G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local tvY = 20
    local tvH = G_getPy(self.timeLeftLb) - G_getH(self.timeLeftLb)/2 - 10 - 20

    self.tData = acTwldVoApi:getTaskList()
    self.tvNum = #self.tData
    -- tv
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.dialogWidth, tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(self.tv)

    base:addNeedRefresh(self)
end

function acTwldTaskSD:eventHandler(handler, fn, idx, cel)
    local cellHeight = 150
    local cellW = self.dialogWidth
    if fn == "numberOfCellsInTableView" then
        return self.tvNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(cellW, cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local tCfg = self.tData[idx + 1]
        local tIndex = tCfg.i
        local needSch = tCfg.v
        local curSch = acTwldVoApi:getTaskCurValue(tIndex)

        -- 背景
        local tBg = G_addScale9Sp(cell, ccp(cellW/2, cellHeight/2), "newUI_bkg1.png", CCRect(19, 19, 2, 2), CCSizeMake(cellW-20, cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=0})
        -- 标题
        local titleBg = G_addSp(tBg, ccp(2, G_getH(tBg)), "newUI_taskTitleBg.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=0})

        if curSch > needSch then
            curSch = needSch
        end

        local taskStr = getlocal("activity_chunjiepansheng_" .. tCfg.t .. "_title",{curSch,needSch})
        if G_checkIsSameString(tCfg.t, "gs") == true then
            taskStr = getlocal("activity_chunjiepansheng_" .. tCfg.t .. "_title",{needSch})
        end

        -- 任务描述 
        local taskNameLb = G_addWrapLb(titleBg, ccp(15, G_getH(titleBg)/2), taskStr, G_getLS(20,16), G_getW(tBg)-40, {anchorCcp=ccp(0, 0.5),lbType="left", lbTypeV="center", childNum=2})

        -- 领取按钮
        local function getFunc()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            
            if acTwldVoApi:checkIsDisplayStatus() == true then
                G_showTipsDialog(getlocal("backstage1986"))
                do return end
            end

            if acTwldVoApi:getTaskHadReward(tIndex) == false then
                if acTwldVoApi:getTaskCurValue(tIndex) >= tCfg.v then
                    local function rwdCallBack()
                        self:refreshTv()
                    end
                    acTwldVoApi:requestTaskReward(rwdCallBack)
                else
                    self:close()
                    G_goToDialog(tCfg.t, 4, true)
                end
            end
        end
        local btnStr = getlocal("activity_heartOfIron_goto")
        local btnPic = "newUI_btn5.png"
        local btnEnabled = true
        if acTwldVoApi:getTaskHadReward(tIndex) == true then
            btnStr = getlocal("activity_hadReward")
            btnEnabled = false
        elseif curSch >= needSch then
            btnStr = getlocal("daily_scene_get")
            btnPic = "newUI_btn6.png"
        end
        local btnGet = G_addBtn(tBg, self.layerNum, ccp(G_getW(tBg)-10, 55), btnStr, btnPic, btnPic, getFunc, {anchorCcp=ccp(1, 0.5), childNum=1, touchNum=4,fsize = G_getLS(20,16)/0.85, scale=0.85})
        btnGet:setEnabled(btnEnabled)

        -- 任务奖励展示
        local rewrdInfo = FormatItem(tCfg.r, nil, true)
        local iconSize = 80
        local iconInterval = 10
        local rewardIconY = 20 + iconSize/2
        local iconBeginX = 15
        for k, v in pairs(rewrdInfo) do
            G_addItem(tBg, self.layerNum, ccp(iconBeginX + (k-1)*(iconSize + iconInterval), rewardIconY), iconSize, v, {anchorCcp=ccp(0,0.5),touchNum=3,childNum=2,isShowNum=true})
        end 
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function acTwldTaskSD:refreshTv()
    if self:checkLayerValid() == false then
        do return end
    end
    self.pauseTick = true
    self.tData = acTwldVoApi:getTaskList()
    self.tvNum = #self.tData
    self.tv:reloadData()
    self.pauseTick = false
end

function acTwldTaskSD:tick()
    if self:checkLayerValid() == false then
        do return end
    end

    if self.pauseTick == true then
        do return end
    end

    if G_isNull(self.timeLeftLb) == false then
        local leftTime = G_getWeeTs(base.serverTime + 86400) - base.serverTime
        if leftTime < 0 then
            self:refreshTv()
        else
            self.timeLeftLb:setString(getlocal("ac_hdsg_taskLeftTime",{GetTimeStrForFleetSlot(leftTime)}))
        end
    end

end