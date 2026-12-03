-- 夺海奇兵 击杀榜
killRaceRankDialogSubTab21={}

function killRaceRankDialogSubTab21:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.layerNum = nil
	nc.rankTv= nil
	nc.rankList = nil
	nc.rankNum = 0
	nc.rankType = 1 -- 击杀榜类型为1
	nc.myRank = nil
	return nc
end

function killRaceRankDialogSubTab21:initRankList()
	self.rankList = killRaceVoApi:battleRankListGet(self.rankType)
	if self.rankList then
		self.rankNum = SizeOfTable(self.rankList)
		for k,v in pairs(self.rankList) do
			if (v[6] == nil and v[1]==playerVoApi:getPlayerName()) or (v[6] and tonumber(v[6])==playerVoApi:getUid()) then
				self.myRank = {v[3],v[2]}
				do break end
			end
		end
	end
end

function killRaceRankDialogSubTab21:init(layerNum)
	self.layerNum=layerNum
	self.bgLayer=CCLayer:create()

	local fontSize = 22
	if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="nl" then
        fontSize=20
    end
	-- 标题
	-- 排名
    local rankLb = GetTTFLabelWrap(getlocal("rank"),G_t4,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rankLb:setPosition(ccp(88,G_VisibleSizeHeight-230))
    self.bgLayer:addChild(rankLb)
    -- 姓名
    local nameLb = GetTTFLabelWrap(getlocal("RankScene_name"),G_t4,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    nameLb:setPosition(ccp(98+150,G_VisibleSizeHeight-230))
    self.bgLayer:addChild(nameLb)
    -- 段位
    local gradeLb = GetTTFLabelWrap(getlocal("killRace_now_grade"),G_t4,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    gradeLb:setPosition(ccp(118+150*2,G_VisibleSizeHeight-230))
    self.bgLayer:addChild(gradeLb)
    -- 击杀数
    local pointLb = GetTTFLabelWrap(getlocal("killRace_rank_kill_num"),G_t4,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    pointLb:setPosition(ccp(88+150*3,G_VisibleSizeHeight-230))
    self.bgLayer:addChild(pointLb)

	self:initRankList()
	if self.rankNum>0 then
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

		-- 暂无人上榜
		local noRankLb = GetTTFLabelWrap(getlocal("killRace_rank_no_player"),G_t5,CCSizeMake(tipBg:getContentSize().width-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		noRankLb:setPosition(ccp(tipBg:getContentSize().width/2,tipBg:getContentSize().height/2))
		tipBg:addChild(noRankLb)
	end
	
	return self.bgLayer
end

function killRaceRankDialogSubTab21:initMyRank()

	-- 我的排行
	local myRankBg = CCSprite:createWithSpriteFrameName("newRankSelfItemBg.png")
	myRankBg:setAnchorPoint(ccp(0.5,1))
	myRankBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-250))
	myRankBg:setScaleX(1.01)
	self.bgLayer:addChild(myRankBg,2)

	local width = myRankBg:getContentSize().width
	local height = myRankBg:getContentSize().height

	local fontSize = 25
	if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="nl" then
        fontSize=22
    end
    -- 排名
	local myRank = self.myRank[1]
	local rankLabel=GetTTFLabelWrap(myRank,G_t6,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	rankLabel:setAnchorPoint(ccp(0.5,0.5))
	rankLabel:setPosition(62,height/2)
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
      	rankSp:setPosition(ccp(62,height/2))
		myRankBg:addChild(rankSp,2)

		rankLabel:removeFromParentAndCleanup(true)
		rankLabel = nil
	end

	-- 昵称
	local nameLabel=GetTTFLabelWrap(G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),G_t6,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	nameLabel:setAnchorPoint(ccp(0.5,0.5))
	nameLabel:setPosition(70+150,height/2)
	myRankBg:addChild(nameLabel)

	-- 段位
	local gradeLabel=GetTTFLabelWrap(killRaceVoApi:getGradeName(killRaceVoApi:getNowGrade(),killRaceVoApi:getNowQueue()),G_t6,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	gradeLabel:setAnchorPoint(ccp(0.5,0.5))
	gradeLabel:setPosition(90+150*2,height/2)
	myRankBg:addChild(gradeLabel,2)

	-- 击杀
	local valueLabel=GetTTFLabelWrap(FormatNumber(self.myRank[2]),G_t6,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	valueLabel:setAnchorPoint(ccp(0.5,0.5))
	valueLabel:setPosition(58+150*3,height/2)
	myRankBg:addChild(valueLabel)
end

function killRaceRankDialogSubTab21:initTableView()

	local tvHeight = G_VisibleSizeHeight-280
	if self.myRank then
		self:initMyRank()
		tvHeight = G_VisibleSizeHeight-350
	end

	local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0
    self.rankTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-48,tvHeight),nil)
    self.rankTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.rankTv:setPosition(ccp(24,30))
    self.bgLayer:addChild(self.rankTv,1)
    self.rankTv:setMaxDisToBottomOrTop(120)
end

function killRaceRankDialogSubTab21:eventHandler(handler,fn,idx,cel,type)
	if fn=="numberOfCellsInTableView" then
	   	return self.rankNum
   	elseif fn=="tableCellSizeForIndex" then
		local tmpSize=CCSizeMake(G_VisibleSizeWidth-48,67)
		return  tmpSize
   	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local backSprie = CCSprite:createWithSpriteFrameName("newRankItemBg.png")
		backSprie:setAnchorPoint(ccp(0.5,0.5))
		backSprie:setPosition(ccp((G_VisibleSizeWidth-48)/2,67/2))
		cell:addChild(backSprie,1)
		
		local width = backSprie:getContentSize().width
		local height = backSprie:getContentSize().height

		local fontSize = 25
		if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="nl" then
	        fontSize = 22
	    end
		
		local rankVo = self.rankList[idx+1]
		if rankVo then

			local rankStr = rankVo[3]
			local nameStr = rankVo[1]
			local gradeStr = killRaceVoApi:getGradeName(rankVo[4],rankVo[5])
			local killStr = FormatNumber(rankVo[2]) 

			-- 排名
			local rankLabel=GetTTFLabelWrap(rankStr,G_t6,CCSizeMake(60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			rankLabel:setAnchorPoint(ccp(0.5,0.5))
			rankLabel:setPosition(60,height/2)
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
		      	rankSp:setPosition(ccp(60,height/2))
				backSprie:addChild(rankSp,3)
				rankLabel:setVisible(false)
			end

			-- 昵称
			local nameLabel=GetTTFLabelWrap(nameStr,G_t6,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			nameLabel:setAnchorPoint(ccp(0.5,0.5))
			nameLabel:setPosition(70+150,height/2)
			backSprie:addChild(nameLabel,2)

			-- 段位
			local gradeLabel=GetTTFLabelWrap(gradeStr,G_t6,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			gradeLabel:setAnchorPoint(ccp(0.5,0.5))
			gradeLabel:setPosition(90+150*2,height/2)
			backSprie:addChild(gradeLabel,2)

			-- 击杀
			local killLabel=GetTTFLabelWrap(killStr,G_t6,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			killLabel:setAnchorPoint(ccp(0.5,0.5))
			killLabel:setPosition(60+150*3,height/2)
			backSprie:addChild(killLabel,2)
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

function killRaceRankDialogSubTab21:dispose()
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer=nil
	end
	self.rankTv = nil
	self.layerNum = nil
	self.rankList = nil
	self.rankNum = nil
	self.rankType = nil
	self.myRank = nil
end
