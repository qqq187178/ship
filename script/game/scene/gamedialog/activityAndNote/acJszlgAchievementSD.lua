-- 军事展览馆 成就任务展示弹板
acJszlgAchievementSD=newSmallDialog:new()

function acJszlgAchievementSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acJszlgAchievementSD:initContent()
    self.allTabs = nil -- 页签1 普通武器  页签2 彩蛋武器
    self.redTb = {}
    self.selectedTabIndex = 1
	self.tv = nil

	local tabArr = self.dataTb.tabArr
	-- 页签按钮
	self:initTabBtn(tabArr)
end

function acJszlgAchievementSD:initTabBtn(tabArr)
	self.allTabs={}
	local tabBtn=CCMenu:create()
	local tabNum = SizeOfTable(tabArr)
	self.allTabNum = tabNum

	local btnW1=(self.dialogWidth - 20)/tabNum - 10
	local midW1=10
	local sx=G_getCenterSx(self.dialogWidth, btnW1, tabNum, midW1)
	local tabPosY = self.dialogHeight - 50
	for k,v in pairs(tabArr) do
		local btnX = sx + (k-1)*(btnW1 + midW1)
		local function tabClick()
			return self:tabClick(k)
		end
		local picName,picNameDown = "ac_jszlg_tabBtn.png", "ac_jszlg_tabBtnDown.png"
		local tabBtnItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
		tabBtnItem:setAnchorPoint(CCPointMake(0.5, 1))
		tabBtnItem:registerScriptTapHandler(tabClick)
		tabBtnItem:setPosition(ccp(btnX, tabPosY))
		tabBtn:addChild(tabBtnItem)
		tabBtnItem:setScaleX(btnW1/G_getW(tabBtnItem))
		tabBtnItem:setScaleY(60/G_getH(tabBtnItem))
		self.allTabs[k]=tabBtnItem

		local lb=GetTTFLabelWrap(v,G_getLS(20,18),CCSizeMake(230,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		lb:setPosition(ccp(btnX,self.dialogHeight-76))
		self.bgLayer:addChild(lb, 3)
        -- 红点
        self.redTb[k] = G_addSp(self.bgLayer, ccp(btnX + G_getW(tabBtnItem)/2, tabPosY), "newNumBg.png", {anchorCcp=ccp(1, 1),childNum=4})
	end
	tabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
	tabBtn:setPosition(ccp(0,0))
	self.bgLayer:addChild(tabBtn, 2)

	self:tabClick(self.selectedTabIndex)

    -- tableView
    local topH = 115
    local tvY = 20
    local tvH = self.dialogHeight - topH - tvY
    self.showTb = self:getTaskList()     
	self.cellHight = 130

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.dialogWidth, tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv, 1)

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, tvH+tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})

end


function acJszlgAchievementSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
		return #self.showTb
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.dialogWidth,self.cellHight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local taskIndex = idx + 1

        local tInfo = self.showTb[taskIndex]
        local taskCfg = tInfo.tCfg
        local iconBeginX = 10
        local tStatus = tInfo.tStatus  -- 0  可领奖  1  未完成   2  已领取
        local finishNum = tInfo.finishNum or 0
        local needFinishNum = taskCfg.value

        -- 背景
        local cellBkg = G_addScale9Sp(cell, ccp(10, self.cellHight), "newUI_bkg6.png", CCRect(5,9,1,1), CCSizeMake(self.dialogWidth-20, self.cellHight-4), {anchorCcp=ccp(0, 1)} )

        -- 描述
        local taskTitleStr = getlocal("ac_jszlg_lb_achTaskTitle"..self.selectedTabIndex, {math.min(finishNum, needFinishNum), needFinishNum})
        G_addLb(cellBkg, ccp(iconBeginX, G_getH(cellBkg)-8), taskTitleStr, G_getLS(20, 18), {anchorCcp=ccp(0, 1), childNum=1})

        -- 奖励展示
        local rewardInfo = FormatItem(taskCfg.r, nil, true)
        local iconSize = 70
        local iconInterval = 10
        local iconY = iconSize/2 + 10
        for i = 1, SizeOfTable(rewardInfo), 1 do
            local itemInfo = rewardInfo[i]
            local iconX = iconBeginX + (i-1)*(iconSize + iconInterval)
            -- 图标
            local itemIcon, iconScale = G_getItemIcon(itemInfo, iconSize, true, self.layerNum)
            itemIcon:setAnchorPoint(ccp(0, 0.5))
            itemIcon:setPosition(ccp(iconX, iconY))
            itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
            cellBkg:addChild(itemIcon,1)
            if itemInfo.type=="p" then
                G_showPropDetail2(itemInfo.key,itemIcon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum - 1) * 20 - 4)
            end

            -- 数量
            local itemNumLb = G_addLb(itemIcon, ccp(G_getW(itemIcon) - 5, 5), "x"..itemInfo.num, 20/iconScale, {anchorCcp=ccp(1, 0), childNum=1})
        end

        -- 按钮
        local btnPic = "newUI_btn5.png"
        local btnStr = getlocal("activity_heartOfIron_goto")
        if tStatus == 0 then
            btnPic = "newUI_btn4.png"
            btnStr = getlocal("daily_scene_get")
        elseif tStatus == 2 then
            btnStr = getlocal("activity_hadReward")
        end
        local function btnHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if tStatus == 0 then
                local function getCallBack()
                    if G_checkCanRrefreshAfterRequest(self) == true then
                        self:refreshUI()
                    end
                end
                acJszlgVoApi:getAchReward(self.selectedTabIndex, taskCfg.index, getCallBack)
            elseif tStatus == 1 then
                self:close()
            end
        end
        local btnR = G_addBtn(cellBkg, self.layerNum, ccp(G_getW(cellBkg)-10, 25), btnStr, btnPic, btnPic, btnHandler, {anchorCcp=ccp(1, 0), touchNum=4})
		if tStatus == 2 then
            btnR:setEnabled(false)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acJszlgAchievementSD:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end

    self:refreshUI()
end

function acJszlgAchievementSD:refreshUI()
    self.showTb = self:getTaskList()

	if self.tv ~= nil then
		self.tv:reloadData()
	end

    for i = 1, self.allTabNum, 1 do
        if self.redTb[i] and tolua.cast(self.redTb[i], "LuaCCSprite") then
            local taskData, hasR = acJszlgVoApi:getAchTaskInfo(i)
            self.redTb[i]:setVisible(hasR)
        end 
    end
end

function acJszlgAchievementSD:getTaskList()
    local taskList = acJszlgVoApi:getAchTaskInfo(self.selectedTabIndex)
	return taskList
end

function acJszlgAchievementSD:dispose()
    self.layerNum = nil
    self.allTabNum = nil
	self.cellHight = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end
