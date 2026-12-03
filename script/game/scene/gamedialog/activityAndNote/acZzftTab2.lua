-- 组装飞艇 任务
acZzftTab2=commonDialog:new()

function acZzftTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acZzftTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acZzftTab2:initTableView()
    -- banner
    local bannerBg = G_addSp_noPlist(self.bgLayer, "public/acZzft/ac_zzft_tab2_banner.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, G_SH-180), 5, "ac_zzft_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{}, {}}})

    -- 累充任务信息
    self:refreshChargeBar()
    -- 其他任务
    local tvY = 10
    local tvH = G_SH-405-tvY
    self.allTaskList = acZzftVoApi:getAllTaskInfo() -- 任务数据

    local cellHeight = 175
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0, tvY), self.layerNum, CCSizeMake(G_SW, tvH), callFun, callFun2, cellHeight, #self.allTaskList, {childNum = 3})

    -- 火星底
    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0), childNum=1})
end

function acZzftTab2:tvHandler(cell,idx,cellH)
    local allInfo=self.allTaskList[idx + 1]
    local cfg=allInfo.cfg
    local info=allInfo.info
    
    local maxNum=cfg.value -- 每次完成任务需要的进度
    local curNum=math.min(maxNum, info[1]) -- 总进度

    local titleBgStr = "newUI_taskTitleBg.png"
    local taskBgStr = "bagItemBg2.png"
    local bgRect = CCRect(285, 100, 10, 5)

    if cfg.reset == -1 then
        titleBgStr = "ac_zzft_taskTitleBg.png"
        taskBgStr = "ac_zzft_taskBg.png"
        bgRect = CCRect(23, 15, 1, 1)
    end

    local backSprite = G_addScale9Sp(cell, ccp(G_SW/2, cellH), taskBgStr, bgRect, CCSizeMake(G_SW-20, cellH-5), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=1, layerNum=self.layerNum})
    -- G_addSp(backSprite, ccp(G_getW(backSprite),0), "bagItemBg3.png", {anchorCcp=ccp(1,0), childNum=1})
    local bkgW=G_getW(backSprite)
    local bkgH=G_getH(backSprite)
    local taskTitleBkg = G_addSp(backSprite, ccp(2, bkgH-3), titleBgStr, {anchorCcp=ccp(0, 1), childNum=2})

    local bkgW=backSprite:getContentSize().width
    local bkgH=backSprite:getContentSize().height
    
    local taskName=G_getTaskName(cfg.type,{curNum,maxNum})
    if cfg.type == "lc" then
        taskName=G_getTaskName(cfg.type,{info[1],maxNum})
    elseif cfg.type == "xf" then
        taskName=getlocal("ac_zzft_lb_taskDesc_"..cfg.type, {info[1],maxNum})
        -- G_getTaskName(cfg.type,{curNum,maxNum})
    end
    local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(22,18), CCSizeMake(G_getW(backSprite)-20, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    taskNameLb:setPosition(15, G_getH(taskTitleBkg)/2)
    taskNameLb:setAnchorPoint(ccp(0, 0.5))
    taskTitleBkg:addChild(taskNameLb)

    local award = FormatItem(cfg.r, nil, true)
    for j = 1, #award do
        local icon, iconScale = G_getItemIcon(award[j], 100, true, self.layerNum)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(ccp(15 + (j - 1) * 90, 15))
        backSprite:addChild(icon)
        if award[j].type == "p" then
            G_showPropDetail2(award[j].key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
        end
        
        local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20/iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)
    end

    local taskStatus = acZzftVoApi:getTaskAwardState(allInfo.originIndex) -- 0 未完成 1 可领取但是没领取 2 完成了
    local btnStr = getlocal("activity_heartOfIron_goto")
    if taskStatus == 1 then -- 可领取且未领取
        btnStr = getlocal("daily_scene_get")
        if cfg.reset == -1 then
            local canGetNum = math.floor(info[1]/maxNum)
            btnStr = getlocal("ac_redbagback_lb5", {canGetNum}) 
        end
    elseif taskStatus == 2 then --已领取
        btnStr = getlocal("activity_hadReward")
    elseif taskStatus == 0 and cfg.type == "dl2" then
        btnStr = getlocal("local_war_incomplete")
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
        if taskStatus == 0 then
            G_goToDialog(cfg.type, self.layerNum + 1, true)
        elseif taskStatus == 1 then
            local function refreshFunc()
                self:updateUI()
            end
            local tIndex = nil
            if cfg.reset ~= -1 then
                tIndex = cfg.tIdx
            end
            acZzftVoApi:getTaskReward(tIndex, cfg.type, refreshFunc, cfg.tIdx)
        end
    
    end
    local btnPosX = G_getW(backSprite) - 92
    local btnPosY = 55
    local btnItem
    local btnPic1,btnDownPic1 = "newUI_btn5.png", "newUI_btn5.png"
    local btnPic2,btnDownPic2 = "newUI_btn4.png","newUI_btn4.png"

    if taskStatus == 0 then
        btnItem = GetButtonItem(btnPic1, btnDownPic1, btnDownPic1, listBtnCallback, nil, " ", G_getLS(22,18))
    else
        btnItem = GetButtonItem(btnPic2, btnDownPic2, btnDownPic2, listBtnCallback, nil, " ", G_getLS(22,18))
    end
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(btnPosX, btnPosY))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    backSprite:addChild(btnMenu, 1)
    
    local btnLabel = GetTTFLabel(btnStr, G_getLS(20, 16))
    btnLabel:setAnchorPoint(ccp(0.5, 0.5))
    btnLabel:setPosition(btnPosX, btnPosY)
    backSprite:addChild(btnLabel, 2)
    
    if taskStatus == 2 or (taskStatus == 0 and cfg.type == "dl2") then
        btnItem:setEnabled(false)
    else
        btnItem:setEnabled(true)
    end
