-- 夺海奇兵 匹配对手动画小面板
killRaceMarrySmallDialog=smallDialog:new()

function killRaceMarrySmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function killRaceMarrySmallDialog:init(layerNum,closeCallBack)
	self.isTouch=nil
	self.isUseAmi = true
	self.layerNum=layerNum
	self.bgSize=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	dialogBg:setContentSize(self.bgSize)
	dialogBg:setOpacity(220)
	dialogBg:setTouchPriority(-(layerNum-1)*20-2)
	dialogBg:setOpacity(0)
	self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
	self.dialogLayer:addChild(dialogBg,2)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

    -- 非面板区域的阴影
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    self.dialogLayer:addChild(touchDialogBg,1)

	self:initContent(closeCallBack)
	self:show()

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function killRaceMarrySmallDialog:initContent(closeCallBack)

	-- 背景
	local backSprie = CCSprite:createWithSpriteFrameName("killRace_marry_bg.png")
	backSprie:setAnchorPoint(ccp(0.5,0.5))
	backSprie:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
	self.bgLayer:addChild(backSprie,1)
	
	local titleBg = CCSprite:createWithSpriteFrameName("killRace_marry_title.png")
	titleBg:setAnchorPoint(ccp(0.5,1))
	titleBg:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height))
	backSprie:addChild(titleBg,1)

	local fontSize = 25
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
		fontSize = 22
	end
	local titleLb = GetTTFLabelWrap(getlocal("killRace_marrying"),G_t4,CCSizeMake(titleBg:getContentSize().width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(titleBg:getContentSize().width/2,titleBg:getContentSize().height/2))
	titleBg:addChild(titleLb,1)

	local time = 20
	local randMarryTime = math.random(1,1000)
	randMarryTime = (randMarryTime%5) + 1
	randMarryTime = time - randMarryTime
	local leftTimeLb = GetTTFLabel("00:"..time,fontSize)
	leftTimeLb:setAnchorPoint(ccp(0.5,1))
	leftTimeLb:setPosition(ccp(titleBg:getContentSize().width/2,-5))
	titleBg:addChild(leftTimeLb,1)
	-- 倒计时动画
	local function setTimeHandler()
		if leftTimeLb and leftTimeLb.setString then
			time = time - 1
			if time>=randMarryTime then
				leftTimeLb:setString("00:"..string.format("%02d",time))
			else
				leftTimeLb:stopAllActions()
				leftTimeLb:setVisible(false)
			end
		end
	end
	local delayTime = CCDelayTime:create(1)
	local setFunc = CCCallFunc:create(setTimeHandler)
	local seq = CCSequence:createWithTwoActions(delayTime,setFunc)
	local repeatForever=CCRepeatForever:create(seq)
  	leftTimeLb:runAction(repeatForever)

  	local marryInfo = killRaceVoApi:getMarryInfo()

  	-- 中间vs
  	local vsSp = CCSprite:createWithSpriteFrameName("killRace_marry_vs.png")
  	vsSp:setAnchorPoint(ccp(0.5,0.5))
  	vsSp:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height/2))
  	backSprie:addChild(vsSp)

  	-- 左侧蓝色圈
  	local lBorderSp = CCSprite:createWithSpriteFrameName("killRace_marry_border.png")
  	lBorderSp:setAnchorPoint(ccp(0.5,0.5))
  	lBorderSp:setPosition(ccp(backSprie:getContentSize().width*1/4-20,backSprie:getContentSize().height/2))
  	backSprie:addChild(lBorderSp)

  	-- 左侧头像蓝色背景
  	local lHeadBg = CCSprite:createWithSpriteFrameName("killRace_marry_blue_bg.png")
  	lHeadBg:setAnchorPoint(ccp(0.5,0.5))
  	lHeadBg:setPosition(ccp(backSprie:getContentSize().width*1/4-20,backSprie:getContentSize().height/2))
  	backSprie:addChild(lHeadBg)

  	-- 玩家头像
  	local picId = playerVoApi:getPic()
    local playerPhotoSp1 = playerVoApi:getPlayerPhotoSpById(picId)
  	playerPhotoSp1:setAnchorPoint(ccp(0.5,0.5))
  	playerPhotoSp1:setPosition(getCenterPoint(lHeadBg))
  	playerPhotoSp1:setScale((lHeadBg:getContentSize().height-5)/playerPhotoSp1:getContentSize().height)
  	lHeadBg:addChild(playerPhotoSp1)

  	local nameLb1 = GetTTFLabel(G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),fontSize)
  	nameLb1:setAnchorPoint(ccp(0.5,1))
  	nameLb1:setPosition(ccp(lHeadBg:getContentSize().width/2,-58))
  	lHeadBg:addChild(nameLb1)

  	-- 右侧蓝色圈
  	local rBorderSp = CCSprite:createWithSpriteFrameName("killRace_marry_border.png")
  	rBorderSp:setAnchorPoint(ccp(0.5,0.5))
  	rBorderSp:setPosition(ccp(backSprie:getContentSize().width*3/4+20,backSprie:getContentSize().height/2))
  	backSprie:addChild(rBorderSp)

  	-- 右侧头像红色背景
  	local rHeadBg = CCSprite:createWithSpriteFrameName("killRace_marry_red_bg.png")
  	rHeadBg:setAnchorPoint(ccp(0.5,0.5))
  	rHeadBg:setPosition(ccp(backSprie:getContentSize().width*3/4+20,backSprie:getContentSize().height/2))
  	backSprie:addChild(rHeadBg)

  	-- 对手头像
  	local playerPhotoSp2 = playerVoApi:getPlayerPhotoSpById(marryInfo.pic)
  	playerPhotoSp2:setAnchorPoint(ccp(0.5,0.5))
  	playerPhotoSp2:setPosition(getCenterPoint(rHeadBg))
  	playerPhotoSp2:setScale((rHeadBg:getContentSize().height-5)/playerPhotoSp2:getContentSize().height)
  	playerPhotoSp2:setVisible(false)
  	rHeadBg:addChild(playerPhotoSp2,2)

  	local nameLb2 = GetTTFLabel(marryInfo.name,fontSize)
  	nameLb2:setAnchorPoint(ccp(0.5,1))
  	nameLb2:setPosition(ccp(lHeadBg:getContentSize().width/2,-58))
  	nameLb2:setVisible(false)
  	rHeadBg:addChild(nameLb2)

  	-- 存储闪现的头像
  	local randHeadSpTb = {}
  	-- 头像配置集合
  	local headCfgTb = {}
  	-- 可用头像数量
  	local headNum = 0
  	local function getHeadSpHandler()
  		local dataTb = killRaceCfg.photoRand
	  	if dataTb then
		  	for k,v in pairs(dataTb) do
		  		-- 先放头像，隐藏
		  		local tmpSp = playerVoApi:getPlayerPhotoSpById(v)
		  		tmpSp:setAnchorPoint(ccp(0.5,0.5))
			  	tmpSp:setPosition(getCenterPoint(rHeadBg))
			  	tmpSp:setScale((rHeadBg:getContentSize().height-5)/tmpSp:getContentSize().height)
			  	tmpSp:setVisible(false)
			  	rHeadBg:addChild(tmpSp,1)

		  		table.insert(randHeadSpTb,tmpSp)
		  		headNum = headNum + 1
		  	end
		end
  	end
  	getHeadSpHandler()

  	-- 第一个是谁~
  	local lastHeadIdx = math.random(1,headNum)
  	if randHeadSpTb[lastHeadIdx] then
  		randHeadSpTb[lastHeadIdx]:setVisible(true)
  	end

  	local function acHeadHandler()
  		if time==randMarryTime then
  			if playerPhotoSp2 then
  				playerPhotoSp2:stopAllActions()
  				-- 头像尺寸
  				local spWidth = playerPhotoSp2:getContentSize().width
  				local spHeight = playerPhotoSp2:getContentSize().height
			  	local function showParticle1()
			        local particle1 = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup1.plist")
			        particle1:setPositionType(kCCPositionTypeFree)
			        particle1:setPosition(ccp(spWidth/2,spHeight/2))
			        particle1:setAutoRemoveOnFinish(true) -- 自动移除
			        playerPhotoSp2:addChild(particle1,1)

			        local particle2 = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup2.plist")
			        particle2:setPositionType(kCCPositionTypeFree)
			        particle2:setPosition(ccp(spWidth/2,spHeight/2))
			        particle2:setAutoRemoveOnFinish(true) -- 自动移除
			        playerPhotoSp2:addChild(particle2,2)
			    end
			    local function showParticle2()
			        local particle = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup3.plist")
			        particle:setPositionType(kCCPositionTypeFree)
			        particle:setPosition(ccp(spWidth/2,spHeight/2))
			        particle:setAutoRemoveOnFinish(true) -- 自动移除
			        playerPhotoSp2:addChild(particle,3)
			    end
			    local function showMarryInfoHander()
			    	self:close()
		    		if closeCallBack then
		    			closeCallBack()
		    		end
			    end
			  	local callFunc1=CCCallFunc:create(showParticle1)
			  	local delay11 = CCDelayTime:create(0.5)
			    local callFunc2=CCCallFunc:create(showParticle2)
			    local delay22 = CCDelayTime:create(1)
			    local callFunc3=CCCallFunc:create(showMarryInfoHander)
			    local acArr=CCArray:create()
			    acArr:addObject(callFunc1)
			    acArr:addObject(delay11)
			    acArr:addObject(callFunc2)
			    acArr:addObject(delay22)
			    acArr:addObject(callFunc3)
			    local seq11=CCSequence:create(acArr)
			    playerPhotoSp2:runAction(seq11)
			    -- 显示真正的对手头像
			    playerPhotoSp2:setVisible(true)
			    nameLb2:setVisible(true)
			    -- 隐藏掉假头像
  				if randHeadSpTb[lastHeadIdx] then
			  		randHeadSpTb[lastHeadIdx]:setVisible(false)
			  	end
  			end
  		else
  			-- 先把之前的头像隐藏掉
  			if randHeadSpTb[lastHeadIdx] then
		  		randHeadSpTb[lastHeadIdx]:setVisible(false)
		  	end
  			local randHeadIdx = math.random(1,headNum)
  			-- 与之前重复，处理一下
  			if randHeadIdx==lastHeadIdx then
  				-- 如果当前是1
  				if randHeadIdx==1 then
  					randHeadIdx = randHeadIdx + math.random(2,headNum)
  				else
  					-- 大于1的话，则取（idx-1）
  					randHeadIdx = randHeadIdx - 1
  				end
  			end
  			-- 跟之前的不重复
			if randHeadSpTb[randHeadIdx] then
				-- 直接显示
		  		randHeadSpTb[randHeadIdx]:setVisible(true)
		  		-- 记录当前的头像idx
		  		lastHeadIdx = randHeadIdx
		  	end
  		end
	end
	local delayTime = CCDelayTime:create(0.1)
	local acHeadFunc = CCCallFunc:create(acHeadHandler)
	local seq = CCSequence:createWithTwoActions(acHeadFunc,delayTime)
	local repeatForever=CCRepeatForever:create(seq)
  	playerPhotoSp2:runAction(repeatForever)

end

function killRaceMarrySmallDialog:dispose()

    
end







