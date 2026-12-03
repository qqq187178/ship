acJscsTab2=commonDialog:new()

function acJscsTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acJscsTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acJscsTab2:initTableView()
    self.allTaskList = acJscsVoApi:getAllTaskInfo() -- 任务数据
    -- tableview
    local tvH = self.parent.contentPosY - 40
    local cellHeight = 150
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0, 25), self.layerNum, CCSizeMake(G_SW, tvH), callFun, callFun2, cellHeight, #self.allTaskList, {childNum = 1})

    -- 防止点穿
    local function touchFunc()
    end
    G_addScale9Sp(self.bgLayer, ccp(G_SW/2, self.parent.contentPosY), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH - self.parent.contentPosY), {anchorCcp=ccp(0.5, 0), opacity=0, callFun=touchFunc, layerNum=self.layerNum, touchNum=3} )
end

function acJscsTab2:tvHandler(cell,idx,cellH)
    local allInfo=self.allTaskList[idx + 1]
    local cfg=allInfo.cfg
    local info=allInfo.info
    
    local curNum=info[1] -- 总进度
    local maxNum=cfg.value -- 每次完成任务需要的进度
    local curDNum=info[2] -- 已经领取的次数
    local maxDNum=cfg.limit -- 完成任务次数的上限
    
    if maxDNum and curDNum>=maxDNum then -- 完成任务次数达到上限
        curNum=maxNum
    else
        curNum = curNum-curDNum*maxNum
        -- curNum = curNum - math.floor(curNum/maxNum) * maxNum
    end

    -- 可以领取奖励的次数
    local taskFinishNum = math.floor(info[1]/maxNum) -- 任务完成次数
    local canGetNum = taskFinishNum - info[2] -- 可领取奖励的次数
    if cfg.limit then
        canGetNum = math.min(taskFinishNum, cfg.limit) - info[2]
    end

    local bkgPic="ac_jtczyl_cell.png" -- 奖励内容的背景
    local rectSize = CCRect(300,100,1,1)
    local fontSize = G_getLS(20, 16)

    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName(bkgPic, rectSize, function()end)
    backSprie:setContentSize(CCSizeMake(G_SW - 40, cellH - 10))
    backSprie:setPosition(ccp(20, cellH))
    backSprie:setAnchorPoint(ccp(0, 1))
    cell:addChild(backSprie)

    local bkgW=backSprie:getContentSize().width
    local bkgH=backSprie:getContentSize().height
    
    local taskName=G_getTaskName(cfg.type,{curNum,maxNum})
    if cfg.type == "zz" or cfg.type == "zz2" then
        local param1 = curNum
        local param2 = maxNum
        if cfg.type == "zz" then
            param1 = info[1]
        end
        taskName=getlocal("ac_jscs_taskName_"..cfg.type, {param1,param2})
    end
    local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(22,18), CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
    taskNameLb:setPosition(10, bkgH-5)
    taskNameLb:setAnchorPoint(ccp(0, 1))
    
    backSprie:addChild(taskNameLb)

    local function checkTvScroll()
        -- if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
        --     return true
        -- else
        --     return false
        -- end
        return true
    end
    
    local award = FormatItem(cfg.reward, nil, true)
    for j = 1, #award do
        local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum, checkTvScroll)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(ccp(15 + (j - 1) * 90, 15))
        backSprie:addChild(icon)
        if award[j].type == "p" then
            G_showPropDetail2(award[j].key,icon,nil,nil,self.layerNum+1,88,0, -326)
        end
        
        local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)
    end

    local taskStatus = acJscsVoApi:getTaskAwardState(allInfo.originIndex) -- 0 未完成 1 可领取但是没领取 2 完成了
    local btnStr = getlocal("activity_heartOfIron_goto")
    if taskStatus == 1 then -- 可领取且未领取
        if canGetNum>0 then
            btnStr = getlocal("ac_allianceshare_lab4", {canGetNum})
        else
            btnStr = getlocal("daily_scene_get")
        end
    elseif taskStatus == 2 then --已领取
        btnStr = getlocal("activity_hadReward")
    end

    local function listBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        -- 是否在任务期内
        if taskStatus == 0 then
            if cfg.type == "zz" or cfg.type == "zz2" then
                if self.parent and self.parent.tabClick then
                    self.parent:tabClick(0)
                end
            else
                G_goToDialog(cfg.type, self.layerNum + 1, true)
            end
        elseif taskStatus == 1 then
            local function refreshFunc()
                self:updateUI()
            end
            acJscsVoApi:getTaskReward(allInfo.originIndex, canGetNum, refreshFunc)
        end
    
    end
    local btnPosX = 490
    local btnPosY = 45
    local btnItem
    local btnPic1,btnDownPic1 = "ac_common_btn15.png", "ac_common_btn16.png"
    local btnPic2,btnDownPic2 = "ac_common_btn17.png","ac_common_btn18.png"

    if taskStatus == 0 then
        btnItem = GetButtonItem(btnPic1, btnDownPic1, btnDownPic1, listBtnCallback, nil, " ", G_getLS(22,18))
    else
        btnItem = GetButtonItem(btnPic2, btnDownPic2, btnDownPic2, listBtnCallback, nil, " ", G_getLS(22,18))
    end
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(btnPosX, btnPosY))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    backSprie:addChild(btnMenu)
    
    local btnLabel = GetTTFLabel(btnStr, G_getLS(20, 16))
    btnLabel:setAnchorPoint(ccp(0.5, 0.5))
    btnLabel:setPosition(btnPosX, btnPosY)
    backSprie:addChild(btnLabel, 1)

    local finishStr
    if cfg.limit == nil then
        finishStr=""
    else
        finishStr = getlocal("ac_hdlz_lb1",{curDNum,maxDNum})
    end
    local btnLabel = GetTTFLabel(finishStr, G_getLS(22,18))
    btnLabel:setAnchorPoint(ccp(1, 1))
    btnLabel:setPosition(560, bkgH-5)
    backSprie:addChild(btnLabel, 1)
    
    if taskStatus == 2 then
        btnItem:setEnabled(false)
    else
        btnItem:setEnabled(true)
    end
end

function acJscsTab2:updateUI()
    local acVo = acJscsVoApi:getAcVo()
    if acVo ~= nil and self:checkCanRefresh() == true then
        if activityVoApi:isStart(acVo) == false then
        elseif self ~= nil and self.tv ~= nil then
            self.allTaskList = acJscsVoApi:getAllTaskInfo()
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end

end

function acJscsTab2:dispose()
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
