-- 活动 军事展览馆 委托任务展示界面
acJszlgTaskInfoDialog=commonDialog:new()

function acJszlgTaskInfoDialog:new(closeCallFunc)
    local nc={
    }

    setmetatable(nc,self)
    self.__index=self
    nc.callFunc=closeCallFunc
    nc.taskBarTb={}
    G_ap("public/acJszlg/acJszlgEff")

    return nc
end

function acJszlgTaskInfoDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    if self.bgLayer then
        self.bgLayer:setOpacity(0)
    end

    self.openTs = base.serverTime

    self:initContent()

    -- 点旁边关闭界面用的
    local function touchFunc()
        if self.callFunc then
            self.callFunc()
        end
        self:close()
    end
    local botBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, touchNum=1, callFun=touchFunc, opacity=180})

end

function acJszlgTaskInfoDialog:initContent()
    -- 背景
    local contentBkg = G_addSp_noPlist(self.bgLayer, "public/acJszlg/ac_jszlg_bkg3.png", ccp(G_SW/2, G_SH/2), {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=2, layerNum=self.layerNum})

    local lbX = 190
    -- 标题
    local titleLb = G_addLb(contentBkg, ccp(lbX, G_getH(contentBkg)-117), getlocal("ac_jszlg_lb_taskTitle"), G_getLS(30, 20), {anchorCcp=ccp(0.5, 0.5), childNum=3, boldFlag=true})
    titleLb:setRotationX(15)

    -- 倒计时
    self.timeLb = G_addLb(contentBkg, ccp(130, G_getH(contentBkg)-178), " ", 18, {anchorCcp=ccp(0,0.5)})

    -- 任务标题
    local titleLb2 = G_addLb(contentBkg, ccp(lbX, G_getH(contentBkg)-240), getlocal("ac_jszlg_lb_todayTask"), G_getLS(18, 16), {anchorCcp=ccp(0.5, 0)})

    -- 任务进度展示
    local taskBarBg = G_addSp(contentBkg, ccp(lbX, G_getH(contentBkg)-260), "ac_jszlg_taskBarBg.png", {anchorCcp=ccp(0.5, 0.5),childNum=2})
    local barX = 2
    for i = 1, 3, 1 do
        local taskBar = G_addSp(taskBarBg, ccp(barX, G_getH(taskBarBg)/2), "ac_jszlg_taskBar.png", {anchorCcp=ccp(0, 0.5),childNum=1})
        self.taskBarTb[i] = taskBar
        self.taskBarTb[i]:setOpacity(0)
        barX = barX + G_getW(taskBar) - 3
    end
    self.taskSchLb = G_addLb(taskBarBg, getCenterPoint(taskBarBg), " ", 16, {anchorCcp=ccp(0.5, 0.5)})

    -- 前往组装按钮
    local function goFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:close()
    end
    local btnGO = G_addBtn(contentBkg, self.layerNum, ccp(G_getW(contentBkg)/2, 30), getlocal("ac_jszlg_lb_btnGo"), "newUI_btn5.png", "newUI_btn5.png", goFunc, {anchorCcp=ccp(0.5, 0), childNum=3, touchNum = 3})

    self:refreshUI()
end

