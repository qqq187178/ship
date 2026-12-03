-- 活动 军团总动员 第一页 任务
acJtzdyDialogTab1={}
function acJtzdyDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.taskProBar = {}
    nc.taskProBarLb = {}
    nc.taskLeftTimeLb = {}
    nc.lastRefreshTime = base.serverTime -- 上一次刷新时间
    nc.requestFlag = false -- 是否正在请求数据
    nc.refreshFlag = false -- 是否正在刷新标识

	return nc
end

function acJtzdyDialogTab1:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initContent()
    if allianceVoApi:getSelfAlliance()== nil then
        local bg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,self.parent:getHeight()), "BlackAlphaBg.png", CCRect(19,19,2,2), CCSizeMake(G_SW,self.parent:getHeight()), {anchorCcp=ccp(0.5,1), childNum=15, layerNum=self.layerNum, touchNum=9})
        G_addWrapLb(bg, ccp(G_getW(bg)/2, G_getH(bg)/2), getlocal("ac_jtzdy_noAlliancePrompt"), G_t4, 400, {fColor=G_notOwnedColor,anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=2})
    else
        base.pauseSync = true
    end
	return self.bgLayer
end

function acJtzdyDialogTab1:initContent()
    self.taskPropNumLb = G_addLb(self.bgLayer, ccp(G_SW/2,self.parent:getHeight()-20), getlocal("ac_jtzdy_taskPropNum",{acJtzdyVoApi:getTaskPropNum()}), G_t5, {anchorCcp=ccp(0.5,0.5), childNum=4})
    local function addCostPropHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function operateHandler()
            self:refreshTv()
        end
        acJtzdyVoApi:showBuyTaskTimes(self.layerNum+1,self,operateHandler)
    end
    local addItem = G_addBtn(self.bgLayer, self.layerNum, ccp(G_getPx(self.taskPropNumLb)+G_getW(self.taskPropNumLb)/2+50,G_getPy(self.taskPropNumLb)), nil, "newUI_plusBtn.png", "newUI_plusBtn.png", addCostPropHandler, {touchNum=6, childNum=3})
    G_addScale9Sp(addItem, ccp(0,G_getH(addItem)/2), "acJtzdy_addTimesBg.png", CCRect(13,13,2,2), CCSizeMake(G_getW(self.taskPropNumLb)+100,30), {callFun=addCostPropHandler,anchorCcp=ccp(1,0.5), childNum=-1, layerNum=self.layerNum, touchNum=6})

    self:initTableView()
end

