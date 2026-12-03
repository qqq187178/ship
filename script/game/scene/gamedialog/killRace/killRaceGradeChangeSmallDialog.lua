-- 夺海奇兵 段位变化小面板
killRaceGradeChangeSmallDialog=smallDialog:new()

function killRaceGradeChangeSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.isCanClose = false

	return nc
end

function killRaceGradeChangeSmallDialog:init(layerNum,changeData,callBack)
	self.isTouch=nil
	self.isUseAmi = true
	self.layerNum=layerNum
	local function tmpHandler()
		if self.isCanClose==true then
			self:close()
			if callBack then
				callBack()
			end
		end
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpHandler)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
	self.bgLayer:setContentSize(self.bgSize)
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	dialogBg:setTouchPriority(-(layerNum-1)*20-1)
	dialogBg:setOpacity(200)

	self:initContent(changeData)
	self:show()

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function killRaceGradeChangeSmallDialog:initContent(changeData)

	local changeType = 1 -- 默认是晋级
	local oldGrade = changeData.oldGrade -- 老大段位
	local newGrade = changeData.newGrade -- 新大段位
	local oldQueue = changeData.oldQueue -- 老小段位
	local newQueue = changeData.newQueue -- 新小段位
	-- 判断是否降阶
	if (oldGrade>newGrade) or (oldGrade==newGrade and oldQueue and newQueue and oldQueue>newQueue) then
        changeType = 2
    end
    -- 青铜与最强王者没有小段位
	if oldGrade==1 or oldGrade==5 then
		oldQueue = nil
	end
	if newGrade==1 or newGrade==5 then
		newQueue = nil
	end

	-- 背景
	local backSprie = CCSprite:createWithSpriteFrameName("killRace_marry_bg.png")
	backSprie:setAnchorPoint(ccp(0.5,0.5))
	backSprie:setPosition(ccp(self.bgSize.width/2,self.bgSize.height/2))
	self.bgLayer:addChild(backSprie,1)
	
	local titleBg = CCSprite:createWithSpriteFrameName("killRace_marry_title.png")
	titleBg:setAnchorPoint(ccp(0.5,1))
	titleBg:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height))
	backSprie:addChild(titleBg)

	local fontSize = 25
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
		fontSize = 22
	end
	local titleLb = GetTTFLabelWrap(getlocal("killRace_Grade_change_"..changeType),fontSize,CCSizeMake(titleBg:getContentSize().width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(titleBg:getContentSize().width/2,titleBg:getContentSize().height/2))
	titleBg:addChild(titleLb)

  	-- 中间箭头
  	local directSp = CCSprite:createWithSpriteFrameName("killRace_grade_direct_"..changeType..".png")
  	directSp:setAnchorPoint(ccp(0.5,0.5))
  	directSp:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height/2))
  	backSprie:addChild(directSp)

  	-- 左侧蓝色圈
  	local lBorderSp = CCSprite:createWithSpriteFrameName("killRace_marry_border.png")
  	lBorderSp:setAnchorPoint(ccp(0.5,0.5))
  	lBorderSp:setPosition(ccp(backSprie:getContentSize().width*1/4-20,backSprie:getContentSize().height/2))
  	backSprie:addChild(lBorderSp)

  	local iconWidth = lBorderSp:getContentSize().width-10
  	-- 旧段位
  	local lGradeIconSp = killRaceVoApi:getGradeIcon(oldGrade,oldQueue)
  	lGradeIconSp:setAnchorPoint(ccp(0.5,0.5))
  	lGradeIconSp:setPosition(ccp(lBorderSp:getPositionX(),lBorderSp:getPositionY()))
	lGradeIconSp:setScale(iconWidth/lGradeIconSp:getContentSize().width)
	backSprie:addChild(lGradeIconSp)

  	local nameLb1 = GetTTFLabel(killRaceVoApi:getGradeName(oldGrade,oldQueue),fontSize)
  	nameLb1:setAnchorPoint(ccp(0.5,1))
  	nameLb1:setPosition(ccp(lBorderSp:getContentSize().width/2,-5))
  	lBorderSp:addChild(nameLb1)

  	-- 右侧蓝色圈
  	local rBorderSp = CCSprite:createWithSpriteFrameName("killRace_marry_border.png")
  	rBorderSp:setAnchorPoint(ccp(0.5,0.5))
  	rBorderSp:setPosition(ccp(backSprie:getContentSize().width*3/4+20,backSprie:getContentSize().height/2))
  	backSprie:addChild(rBorderSp)

  	-- 新段位
  	local rGradeIconSp = killRaceVoApi:getGradeIcon(newGrade,newQueue)
  	rGradeIconSp:setAnchorPoint(ccp(0.5,0.5))
  	rGradeIconSp:setPosition(ccp(rBorderSp:getPositionX(),rBorderSp:getPositionY()))
	rGradeIconSp:setScale(iconWidth/rGradeIconSp:getContentSize().width)
	backSprie:addChild(rGradeIconSp)

  	local nameLb2 = GetTTFLabel(killRaceVoApi:getGradeName(newGrade,newQueue),fontSize)
  	nameLb2:setAnchorPoint(ccp(0.5,1))
  	nameLb2:setPosition(ccp(rBorderSp:getContentSize().width/2,-5))
  	rBorderSp:addChild(nameLb2)

  	-- 晋级
  	if changeType==1 then

  		directSp:setVisible(false)
  		rGradeIconSp:setOpacity(0)
  		if newQueue then
	  		-- 隐藏星星
			for k=1,newQueue,1 do
				local starSp = rGradeIconSp:getChildByTag(10+k)
				starSp:setOpacity(0)
			end
		end
	  	nameLb2:setOpacity(0)

	  	local lSignSp = CCSprite:createWithSpriteFrameName("killRace_grade_up_sign.png")
	  	lSignSp:setAnchorPoint(ccp(1,0.5))
	  	lSignSp:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height+2-lSignSp:getContentSize().height/2))
	  	lSignSp:setOpacity(0)
	  	lSignSp:setScale(6)
	  	backSprie:addChild(lSignSp)
	  	local rSignSp = CCSprite:createWithSpriteFrameName("killRace_grade_up_sign.png")
	  	rSignSp:setAnchorPoint(ccp(0,0.5))
	  	rSignSp:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height+2-lSignSp:getContentSize().height/2))
	  	rSignSp:setFlipX(true)
	  	rSignSp:setOpacity(0)
	  	rSignSp:setScale(10)
	  	backSprie:addChild(rSignSp)

	  	-- 中间
	  	local smallDirectSp2 = CCSprite:createWithSpriteFrameName("killRace_grade_direct_3.png")
	  	smallDirectSp2:setAnchorPoint(ccp(0.5,0.5))
	  	smallDirectSp2:setPosition(ccp(backSprie:getContentSize().width/2-7,backSprie:getContentSize().height/2))
	  	smallDirectSp2:setOpacity(0)
	  	backSprie:addChild(smallDirectSp2)

	  	-- 左
	  	local smallDirectSp1 = CCSprite:createWithSpriteFrameName("killRace_grade_direct_3.png")
	  	smallDirectSp1:setAnchorPoint(ccp(0.5,0.5))
	  	smallDirectSp1:setPosition(ccp(smallDirectSp2:getPositionX()-smallDirectSp2:getContentSize().width/2-3,backSprie:getContentSize().height/2))
	  	smallDirectSp1:setOpacity(0)
	  	backSprie:addChild(smallDirectSp1)

	  	-- 右
	  	local smallDirectSp3 = CCSprite:createWithSpriteFrameName("killRace_grade_direct_4.png")
	  	smallDirectSp3:setAnchorPoint(ccp(0.5,0.5))
	  	smallDirectSp3:setPosition(ccp(smallDirectSp2:getPositionX()+smallDirectSp2:getContentSize().width/2+5,backSprie:getContentSize().height/2))
	  	smallDirectSp3:setOpacity(0)
	  	backSprie:addChild(smallDirectSp3)


	  	local function acHandler1()
	  		local scale1 = CCScaleTo:create(0.2,1,1)
	  		local fadeIn1 = CCFadeIn:create(0.2)
	  		local spawn1 = CCSpawn:createWithTwoActions(scale1,fadeIn1)
	  		local scale2 = CCScaleTo:create(0.2,1,1)
	  		local fadeIn2 = CCFadeIn:create(0.2)
	  		local spawn2 = CCSpawn:createWithTwoActions(scale2,fadeIn2)
	  		if lSignSp and rSignSp then
	  			lSignSp:runAction(spawn1)
	  			rSignSp:runAction(spawn2)
	  		end
	  	end

	  	local function acHandler2()
	  		local fadeIn1 = CCFadeIn:create(0.2)
	  		local delay2 = CCDelayTime:create(0.2)
	  		local fadeIn2 = CCFadeIn:create(0.2)
	  		local seq2 = CCSequence:createWithTwoActions(delay2,fadeIn2)
	  		local delay3 = CCDelayTime:create(0.4)
	  		local fadeIn3 = CCFadeIn:create(0.2)
	  		local seq3 = CCSequence:createWithTwoActions(delay3,fadeIn3)
	  		if smallDirectSp1 and smallDirectSp2 and smallDirectSp3 then
	  			smallDirectSp1:runAction(fadeIn1)
	  			smallDirectSp2:runAction(seq2)
	  			smallDirectSp3:runAction(seq3)
	  		end
	  	end

	  	local function acHandler3()
	  		local fadeIn1 = CCFadeIn:create(0.6)
	  		local fadeIn2 = CCFadeIn:create(0.6)
	  		if rGradeIconSp and nameLb2 then
	  			rGradeIconSp:runAction(fadeIn1)
	  			nameLb2:runAction(fadeIn2)
	  			if newQueue then
		  			-- 显示星星
					for k=1,newQueue,1 do
						local starSp = rGradeIconSp:getChildByTag(10+k)
						if starSp then
							local fadeIn3 = CCFadeIn:create(0.3)
							starSp:runAction(fadeIn3)
						end
					end
				end
	  		end
	  	end

	  	local function acHandler4()
	  		self.isCanClose=true
	  	end

	  	local delay1 = CCDelayTime:create(0.5)
		local callFunc1=CCCallFunc:create(acHandler1)
		local delay2 = CCDelayTime:create(0.3)
		local callFunc2=CCCallFunc:create(acHandler2)
		local delay3 = CCDelayTime:create(0.9)
		local callFunc3=CCCallFunc:create(acHandler3)
		local delay4 = CCDelayTime:create(1.5)
		local callFunc4=CCCallFunc:create(acHandler4)

		local acArr=CCArray:create()
		acArr:addObject(delay1)
		acArr:addObject(callFunc1)
		acArr:addObject(delay2)
		acArr:addObject(callFunc2)
		acArr:addObject(delay3)
		acArr:addObject(callFunc3)
		acArr:addObject(delay4)
		acArr:addObject(callFunc4)
		local seq = CCSequence:create(acArr)
		rBorderSp:runAction(seq)
	else
		self.isCanClose = true
  	end
end

function killRaceGradeChangeSmallDialog:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
    self.layerNum = nil
    self.isCanClose = nil
end







