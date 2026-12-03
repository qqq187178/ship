-- 夺海奇兵 战斗记录
killRaceRecordDialog=commonDialog:new() 

function killRaceRecordDialog:new(parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	
	nc.bgLayer=nil
    nc.layerNum=nil
    nc.noEmailLabel=nil
	nc.recordTv = nil
    nc.recordList = nil
    nc.recordNum = nil
    nc.parent = parent
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/dimensionalWar/dimensionalWar.plist")
    return nc
end

-- 初始化战报列表
function killRaceRecordDialog:initRecordList()
	self.recordList = killRaceVoApi:getBattleRecordList()
	self.recordNum = SizeOfTable(self.recordList)
end

function killRaceRecordDialog:doUserHandler()
	self.topforbidSp:setPosition(ccp(-9999,-9999))
    self.bottomforbidSp:setPosition(ccp(-9999,-9999))
	self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSize.height-90-68))
	self.panelLineBg:setAnchorPoint(ccp(0.5,1))
	self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90))
	
	self.noEmailLabel=GetTTFLabel(getlocal("alliance_war_no_record"),30)
	self.noEmailLabel:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
	self.noEmailLabel:setColor(G_ColorGray)
	self.bgLayer:addChild(self.noEmailLabel,2)
	self.noEmailLabel:setVisible(false)

	local fontSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 20
    end
	local descLabel=GetTTFLabelWrap(getlocal("killRace_record_only_save"),fontSize,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	descLabel:setAnchorPoint(ccp(0.5,0.5))
	descLabel:setPosition(G_VisibleSizeWidth/2,25+descLabel:getContentSize().height/2)
	descLabel:setColor(G_ColorServerLocalBlue)
	self.bgLayer:addChild(descLabel,2)

	local function getListCallback()
		self:initRecordList()
    	self:initTv()
        if self.recordNum==0 and self.noEmailLabel then
			self.noEmailLabel:setVisible(true)
		end
    end
    killRaceVoApi:requestBattleRecordList(getListCallback)
end

function killRaceRecordDialog:initTv()

	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

	local function callBack(...)
    	return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 	self.recordTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-50,G_VisibleSizeHeight-95-73),nil)
    self.recordTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.recordTv:setPosition(ccp(25,73))
    self.recordTv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.recordTv,2)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setAnchorPoint(ccp(0.5,0))
    topForbidSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90))
    topForbidSp:setTouchPriority(-(self.layerNum-1)*20-4)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp,1)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setAnchorPoint(ccp(0.5,1))
    bottomForbidSp:setPosition(ccp(G_VisibleSizeWidth/2,self.recordTv:getPositionY()-5))
    bottomForbidSp:setTouchPriority(-(self.layerNum-1)*20-4)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp,1)

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function killRaceRecordDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.recordNum
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(G_VisibleSizeWidth-50,125)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local reportVo=self.recordList[idx+1]
		if reportVo then
			-- 战报id
			local recordId=reportVo[1]
			-- 敌人昵称
			local enemyName=killRaceVoApi:getRobotNameStr(reportVo[2]) 
			-- 获得积分
			local getPoint=reportVo[3]
			-- 大段位上升
			local gradeUp=reportVo[4]
			-- 小段位上升
			local queueUp=reportVo[5]
			-- 是否胜利
			local isVictory=reportVo[6]
			-- 战斗时间
			local timeStr=G_getDateStr(reportVo[7],true)
			-- 段位是否变化
			local changeFlag = false
			if (gradeUp>0) and (queueUp>0) then
				changeFlag = true
			end
			
			local fontSize = 22
		    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
		        fontSize = 20
		    end

			local function cellClick(object,name,tag)
				self:cellClick(tag,reportVo)
			end
			local backSprie = LuaCCSprite:createWithSpriteFrameName("newLetterBgRead.png",cellClick)
			backSprie:setAnchorPoint(ccp(0.5,0.5))
			backSprie:setTag(recordId)
			backSprie:setIsSallow(false)
			backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
			backSprie:setPosition(ccp((G_VisibleSizeWidth-50)/2,125/2))
			cell:addChild(backSprie,1)

			local bgWidth=backSprie:getContentSize().width
			local bgHeight=backSprie:getContentSize().height

			local bgLine = CCSprite:createWithSpriteFrameName("newLetterBgline.png")
			bgLine:setScaleX((backSprie:getContentSize().width - 20)/bgLine:getContentSize().width)
			bgLine:setPosition(ccp(bgWidth/2,bgHeight-44))
			backSprie:addChild(bgLine,2)

			-- local emailIcon=CCSprite:createWithSpriteFrameName("newLetterIconRead.png")
			-- emailIcon:setAnchorPoint(ccp(0.5,0.5))
			-- emailIcon:setPosition(ccp(35,bgHeight-22))
			-- local iconScale = 40/emailIcon:getContentSize().width
			-- emailIcon:setScale(iconScale)
			-- backSprie:addChild(emailIcon,2)

			local timeLabel=GetTTFLabel(timeStr,fontSize)
			timeLabel:setAnchorPoint(ccp(0,0.5))
			timeLabel:setPosition(15,bgHeight-22)
			backSprie:addChild(timeLabel,2)
			
			local typeIconPic = "killRace_email_type_1.png"
			if changeFlag==true then
				typeIconPic = "dwArrow1.png"
			end
			local typeIcon = CCSprite:createWithSpriteFrameName(typeIconPic)
			typeIcon:setAnchorPoint(ccp(0.5,0.5))
			typeIcon:setPosition(ccp(55,bgHeight/2-20))
			backSprie:addChild(typeIcon,2)

			-- 标题
			local challengeStr=getlocal("killRace_battle_record_desc",{enemyName})
			local challengeLabel=GetTTFLabelWrap(challengeStr,fontSize,CCSizeMake(bgWidth-230,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			challengeLabel:setAnchorPoint(ccp(0,0.5))
			challengeLabel:setPosition(ccp(typeIcon:getPositionX()+23+10,typeIcon:getPositionY()))
			backSprie:addChild(challengeLabel,2)

			-- 得分
			if getPoint then
				local getPointLabel=GetTTFLabelWrap(getlocal("serverwar_point").."+"..getPoint,fontSize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				getPointLabel:setAnchorPoint(ccp(1,0.5))
				getPointLabel:setPosition(ccp(bgWidth-8,timeLabel:getPositionY()))
				getPointLabel:setColor(G_ColorServerLocalBlue)
				backSprie:addChild(getPointLabel,2)
			end

			-- 段位提升
			if changeFlag==true then

				-- 晋级
				local gradeUpLabel=GetTTFLabelWrap(getlocal("killRace_Grade_change_1"),fontSize,CCSizeMake(bgWidth/2-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
				gradeUpLabel:setAnchorPoint(ccp(0,0.5))
				gradeUpLabel:setPosition(ccp(bgWidth/2,timeLabel:getPositionY()))
				gradeUpLabel:setColor(G_ColorGreenLine)
				backSprie:addChild(gradeUpLabel,2)

				-- 段位图标
				local gradeIcon = killRaceVoApi:getGradeIcon(gradeUp,queueUp)
				gradeIcon:setAnchorPoint(ccp(0.5,0.5))
				local gradeScale = 70/gradeIcon:getContentSize().width
				gradeIcon:setScale(gradeScale)
				gradeIcon:setPosition(ccp(bgWidth-65,typeIcon:getPositionY()))
				backSprie:addChild(gradeIcon,2)
			else
				local victoryStr = getlocal("fight_content_result_win")
				local victoryColor = G_ColorKillRaceVictory
				if isVictory<0 then
					victoryStr = getlocal("fight_content_result_defeat")
					victoryColor = G_ColorKillRaceLose
				end
				local victorySize = 30
				if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
					victorySize = 25
				end
				-- 是否获胜
				local victoryLb = GetTTFLabelWrap(victoryStr,victorySize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
				victoryLb:setAnchorPoint(ccp(0.5,0.5))
				victoryLb:setPosition(ccp(bgWidth-65,typeIcon:getPositionY()))
				victoryLb:setColor(victoryColor)
				backSprie:addChild(victoryLb,2)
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

--点击了cell或cell上某个按钮
function killRaceRecordDialog:cellClick(recordId,recordInfo)
    if self.recordTv and self.recordTv:getScrollEnable()==true and self.recordTv:getIsScrolled()==false then
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
		local function showDetailHandler(data)
   			local dateTb=data
   			dateTb.killRace = recordInfo
   			killRaceVoApi:showRecordDetailDialog(self.layerNum+1,dateTb)
		end
		local content = killRaceVoApi:getBattleRecordContent(recordId)
		if content then
			showDetailHandler(content)
		else
			local function contentCallBack()
				local newContent = killRaceVoApi:getBattleRecordContent(recordId)
				showDetailHandler(newContent)
			end
			killRaceVoApi:requestBattleRecordContent(contentCallBack,recordId)
		end
    end
end

--设置对话框里的tableView
function killRaceRecordDialog:initTableView()

end

function killRaceRecordDialog:tick()
	
end

function killRaceRecordDialog:dispose()

	self.bgLayer=nil
    self.layerNum=nil
    self.noEmailLabel=nil
	self.recordTv = nil
    self.recordList = nil
    self.recordNum = nil
    if self.parent and self.parent.backToMainDialogHandler then
		self.parent:backToMainDialogHandler()
		self.parent = nil
	end
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/dimensionalWar/dimensionalWar.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/dimensionalWar/dimensionalWar.pvr.ccz")
end






