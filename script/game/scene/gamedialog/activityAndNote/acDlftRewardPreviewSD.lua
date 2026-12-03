-- 点亮飞艇活动 奖励预览弹板
acDlftRewardPreviewSD=newSmallDialog:new()

function acDlftRewardPreviewSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acDlftRewardPreviewSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)

    self:initRewardInfo()
end

function acDlftRewardPreviewSD:initRewardInfo()
	local beginY = self.bgSize.height - 55
	local function addReward(rewardTb, parent, posY)
		local rewardCount = SizeOfTable(rewardTb)
		local bgW = G_getW(parent)
		local bgH = posY * 2
		local iconSize = 80
		local iconInterval = 10
		local rewardBg = G_addScale9Sp(parent, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(bgW, bgH), {anchorCcp=ccp(0, 0), childNum=1, opacity=0})
		if rewardCount <= 5 then
			local beginX = (bgW - rewardCount*iconSize - (rewardCount-1)*iconInterval)/2
			for i = 1, rewardCount, 1 do
				local singleReward = rewardTb[i]
				local itemIcon, iconScale = G_getItemIcon(singleReward, iconSize, true, self.layerNum)
				itemIcon:setTouchPriority(-(self.layerNum-1)*20-4)
				itemIcon:setAnchorPoint(ccp(0, 0.5))
				itemIcon:setPosition(ccp(beginX + (i-1) * (iconSize+iconInterval), posY))
				rewardBg:addChild(itemIcon, 1)

				local numLb=GetTTFLabel("x"..FormatNumber(singleReward.num),20/iconScale)
				numLb:setAnchorPoint(ccp(1,0))
				numLb:setPosition(itemIcon:getContentSize().width-5,5)
				itemIcon:addChild(numLb)
			end
		else -- 可滑动的
			local function eventHandler(handler, fn, index, cel)
				if fn == "numberOfCellsInTableView" then
					return 1
				elseif fn == "tableCellSizeForIndex" then
					local tmpSize
					tmpSize = CCSizeMake(rewardCount*iconSize + (rewardCount-1)*iconInterval, bgH)
					return tmpSize
				elseif fn == "tableCellAtIndex" then
					local cell = CCTableViewCell:new()
					cell:autorelease()
					local beginX = 0
					for i = 1, rewardCount, 1 do
						local singleReward = rewardTb[i]
						local itemIcon, iconScale = G_getItemIcon(singleReward, iconSize, true, self.layerNum)
						itemIcon:setTouchPriority(-(self.layerNum-1)*20-4)
						itemIcon:setAnchorPoint(ccp(0, 0.5))
						itemIcon:setPosition(ccp(beginX + (i-1) * (iconSize+iconInterval), posY))
						cell:addChild(itemIcon, 1)
		
						local numLb=GetTTFLabel("x"..FormatNumber(singleReward.num),20/iconScale)
						numLb:setAnchorPoint(ccp(1,0))
						numLb:setPosition(itemIcon:getContentSize().width-5,5)
						itemIcon:addChild(numLb)
					end

					return cell
				elseif fn == "ccTouchBegan" then
					return true
				elseif fn == "ccTouchMoved" then
				elseif fn == "ccTouchEnded" then
				end
			end
			local function callback(...)
				return eventHandler(...)
			end
			local hd = LuaEventHandler:createHandler(callback)
			local rewardTv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(G_getW(rewardBg) - 20, bgH), nil)
			rewardTv:setPosition(ccp(10, 0))
			rewardTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
			rewardBg:addChild(rewardTv, 2)
			rewardTv:setMaxDisToBottomOrTop(50)
		end
	end
	
	local bgW = 519
	-- 普通奖励
    local rewardBg1 = G_addScale9Sp(self.bgLayer, ccp(self.bgSize.width/2, beginY), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(bgW, 200), {anchorCcp=ccp(0.5, 1)} )
    local titleBkg = G_addSp(rewardBg1, ccp(G_getW(rewardBg1)*0.5, G_getH(rewardBg1)), "newUI_bkg4.png", {anchorCcp=ccp(0.5, 1)})
    local titleLb = G_addLb(titleBkg, getCenterPoint(titleBkg), getlocal("ac_dlft_lb_commonRewardTitle"), G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5)})
	local descStr1 = getlocal("ac_dlft_lb_commonRewardDesc")
	local descLb1 = G_addWrapLb(rewardBg1, ccp(G_getW(rewardBg1)*0.5, G_getH(rewardBg1)-40), descStr1, G_getLS(20,16), G_getW(rewardBg1) - 10, {anchorCcp=ccp(0.5, 1), childNum=1, lbType="center"})
	local rewardCfg1 = acDlftVoApi:getAcCfg("pool")
	local rewardTb1 = FormatItem(rewardCfg1, nil, true)
	local posY1 = (descLb1:getPositionY() - G_getH(descLb1))/2
	addReward(rewardTb1, rewardBg1, posY1)

	-- 拼图完成奖励
	beginY = rewardBg1:getPositionY() - G_getH(rewardBg1) - 20
	local rewardBg2 = G_addSp_noPlist(self.bgLayer, "public/acDlft/ac_dlft_superRewardBkg.png", ccp(self.bgSize.width/2, beginY), {anchorCcp=ccp(0.5, 1), childNum=1, scale=1})
	local titleLb2 = G_addLb(rewardBg2, ccp(G_getW(rewardBg2)/2, G_getH(rewardBg2)-15), getlocal("ac_dlft_lb_superRewardTitle"), G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5)})
	local descStr2 = getlocal("ac_dlft_lb_superRewardDesc")
	local descLb2 = G_addWrapLb(rewardBg2, ccp(G_getW(rewardBg2)*0.5, G_getH(rewardBg2)-40), descStr2, G_getLS(20,16), G_getW(rewardBg2) - 10, {anchorCcp=ccp(0.5, 1), childNum=1, lbType="center"})
	local rewardCfg2 = acDlftVoApi:getCurRoundReward()
	local rewardTb2 = FormatItem(rewardCfg2, nil, true)
	local posY2 = (descLb2:getPositionY() - G_getH(descLb2))/2
	addReward(rewardTb2, rewardBg2, posY2)
end