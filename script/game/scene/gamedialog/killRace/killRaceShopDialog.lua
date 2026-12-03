-- 夺海奇兵 商店
killRaceShopDialog=commonDialog:new()

function killRaceShopDialog:new(parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.itemTv = nil
    nc.allShopData = nil
    nc.shopDataIdx = 1 -- 默认显示第一个
    nc.shopData = nil -- 所有数据，里面包含所有商品
    nc.shopNum = 0 -- 当前显示商品数量
    nc.priceLb = nil -- 我的k币数量
    nc.parent = parent
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/reportandchatimage.plist")
    return nc
end

function killRaceShopDialog:resetTab()
	local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setScaleX(0.85)
        tabBtnItem:setScaleY(1.15)
        tabBtnItem:setPosition(tabBtnItem:getContentSize().width*0.85/2+23+(2+tabBtnItem:getContentSize().width)*0.85*index,self.bgSize.height-tabBtnItem:getContentSize().height/2-86)
		if index==self.selectedTabIndex then
		 	tabBtnItem:setEnabled(false)
		end
		local lb = tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
		if lb then
			lb:setScaleX(1/0.85)
			lb:setScaleY(1/1.15)
		end
		index=index+1
    end
    self:tabClick(0)

    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,self.panelLineBg:getContentSize().height+25))
    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,28))
    self.topforbidSp:setPosition(ccp(-9999,-9999))
    self.bottomforbidSp:setPosition(ccp(-9999,-9999))
end

function killRaceShopDialog:initShopData()

	if self.allShopData==nil then
		-- 初始化全部商品
		self.allShopData = {}
		-- 遍历商店配置
		for k,v in pairs(killRaceCfgVer.raceShop) do
			self.allShopData[k] = {}
			local length = SizeOfTable(v)
			-- 找商品
			for idx=1,length,1 do
				local cfg = v["i"..idx]
				if cfg then
					local vo = {}
					vo.key = "i"..idx
					vo.queue = cfg[1]
					vo.price = cfg[2]
					vo.num = cfg[3]
					vo.reward = FormatItem(cfg[4])
					if vo.reward and vo.reward[1] then
						vo.reward = vo.reward[1]
					end
					table.insert(self.allShopData[k],vo)
				end
			end
		end
	end
	-- 刷新当前显示的商品
	self.shopData = self.allShopData[self.shopDataIdx]
	-- 商品数量
	if self.shopData then
		self.shopNum = SizeOfTable(self.shopData)
	end
end

