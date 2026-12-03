-- 夺海奇兵 段位进阶介绍
killRaceGradeInfoDialog=commonDialog:new{} 

function killRaceGradeInfoDialog:new(parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

	nc.expandIdx={} -- 用于存储展开cell
	nc.expandHeightHigh = 800 -- 展开时，包含标题的cell高度
	nc.expandHeightLow = 356 -- 展开式，不包含标题的cell高度
    nc.normalHeight = 156 -- 关闭时，包含标题的cell高度
    nc.tvNum = 0 -- tableview的cell数量
    nc.defaultExpandIdx = nil -- 默认展开的cell idx
    nc.parent = parent

    return nc
end

function killRaceGradeInfoDialog:initGradeData()

	local gradeCfg = killRaceCfgVer.groupMsg
	self.tvNum = SizeOfTable(gradeCfg)
end

--设置对话框里的tableView
function killRaceGradeInfoDialog:initTableView(height,posY)
	self.topforbidSp:setPosition(ccp(-9999,-9999))
    self.bottomforbidSp:setPosition(ccp(-9999,-9999))
	self.panelLineBg:setAnchorPoint(ccp(0.5,1))
	self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-100))
	self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight-100-28))

	local fontSize = 25
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
		fontSize = 22
	end
	local descLb = GetTTFLabelWrap(getlocal("killRace_grade_info_desc"),G_t5,CCSizeMake(G_VisibleSizeWidth-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	descLb:setAnchorPoint(ccp(0,0.5))
	descLb:setPosition(ccp(40,G_VisibleSizeHeight-160))
	descLb:setColor(G_ColorServerLocalBlue)
	self.bgLayer:addChild(descLb)

	local function infoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local td=smallDialog:new()
        local str1 = getlocal("killRace_grade_info_1")
        local str2 = getlocal("killRace_grade_info_2")
        local str3 = getlocal("killRace_grade_info_3")
        local str4 = getlocal("killRace_grade_info_4")
        local str5 = getlocal("killRace_grade_info_5")
        local tabStr = {" ",str5,str4,str3,str2,str1," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoHandler)
    menuItemDesc:setPosition(ccp(G_VisibleSizeWidth-65,descLb:getPositionY()))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setPosition(ccp(0,0))
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(menuDesc,1)

    self:initGradeData()

    local function callBack(...)
		return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-50,G_VisibleSizeHeight-260),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(25,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setAnchorPoint(ccp(0.5,0))
    topForbidSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-225))
    topForbidSp:setTouchPriority(-(self.layerNum-1)*20-3)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp,1)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setAnchorPoint(ccp(0.5,1))
    bottomForbidSp:setPosition(ccp(G_VisibleSizeWidth/2,self.tv:getPositionY()-5))
    bottomForbidSp:setTouchPriority(-(self.layerNum-1)*20-3)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp,1)

    -- 当前大段位，默认展开下一段位的进阶内容，下一段位的cellIdx正好等于当前段位的值，因为cellIdx从0开始
    local nowGrade = killRaceVoApi:getNowGrade()
    if nowGrade<5 then -- 达到王者则不自动展开
    	local cellIndex = nowGrade
    	if nowGrade==1 or killRaceVoApi:getNowQueue()==4 then
    		cellIndex = nowGrade + 1
    	end
    	self.defaultExpandIdx = 5-(cellIndex)
    	if self.defaultExpandIdx<self.tvNum then
	    	-- 展开的idx需要+1000
	    	self:cellClick(self.defaultExpandIdx+1000)
	    end
	end

	-- 引导下一步
    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==39)then
        otherGuideMgr:toNextStep(40)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function killRaceGradeInfoDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return (self.tvNum+4)
	elseif fn=="tableCellSizeForIndex" then
	    local tmpSize
	    if self.expandIdx["k"..idx]~=nil then
			tmpSize=CCSizeMake(G_VisibleSizeWidth-50,self:getCellHeight(idx))
		else
			tmpSize=CCSizeMake(G_VisibleSizeWidth-50,self.normalHeight)
		end
	    return tmpSize
	elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        if idx<self.tvNum then
			self:loadCCTableViewCell(cell,idx,self.refresh)
		end
		return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
		
    elseif fn=="ccScrollEnable" then
    end
end

