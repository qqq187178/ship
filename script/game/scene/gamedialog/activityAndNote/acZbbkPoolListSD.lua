-- 装扮宝库 宝库总览弹板
acZbbkPoolListSD=newSmallDialog:new()

function acZbbkPoolListSD:new(tabIndex, poolData)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.poolData = poolData
	nc.selectedTabIndex = 1
	if tabIndex then
		nc.selectedTabIndex = tabIndex
	end

	return nc
end

function acZbbkPoolListSD:initContent()
	self.callFunc = self.dataTb.confirmFun
    self.allTabs = nil
	self.tab1IDTb = acZbbkVoApi:checkRandomIdTb()

	self.selfPool = self.poolData.selflist
	self.allPool = self.poolData.list

	self.verStr = ""
    local acVo = acZbbkVoApi:getAcVo()
    if acVo and acVo.appear > 1 then
        self.verStr = "_v"..acVo.appear
    end

	local tabArr = {getlocal("ac_zbbk_btnPublicPool"), getlocal("ac_zbbk_btnMyPool")}
	-- 页签按钮
	self:initTabBtn(tabArr)
end

function acZbbkPoolListSD:initTabBtn(tabArr)
	self.allTabs={}
	local tabBtn=CCMenu:create()
	local tabNum = SizeOfTable(tabArr)
	self.allTabNum = tabNum

    local btnW1=260
    local midW1=5
    local sx=G_getCenterSx(self.dialogWidth, btnW1, 2, midW1)
	local tabPosY = self.dialogHeight - 50
	for k,v in pairs(tabArr) do
		local btnX = sx + (k-1)*(btnW1 + midW1)
		local function tabClick()
			return self:tabClick(k)
		end
        local tabBtnItem = CCMenuItemImage:create("newUI_tab_gold_1.png","newUI_tab_gold_2.png","newUI_tab_gold_2.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5, 1))
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp(sx + (k-1)*(btnW1 + midW1), tabPosY))
        tabBtn:addChild(tabBtnItem)
        self.allTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,G_getLS(20,16),CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setTag(31)
        tabBtnItem:addChild(lb)

	end
	tabBtn:setTouchPriority(-(self.layerNum-1)*20-8)
	tabBtn:setPosition(ccp(0,0))
	self.bgLayer:addChild(tabBtn, 3)

	self.layerWidth = self.dialogWidth
	self.layerHeight = self.dialogHeight - 105

	self:initLayerTb()

	if self.selectedTabIndex then
		self:tabClick(self.selectedTabIndex)
	else
		self:tabClick(1)
	end
end

function acZbbkPoolListSD:initLayerTb()
	if self.layerTb==nil then
		self.layerTb = {}
		local layerCount = 2

	    for kk=1,layerCount do
	        local layer = CCLayer:create()
	        layer:setContentSize(CCSizeMake(self.layerWidth, self.layerHeight))
	        layer:setAnchorPoint(ccp(0, 0))
            layer:setPosition(-9999, 0)
            
	        layer:setVisible(false)
	        self.bgLayer:addChild(layer, 2)
			self.layerTb[kk] = layer

	        if kk==self.selectedTabIndex then
	            layer:setPositionX(0)
	            layer:setVisible(true)
			end
            if kk == 1 then -- 公共宝库
				self:initTab1Layer()
            elseif kk == 2 then -- 我的宝库
				self:initTab2Layer()
			end
	    end
	end
end