function acJtzdyDialogTab1:initTableView()
    if self.tv==nil then
        self.rowNum = 4
        self.tvData = acJtzdyVoApi:getTaskList()
        self.tvNum = math.ceil(SizeOfTable(self.tvData) / self.rowNum)
        self.posXTb = G_getIconSequencePosx(2, 160, G_SW/2, self.rowNum)

        local function tvCallBack(...)
            return self:eventHandler(...)
        end
        local hd=LuaEventHandler:createHandler(tvCallBack)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,self.parent:getHeight()-50),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        self.tv:setPosition(0,0)
        self.bgLayer:addChild(self.tv)
        self.tv:setMaxDisToBottomOrTop(50)
    else
        self.taskProBar = {}
        self.taskProBarLb = {}
        self.taskLeftTimeLb = {}
        self.tvData = acJtzdyVoApi:getTaskList()
        self.tvNum = math.ceil(SizeOfTable(self.tvData) / self.rowNum)
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acJtzdyDialogTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,200)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function clickHandler(p1,p2,tag)
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if not G_checkClickEnable() then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local cellIdx = tag - 100
                local cellData = self.tvData[cellIdx]
                if cellData then
                    local function operateHandler()
                        self:refreshTv()
                    end
                    acJtzdyVoApi:showTaskDetail(self.layerNum+1,self,cellData,cellIdx,operateHandler)
                end
            end
        end

        for k = 1, self.rowNum, 1 do
            local cellIdx = idx * self.rowNum + k
            local cellData = self.tvData[cellIdx]
            if cellData then
                local taskIsMine = cellData[1]
                local taskKey = cellData[2]
                local taskStatus = acJtzdyVoApi:getTaskStatus(cellData)
                local taskTime = cellData[4] or 0
                local taskCfg = acJtzdyVoApi:getTaskCfg(taskKey)
                local taskValue = cellData[5] or 0
                local taskUid = cellData[6] or 0
                local taskNickName = cellData[7] or ""
                local taskPic = cellData[8] or 0
                local taskBorder = cellData[9] or ""
                local taskAdd = cellData[10] or ""
                local cellBg = G_addSp(cell, ccp(self.posXTb[k], 100), acJtzdyVoApi:getTaskCellPic(cellData), {layerNum=self.layerNum, touchNum=3, tag=cellIdx+100, callFun=clickHandler, anchorCcp=ccp(0.5,0.5), childNum=1})
                local taskIconSp = G_addSp(cellBg, ccp(G_getW(cellBg)/2,G_getH(cellBg)-60), acJtzdyVoApi:getTaskIconPic(cellData), {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
                if taskIsMine == 1 then -- 专属任务标识
                    local mineBg = G_addSp(cellBg, ccp(3,55), "acJtzdy_taskMineBg.png", {noTouch=true, anchorCcp=ccp(0,0), childNum=5})
                    G_addWrapLb(mineBg, ccp(G_getW(mineBg)/2, G_getH(mineBg)/2), getlocal("ac_jtzdy_taskType1"), G_getLS(20,16), G_getW(mineBg), {anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=2})
                end
                local posX, posY, posY2 = 50, 15, 27
                if taskStatus == 0 then -- 等待领取
                    G_addLb(cellBg, ccp(G_getW(cellBg)/2,posY2), getlocal("ac_jtzdy_scoreAdd",{taskCfg.score}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5),childNum=2})
                elseif taskStatus == 1 then -- 自己领取
                    local picOther = playerVoApi:getPicOther()
                    if picOther then
                        taskBorder = picOther[1] or ""
                        taskAdd = picOther[2] or ""
                    end
                    self:addUserHeadSp(cellBg,playerVoApi:getPic(),taskBorder,taskAdd)
                    G_addLb(cellBg, ccp(posX+49,posY), getlocal("super_weapon_challenge_troops_schedule",{taskValue,taskCfg.value}), 18, {anchorCcp=ccp(0.5,0.5),childNum=2})
                    self.taskProBar[cellIdx] = AddProgramTimer(cellBg,ccp(posX+49, 40.5),211,222,"","acJtzdy_timeBarBg.png","acJtzdy_timeBar.png",233,nil,nil,nil,17)
                    self.taskProBarLb[cellIdx] = tolua.cast(self.taskProBar[cellIdx]:getChildByTag(222), "CCLabelTTF")
                    local taskLeftTime, taskTotalTime = acJtzdyVoApi:getLeftTime(cellData)
                    if self.taskProBar[cellIdx] and G_isNull(self.taskProBar[cellIdx]) == false then
                        self.taskProBar[cellIdx]:setPercentage((taskTotalTime-taskLeftTime)/taskTotalTime*100)
                    end
                    if self.taskProBarLb[cellIdx] and G_isNull(self.taskProBarLb[cellIdx]) == false then
                        self.taskProBarLb[cellIdx]:setString(GetTimeStrForFleetSlot(taskLeftTime))
                    end
                elseif taskStatus == 2 then -- 自己完成
                    G_addLb(cellBg, ccp(G_getW(cellBg)/2,posY2), getlocal("ac_jtzdy_scoreAdd",{taskCfg.score}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5),childNum=5})
                    G_addSp(cellBg, ccp(G_getW(cellBg)/2,G_getH(cellBg)/2), "acJtzdy_taskStatus1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=6})
                    G_addLb(cellBg, ccp(G_getW(cellBg)/2,67.5), getlocal("activity_jinjiezhuangbei_2"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5),childNum=7})
                elseif taskStatus == 4 then -- 别人领取
                    self:addUserHeadSp(cellBg,taskPic,taskBorder,taskAdd)
                    G_addWrapLb(cellBg, ccp(posX+49, posY2), taskNickName, G_getLS(20,16), 95, {anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=2})
                elseif taskStatus == 3 then -- 冷却中
                    G_addWrapLb(cellBg, ccp(G_getW(cellBg)/2,41), getlocal("ac_jtzdy_taskCd"), G_getLS(20,16), 150, {anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=2})
                    local taskLeftTime = acJtzdyVoApi:getLeftTime(cellData)
                    self.taskLeftTimeLb[cellIdx] = G_addLb(cellBg, ccp(G_getW(cellBg)/2,15), GetTimeStrForFleetSlot(taskLeftTime), 18, {fColor=G_subTabTitleColorSelected,anchorCcp=ccp(0.5,0.5),childNum=2})
                end
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function acJtzdyDialogTab1:addUserHeadSp(parent,pic,border,add)
    local params = {}
    params.headWidth = 45
    params.posX = 5
    params.posY = 50
    params.parent = parent
    params.pic = pic
    params.border = border
    params.add = add
    G_addPhotoCommon(params)
