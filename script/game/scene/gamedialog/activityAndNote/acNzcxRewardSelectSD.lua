-- 年中促销 选择礼包奖励小面板
acNzcxRewardSelectSD=newSmallDialog:new()

function acNzcxRewardSelectSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.selectIdx = 1

	return nc
end

function acNzcxRewardSelectSD:initOtherParams(params)
	if params.choiceR then
		self.choiceR = params.choiceR
	end
	if params.choiceCallBack then
		self.choiceCallBack = params.choiceCallBack
	end
	if params.choiceIdx then
		self.selectIdx = params.choiceIdx
		self.oldIdx = self.selectIdx
	end
end

function acNzcxRewardSelectSD:initContent()

	self.selectBg = G_addSp(self.contentBg, ccp(G_getW(self.contentBg)/2,G_getH(self.contentBg)-90), "iconBg_blue.png", {anchorCcp=ccp(0.5,0.5)})

	local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(9,9,2,2),function()end)
    tvBg:setContentSize(CCSizeMake(G_getW(self.contentBg)-10,G_getH(self.contentBg)-190-80))
    tvBg:setAnchorPoint(ccp(0.5,1))
    tvBg:setPosition(G_getW(self.contentBg)/2,G_getH(self.contentBg)-190)
    self.contentBg:addChild(tvBg)

    local titleBgSp = CCSprite:createWithSpriteFrameName("newUI_titleBkg3.png")
    titleBgSp:setAnchorPoint(ccp(0.5,1))
    titleBgSp:setPosition(tvBg:getContentSize().width/2,tvBg:getContentSize().height)
    tvBg:addChild(titleBgSp)

    G_addLb(titleBgSp, ccp(G_getW(titleBgSp)*0.5, G_getH(titleBgSp)*0.5), getlocal("pleaseToChoice"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})

    self.cellWidth = tvBg:getContentSize().width
    self.cellHeight = 160
    local tvPosY1 = tvBg:getContentSize().height-33
    local tvPosY2 = 2
    self.rowNum = 4
    self.posXTb = G_getIconSequencePosx(2,self.cellWidth/self.rowNum,self.cellWidth/2,self.rowNum)
    self.tvNum = math.ceil(SizeOfTable(self.choiceR)/self.rowNum)
    self.checkSp = {}
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,tvPosY1-tvPosY2),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(0,tvPosY2)
    self.tv:setMaxDisToBottomOrTop(50)
    tvBg:addChild(self.tv)

    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	topBg:setTouchPriority(-(self.layerNum-1)*20-5)
	topBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	topBg:setVisible(false)
	topBg:setAnchorPoint(ccp(0.5,0))
	topBg:setPosition(tvBg:getContentSize().width/2,tvPosY1)
	tvBg:addChild(topBg)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	bottomBg:setTouchPriority(-(self.layerNum-1)*20-5)
	bottomBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	bottomBg:setVisible(false)
	bottomBg:setAnchorPoint(ccp(0,1))
	bottomBg:setPosition(tvBg:getContentSize().width/2,tvPosY2)
	tvBg:addChild(bottomBg)

	local function confirmHandler()
		self:close()
		if self.oldIdx ~= self.selectIdx then
			self.choiceCallBack(self.selectIdx)
		end
	end
	G_addBtn(self.contentBg, self.layerNum, ccp(G_getW(self.contentBg)/2,40), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", confirmHandler, {touchNum=6,anchorCcp=ccp(0.5,0.5),childNum=6})

	self:refreshSelectReward()
end

function acNzcxRewardSelectSD:refreshSelectReward()
	if self.selectBg and tolua.cast(self.selectBg,"LuaCCSprite") then
		self.selectBg:removeAllChildrenWithCleanup(true)
		local iconSp = G_addItem(self.selectBg, self.layerNum, ccp(G_getW(self.selectBg)/2,G_getH(self.selectBg)/2), 100, self.choiceR[self.selectIdx], {anchorCcp=ccp(0.5,0.5),touchNum=6})
		G_addLb(self.selectBg, ccp(G_getW(self.selectBg)*0.5, iconSp:getPositionY()-iconSp:getContentSize().height*iconSp:getScale()/2-5), self.choiceR[self.selectIdx].name, G_getLS(20,16), {anchorCcp=ccp(0.5,1)})
	end
end

function acNzcxRewardSelectSD:refreshCheckSp(flag)
	if self.checkSp and self.checkSp[self.selectIdx] and tolua.cast(self.checkSp[self.selectIdx], "LuaCCSprite") then
		self.checkSp[self.selectIdx]:setVisible(flag)
		if self.checkSp[self.selectIdx].touchSp then
			local pos = self.cellHeight-5
			if flag == true then
				pos = -99999
			end
			self.checkSp[self.selectIdx].touchSp:setPositionY(pos)
		end
	end
end

function acNzcxRewardSelectSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

		local function checkTvScroll()
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then

                return true
            else
                return false
            end
        end

        local function checkHandler(p1,p2,tag)
        	if checkTvScroll() == false then
        		do return end
        	end
        	if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if self.selectIdx ~= tag then
            	self:refreshCheckSp(false)
            	self.selectIdx = tag
            	self:refreshCheckSp(true)
            	self:refreshSelectReward()
            end
        end

		for k = 1, self.rowNum, 1 do
			local propIdx = self.rowNum*idx + k
			local propData = self.choiceR[propIdx]
			if propData then
				G_addItem(cell, self.layerNum, ccp(self.posXTb[k],self.cellHeight-5), 100, propData, {isShowNum=true, callFun=checkTvScroll, showFdj=propData.type=="p",anchorCcp=ccp(0.5,1),touchNum=3})
				G_addSp(cell, ccp(self.posXTb[k], 30), "newUI_check_1.png", {anchorCcp=ccp(0.5, 0.5)})
				local checkSp = G_addSp(cell, ccp(self.posXTb[k], 30), "newUI_check_2.png", {layerNum=self.layerNum,touchNum=3, tag=propIdx,callFun=checkHandler, anchorCcp=ccp(0.5, 0.5)})
				checkSp:setVisible(propIdx == self.selectIdx)
				checkSp:setTag(propIdx)

				local touchSp = G_addSp(cell, ccp(self.posXTb[k],self.cellHeight-5), "blueBg.png", {layerNum=self.layerNum,touchNum=3, tag=propIdx,callFun=checkHandler, anchorCcp=ccp(0.5, 1)})
				checkSp.touchSp = touchSp
				touchSp:setVisible(false)
				self.checkSp[propIdx] = checkSp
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
