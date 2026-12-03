acZcrwDialog=commonDialog:new()

function acZcrwDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil

    self.showTasks = nil

    self.taskLayerTb = nil
    self.selectTaskType = 1
	self.taskTvTb = {}

    return nc
end 

function acZcrwDialog:initTableView()
    local function realSwitchSubTab()
		self:initTitle()
		if heroMinisterVoApi:isOpen() then
			heroMinisterVoApi:getInitData()
		end
        self:updateUI()
    end
    acZcrwVoApi:requestInitData(realSwitchSubTab)
end

function acZcrwDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bottomBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bottomBg:setAnchorPoint(ccp(0.5, 0))
    bottomBg:setPosition(ccp(G_VisibleSizeWidth/ 2, 12))
    if G_isIphoneX()==true then
        bottomBg:setScaleY(2)
    elseif G_isIphone5()==true then
        bottomBg:setScaleY(1.5)
    end
    self.bgLayer:addChild(bottomBg, 1)

    local vo=acZcrwVoApi:getAcVo()
    local cfg=vo.acCfg
    local fontSize = G_getLS(20,18)

    local sy=G_VisibleSizeHeight-80
	-- 顶上的banner
	local bkg = G_addSp_noPlist(self.bgLayer, "public/acZcrw/ac_zcrwBkg.jpg", ccp(G_VisibleSizeWidth*0.5,sy), {anchorCcp=ccp(0.5,1), childNum=1, touchNum=4, layerNum=self.layerNum})
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height

    -- banner下面的条
    local lineBannerSp = CCSprite:createWithSpriteFrameName("acLuckyCard2018_title_line.png")
    lineBannerSp:setAnchorPoint(ccp(0, 0))
    lineBannerSp:setScaleX(bkgW/lineBannerSp:getContentSize().width)
    lineBannerSp:setPosition(0, 0)
    bkg:addChild(lineBannerSp,1)

    -- i
    G_addInfoBtn(bkg, self.layerNum, ccp(bkgW-10, bkgH-10), 3, "ac_zcrw_info", {childNum=5, anchorCcp=ccp(1, 1), paramTb={{},{},{}}})
    -- 活动时间
    local timebg = G_addScale9Sp(bkg, ccp(bkgW/2, bkgH), "ac_zcrwTimeBg.png", CCRect(50,10,1,1), CCSizeMake(bkgW - 320, 25), {anchorCcp=ccp(0.5,1), childNum=2})
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, timebg:getContentSize().height/2), acZcrwVoApi:getTimeStr(), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    
    self.topBkg = bkg
    self.topBkgH = bkgH
    self.topBkgW = bkgW
end

-- 宝箱进度
function acZcrwDialog:initBoxContent()
    if self.tv==nil then
        local cellH = self.topBkgH * 0.5
        local len=1
        local function callFun(cell,idx,cellH)
            self:tvHandler(cell,idx,cellH)
        end
        local function callFun2(isMoved)
            self.isMoved = isMoved
        end
        if self.topBkg then
            self.tv = G_addTv(self.topBkg, ccp(0, 0), self.layerNum, CCSizeMake(self.topBkgW, cellH), callFun, callFun2, cellH, len, {childNum=3})
        end
	else
	   	self.tv:reloadData()
    end
end

