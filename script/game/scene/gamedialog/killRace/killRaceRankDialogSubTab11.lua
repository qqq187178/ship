-- 夺海奇兵 当前段位排行榜
killRaceRankDialogSubTab11={}

function killRaceRankDialogSubTab11:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.layerNum = nil
	nc.rankTv= nil
	nc.rankList = nil
	nc.rankNum = 0
	nc.myRank = nil -- 榜内有我，则此变量有值，榜内没我，则默认显示100+
	return nc
end

function killRaceRankDialogSubTab11:initRankList()
	self.rankList = killRaceVoApi:gradeRankListGet(killRaceVoApi:getNowGrade(),killRaceVoApi:getNowQueue())
	if self.rankList then
		if SizeOfTable(self.rankList)==0 then
			self.rankList = nil
		else
			self.rankNum = SizeOfTable(self.rankList)
			for k,v in pairs(self.rankList) do
				if (v[4] == nil and v[1]==playerVoApi:getPlayerName()) or (v[4] and tonumber(v[4])==playerVoApi:getUid()) then
					self.myRank = v[3]
					do break end
				end
			end
		end
	end
end

function killRaceRankDialogSubTab11:init(layerNum)
	self.layerNum=layerNum
	self.bgLayer=CCLayer:create()

	local fontSize = 22
	if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="nl" then
        fontSize=20
    end
	-- 标题
	-- 排名
	local rankLb = GetTTFLabelWrap(getlocal("rank"),G_t4,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	rankLb:setPosition(ccp(135,G_VisibleSizeHeight-230))
	self.bgLayer:addChild(rankLb)
	-- 姓名
	local nameLb = GetTTFLabelWrap(getlocal("RankScene_name"),G_t4,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	nameLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-230))
	self.bgLayer:addChild(nameLb)
	-- 积分
	local pointLb = GetTTFLabelWrap(getlocal("serverwar_point"),G_t4,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	pointLb:setPosition(ccp(515,G_VisibleSizeHeight-230))
	self.bgLayer:addChild(pointLb)

	self:initRankList()
	if self.rankList~=nil then
		self:initMyRank()
		self:initTableView()
	else
		local tipBg = LuaCCScale9Sprite:createWithSpriteFrameName("rewardPanelMask.png",CCRect(115, 15, 1, 1),function()end)
		tipBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-160,160))
		tipBg:setAnchorPoint(ccp(0.5,0.5))
		tipBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
		self.bgLayer:addChild(tipBg)

	    local lineTop = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
	    lineTop:setScaleX(tipBg:getContentSize().width/lineTop:getContentSize().width)
	    lineTop:setPosition(ccp(tipBg:getContentSize().width/2,tipBg:getContentSize().height))
	    tipBg:addChild(lineTop)

	    local lineBottom = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
	    lineBottom:setScaleX(tipBg:getContentSize().width/lineBottom:getContentSize().width)
	    lineBottom:setPosition(ccp(tipBg:getContentSize().width/2,0))
	    tipBg:addChild(lineBottom)

		-- 青铜段位无排行榜
		local noRankLb = GetTTFLabelWrap(getlocal("killRace_rank_grade_no_rank"),G_t5,CCSizeMake(tipBg:getContentSize().width-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		noRankLb:setPosition(ccp(tipBg:getContentSize().width/2,tipBg:getContentSize().height/2))
		tipBg:addChild(noRankLb)
	end
	return self.bgLayer
end

function killRaceRankDialogSubTab11:initMyRank()

	-- 我的排行
	local myRankBg = CCSprite:createWithSpriteFrameName("newRankSelfItemBg.png")
	myRankBg:setAnchorPoint(ccp(0.5,1))
	myRankBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-250))
	myRankBg:setScaleX(1.01)
	self.bgLayer:addChild(myRankBg,2)

	local width = myRankBg:getContentSize().width
	local height = myRankBg:getContentSize().height

	local myGradeIconSp = killRaceVoApi:getGradeIcon(killRaceVoApi:getNowGrade(),killRaceVoApi:getNowQueue())
	myGradeIconSp:setScale(60/myGradeIconSp:getContentSize().width)
	myGradeIconSp:setAnchorPoint(ccp(0.5,0.5))
	myGradeIconSp:setPosition(ccp(40,height/2))
	myRankBg:addChild(myGradeIconSp)

	local fontSize = 25
	if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="nl" then
        fontSize=22
    end
    -- 排名
	local myRank = self.myRank or "100+"
	local rankLabel=GetTTFLabelWrap(myRank,G_t6,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	rankLabel:setAnchorPoint(ccp(0.5,0.5))
	rankLabel:setPosition(110,height/2)
	myRankBg:addChild(rankLabel,1)
	
	local rankSp
	if myRank==1 then
		rankSp=CCSprite:createWithSpriteFrameName("top1.png")
	elseif myRank==2 then
		rankSp=CCSprite:createWithSpriteFrameName("top2.png")
	elseif myRank==3 then
		rankSp=CCSprite:createWithSpriteFrameName("top3.png")
	end
	if rankSp then
		rankSp:setScale(0.8)
		rankSp:setAnchorPoint(ccp(0.5,0.5))
      	rankSp:setPosition(ccp(110,height/2))
		myRankBg:addChild(rankSp,2)

		rankLabel:removeFromParentAndCleanup(true)
		rankLabel = nil
	end

	-- 昵称
	local nameLabel=GetTTFLabelWrap(G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),G_t6,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	nameLabel:setAnchorPoint(ccp(0.5,0.5))
	nameLabel:setPosition(width/2,height/2)
	myRankBg:addChild(nameLabel)

	-- 分数
	local valueLabel=GetTTFLabelWrap(FormatNumber(killRaceVoApi:getNowPoint()),G_t6,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	valueLabel:setAnchorPoint(ccp(0.5,0.5))
	valueLabel:setPosition(485,height/2)
	myRankBg:addChild(valueLabel)

	local lSignSp = CCSprite:createWithSpriteFrameName("killRace_rank_sign.png")
	lSignSp:setAnchorPoint(ccp(1,1))
	lSignSp:setPosition(ccp(G_VisibleSizeWidth/2,myRankBg:getPositionY()-myRankBg:getContentSize().height-15))
	self.bgLayer:addChild(lSignSp)

	local rSignSp = CCSprite:createWithSpriteFrameName("killRace_rank_sign.png")
	rSignSp:setAnchorPoint(ccp(0,1))
	rSignSp:setPosition(ccp(G_VisibleSizeWidth/2,lSignSp:getPositionY()))
	rSignSp:setFlipX(true)
	self.bgLayer:addChild(rSignSp)

	local tvBorderSp = LuaCCScale9Sprite:createWithSpriteFrameName("killRace_rank_cell_bg.png",CCRect(22,18,1,1),function()end)
	tvBorderSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-46,G_VisibleSizeHeight-410))
	tvBorderSp:setAnchorPoint(ccp(0.5,1))
	tvBorderSp:setPosition(ccp(G_VisibleSizeWidth/2,lSignSp:getPositionY()-lSignSp:getContentSize().height))
	self.bgLayer:addChild(tvBorderSp)

	local gradeIconSp = killRaceVoApi:getGradeIcon(killRaceVoApi:getNowGrade(),killRaceVoApi:getNowQueue())
	gradeIconSp:setScale(85/gradeIconSp:getContentSize().width)
	gradeIconSp:setAnchorPoint(ccp(0.5,0.5))
	gradeIconSp:setPosition(ccp(G_VisibleSizeWidth/2,lSignSp:getPositionY()-lSignSp:getContentSize().height/2+3))
	self.bgLayer:addChild(gradeIconSp,2)
