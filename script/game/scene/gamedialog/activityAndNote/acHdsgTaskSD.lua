-- 活动海钓时光 活动任务
acHdsgTaskSD=newSmallDialog:new()

function acHdsgTaskSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acHdsgTaskSD:disposeOther()
    base:removeFromNeedRefresh(self)
end


function acHdsgTaskSD:initContent()
    self:initTaskInfo()
end

function acHdsgTaskSD:initTaskInfo()

    local leftTime = G_getWeeTs(base.serverTime + 86400) - base.serverTime
    self.timeLeftLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-65), getlocal("ac_hdsg_taskLeftTime",{GetTimeStrForFleetSlot(leftTime)}), G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local tvY = 20
    local tvH = G_getPy(self.timeLeftLb) - G_getH(self.timeLeftLb)/2 - 10 - 20

    self.tData = acHdsgVoApi:getTaskList()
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

function acHdsgTaskSD:eventHandler(handler, fn, idx, cel)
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
        local curSch = acHdsgVoApi:getDailyScore()

        -- 背景
        local tBg = G_addScale9Sp(cell, ccp(cellW/2, cellHeight/2), "newUI_bkg1.png", CCRect(19, 19, 2, 2), CCSizeMake(cellW-20, cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=0})
        -- 标题
        local titleBg = G_addSp(tBg, ccp(2, G_getH(tBg)), "newUI_taskTitleBg.png", {anchorCcp=ccp(0,1), childNum=0})

        if curSch > needSch then
            curSch = needSch
        end
        -- 任务描述
        local taskNameLb = G_addWrapLb(titleBg, ccp(15, G_getH(titleBg)/2), getlocal("ac_hdsg_taskDesc", {curSch, needSch}), G_getLS(20,16), G_getW(tBg)-40, {anchorCcp=ccp(0, 0.5),lbType="left", lbTypeV="center", childNum=2})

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

            if acHdsgVoApi:checkTaskCanReward(tIndex) == true then -- 领奖
                local function reqCallFunc()
                    self:refreshTv()
                end
                acHdsgVoApi:requestTaskRwd(reqCallFunc)
            else
                self:closeNew()
            end
        end
        local btnStr = getlocal("activity_heartOfIron_goto")
        local btnPic = "newUI_btn5.png"
        local btnEnabled = true
        if acHdsgVoApi:getTaskHadReward(tIndex) == true then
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

function acHdsgTaskSD:refreshTv()
    if self:checkLayerValid() == false then
        do return end
    end
    self.pauseTick = true
    self.tData = acHdsgVoApi:getTaskList()
    self.tvNum = #self.tData
    self.tv:reloadData()
    self.pauseTick = false
end

function acHdsgTaskSD:tick()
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