function acZcrwDialog:tvHandler(cell,idx,cellH)

    local proX=50
    local vo = acZcrwVoApi:getAcVo()
    -- 本周积分
    local scoreLb = G_addWrapLb(cell, ccp(0, 15), getlocal("ac_zcrw_lb1", {vo.s}), G_getLS(20,16), 150, {fColor=G_ColorWhite, anchorCcp=ccp(0, 0), lbType="center", childNum=1})
    -- 宝箱进度条
    local proY=scoreLb:getPositionY() + scoreLb:getContentSize().height + 10
    -- 宝箱
    local boxNum = #vo.acCfg.scoreRewardList
    local canGetBoxNum = acZcrwVoApi:getBoxRewardPro() -- 可领取奖励的宝箱

	local maxPoint=vo.acCfg.scoreRewardList[boxNum].score
	local acPoint= math.min(vo.s, maxPoint)
    local function gerNexNum(i)
        if i<1 then
            return 0
        end
        return vo.acCfg.scoreRewardList[i].score
    end

    local function getPer()
        local pW=100/boxNum
        local per=0
        for i=1,boxNum do
            local preNum=gerNexNum(i-1)
            local curNum=gerNexNum(i)
            
            if acPoint>=curNum then
                per=per+pW
            else
                per=per+(acPoint-preNum)/(curNum-preNum)*pW
                return per
            end
        end
        return per
    end
    local per = getPer() 
    -- 进度条
    local loadingBg = CCSprite:createWithSpriteFrameName("ac_zcrwProBkg.png");
    loadingBg:setAnchorPoint(ccp(0,0.5));
    loadingBg:setPosition(proX, proY);
    cell:addChild(loadingBg,1);

    local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("ac_zcrwPro.png"));
    loadingProgress:setType(kCCProgressTimerTypeBar);
    loadingProgress:setMidpoint(ccp(0,0));
    loadingProgress:setBarChangeRate(ccp(1,0));
    loadingProgress:setAnchorPoint(ccp(0,0.5));
    loadingProgress:setPercentage(per);
    loadingProgress:setPosition(proX + 2, proY);
    cell:addChild(loadingProgress,2)

    -- 显示宝箱中的奖励信息
    local function showRewardFun(tag)
        local canGetBoxReward = acZcrwVoApi:checkCanGetBoxReward(tag)
        local btnStr = ""
        if tag > canGetBoxNum then -- 不能领的（积分不够）
            btnStr = getlocal("fight_close")
            G_showReward(vo.acCfg.scoreRewardList[tag].r, self.layerNum + 1, CCSizeMake(600, 550), _, getlocal("ac_zcrw_lb2"), getlocal("ac_zcrw_lb3"), btnStr, function()end)
            -- acZcrwVoApi:openBoxRewardPreviewDialog(tag, vo.acCfg.scoreRewardList[tag].r, self.layerNum + 1, btnStr, function()end)
            do return end
        else
            -- 领取宝箱奖励
            local function drawFun()
                local function requestCallBack()
					self:initBoxContent()
					if heroMinisterVoApi:isOpen() then
						heroMinisterVoApi:getInitData()
					end
                end
                acZcrwVoApi:getBoxReward(tag, requestCallBack)
            end
            
            if canGetBoxReward then -- 没领的
                btnStr = getlocal("daily_scene_get")
                G_showReward(vo.acCfg.scoreRewardList[tag].r, self.layerNum + 1, CCSizeMake(600, 550), _, getlocal("ac_zcrw_lb2"), getlocal("ac_zcrw_lb3"), btnStr, drawFun)
                -- acZcrwVoApi:openBoxRewardPreviewDialog(tag, vo.acCfg.scoreRewardList[tag].r, self.layerNum + 1, btnStr, drawFun)
                do return end
            else --领过的
                btnStr = getlocal("activity_hadReward")
                G_showReward(vo.acCfg.scoreRewardList[tag].r, self.layerNum + 1, CCSizeMake(600, 550), _, getlocal("ac_zcrw_lb2"), getlocal("ac_zcrw_lb3"), btnStr, function()end)
                -- acZcrwVoApi:openBoxRewardPreviewDialog(tag, vo.acCfg.scoreRewardList[tag].r, self.layerNum + 1, btnStr, function()end)
                do return end
            end
        end
    end

    local proW=loadingBg:getContentSize().width
    for i=1, boxNum do
        local need=vo.acCfg.scoreRewardList[i].score
        local bx=proX+proW/boxNum*(i)
        local fColor
        -- 判断领没领过
        local canGet = acZcrwVoApi:checkCanGetBoxReward(i)

        local boxPic="ac_zcrwBox"..i..".png"
        if i > canGetBoxNum then -- 不能领的
            G_addBtn(cell, self.layerNum, ccp(bx, proY), "", boxPic, boxPic, showRewardFun, {anchorCcp=ccp(0.5,0.5), tag=i, childNum=5, touchNum=5})
        else
            if canGet then -- 没领的
                fColor=G_ColorEquipGreen

                local boxSp=LuaCCSprite:createWithSpriteFrameName(boxPic,function()end)
                boxSp:setTouchPriority(-(self.layerNum-1)*20-4)
                boxSp:setPosition(ccp(bx, proY))
                cell:addChild(boxSp,6)
                
                -- 箱子晃来晃去的动画
                local time = 0.1
		        local rotate1=CCRotateTo:create(time, 30)
		        local rotate2=CCRotateTo:create(time, -30)
		        local rotate3=CCRotateTo:create(time, 20)
		        local rotate4=CCRotateTo:create(time, -20)
		        local rotate5=CCRotateTo:create(time, 0)
		        local delay=CCDelayTime:create(1)
		        local acArr=CCArray:create()
		        acArr:addObject(rotate1)
		        acArr:addObject(rotate2)
		        acArr:addObject(rotate3)
		        acArr:addObject(rotate4)
		        acArr:addObject(rotate5)
		        acArr:addObject(delay)
		        local seq=CCSequence:create(acArr)
		        local repeatForever=CCRepeatForever:create(seq)
                boxSp:runAction(repeatForever)
                
                local boxBtn = G_addBtn(cell, self.layerNum, ccp(bx, proY), "", boxPic, boxPic, showRewardFun, {anchorCcp=ccp(0.5,0.5), tag=i, childNum=5, touchNum=5})
                boxBtn:setOpacity(0)
            else --领过的
                local btn=G_addBtn(cell, self.layerNum, ccp(bx, proY), "", boxPic, boxPic, showRewardFun, {anchorCcp=ccp(0.5,0.5), tag=i, childNum=5, touchNum=5})
				btn:setOpacity(0)

				local boxSp = GraySprite:createWithSpriteFrameName(boxPic)
                boxSp:setPosition(ccp(bx, proY))
                cell:addChild(boxSp,6)
            end
		end
		-- 需要的积分值
        G_addWrapLb(cell, ccp(bx - 20, proY-40), need, 22, 100, {fColor=fColor, anchorCcp=ccp(0, 0.5), lbType="left",childNum=6})
    end
