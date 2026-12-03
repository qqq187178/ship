-- 旋涡探宝选择大奖的弹板
acXwtbRewardWithTabSD=newSmallDialog:new()

function acXwtbRewardWithTabSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acXwtbRewardWithTabSD:initContent()
	self.callFunc = self.dataTb.callFunc
	self.selectItemIndex=nil
    self.allTabs = nil
    self.selectedTabIndex = 1
	self.tv = nil
	self.rewardShowTb = {}

	self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)

	local tabArr = self.dataTb.tabArr
	local vo = acXwtbVoApi:getAcVo()
	-- 页签按钮
	self:initTabBtn(tabArr)
	-- 确认选择按钮
	local btnBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.bgSize.width, 80), {anchorCcp=ccp(0,0), touchNum=8, layerNum=self.layerNum, opacity=0} )

	local str = getlocal("ac_xwtb_lb4")
	local hasChoosed = acXwtbVoApi:checkHasChoosed() -- 当选是否已经选择了大奖
	local allGetLimit = acXwtbVoApi:checkAllGetLimit() -- 所有奖励是不是都选完了
	if hasChoosed == true and vo.n > 0 then
		str = getlocal("choosed")
	end

	local function sureHandler()
        if G_checkClickEnable()==false then
			do
				return
			end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		if self.callFunc then
			self.callFunc(self.selectItemIndex)
		end
        self:close()
    end
	local sureItem = G_addBtn(self.bgLayer, self.layerNum, ccp(self.bgSize.width/2, 15), str, "newUI_btn2.png", "newUI_btn2.png", sureHandler, {anchorCcp=ccp(0.5, 0), touchNum=9, childNum=2})
	if (hasChoosed and vo.n > 0) or allGetLimit then
		sureItem:setEnabled(false)
	end
end

function acXwtbRewardWithTabSD:initTabBtn(tabArr)
	self.allTabs={}
	local tabBtn=CCMenu:create()
	local tabNum = SizeOfTable(tabArr)
	self.allTabNum = tabNum

	local btnW1=(self.bgSize.width - 20)/tabNum - 10
	local midW1=10
	local sx=G_getCenterSx(self.bgSize.width, btnW1, tabNum, midW1)
	local tabPosY = self.bgSize.height - 40
	for k,v in pairs(tabArr) do
		local btnX = sx + (k-1)*(btnW1 + midW1)
		local function tabClick()
			return self:tabClick(k)
		end
		local picName,picNameDown = "tabBtnBig.png", "tabBtnBig_Selected.png"
		local tabBtnItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
		tabBtnItem:setAnchorPoint(CCPointMake(0.5, 1))
		tabBtnItem:registerScriptTapHandler(tabClick)
		tabBtnItem:setPosition(ccp(btnX, tabPosY))
		tabBtn:addChild(tabBtnItem)
		tabBtnItem:setScaleX(240/G_getW(tabBtnItem))
		tabBtnItem:setScaleY(60/G_getH(tabBtnItem))
		self.allTabs[k]=tabBtnItem

		local lb=GetTTFLabelWrap(v,G_getLS(20,18),CCSizeMake(230,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		lb:setPosition(ccp(btnX,self.bgSize.height-76))
		self.bgLayer:addChild(lb, 3)
	end
	tabBtn:setTouchPriority(-(self.layerNum-1)*20-8)
	tabBtn:setPosition(ccp(0,0))
	self.bgLayer:addChild(tabBtn, 2)

	-- 是不是秘宝层
	local vo = acXwtbVoApi:getAcVo()
	local isSuperAward = acXwtbVoApi:isSuperAwardRound()
	if isSuperAward == true then
		self:tabClick(2)
	else
		self:tabClick(1)
	end

	-- tableView
	self.cellHight = 575
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.bgSize.width, self.bgSize.height - 85 - 105),nil)
    self.tv:setPosition(ccp(0, 85))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv,1)

end


