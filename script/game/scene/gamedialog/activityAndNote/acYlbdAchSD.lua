-- 银龙部队 成就任务列表
acYlbdAchSD=newSmallDialog:new()

function acYlbdAchSD:new(callBack)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.tvW = 540
    nc.callBack = callBack

	return nc
end

function acYlbdAchSD:disposeOther()

end

function acYlbdAchSD:initContent()
    self.taskList = acYlbdVoApi:getAchTaskData()
    -- tv
    self.cellHeight = 150

    local tvY = 25
    local tvX = self.dialogWidth/2-self.tvW/2
    
    local tvH = self.dialogHeight - 55 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.tvW, tvH),nil)
    self.tv:setPosition(ccp(tvX, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv,2)

    -- 没数据的提示
    local noDataLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, tvY+tvH/2), getlocal("platWar_noRecord"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
    noDataLb:setVisible(SizeOfTable(self.taskList) <= 0)

    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, self.dialogHeight - 50), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

function acYlbdAchSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.taskList
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.tvW, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local tInfo = self.taskList[cellIdx] -- {{"yl1", 进度, 奖励领取状态, 任务配置, 任务下标}}
        local taskType = tInfo[1]
        local tCfg = tInfo[4]
        local tSch = tInfo[2]
        local rFlag = tInfo[3] -- 奖励领取状态
        local rStatus = tInfo[7] -- 奖励是否可领取 0 可领奖 1 未完成 2 已领奖

        local bgStr = "ac_ylbd_cellBg.png"
        if taskType == "yl2" then
            bgStr = "ac_ylbd_cellBg2.png"
        end
        local cellBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHeight), bgStr, CCRect(200,40,1,50), CCSizeMake(self.tvW-15, self.cellHeight-5), {anchorCcp=ccp(0.5,1),childNum=1})

        -- 任务描述
        local taskLb = G_addWrapLb(cellBg, ccp(15, G_getH(cellBg) - 20), getlocal("ac_ylbd_taskDesc_"..taskType, {tCfg.npc, math.min(tCfg.value, tSch), tCfg.value}), G_getLS(20, 16), G_getW(cellBg)-30, {anchorCcp=ccp(0, 0.5), lbType="left", childNum=2})

        -- 奖励
        local rewrdInfo = FormatItem(tCfg.r, nil, true)
        local iconSize = 80
        local iconInterval = 10
        local rewardIconY = 15 + iconSize/2

        local iconBeginX = 10
        for k, v in pairs(rewrdInfo) do
            local itemIcon, iconScale = G_getItemIcon(v, iconSize, true, self.layerNum)
            itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
            itemIcon:setAnchorPoint(ccp(0, 0.5))
            itemIcon:setPosition(ccp(iconBeginX + (k-1)*(iconSize + iconInterval), rewardIconY))
            cellBg:addChild(itemIcon, 2)

            if v.type == "p" then
                G_showPropDetail2(v.key, itemIcon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
            end
    
            local numLb=GetTTFLabel("x"..FormatNumber(v.num),20/iconScale)
            numLb:setAnchorPoint(ccp(1, 0))
            numLb:setPosition(itemIcon:getContentSize().width-5,5)
            itemIcon:addChild(numLb)
        end

        -- 领奖按钮
        local btnStr = getlocal("activity_heartOfIron_goto")
        local btnPic = "newUI_btn5.png"
        if rStatus == 0 then
            btnStr = getlocal("daily_scene_get")
            btnPic = "newUI_btn6.png"
        elseif rStatus == 2 then
            btnStr = getlocal("activity_jinjiezhuangbei_2")
        end

        local function gotoFun()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if rStatus == 1 then
                self:close()
            elseif rStatus == 0 then -- 领奖
                if taskType == "yl1" then
                    local bInfo = acYlbdVoApi:getCallBossInfo()
                    if bInfo == nil or (tCfg.npc > bInfo[1]) or (tCfg.npc == bInfo[1] and bInfo[3] > 0) then
                        G_showTipsDialog(getlocal("ac_ylbd_tips_needKill", {tCfg.npc}))
                        do return end
                    end 
                end
                local function reqCallback()
                    if G_checkCanRrefreshAfterRequest(self) == true then
                        self.taskList = acYlbdVoApi:getAchTaskData()
                        if self.tv then
                            local recordPoint=self.tv:getRecordPoint()
                            self.tv:reloadData()
                            self.tv:recoverToRecordPoint(recordPoint)
                        end

                        if self.callBack then
                            self.callBack()
                        end
                    end
                end
                acYlbdVoApi:getAchR(taskType, tInfo[5], reqCallback)
            end
        end
        local btnGo, btncMenu = G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg)-10, 50), btnStr, btnPic, btnPic, gotoFun, {anchorCcp=ccp(1, 0.5), childNum=1, touchNum=7})
        btnGo:setEnabled(rStatus ~= 2)
        btnGo:setScale(0.8)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end