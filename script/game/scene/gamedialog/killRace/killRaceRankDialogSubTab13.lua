-- 夺海奇兵 最强王者段位排行榜
killRaceRankDialogSubTab13={}

function killRaceRankDialogSubTab13:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.layerNum = nil
	nc.rankTv= nil
	nc.rankList = nil
	nc.rankNum = 0
	nc.showGrade = 5
	return nc
end

function killRaceRankDialogSubTab13:initRankList()
	self.rankList = killRaceVoApi:gradeRankListGet(self.showGrade)
	if self.rankList then
		self.rankNum = SizeOfTable(self.rankList)
	end
end

function killRaceRankDialogSubTab13:init(layerNum)
	self.layerNum=layerNum
	self.bgLayer=CCLayer:create()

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

		-- 青铜段位无排行榜
		local noRankLb = GetTTFLabelWrap(getlocal("killRace_rank_no_player"),G_t5,CCSizeMake(tipBg:getContentSize().width-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		noRankLb:setPosition(ccp(tipBg:getContentSize().width/2,tipBg:getContentSize().height/2))
		tipBg:addChild(noRankLb)
	end
	
	return self.bgLayer
end

function killRaceRankDialogSubTab13:initTableView()

	local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0
    self.rankTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-50,G_VisibleSizeHeight-250),nil)
    self.rankTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.rankTv:setPosition(ccp(27,30))
    self.bgLayer:addChild(self.rankTv,1)
    self.rankTv:setMaxDisToBottomOrTop(120)
end

function killRaceRankDialogSubTab13:eventHandler(handler,fn,idx,cel,type)
	if fn=="numberOfCellsInTableView" then
	   	return self.rankNum
   	elseif fn=="tableCellSizeForIndex" then
		local tmpSize=CCSizeMake(G_VisibleSizeWidth-50,180)
		return  tmpSize
   	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function()end)
	    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-50, 176))
	    backSprie:setAnchorPoint(ccp(0.5,0.5))
		backSprie:setPosition(ccp((G_VisibleSizeWidth-50)/2,180/2))
	    cell:addChild(backSprie,1)
		
		local width = backSprie:getContentSize().width
		local height = backSprie:getContentSize().height

		local fontSize=23
		if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="nl" then
	        fontSize=20
	    end
		
		local rankVo = self.rankList[idx+1]
		if rankVo then

			-- 排名
			local rankStr = rankVo[3] or 0 
			-- 姓名
			local nameStr = rankVo[1] or ""
			-- 积分
			local valueStr = getlocal("serverwar_reward_desc2",{FormatNumber(rankVo[2] or 0)})
			-- 头像
			local headPicId = rankVo[4] or 101
			-- 击杀数
			local killNumStr = getlocal("killRace_rank_kill_num").."："..(rankVo[5] or 0)
			-- 战损率 (不要怀疑我的英文水平，懒得改了)
			local killPerStr = getlocal("killRace_rank_kill_per").."："..((rankVo[6] or 0)/10).."%"
			-- 头像框与挂件
			local headPicBoxAdd = nil
			if rankVo[7] and rankVo[8] and rankVo[7]~="" and rankVo[8]~="" then -- 头像框
				headPicBoxAdd = {rankVo[7],rankVo[8]}
			end

			local rankLabel=GetTTFLabel(rankStr,G_t6)
			rankLabel:setAnchorPoint(ccp(0.5,0.5))
			rankLabel:setPosition(35,height/2)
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
		      	rankSp:setPosition(ccp(35,height/2))
				backSprie:addChild(rankSp,3)
				rankLabel:setVisible(false)
			end

			local posX = 60

			-- local photoBg1 = CCSprite:createWithSpriteFrameName("playerPhoto_defaultBox.png")
			local photoBg1 = playerVoApi:getPlayerPhotoSpGroup(headPicId,headPicBoxAdd,"playerPhoto_defaultBox.png",nil,nil,nil)
	        photoBg1:setAnchorPoint(ccp(0.5,0.5))
	        photoBg1:setPosition(ccp(posX+photoBg1:getContentSize().width/2,height/2))
	        local bgScale = (photoBg1:getContentSize().height-15)/photoBg1:getContentSize().height
	        photoBg1:setScale(bgScale)
	        backSprie:addChild(photoBg1)

			-- local headSp = playerVoApi:getPlayerPhotoSpById(headPicId)
			-- headSp:setAnchorPoint(ccp(0.5,0.5))
			-- headSp:setPosition(ccp(photoBg1:getContentSize().width/2,photoBg1:getContentSize().height/2))
			-- headSp:setScale((photoBg1:getContentSize().height-32)/headSp:getContentSize().height)
			-- photoBg1:addChild(headSp)

			-- if headPicBoxAdd then
	  --           local posTb = {ccp(headSp:getPositionX(),headSp:getPositionY()),ccp(headSp:getPositionX()-75,headSp:getPositionY()+75)}
	  --           local photoBoxSp = playerVoApi:createPhotoOthers(headPicBoxAdd,posTb,photoBg1:getContentSize().width-14,2,photoBg1)
	  --           if photoBoxSp then
	  --               photoBg1:setOpacity(0)
	  --           end
	  --       end

			local fontWidth = width - posX - photoBg1:getContentSize().width*bgScale - 10 - 170

			local nameLabel=GetTTFLabelWrap(nameStr,G_t6,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			nameLabel:setAnchorPoint(ccp(0,1))
			nameLabel:setPosition(posX+photoBg1:getContentSize().width*bgScale+15,photoBg1:getPositionY()+photoBg1:getContentSize().height/2*bgScale-3)
			backSprie:addChild(nameLabel,2)

			local valueLabel=GetTTFLabel(valueStr,G_t6,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			valueLabel:setAnchorPoint(ccp(0,1))
			valueLabel:setPosition(ccp(nameLabel:getPositionX(),nameLabel:getPositionY()-nameLabel:getContentSize().height-10))
			backSprie:addChild(valueLabel,2)

			local killNumLabel=GetTTFLabel(killNumStr,G_t6,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			killNumLabel:setAnchorPoint(ccp(0,1))
			killNumLabel:setPosition(ccp(valueLabel:getPositionX(),valueLabel:getPositionY()-valueLabel:getContentSize().height-10))
			backSprie:addChild(killNumLabel,2)

			local killPerLabel=GetTTFLabel(killPerStr,G_t6,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			killPerLabel:setAnchorPoint(ccp(0,1))
			killPerLabel:setPosition(ccp(killNumLabel:getPositionX(),killNumLabel:getPositionY()-killNumLabel:getContentSize().height-10))
			backSprie:addChild(killPerLabel,2)

			local gradeIconSp = killRaceVoApi:getGradeIcon(self.showGrade)
			gradeIconSp:setScale(110/gradeIconSp:getContentSize().width)
			gradeIconSp:setAnchorPoint(ccp(0.5,0.5))
			gradeIconSp:setPosition(ccp(width-85,height/2))
			backSprie:addChild(gradeIconSp)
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

function killRaceRankDialogSubTab13:dispose()
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer=nil
	end
	self.rankTv=nil
	self.layerNum=nil
	self.rankList = nil
	self.rankNum = nil
	self.showGrade = nil
end
