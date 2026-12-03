-- 活动进化骰子 第2页 兑换
acJhszDialogTab2={}

function acJhszDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.selectIdxTb = {} -- 每一行选择的道具idx
	nc.buyItemTb = {} -- 每一行兑换按钮

	return nc
end

function acJhszDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	local st, et = acJhszVoApi:getActiveDate()
    local str = getlocal("activity_timeLabel") .. '\n' .. activityVoApi:getActivityTimeStr(st, et)
    G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-180), str, G_getLS(22,18), 450, {anchorCcp=ccp(0.5,0.5), childNum=10, lbType="center", lbTypeV="center"})

	self:initTv(self.bgLayer)

	return self.bgLayer
end

function acJhszDialogTab2:initTv(layer)

	self.dataList = acJhszVoApi:getCfg("store")
    self.cellNum = #self.dataList
    self.cellWidth = G_SW
    self.cellHeight = 168

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_SH-205),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,0)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

end

function acJhszDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.cellNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellRank = idx + 1
        local cellData = self.dataList[cellRank]
        if cellData then
            
			local cellBg = G_addSp(cell, ccp(self.cellWidth/2,self.cellHeight/2), "acJhsz_exchangeBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

			local function clickIconBg(p1,p2,tag)
				if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
					if G_checkClickEnable()==false then
						do return end
					else
						base.setWaitTime=G_getCurDeviceMillTime()
					end
					PlayEffect(audioCfg.mouseClick)
					local i = tag - 10
					local iconBgSp = tolua.cast(cellBg:getChildByTag(100+i), "CCSprite")
					if iconBgSp then
						local btnItem = self.buyItemTb[cellData.index]
						if G_isNull(btnItem) == false then
							btnItem:setEnabled(true)
						end
						self:refreshSelectPropHander(iconBgSp, i, cellData)
					end
				end
			end
			
			local arrowSp = G_addSp(cellBg, ccp(225,G_getH(cellBg)/2+10), "acJhsz_arrow.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
			local leftNum = acJhszVoApi:getExchangeLeftNum(cellData.index)
			if leftNum < 0 then
				leftNum = 0
			end
			local limitNum = cellData.lim
			local limitNumLb = G_addWrapLb(cellBg, ccp(G_getPx(arrowSp),G_getPy(arrowSp)-G_getH(arrowSp)/2), getlocal("acJhsz_exchageLimit",{leftNum,limitNum}), G_getLS(20,16), 170, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
			if leftNum <= 0 then
				limitNumLb:setColor(G_ColorRedFlower)
			end
			
			local function clickExchangeHandler()
				if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
					if G_checkClickEnable()==false then
						do return end
					else
						base.setWaitTime=G_getCurDeviceMillTime()
					end
					PlayEffect(audioCfg.mouseClick)
					if leftNum <= 0 then
						do return end
					end
					self:exchangeHandler(cellData)
				end
			end
			local btnItem = G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg)-15, G_getH(cellBg)/2), getlocal("code_gift"), "newUI_btn6.png","newUI_btn6.png", clickExchangeHandler, {useBtn6=true, anchorCcp=ccp(1,0.5), childNum=1, touchNum=3})

			self.buyItemTb[cellData.index] = btnItem

			if leftNum <= 0 then
				btnItem:setEnabled(false)
			end

			for i = 1, 2, 1 do
				local iconBgSp = G_addSp(cellBg, ccp(i==2 and 370 or 90,G_getH(cellBg)/2), "iconBg_blue.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, tag=100+i})
				
				if cellData["type"..i] == 2 then
					local touchSp = G_addSp(cellBg, ccp(G_getPx(iconBgSp),G_getPy(iconBgSp)), "iconBg_blue.png", {touchNum=3, layerNum=self.layerNum, callFun=clickIconBg, anchorCcp=ccp(0.5,0.5), childNum=1, tag=10+i})
					touchSp:setVisible(false)

					G_addSp(iconBgSp, ccp(G_getW(iconBgSp)-12,G_getH(iconBgSp)-12), "acJhsz_translate.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10})
				end

				local costNumLb = G_addLb(iconBgSp, ccp(G_getW(iconBgSp)/2,-2), "", 20, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top", tag=37})

				self:refreshSelectPropHander(iconBgSp, i, cellData)
			end
        end

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function acJhszDialogTab2:exchangeHandler(cellData)
	if self.selectIdxTb[cellData.index] == nil then
		self.selectIdxTb[cellData.index] = {}
	end
	local idx1 = self.selectIdxTb[cellData.index][1]
	local idx2 = self.selectIdxTb[cellData.index][2]
	if idx1 == nil then
		G_showTipsDialog(getlocal("mecha_control_prompt2"))
		do return end
	end
	if idx2 == nil then
		G_showTipsDialog(getlocal("ac_jsct_choose_RewardTips"))
		do return end
	end
	local costItem = FormatItem(acJhszVoApi:getCfg(cellData["pool1"]),nil,true)[idx1]
	local function selectNumCallBack(selectNum)
		local costNum = selectNum * costItem.num
		local function rCallBack()
			if G_isNull(self.bgLayer) == true then
				do return end
			end
			G_showLoginLoading(nil,false)
			self.tv:reloadData()
			G_cancleLoginLoading()
		end
		acJhszVoApi:requestExchange(rCallBack,selectNum,idx1,idx2,cellData.index)
	end
	local params = {} -- newSmall的基础参数
	params.layerNum = self.layerNum
	params.titleStr = " "
	params.width = 540
	params.height = 500
	params.jpgBg = true

	params.dataTb = {} -- newSmall的特殊处理参数
	params.dataTb.selectCallBack = selectNumCallBack
	params.dataTb.item = FormatItem(acJhszVoApi:getCfg(cellData["pool2"]),nil,true)[idx2]
	params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("code_gift")}
	local propNumLimit = math.floor(bagVoApi:getItemNumId(costItem.id) / costItem.num)
	local buyTimesLimit = acJhszVoApi:getExchangeLeftNum(cellData.index)
	params.dataTb.selectMax = math.min(propNumLimit, buyTimesLimit)
	params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
	params.dataTb.costItem = { pic = costItem.pic, num = costItem.num, scale = 0.35}
	
	G_showSelectNumNewSD(params)
end

function acJhszDialogTab2:refreshSelectPropHander(iconBgSp,i,cellData,flag)
	local selectType = cellData["type"..i]
	local function addItem(node, item, idx, flag)
		if self.selectIdxTb[cellData.index] == nil then
			self.selectIdxTb[cellData.index] = {}
		end
		if self.selectIdxTb[cellData.index][i] == nil then
			self.selectIdxTb[cellData.index][i] = idx
		end
		if flag == true then
			self.selectIdxTb[cellData.index][i] = idx
		end
		G_addItem(node, self.layerNum, ccp(0,0), 100, item, {anchorCcp=ccp(0.5,0.5), touchNum=selectType==1 and 3 or 1, isShowNum=true, childNum=1, isNoBg=true})

		if i == 1 then
			local costNumLb = tolua.cast(iconBgSp:getChildByTag(37), "CCLabelTTF")
			if costNumLb then
				local hasNum = bagVoApi:getItemNumId(item.id)
				local needNum = item.num
				costNumLb:setString(getlocal("ac_redbagback_lb3",{hasNum, needNum}))
				if hasNum < needNum then
					costNumLb:setColor(G_ColorRedFlower)
					local btnItem = self.buyItemTb[cellData.index]
					if G_isNull(btnItem) == false then
						btnItem:setEnabled(false)
					end
				else
					costNumLb:setColor(G_ColorWhite)
				end
			end
		end
	end

	local itemNode = tolua.cast(iconBgSp:getChildByTag(27), "CCNode")
	if itemNode == nil then
		local node = CCNode:create()
		node:setTag(27)
		node:setPosition(getCenterPoint(iconBgSp))
		iconBgSp:addChild(node)

		if selectType == 1 then
			local item = FormatItem(acJhszVoApi:getCfg(cellData["pool"..i]),nil,true)[1]
			if item then
				addItem(node, item, 1)
			end
		else
			if self.selectIdxTb and self.selectIdxTb[cellData.index] and self.selectIdxTb[cellData.index][i] then
				local item = FormatItem(acJhszVoApi:getCfg(cellData["pool"..i]),nil,true)[self.selectIdxTb[cellData.index][i]]
				if item then
					addItem(node, item, i)
				end
			else
				G_addSp(node, ccp(0,0), "newUI_plusBtn2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
			end
		end
	else
		if selectType == 1 then
			do return end
		end
		local itemTb = FormatItem(acJhszVoApi:getCfg(cellData["pool"..i]),nil,true)
		local function selectCallBack(selectIdx)
			itemNode:removeAllChildrenWithCleanup(true)
			if selectIdx and itemTb[selectIdx] then
				addItem(itemNode, itemTb[selectIdx], selectIdx, true)
			end
		end
		local defaulIdx = nil
		if self.selectIdxTb and self.selectIdxTb[cellData.index] and self.selectIdxTb[cellData.index][i] then
			defaulIdx = self.selectIdxTb[cellData.index][i]
		end
		acJhszVoApi:showSelectPropSD(self.layerNum+1, self, selectCallBack, itemTb, defaulIdx)
	end
end

function acJhszDialogTab2:tick()
    
end

function acJhszDialogTab2:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil
end