-- 公共宝库
function acZbbkPoolListSD:initTab1Layer()
	local parentLayer = self.layerTb[1]
	local tvY = 20
    local tvH = self.layerHeight - 80 - tvY

	-- 防止点穿
    local touchBlockTop=G_addScale9Sp(parentLayer, ccp(0, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    local touchBlockBottom=G_addScale9Sp(parentLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})

	-- 没数据的提示
	local noDataLb = G_addLb(parentLayer, ccp(G_getW(parentLayer)/2, tvY + tvH/2), getlocal("serverWarLocal_noData"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
	
	-- 触发宝库1~4
	local btnCount = SizeOfTable(self.tab1IDTb) -- 触发宝库的总种类数
	local tabBg1Tb = {}
	local tabBg2Tb = {}
	self.tab1btnTb = {}
	self.subTypeIndex = 1
	self.tab1ShowData = self:filterDataByTreasureID(self.tab1IDTb[self.subTypeIndex])
	noDataLb:setVisible(SizeOfTable(self.tab1ShowData) <= 0)

	local btnW1=60
    local midW1=55
    local sx=G_getCenterSx(self.layerWidth, btnW1, btnCount, midW1)

	local function changeType(a, b, tag)
		if G_checkClickEnable()==false then
			do
				return
			end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)

		for k,v in pairs(self.tab1btnTb) do
			if k==tag then
				v:setColor(ccc3(255, 255, 255))
				tabBg1Tb[k]:setOpacity(255)
				tabBg2Tb[k]:setOpacity(0)
				self.subTypeIndex=k
			else
				v:setColor(ccc3(128, 128, 128))
				tabBg1Tb[k]:setOpacity(0)
				tabBg2Tb[k]:setOpacity(255)
			end
		end

		self.tab1ShowData = self:filterDataByTreasureID(self.tab1IDTb[self.subTypeIndex])
		-- 刷新数据展示
		if self.tv1 and tolua.cast(self.tv1, "LuaCCTableView") then
			self.tv1:reloadData()
		end

		noDataLb:setVisible(SizeOfTable(self.tab1ShowData) <= 0)
	end

	for i = 1, btnCount, 1 do
		local treasureCfg = acZbbkVoApi:getTreasureCfg(self.tab1IDTb[i])
		local superRInfo = FormatItem(treasureCfg.superR)[1]
	
		local btnPic = superRInfo.pic
		local btnX = sx+(i-1)*(btnW1+midW1)
		local btnY = self.layerHeight-5
		self.tab1btnTb[i] = G_addSp(parentLayer, ccp(btnX, btnY), btnPic, {anchorCcp=ccp(0.5, 1), touchNum=8, layerNum=self.layerNum, childNum=5, tag=i, callFun=changeType, scale=0.7})
		-- 选中的
		tabBg1Tb[i] = G_addSp(parentLayer, ccp(btnX, btnY-40), "ac_zbbk_tabBg1.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, opacity=0})
		-- 没选中的
		tabBg2Tb[i] = G_addSp(parentLayer, ccp(btnX, btnY-40), "ac_zbbk_tabBg2.png", {anchorCcp=ccp(0.5, 0.5), childNum=4, opacity=0})
		if i == self.subTypeIndex then
			self.tab1btnTb[i]:setColor(ccc3(255, 255, 255))
			tabBg1Tb[i]:setOpacity(255)
			tabBg2Tb[i]:setOpacity(0)
		else
			self.tab1btnTb[i]:setColor(ccc3(128, 128, 128))
			tabBg1Tb[i]:setOpacity(0)
			tabBg2Tb[i]:setOpacity(255)
		end
	end
	-- tv1
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.layerWidth, tvH),nil)
    self.tv1:setPosition(ccp(0, tvY))
    self.tv1:setMaxDisToBottomOrTop(5)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
	parentLayer:addChild(self.tv1,1)

end

function acZbbkPoolListSD:eventHandler1(handler,fn,idx,cel)
    local eachLineNum = 2
	local cellH = 225
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.tab1ShowData)/eachLineNum)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.layerWidth, cellH)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

		local treasureID = self.tab1IDTb[self.subTypeIndex]
		local bgW = 250
        local bgInterval = 5
        local sx=G_getCenterSx(self.dialogWidth, bgW, eachLineNum, bgInterval)

		for i = 1, eachLineNum, 1 do
            local poolIndex = idx*eachLineNum+i
            local poolInfo = self.tab1ShowData[poolIndex]
            if poolInfo then
				local poolCfg = acZbbkVoApi:getTreasureCfg(treasureID)
                -- 图标背景
                local function changeHandler()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    local function sureFunc()
                        if self.callFunc then
                            self.callFunc(poolInfo)
                        end
                        self:close()
                    end

                    -- 确认弹板
                    acZbbkVoApi:showRewardPreSD(self.layerNum+1, poolCfg.treasureID, sureFunc, false, poolInfo)
                end
                local bgX = sx+(i-1) * (bgW + bgInterval)
                local changeSp = G_addSp(cell, ccp(bgX, cellH), "newUI_bkg13.png", {anchorCcp=ccp(0.5, 1), touchNum=5, layerNum=self.layerNum, childNum=1, callFun=changeHandler})

                -- 大奖奖励图标
                local iconW = 100
                local award = FormatItem(poolCfg.superR)[1]
                local icon, iconScale = G_getItemIcon(award, iconW, true, self.layerNum)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                icon:setAnchorPoint(ccp(0.5, 1))
                icon:setPosition(ccp(bgW/2, G_getH(changeSp)-55))
                changeSp:addChild(icon)
                
                local numLabel = GetTTFLabel("x"..FormatNumber(award.num), 20/iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(iconW - 10, 5)
                icon:addChild(numLabel, 1)

				-- 玩家名字
				local nameLb = G_addLb(changeSp, ccp(10, G_getH(changeSp)-15), poolInfo[2], G_getLS(20,16), {anchorCcp=ccp(0,0.5)})

				-- 抽奖次数
				local drawNumLb = G_addLb(changeSp, ccp(icon:getPositionX(), 5), getlocal("ac_zbbk_lbExploreNum1", {poolInfo[4]}), G_getLS(20,16), {anchorCcp=ccp(0.5,0)})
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

-- 获取公共宝库中某个种类的所有宝库信息
function acZbbkPoolListSD:filterDataByTreasureID(treasureId)
	local retTb = {}
	for k, v in pairs(self.allPool) do
		if v[3] == treasureId then
			table.insert(retTb, v)
		end
	end
	return retTb
end

-- 我的宝库
function acZbbkPoolListSD:initTab2Layer()
	local parentLayer = self.layerTb[2]
	-- 一行描述
	local getP = acZbbkVoApi:getShopPropInfo()
	local getNum = acZbbkVoApi:getAcCfg("giftcard")
	local descStr = getlocal("ac_zbbk_lbExploreGet", {getP.name, getNum})
	local topDescLb = G_addWrapLb(parentLayer, ccp(self.layerWidth/2, self.layerHeight), descStr, G_getLS(20,18), self.layerWidth-20, {anchorCcp=ccp(0.5, 1),lbType="center", childNum=1})
	local tvY = 20
	local tvH = topDescLb:getPositionY()-G_getH(topDescLb)-10-tvY

	-- -- 防止点穿
    -- local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    -- local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})

	-- 没数据的提示
	local noDataLb1 = G_addLb(parentLayer, ccp(G_getW(parentLayer)/2, tvY + tvH/2), getlocal("ac_zbbk_lbNoPool"), G_getLS(22,18), {anchorCcp=ccp(0.5, 0)})
	local noDataLb2 = G_addWrapLb(parentLayer, ccp(noDataLb1:getPositionX(), noDataLb1:getPositionY()-5), getlocal("ac_zbbk_lbNoPool2"..self.verStr), G_getLS(20,18), self.layerWidth-20, {anchorCcp=ccp(0.5, 1),lbType="center", childNum=1, fColor=G_subTitleColor})
	if #self.selfPool > 0 then
		noDataLb1:setVisible(false)
		noDataLb2:setVisible(false)
	end

	-- tv2
    local function callBack(...)
        return self:eventHandler2(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv2=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.layerWidth, tvH),nil)
    self.tv2:setPosition(ccp(0, tvY))
    self.tv2:setMaxDisToBottomOrTop(5)
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
	parentLayer:addChild(self.tv2,1)