function acJszlgTaskInfoDialog:refreshUI()
    if self.UIPanel and tolua.cast(self.UIPanel, "CCNode") then
        self.UIPanel:removeFromParentAndCleanup(true)
        self.UIPanel = nil
    end

    local UIPanel=G_addSp_noPlist(self.bgLayer, "public/acJszlg/ac_jszlg_bkg3.png", ccp(G_SW/2, G_SH/2), {anchorCcp=ccp(0.5, 0.5), childNum=3})
    UIPanel:setOpacity(0)
    self.UIPanel=UIPanel

    local todayTaskInfo = acJszlgVoApi:getTodayTaskInfo()
    local weaponList = todayTaskInfo[1] -- 当天需要组装的所有武器
    local curWeaponIndex = todayTaskInfo[2] -- 当前需要组装的是哪一个
    local curWeaponIsFinish = todayTaskInfo[3] -- 当前武器是否组装
    local boxRewardGetStatus = todayTaskInfo[4] -- 宝箱奖励领取状态
    local curWeaponId = weaponList and weaponList[curWeaponIndex] or nil

    -- 任务进度
    local curSchedule
    local maxSchedule = 3
    if curWeaponIsFinish == 1 then
        curSchedule = curWeaponIndex
    else
        curSchedule = curWeaponIndex - 1
    end
    if self.taskSchLb and tolua.cast(self.taskSchLb, "CCLabelTTF") then
        self.taskSchLb:setString(getlocal("ac_redbagback_lb3", {curSchedule, maxSchedule}))
    end

    for i=1, 3, 1 do
        if self.taskBarTb[i] and tolua.cast(self.taskBarTb[i], "LuaCCSprite") then
            if i <= curSchedule then
                self.taskBarTb[i]:setOpacity(255)
            else
                self.taskBarTb[i]:setOpacity(0)
            end
        end
    end
    local iconY = G_getH(UIPanel)-365

    -- 宝箱
    local boxSp, boxSp_open
    local function showRPreviewSD()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local canGet = acJszlgVoApi:getTodayTaskRewardCanGet()
        -- 即将获得的奖励数据
        if canGet == true then -- 直接领奖
            local function refreshUI()
                if G_checkCanRrefreshAfterRequest(self) == true then
                    -- 宝箱打开的特效
                    if boxSp and tolua.cast(boxSp, "LuaCCSprite") then
                        local rewardEffSp = boxSp:getChildByTag(100)
                        -- 移除掉现有的可领取的特效
                        if rewardEffSp and tolua.cast(rewardEffSp, "CCSprite") then
                            rewardEffSp:removeFromParentAndCleanup(true)
                            rewardEffSp = nil
                        end

                        local function effEnd()
                            self:update()
                        end
                        -- 宝箱打开的特效
                        G_addOneEff(boxSp, getCenterPoint(boxSp), 9, "ac_jszlg_openBoxEff_", {delay = 0.1, childNum=2,isblend=false, startIdx=0, isOne=true, callBack=effEnd})
                    end
                end
            end
            acJszlgVoApi:getDailyReward(refreshUI, self.layerNum+1)
        else -- 奖励展示
            local curDay = acJszlgVoApi:getAcCurDays()
            local dailyList = acJszlgVoApi:getAcCfg("dailyList")
            local maxDay = #dailyList
            local showDayIdx = math.min(curDay, maxDay)
            local rCfg = dailyList[showDayIdx].r

            local todayTaskInfo = acJszlgVoApi:getTodayTaskInfo()
            local btnStr = getlocal("confirm")
            local btnEnabled = true
            if todayTaskInfo and todayTaskInfo[4] == 1 then -- 已经领取过了
                btnStr = getlocal("activity_hadReward")
                btnEnabled = false
            end

            acJszlgVoApi:showRewardPreviewSD(self.layerNum+1, rCfg, getlocal("ac_jszlg_lb_rewardTitle"), getlocal("ac_jszlg_lb_rewardDesc"), btnStr, btnEnabled)
        end
    end

    boxSp = G_addSp(UIPanel, ccp(285, G_getH(UIPanel)-257), "ac_jszlg_box.png", {anchorCcp=ccp(0, 0.5),childNum=3, touchNum=3, layerNum=self.layerNum, callFun=showRPreviewSD, opacity=0})
    boxSp_open = G_addSp(UIPanel, ccp(285, G_getH(UIPanel)-257), "ac_jszlg_boxOpen.png", {anchorCcp=ccp(0, 0.5),childNum=3, opacity=0})
    if boxRewardGetStatus == 1 then
        boxSp:setOpacity(0)
        boxSp_open:setOpacity(255)
    else
        local canGet = acJszlgVoApi:getTodayTaskRewardCanGet()
        boxSp_open:setOpacity(0)
        if canGet == true then
            boxSp:setOpacity(0)
            local boxEffSp = G_addOneEff(boxSp, getCenterPoint(boxSp), 9, "ac_jszlg_canRewardEff_", {delay = 0.1, childNum=2,isblend=false, startIdx=0, tag=100})
            -- 晃一晃
            local time = 0.11
            local rotate1 = CCRotateTo:create(time, 15)
            local rotate2 = CCRotateTo:create(time, -15)
            local rotate3 = CCRotateTo:create(time, 10)
            local rotate4 = CCRotateTo:create(time, -10)
            local rotate5 = CCRotateTo:create(time, 0)
            local delay = CCDelayTime:create(1)
            local acArr = CCArray:create()
            acArr:addObject(rotate1)
            acArr:addObject(rotate2)
            acArr:addObject(rotate3)
            acArr:addObject(rotate4)
            acArr:addObject(rotate5)
            acArr:addObject(delay)
            local seq = CCSequence:create(acArr)
            local repeatForever = CCRepeatForever:create(seq)
            boxEffSp:runAction(repeatForever)
        else
            boxSp:setOpacity(255)
        end
    end
    
    -- 今天的组装任务完成了
    if curWeaponIndex == 3 and curWeaponIsFinish == 1 then
        G_addLb(UIPanel, ccp(G_getW(UIPanel)/2, iconY), getlocal("ac_jszlg_lb_taskFinishDesc"), G_getLS(22, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2, fColor=ccc3(171, 139, 79)})
        do return end
    end

    -- 当前组装任务信息展示
    local weaponIconStr = ""
    if curWeaponId then
        weaponIconStr = acJszlgVoApi:getWeaponIconStr(curWeaponId)
    end
    local weaponCfgInfo = acJszlgVoApi:getWeaponCfg(curWeaponId)
    local needMaterialInfo = weaponCfgInfo and weaponCfgInfo.need or nil
    -- 武器图标
    local weaponIcon = G_addSp(UIPanel, ccp(G_getW(UIPanel)-190, iconY), weaponIconStr, {anchorCcp=ccp(0.5, 0.5),childNum=2, scale=0.5})

    local propList = acJszlgVoApi:getAcCfg("acProp")
    local propInfo = FormatItem(propList, nil, true)

    local iconSize = 80
    local iconX = 90
    local needLbY = iconY - iconSize/2 + 5
    -- 材料1
    local propIcon1=G_getItemIcon(propInfo[1], iconSize, true, self.layerNum)
    propIcon1:setAnchorPoint(ccp(0, 0.5))
    propIcon1:setPosition(ccp(iconX, iconY))
    propIcon1:setTouchPriority(-(self.layerNum-1)*20-3)
    UIPanel:addChild(propIcon1,1)
    if needMaterialInfo and needMaterialInfo[1] then
        G_addLb(UIPanel, ccp(iconX+iconSize-5, needLbY), "x"..needMaterialInfo[1][1], 16, {anchorCcp=ccp(1, 0), childNum=2})
    end
    iconX = iconX + 90 + 5

    -- 加号
    local spAdd = G_addSp(UIPanel, ccp(iconX, iconY), "ac_jszlg_plus.png", {anchorCcp=ccp(0, 0.5),childNum=1})
    iconX = iconX + G_getW(spAdd) + 5

    -- 材料2
    local propIcon2=G_getItemIcon(propInfo[2], iconSize, true, self.layerNum)
    propIcon2:setAnchorPoint(ccp(0, 0.5))
    propIcon2:setPosition(ccp(iconX, iconY))
    propIcon2:setTouchPriority(-(self.layerNum-1)*20-3)
    UIPanel:addChild(propIcon2,1)
    if needMaterialInfo and needMaterialInfo[1] then
        G_addLb(UIPanel, ccp(iconX+iconSize-5, needLbY), "x"..needMaterialInfo[2][1], 16, {anchorCcp=ccp(1, 0), childNum=2})
    end
    iconX = iconX + 90 + 5

    -- 箭头
    local spAdd = G_addSp(UIPanel, ccp(iconX, iconY), "ac_jszlg_arrow.png", {anchorCcp=ccp(0, 0.5),childNum=1})
end

function acJszlgTaskInfoDialog:update()
    self:refreshUI()
end

function acJszlgTaskInfoDialog:tick()
    local vo=acJszlgVoApi:getAcVo()
    if activityVoApi:isStart(vo)==false then
        self:close()
        do return end
    end

    -- 倒计时刷新
    if self.timeLb and tolua.cast(self.timeLb, "CCLabelTTF") then
        local nowTime = base.serverTime
        local todayZeroTime = G_getWeeTs(nowTime)
        local tomorrowZeroTime = todayZeroTime + 86400
        local timeStr = GetTimeStrForFleetSlot(tomorrowZeroTime - nowTime)
        self.timeLb:setString(timeStr)
    end

    -- 跨天数据刷新
    if G_isToday(self.openTs)==false then
        self.openTs = base.serverTime
		-- 刷新接口
        local function refreshFunc()
            self:update()
        end
        acJszlgVoApi:requestInitData(refreshFunc)
	end
end

function acJszlgTaskInfoDialog:dispose()
    G_rp("public/acJszlg/acJszlgEff")
    G_rj("public/acJszlg/ac_jszlg_bkg3.png")
    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end