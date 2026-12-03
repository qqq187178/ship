-- 军团锦标赛 个人战自动战斗结果展示弹板
championshipWarFightResultSD=newSmallDialog:new()

function championshipWarFightResultSD:new(fightReport)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.fightReport = fightReport

	return nc
end

function championshipWarFightResultSD:initContent()
    local btnY = 50
    -- tv
    local tvY = btnY*2
    local tvH = self.dialogHeight - 50 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth, tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv,2)

    -- 确认按钮
    local function confirmFunc()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, btnY), getlocal("confirm"), "newUI_btn1.png", "newUI_btn1.png", confirmFunc, {anchorCcp=ccp(0.5, 0.5)})
end

function championshipWarFightResultSD:eventHandler(handler,fn,idx,cel)
    local cellH = 80
    local reportNum = SizeOfTable(self.fightReport)
    if fn=="numberOfCellsInTableView" then
        return reportNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.dialogWidth, cellH)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local reportIdx = idx+1

        local reportData = self.fightReport[reportIdx]

        local cellBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, cellH), "newUI_bkg9.png", CCRect(9,9,2,2), CCSizeMake(self.dialogWidth-10,cellH-5), {anchorCcp=ccp(0.5, 1), chilNum=1})
        -- 第{1}关
        local descLb1 = G_addLb(cellBg, ccp(10, G_getH(cellBg)/2), getlocal("task_tab3_bjx_lab5", {reportData[1]}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5)})

        -- 战斗是否成功
        local beginX = descLb1:getPositionX() + G_getW(descLb1) + 10
        local winFlag = reportData[3]
        local lbStr
        if winFlag == 1 then -- 胜利
            local starNum = math.floor(reportData[2]/3) -- 通关星数
            for j=1,3 do
                local starPic = j > starNum and "starIconEmpty.png" or "StarIcon.png"
                local starSp = CCSprite:createWithSpriteFrameName(starPic)
                starSp:setScale(0.9)
                starSp:setAnchorPoint(ccp(0,0.5))
                starSp:setPosition(ccp(beginX, descLb1:getPositionY()))
                cellBg:addChild(starSp)

                beginX = beginX + 42
            end
        else
            G_addLb(cellBg, ccp(beginX, descLb1:getPositionY()), getlocal("fight_defeated"), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5)})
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

function championshipWarFightResultSD:dispose()
    eventDispatcher:dispatchEvent("championshipWarPersonalDialog.refreshUI", {refreshType = 3})
    
    self.layerNum = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end