end

function acZbbkPoolListSD:eventHandler2(handler,fn,idx,cel)
	local cellH = 145
	local eachGet = acZbbkVoApi:getAcCfg("giftcard")
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.selfPool)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.layerWidth, cellH)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

		local poolIdx = idx+1
		local poolData = self.selfPool[poolIdx]
		local treasureId = poolData[3]
		local poolCfg = acZbbkVoApi:getTreasureCfg(treasureId)
		local shopProp = acZbbkVoApi:getShopPropInfo()

		-- 背景
		local cellBg = G_addScale9Sp(cell, ccp(self.layerWidth/2, cellH), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.layerWidth-10,cellH-5), {anchorCcp=ccp(0.5,1), childNum=0})

		-- 奖励图标
		local iconW = 80
		local award = FormatItem(poolCfg.superR)[1]
		local icon, iconScale = G_getItemIcon(award, iconW, true, self.layerNum)
		icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
		icon:setAnchorPoint(ccp(0, 1))
		icon:setPosition(ccp(10, G_getH(cellBg)-10))
		cellBg:addChild(icon, 1)

		if award.type == "p" then
			G_showPropDetail2(award.key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
		end
		
		-- local numLabel = GetTTFLabel("x"..FormatNumber(award.num), 20/iconScale)
		-- numLabel:setAnchorPoint(ccp(1, 0))
		-- numLabel:setPosition(icon:getPositionX()+iconW-5, icon:getPositionY()-iconW+5)
		-- cellBg:addChild(numLabel, 2)

		local lbX = icon:getPositionX()+iconW+15
		-- 累计探索次数
		local drawNum = G_addWrapLb(cellBg, ccp(lbX, G_getH(cellBg)-20), getlocal("ac_zbbk_lbExploreNum", {poolData[4]}), G_getLS(20,18), G_getW(cellBg)-lbX-60, {anchorCcp=ccp(0, 1),lbType="left", childNum=1})

		-- 累计收益
		local curGetTime = acZbbkVoApi:getShopItemGetTime(poolData[1])
		local getNumLb = G_addLb(cellBg, ccp(lbX, drawNum:getPositionY()-G_getH(drawNum)-5), getlocal("ac_zbbk_lbTotalget"), G_getLS(20,18), {anchorCcp=ccp(0, 1)})

		local iconSize = 40
		local iconY = getNumLb:getPositionY()-G_getH(getNumLb)/2
		local itemIcon = G_getItemIcon(shopProp, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
		itemIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
		itemIcon:setAnchorPoint(ccp(0, 0.5))
		itemIcon:setPosition(ccp(getNumLb:getPositionX()+G_getW(getNumLb), iconY))
		cellBg:addChild(itemIcon, 1)
	
		local itemNumLb = G_addLb(cellBg, ccp(itemIcon:getPositionX()+iconSize+10, iconY), "x"..FormatNumber(eachGet*curGetTime), 20, {anchorCcp=ccp(0, 0.5), childNum=1})

		-- 还可以获得的礼券数量
		local iconSize1 = 40
		local leftGetTime = math.max(0, poolData[4]-curGetTime)
		local numBg = G_addSp(cellBg, ccp(icon:getPositionX()+10, 10), "newUI_bkg14.png", {anchorCcp=ccp(0, 0), childNum=1})
		local itemIcon1 = G_getItemIcon(shopProp, iconSize1, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
		itemIcon1:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
		itemIcon1:setAnchorPoint(ccp(0.5, 0.5))
		itemIcon1:setPosition(ccp(0, G_getH(numBg)/2))
		numBg:addChild(itemIcon1, 1)
	
		local itemNumLb1 = G_addLb(numBg, ccp(itemIcon1:getPositionX()+iconSize1/2+10, G_getH(numBg)/2), "x"..FormatNumber(leftGetTime*eachGet), 18, {anchorCcp=ccp(0, 0.5), childNum=3})
		-- 按钮部分
		local function btnHandler(tag, obj)
			if G_checkClickEnable()==false then
				do
					return
				end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			PlayEffect(audioCfg.mouseClick)

			if tag == 1 then -- 领剩余收益
				local function getCallBack()
					if self.callFunc then
						self.callFunc()
					end

					if self.tv2 and tolua.cast(self.tv2, "LuaCCTableView") then
						local recordPoint = self.tv2:getRecordPoint()
						self.tv2:reloadData()
						self.tv2:recoverToRecordPoint(recordPoint)
					end
				end
				acZbbkVoApi:getShopReward(poolData[1], getCallBack, leftGetNum)
			elseif tag == 2 then -- 探索
				local function sureFunc()
					if self.callFunc then
						self.callFunc(poolData)
					end
					self:close()
				end

				-- 确认弹板
				acZbbkVoApi:showRewardPreSD(self.layerNum+1, poolCfg.treasureID, sureFunc, false, poolData)
			elseif tag == 3 then -- 分享
				local hasAlliance=allianceVoApi:isHasAlliance()
				if hasAlliance==false then
					local sender=playerVoApi:getUid()
					local senderName=playerVoApi:getPlayerName()
					base.lastSendTime=base.serverTime
					local message=getlocal("ac_zbbk_lbMessage")
					local params=playerVoApi:getPlayerDataForChatMsg(1,2,message)
					params["zbbkShareData"]={treasureInfo=poolData, uid=playerVoApi:getUid(), showPic=award.pic}
		
					chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),28)
				else
					local function sendReportHandle(tag,object)
						base.lastSendTime=base.serverTime
						local channelType=tag or 1
						local sender=playerVoApi:getUid()
						local senderName=playerVoApi:getPlayerName()
						local message=getlocal("ac_zbbk_lbMessage")
						local params=playerVoApi:getPlayerDataForChatMsg(channelType,2,message)
						params["zbbkShareData"]={treasureInfo=poolData, uid=playerVoApi:getUid(), showPic=award.pic}

						local aid=playerVoApi:getPlayerAid()
						if channelType==1 then
							chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
						elseif aid then
							chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
						end
						smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),28)
					end
					require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
					allianceSmallDialog:selectChannelDialog("PanelHeaderPopup.png",CCSizeMake(450,350),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,sendReportHandle)
				end
			end
		end
		-- 领奖按钮
		local rBtn = G_addBtn(numBg, self.layerNum, ccp(G_getW(numBg)+15, G_getH(numBg)/2), "", "newUI_box.png", "newUI_box.png", btnHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4, tag=1})
		local curGetTime = acZbbkVoApi:getShopItemGetTime(poolData[1])
		local drawTime = poolData[4]
		if drawTime <= curGetTime then
			rBtn:setEnabled(false)
		else
			local time = 0.1
            local rotate1=CCRotateTo:create(time, 30)
            local rotate2=CCRotateTo:create(time, -30)
            local rotate3=CCRotateTo:create(time, 20)
            local rotate4=CCRotateTo:create(time, -20)
            local rotate5=CCRotateTo:create(time, 0)
            local delay=CCDelayTime:create(1)
            local acArr=CCArray:create()
            acArr:addObject(rotate1)
            acArr:addObject(rotate2)
            acArr:addObject(rotate3)
            acArr:addObject(rotate4)
            acArr:addObject(rotate5)
            acArr:addObject(delay)
            local seq=CCSequence:create(acArr)
            local repeatForever=CCRepeatForever:create(seq)
            rBtn:runAction(repeatForever)
		end
		-- 探索按钮
		local closeFlag = false
		if poolData and poolData[6] == 1 then -- 关闭了的
			closeFlag = true
		end
		local btnStr = getlocal("ac_zbbk_btnSwitchPool")
		if closeFlag == true then
			btnStr = getlocal("building_auto_upgrade_off")
		end
		local btnExplore = G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg)-10, 10), btnStr, "newUI_btn5.png", "newUI_btn5.png", btnHandler, {anchorCcp=ccp(1, 0), childNum=3, touchNum=4, tag=2})
		btnExplore:setEnabled(closeFlag == false)
		-- 分享按钮
		if closeFlag == false then
			local btShare = G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg)-15, G_getH(cellBg)-10), "", "ac_zbbk_btnShare.png", "ac_zbbk_btnShare.png", btnHandler, {anchorCcp=ccp(1, 1), childNum=3, touchNum=4, tag=3})
			btShare:setScale(45/G_getW(btShare))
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

