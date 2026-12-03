-- 海怪危机排行榜信息弹板
acHgwjRankInfoDialog=smallDialog:new()

function acHgwjRankInfoDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.cellHight=150
	return nc
end

function acHgwjRankInfoDialog:init(layerNum,titleStr,rankData,btnStr,confirmCallback,type,canGetReward)

	self.layerNum=layerNum
	self.isTouch=false
    self.isUseAmi=true
	self.rankData=rankData or {}
	self.type=type
	self.canGetReward=canGetReward
	self.dialogWidth=600
	self.dialogHeight=800

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
	dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
	dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
	self.bgLayer=dialogBg
	self.cellWidth=self.bgLayer:getContentSize().width - 30
	
	self.dialogLayer=CCLayer:create()
	self.dialogLayer:addChild(self.bgLayer,2)
	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	self:show()

	local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local acVo = acHgwjVoApi:getAcVo()

    local titleLb=GetTTFLabel(titleStr,G_t4)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
	dialogBg:addChild(titleLb)
	local scoreNum = 0 -- 积分
	local rankNum = 0 -- 名次
	if self.type == 1 then
		scoreNum = acVo.ts -- 个人积分
		rankNum = acHgwjVoApi:getPersonRankNum()-- 个人名次
	elseif self.type == 2 then
		local selfAlliance=allianceVoApi:getSelfAlliance()
		local selfAid
		if(selfAlliance~=nil)then
			selfAid=selfAlliance.aid
		else
			selfAid = 0
		end
		scoreNum = acVo.allianceTotalScore -- 军团积分
		if selfAid == 0 then
			scoreNum = getlocal("backstage8012")
		end
		rankNum = acHgwjVoApi:getAllianceRankNum()-- 军团名次
	end
	
	local rankStr = rankNum
	if rankNum == 0 then
		rankStr = getlocal("dimensionalWar_out_of_rank")
	end

	local scoreLbStr = ""
	local numLbStr = ""
	if self.type == 1 then
		scoreLbStr = getlocal("ac_hgwj_lb12", {scoreNum})
		numLbStr = getlocal("serverwar_my_rank", {rankStr})
	elseif self.type == 2 then
		scoreLbStr = getlocal("ac_hgwj_lb13", {scoreNum})
		numLbStr = getlocal("ac_hgwj_lb11", {rankStr})
	end
	
	-- 积分lb
	local scoreLb = GetTTFLabelWrap(scoreLbStr,G_t5,CCSizeMake(dialogBg:getContentSize().width/2,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	scoreLb:setAnchorPoint(ccp(1, 1))
	scoreLb:setPosition(ccp(dialogBg:getContentSize().width/2,titleLb:getPositionY() - 40))
	scoreLb:setColor(ccc3(227,139,105))
	dialogBg:addChild(scoreLb)
	--排行lb
	local rankNumLb = GetTTFLabelWrap(numLbStr,G_t5,CCSizeMake(dialogBg:getContentSize().width/2,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	rankNumLb:setAnchorPoint(ccp(0, 1))
	rankNumLb:setPosition(ccp(dialogBg:getContentSize().width/2,scoreLb:getPositionY()))
	rankNumLb:setColor(ccc3(227,139,105))
	dialogBg:addChild(rankNumLb)

	-- 排行榜信息
	if SizeOfTable(self.rankData) == 0 then
		local tipStr = ""
		if self.type == 1 then
			tipStr = getlocal("killRace_rank_no_player")
		elseif self.type == 2 then
			tipStr = getlocal("ac_hgwj_lb10")
		end
		-- 暂无人上榜
		local noRankLb = GetTTFLabelWrap(tipStr,G_t5,CCSizeMake(dialogBg:getContentSize().width-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		noRankLb:setPosition(getCenterPoint(self.bgLayer))
		self.bgLayer:addChild(noRankLb, 3)
	else
		-- 底下的黑背景
		local contentHeight = self.bgLayer:getContentSize().height-235
		local contentWidth = self.bgLayer:getContentSize().width - 10
    	local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    	blackBg:setContentSize(CCSize(contentWidth,contentHeight))
    	blackBg:setAnchorPoint(ccp(0.5, 0))
    	blackBg:setPosition(self.bgLayer:getContentSize().width/2,130)
    	self.bgLayer:addChild(blackBg,1)
		
		local function callBack(...)
			return self:eventHandler(...)
		end
		local hd= LuaEventHandler:createHandler(callBack)
		self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(contentWidth - 20, contentHeight - 15),nil)
		self.tv:setPosition(ccp(10,10))
		self.tv:setMaxDisToBottomOrTop(100)
		self.tv:setTableViewTouchPriority(-(layerNum-1)*20-5)
		blackBg:addChild(self.tv,2)
	end

	-- 最低上榜描述
	local lowDesc = GetTTFLabelWrap(getlocal("ac_hgwj_lb9",{acVo.acCfg["rank"..self.type.."Score"]}),G_t5,CCSizeMake(dialogBg:getContentSize().width-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	lowDesc:setPosition(ccp(dialogBg:getContentSize().width*0.5,105))
	lowDesc:setColor(ccc3(227,139,105))
	dialogBg:addChild(lowDesc,3)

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
			confirmCallback()
		end
        self:close()
    end
    local str
    if(btnStr)then
    	str=btnStr
    else
    	str=getlocal("confirm")
    end
    local sureItem=GetButtonItem("common_cb_btn.png","common_cb_btnDown.png","common_cb_btnDown.png",sureHandler,2,str,20)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(dialogBg:getContentSize().width*0.5,55))
	sureMenu:setTouchPriority(-(self.layerNum-1)*20-6);
	if self.canGetReward == 0 or self.canGetReward == 3 then
		sureItem:setEnabled(true)
	else
		sureItem:setEnabled(false)
	end
    dialogBg:addChild(sureMenu)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

	sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
	return self.dialogLayer
end

function acHgwjRankInfoDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local maxSize = acHgwjVoApi:getMaxRankDataSize(self.type) -- 排行数据的最大个数
		return math.min(maxSize, SizeOfTable(self.rankData)) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.cellWidth, self.cellHight)
        return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		
		local vo=acHgwjVoApi:getAcVo()

		local index = idx + 1
		local rankDataSingle = self.rankData[index]

         -- 检查tableview是否滑动
        local function checkTvScroll()
            -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            --     return true
            -- else
            --     return false
			-- end
			return true
		end
		
		-- cell背景
		local bkgW=self.cellWidth
		local bkgH=self.cellHight-5

		local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acup_cellBkg.png",CCRect(35, 35, 1, 1),function () end)
		backSprie:setContentSize(CCSizeMake(bkgW,bkgH))
		backSprie:setPosition(ccp(0, self.cellHight-5))
		backSprie:setAnchorPoint(ccp(0, 1))
		backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
		cell:addChild(backSprie)	
		if index <= 3 then
			local titleBkg2 = CCSprite:createWithSpriteFrameName("achfdz_rank_"..(idx+1)..".png")
			titleBkg2:setAnchorPoint(ccp(0, 1))
			titleBkg2:setPosition(ccp(0, backSprie:getContentSize().height-2))
			backSprie:addChild(titleBkg2, 1)
		end
		
		-- 排名数据
		local rankLb = GetTTFLabelWrap(getlocal("rank_reward_str", {index, rankDataSingle[3]}), G_getLS(22,18), CCSizeMake(300, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
		rankLb:setPosition(10, G_getH(backSprie)-5)
		rankLb:setAnchorPoint(ccp(0, 1))
		backSprie:addChild(rankLb, 2)

		-- 积分值
		local rankScoreLb = GetTTFLabelWrap(getlocal("ac_hgwj_lb2", {rankDataSingle[2]}), G_getLS(22,18), CCSizeMake(300, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
		rankScoreLb:setPosition(backSprie:getContentSize().width - 10, G_getH(backSprie)-5)
		rankScoreLb:setAnchorPoint(ccp(1, 1))
		backSprie:addChild(rankScoreLb, 2)

		-- 奖励数据
		local rankRewardCfg = vo.acCfg["rank"..self.type.."RewardList"]
		local rankReward
		for i = 1, #rankRewardCfg do
			if index >= rankRewardCfg[i].rank[1] and index <= rankRewardCfg[i].rank[2] then
				rankReward = rankRewardCfg[i].r
				break
			end
		end

		local award = FormatItem(rankReward)
		for j = 1, #award do
			local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum, checkTvScroll)
			icon:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
			icon:setAnchorPoint(ccp(0, 0))
			icon:setPosition(ccp(15 + (j - 1) * 90, 15))
			backSprie:addChild(icon)
			
			local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
			numLabel:setAnchorPoint(ccp(1, 0))
			numLabel:setPosition(icon:getContentSize().width - 10, 15)
			icon:addChild(numLabel, 1)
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

function acHgwjRankInfoDialog:dispose()
	self.id = nil
	self.checkSp = nil
	self.item = nil
end