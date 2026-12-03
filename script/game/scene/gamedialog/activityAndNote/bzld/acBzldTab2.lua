acBzldTab2=commonDialog:new()

function acBzldTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    return nc
end

function acBzldTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acBzldTab2:initTableView()
    local bannerStr = "public/acBzld/ac_bzld_banner.png"
    local bannerBg = G_addSp_noPlist(self.bgLayer, bannerStr, ccp(G_SW/2,G_SH-77), {anchorCcp=ccp(0.5, 1), childNum=1})

    
    local function tqFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        --购买特权
        acBzldVoApi:showGiftSD(self.layerNum,self,function ()
            self:refreshZg()
            self:refreshTv()
        end)
    end
    
    local zg_f = G_addSp(bannerBg, ccp(483, 35), "ac_bzld_zg.png", {anchorCcp=ccp(0, 0)})
    local zg_btn = G_addSp(zg_f, ccp(0, -22), "ac_bzld_zg_btn.png", {callFun = tqFunc, anchorCcp=ccp(0, 0), childNum=1, touchNum=3, layerNum=self.layerNum})
    local tips1 = G_addWrapLb(zg_btn,getCenterPoint(zg_btn),getlocal("activity_fbReward_unlock"),G_getLS(20,18),150, {fColor1 = ccc3(128,255,209),anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.unlockLb = tips1

    local function zgBuyFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        --补给暂存箱子
        acBzldVoApi:showSupplySD(self.layerNum,self,function ()
            self:refreshZg()
        end)
    end
    local zgBuy_btn = G_addSp(bannerBg, ccp(-10,8), "ac_bzld_bjzcx_icon.png", {callFun = zgBuyFunc, anchorCcp=ccp(0, 0), childNum=1, touchNum=3, layerNum=self.layerNum})
    local tips2 = G_addWrapLb(zgBuy_btn,ccp(20,18),getlocal("ac_bzld_bjzcx"),G_getLS(20,18),400, {fColor1 = ccc3(128,255,209),anchorCcp=ccp(0,0.5), lbType="left"})
    zgBuy_btn:setVisible(acBzldVoApi:isShowSupply())
    self.zgBuy_btn = zgBuy_btn
    self:refreshZg()

    -- 任务
    local tvY = 62
    local tvH = G_SH - 320 - 77 - tvY
    self.allTaskList = acBzldVoApi:getAcTaskInfo() -- 任务数据

    local cellHeight = 135
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv2(self.bgLayer, ccp(0, tvY), self.layerNum, CCSizeMake(G_SW, tvH), callFun, callFun2, cellHeight, #self.allTaskList, {childNum = 3})

    local leftTime = G_getWeeTs(base.serverTime + 86400) - base.serverTime
    self.timeLeftLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2, 28), getlocal("ac_sjbjc_lb12",{GetTimeStrForFleetSlot(leftTime)}), G_getLS(18,16), G_SW-20, {fColor = G_ColorYellowPro,anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
end

function acBzldTab2:tvHandler(cell,idx,cellH)
    local allInfo=self.allTaskList[idx + 1]
    local cfg=allInfo.tCfg
    local taskSchedule=allInfo.finishNum or 0
    local appear = acBzldVoApi:getAppear()

    local maxNum=cfg.v or 0 -- 每次完成任务需要的进度（使用 v 字段）
    local curNum=math.min(maxNum, taskSchedule) -- 总进度

    local backSprite = G_addScale9Sp(cell, ccp(G_SW/2, 135), "ac_bzld_task_bg.png",CCRect(285, 100, 10, 5), CCSizeMake(G_SW-20, 130), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=1, layerNum=self.layerNum})
    local bkgW=G_getW(backSprite)
    local bkgH=G_getH(backSprite)

    local taskTitleBkg = G_addSp(backSprite, ccp(2, bkgH-3), "ac_bzld_task_title_bg.png", {anchorCcp=ccp(0, 1), childNum=2})
    local taskName=G_getTaskName(cfg.k,{curNum,maxNum})
    local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(20,18), CCSizeMake(600, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    taskNameLb:setPosition(15, G_getH(taskTitleBkg)/2)
    taskNameLb:setAnchorPoint(ccp(0, 0.5))
    taskTitleBkg:addChild(taskNameLb)

    local award = FormatItem(cfg.r, nil, true)

    -- 判断是否需要显示双倍奖励
    local vo = acBzldVoApi:getAcVo()
    local taskSInfo = vo and vo.task and vo.task[allInfo.tIndex]
    local receiveState = taskSInfo and taskSInfo[2] or 0
    local showDouble = false

    -- 如果已经领取过单倍且有直购，显示双倍奖励
    if receiveState == 1 and vo and vo.zg and vo.zg > 0 then
        showDouble = true
    end

    for j = 1, #award do
        local icon, iconScale = G_getItemIcon(award[j], 70, true, self.layerNum)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(ccp(25 + (j - 1) * 80, 45))
        backSprite:addChild(icon)
        if award[j].k == "p" then
            G_showPropDetail2(award[j].key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
        end

        -- 显示奖励数量（如果是双倍则乘以2）
        local rewardNum = award[j].num
        -- if showDouble then
        --     rewardNum = rewardNum * 2
        -- end

        local numLabel = GetTTFLabel("x"..FormatNumber(rewardNum), 20/iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)
    end

    local taskStatus = allInfo.tStatus -- 0  可领奖  1  未完成   2  已领取
    local isContinue = allInfo.isContinue or false  -- 是否是继续领取
    local needRecharge = allInfo.needRecharge or false  -- 是否需要充值
    local btnStr = getlocal("activity_heartOfIron_goto")
    if taskStatus == 0 then -- 可领取
        if isContinue then
            -- 第二次领取（继续领取）
            btnStr = getlocal("continue_to_receive")  -- "继续领取"
        else
            -- 第一次领取
            btnStr = getlocal("daily_scene_get")  -- "领取"
        end
    elseif taskStatus == 2 then --已领取
        btnStr = getlocal("activity_hadReward")
    end

    local function listBtnCallback()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if taskStatus == 1 then
            -- 未完成，跳转到对应功能
            if cfg.k == "dl2" then
                -- 登录任务，无需跳转
                G_showTipsDialog(getlocal("activity_hadReward"))
            elseif cfg.k == "gb" then
                -- 充值任务，跳转到充值
                vipVoApi:showRechargeDialog(self.layerNum + 1)
            elseif cfg.k == "fa" or cfg.k == "bb" or cfg.k == "km" or cfg.k == "ld" then
                G_goToDialog(cfg.k, self.layerNum + 1, true)
            else
                G_goToDialog2(cfg.k, self.layerNum + 1, true)
            end
        elseif taskStatus == 0 then
            if needRecharge then
                -- 需要充值才能继续领取，弹出充值直购弹窗
                acBzldVoApi:showGiftSD(self.layerNum, self, function()
                    self:refreshZg()
                    self:refreshTv()
                end)
            else
                -- 直接领取奖励
                local function refreshFunc()
                    self:refreshTv()
                end
                acBzldVoApi:getTaskReward(allInfo.tIndex, refreshFunc)
            end
        end
    end
    local btnPosX = 530
    local btnPosY = 55
    local btnItem
    local btnPic1,btnDownPic1 = "newUI_btn4.png", "newUI_btn4.png"
    local btnPic2,btnDownPic2 = "newUI_btn6.png","newUI_btn6.png"

    if taskStatus == 1 then
        btnItem = GetButtonItem(btnPic1, btnDownPic1, btnDownPic1, listBtnCallback, nil, " ", G_getLS(22,18))
    else
        btnItem = GetButtonItem(btnPic2, btnDownPic2, btnDownPic2, listBtnCallback, nil, " ", G_getLS(22,18))
    end
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(btnPosX, btnPosY))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
    backSprite:addChild(btnMenu, 2)
    -- btnItem:setScale(0.6)
    
    local btnLabel = GetTTFLabel(btnStr, G_getLS(20, 16))
    btnLabel:setAnchorPoint(ccp(0.5, 0.5))
    btnLabel:setPosition(btnPosX, btnPosY)
    backSprite:addChild(btnLabel, 3)
    
    if taskStatus == 2 then
        btnItem:setEnabled(false)
    else
        btnItem:setEnabled(true)
    end
end

function acBzldTab2:refreshZg()
    local str = acBzldVoApi:getRechargeState() and getlocal("command_finish_tip") or getlocal("activity_fbReward_unlock")
    self.unlockLb:setString(str)
    self.zgBuy_btn:setVisible(acBzldVoApi:isShowSupply())
    if acBzldVoApi:isupply() then
        self.zgBuy_btn:setVisible(false)
    end
end


function acBzldTab2:refreshTv()
    local acVo = acBzldVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        if self ~= nil and self.tv ~= nil then
            self.allTaskList = acBzldVoApi:getAcTaskInfo()
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acBzldTab2:tick()
    if G_isNull(self.timeLeftLb) == false then
        local leftTime = G_getWeeTs(base.serverTime + 86400) - base.serverTime
        if leftTime < 0 then
            self:refreshTv()
        else
            self.timeLeftLb:setString(getlocal("ac_sjbjc_lb12",{GetTimeStrForFleetSlot(leftTime)}))
        end
    end
end


function acBzldTab2:dispose()
    self.layerNum = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