end

-- 任务数据
function acZcrwDialog:updateShowTasks()
    local vo = acZcrwVoApi:getAcVo()
    self.showTasks = {}
    for i = 1, #vo.acCfg.taskRewardList do
        local taskGroupData = acZcrwVoApi:getTaskInfo(i)
        table.insert(self.showTasks, taskGroupData)
    end
	self.taskCellNum = nil
end

-- 任务内容
function acZcrwDialog:initTaskContent()
	local vo = acZcrwVoApi:getAcVo()
	self.taskAwardNumTb = {0, 0, 0, 0} -- 记录每组任务中可领奖的任务数量
    if self.taskLayerTb==nil then
		self.taskLayerTb = {}
		self.selectTaskType = 1 -- 默认显示第一分页
		local layerCount = #vo.acCfg.taskRewardList
	    local tvWidth = G_VisibleSizeWidth-30
	    local taskTabPosY = G_VisibleSizeHeight-80-self.topBkgH
	    local tvHeight = taskTabPosY-50-25
	    local cellHeight = 150

	    for kk=1,layerCount do

	        local layer = CCLayer:create()
	        layer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	        layer:setAnchorPoint(ccp(0,0))
	        layer:setPosition(-9999,0)
	        layer:setVisible(false)
	        self.bgLayer:addChild(layer, 2)
			self.taskLayerTb[kk] = layer

	        if kk==self.selectTaskType then
	            layer:setPositionX(0)
	            layer:setVisible(true)
			end
			
    		local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    		blackBg:setContentSize(CCSize(G_VisibleSizeWidth - 20, taskTabPosY))
    		blackBg:setAnchorPoint(ccp(0, 0))
    		blackBg:setPosition(10,10)
    		layer:addChild(blackBg,1)



	        local layerTv = nil
	        local function showTvCallBack(handler,fn,idx,cel)
	            if fn=="numberOfCellsInTableView" then
	                return self:getTaskCellNum(kk)
	            elseif fn=="tableCellSizeForIndex" then
	                return CCSizeMake(tvWidth,cellHeight)
	            elseif fn=="tableCellAtIndex" then
	                local cell=CCTableViewCell:new()
	                cell:autorelease()

                    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_jtczyl_cell.png", CCRect(350,100,1,1), function () end)
                    backSprie:setContentSize(CCSizeMake(tvWidth-10, cellHeight-5))
                    backSprie:setPosition(ccp(5, cellHeight-5))
                    backSprie:setAnchorPoint(ccp(0, 1))
                    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
                    cell:addChild(backSprie)

					local bgWidth = backSprie:getContentSize().width
					local bgHeight = backSprie:getContentSize().height

					local task = self.showTasks[kk][idx+1]
					local taskCfg = task.cfg

					-- 任务名字
					local maxNum = taskCfg.value
					local curNum = math.min(maxNum, task.info[1])
					local taskName=G_getTaskName(taskCfg.type,{FormatNumber(curNum),FormatNumber(maxNum)})
					local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(22,18), CCSizeMake(350, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
					taskNameLb:setPosition(10, G_getH(backSprie)-5)
					taskNameLb:setAnchorPoint(ccp(0, 1))
					backSprie:addChild(taskNameLb, 1)

					-- 奖励积分数量
					local titleScoreLb = GetTTFLabelWrap(getlocal("ac_Hfdz_task_lb",{taskCfg.score}), G_getLS(22,18), CCSizeMake(225, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
					titleScoreLb:setPosition(G_getW(backSprie) - 25, G_getH(backSprie) - 5)
					titleScoreLb:setAnchorPoint(ccp(1, 1))
					titleScoreLb:setColor(G_ColorGreenTask)
					backSprie:addChild(titleScoreLb, 2)

					local function checkTvScroll()
						if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
							return true
						else
							return false
						end
					end
					
					-- 奖励
					local award = FormatItem(taskCfg.r, true, true)
					for j = 1, #award do
						local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum, checkTvScroll)
						icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
						icon:setAnchorPoint(ccp(0, 0))
						icon:setPosition(ccp(15 + (j - 1) * 90, 15))
						backSprie:addChild(icon, 1)
						
						local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
						numLabel:setAnchorPoint(ccp(1, 0))
						numLabel:setPosition(icon:getContentSize().width - 10, 5)
						icon:addChild(numLabel, 1)
					end
					
					-- 按钮
					local taskIndex = taskCfg.index

					 -- 0 前往 1 可领取但是没领取 2 已领取
					local taskState = acZcrwVoApi:getTaskAwardState(kk, taskIndex)
					local btnStr = ""
					if taskState == 0 then
						btnStr = getlocal("activity_heartOfIron_goto")
						if taskCfg.type == "login" then
							btnStr = getlocal("ac_zcrw_btnStr1")
						end
					elseif taskState == 1 then -- 可领取且未领取
						btnStr = getlocal("daily_scene_get")
						self.taskAwardNumTb[kk] = self.taskAwardNumTb[kk] + 1
					elseif taskState == 2 then --已领取
						btnStr = getlocal("activity_hadReward")
					end
					
					local function listBtnCallback()
						PlayEffect(audioCfg.mouseClick)
						
						if taskState == 0 then
							-- 前往
							G_goToDialog(taskCfg.type, self.layerNum + 1, true)
						elseif taskState == 1 then
							-- 领任务奖励
							local function callBack()
								self:updateUI()
							end
							acZcrwVoApi:getTaskReward(kk, taskIndex, callBack)
						end
					end
					local btnItem
					if taskState == 0 then
						btnItem = GetButtonItem("dailyTask3_btn.png","dailyTask3_btnDown.png","dailyTask3_btnDown.png", listBtnCallback, nil, " ", G_getLS(22,18))
					else
						btnItem = GetButtonItem("acNszb_btn.png","acNszb_btnDown.png","acNszb_btnDown.png", listBtnCallback, nil, " ", G_getLS(22,18))
					end

					local btnMenu = CCMenu:createWithItem(btnItem);
					btnMenu:setPosition(ccp(515, 45))
					btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 3);
					backSprie:addChild(btnMenu, 1)
					
					local btnLabel = GetTTFLabel(btnStr, G_getLS(25,20))
					btnLabel:setAnchorPoint(ccp(0.5, 0.5))
					btnLabel:setPosition(btnItem:getContentSize().width/2, btnItem:getContentSize().height/2)
					btnItem:addChild(btnLabel, 2)
					
					if taskState == 2 then --已领取
						btnItem:setEnabled(false)
					elseif taskState == 0 and taskCfg.type == "login" then
						btnItem:setEnabled(false)
					else
						btnItem:setEnabled(true)
					end

					return cell
	            elseif fn=="ccTouchBegan" then
	                return true
	            elseif fn=="ccTouchMoved" then
	            elseif fn=="ccTouchEnded"  then
	            end
	        end
	        local hd1= LuaEventHandler:createHandler(showTvCallBack)
	        layerTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(tvWidth,tvHeight),nil)
	        layerTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
	        layerTv:setAnchorPoint(ccp(0,0))
	        layerTv:setPosition(ccp(15,25))
	        layerTv:setMaxDisToBottomOrTop(80)
	        layer:addChild(layerTv,2)

	        self.taskTvTb[kk] = layerTv
	    end

	    local tabItemTb = {}
	    local function onClickTab(tag)
	        PlayEffect(audioCfg.mouseClick)
	        local tabIdx = tag-10
	        for k,v in pairs(tabItemTb) do
	            if v:getTag()==(tabIdx+10) then
	                v:setEnabled(false)
	                self.selectTaskType=tabIdx
	                local btnLb = tolua.cast(v:getChildByTag(33),"CCLabelTTF")
	            	if btnLb then
	            		btnLb:setColor(G_ColorWhite)
	            	end
	            else
	                v:setEnabled(true)
	                local btnLb = tolua.cast(v:getChildByTag(33),"CCLabelTTF")
	            	if btnLb then
	            		btnLb:setColor(G_tabTitleColorUnselected)
	            	end
	            end
	        end
	        for k,v in pairs(self.taskLayerTb) do
	            if k==tabIdx then
	                v:setPositionX(0)
	                v:setVisible(true)
	            else
	                v:setPositionX(-99999)
	                v:setVisible(false)
	            end
	        end
	    end

	    local tabArray = CCArray:create()
	    for kk=1,layerCount do
	        local tabItem = CCMenuItemImage:create("minister_tabBtn2.png", "minister_tabBtn1.png","minister_tabBtn1.png")
	        tabItem:registerScriptTapHandler(onClickTab)
	        tabItem:setAnchorPoint(ccp(0,1))
	        tabItem:setPosition(40+(tabItem:getContentSize().width+2)*(kk-1),taskTabPosY)
	        tabItem:setTag(kk+10)
	        tabItem:setEnabled(true)
	        tabArray:addObject(tabItem)
	        tabItemTb[kk] = tabItem

	        local btnLb = GetTTFLabelWrap(getlocal("ac_zcrw_tabTitle"..kk),G_textSize,CCSizeMake(tabItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			btnLb:setAnchorPoint(ccp(0.5, 0.5))
			btnLb:setPosition(tabItem:getContentSize().width/2, tabItem:getContentSize().height/2)
			btnLb:setTag(33)
			tabItem:addChild(btnLb,2)

			-- tab页签上的红点
			local noticeSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
			noticeSp:setAnchorPoint(ccp(1, 1))
			noticeSp:setPosition(ccp(tabItem:getPositionX() + tabItem:getContentSize().width + 5, taskTabPosY + 5))
			self.bgLayer:addChild(noticeSp, 4)
			noticeSp:setVisible(false)
			self["redPoint"..kk] = noticeSp
		end

		local touchForbid = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
		touchForbid:setTouchPriority(-(self.layerNum - 1)*20-5)
		touchForbid:setContentSize(CCSizeMake(G_VisibleSizeWidth, 50))
		touchForbid:setPosition(G_VisibleSizeWidth/2, taskTabPosY)
		touchForbid:setAnchorPoint(ccp(0.5, 1))
		touchForbid:setOpacity(0)
		self.bgLayer:addChild(touchForbid, 1)
		
	    local tabMenu = CCMenu:createWithArray(tabArray)
	    tabMenu:setPosition(ccp(0,0))
	    tabMenu:setTouchPriority(-(self.layerNum-1)*20-6)
	    self.bgLayer:addChild(tabMenu, 3)

	    onClickTab(self.selectTaskType+10)

	else
		if self.taskTvTb then
			if self.selectTaskType and self.taskTvTb[self.selectTaskType] then
				self.taskTvTb[self.selectTaskType]:reloadData()
			end

			for k,v in pairs(self.taskTvTb) do
				if k~=self.selectTaskType then
					v:reloadData()
				end
			end
		end
	end
end

function acZcrwDialog:updateRedPoint()
	local vo = acZcrwVoApi:getAcVo()
	local layerCount = #vo.acCfg.taskRewardList
	for i = 1, layerCount do
		if self["redPoint"..i] ~= nil and self.taskAwardNumTb[i] ~= nil then
			self["redPoint"..i]:setVisible(self.taskAwardNumTb[i] > 0)
		end
	end 
end

-- 获取任务数量
function acZcrwDialog:getTaskCellNum(taskType)
	if self.showTasks==nil then
		do return end
	end
	if self.taskCellNum==nil then
		self.taskCellNum = {}
		for k,v in pairs(self.showTasks) do
			self.taskCellNum[k] = SizeOfTable(v)
		end
	end
	return self.taskCellNum[taskType] or 0
end

function acZcrwDialog:updateUI()
    self:updateShowTasks() -- 初始化任务数据
    self:initBoxContent() -- 宝箱
	self:initTaskContent() -- 任务内容
	self:updateRedPoint() -- 奖励提示红点
end

function acZcrwDialog:dispose()
    
end
