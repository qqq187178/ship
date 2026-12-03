-- 日常任务页签 2020年2月改版页 第三版
dailyTaskDialogTab={}

function dailyTaskDialogTab:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.showTasks = nil
    nc.goToTaskId = nil

    nc.taskLayerTb = nil -- 存储3个任务分页layer
    nc.selectTaskType = 1 -- 当前选择的任务分页  
    nc.taskTvTb = {} -- 存储3个任务tableview

    -- 日常任务2016版图片
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/daily_task_image_2016.plist")
   	-- 远征军
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionIcon.plist")
    -- 异星武器
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienWeapon/alienWeaponImage1.plist")

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/acCpem.plist")
    spriteController:addTexture("public/acCpem.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

	G_ap("boatImage/mainUi/cmdLvInfoSmallDialog/cmdLvInfoSmallDialog")
	G_ap("public/signTotal/signTotalImage")

    return nc
end

function dailyTaskDialogTab:init(layerNum,parent)

    self.layerNum=layerNum
    self.parentDialog=parent
    self.bgLayer=CCLayer:create()

    self:updateShowTasks()
    self:initBoxContent()
    self:initTaskContent()

    return self.bgLayer
end

function dailyTaskDialogTab:updateShowTasks()
	local tmp = G_clone(taskVoApi:getDailyTasks3())
	self.showTasks = {{},{},{}}
	for k,v in pairs(tmp) do
		local tCfg = taskVoApi:getDailyTaskCfg("s"..v.sid)
		if tCfg and tCfg.team and self.showTasks[tCfg.team] then
			table.insert(self.showTasks[tCfg.team],v)
		end
	end
	self.taskCellNum = nil
end

--刷新活跃宝箱
function dailyTaskDialogTab:refreshBox()
	if self==nil then
		do return end
	end
	self:initBoxContent()
	self:refreshNumbg()
end

--刷新tab红点
function dailyTaskDialogTab:refreshNumbg()
	if self==nil or self.parentDialog==nil then
		do return end
	end
	self.parentDialog:refreshNumBg()
end

--刷新任务面板
function dailyTaskDialogTab:refreshTask()
	if self==nil then
		do return end
	end
	self:initTaskContent()
end

function dailyTaskDialogTab:initBoxContent()

	if self.extraRewardBg==nil then
		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		self.extraRewardBg=CCSprite:create("boatImage/mainUi/cmdLvInfoSmallDialog/yh_taskDialog_banner.jpg")
		self.extraRewardBg:setAnchorPoint(ccp(0.5,1))
		self.extraRewardBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-163))
		self.bgLayer:addChild(self.extraRewardBg,5)
		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

		local forbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
		forbidSp:setAnchorPoint(ccp(0.5,1))
		forbidSp:setContentSize(self.extraRewardBg:getContentSize())
		forbidSp:setPosition(self.extraRewardBg:getPosition())
		forbidSp:setTouchPriority(-(self.layerNum-1)*20-5)
		forbidSp:setVisible(false)
		self.bgLayer:addChild(forbidSp)
	end

	if self.tv2==nil then
	    local function callBack(...)
			return self:eventHandler2(...)
	    end
	    local hd= LuaEventHandler:createHandler(callBack)
		self.tv2=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.extraRewardBg:getContentSize().width,self.extraRewardBg:getContentSize().height-10),nil)
	    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	    self.tv2:setPosition(ccp(0,5))
	    self.tv2:setMaxDisToBottomOrTop(0)
	    self.extraRewardBg:addChild(self.tv2)
	else
	   	self.tv2:reloadData()
    end
end

