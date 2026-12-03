-- 夺海奇兵 白金段位排行榜
killRaceRankDialogSubTab12={}

function killRaceRankDialogSubTab12:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.layerNum = nil
	nc.rankTv= nil
	nc.rankList = nil
	nc.rankNum = nil
	nc.changeIdxTb = nil -- 由于玩家的边框需要再tableView内，必须逐行拼接边框，所以需要先统计出每一行的边框类型
	nc.showGrade = 4
	nc.myRank = nil
	return nc
end

function killRaceRankDialogSubTab12:initRankList()
	-- 用于标记边框类型的数组
	self.changeIdxTb = {}
	self.rankList = {}
	-- 白金排行榜所有数据
	local tmpList = G_clone(killRaceVoApi:gradeRankListGet(self.showGrade))
	-- 白金内小段位数量
	local queueLen = SizeOfTable(killRaceCfgVer.groupMsg[self.showGrade])

	-- 一共有多少玩家
	self.rankNum = 0
	-- 遍历小段位
	for idx=queueLen,1,-1 do
		local key = ""..idx
		if SizeOfTable(tmpList[key])==0 then
			table.insert(tmpList[key],{})
		end
		-- 小段位内玩家数量
		local queueRankLen = SizeOfTable(tmpList[key])
		-- 小段位内只有一名玩家，则此玩家边框是上下都有=3 (123都不是，则为只有中)
		if queueRankLen==1 then
			self.changeIdxTb[self.rankNum+1] = {sType=3,queue=idx}
		else
			-- 标记第一个玩家的边框为上=1
			self.changeIdxTb[self.rankNum+1] = {sType=1,queue=idx}
			-- 标记最后一个玩家的边框为下=2
			self.changeIdxTb[self.rankNum+queueRankLen] = {sType=2,queue=idx}
		end
		for k,v in pairs(tmpList[key]) do
			table.insert(self.rankList,v)
			self.rankNum = self.rankNum + 1
		end
	end
	for k,v in pairs(self.rankList) do
		if (v[4] == nil and v[1]==playerVoApi:getPlayerName()) or (v[4] and tonumber(v[4])==playerVoApi:getUid()) then
			self.myRank = v[3]
			do break end
		end
	end
end

function killRaceRankDialogSubTab12:init(layerNum)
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
	self:initTableView()
	
	return self.bgLayer
end

function killRaceRankDialogSubTab12:initMyRank()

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
	local myRank = self.myRank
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
end

function killRaceRankDialogSubTab12:initTableView()

	local tvHeight = G_VisibleSizeHeight-280
	if self.myRank and self.myRank>0 then
		self:initMyRank()
		tvHeight = G_VisibleSizeHeight-350
	end

	local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0
    self.rankTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-46,tvHeight),nil)
    self.rankTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.rankTv:setPosition(ccp(23,30))
    self.bgLayer:addChild(self.rankTv,1)
    self.rankTv:setMaxDisToBottomOrTop(120)
end