end

function acJtzdyDialogTab1:tick()
    if self.parent:checkCanRefresh() == false then
        do return end
    end
    self:refreshTaskPropNum()
    if self.tvData then
        for cellIdx, cellData in pairs(self.tvData) do
            local taskLeftTime, taskTotalTime = acJtzdyVoApi:getLeftTime(cellData)
            if self.taskProBar[cellIdx] and G_isNull(self.taskProBar[cellIdx]) == false then
                self.taskProBar[cellIdx]:setPercentage((taskTotalTime-taskLeftTime)/taskTotalTime*100)
            end
            if self.taskProBarLb[cellIdx] and G_isNull(self.taskProBarLb[cellIdx]) == false then
                self.taskProBarLb[cellIdx]:setString(GetTimeStrForFleetSlot(taskLeftTime))
            end
            local taskLeftTime = acJtzdyVoApi:getLeftTime(cellData)
            if self.taskLeftTimeLb[cellIdx] and G_isNull(self.taskLeftTimeLb[cellIdx]) == false then
                self.taskLeftTimeLb[cellIdx]:setString(GetTimeStrForFleetSlot(taskLeftTime))
            end
        end
    end
    self:checkTaskRefresh()
end

function acJtzdyDialogTab1:refreshTaskPropNum()
    if self.taskPropNumLb and G_isNull(self.taskPropNumLb) == false then
        self.taskPropNumLb:setString(getlocal("ac_jtzdy_taskPropNum",{acJtzdyVoApi:getTaskPropNum()}))
    end
end

function acJtzdyDialogTab1:refreshTv()
    if self.refreshFlag == true then
        do return end
    end
    self.refreshFlag = true
    if self.parent:checkCanRefresh() == false then
        do return end
    end
    self:initTableView()
    if self.parent and self.parent.refreshTopContent then
        self.parent:refreshTopContent()
    end
    self.lastRefreshTime = base.serverTime
    self.refreshFlag = false
end

function acJtzdyDialogTab1:checkTaskRefresh()
    if self.requestFlag == true then
        do return end
    end
    local function refreshHandler()
        if self.requestFlag == true then
            do return end
        end
        self.requestFlag = true
        local function refreshCallBack()
            self:timeOutCallBack()
            self:refreshTv()
        end
        base:addTimeOutEvent(self)
        acJtzdyVoApi:requestInit(refreshCallBack)
    end
    for k, v in pairs(self.tvData) do
        local taskStatus = acJtzdyVoApi:getTaskStatus(v)
        -- 自己任务进行中 or 冷却中
        if taskStatus == 1 or taskStatus == 3 then
            local taskLeftTime = acJtzdyVoApi:getLeftTime(v)
            -- 倒计时为0，并且距离上次刷新时间超过3秒
            if taskLeftTime < 0 and (base.serverTime - self.lastRefreshTime) > 3 then
                refreshHandler()
                do return end
            end
        end
    end
end

-- 如果请求之前，注册了base:addTimeOutEvent(target)方法，则如果请求超时未返回，会调用对应target的方法
function acJtzdyDialogTab1:timeOutCallBack()
    self.requestFlag = false
    base:removeTimeOutEvent(self)
end

function acJtzdyDialogTab1:dispose()

    base.pauseSync = false

	if self.bgLayer and G_isNull(self.bgLayer) == false then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