function dailyTaskDialogTab:initTaskContent()

	if self.taskLayerTb==nil then
		self.taskLayerTb = {}
		self.selectTaskType = 1 -- 默认显示第一分页
		local layerCount = 3
		local tvLayerTb = {}
	    local tvWidth = G_VisibleSizeWidth
	    local taskTabPosY = G_VisibleSizeHeight-163-197
	    local tvHeight = taskTabPosY-100-40
	    local cellHeight = 140
	    local iconSclae = 1
	    -- 几个任务分页
	    for kk=1,layerCount do

	        local layer = CCLayer:create()
	        layer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	        layer:setAnchorPoint(ccp(0,0))
	        layer:setPosition(-9999,0)
	        layer:setVisible(false)
	        self.bgLayer:addChild(layer)
			self.taskLayerTb[kk] = layer

	        if kk==self.selectTaskType then
	            layer:setPositionX(0)
	            layer:setVisible(true)
	        end

	        local layerTv = nil
	        local function showTvCallBack(handler,fn,idx,cel)
	            if fn=="numberOfCellsInTableView" then
	                return self:getTaskCellNum(kk)
	            elseif fn=="tableCellSizeForIndex" then
	                return CCSizeMake(tvWidth,cellHeight)
	            elseif fn=="tableCellAtIndex" then
	                local cell=CCTableViewCell:new()
	                cell:autorelease()

	                local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("yh_taskDialog_cell.png",CCRect(25, 25, 5, 5),function()end)
					backSprie:setContentSize(CCSizeMake(G_SW-18, cellHeight-6))
					backSprie:setAnchorPoint(ccp(0,0))
					backSprie:setIsSallow(false)
					backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
					backSprie:setPosition(9,3)
					cell:addChild(backSprie)

					local bgWidth = backSprie:getContentSize().width
					local bgHeight = backSprie:getContentSize().height

					local task = self.showTasks[kk][idx+1]
					local taskCfg = taskVoApi:getDailyTaskCfg(task.sid)

					local taskNameStr=taskVoApi:getTaskInfoById(taskCfg.sid,true,true)
					local taskName=GetTTFLabel(taskNameStr,G_textSize)
					taskName:setAnchorPoint(ccp(0,0.5))
					taskName:setPosition(25,bgHeight/4*3+5)
					taskName:setColor(G_subTitleColor)
					backSprie:addChild(taskName,1)
					local isUnlock=true -- 玩家等级是否达到任务解锁限制
					local needLv = 0
			    	if taskVo and taskCfg.needLv then
			    		needLv=taskCfg.needLv
						if playerVoApi:getPlayerLevel()<needLv then
							isUnlock=false
						end
					end
					if isUnlock==true then
						local completeTimes,maxTimes = taskVoApi:getTaskCompleteTimes(task.sid),taskCfg.nums
						local timesScheduleLb=GetTTFLabel(getlocal("super_weapon_challenge_troops_schedule",{completeTimes,maxTimes}),G_textSize)
						timesScheduleLb:setAnchorPoint(ccp(0,0.5))
						timesScheduleLb:setPosition(taskName:getPositionX()+taskName:getContentSize().width+5,taskName:getPositionY())
						backSprie:addChild(timesScheduleLb,1)

						AddProgramTimer(backSprie,ccp(taskName:getPositionX()+190,bgHeight/2),11,12,nil,"dailyTask3_barBg.png","dailyTask3_bar.png",13,1,1,nil,16,1)
					    local timerSpriteSp=backSprie:getChildByTag(11)
					    timerSpriteSp=tolua.cast(timerSpriteSp,"CCProgressTimer")
					    timerSpriteSp:setPercentage((completeTimes/maxTimes)*100)
					    local timerSpriteLb=timerSpriteSp:getChildByTag(12)
					    timerSpriteLb=tolua.cast(timerSpriteLb,"CCLabelTTF")

					    local activeFontLb=GetTTFLabel(getlocal("dailyTask3_activePoint"),G_textSize)
						activeFontLb:setAnchorPoint(ccp(0,0.5))
						activeFontLb:setPosition(taskName:getPositionX(),bgHeight/4)
						activeFontLb:setColor(G_subTitleColor)
						backSprie:addChild(activeFontLb,1)

						local acSp=CCSprite:createWithSpriteFrameName("dailyTask3_acPoint.png")
						acSp:setAnchorPoint(ccp(0,0.5))
						acSp:setPosition(activeFontLb:getPositionX()+activeFontLb:getContentSize().width,activeFontLb:getPositionY())
						acSp:setScale(0.45)
						backSprie:addChild(acSp,1)

						local pointPerLb=GetTTFLabel(getlocal("dailyTask3_pointPer",{taskCfg.point}),G_textSize)
						pointPerLb:setAnchorPoint(ccp(0,0.5))
						pointPerLb:setPosition(acSp:getPositionX()+acSp:getContentSize().width*acSp:getScale(),bgHeight/4)
						backSprie:addChild(pointPerLb,1) 

						if completeTimes<maxTimes then
		                    local function operateHandler()
					            if layerTv and layerTv:getScrollEnable()==true and layerTv:getIsScrolled()==false then
					            	PlayEffect(audioCfg.mouseClick)
					                G_goToDialog(taskCfg.group,3,true)
					            end
			        		end
				            local operateItem=GetButtonItem("newUI_btn1.png","newUI_btn1.png","newUI_btn1.png",operateHandler,nil,getlocal("activity_heartOfIron_goto"),G_textSize)
				            operateItem:setAnchorPoint(ccp(1,0.5))
				            operateItem:setPosition(bgWidth-25,bgHeight/2)

				            local btnMenu = CCMenu:createWithItem(operateItem)
				            btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
				            btnMenu:setPosition(ccp(0,0))
				            backSprie:addChild(btnMenu)
			            else
			            	local completeLb=GetTTFLabelWrap(getlocal("activity_wanshengjiedazuozhan_complete"),G_textSize,CCSizeMake(124,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
							completeLb:setAnchorPoint(ccp(1,0.5))
							completeLb:setPosition(bgWidth-25,bgHeight/2)
							backSprie:addChild(completeLb,1)
			            end
		            else
		            	local levelLimitStr=getlocal("daily_task_level_limit",{needLv})
						local function maskClickHandler()
							if layerTv and layerTv:getScrollEnable()==true and layerTv:getIsScrolled()==false then
								if G_checkClickEnable()==false then
					                do
					                    return
					                end
					            else
					                base.setWaitTime=G_getCurDeviceMillTime()
					            end
					            PlayEffect(audioCfg.mouseClick)
								smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),levelLimitStr,30)
							end
						end
						local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),maskClickHandler)
						maskSp:setTouchPriority(-(self.layerNum-1)*20-3)
						maskSp:setIsSallow(true)
						maskSp:setContentSize(CCSizeMake(backSprie:getContentSize().width,backSprie:getContentSize().height))
						maskSp:setOpacity(0)
						maskSp:setAnchorPoint(ccp(0.5,0.5))
						maskSp:setPosition(getCenterPoint(backSprie))
						backSprie:addChild(maskSp,11)

						local levelLimitLb=GetTTFLabelWrap(levelLimitStr,G_textSize,CCSizeMake(backSprie:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
						levelLimitLb:setAnchorPoint(ccp(0.5,0.5))
						levelLimitLb:setPosition(maskSp:getPositionX(),maskSp:getPositionY()-10)
						maskSp:addChild(levelLimitLb,1)
						levelLimitLb:setColor(G_notOwnedColor)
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
	        layerTv:setPosition(ccp(0,37))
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
	            	local iconSp = tolua.cast(v:getChildByTag(34),"CCSprite")
	            	if iconSp then
	            		local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("dailyTask3_tabIcon"..(v:getTag()-10).."2.png")
	            		iconSp:setDisplayFrame(frame)
	            	end
	            else
	                v:setEnabled(true)
	                local btnLb = tolua.cast(v:getChildByTag(33),"CCLabelTTF")
	            	if btnLb then
	            		btnLb:setColor(ccc3(115,114,130))
	            	end
	            	local iconSp = tolua.cast(v:getChildByTag(34),"CCSprite")
	            	if iconSp then
	            		local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("dailyTask3_tabIcon"..(v:getTag()-10).."1.png")
	            		iconSp:setDisplayFrame(frame)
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
	        local tabItem = CCMenuItemImage:create("yh_taskDialog_tabBtnD.png", "yh_taskDialog_tabBtn.png","yh_taskDialog_tabBtn.png")
	        tabItem:registerScriptTapHandler(onClickTab)
	        tabItem:setAnchorPoint(ccp(0,1))
			local temp = (G_SW - tabItem:getContentSize().width*3 - 4)/2
	        tabItem:setPosition(temp+(tabItem:getContentSize().width+2)*(kk-1),taskTabPosY)
	        tabItem:setTag(kk+10)
	        tabItem:setEnabled(true)
	        tabArray:addObject(tabItem)
	        tabItemTb[kk] = tabItem

	        local btnLb = GetTTFLabelWrap(getlocal("dailyTask3_subTitle"..kk),G_textSize,CCSizeMake(tabItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
			btnLb:setAnchorPoint(ccp(0.5,0))
			btnLb:setPosition(tabItem:getContentSize().width/2,5)
			btnLb:setTag(33)
			tabItem:addChild(btnLb,2)

			local iconSp = CCSprite:createWithSpriteFrameName("dailyTask3_tabIcon"..kk.."1.png")
			iconSp:setAnchorPoint(ccp(0.5,1))
			iconSp:setPosition(tabItem:getContentSize().width/2,tabItem:getContentSize().height-5)
			iconSp:setTag(34)
			tabItem:addChild(iconSp,1)
	    end
	    local tabMenu = CCMenu:createWithArray(tabArray)
	    tabMenu:setPosition(ccp(0,0))
	    tabMenu:setTouchPriority(-(self.layerNum-1)*20-6)
	    self.bgLayer:addChild(tabMenu,1)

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

function dailyTaskDialogTab:eventHandler2(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return 1
	elseif fn=="tableCellSizeForIndex" then
		if self.extraRewardBg==nil then
			do return end
		end
	    local tmpSize
		tmpSize=CCSizeMake(self.extraRewardBg:getContentSize().width,self.extraRewardBg:getContentSize().height-10)
	    return tmpSize
	elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        if self.extraRewardBg==nil then
			do return cell end
		end

		local bgWidth=self.extraRewardBg:getContentSize().width
		local bgHeight=self.extraRewardBg:getContentSize().height
		local pox1,poy1=20,bgHeight/2
		local barWidth=530

	 	local barBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("daily_active_bar_bg.png",CCRect(),function()end)
	    barBgSp:setContentSize(CCSizeMake(barWidth+6,barBgSp:getContentSize().height))
	    barBgSp:setPosition(ccp(self.extraRewardBg:getContentSize().width/2-20,poy1))
	    cell:addChild(barBgSp)

		local nodeNum=6
		local acPoint=taskVoApi:getAcPoint()
		local maxPoint=taskVoApi:getDailyTaskCfgNew().maxPoint
	    --排坑，加个计算进度的方法
	    local function gerNexNum(i)
	    	if i<1 then
	    		return 0
	    	end
	    	local pointNum=0
	    	local sid=i+2000
			local pointNum=maxPoint/nodeNum*i
			local rCfg=taskVoApi:getDailyPointCfg(sid,false,true)
			if rCfg and rCfg.require and rCfg.require[1] then
				pointNum=rCfg.require[1]
			end
	    	return pointNum
	    end

	    local function getPer()
	    	local pW=100/nodeNum
	    	local per=0
	    	for i=1,nodeNum do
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

		local percentStr=""
		local per=getPer()
		AddProgramTimer(cell,ccp(self.extraRewardBg:getContentSize().width/2-20,poy1),11,12,percentStr,"daily_active_bar_bg.png","daily_active_bar.png",13,1,1,nil,nil,1)
	    local timerSpriteLv=cell:getChildByTag(11)
	    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
	    timerSpriteLv:setPercentage(per)
	    local timerSpriteBg=cell:getChildByTag(13)
	    timerSpriteBg=tolua.cast(timerSpriteBg,"CCSprite")
	    local scalex=barWidth/timerSpriteLv:getContentSize().width
	    timerSpriteBg:setVisible(false)
	    timerSpriteLv:setScaleX(scalex)

		local descLb=GetTTFLabelWrap(getlocal("daily_task_point_desc"),G_textSize,CCSizeMake(barWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		descLb:setAnchorPoint(ccp(0.5,0.5))
		descLb:setPosition(ccp(self.extraRewardBg:getContentSize().width/2,poy1-73))
		cell:addChild(descLb,2)

		local todayAcPointLb
		if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
			todayAcPointLb=GetTTFLabelWrap(getlocal("daily_task_today_point"),16,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		else
			todayAcPointLb=GetTTFLabelWrap(getlocal("daily_task_today_point"),G_textSize,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
		end
		todayAcPointLb:setAnchorPoint(ccp(0,0.5))
		todayAcPointLb:setPosition(ccp(pox1,bgHeight-35))
		cell:addChild(todayAcPointLb,2)
		todayAcPointLb:setColor(G_PropertyColor23)

		local acSp=CCSprite:createWithSpriteFrameName("dailyTask3_acPoint.png")
		acSp:setPosition(ccp(pox1+todayAcPointLb:getContentSize().width+35,bgHeight-35))
		acSp:setScale(0.7)
		cell:addChild(acSp,2)

		local acPointLb=GetBMLabel(acPoint,G_FontAlliance,25)
		acPointLb:setAnchorPoint(ccp(0,0.5))
		acPointLb:setPosition(acSp:getPositionX()+acSp:getContentSize().width*acSp:getScale()/2,acSp:getPositionY())
		cell:addChild(acPointLb,2)
		acPointLb:setScale(0.25)

		local higherRewardStr = taskVoApi:getHigherRewardDesc()
		if higherRewardStr then
			local higherRewardLb = GetTTFLabelWrap(higherRewardStr,G_textSize,CCSizeMake(bgWidth-(acPointLb:getPositionX()+acPointLb:getContentSize().width*acPointLb:getScale()+5),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			higherRewardLb:setAnchorPoint(ccp(0,0.5))
			higherRewardLb:setPosition(acPointLb:getPositionX()+acPointLb:getContentSize().width*acPointLb:getScale()+20,acPointLb:getPositionY())
			cell:addChild(higherRewardLb,2)
		end

		for i=1,nodeNum do
			local sid=i+2000
			local pointNum=maxPoint/nodeNum*i
			local rCfg=taskVoApi:getDailyPointCfg(sid)
			if rCfg and rCfg.require and rCfg.require[1] then
				pointNum=rCfg.require[1]
			end
			local spacex=barWidth/nodeNum
			local px,py=self.extraRewardBg:getContentSize().width/2-20-265+i*spacex,poy1+5
			if i<nodeNum then
				px = px - 15
			end
			local numLb=GetBMLabel(pointNum,G_FontAlliance,25)
			numLb:setPosition(ccp(px,py-45))
			cell:addChild(numLb,4)
			numLb:setScale(0.23)

			local function clickBoxHandler( ... )
				if G_checkClickEnable()==false then
	                do
	                    return
	                end
	            else
	                base.setWaitTime=G_getCurDeviceMillTime()
	            end
	            PlayEffect(audioCfg.mouseClick)
				local function rewardPointCallback(flag)
					if flag then
						self:refreshBox()
					end
				end
				if taskVoApi:checkDailyTaskBoxCanReward(i) == true then
					local tb = {}
					for kk = 1, nodeNum, 1 do
						if taskVoApi:checkDailyTaskBoxCanReward(kk) == true then
							table.insert(tb, kk)
						end
					end
					taskVoApi:getDailyTaskBoxReward(i,rewardPointCallback,self.layerNum, tb)
				else
					taskVoApi:taskRewardSmallDialog(i,self.layerNum+1,rewardPointCallback)
				end
			end
			local boxStr="daily_active_box_"..(i-1)..".png"
			if i==1 then
				boxStr="daily_active_box_1.png"
			end
			local boxSp=LuaCCSprite:createWithSpriteFrameName(boxStr,clickBoxHandler)
			boxSp:setTouchPriority(-(self.layerNum-1)*20-6)
			boxSp:setPosition(ccp(px,py))
			cell:addChild(boxSp,3)

			-- 是否已经领取过
			local isReward=taskVoApi:acPointIsReward(i)
			-- 已经领取过的对号
			if isReward==true then
				local hasGetSp = CCSprite:createWithSpriteFrameName("daily_active_reward_ok.png")
				hasGetSp:setPosition(ccp(boxSp:getContentSize().width-25,25))
				boxSp:addChild(hasGetSp,1)
			end
			
			if acPoint>=pointNum and isReward==false then
				
				local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
			    lightSp:setAnchorPoint(ccp(0.5,0.5))
			    lightSp:setPosition(ccp(px+3,py))
			    cell:addChild(lightSp,2)
			    -- 缩放
			    local lightScale = boxSp:getContentSize().width/lightSp:getContentSize().width
			    if i==nodeNum then
			    	lightScale = (boxSp:getContentSize().width+20)/lightSp:getContentSize().width
			    end
			    lightSp:setScale(lightScale)

			    local acRotate = CCRotateBy:create(1,90)
			    local acForever = CCRepeatForever:create(acRotate)
			    lightSp:runAction(acForever)

			    local lightSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
			    lightSp1:setAnchorPoint(ccp(0.5,0.5))
			    lightSp1:setPosition(ccp(px+3,py))
			    cell:addChild(lightSp1,2)
			    lightSp1:setScale(boxSp:getContentSize().width/lightSp1:getContentSize().width)

			    local acRotate1 = CCRotateBy:create(1,-90)
			    local acForever1 = CCRepeatForever:create(acRotate1)
			    lightSp1:runAction(acForever1)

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
			end

			if rCfg.bubble then
				self:showTips(boxSp, i)
			end
		end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    elseif fn=="ccScrollEnable" then
    end
end

function dailyTaskDialogTab:showTips(boxSp, index)
	local rCfg = taskVoApi:getTaskFromCfg(2000+index,true,true)
	if rCfg.bubble then
		
		local showSp = CCSprite:createWithSpriteFrameName("sign_pointIcon.png")
        showSp:setAnchorPoint(ccp(0.5,0))
        showSp:setPosition(ccp(boxSp:getContentSize().width*0.5,boxSp:getContentSize().height*0.5))
        boxSp:addChild(showSp)

        local awardTab = FormatItem(rCfg.bubble)[1]
        local rewardIcon = G_getItemIcon(awardTab,showSp:getContentSize().width-14)
        rewardIcon:setAnchorPoint(ccp(0.5,1))
        rewardIcon:setPosition(showSp:getContentSize().width*0.5,showSp:getContentSize().height-5)
        showSp:addChild(rewardIcon,-1)


        local flickerSp = CCSprite:createWithSpriteFrameName("signTotal_tubiao0.png")
        flickerSp:setAnchorPoint(ccp(0.5,0.5))
        flickerSp:setPosition(ccp(showSp:getContentSize().width*0.5,showSp:getContentSize().height*0.5+6))
        showSp:addChild(flickerSp)
        flickerSp:setTag(11)
        
        
        local flickerSp2=CCSprite:createWithSpriteFrameName("signTotal_re0.png")
        flickerSp2:setAnchorPoint(ccp(0.5,0.5))
        flickerSp2:setPosition(ccp(showSp:getContentSize().width*0.5,showSp:getContentSize().height*0.5))
        showSp:addChild(flickerSp2)
        flickerSp2:setTag(22)

        showSp:setScale(0.33)
        flickerSp:setOpacity(0)
        flickerSp2:setOpacity(0)

        local function playAc3(spIcon)
            spIcon:setScale(0.33)
            local flickerSp = tolua.cast(spIcon:getChildByTag(11),"CCSprite")
            if flickerSp then
                flickerSp:setOpacity(0)
            end
            local flickerSp2 = tolua.cast(spIcon:getChildByTag(22),"CCSprite")
            if flickerSp2 then
                flickerSp2:setOpacity(0)
            end
        end
        local function playAc2(spIcon)
            local flickerSp = tolua.cast(spIcon:getChildByTag(11),"CCSprite")
            if flickerSp then
                flickerSp:stopAllActions()
            end
            local flickerSp2 = tolua.cast(spIcon:getChildByTag(22),"CCSprite")
            if flickerSp2 then
                flickerSp2:stopAllActions()
            end

            local pzArr=CCArray:create()
            for kk=0,10 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("signTotal_tubiao"..kk..".png")
                if frame then
                    pzArr:addObject(frame)
                end
            end
            local animation=CCAnimation:createWithSpriteFrames(pzArr)
            animation:setDelayPerUnit(0.08)


            local pzArr2=CCArray:create()
            for kk=0,9 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("signTotal_re"..kk..".png")
                if frame then
                    pzArr2:addObject(frame)
                end
            end
            local animation2=CCAnimation:createWithSpriteFrames(pzArr2)
            animation2:setDelayPerUnit(0.08)
            flickerSp:setOpacity(255)
            flickerSp2:setOpacity(255)
            flickerSp:runAction(CCAnimate:create(animation))
            flickerSp2:runAction(CCAnimate:create(animation2))
        end
        local scaleTo1 = CCScaleTo:create(0.25,1.2)
        local delay = CCDelayTime:create(0.5)
        local scaleArr=CCArray:create()
        scaleArr:addObject(scaleTo1)
        scaleArr:addObject(delay)
        local scaleSeq = CCSequence:create(scaleArr)

        local rotate1=CCRotateTo:create(0.25, 11)
        local rotate2 = CCRotateTo:create(0.25,-11)
        local rotate3=CCRotateTo:create(0.25, 0)
        local rotateArr=CCArray:create()
        rotateArr:addObject(rotate1)
        rotateArr:addObject(rotate2)
        rotateArr:addObject(rotate3)
        local rotateSeq = CCSequence:create(rotateArr)
        
        local spawnArr = CCArray:create()
        spawnArr:addObject(scaleSeq)
        spawnArr:addObject(rotateSeq)
        local spawn=CCSpawn:create(spawnArr)
        local seqArr=CCArray:create()
        seqArr:addObject(spawn)
        seqArr:addObject(CCCallFuncN:create(playAc2))
        seqArr:addObject(CCDelayTime:create(1))
        seqArr:addObject(CCCallFuncN:create(playAc3))

        local seq = CCSequence:create(seqArr)
        showSp:runAction(CCRepeatForever:create(seq))
	end
end

-- 获取任务数量
function dailyTaskDialogTab:getTaskCellNum(taskType)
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

function dailyTaskDialogTab:tick()
	if taskVoApi:checkDailyTask3Today()==false then
		local function requestCallBack(ret)
			if ret == true then
				self:updateShowTasks()
	            self:refreshBox()
	            self:refreshTask()
			end
		end
		taskVoApi:dailyTaskRefreshRequest(requestCallBack)
	end
end

function dailyTaskDialogTab:dispose()

	self.bgLayer:removeFromParentAndCleanup(true)
	self.bgLayer = nil

	self = nil

	spriteController:removePlist("public/acCpem.plist")
    spriteController:removeTexture("public/acCpem.png")
	G_rp("boatImage/mainUi/cmdLvInfoSmallDialog/cmdLvInfoSmallDialog")
	G_rj("boatImage/mainUi/cmdLvInfoSmallDialog/yh_taskDialog_banner.jpg")
	G_rp("public/signTotal/signTotalImage")
end

