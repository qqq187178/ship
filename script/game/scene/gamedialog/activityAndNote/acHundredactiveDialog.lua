acHundredactiveDialog = commonDialog:new()

function acHundredactiveDialog:new()
	local  nc = {}
	setmetatable(nc,self)
	self.__index=self
	self.localHeight = nil
	return nc
end

--初始化对话框面板
function acHundredactiveDialog:initTableView()
	self.localHeight = 250
	local function tmpFunc()
	end
	-- localHeight=self.bgLayer:getContentSize().height*0.25-30
	self.panelLineBg:setVisible(false)
	self.panelLineBg=LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscTitleBg.png",CCRect(32, 32, 1, 1),tmpFunc)
	self.bgLayer:addChild(self.panelLineBg)
	self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 380))
	self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
	self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 20))
	self.panelLineBg:setOpacity(180)
    
	local topBg =LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscTitleBg.png",CCRect(32, 32, 1, 1),tmpFunc)
	self.bgLayer:addChild(topBg)
	topBg:setAnchorPoint(ccp(0.5, 1))
	topBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, 270))
	topBg:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-90))
	topBg:setOpacity(180)
	local function callBack( ... )
		return self:eventHandler(...)
	end
	local hd = LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,G_VisibleSizeHeight - 400),nil)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
	self.tv:setAnchorPoint(ccp(0,0))
	self.tv:setPosition(ccp(10,30))
	self.bgLayer:addChild(self.tv)
	self.tv:setMaxDisToBottomOrTop(120)

    local addIcon = CCSprite:createWithSpriteFrameName("NewCharacter02.png")
    addIcon:setAnchorPoint(ccp(0,0))
    addIcon:setPosition(ccp(-20,20 + self.panelLineBg:getContentSize().height))
    self.bgLayer:addChild(addIcon)

	local actTime=GetTTFLabel(getlocal("activity_timeLabel"),30)
	actTime:setPosition(ccp(self.bgLayer:getContentSize().width*0.5+50,self.bgLayer:getContentSize().height-110))
	actTime:setColor(G_ColorYellowPro)
	self.bgLayer:addChild(actTime,5)

	local acVo =acHundredactiveVoApi:getAcVo()
	if acVo ~=nil then
		local timeStr = activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
		local timeLabel=GetTTFLabel(timeStr,26)
		timeLabel:setPosition(ccp(self.bgLayer:getContentSize().width*0.5+50,self.bgLayer:getContentSize().height-145))
		self.bgLayer:addChild(timeLabel,5)
	end
	local tabelLb 
	local gameName = ""
	  if type(platFormCfg.gameName)=="table" then
	    gameName=platFormCfg.gameName[G_getCurChoseLanguage()]
	  else
	    gameName=platFormCfg.gameName
	  end
	local headerLabel =getlocal("activity_hundredactive_headerLabel",{gameName})
	tabelLb = G_LabelTableView(CCSizeMake(440,180),headerLabel,26,kCCTextAlignmentLeft)
	tabelLb:setPosition(ccp(190,self.bgLayer:getContentSize().height-350))
	tabelLb:setAnchorPoint(ccp(0,0))
	tabelLb:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
	tabelLb:setMaxDisToBottomOrTop(70)
	self.bgLayer:addChild(tabelLb,5)
end

