-- 沙滩小店 任务界面
acStxdTab2=commonDialog:new()

function acStxdTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acStxdTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acStxdTab2:initTableView()
    local appear = acStxdVoApi:getAppear()
    -- banner
    local bannerStr = "public/acStxd/ac_stxd_taskBanner.jpg"
    local bannerBg = G_addSp_noPlist(self.bgLayer, bannerStr, ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=3, layerNum=self.layerNum})

    local fontSize = G_getLS(20, 16)
    local timeStr1, timeStr2 = acStxdVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, G_SH-185), getlocal("activity_timeLabel")..": "..timeStr1, fontSize, {anchorCcp=ccp(0.5, 0.5), childNum=2})

    -- 任务
    local tvY = 10
    local tvH = G_SH-360-tvY
    self.allTaskList = acStxdVoApi:getAcTaskInfo() -- 任务数据

    local cellHeight = 135
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0, tvY), self.layerNum, CCSizeMake(G_SW, tvH), callFun, callFun2, cellHeight, #self.allTaskList, {childNum = 3})
end

function acStxdTab2:tvHandler(cell,idx,cellH)
    local allInfo=self.allTaskList[idx + 1]
    local cfg=allInfo.tCfg
    local taskSchedule=allInfo.finishNum or 0
    local appear = acStxdVoApi:getAppear()
    
    local maxNum=cfg.value -- 每次完成任务需要的进度
    local curNum=math.min(maxNum, taskSchedule) -- 总进度

    local backSprite = G_addScale9Sp(cell, ccp(G_SW/2, 135), "bagItemBg2.png", CCRect(285, 100, 10, 5), CCSizeMake(G_SW-20, 130), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=1, layerNum=self.layerNum})
    G_addSp(backSprite, ccp(G_getW(backSprite),0), "bagItemBg3.png", {anchorCcp=ccp(1,0), childNum=1})
    local bkgW=G_getW(backSprite)
    local bkgH=G_getH(backSprite)
    
    local taskTitleBkg = G_addSp(backSprite, ccp(2, bkgH-3), "ac_zhp_taskTitleBg.png", {anchorCcp=ccp(0, 1), childNum=2})
    local taskName=G_getTaskName(cfg.type,{curNum,maxNum})
    if cfg.type == "sc" then
        taskName = getlocal("activity_chunjiepansheng_sc"..cfg.quality.."_title", {curNum,maxNum})
    end

    if cfg.type == "zhp1" or cfg.type == "zhp3" or cfg.type == "zhp4" then
        taskName=getlocal("ac_zhpV"..appear.."_lb_taskDesc_"..cfg.type, {curNum,maxNum})
    elseif cfg.type == "zhp2" then
        -- "在杂货铺活动中，零件价格大于{3}个华丽贝壳的出售次数达到{1}/{2}次",
        taskName=getlocal("ac_zhpV"..appear.."_lb_taskDesc_"..cfg.type, {curNum,maxNum,cfg.value1})
    end
    local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(20,18), CCSizeMake(600, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    taskNameLb:setPosition(15, G_getH(taskTitleBkg)/2)
    taskNameLb:setAnchorPoint(ccp(0, 0.5))
    taskTitleBkg:addChild(taskNameLb)

    local award = FormatItem(cfg.r, nil, true)
    for j = 1, #award do
        local icon, iconScale = G_getItemIcon(award[j], 70, true, self.layerNum)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(ccp(25 + (j - 1) * 80, 45))
        backSprite:addChild(icon)
        if award[j].type == "p" then
            G_showPropDetail2(award[j].key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
        end
        
        local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20/iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)
    end

    local taskStatus = acStxdVoApi:getTaskStatus(cfg.index) -- 0  可领奖  1  未完成   2  已领取
    local btnStr = getlocal("activity_heartOfIron_goto")
    if taskStatus == 0 then -- 可领取且未领取
        btnStr = getlocal("daily_scene_get")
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
            if cfg.type == "zhp1" or cfg.type == "zhp2" or cfg.type == "zhp3" or cfg.type == "zhp4" then
                if self.parent and self.parent.tabClick then
                    self.parent:tabClick(0)
                end
            else
                G_goToDialog(cfg.type, self.layerNum + 1, true)
            end
        elseif taskStatus == 0 then
            local function refreshFunc()
                self:updateUI()
            end
            acStxdVoApi:getTaskReward(allInfo.tIndex, refreshFunc)
        end
    
    end
    local btnPosX = 530
    local btnPosY = 55
    local btnItem
    local btnPic1,btnDownPic1 = "newUI_btn5.png", "newUI_btn5.png"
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

function acStxdTab2:updateUI()
    local acVo = acStxdVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        if self ~= nil and self.tv ~= nil then
            self.allTaskList = acStxdVoApi:getAcTaskInfo()
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acStxdTab2:dispose()
    G_rj("public/acStxd/ac_stxd_taskBanner.jpg")
    self.layerNum = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