function acZbbkPoolListSD:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
	for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            -- local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            -- if tabBtnLabel then
                
            --     tabBtnLabel:setColor(ccc3(205, 253, 255))
            -- end
        else
            v:setEnabled(true)
            -- local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            -- if tabBtnLabel then
            --     tabBtnLabel:setColor(ccc3(205, 253, 255))
            -- end
        end
    end
    self:switchTab(idx)
end

function acZbbkPoolListSD:switchTab(tabIdx)
    if tabIdx==nil then
        tabIdx=1
    end
    for i=1,self.allTabNum do
        if(i==tabIdx)then
            if(self.layerTb[i]~=nil)then
                self.layerTb[i]:setPosition(ccp(0, 0))
                self.layerTb[i]:setVisible(true)
            end
        else
            if(self.layerTb[i]~=nil)then
                self.layerTb[i]:setPosition(ccp(999333,0))
                self.layerTb[i]:setVisible(false)
            end
        end
    end
end


function acZbbkPoolListSD:dispose()
	if self.closeCallBack then
		self.closeCallBack()
	end
	
    self.layerNum = nil
    for k=1,self.allTabNum do
        if self.layerTb[k]~=nil then
            self.layerTb[k] = nil
        end
    end

    self.allTabs = nil
    self.allTabNum = nil
    self.layerTb = nil
    self.selectedTabIndex = nil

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