function killRaceRankDialogSubTab12:eventHandler(handler,fn,idx,cel,type)
	if fn=="numberOfCellsInTableView" then
	   	return self.rankNum
   	elseif fn=="tableCellSizeForIndex" then
   		local cellWidth,cellHeight = G_VisibleSizeWidth-46,67
   		if self.changeIdxTb[idx+1] then
   			if self.changeIdxTb[idx+1].sType==1 then
   				cellHeight = cellHeight + 90
   			elseif self.changeIdxTb[idx+1].sType==2 then
   				cellHeight = cellHeight + 10
			elseif self.changeIdxTb[idx+1].sType==3 then
				cellHeight = cellHeight + 104
   			end
   		end
		return CCSizeMake(cellWidth,cellHeight)
   	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		-- 背景的posY
		local bgPosY = 1
		local cellWidth,cellHeight = G_VisibleSizeWidth-46,67
		
		if self.changeIdxTb[idx+1] then
			if self.changeIdxTb[idx+1].sType==1 or self.changeIdxTb[idx+1].sType==3 then
					
				-- 上边框
				local tvBorderSp1 = LuaCCScale9Sprite:createWithSpriteFrameName("killRace_rank_cell_bg_1.png",CCRect(24,13,1,1),function()end)
				tvBorderSp1:setContentSize(CCSizeMake(G_VisibleSizeWidth-46,tvBorderSp1:getContentSize().height))
				tvBorderSp1:setAnchorPoint(ccp(0.5,0))
				if self.changeIdxTb[idx+1].sType==1 then
					tvBorderSp1:setPosition(ccp(cellWidth/2,cellHeight))
				else
					tvBorderSp1:setPosition(ccp(cellWidth/2,cellHeight+4))
				end
				cell:addChild(tvBorderSp1,1)

				local lSignSp = CCSprite:createWithSpriteFrameName("killRace_rank_sign.png")
				lSignSp:setAnchorPoint(ccp(1,0))
				lSignSp:setPosition(ccp(cellWidth/2,tvBorderSp1:getPositionY()+tvBorderSp1:getContentSize().height))
				cell:addChild(lSignSp)

				local rSignSp = CCSprite:createWithSpriteFrameName("killRace_rank_sign.png")
				rSignSp:setAnchorPoint(ccp(0,0))
				rSignSp:setPosition(ccp(cellWidth/2,lSignSp:getPositionY()))
				rSignSp:setFlipX(true)
				cell:addChild(rSignSp)

				local gradeIconSp = killRaceVoApi:getGradeIcon(self.showGrade,self.changeIdxTb[idx+1].queue)
				gradeIconSp:setScale(85/gradeIconSp:getContentSize().width)
				gradeIconSp:setAnchorPoint(ccp(0.5,0.5))
				gradeIconSp:setPosition(ccp(cellWidth/2,lSignSp:getPositionY()+lSignSp:getContentSize().height/2+3))
				cell:addChild(gradeIconSp,3)

				if self.changeIdxTb[idx+1].sType==3 then
					-- 下边框
					local tvBorderSp3 = LuaCCScale9Sprite:createWithSpriteFrameName("killRace_rank_cell_bg_3.png",CCRect(24,0,1,1),function()end)
					tvBorderSp3:setContentSize(CCSizeMake(G_VisibleSizeWidth-46,tvBorderSp3:getContentSize().height))
					tvBorderSp3:setAnchorPoint(ccp(0.5,0))
					tvBorderSp3:setPosition(ccp(cellWidth/2,0))
					cell:addChild(tvBorderSp3,1)
					-- 中边框
					local tvBorderSp2 = LuaCCScale9Sprite:createWithSpriteFrameName("killRace_rank_cell_bg_2.png",CCRect(24,2,1,1),function()end)
					tvBorderSp2:setContentSize(CCSizeMake(G_VisibleSizeWidth-46,cellHeight+14-tvBorderSp3:getContentSize().height))
					tvBorderSp2:setAnchorPoint(ccp(0.5,1))
					tvBorderSp2:setPosition(ccp(cellWidth/2,cellHeight+4))
					cell:addChild(tvBorderSp2,1)

					bgPosY = 7
				else
					-- 中边框
					local tvBorderSp2 = LuaCCScale9Sprite:createWithSpriteFrameName("killRace_rank_cell_bg_2.png",CCRect(24,2,1,1),function()end)
					tvBorderSp2:setContentSize(CCSizeMake(G_VisibleSizeWidth-46,cellHeight))
					tvBorderSp2:setAnchorPoint(ccp(0.5,1))
					tvBorderSp2:setPosition(ccp(cellWidth/2,cellHeight))
					cell:addChild(tvBorderSp2,1)

					bgPosY = 1
				end

   			elseif self.changeIdxTb[idx+1].sType==2 then
   				-- 下边框
				local tvBorderSp3 = LuaCCScale9Sprite:createWithSpriteFrameName("killRace_rank_cell_bg_3.png",CCRect(24,0,1,1),function()end)
				tvBorderSp3:setContentSize(CCSizeMake(G_VisibleSizeWidth-46,tvBorderSp3:getContentSize().height))
				tvBorderSp3:setAnchorPoint(ccp(0.5,0))
				tvBorderSp3:setPosition(ccp(cellWidth/2,0))
				cell:addChild(tvBorderSp3,1)
				-- 中边框
				local tvBorderSp2 = LuaCCScale9Sprite:createWithSpriteFrameName("killRace_rank_cell_bg_2.png",CCRect(24,2,1,1),function()end)
				tvBorderSp2:setContentSize(CCSizeMake(G_VisibleSizeWidth-46,cellHeight+10-tvBorderSp3:getContentSize().height))
				tvBorderSp2:setAnchorPoint(ccp(0.5,1))
				tvBorderSp2:setPosition(ccp(cellWidth/2,cellHeight+10))
				cell:addChild(tvBorderSp2,1)

				bgPosY = 8 
   			end
		else
			-- 中边框
			local tvBorderSp2 = LuaCCScale9Sprite:createWithSpriteFrameName("killRace_rank_cell_bg_2.png",CCRect(24,2,1,1),function()end)
			tvBorderSp2:setContentSize(CCSizeMake(G_VisibleSizeWidth-46,cellHeight))
			tvBorderSp2:setAnchorPoint(ccp(0.5,1))
			tvBorderSp2:setPosition(ccp(cellWidth/2,cellHeight))
			cell:addChild(tvBorderSp2,1)

			bgPosY = 1
		end
			
		local backSprie = CCSprite:createWithSpriteFrameName("newRankItemBg.png")
		backSprie:setAnchorPoint(ccp(0.5,0))
		backSprie:setPosition(ccp(cellWidth/2,bgPosY+4))
		backSprie:setScaleX(0.98)
		cell:addChild(backSprie,2)

		local width,height = backSprie:getContentSize().width,backSprie:getContentSize().height
		
		local fontSize = 25
		if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="nl" then
	        fontSize=22
	    end
		
		local rankVo = self.rankList[idx+1]
		if rankVo then
			if SizeOfTable(rankVo)==0 then
				-- 暂无玩家上榜
				local noDataLabel=GetTTFLabelWrap(getlocal("killRace_rank_no_player"),G_t5,CCSizeMake(width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				noDataLabel:setAnchorPoint(ccp(0.5,0.5))
				noDataLabel:setPosition(width/2,height/2)
				-- noDataLabel:setColor(G_ColorServerLocalBlue)
				backSprie:addChild(noDataLabel,2)
			else
				local rankStr = rankVo[3]
				local nameStr = rankVo[1]
				local valueStr = FormatNumber(rankVo[2])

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

function killRaceRankDialogSubTab12:dispose()
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer=nil
	end
	self.rankTv=nil
	self.layerNum=nil
	self.rankList = nil
	self.rankNum = nil
	self.changeIdxTb = nil
	self.showGrade = nil
	self.myRank = nil
end