-- 刷新商品信息
function killRaceShopDialog:refreshShopTab(refreshData)

	if refreshData==true then
		self:initShopData()
	end

	if self.itemTv==nil then

		local bottomBgSp = CCSprite:createWithSpriteFrameName("newRankItemBg.png")
		bottomBgSp:setAnchorPoint(ccp(0.5,0))
		bottomBgSp:setPosition(ccp(G_VisibleSizeWidth/2,30))
		bottomBgSp:setScaleX(1.02)
		self.bgLayer:addChild(bottomBgSp)

		local fontSize = 25
		if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
			fontSize = 22
		end
		local promptLb = GetTTFLabelWrap(getlocal("killRace_shop_bottom_prompt"),G_t15,CCSizeMake(bottomBgSp:getContentSize().width-160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		promptLb:setAnchorPoint(ccp(0.5,0.5))
		promptLb:setPosition(ccp(bottomBgSp:getContentSize().width/2-90,bottomBgSp:getContentSize().height/2))
		bottomBgSp:addChild(promptLb) 

		-- k币图标
		local btnCoinSp = CCSprite:createWithSpriteFrameName("killRace_k_coin.png")
		btnCoinSp:setAnchorPoint(ccp(1,0.5))
		btnCoinSp:setPosition(ccp(bottomBgSp:getContentSize().width-80,bottomBgSp:getContentSize().height/2))
		btnCoinSp:setScale((bottomBgSp:getContentSize().height-10)/btnCoinSp:getContentSize().height)
		bottomBgSp:addChild(btnCoinSp)

		-- 拥有k币数量
		self.priceLb = GetTTFLabel(FormatNumber(killRaceVoApi:getKCoinNum()),G_t11)
		self.priceLb:setAnchorPoint(ccp(0,0.5))
		self.priceLb:setPosition(ccp(btnCoinSp:getPositionX(),btnCoinSp:getPositionY()))
		bottomBgSp:addChild(self.priceLb)

		local function callBack(...)
	        return self:eventHandler(...)
	    end
	    local hd= LuaEventHandler:createHandler(callBack)
	    local height=0
	    self.itemTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-50,self.panelLineBg:getContentSize().height-55),nil)
	    self.itemTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	    self.itemTv:setPosition(ccp(25,100))
	    self.bgLayer:addChild(self.itemTv)
	    self.itemTv:setMaxDisToBottomOrTop(120)

	    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
	    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	    topForbidSp:setAnchorPoint(ccp(0.5,0))
	    topForbidSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-135))
	    topForbidSp:setTouchPriority(-(self.layerNum-1)*20-3)
	    topForbidSp:setVisible(false)
	    self.bgLayer:addChild(topForbidSp,1)

	    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
	    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	    bottomForbidSp:setAnchorPoint(ccp(0.5,1))
	    bottomForbidSp:setPosition(ccp(G_VisibleSizeWidth/2,self.itemTv:getPositionY()-5))
	    bottomForbidSp:setTouchPriority(-(self.layerNum-1)*20-3)
	    bottomForbidSp:setVisible(false)
	    self.bgLayer:addChild(bottomForbidSp,1)
	else
		-- 刷新剩余k币
		if self.priceLb then
			self.priceLb:setString(FormatNumber(killRaceVoApi:getKCoinNum()))
		end
		local recordPoint = self.itemTv:getRecordPoint()
		self.itemTv:reloadData()
		if refreshData==nil then
			self.itemTv:recoverToRecordPoint(recordPoint)
		end
	end
end