end

function killRaceRankDialogSubTab11:initTableView()

	local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0
    self.rankTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-54,G_VisibleSizeHeight-430),nil)
    self.rankTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.rankTv:setPosition(ccp(27,38))
    self.bgLayer:addChild(self.rankTv,1)
    self.rankTv:setMaxDisToBottomOrTop(120)
end

function killRaceRankDialogSubTab11:eventHandler(handler,fn,idx,cel,type)
	if fn=="numberOfCellsInTableView" then
	   	return self.rankNum
   	elseif fn=="tableCellSizeForIndex" then
		local tmpSize=CCSizeMake(G_VisibleSizeWidth-54,67)
		return  tmpSize
   	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local backSprie = CCSprite:createWithSpriteFrameName("newRankItemBg.png")
		backSprie:setAnchorPoint(ccp(0.5,0.5))
		backSprie:setPosition(ccp((G_VisibleSizeWidth-54)/2,67/2))
		backSprie:setScaleX(0.98)
		cell:addChild(backSprie,1)
		
		local width = backSprie:getContentSize().width
		local height = backSprie:getContentSize().height
		local fontSize = 25
		if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="nl" then
	        fontSize=22
	    end
		
		local rankVo = self.rankList[idx+1]
		if rankVo then
			
			local rankStr=rankVo[3]
			local nameStr=rankVo[1]
			local valueStr=FormatNumber(rankVo[2])

			-- 排名
			local rankLabel=GetTTFLabelWrap(rankStr,G_t6,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			rankLabel:setAnchorPoint(ccp(0.5,0.5))
			rankLabel:setPosition(105,height/2)
			backSprie:addChild(rankLabel,2)
			
			local rankSp
			if tonumber(rankStr)==1 then
				rankSp=CCSprite:createWithSpriteFrameName("top1.png")
			elseif tonumber(rankStr)==2 then
				rankSp=CCSprite:createWithSpriteFrameName("top2.png")
			elseif tonumber(rankStr)==3 then
				rankSp=CCSprite:createWithSpriteFrameName("top3.png")
			end
			if rankSp then
				rankSp:setScale(0.8)
		      	rankSp:setPosition(ccp(105,height/2))
				backSprie:addChild(rankSp,3)
				rankLabel:setVisible(false)
			end

			-- 昵称
			local nameLabel=GetTTFLabelWrap(nameStr,G_t6,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			nameLabel:setAnchorPoint(ccp(0.5,0.5))
			nameLabel:setPosition(width/2,height/2)
			backSprie:addChild(nameLabel,2)

			-- 分数
			local valueLabel=GetTTFLabelWrap(valueStr,G_t6,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			valueLabel:setAnchorPoint(ccp(0.5,0.5))
			valueLabel:setPosition(490,height/2)
			backSprie:addChild(valueLabel,2)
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

function killRaceRankDialogSubTab11:dispose()
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer=nil
	end
	self.rankTv=nil
	self.layerNum=nil
	self.rankList = nil
	self.rankNum = nil
	self.myRank = nil
end
