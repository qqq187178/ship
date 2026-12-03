-- 海域争霸 奖励界面 第二页 个人成就 任务
serverSeaWarTeamRewardDialogTab2={}

function serverSeaWarTeamRewardDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.tv = nil
	nc.tvNum = 0

    nc.cellWidth = G_VisibleSizeWidth-33
    nc.normalHeight = 105
    nc.expandIdx = {}
    nc.expandHeight = G_SH - 200 - nc.normalHeight

    nc.expandIconBgTab = {}

	return nc
end

function serverSeaWarTeamRewardDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

    if self.expandHeight < 816 then
        self.expandHeight = 816
    end

	self:initTableView()

	return self.bgLayer
end

function serverSeaWarTeamRewardDialogTab2:initTableView()

	if self.tv==nil then

		G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-170), getlocal("serverSeaWarTeam_selfTotalScore",{serverSeaWarTeamVoApi:getSelfTotalScore()}), G_getLS(24,20), 400,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center"})
		G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-37, G_SH-170), 2, "serverSeaWarTeam_taskInfo",{childNum=10})

		self.tvData = serverSeaWarTeamVoApi:getCfg("taskList")
        self.tvNum = SizeOfTable(self.tvData)

		local function tvCallBack(...)
		   	return self:eventHandler(...)
		end
		local hd=LuaEventHandler:createHandler(tvCallBack)
		self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,G_SH-200),nil)
		self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
		self.tv:setPosition(16.5,0)
		self.bgLayer:addChild(self.tv)
		self.tv:setMaxDisToBottomOrTop(50)
	else
        self.expandIconBgTab = {}
		local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
	end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function serverSeaWarTeamRewardDialogTab2:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.tvNum+1
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
        if self.expandIdx["k"..idx]~=nil then
            tmpSize=CCSizeMake(self.cellWidth,self.expandHeight)
        else
            tmpSize=CCSizeMake(self.cellWidth,self.normalHeight)
        end
        return tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
        if idx<self.tvNum then
            self:loadCCTableViewCell(cell,idx)
        end
		return cell
	elseif fn=="ccTouchBegan" then
	   	return true
   	elseif fn=="ccTouchMoved" then
   	elseif fn=="ccTouchEnded"  then
   	end
end