function killRaceShopDialog:initTableView()
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function killRaceShopDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.shopNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth-50,180)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local itemData = self.shopData[idx+1]
        if itemData then
	        local cellWidth,cellHeight = G_VisibleSizeWidth-50,180-4
			local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function()end)
			backSprie:setContentSize(CCSizeMake(cellWidth,cellHeight))
			backSprie:ignoreAnchorPointForPosition(false)
			backSprie:setAnchorPoint(ccp(0,0))
			backSprie:setIsSallow(false)
			backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
			cell:addChild(backSprie,1)

			local iconWidth = 80
			if SizeOfTable(itemData.reward)>0 then
				if itemData.reward.id==4745 then
					iconWidth = 65
				end
				G_dayin(itemData.reward)
				local iconSp,iconScale,iconBgSp = G_getItemIcon(itemData.reward,iconWidth,nil,nil,nil,nil,nil,nil,nil,nil,100)
				iconSp:setAnchorPoint(ccp(0,0.5))
				iconSp:setPosition(ccp(20,cellHeight*1/2+20))
				backSprie:addChild(iconSp)

				if iconBgSp then
					iconBgSp:setScale((80/iconBgSp:getContentSize().height)/iconScale)
				end

				local fontSize = 25
				if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
					fontSize = 22
				end
				local nameLb = GetTTFLabelWrap(itemData.reward.name.."x"..itemData.reward.num,G_t4,CCSizeMake(backSprie:getContentSize().width-iconWidth-30-160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
				nameLb:setAnchorPoint(ccp(0,1))
				nameLb:setPosition(ccp(iconSp:getPositionX()+iconWidth+10,iconSp:getPositionY()+iconWidth/2+15))
				-- nameLb:setColor(G_ColorYellowPro)
				backSprie:addChild(nameLb)

				local descStr = getlocal(itemData.reward.desc)
				if itemData.reward.type=="h" and itemData.reward.eType=="s" then
					local soulKey = itemData.reward.key
					local soulNum = heroListCfg[heroCfg.soul2hero[soulKey]].fusion.soul[soulKey]
					soulNum = tonumber(soulNum)
					descStr = getlocal(itemData.reward.desc,{soulNum,itemData.reward.name})
				end
				local descLb = GetTTFLabelWrap(descStr,G_t6,CCSizeMake(backSprie:getContentSize().width-iconWidth-30-160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
				descLb:setAnchorPoint(ccp(0,1))
				descLb:setPosition(ccp(nameLb:getPositionX(),nameLb:getPositionY()-nameLb:getContentSize().height-10))
				backSprie:addChild(descLb)

				local gradeFlag = true
				local numFlag = true
				local priceFlag = true

				local leftNum = nil
				if itemData.num>0 then
					-- 剩余购买数量 = 限购数量 - 已经购买数量
					leftNum = itemData.num-killRaceVoApi:getShopBuyNum(self.shopDataIdx,itemData.key)
					if leftNum<=0 then
						numFlag = false
					end
				else
					leftNum = getlocal("infinity")
				end
				-- 限购数量
				local buyPermitLb = GetTTFLabelWrap(getlocal("killRace_shop_buy_permit",{leftNum}),G_t11,CCSizeMake(iconWidth+60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
				buyPermitLb:setAnchorPoint(ccp(0,0))
				buyPermitLb:setPosition(ccp(iconSp:getPositionX(),10))
				buyPermitLb:setColor(G_ColorServerLocalBlue)
				backSprie:addChild(buyPermitLb)
				if (killRaceVoApi:getNowGrade()<self.shopDataIdx) or (killRaceVoApi:getNowGrade()==self.shopDataIdx and killRaceVoApi:getNowQueue()<itemData.queue) then
					gradeFlag = false -- 段位限制
				end
				if killRaceVoApi:getKCoinNum()<tonumber(itemData.price) then
					priceFlag = false -- 货币不足
				end
				local function buyHandler()
					if self.itemTv and self.itemTv:getScrollEnable()==true and self.itemTv:getIsScrolled()==false then
						if G_checkClickEnable()==false then
				            do
				                return
				            end
				        else
				            base.setWaitTime=G_getCurDeviceMillTime()
				        end
				        PlayEffect(audioCfg.mouseClick)
					   	if gradeFlag==false then
					   		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_shop_grade_not_tip",{killRaceVoApi:getGradeName(self.shopDataIdx,itemData.queue)}),28)
					   		do return end
					   	end
					   	if numFlag==false then
					   		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_shop_num_not_tip"),28)
					   		do return end
					   	end
					   	if priceFlag==false then
					   		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage2101"),28)
					   		do return end
					   	end
					   	local function buyCallBack()
					   		G_showRewardTip({itemData.reward},true)
					   		G_addPlayerAward(itemData.reward.type,itemData.reward.key,itemData.reward.id,itemData.reward.num)
							self:refreshShopTab()
					   	end
					   	killRaceVoApi:requestShopBuy(buyCallBack,itemData.key,self.shopDataIdx)
					end
				end
				local buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",buyHandler)
				buyItem:setScale(0.8)
				buyItem:setPosition(ccp(cellWidth-80,buyItem:getContentSize().height/2+10))
				if gradeFlag==false or numFlag==false or priceFlag==false then
					buyItem:setEnabled(false)
				end
				local menu = CCMenu:createWithItem(buyItem)
				menu:setPosition(ccp(0,0))
				menu:setTouchPriority(-(self.layerNum-1)*20-2)
				backSprie:addChild(menu)

				-- k币图标
				local btnCoinSp = CCSprite:createWithSpriteFrameName("killRace_k_coin.png")
				btnCoinSp:setAnchorPoint(ccp(1,0.5))
				btnCoinSp:setPosition(ccp(buyItem:getContentSize().width/2-3,buyItem:getContentSize().height/2))
				btnCoinSp:setScale((buyItem:getContentSize().height-20)/btnCoinSp:getContentSize().height)
				buyItem:addChild(btnCoinSp)

				-- 花费数量
				local priceLb = GetTTFLabel(itemData.price,G_t5)
				priceLb:setAnchorPoint(ccp(0,0.5))
				priceLb:setPosition(ccp(btnCoinSp:getPositionX(),btnCoinSp:getPositionY()))
				priceLb:setScale(1/0.8)
				buyItem:addChild(priceLb)
				if priceFlag==false then
					priceLb:setColor(G_ColorRed)
				end

				if itemData.queue and itemData.queue>0 then
					-- -- 限制购买等级
					local buyLevelLb = GetTTFLabelWrap(getlocal("killRace_shop_buy_need_level",{killRaceVoApi:getGradeName(self.shopDataIdx,itemData.queue)}),G_t6,CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
					buyLevelLb:setAnchorPoint(ccp(0.5,0))
					buyLevelLb:setPosition(ccp(buyItem:getPositionX(),cellHeight/2+20))
					backSprie:addChild(buyLevelLb)
					if gradeFlag==false then
						buyLevelLb:setColor(G_ColorRed)
					end
					-- local gradeWidth = 50
					-- local limitGradeIcon = killRaceVoApi:getGradeIcon(self.shopDataIdx,itemData.queue)
					-- limitGradeIcon:setAnchorPoint(ccp(0.5,0.5))
					-- limitGradeIcon:setPosition(ccp(buyItem:getPositionX(),cellHeight/2+10+gradeWidth/2))
					-- limitGradeIcon:setScale(gradeWidth/limitGradeIcon:getContentSize().width)
					-- backSprie:addChild(limitGradeIcon)
				end
				local pid = "p"..itemData.reward.id
				local isShow=propCfg[pid].isShow
	            if isShow and isShow==1 then
	              	local function  showDisplayDialog()
	                  	if self.itemTv and self.itemTv:getScrollEnable()==true and self.itemTv:getIsScrolled()==false then
		                  	if G_checkClickEnable()==false then
		                      	do
		                          	return
		                      	end
		                  	else
		                      	base.setWaitTime=G_getCurDeviceMillTime()
		                  	end
		                  	PlayEffect(audioCfg.mouseClick)

		                  	local sbReward = G_rewardFromPropCfg(pid)
		                  	local titleStr=getlocal(propCfg[pid].name)
		                  	local desStr
		                  	local random = propCfg[pid].isRandom
		                  	if random and random==1 then
		                    	desStr=getlocal("database_des1")
		                  	elseif random and random==0 then
		                    	desStr=getlocal("database_des2")
		                  	else
		                    	desStr=getlocal("database_des3")
		                  	end
		                  	bagVoApi:showPropDisplaySmallDialog(self.layerNum+1,sbReward,titleStr,desStr,{})
	              		end
	              	end
	              	local touchSp=LuaCCSprite:createWithSpriteFrameName("datebaseShow1.png",showDisplayDialog)
					touchSp:setTouchPriority(-(self.layerNum-1)*20-2);
					touchSp:setScale(100/touchSp:getContentSize().width)
					touchSp:setAnchorPoint(ccp(1,0));
					touchSp:setPosition(iconSp:getContentSize().width,0)
					touchSp:setOpacity(0)
					iconSp:addChild(touchSp,2)

					local fangdajinSp=CCSprite:createWithSpriteFrameName("datebaseShow2.png")
					fangdajinSp:setAnchorPoint(ccp(1,0))
					fangdajinSp:setPosition(touchSp:getContentSize().width-5,5)
					touchSp:addChild(fangdajinSp,2)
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

function killRaceShopDialog:tabClick(tabIdx)
	for k,v in pairs(self.allTabs) do
        if v:getTag()==tabIdx then
            v:setEnabled(false)
            self.selectedTabIndex=tabIdx
            self.shopDataIdx = tabIdx+1
            self:refreshShopTab(true)
        else
            v:setEnabled(true)
        end
    end
end

--用户处理特殊需求,没有可以不写此方法
function killRaceShopDialog:doUserHandler()

end

function killRaceShopDialog:tick()

end

function killRaceShopDialog:dispose()
	self.itemTv = nil
    self.allShopData = nil
    self.shopDataIdx = nil -- 默认显示第一个
    self.shopData = nil -- 所有数据，里面包含所有商品
    self.shopNum = nil -- 当前显示商品数量
    self.priceLb = nil -- 我的k币数量
    if self.parent and self.parent.backToMainDialogHandler then
		self.parent:backToMainDialogHandler()
		self.parent = nil
	end
    self = nil

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/reportandchatimage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/reportandchatimage.pvr.ccz")
end
