-- 至臻精选选择奖励的弹板
acZzjx2RewardSelectDialog=smallDialog:new()

function acZzjx2RewardSelectDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acZzjx2RewardSelectDialog:init(layerNum, dialogSize, sid, group, posId, selectItemIndex, confirmCallback)
	self.layerNum = layerNum

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134, 100, 2, 1),function()end)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

	local vo=acZzjx2VoApi:getAcVo()
	local acCfg = vo.acCfg
	local key = acCfg.chargeList[sid][group].choiceR[posId]
	self.reward = FormatItem(acCfg.rewardList[key], true, true) -- 奖励配置
	self.cellHight = 140
	self.itemWidth = 130
    local titleLb
	if vo and vo.acCfg and vo.acCfg.version == 6 then
		titleLb = GetTTFLabelWrap(getlocal("ac_zzjx2_lb5_v6"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	elseif vo and vo.acCfg and vo.acCfg.version >= 7 and vo.acCfg.version < 18 then
		titleLb = GetTTFLabelWrap(getlocal("ac_zzjx2_lb5_v"..vo.acCfg.version),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	elseif vo and vo.acCfg and vo.acCfg.version >= 18 then
		titleLb = GetTTFLabelWrap(getlocal("ac_zzjx2_lb5_v18"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	else
		titleLb = GetTTFLabelWrap(getlocal("ac_zzjx2_lb5"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
	dialogBg:addChild(titleLb,2)

	-- 顶上带加号的banner
	self.topBkg = G_addSp_noPlist(dialogBg, "public/acZzjx/ac_zzjx_small_bkg.jpg", ccp(G_getW(dialogBg)*0.5, titleLb:getPositionY() - G_getH(titleLb)/2 - 15), {anchorCcp=ccp(0.5,1)})

	local blackBgPosY = 100
    -- 底下的黑背景
    local blackBgHeight = self.topBkg:getPositionY() - G_getH(self.topBkg) - blackBgPosY
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2), function()end)
    blackBg:setContentSize(CCSize(self.bgSize.width-4,blackBgHeight))
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setPosition(self.bgSize.width/2,blackBgPosY)
	self.bgLayer:addChild(blackBg,1)
	
	self.selectItemIndex=selectItemIndex
	
	-- tableview
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.bgSize.width-20, blackBgHeight - 5),nil)
    self.tv1:setPosition(ccp(10, blackBgPosY + 5))
    self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setTableViewTouchPriority(-(layerNum-1)*20-8)
    self.bgLayer:addChild(self.tv1,1)
	
    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)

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
		if self.selectItemIndex ~= nil and self.selectItemIndex ~= 0 then
			if(confirmCallback)then
				confirmCallback(self.selectItemIndex)
			end
			self:close()
		else
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zzjx_lb6"),30)
		end
    end

    local sureItem=GetButtonItem("ac_common_btn15.png","ac_common_btn16.png","ac_common_btn16.png",sureHandler,2,getlocal("dailyAnswer_tab1_btn"),25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(dialogBg:getContentSize().width*0.5, 55))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-9);
	dialogBg:addChild(sureMenu)
	
	local function nilFunc()
	end
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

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

function acZzjx2RewardSelectDialog:eventHandler1(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
    
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.reward)/4)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.bgLayer:getContentSize().width - 20,self.cellHight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

		local vo = acZzjx2VoApi:getAcVo()
		local function showInfo(a, b, tag)

			if tag == self.selectItemIndex then -- 取消选中
				self.selectItemIndex = nil
				self.topBkg:removeAllChildrenWithCleanup(true)
			else 
				self.selectItemIndex = tag
			end
			local recordPoint = self.tv1:getRecordPoint()
			self.tv1:reloadData()
			self.tv1:recoverToRecordPoint(recordPoint)
		end

		local midW1=0
		local sx=G_getCenterSx(self.bgSize.width, self.itemWidth, 4, midW1)

		for i=1, 4 do
			local itemIndex = idx*4+i
			local reward = self.reward[itemIndex]
            if reward then
				local posX = sx + (i-1)*(self.itemWidth + midW1) - 10
				local posY = self.cellHight/2
                
				-- 奖励
				local function itemClick()
				-- 	propInfoDialog:create(sceneGame,reward,self.layerNum+3,nil,nil,nil,nil,nil,nil,true)
				-- 	return false
				end

				local icon,iconScale = G_getItemIcon(reward,100,true,self.layerNum)
                icon:setTouchPriority(-(self.layerNum-1)*20-6)
                icon:setAnchorPoint(ccp(0.5, 0.5))
				icon:setPosition(posX, posY)
				cell:addChild(icon, 1)

				local numLabel = GetTTFLabel("x"..FormatNumber(reward.num), 18 / iconScale)
                numLabel:setAnchorPoint(ccp(0, 0))
                numLabel:setPosition(10, 5)
				icon:addChild(numLabel, 1)

				if reward.type == "p" then
					G_showPropDetail2(reward.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum-1)*20-7)
				end

				-- 选择框
				G_addScale9Sp(cell, ccp(posX + 25, posY - 25), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(40, 40), {anchorCcp=ccp(0.5, 0.5), opacity=0, callFun=showInfo, layerNum=self.layerNum, tag=reward.index, touchNum=7} )
                G_addSp(cell, ccp(posX + 32, posY - 32), "ac_zzjx_gou_bkg.jpg", {anchorCcp=ccp(0.5, 0.5)})
				if self.selectItemIndex == reward.index then -- 选中的
					G_addSp(cell, ccp(posX + 32, posY - 32), "ac_zzjx_gou.jpg", {anchorCcp=ccp(0.5, 0.5)})
					
					-- 加个选中的道具图标
					self.topBkg:removeAllChildrenWithCleanup(true)
					local icon,iconScale = G_getItemIcon(reward,100,true,self.layerNum,itemClick,nil,nil,nil)
					icon:setTouchPriority(-(self.layerNum-1)*20-6)
					icon:setAnchorPoint(ccp(0.5, 0.5))
					icon:setPosition(G_getW(self.topBkg) * 0.5 + 3, G_getH(self.topBkg) * 0.5 + 3)
					self.topBkg:addChild(icon, 1)
	
					local numLabel = GetTTFLabel("x"..FormatNumber(reward.num), 18 / iconScale)
					numLabel:setAnchorPoint(ccp(1, 0))
					numLabel:setPosition(G_getW(icon) - 10, 5)
					icon:addChild(numLabel, 1)
	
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

function acZzjx2RewardSelectDialog:dispose()
	self.layerNum = nil
	self.reward= nil
	self.cellHight = nil
    self.itemWidth = nil
	self.selectItemIndex = nil
	self.bgSize = nil
	self.topBkg = nil
	self.tv1 = nil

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