--创建或刷新CCTableViewCell
function killRaceGradeInfoDialog:loadCCTableViewCell(cell,idx)
	
	local gradeCfg = killRaceCfgVer.groupMsg[self.tvNum-idx]

    local expanded=false
    local cellWidth = G_VisibleSizeWidth-50
	if self.expandIdx["k"..idx]==nil then
	    expanded=false
	else
	    expanded=true
	end
	if expanded then
	    cell:setContentSize(CCSizeMake(cellWidth,self:getCellHeight(idx)))
	else
	    cell:setContentSize(CCSizeMake(cellWidth,self.normalHeight))
	end

    local function cellClick(hd,fn,idx)
    	self:cellClick(idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),cellClick)
    backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-50,150))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setTag(1000+idx)
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
	backSprie:setPosition(ccp(cellWidth/2,cell:getContentSize().height-3))
    cell:addChild(backSprie,1)

    local iconWidth = 120
    local gradeIconSp = killRaceVoApi:getGradeIcon(self.tvNum-idx)
    gradeIconSp:setAnchorPoint(ccp(0.5,0.5))
    gradeIconSp:setPosition(ccp(20+iconWidth/2,backSprie:getContentSize().height/2))
    local iconScale = iconWidth/gradeIconSp:getContentSize().width
    gradeIconSp:setScale(iconScale)
    backSprie:addChild(gradeIconSp)

    local fontSize = 25
    if G_isLongLanguage() then
    	fontSize = 20
    end
	local gradeNameStr=killRaceVoApi:getGradeName(self.tvNum-idx)
	local gradeNameLb=GetTTFLabelWrap(gradeNameStr,G_t4,CCSizeMake(cellWidth/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	gradeNameLb:setAnchorPoint(ccp(0,1))
	gradeNameLb:setPosition(gradeIconSp:getPositionX()+iconWidth/2+20,gradeIconSp:getPositionY()+iconWidth/2-3)
	-- gradeNameLb:setColor(G_ColorServerLocalBlue)
	backSprie:addChild(gradeNameLb)

	-- 段位总容量
	local gradeNum = 0
	for k,v in pairs(gradeCfg) do
		if v.numLimit then
			gradeNum = gradeNum + v.numLimit
		end
	end
	if gradeNum<0 then
		gradeNum = getlocal("killRace_grade_no_max")
	end
	local gradeNumLb=GetTTFLabelWrap(getlocal("killRace_grade_all_num",{gradeNum}),G_t6,CCSizeMake(cellWidth/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
	gradeNumLb:setAnchorPoint(ccp(0,0))
	gradeNumLb:setPosition(gradeIconSp:getPositionX()+iconWidth/2+20,gradeIconSp:getPositionY()-iconWidth/2+3)
	backSprie:addChild(gradeNumLb)

	local addSp 
	if expanded==false then
		addSp=CCSprite:createWithSpriteFrameName("newUI_moreBtn.png")
    else
		addSp=CCSprite:createWithSpriteFrameName("newUI_lessBtn.png")
	end
	addSp:setAnchorPoint(ccp(1,0))
	addSp:setPosition(ccp(cellWidth-20,10))
	backSprie:addChild(addSp)

	if expanded==true then --显示展开信息
	    local function touchHander()
	    end
	    local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_detail_bg.png",CCRect(25, 25, 5, 5),function()end)
	    exBg:setContentSize(CCSize(cellWidth-16,cell:getContentSize().height-backSprie:getContentSize().height-10+7))
	    exBg:setAnchorPoint(ccp(0.5,1))
	   	exBg:setPosition(ccp(cellWidth/2,backSprie:getPositionY()-backSprie:getContentSize().height+7))
	    exBg:setTag(2)
	    cell:addChild(exBg)

	 --    local showType = 1   -- 显示类型 1=标准 2=进度
	 --    local gradeIdx = self.tvNum-idx -- 当前显示的段位
	 --    local nowGrade = killRaceVoApi:getNowGrade()
	 --    local nowQueue = killRaceVoApi:getNowQueue()
	 --    if gradeIdx==1 then
	 --    elseif nowGrade==1 and gradeIdx==(nowGrade+1) then
	 --    	showType = 2
	 --    elseif nowGrade==gradeIdx and gradeIdx~=5 then
	 --    	if nowQueue<4 then
		--     	showType = 2
		--     else
		--     	showType = 1
		--     end
		-- elseif (gradeIdx-nowGrade)==1 and nowQueue==4 then
		-- 	showType = 2
	 --    end
	 --    -- 显示进度信息
	 --    if showType==2 then
		-- 	self:exbgCellForGradeSchedule(gradeCfg,exBg,idx)
		-- else
			-- 显示标准信息
			self:exbgCellForGradeStandard(gradeCfg,exBg,idx)
		-- end
	end
end

-- 显示进度信息
function killRaceGradeInfoDialog:exbgCellForGradeSchedule(gradeCfg,parent,idx)

	local gradeIdx = self.tvNum-idx
	local gradeTaskCfg = killRaceCfg.levelTask[gradeIdx]

	local bgWidth = parent:getContentSize().width
	local bgHeight = parent:getContentSize().height
	
	local titleBg = CCSprite:createWithSpriteFrameName("killRace_header_bg_2.png")
	titleBg:setAnchorPoint(ccp(0.5,1))
	titleBg:setPosition(ccp(bgWidth/2,bgHeight-20))
	parent:addChild(titleBg)

	local fontSize = 25
	local fontWidth = 350
    if G_isLongLanguage() then
    	fontSize = 20
    	fontWidth = titleBg:getContentSize().width-60
    end
    local reachGrade = killRaceVoApi:getNowGrade()
    local reachQueue = killRaceVoApi:getNowQueue()
    local showType = 1
    if gradeIdx==reachGrade then
    	reachQueue = reachQueue + 1
    	showType = 2
    else
    	reachGrade = reachGrade + 1
    	reachQueue = 1
    end
	local titleLb = GetTTFLabelWrap(getlocal("killRace_grade_info_reach",{killRaceVoApi:getGradeName(reachGrade,reachQueue)}),G_t4,CCSizeMake(titleBg:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(bgWidth/2,titleBg:getPositionY()-titleBg:getContentSize().height/2))
	parent:addChild(titleLb)

	local posY = titleBg:getPositionY() - titleBg:getContentSize().height - 10

	if gradeTaskCfg==nil then
		local nullLb = GetTTFLabelWrap(getlocal("alliance_info_content"),G_t6,CCSizeMake(titleBg:getContentSize().width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
		nullLb:setAnchorPoint(ccp(0.5,1))
		nullLb:setPosition(ccp(bgWidth/2,posY))
		parent:addChild(nullLb)
		do return end
	else
		for k,v in pairs(gradeTaskCfg.t) do
			local taskStr = ""
			local schedule = 0
			local need = 0
			if k==1 then
				schedule = killRaceVoApi:getNowPoint()
				if reachQueue==1 then
					need = v
				else
					need = gradeCfg[reachQueue].scoreRequire
				end
				taskStr = k.."."..getlocal("killRace_grade_task_desc_"..k,{schedule.."/"..need})
			elseif k==2 then
				schedule = killRaceVoApi:getTotalKillNum()
				need = v
				taskStr = k.."."..getlocal("killRace_grade_task_desc_"..k,{schedule.."/"..need})
			elseif k==3 then
				schedule = killRaceVoApi:getTotalBattleNum()
				need = v
				taskStr = k.."."..getlocal("killRace_grade_task_desc_"..k,{killRaceVoApi:getGradeName(gradeIdx-1),schedule.."/"..need})
			end
			local taskLb = GetTTFLabelWrap(taskStr,G_t6,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			taskLb:setAnchorPoint(ccp(0.5,1))
			taskLb:setPosition(ccp(bgWidth/2,posY))
			parent:addChild(taskLb)

			if schedule>=need then
				taskLb:setColor(G_ColorGray)

				local finishedSp=CCSprite:createWithSpriteFrameName("daily_active_reward_ok.png")
                finishedSp:setAnchorPoint(ccp(1,0.5))
                finishedSp:setPosition(ccp(taskLb:getPositionX()-taskLb:getContentSize().width/2-5,taskLb:getPositionY()-taskLb:getContentSize().height/2))
                finishedSp:setScale(22/finishedSp:getContentSize().height)
                parent:addChild(finishedSp,1)
			end

			posY = posY - taskLb:getContentSize().height - 5
		end
	end

	posY = posY - 10

	-- 分割线
    local lineSp = CCSprite:createWithSpriteFrameName("killRace_blue_line.png")
    lineSp:setAnchorPoint(ccp(0.5,0.5))
    lineSp:setPosition(ccp(bgWidth/2,posY))
    parent:addChild(lineSp)

    posY = posY - 10

    -- 小段位数量
    local queueNum = SizeOfTable(gradeCfg)
    -- 多于1才显示
    if queueNum>1 then
    	for k=queueNum,1,-1 do

    		local cfg = gradeCfg[k]
			local iconWidth = 80
		    local gradeIconSp = killRaceVoApi:getGradeIcon(self.tvNum-idx)
		    gradeIconSp:setAnchorPoint(ccp(0.5,0.5))
		    posY = posY - 10
		    gradeIconSp:setPosition(ccp(40+iconWidth/2,posY-iconWidth/2))
		    local iconScale = iconWidth/gradeIconSp:getContentSize().width
		    gradeIconSp:setScale(iconScale)
		    parent:addChild(gradeIconSp)

		    local defaultStar = CCSprite:createWithSpriteFrameName("killRace_star_icon.png")
			local posTb = G_getIconSequencePosx(2,defaultStar:getContentSize().width*iconScale,gradeIconSp:getPositionX(),k)
		    -- 显示小段位
		    for i=1,k,1 do
				local starIcon = CCSprite:createWithSpriteFrameName("killRace_star_icon.png")
				starIcon:setAnchorPoint(ccp(0.5,0.5))
				starIcon:setPosition(ccp(posTb[i],gradeIconSp:getPositionY()-iconWidth/2+5))
				starIcon:setScale(iconScale)
				parent:addChild(starIcon)
		    end

			local pointLb=GetTTFLabelWrap(getlocal("serverwar_point").."："..cfg.scoreRequire,G_t11,CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			pointLb:setAnchorPoint(ccp(0,0.5))
			pointLb:setPosition(ccp(gradeIconSp:getPositionX()+iconWidth/2+50,gradeIconSp:getPositionY()))
			parent:addChild(pointLb)

			local haveNum = cfg.numLimit
			if haveNum<0 then
				haveNum = getlocal("killRace_grade_no_max")
			end
			local haveNumLb=GetTTFLabelWrap(getlocal("killRace_grade_have_num").."："..haveNum,G_t5,CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			haveNumLb:setAnchorPoint(ccp(0,0.5))
			haveNumLb:setPosition(ccp(pointLb:getPositionX()+pointLb:getContentSize().width+40,pointLb:getPositionY()))
			parent:addChild(haveNumLb)

			posY = posY - iconWidth - 15

			-- 分割线
		    local lineSp1 = CCSprite:createWithSpriteFrameName("killRace_blue_line.png")
		    lineSp1:setAnchorPoint(ccp(0.5,0.5))
		    lineSp1:setPosition(ccp(bgWidth/2,posY))
		    parent:addChild(lineSp1)
		end
    end
end

-- 显示标准信息
function killRaceGradeInfoDialog:exbgCellForGradeStandard(gradeCfg,parent,idx)

	local gradeIdx = self.tvNum-idx
	local gradeTaskCfg = killRaceCfg.levelTask[gradeIdx]

	local bgWidth = parent:getContentSize().width
	local bgHeight = parent:getContentSize().height
	
	local titleBg = CCSprite:createWithSpriteFrameName("killRace_header_bg_2.png")
	titleBg:setAnchorPoint(ccp(0.5,1))
	titleBg:setPosition(ccp(bgWidth/2,bgHeight-20))
	parent:addChild(titleBg)

	local fontSize = 25
	local fontWidth = 250
    if G_isLongLanguage() then
    	fontSize = 20
    	fontWidth = titleBg:getContentSize().width-60
    end
	local titleLb = GetTTFLabelWrap(getlocal("killRace_grade_info_reach",{killRaceVoApi:getGradeName(gradeIdx)}),G_t4,CCSizeMake(titleBg:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(bgWidth/2,titleBg:getPositionY()-titleBg:getContentSize().height/2))
	parent:addChild(titleLb)

	local posY = titleBg:getPositionY() - titleBg:getContentSize().height - 10

	if gradeTaskCfg==nil then
		local nullLb = GetTTFLabelWrap(getlocal("alliance_info_content"),G_t6,CCSizeMake(titleBg:getContentSize().width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
		nullLb:setAnchorPoint(ccp(0.5,1))
		nullLb:setPosition(ccp(bgWidth/2,posY))
		parent:addChild(nullLb)
		do return end
	else
		for k,v in pairs(gradeTaskCfg.t) do
			local taskStr = ""
			if k==3 then
				taskStr = k.."."..getlocal("killRace_grade_task_desc_"..k,{killRaceVoApi:getGradeName(gradeIdx-1),v})
			else
				taskStr = k.."."..getlocal("killRace_grade_task_desc_"..k,{v})
			end
			local taskLb = GetTTFLabelWrap(taskStr,G_t6,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			taskLb:setAnchorPoint(ccp(0.5,1))
			taskLb:setPosition(ccp(bgWidth/2,posY))
			parent:addChild(taskLb)

			posY = posY - taskLb:getContentSize().height - 5
		end
	end

	posY = posY - 10

	-- 分割线
    local lineSp = CCSprite:createWithSpriteFrameName("killRace_blue_line.png")
    lineSp:setAnchorPoint(ccp(0.5,0.5))
    lineSp:setPosition(ccp(bgWidth/2,posY))
    parent:addChild(lineSp)

    posY = posY - 10

    -- 小段位数量
    local queueNum = SizeOfTable(gradeCfg)
    -- 多于1才显示
    if queueNum>1 then
    	for k=queueNum,1,-1 do

    		local cfg = gradeCfg[k]
			local iconWidth = 80
		    local gradeIconSp = killRaceVoApi:getGradeIcon(self.tvNum-idx)
		    gradeIconSp:setAnchorPoint(ccp(0.5,0.5))
		    posY = posY - 10
		    gradeIconSp:setPosition(ccp(40+iconWidth/2,posY-iconWidth/2))
		    local iconScale = iconWidth/gradeIconSp:getContentSize().width
		    gradeIconSp:setScale(iconScale)
		    parent:addChild(gradeIconSp)

		    local defaultStar = CCSprite:createWithSpriteFrameName("killRace_star_icon.png")
			local posTb = G_getIconSequencePosx(2,defaultStar:getContentSize().width*iconScale,gradeIconSp:getPositionX(),k)
		    -- 显示小段位
		    for i=1,k,1 do
				local starIcon = CCSprite:createWithSpriteFrameName("killRace_star_icon.png")
				starIcon:setAnchorPoint(ccp(0.5,0.5))
				starIcon:setPosition(ccp(posTb[i],gradeIconSp:getPositionY()-iconWidth/2+5))
				starIcon:setScale(iconScale)
				parent:addChild(starIcon)
		    end

			local pointLb=GetTTFLabelWrap(getlocal("serverwar_point").."："..cfg.scoreRequire,G_t11,CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			pointLb:setAnchorPoint(ccp(0,0.5))
			pointLb:setPosition(ccp(gradeIconSp:getPositionX()+iconWidth/2+50,gradeIconSp:getPositionY()))
			parent:addChild(pointLb)

			local haveNum = cfg.numLimit
			if haveNum<0 then
				haveNum = getlocal("killRace_grade_no_max")
			end
			local haveNumLb=GetTTFLabelWrap(getlocal("killRace_grade_have_num").."："..haveNum,G_t5,CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			haveNumLb:setAnchorPoint(ccp(0,0.5))
			haveNumLb:setPosition(ccp(pointLb:getPositionX()+pointLb:getContentSize().width+40,pointLb:getPositionY()))
			parent:addChild(haveNumLb)

			posY = posY - iconWidth - 15

			-- 分割线
		    local lineSp1 = CCSprite:createWithSpriteFrameName("killRace_blue_line.png")
		    lineSp1:setAnchorPoint(ccp(0.5,0.5))
		    lineSp1:setPosition(ccp(bgWidth/2,posY))
		    parent:addChild(lineSp1)
		end
    end
end

--点击了cell或cell上某个按钮
function killRaceGradeInfoDialog:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
        if self.expandIdx["k"..(idx-1000)]==nil then
            self.expandIdx["k"..(idx-1000)]=idx-1000
            self.tv:openByCellIndex(idx-1000,self.normalHeight)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,self:getCellHeight(idx-1000))
        end
    end
end

function killRaceGradeInfoDialog:getCellHeight(idx)
	local expandHeight
	if idx==0 or idx==4 then
		expandHeight = self.expandHeightLow
	else
		expandHeight = self.expandHeightHigh 
	end
    return expandHeight
end


--用户处理特殊需求,没有可以不写此方法
function killRaceGradeInfoDialog:doUserHandler()
end

function killRaceGradeInfoDialog:dispose()

	self.expandIdx=nil -- 用于存储展开cell
	self.expandHeightHigh = 800 -- 展开时，包含标题的cell高度
	self.expandHeightLow = 356 -- 展开式，不包含标题的cell高度
    self.normalHeight = 156 -- 关闭时，包含标题的cell高度
    self.tvNum = 0 -- tableview的cell数量
    self.defaultExpandIdx = nil
    if self.parent and self.parent.backToMainDialogHandler then
		self.parent:backToMainDialogHandler()
		self.parent = nil
	end
	-- 引导下一步
    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==41)then
        otherGuideMgr:toNextStep(42)
    end
end
