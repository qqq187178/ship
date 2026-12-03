-- 佣兵挑战 小怪所有等级的奖励预览
ybtzMonsterRewardSD=newSmallDialog:new()

function ybtzMonsterRewardSD:new(grade, callback)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.grade = grade
    nc.callback = callback
	return nc
end

function ybtzMonsterRewardSD:disposeOther()

end

function ybtzMonsterRewardSD:sortMonster()
    self.mList = {}
    local mCfg = ybtzVoApi:getMCfg(self.grade)
    for k, v in pairs(mCfg) do
        local rFlag = ybtzVoApi:getMRFlag(k)  -- 0 可领奖 1 没打  2 领过奖励了
        local sortIdx = rFlag*100 - k
        table.insert(self.mList, {sortFlag = sortIdx, rFlag=rFlag, cfg=v, cfgIndex=k})
    end

    local function sortFunc(a,b)
        if a and b and a.sortFlag and b.sortFlag then
            return a.sortFlag < b.sortFlag
        end
    end
    table.sort(self.mList,sortFunc)

    return self.mList
end

function ybtzMonsterRewardSD:initContent()
    -- 领奖按钮
    local function btnHandler(tag, obj)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 没有能领的奖励
        local hasR = ybtzVoApi:checkHasMR()
        if hasR == false then
            G_showTipsDialog(getlocal("resourceWar_lb40"))
            do return end
        end

        local function getCallback()
            self:refreshTv()
            if self.callback then
                self.callback()
            end
        end

        ybtzVoApi:getMReward(nil, getCallback)
    end
    self.btnR = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 58), getlocal("activity_fqdzz_one_key_reward"), "newUI_btn6.png", "newUI_btn6.png", btnHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=7, childNum=4})
    local hasR = ybtzVoApi:checkHasMR()
    self.btnR:setEnabled(hasR)
    -- tv
	self.mList = self:sortMonster()

    self.cellHeight = 140

    local tvY = 120
    
    local tvH = self.dialogHeight - 55 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth, tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv,2)

    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, self.dialogHeight - 50), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

function ybtzMonsterRewardSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.mList
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.dialogWidth, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rIndex = idx+1

        local cfgIndex = self.mList[rIndex].cfgIndex
		local mCfg = self.mList[rIndex].cfg -- 小怪配置
        local rFlag = self.mList[rIndex].rFlag -- 奖励状态 0 可领奖 1 没打  2 领过奖励了

		local rTb = FormatItem(mCfg.r, nil, true)

		local backSprite = G_addSp(cell, ccp(self.dialogWidth/2, self.cellHeight), "ybtz_helpRBg1.png", {anchorCcp=ccp(0.5,1), childNum=0})
		-- 标题
		local titleStr = getlocal("ybtz_lb_monsterRTitle", {cfgIndex})
		local rTitle = G_addWrapLb(backSprite, ccp(10, G_getH(backSprite)-17), titleStr, G_getLS(20,16), 260, {anchorCcp=ccp(0, 0.5), lbType="left"})
        -- 奖励
        local iconSpaceX = 10
		local iconW = 75
		local iconBeginX = 15+iconW/2

		for k, v in pairs(rTb) do
			local iconX = iconBeginX + (k-1)*(iconSpaceX+iconW)
			G_addItem(backSprite, self.layerNum, ccp(iconX, 15+iconW/2), iconW, v, {anchorCcp = ccp(0.5,0.5),isShowNum=true,touchNum=2,showFdj=true,layerNum=self.layerNum})
		end

        -- 领奖按钮
        local function getReward()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
    
            local function getCallback()
                self:refreshTv()
                if self.callback then
                    self.callback()
                end
            end

            if rFlag == 1 then
                self:close()
            else
                ybtzVoApi:getMReward(cfgIndex, getCallback)
            end
        end
        local btnPic = "newUI_btn5.png"
        local btnStr = getlocal("activity_heartOfIron_goto")
        if rFlag == 0 then
            btnPic = "newUI_btn6.png"
            btnStr = getlocal("daily_scene_get")
        elseif rFlag == 2 then
            btnStr = getlocal("activity_hadReward")
        end
        local btnR = G_addBtn(backSprite, self.layerNum, ccp(G_getW(backSprite)-85, 52), btnStr, btnPic, btnPic, getReward, {anchorCcp=ccp(0.5, 0.5), touchNum=3, childNum=4})
        if rFlag == 2 then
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

function ybtzMonsterRewardSD:refreshTv()
	self.mList = self:sortMonster()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end

    if self.btnR then
        local rFlag = ybtzVoApi:checkHasMR()
        self.btnR:setEnabled(rFlag)
    end
end