-- 旋涡探宝选择大奖的弹板
acXwtbRewardDialog=smallDialog:new()

function acXwtbRewardDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acXwtbRewardDialog:init(layerNum,dialogSize,confirmCallback)
	local strHeight2 = G_getLS(40,25)
	self.layerNum = layerNum

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134, 100, 2, 1),function()end)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

	local vo=acXwtbVoApi:getAcVo()
	local acCfg = vo.acCfg
    local midW1 = 20
	self.reward= acCfg.chooseRewardList-- 奖励配置
	self.cellHight = 170
    self.itemWidth = 120

    local titleLb=GetTTFLabelWrap(getlocal("ac_concharge_lab2"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
	dialogBg:addChild(titleLb,2)

	local blackBgPosY = 100
    -- 底下的黑背景
    local blackBgHeight = titleLb:getPositionY() - G_getH(titleLb)/2 - 20 - blackBgPosY
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2), function()end)
    blackBg:setContentSize(CCSize(self.bgSize.width-4,blackBgHeight))
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setPosition(self.bgSize.width/2,blackBgPosY)
    self.bgLayer:addChild(blackBg,1)
	
	-- tableview
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.bgSize.width-20, blackBgHeight - 5),nil)
    self.tv1:setPosition(ccp(10, blackBgPosY + 5))
    self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setTableViewTouchPriority(-(layerNum-1)*20-5)
    self.bgLayer:addChild(self.tv1,1)

	self.selectItemIndex=nil
	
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
		if(confirmCallback)then
			confirmCallback(self.selectItemIndex)
		end
        self:close()
    end
	local str = getlocal("ac_xwtb_lb4")
	local hasChoosed = acXwtbVoApi:checkHasChoosed() -- 当选是否已经选择了大奖
	local allGetLimit = acXwtbVoApi:checkAllGetLimit() -- 所有奖励是不是都选完了
	if hasChoosed == true and vo.n > 0 then
		str = getlocal("choosed")
	end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,str,25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(dialogBg:getContentSize().width*0.5, 65))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-9);
	dialogBg:addChild(sureMenu)
	if (hasChoosed and vo.n > 0) or allGetLimit then
		sureItem:setEnabled(false)
	end
	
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

function acXwtbRewardDialog:eventHandler1(handler,fn,idx,cel)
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

		local vo = acXwtbVoApi:getAcVo()
		local curLayerNum = vo.lv -- 当前层数
		local function showInfo(a, b, tag)

			-- 层数限制
			local cfg = vo.acCfg.chooseRewardList[tag]

			local curSelNum = vo.binfo[tag] -- 当前奖励的已经选择的数量
			if curSelNum >= cfg.limit then
				smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_xwtb_lb3"), 28)
				do return end
			end

			if cfg.needLv and curLayerNum < cfg.needLv then
				smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_xwtb_lb2", {cfg.needLv}), 28)
				do return end
			end

			if tag == self.selectItemIndex then -- 取消选中
				self.selectItemIndex = nil
			else 
				self.selectItemIndex = tag
			end
			local recordPoint = self.tv1:getRecordPoint()
			self.tv1:reloadData()
			self.tv1:recoverToRecordPoint(recordPoint)
		end

		local midW1=20
		local sx=G_getCenterSx(G_getW(self.bgLayer) - 20, self.itemWidth, 4, midW1)

		for i=1, 4 do
			local itemIndex = idx*4+i
            local rewardData = self.reward[itemIndex]
            if rewardData then
				local posX = sx + (i-1)*(self.itemWidth + midW1)
				local posY = self.cellHight/2
                
				local reward=FormatItem(rewardData.r)[1]
				-- 奖励
				local function itemClick()
					propInfoDialog:create(sceneGame,reward,self.layerNum+3,nil,nil,nil,nil,nil,nil,true)
					return false
				end
                local icon,iconScale = G_getItemIcon(reward,100,true,self.layerNum,itemClick,nil,nil,nil)
                icon:setTouchPriority(-(self.layerNum-1)*20-6)
                icon:setAnchorPoint(ccp(0.5, 0.5))
				icon:setPosition(posX, posY)
				cell:addChild(icon, 1)

				if reward.type=="p" then
					G_showPropDetail2(reward.key,icon,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-7)--宝箱
				end

				local numLabel = GetTTFLabel("x"..FormatNumber(reward.num), 20 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 5)
				icon:addChild(numLabel, 1)

				-- 选择框
				G_addScale9Sp(cell, ccp(posX + 25, posY + 25), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(40, 40), {anchorCcp=ccp(0.5, 0.5), opacity=0, callFun=showInfo, layerNum=self.layerNum, tag=rewardData.index, touchNum=9} )
                G_addSp(cell, ccp(posX + 35, posY + 35), "ac_yhhz_gou_bkg.png", {anchorCcp=ccp(0.5, 0.5)})
                if self.selectItemIndex == rewardData.index then -- 选中的
                    G_addSp(cell, ccp(posX + 35, posY + 35), "ac_yhhz_gou.png", {anchorCcp=ccp(0.5, 0.5)})
                end
				
				local fontSize = G_getLS(20,14)
				-- 数量限制的lb
				local curSelNum = vo.binfo[itemIndex] -- 当前奖励的已经选择的数量
				local numLb = G_addWrapLb(cell, ccp(posX, posY - 55), getlocal("expeditionSurplus")..(rewardData.limit - curSelNum).."/"..rewardData.limit, fontSize, self.itemWidth + 20, {anchorCcp=ccp(0.5, 1), lbType="center"})
				if rewardData.limit <= curSelNum then
					numLb:setColor(G_ColorRed)
				end
				-- 层数限制的lb
				local descStr = " "
				if rewardData.needLv then
					descStr = getlocal("ac_xwtb_lb1", {math.min(vo.lv, rewardData.needLv), rewardData.needLv}) 
				end
				local descLb = G_addWrapLb(cell, ccp(posX, posY + 55), descStr, fontSize, self.itemWidth, {anchorCcp=ccp(0.5, 0), lbType="center"})
				if rewardData.needLv and vo.lv < rewardData.needLv then
					descLb:setColor(G_ColorRed)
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

function acXwtbRewardDialog:addMask(sp)
    local sw=G_getW(sp)
    local sh=G_getH(sp)
    G_addScale9Sp(sp, ccp(0, 0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(sw, sh), {anchorCcp=ccp(0,0), opacity=180} )
end

function acXwtbRewardDialog:dispose()
	self.layerNum = nil
	self.reward= nil
	self.cellHight = nil
    self.itemWidth = nil
	self.selectItemIndex = nil
	self.bgSize = nil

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