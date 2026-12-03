-- 回收特遣队 展示剩余奖励的弹板
acHstqdPreviewSD=newSmallDialog:new()

function acHstqdPreviewSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acHstqdPreviewSD:initContent()
    local rTb, rKeyTb = acHstqdVoApi:getCurGetRInfo() -- 奖励的获得数据
    self.rKeyTb = rKeyTb
    self.rTb = rTb
    -- 顶上的一行描述（20的整数倍是特殊奖励）
    self.topDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight - 50), getlocal("ac_hstqd_lbRewardLeftDesc"), G_getLS(20,18), self.dialogWidth-20, {anchorCcp=ccp(0.5, 1),lbType="center", childNum=1, fColor=G_ColorWhite})

    -- 确定按钮
    local btnY = 20
    local function btnFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

		self:close()
    end
    local confirmBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, btnY), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", btnFunc, {anchorCcp=ccp(0.5, 0), touchNum=8})
    -- 奖励背景
    self.bgY = btnY + G_getH(confirmBtn) + 30
    self.bgH = self.topDescLb:getPositionY() - G_getH(self.topDescLb) - 5 - self.bgY
    G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.bgY), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-10, self.bgH), {anchorCcp=ccp(0.5, 0), childNum=1})

    -- 奖励选择部分
	self.cellHight = 140
	self.itemWidth = 110
    
    self:addRewardContent()
    
    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, self.bgY+self.bgH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, self.bgY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})

end

function acHstqdPreviewSD:addRewardContent()
    -- tableview
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth-20, self.bgH - 20),nil)
    self.tv1:setPosition(ccp(10, self.bgY + 10))
    self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(self.tv1,1)
end

function acHstqdPreviewSD:eventHandler1(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)    
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.rKeyTb)/4)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.dialogWidth - 20,self.cellHight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

		local midW1=0
		local sx=G_getCenterSx(self.dialogWidth, self.itemWidth, 4, midW1)
        local iconW = 100

		for i=1, 4 do
			local itemIndex = idx*4+i
			local rKey = self.rKeyTb[itemIndex]
            local rData = self.rTb[rKey]
            if rData then
                local reward = rData.rInfo
				local posX = sx + (i-1)*(self.itemWidth + midW1) - 10
				local posY = self.cellHight-5-iconW/2
                
				-- 奖励
                -- if itemIndex == 1 then
                --     local iconSp = G_addSp(cell, ccp(posX, posY), "commonPropIcon_hstqd_p2.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, childNum=1, scale=iconW/100, touchNum=3})
                --     G_addSp(iconSp, getCenterPoint(iconSp), "iconBg_blue.png", {anchorCcp=ccp(0.5, 0.5), childNum=-1})
                -- else
                if true then
                    local icon,iconScale = G_getItemIcon(reward,iconW,true,self.layerNum)
                    icon:setTouchPriority(-(self.layerNum-1)*20-3)
                    icon:setAnchorPoint(ccp(0.5, 0.5))
                    icon:setPosition(posX, posY)
                    cell:addChild(icon, 1)
    
                    if reward.type == "p" then
                        G_showPropDetail2(reward.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum-1)*20-4)
                    end
                end

                -- 奖励数量展示  当前已经获得的数量/总计可以获得的数量
				local numLabel = G_addLb(cell, ccp(posX, posY-iconW/2-18), getlocal("ac_redbagback_lb3", {rData.getN, rData.totalN}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2})                
            end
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

function acHstqdPreviewSD:dispose()
    self.layerNum = nil
    self.reward= nil
	self.cellHight = nil
    self.itemWidth = nil
	self.tv1 = nil

    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end