--创建或刷新CCTableViewCell
function serverSeaWarTeamRewardDialogTab2:loadCCTableViewCell(cell,idx)

	local cellIdx = idx+1
	local taskKey = "t"..cellIdx
    local cellData = self.tvData[taskKey]

    local cellWidth = self.cellWidth
    local cellHeight = 0
    local expanded=false
    if self.expandIdx["k"..idx]==nil then
        expanded=false
    else
        expanded=true
    end
    if expanded then
        cellHeight = self.expandHeight
    else
        cellHeight = self.normalHeight
    end
    cell:setContentSize(CCSizeMake(cellWidth,cellHeight))

    local function cellClick(hd,fn,idx)
        self:cellClick(idx)
    end
    local backSprie =LuaCCSprite:createWithSpriteFrameName("seaWar_task_cell.png",cellClick)
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setTag(1000+idx)
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:setPosition(ccp(cellWidth/2,cellHeight-3))
    cell:addChild(backSprie,1)

    local bgWidth = backSprie:getContentSize().width
    local bgHeight = backSprie:getContentSize().height

    local stepSp = CCSprite:createWithSpriteFrameName("seaWar_taskIcon_t"..cellIdx..".png")
    stepSp:setAnchorPoint(ccp(0,0.5))
    stepSp:setPosition(ccp(20,bgHeight/2))
    backSprie:addChild(stepSp)

    local rangeLb=GetTTFLabelWrap(getlocal("serverSeaWarTeam_taskName_"..taskKey),G_getLS(22,18),CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    rangeLb:setAnchorPoint(ccp(0,0.5))
    rangeLb:setPosition(stepSp:getPositionX()+stepSp:getContentSize().width+10,bgHeight/2)
    backSprie:addChild(rangeLb)

    if serverSeaWarTeamVoApi:checkTaskHasReward(taskKey) then
        G_addRedPointSp(backSprie,ccp(bgWidth-15,bgHeight-15))
    end

    local addSp=CCSprite:createWithSpriteFrameName("newUI_goto.png")
    if expanded==true then
        addSp:setRotation(90)
    end
    addSp:setAnchorPoint(ccp(0.5,0.5))
    addSp:setScale(1.4)
    addSp:setPosition(ccp(cellWidth-30,40))
    backSprie:addChild(addSp)

    if expanded==true then --显示展开信息
        local function touchHander()
        end
        local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("seaWar_task_exBg.png",CCRect(22, 16, 2, 2),function()end)
        exBg:setContentSize(CCSize(cellWidth-5,cell:getContentSize().height-backSprie:getContentSize().height-10+7))
        exBg:setAnchorPoint(ccp(0.5,1))
        exBg:setPosition(ccp(cellWidth/2,backSprie:getPositionY()-backSprie:getContentSize().height+7))
        exBg:setTag(2)
        exBg:setOpacity(0)
        cell:addChild(exBg)

        self:exbgCell(exBg,idx)
    end
end

-- 显示标准信息
function serverSeaWarTeamRewardDialogTab2:exbgCell(exBg,idx)

	local cellIdx = idx+1
	local taskKey = "t"..cellIdx
    local cellData = self.tvData[taskKey]

    local bgWidth = exBg:getContentSize().width
    local bgHeight = exBg:getContentSize().height

    local posStartY = bgHeight - 30

    
    for k, v in pairs(cellData) do -- 几个小任务
    	local rewardTb = FormatItem(v.r)
	    local rwdNum = #rewardTb
	    local posXTb = G_getIconSequencePosx(1,100,20,rwdNum)
	    for kk, vv in pairs(rewardTb) do
	    	local icon,tmp,numLb = G_addItem(exBg, self.layerNum, ccp(posXTb[kk],posStartY), 90, vv, {anchorCcp=ccp(0,1),isShowNum=true})
            if self.expandIconBgTab[tostring(cellIdx)] == nil then
                self.expandIconBgTab[tostring(cellIdx)] = {}
            end
            local iconBg = tolua.cast(icon:getChildByTag(1501),"CCSprite")
            if iconBg then
                table.insert(self.expandIconBgTab[tostring(cellIdx)], iconBg)
            end
            if numLb then
                table.insert(self.expandIconBgTab[tostring(cellIdx)], numLb)
            end
        end

        local taskStatus = serverSeaWarTeamVoApi:getTaskStatus(taskKey,v.index)
        local function clickHandler()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if taskStatus == 0 then
                    if self.parent and self.parent.close then
                        self.parent:close()
                    end
                elseif taskStatus == 1 then
                    local function requestCallBack(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                            if sData.data.reward then
                                FormatItem2(sData.data.reward, true, true)
                            end
                            self:initTableView()
                        end
                    end
                    socketHelper:serverSeaWarTaskReward(requestCallBack,taskKey,v.index)
                end
            end
        end

        local btnEnable = true
        local btnStr = getlocal("activity_heartOfIron_goto")
        local btnPicId = 5
        if taskStatus == 1 then
            btnStr = getlocal("daily_scene_get")
            btnPicId = 6
        elseif taskStatus == 2 then
            btnStr = getlocal("activity_hadReward")
            btnEnable = false
        end
        local btnPos = ccp(bgWidth-20,posStartY-65)
        local btn=G_addBtn(exBg, self.layerNum, btnPos, btnStr, "newUI_btn"..btnPicId..".png", "newUI_btn"..btnPicId..".png", clickHandler, {anchorCcp=ccp(1,0.5),childNum=9,enabled=btnEnable})
        if btnEnable == false then
            table.insert(self.expandIconBgTab[tostring(cellIdx)], btn)
        end
        local isCompleted,curNum,totalNum = serverSeaWarTeamVoApi:checkTaskCompleted(taskKey,k)
        local buildTypeStr = v.bType ~= nil and serverSeaWarTeamVoApi:getBuildTypeStr(v.bType).." " or ""
        if curNum > totalNum then
            curNum = totalNum
        end
        local taskDescStr = getlocal("serverSeaWarTeam_taskDesc",{buildTypeStr,curNum,totalNum})
        G_addWrapLb(exBg, ccp(btnPos.x-G_getW(btn)/2 ,btnPos.y+G_getH(btn)/2+10), taskDescStr, G_getLS(20,16), 150,{anchorCcp=ccp(0.5,0),lbType="center",lbTypeV="bottom"})

        G_addSp(exBg, ccp(bgWidth/2, posStartY-100), "seaWar_task_line.png", {anchorCcp=ccp(0.5,0.5)})

	    posStartY = posStartY - 110
    end

end

--点击了cell或cell上某个按钮
function serverSeaWarTeamRewardDialogTab2:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
        if self.expandIdx["k"..(idx-1000)]==nil then
            self.expandIdx["k"..(idx-1000)]=idx-1000
            self.tv:openByCellIndex(idx-1000,self.normalHeight)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,self.expandHeight)
            if self.expandIconBgTab and self.expandIconBgTab[tostring(idx-1000+1)] then
                for k,v in pairs(self.expandIconBgTab[tostring(idx-1000+1)]) do
                    if self.parent and self.parent:checkCanRefresh()==true then
                        v:setVisible(false)
                    end
                end
                self.expandIconBgTab[tostring(idx-1000+1)] = {}
            end
        end
    end
end

function serverSeaWarTeamRewardDialogTab2:dispose()
	
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self.tv = nil
	self.tvNum = nil

    self.cellWidth = nil
    self.normalHeight = nil
    self.expandIdx = nil
    self.expandHeight = nil

	self = nil
end