end

function acZzftTab2:updateUI()
    local acVo = acZzftVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        if self ~= nil and self.tv ~= nil then
            self.allTaskList = acZzftVoApi:getAllTaskInfo()
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

-- 累计充值的进度条
function acZzftTab2:refreshChargeBar()
    if self.barBg and tolua.cast(self.barBg, "LuaCCScale9Sprite") then
        self.barBg:removeFromParentAndCleanup(true)
        self.barBg = nil
    end
    local barBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH - 155), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 245), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, touchNum=4, opacity=0})
    self.barBg = barBg

    -- 标题
    local titleBg = G_addSp(barBg, ccp(0, G_getH(barBg)-35), "ac_zzft_titleBg.png", {anchorCcp=ccp(0, 1), childNum=1})
    local titleLb = G_addLb(titleBg, ccp(15, G_getH(titleBg)-20), getlocal("ac_zzft_lb_chargeTitle"), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})

    -- 进度条
    local chargeCfg = acZzftVoApi:getChargeTaskCfg()
    local stageNum = #chargeCfg
    local rechargeValue = acZzftVoApi:getTotalChargeValue()
    local minGems,maxGems = 0, chargeCfg[stageNum].value
    local chargeInfo = acZzftVoApi:getChargeInfo()

    local function gerNexNum(i)
        if i < 1 then
            return 0
        end
        return chargeCfg[i].value
    end
     
    local function getPer()
        local pW=100/stageNum
        local per=0
        for i=1,stageNum do
            local preNum=gerNexNum(i-1)
            local curNum=gerNexNum(i)
            
            if rechargeValue>=curNum then
                per=per+pW
            else
                per=per+(rechargeValue-preNum)/(curNum-preNum)*pW
                return per
            end
        end
        return per
    end
    local percent = getPer()
    if rechargeValue >= maxGems then
        percent = 1
    elseif rechargeValue > minGems then
        percent = percent/100
    end
     
    local barX,barY = G_getW(barBg)/2, 83
    local barScaleX = 1.0
    local barName1 = "ac_zzft_proBg.png"
    local barName2 = "ac_zzft_pro.png"
    AddProgramTimer(barBg,ccp(barX,barY),11,12,nil,barName1,barName2,13,barScaleX,1)
    local rechargeBar = tolua.cast(barBg:getChildByTag(11),"CCProgressTimer")
    rechargeBar:setPercentage(percent*100)

    local barBkg = barBg:getChildByTag(13)
     
    local function showRewardFun(p1, p2, tag)
        G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), nil, nil, {}, {chargeCfg[tag].r}, getlocal("ac_zzft_lb_chargeTitleSD", {chargeCfg[tag].value}))
    end
    
    -- 领取充值进度奖励
    local function drawFun(p1, p2, tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function rechargeCallback(fn, data)
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:refreshChargeBar()
            end
        end

        acZzftVoApi:getTaskReward(tag, "gba", rechargeCallback, chargeCfg[tag].tIdx)
    end
    
    local eachBoxInterval = G_getW(barBkg)/stageNum
    for i=1, stageNum do -- 充值进度
        local singleCfg = chargeCfg[i]
        local need = singleCfg.value
        local bx = (i - 1) * eachBoxInterval + eachBoxInterval
        local boxY = 130

        local boxBg = G_addSp(barBg, ccp(bx, boxY), "ac_zzft_boxBg.png", {anchorCcp=ccp(0.5, 0.5), layerNum = self.layerNum,touchNum=1})
     
        local boxPic="ac_zzft_box.png"
        if chargeInfo[i] and chargeInfo[i] > 0 then
            boxPic="ac_zzft_boxOpen.png" 
        end
     
        local btn = nil
        if need > rechargeValue or (chargeInfo[i] and chargeInfo[i] > 0) then
            btn = G_addSp(boxBg, getCenterPoint(boxBg), boxPic, {anchorCcp=ccp(0.5, 0.5), callFun = showRewardFun, childNum=5, tag = i, layerNum = self.layerNum,touchNum=5})
        else
            btn = G_addSp(boxBg, getCenterPoint(boxBg), boxPic, {anchorCcp=ccp(0.5, 0.5), callFun = drawFun, childNum=5, tag = i, layerNum = self.layerNum,touchNum=5})
            
            local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
	        lightSp:setAnchorPoint(ccp(0.5,0.5))
	        lightSp:setPosition(ccp(btn:getContentSize().width / 2,btn:getContentSize().height/2))
	        btn:addChild(lightSp, -2)
            lightSp:setScale(0.3)

            local lightSp2 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
	        lightSp2:setAnchorPoint(ccp(0.5,0.5))
	        lightSp2:setPosition(ccp(btn:getContentSize().width / 2,btn:getContentSize().height/2))
	        btn:addChild(lightSp2, -1)
            lightSp2:setScale(0.3)
            local rotate = CCRotateBy:create(2, 360)
            lightSp2:runAction(CCRepeatForever:create(rotate))
        end

        -- 需要数量
        G_addLb(barBg, ccp(bx, boxY - 70), need, 20, {anchorCcp=ccp(0.5,0.5), childNum = 6})
        if need > rechargeValue  then 
            -- btn:setColor(G_ColorGray)
        end
    end

    -- 当前充值进度
    G_addLb(barBg, ccp(20, 5), getlocal("ac_tzdh_recharge", {rechargeValue}), G_getLS(20,18), {fColor=ccc3(255, 255, 255), anchorCcp=ccp(0, 0), childNum = 1})

end

function acZzftTab2:dispose()
    G_rj("public/acZzft/ac_zzft_tab2_banner.jpg")
    G_rj("public/ac_newBkg.jpg")
    self.layerNum = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