function acXwtbRewardWithTabSD:eventHandler(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
	local showTb = self:getRewardData()

	local cellH = 700
	if self.selectedTabIndex == 2 then
		local acVo = acXwtbVoApi:getAcVo()
		if acVo and acVo.version and acVo.version >=8 and acVo.version <= 11 then
			cellH = 320
		end
	end
    if fn=="numberOfCellsInTableView" then
		return #showTb
        -- return math.ceil(SizeOfTable(self.reward)/4)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.bgSize.width, cellH)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
		
		local vo = acXwtbVoApi:getAcVo()
		local showLv = showTb[idx + 1][1].needLv
		local curLayerNum = vo.lv -- 当前层数
		local isSuperAward = acXwtbVoApi:isSuperAwardRound()

		-- 背景
		local rewardBg = G_addScale9Sp(cell, ccp(self.bgSize.width/2, cellH), "newUI_bkg6.png", CCRect(15, 15, 1, 1), CCSizeMake(self.bgSize.width - 20, cellH - 5), {anchorCcp=ccp(0.5, 1), childNum=1, layerNum=self.layerNum, touchNum=1})

		-- 第{1}/{2}层解锁
		local titleBg = G_addSp(rewardBg, ccp(G_getW(rewardBg)*0.5, G_getH(rewardBg)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
		local titleStr = getlocal("ac_xwtb_lb1", {math.min(vo.lv, showLv), showLv}) 
		local titleLb = G_addLb(titleBg, getCenterPoint(titleBg), titleStr, G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
		if showLv and vo.lv < showLv then
			titleLb:setColor(G_ColorRed)
		end

		local perLineIconNum = 4 -- 每一行图标数量

		-- 奖励展示
		local rewardCount = #showTb[idx + 1]
		local function showInfo(a, b, tag)

			-- 层数限制
			local cfg
			local curSelNum = 0 -- 当前奖励的已经选择的数量
			if self.selectedTabIndex == 1 then
				cfg = vo.acCfg.chooseRewardList[tag]
				curSelNum = vo.binfo and vo.binfo[tag] or 0
			else
				cfg = vo.acCfg.chooseRewardList2[tag]
				curSelNum = vo.binfo2 and vo.binfo2[tag] or 0
			end

			if curSelNum >= cfg.limit then
				smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_xwtb_lb3"), 28)
				do return end
			end

			if cfg.needLv and curLayerNum < cfg.needLv then
				smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_xwtb_lb2", {cfg.needLv}), 28)
				do return end
			end

			if isSuperAward == true then -- 秘宝层
				if self.selectedTabIndex == 1 then
					smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_xwtb_lb21"), 28)
					do return end
				end
			else -- 普通层
				if self.selectedTabIndex == 2 then
					smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_xwtb_lb22"), 28)
					do return end
				end
			end

			if tag == self.selectItemIndex then -- 取消选中
				self.selectItemIndex = nil
			else 
				self.selectItemIndex = tag
			end
			local recordPoint = self.tv:getRecordPoint()
			self.tv:reloadData()
			self.tv:recoverToRecordPoint(recordPoint)
		end
		
		local midW1=G_getLS(15, 30)
		local itemWidth = 100
		local sx = (G_getW(rewardBg) - (itemWidth*perLineIconNum) - midW1 * (perLineIconNum - 1))/2 + itemWidth/2

		for i = 1, rewardCount, 1 do
			local rewardData = showTb[idx + 1][i]
            if rewardData then
				
				local posX = (i%perLineIconNum == 0) and (sx + (perLineIconNum-1)*(itemWidth + midW1)) or (sx + (i%perLineIconNum-1)*(itemWidth + midW1))
				 
				local posY = G_getH(rewardBg) - 35 - (math.ceil(i/perLineIconNum) - 1) * (itemWidth + 30) - itemWidth/2
                
				local reward=FormatItem(rewardData.r)[1]
				-- 奖励
				local function itemClick()
					propInfoDialog:create(sceneGame,reward,self.layerNum+1,nil,nil,nil,nil,nil,nil,true)
					return false
				end
                local icon,iconScale = G_getItemIcon(reward,itemWidth,true,self.layerNum,itemClick,nil,nil,nil)
                icon:setTouchPriority(-(self.layerNum-1)*20-4)
                icon:setAnchorPoint(ccp(0.5, 0.5))
				icon:setPosition(posX, posY)
				rewardBg:addChild(icon, 1)

				if reward.type=="p" then
					G_showPropDetail2(reward.key,icon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum-1)*20-5)--宝箱
				end

				local numLabel = GetTTFLabel("x"..FormatNumber(reward.num), 20/iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 5)
				icon:addChild(numLabel, 1)

				-- 选择框
				G_addScale9Sp(rewardBg, ccp(posX + 25, posY + 25), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(40, 40), {anchorCcp=ccp(0.5, 0.5), opacity=0, callFun=showInfo, layerNum=self.layerNum, tag=rewardData.index, touchNum=6} )
                G_addSp(rewardBg, ccp(posX + 35, posY + 35), "ac_yhhz_gou_bkg.png", {anchorCcp=ccp(0.5, 0.5)})
				if self.selectItemIndex == rewardData.index and ((isSuperAward == true and self.selectedTabIndex == 2) or (isSuperAward == false and self.selectedTabIndex == 1)) then -- 选中的
                    G_addSp(rewardBg, ccp(posX + 35, posY + 35), "ac_xwtb2_select.png", {anchorCcp=ccp(0.5, 0.5)})
                end
				
				local fontSize = G_getLS(18,14)
				-- 数量限制的lb
				local curSelNum = 0
				if self.selectedTabIndex == 1 then
					curSelNum = vo.binfo and vo.binfo[rewardData.index] or 0
				else
					curSelNum = vo.binfo2 and vo.binfo2[rewardData.index] or 0
				end
				local numLbStr = getlocal("ac_jtczyl_lb2", {rewardData.limit - curSelNum, rewardData.limit})
				local numLb = G_addWrapLb(rewardBg, ccp(posX, posY - 55), numLbStr, fontSize, itemWidth + midW1 - 5, {anchorCcp=ccp(0.5, 1), lbType="center"})
				if rewardData.limit <= curSelNum then
					numLb:setColor(G_ColorRed)
				end

				if (rewardData.needLv and vo.lv < rewardData.needLv) or (rewardData.limit <= curSelNum) then
					self:addMask(icon, 2)
				end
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

function acXwtbRewardWithTabSD:addMask(sp)
    local sw=G_getW(sp)
    local sh=G_getH(sp)
    G_addScale9Sp(sp, ccp(0, 0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(sw, sh), {anchorCcp=ccp(0,0), opacity=180} )
end

function acXwtbRewardWithTabSD:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end

	if self.tv ~= nil then
		self.tv:reloadData()
	end
end

-- 需要展示的分层奖励数据
function acXwtbRewardWithTabSD:getRewardData()
	if self.rewardShowTb[self.selectedTabIndex] ~= nil then
		do return self.rewardShowTb[self.selectedTabIndex] end
	end

	local vo = acXwtbVoApi:getAcVo()
	local rewardTb = {}
	local rewardListCfg
	local showLvTb = {} -- 需要显示的层数的tb {1, 2, 3, 4, 6, ……}
	if self.selectedTabIndex == 1 then -- 普通奖励
		rewardListCfg = vo.acCfg.chooseRewardList
	elseif self.selectedTabIndex == 2 then -- 秘宝奖励
		rewardListCfg = vo.acCfg.chooseRewardList2
	end

	if rewardListCfg then
		local rewardSize = #rewardListCfg
		for k , v in pairs(rewardListCfg) do
			local rewardCfg = rewardListCfg[k]
			local needLv = rewardCfg.needLv
			if #showLvTb <= 0 then
				table.insert(showLvTb, needLv)
			else
				local exist = false
				for i = 1, #showLvTb, 1 do
					if showLvTb[i] == needLv then
						exist = true
						do break end
					end
				end
				if exist == false then
					table.insert(showLvTb, needLv)
				end
			end
		end


		if #showLvTb > 0 then

			local function sortFunc(a, b)
				return a < b
			end
			table.sort(showLvTb,sortFunc)

			for i1 = 1, #showLvTb, 1 do
				local levelValue = showLvTb[i1]

				if rewardTb[i1] == nil then
					rewardTb[i1] = {}
				end
				for i2 = 1 ,rewardSize, 1 do
					local rewardCfg = rewardListCfg[i2]
					local needLv = rewardCfg.needLv
					if needLv == levelValue then
						table.insert(rewardTb[i1], rewardCfg)
					end

				end
			end
		end
	end
	self.rewardShowTb[self.selectedTabIndex] = rewardTb
	return rewardTb
end

function acXwtbRewardWithTabSD:dispose()
    self.layerNum = nil
    self.allTabNum = nil
	self.selectItemIndex = nil
	self.rewardShowTb = nil
	self.cellHight = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end
