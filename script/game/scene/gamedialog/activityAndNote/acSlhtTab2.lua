acSlhtTab2=commonDialog:new()

function acSlhtTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acSlhtTab2:dispose()
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acSlhtTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.boxTb = nil
    self.enterTime = base.serverTime

    self.timelb = G_addWrapLb(self.bgLayer, ccp(G_SW/2, 38), "", 20, 0, {anchorCcp=ccp(0.5,0.5), childNum=2,fColor=ccc3(227, 139, 105), lbType="center"}) 
    
    self:initTableView()

    return self.bgLayer
end

function acSlhtTab2:initTableView()
    local sy=G_SH-180
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local timeStr1,timeStr2 = acSlhtVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel")..":", fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel11 = G_addLb(self.bgLayer, ccp(G_SW/2, sy-2), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})
    -- i
    local cfg = acSlhtVoApi:getAcCfg()
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, sy), 7, "ac_slht_info", {touchNum=6,anchorCcp=ccp(1, 0.5), paramTb={}, childNum=12, labelCanScroll=true})
end


function acSlhtTab2:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        -- tv
        self.taskList = acSlhtVoApi:getTaskList()
        if self.tv == nil then
            local function tvCallBack(...)
                return self:eventHandler(...)
            end
            local hd = LuaEventHandler:createHandler(tvCallBack)
            self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH - 210 - 60),nil)
            self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
            self.tv:setPosition(ccp(0, 65))
            self.bgLayer:addChild(self.tv,5)
        else
            self.tv:reloadData()
        end
    end
end


function acSlhtTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.taskList)
    elseif fn=="tableCellSizeForIndex" then
        local cellHeight = idx > 1 and 165 or 210
        return CCSizeMake(G_SW, cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellHeight = idx > 1 and 165 or 210

        local tInfo=self.taskList[idx + 1]

        local taskSchedule=tInfo.curSch or 0
        
        local maxNum=tInfo.v -- 每次完成任务需要的进度
        local curNum=math.min(maxNum, taskSchedule) -- 总进度
        local taskName=G_getTaskName(tInfo.k,{curNum,maxNum})

        if idx == 0 then
            taskName=G_getTaskName(tInfo.k,{taskSchedule-tInfo.getNum*tInfo.v,maxNum})
        end

        local backSprite

        local titleBg
        if idx <= 1 then -- 标题条
            titleBg = G_addSp(cell, ccp(G_SW/2, cellHeight), "ac_slht_taskBg"..idx..".png", {anchorCcp=ccp(0.5, 1), childNum=2})
            G_addLb(titleBg, getCenterPoint(titleBg), getlocal("ac_slht_taskTitle"..idx), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5),childNum=1})
        end

        local bgY = cellHeight
        if titleBg then
            bgY = cellHeight - 45
        end

        if idx == 0 then
            backSprite = G_addSp(cell, ccp(G_SW/2, bgY), "ac_slht_cellBg.png", {anchorCcp=ccp(0.5, 1), childNum=2})
            G_addWrapLb(backSprite, ccp(15, G_getH(backSprite)-21), taskName, G_getLS(20,18), G_getW(backSprite)-5, {anchorCcp=ccp(0,0.5), lbType="left", lbTypeV="center", childNum=1})
        else
            backSprite = G_addScale9Sp(cell, ccp(G_SW/2, bgY), "bagItemBg2.png", CCRect(285, 100, 10, 5), CCSizeMake(G_SW-20, 160), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=1, layerNum=self.layerNum})
            local taskTitleBkg = G_addSp(backSprite, ccp(2, G_getH(backSprite)-3), "newUI_titleBkg5.png", {anchorCcp=ccp(0, 1), childNum=2})
            G_addWrapLb(taskTitleBkg, ccp(15, G_getH(taskTitleBkg)/2), taskName, G_getLS(20,18), G_getW(taskTitleBkg)-5, {anchorCcp=ccp(0,0.5), lbType="left", lbTypeV="center", childNum=1})
        end
        
        local award = FormatItem(tInfo.reward, nil, true)
        for j = 1, #award do
            local icon, iconScale = G_getItemIcon(award[j], 100, true, self.layerNum)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0, 0.5))
            icon:setPosition(ccp(18 + (j - 1) * 105, 58))
            backSprite:addChild(icon)
            if award[j].k == "p" then
                G_showPropDetail2(award[j].key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
            end
            
            local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20/iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, 5)
            icon:addChild(numLabel, 1)
        end

        local btnStr = getlocal("activity_heartOfIron_goto")
        if tInfo.canReward == true then -- 可领取且未领取
            btnStr = getlocal("daily_scene_get")
        elseif tInfo.i > 1 and tInfo.getNum >= 1 then --已领取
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

            if tInfo.canReward == true then
                local function refreshFunc()
                    if self.parent and self.parent.update then
                        self.parent:update()
                    end
                end
                acSlhtVoApi:getTaskReward(refreshFunc)
            elseif tInfo.i > 1 and tInfo.getNum >= 1 then -- 完成的任务
            else
                G_goToDialog(tInfo.k, self.layerNum + 1, true)
            end
        
        end
        local btnPosX = 530
        local btnPosY = 55
        local btnItem
        local btnPic1,btnDownPic1 = "newUI_btn5.png", "newUI_btn5.png"
        local btnPic2,btnDownPic2 = "newUI_btn6.png","newUI_btn6.png"

        if tInfo.canReward == false then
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
        
        if tInfo.i > 1 and tInfo.getNum >= 1 then
            btnItem:setEnabled(false)
        else
            btnItem:setEnabled(true)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded" then
    end
end

function acSlhtTab2:tick()
    if self.timelb and tolua.cast(self.timelb,"CCLabelTTF") then
        local nextZeroTime = G_getWeeTs(base.serverTime)+24*3600
        local timeStr = G_formatActiveDate(nextZeroTime - base.serverTime)
        self.timelb:setString(getlocal("ac_hhzf_task_time", {timeStr}))
    end
    if G_getWeeTs(self.enterTime) ~= G_getWeeTs(base.serverTime) then
        self:updateUI()
    end
end