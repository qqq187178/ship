-- 狗牌收集选择奖励类型的弹板
acGpsjSelectDialog=smallDialog:new()

function acGpsjSelectDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.tabIndex = 1
	self.selectItemIndex=1
	self.tabTb={}
	return nc
end

function acGpsjSelectDialog:init(layerNum,groupIndex,confirmCallback)
	local strHeight2 = G_getLS(40,25)
	local fontSize = G_getLS(20, 16)
	self.layerNum = layerNum
	self.groupIndex = groupIndex

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134, 100, 2, 1),function()end)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(540, 590)
	self.bgLayer:setContentSize(self.bgSize)
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

    self.itemWidth = 120

    local titleLb=GetTTFLabelWrap(getlocal("ac_gpsj_lb1"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setColor(G_subTitleColor)
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
	dialogBg:addChild(titleLb,2)

	
    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
	dialogBg:addChild(closeBtn)
	
	local acVo = acGpsjVoApi:getAcVo()
	local dataCfg = acGpsjVoApi:getScoreCfg(self.groupIndex)
	local rewardShowList = dataCfg.rewardShowList[self.groupIndex]
	local totalTabCount = #rewardShowList -- 总的页签数
	local btnW=101
	local midW=20
	local sx=G_getCenterSx(self.bgSize.width, btnW, totalTabCount, midW)

	--确定
	local function sureHandler()
        if G_checkClickEnable()==false then
			do
				return
			end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		if confirmCallback then
			self.selectItemIndex = rewardShowList[self.tabIndex].rewardType
			confirmCallback(self.selectItemIndex, self.tabIndex)
		end
        self:close()
    end
	local str = getlocal("ac_xwtb_lb4") 
	local hasChoosed = acGpsjVoApi:checkHasChoosed(self.groupIndex) -- 当选是否已经选择奖励类型
	if hasChoosed == true then
		str = getlocal("choosed")
	end
    local sureItem=GetButtonItem("ac_common_btn15.png","ac_common_btn16.png","ac_common_btn16.png",sureHandler,2,str,G_getLS(20, 18))
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(dialogBg:getContentSize().width*0.5, 65))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-9);
	dialogBg:addChild(sureMenu)
	if hasChoosed and acGpsjVoApi:canChangeType(self.groupIndex) == false then
		sureItem:setEnabled(false)
	end

	-- 一行描述
	G_addWrapLb(dialogBg, ccp(dialogBg:getContentSize().width/2, 100), getlocal("ac_gpsj_lb7"), G_getLS(22, 18), dialogBg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 0), lbType="center", fColor=G_subTitleColor})
	-- tab按钮
	local btnHeight = 110
	local btnPosY = titleLb:getPositionY() - G_getH(titleLb)/2 - 10 - btnHeight/2
	for i=1, totalTabCount do -- 总的奖励type数
		local rewardType = rewardShowList[i].rewardType -- 哪种类型
		local opacity1=self.tabIndex==i and 0 or 255
		local opacity2=self.tabIndex==i and 255 or 0
		local function clkTabFun(a,b,tag)
			if tag==self.tabIndex then
				do return end
			end
			self.tabTb[self.tabIndex][1]:setOpacity(255)
			self.tabTb[self.tabIndex][2]:setOpacity(0)

			self.tabIndex=tag
			
			self.tabTb[self.tabIndex][1]:setOpacity(0)
			self.tabTb[self.tabIndex][2]:setOpacity(255)

			self:updateUI()
		end

		local btnX=sx + (i-1)*(btnW + midW)

		local picStr1 = "ac_gpsj_rewardType_down_"..rewardType..".png"
		local picStr2 = "ac_gpsj_rewardType_"..rewardType..".png"

		local btn1=G_addSp(self.bgLayer, ccp(btnX, btnPosY), picStr1, {layerNum=self.layerNum+1, touchNum=6, callFun=clkTabFun, anchorCcp=ccp(0.5, 0.5), tag=i, opacity=opacity1})
		local btn2=G_addSp(self.bgLayer, ccp(btnX, btnPosY), picStr2, {layerNum=self.layerNum+1, touchNum=6, callFun=clkTabFun, anchorCcp=ccp(0.5, 0.5), tag=i, opacity=opacity2})
		table.insert(self.tabTb, {btn1, btn2})

	end

	local blackBgPosY = 140
    -- 底下的黑背景
    local blackBgHeight = btnPosY - btnHeight/2 - blackBgPosY
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2), function()end)
    blackBg:setContentSize(CCSize(self.bgSize.width-4,blackBgHeight))
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setPosition(self.bgSize.width/2,blackBgPosY)
    self.bgLayer:addChild(blackBg,1)
	
	-- tableview
	self.tvH = blackBgHeight - 10
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.bgSize.width-20, self.tvH),nil)
    self.tv:setPosition(ccp(0, blackBgPosY + 5))
    self.tv:setMaxDisToBottomOrTop(5)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-5)
	self.bgLayer:addChild(self.tv,1)
	
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	local function nilFunc()
	end

	local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	topBg:setTouchPriority(-(layerNum-1)*20-8)
	local rect=CCSizeMake(640,320)
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setAnchorPoint(ccp(0,0))
	topBg:setPosition(ccp(0,self.bgLayer:getContentSize().height))
	dialogBg:addChild(topBg)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	bottomBg:setTouchPriority(-(self.layerNum-1)*20-8)
	local rect=CCSizeMake(640,320)
	bottomBg:setContentSize(rect)
	bottomBg:setOpacity(0)
	bottomBg:setAnchorPoint(ccp(0,0))
	bottomBg:setPosition(ccp(0,-200))
	dialogBg:addChild(bottomBg)

	self:show()

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function acGpsjSelectDialog:eventHandler(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
    
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.bgLayer:getContentSize().width,self.tvH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
		cell:autorelease()
		
		local cellHeight = self.tvH

		local dataCfg = acGpsjVoApi:getScoreCfg(self.groupIndex)
		local cellData = dataCfg.rewardShowList[self.groupIndex][self.tabIndex] -- 奖励配置数据
		local bgStr = "ac_gpsj_selectItemBg.png"
		local itemW=80
		local midW=20
		-- 基本奖励

		local freeReward = FormatItem(cellData.freeReward, true)
		-- 背景
		local freeBg = G_addSp(cell, ccp(self.bgSize.width/2, cellHeight), bgStr, {anchorCcp=ccp(0.5, 1)})
		local itemPosY = G_getH(freeBg)/2 - 20
		-- 标题
		G_addLb(freeBg, ccp(G_getW(freeBg)*0.5, G_getH(freeBg) - 5), getlocal("alienWeapon_explore_boss_detail_reward"), G_getLS(22, 18), {anchorCcp=ccp(0.5, 1)})
		local sx1=G_getCenterSx(G_getW(freeBg), itemW, #freeReward, midW)
		for k1, v1 in pairs(freeReward) do
			local icon,iconScale = G_getItemIcon(v1,itemW,true,self.layerNum)
			icon:setTouchPriority(-(self.layerNum-1)*20-2)
			icon:setAnchorPoint(ccp(0.5, 0.5))
			icon:setPosition(sx1 + (k1 - 1) * (itemW + 20), itemPosY)
			if v1.type=="p" then
				G_showPropDetail2(v1.key,icon,nil,nil,self.layerNum,nil,0)
			end
			freeBg:addChild(icon, 1)
			
			local numLb=GetTTFLabel("x"..FormatNumber(v1.num),25)
			numLb:setAnchorPoint(ccp(1,0))
			numLb:setPosition(icon:getContentSize().width-5,5)
			icon:addChild(numLb, 1)
		end

		-- 额外奖励
		local chargeReward = FormatItem(cellData.chargeReward, true)
		-- 背景
		local chargeBg = G_addSp(cell, ccp(self.bgSize.width/2, freeBg:getPositionY() - G_getH(freeBg) - 10), bgStr, {anchorCcp=ccp(0.5, 1)})
		G_addLb(chargeBg, ccp(freeBg:getContentSize().width*0.5, G_getH(freeBg) - 5), getlocal("ac_bsmz_otherAward"), G_getLS(22, 18), {anchorCcp=ccp(0.5, 1)})
		local sx2=G_getCenterSx(G_getW(chargeBg), itemW, #chargeReward, midW)
		for k2, v2 in pairs(chargeReward) do
			local icon,iconScale = G_getItemIcon(v2,itemW,true,self.layerNum)
			icon:setTouchPriority(-(self.layerNum-1)*20-2)
			icon:setAnchorPoint(ccp(0.5, 0.5))
			icon:setPosition(sx2 + (k2 - 1) * (itemW + 20), itemPosY)
			if v2.type=="p" then
				G_showPropDetail2(v2.key,icon,nil,nil,self.layerNum,nil,0)
			end
			chargeBg:addChild(icon, 1)
			
			local numLb=GetTTFLabel("x"..FormatNumber(v2.num),25)
			numLb:setAnchorPoint(ccp(1,0))
			numLb:setPosition(icon:getContentSize().width-5,5)
			icon:addChild(numLb, 1)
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

function acGpsjSelectDialog:updateUI()
	if self ~= nil and self.tv ~= nil then
		local recordPoint=self.tv:getRecordPoint()
		self.tv:reloadData()
		self.tv:recoverToRecordPoint(recordPoint)
	end
end

function acGpsjSelectDialog:dispose()
	self.layerNum = nil
    self.itemWidth = nil
	self.tabIndex = nil
	self.selectItemIndex = nil
	self.bgSize = nil
	self.tvH = nil
	self.tv = nil
	self.tabTb={}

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