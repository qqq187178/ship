-- 军团宴会 每日任务
acAllianceDinnerTaskSD=newSmallDialog:new()

function acAllianceDinnerTaskSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acAllianceDinnerTaskSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    self.taskData = acAllianceDinnerVoApi:getAllTaskInfo()
    -- self.closeCallFunc = self.dataTb.callFunc
    self:initTaskInfo()
end

function acAllianceDinnerTaskSD:initTaskInfo()
    local tvW = self.bgSize.width
    local tvY = 25
    local cellH = 130
    local function tvCallBack(handler,fn,index,cel)
        if fn=="numberOfCellsInTableView" then
            return SizeOfTable(self.taskData)
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(tvW,cellH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local taskIndex = index + 1
            local taskInfo = self.taskData[taskIndex]

            local taskCfg = taskInfo.cfg
            local tid = taskInfo.tid
            local sData = acAllianceDinnerVoApi:getDonateTaskInfo(tid)
            local originIndex = taskInfo.originIndex -- 任务原始的index
            local taskStatus = acAllianceDinnerVoApi:getTaskAwardState(tid) -- 0 未完成 1 可领取但是没领取 2 完成了
            local totalSchedule = sData[1] or 0 -- 当前任务总进度
            local targetSchedule = sData[3] or 0 -- 任务目标值
            local curGetRTime = sData[2] -- 已经领取奖励的次数

            -- 次数限制的处理
            -- local taskFinishNum = math.floor(totalSchedule/targetSchedule) -- 完成次数
            -- local canGetNum = taskFinishNum - curGetRTime -- 可领取奖励的次数
            -- if taskCfg.limit then
            --     canGetNum = math.min(taskFinishNum, taskCfg.limit) - curGetRTime
            -- end
            
            local bgH = cellH - 5
            local cellBg
            if taskIndex == 1 then
                cellBg = G_addSp(cell, ccp(tvW/2, cellH), "ac_ADinner_taskBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
            else
                cellBg = G_addScale9Sp(cell, ccp(tvW/2, cellH), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(tvW-10, bgH), {anchorCcp=ccp(0.5, 1), childNum=1})
                G_addSp(cellBg, ccp(G_getW(cellBg)/2, G_getH(cellBg)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5, 1), childNum=1})
            end

            -- 标题
            local titleStr = getlocal("activity_ADinner_lb_taskTitle1")
            if taskIndex > 1 then
                local fid = taskCfg.prop
                local foodName = acAllianceDinnerVoApi:getFoodName(fid)

                titleStr = getlocal("activity_ADinner_lb_taskTitle2",{foodName, math.min(totalSchedule-(targetSchedule*curGetRTime), targetSchedule), targetSchedule})
                if taskStatus == 2 then
                    titleStr = getlocal("activity_ADinner_lb_taskTitle2",{foodName, targetSchedule, targetSchedule})
                end

            end
            local titleLb = G_addWrapLb(cellBg, ccp(G_getW(cellBg)/2, G_getH(cellBg)-16), titleStr, G_getLS(20,16), G_getW(cellBg)-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})

            -- 奖励内容
            local rTb = FormatItem(taskCfg.r, nil, true)
            local iconY = 45
            local iconBeginX

            if taskIndex == 1 then
                iconBeginX = 45
            else
                iconBeginX = 135
            end
            local iconSize = 60
            local iconInterval = 10
            for k, v in pairs(rTb) do
                local itemIcon, iconScale = G_getItemIcon(v, iconSize, true, self.layerNum)
                itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
                itemIcon:setAnchorPoint(ccp(0.5, 0.5))
                itemIcon:setPosition(ccp(iconBeginX + (k-1)*(iconSize + iconInterval), iconY))
                cellBg:addChild(itemIcon, 1)

                if v.type == "p" then
                    G_showPropDetail2(v.key, itemIcon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
                end
        
                local numLb=GetTTFLabel("x"..FormatNumber(v.num),20/iconScale)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(itemIcon:getContentSize().width-5,5)
                itemIcon:addChild(numLb)
            end

            -- 按钮
            local btnStr = getlocal("activity_heartOfIron_goto")
            if taskIndex == 1 then
                btnStr = getlocal("daily_scene_get")
            end
            if taskStatus == 1 then -- 可领取且未领取 或者是第一个任务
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

                if taskStatus == 0 then -- 前往捐献
                    self:close()
                    if taskIndex > 1 then
                        local fid = taskCfg.prop
                        acAllianceDinnerVoApi:showFoodDonateDialog(fid, self.layerNum+1)
                    end
                elseif taskStatus == 1 then
                    local function refreshFunc()
                        self.taskData = acAllianceDinnerVoApi:getAllTaskInfo()
                        self:updateUI()
                        -- if self.closeCallFunc then
                        --     self.closeCallFunc()
                        -- end
                    end
                    acAllianceDinnerVoApi:getTaskReward(tid, refreshFunc)
                end
            end
            local btnPosX = G_getW(cellBg)-70
            local btnPosY = 43

            local btnPic, btnPicDown = "newUI_btn4.png", "newUI_btn4.png"
            if taskStatus == 0 then
                btnPic, btnPicDown = "newUI_btn5.png", "newUI_btn5.png"
            end

            local btnItem = G_addBtn(cellBg, self.layerNum, ccp(btnPosX, btnPosY), " ", btnPic, btnPic, listBtnCallback, {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=4})
            btnItem:setScaleX(110/G_getW(btnItem))
            local btnLb = G_addLb(cellBg, ccp(btnPosX, btnPosY), btnStr, G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5), childNum=2})            
            if taskStatus == 2 then
                btnItem:setEnabled(false)
            else
                btnItem:setEnabled(true)
            end

            if taskIndex == 1 and (taskStatus == 0 or taskStatus == 2) then
                btnItem:setEnabled(false)
            end

            -- 料理展示
            if taskIndex > 1 then
                local dishId = taskCfg.prop
                if dishId then

                    local dishBg = G_addSp(cellBg, ccp(50, G_getH(cellBg)/2), "ac_ADinner_dishBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
                    dishBg:setScale(90/G_getH(dishBg))
        
                    local dishNeedCfg = acAllianceDinnerVoApi:getDishCfg(dishId)

                    local dish = FormatItem(dishNeedCfg.prop)[1]
                    local iconSize = 85
                    local itemIcon, iconScale = G_getItemIcon(dish,iconSize,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
                    itemIcon:setAnchorPoint(ccp(0.5, 0.5))
                    itemIcon:setPosition(ccp(dishBg:getPositionX(), dishBg:getPositionY()))
                    itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
                    cellBg:addChild(itemIcon, 2)

                    -- local schStr = getlocal("ac_redbagback_lb3", {math.min(totalSchedule-(targetSchedule*curGetRTime), targetSchedule), targetSchedule})
                    -- if taskStatus == 2 then
                    --     schStr = getlocal("ac_redbagback_lb3", {targetSchedule, targetSchedule})
                    -- end
                    -- -- 进度展示
                    -- G_addLb(cellBg, ccp(85, 10), schStr, G_getLS(20,16), {anchorCcp=ccp(1, 0), childNum=2})

                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded" then
        end
    end
    local tvSize=CCSizeMake(tvW, self.bgSize.height - 55 - tvY)
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,tvSize,nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    tv:setMaxDisToBottomOrTop(100)
    tv:setPosition(0, tvY)
    self.bgLayer:addChild(tv, 1)
    self.tv = tv
end

function acAllianceDinnerTaskSD:updateUI()
    if self:checkCanRefresh() == true then
        if self and self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end