function acHundredactiveDialog:eventHandler( handler,fn,idx,cel )
	if fn=="numberOfCellsInTableView" then
		local cfg = acHundredactiveVoApi:getRewardCfg()
		if cfg then
			return SizeOfTable(cfg)
		end
		return 0
	elseif fn =="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-15,self.localHeight +10)
		return tmpSize
	elseif fn =="tableCellAtIndex" then
		local  cell = CCTableViewCell:new()
		cell:autorelease()
		-- cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-15,localHeight))
        
        --背景
		local function cellClick( hd,fn,idx )
		end
		-- local headerSpri = LuaCCScale9Sprite:createWithSpriteFrameName("letterBgWrite.png",CCRect(20,20,10,10),cellClick)
		local headerSpri = LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscItemBg.png",CCRect(40, 80, 1, 1),cellClick)
		headerSpri:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40,self.localHeight-50))
		headerSpri:setAnchorPoint(ccp(0,0))
		headerSpri:setPosition(ccp(10,10))
		cell:addChild(headerSpri)
        
        --标题背景
        local titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("hundredactiveTitleBg.png",CCRect(20,20,2,2),cellClick)
		-- local titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("RechargeBgSelect.png",CCRect(20,20,10,10),cellClick)
		titleBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40,48))
		titleBg:setAnchorPoint(ccp(0,1))
		titleBg:setPosition(ccp(0,self.localHeight))
		headerSpri:addChild(titleBg,1)

        local currentValue =acHundredactiveVoApi:getCurrentValue()
		local  getNum = acHundredactiveVoApi:getBuyNumByIndex(idx+1)

		local itemCfg = acHundredactiveVoApi:getRewardCfgByIndex(idx + 1)
		if itemCfg then
			local reward = FormatItem(itemCfg.r)--奖励
			local showReward = reward[1]
			local maxNum = itemCfg.buyCnt--购买上限
			local needRes = itemCfg.needRes--资源解锁总量G
			local price = itemCfg.price--现价
			local originalPrice = itemCfg.nprice--原价
			local discount =itemCfg.dis * 100 --打折

			local buyNum= maxNum - getNum
			if buyNum < 0 then
				buyNum = 0
			end

			local percent = currentValue/needRes

			AddProgramTimer(titleBg,ccp(titleBg:getContentSize().width/2,titleBg:getContentSize().height/2),24,25,"","hundredactiveBarBg.png","hundredactiveBar.png",26,1,1)
			local resourcesSprite = titleBg:getChildByTag(24)
			resourcesSprite=tolua.cast(resourcesSprite,"CCProgressTimer")
			resourcesSprite:setPercentage(percent*100)
			-- local resourcesLabel = tolua.cast(resourcesSprite:getChildByTag(25),"CCLabelTTF")

			local unlockLabel = GetTTFLabel(getlocal("activity_hundredactive_need",{idx+1, FormatNumber(needRes)}),22)
            unlockLabel:setAnchorPoint(ccp(0,0.5))
            unlockLabel:setPosition(20,24)
            titleBg:addChild(unlockLabel,3)

            local currentLabel = GetTTFLabel(getlocal("activity_hundredactive_current",{FormatNumber(currentValue)}),22)--tip_currentRank
            currentLabel:setAnchorPoint(ccp(1,0.5))
            currentLabel:setPosition(titleBg:getContentSize().width - 20, 24)
            titleBg:addChild(currentLabel,4)


			local icon=G_getItemIcon(showReward,100, true, self.layerNum)
			icon:setPosition(60,self.localHeight - 110)
			icon:setTouchPriority(-(self.layerNum-1)*20-4)
			headerSpri:addChild(icon)

			local originalPriceX = 120

			local nameLb = GetTTFLabelWrap(showReward.name,28,CCSizeMake(330,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setPosition(originalPriceX, self.localHeight - 72)
			headerSpri:addChild(nameLb)

            local buyNumLb = GetTTFLabelWrap(getlocal("activity_hundredactive_buy",{buyNum}),28,CCSizeMake(330,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            buyNumLb:setAnchorPoint(ccp(0,1))
            buyNumLb:setPosition(originalPriceX, self.localHeight - 100)
			headerSpri:addChild(buyNumLb)
			buyNumLb:setColor(G_ColorYellowPro)
			


            --原价
            local jiange = 5
            local originalPriceY = 70
			local originalPriceTitleLb = GetTTFLabel(getlocal("activity_grabRed_listPrice")..originalPrice, 25)
		    originalPriceTitleLb:setAnchorPoint(ccp(0,0.5))
		    originalPriceTitleLb:setPosition(ccp(originalPriceX,originalPriceY))
		    headerSpri:addChild(originalPriceTitleLb)
		    originalPriceTitleLb:setColor(G_ColorRed)

		    local line = CCSprite:createWithSpriteFrameName("redline.jpg")
			line:setAnchorPoint(ccp(0,0.5))
			line:setScaleX((originalPriceTitleLb:getContentSize().width+10)/line:getContentSize().width)
			line:setPosition(ccp(originalPriceX-5,originalPriceY))
			headerSpri:addChild(line)
		    
		    local originalPriceGoldIconX = originalPriceX + originalPriceTitleLb:getContentSize().width + jiange
		    local originalPriceGoldIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
		    originalPriceGoldIcon:setAnchorPoint(ccp(0,0.5))
		    originalPriceGoldIcon:setPosition(originalPriceGoldIconX,originalPriceY)
		    headerSpri:addChild(originalPriceGoldIcon)

            --现价
            local priceX = originalPriceX
            local priceY = 40
			local priceTitleLb = GetTTFLabel(getlocal("activity_grabRed_price")..price, 25)
		    priceTitleLb:setAnchorPoint(ccp(0,0.5))
		    priceTitleLb:setPosition(ccp(priceX,priceY))
		    headerSpri:addChild(priceTitleLb)
		    priceTitleLb:setColor(ccc3(0,255,18))
		    
		    local priceGoldIconX = priceX + priceTitleLb:getContentSize().width + jiange
		    local priceGoldIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
		    priceGoldIcon:setAnchorPoint(ccp(0,0.5))
		    priceGoldIcon:setPosition(priceGoldIconX,priceY)
		    headerSpri:addChild(priceGoldIcon)

            
            local buyX = headerSpri:getContentSize().width-90
            local buyY = 10
		    --购买按钮
			local function  onClick( tag,object )
				if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
	                if G_checkClickEnable()==false then
	                    do
	                        return
	                    end
	                else
	                    base.setWaitTime=G_getCurDeviceMillTime()
	                end
	                PlayEffect(audioCfg.mouseClick)
	                local itemCfg = acHundredactiveVoApi:getRewardCfgByIndex(tag)
					if itemCfg then
		                local needGemsNum = itemCfg.price
		                if needGemsNum>playerVoApi:getGems() then --金币不足
	                        GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),self.layerNum+1,needGemsNum)
	                    else
			                local function callBack( ... )
			                	self:update()
			                end
			                acHundredactiveVoApi:getReward(tag,callBack)
		                end
		            end
	             end
			end
	        local clickItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClick,idx+1,getlocal("buy"),25)
			clickItem:setAnchorPoint(ccp(0.5,0))
			local clickItemBtn=CCMenu:createWithItem(clickItem)
			clickItemBtn:setPosition(ccp(buyX,buyY))
			clickItemBtn:setTouchPriority(-(self.layerNum-1)*20-3)
			headerSpri:addChild(clickItemBtn)
			if currentValue < needRes or buyNum == 0 then
				clickItem:setEnabled(false)
			end

			local discountBg = CCSprite:createWithSpriteFrameName("percentBg.png")
			discountBg:setAnchorPoint(ccp(0.5, 0))
			discountBg:setPosition(buyX, buyY + clickItem:getContentSize().height)
			headerSpri:addChild(discountBg)

			local discountIcon = CCSprite:createWithSpriteFrameName("percentIcon.png")
			discountIcon:setAnchorPoint(ccp(0,0.5))
			discountIcon:setPosition(discountBg:getContentSize().width - 35, discountBg:getContentSize().height/2 + 20)
			discountBg:addChild(discountIcon)

			local discountValue = GetBMLabel(discount,G_GoldFontSrc2)
			discountValue:setScale(0.78)
			discountValue:setAnchorPoint(ccp(0.5,0.5))
			discountValue:setPosition(discountBg:getContentSize().width - 32 - discountValue:getContentSize().width * 0.8 * 0.5, discountBg:getContentSize().height/2 + 16 )
			discountBg:addChild(discountValue)

			local offIcon = CCSprite:createWithSpriteFrameName("speedupDiscOff.png")
			offIcon:setAnchorPoint(ccp(0.5,0.5))
			offIcon:setScale(0.7)
			offIcon:setPosition(discountBg:getContentSize().width/2, discountBg:getContentSize().height/2 - 20)
			discountBg:addChild(offIcon)

			if currentValue < needRes then
				local mask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
				mask:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40,self.localHeight-50))
				mask:setOpacity(170)
				mask:setAnchorPoint(ccp(0,0.5))
				mask:setPosition(ccp(10,10+(self.localHeight-50)/2))
				cell:addChild(mask,2)
				mask:setTouchPriority(-(self.layerNum-1)*20-4)
				-- mask:setIsSallow(false) -- 点击事件透下去
				local unlockDesc=GetTTFLabelWrap(getlocal("activity_hundredactive_lock"),48,CCSizeMake(self.bgLayer:getContentSize().width-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				unlockDesc:setColor(G_ColorRed)
				unlockDesc:setPosition(getCenterPoint(mask))
				mask:addChild(unlockDesc)
			else
				currentLabel:setString(getlocal("activity_hundredactive_unlock"))
				currentLabel:setPosition(titleBg:getContentSize().width - 50, 24)
				currentLabel:setColor(ccc3(0,255,18))
				unlockLabel:setColor(ccc3(0,255,18))
				local enoughtIcon=CCSprite:createWithSpriteFrameName("IconCheck.png")
		        enoughtIcon:setAnchorPoint(ccp(0.5,0.5))
		        enoughtIcon:setScale(0.8)
		        enoughtIcon:setPosition(ccp(titleBg:getContentSize().width-25,26))
		        titleBg:addChild(enoughtIcon,5)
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

function acHundredactiveDialog:update()
	local acVo = acHundredactiveVoApi:getAcVo()
	if acVo ~= nil then
	    if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
	      if self ~= nil then
	        self:close()
	      end
	    elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
	      local recordPoint = self.tv:getRecordPoint()
	      self.tv:reloadData()
	      self.tv:recoverToRecordPoint(recordPoint)
	    end
	end
end

function acHundredactiveDialog:dispose()
	self.localHeight = nil
	self.tv = nil
	self = nil
end