plane = {
	
}
-- local blendFunc = ccBlendFunc:new()
-- blendFunc.src = GL_DST_COLOR
-- blendFunc.dst = GL_ONE_MINUS_SRC_ALPHA
-- self.nightSpriteBg:setBlendFunc(blendFunc)
-- self.sceneSp:addChild(self.nightSpriteBg,3000)
function plane:initPlanesCfg( )
	if G_isIphone5()==true or G_isIphoneX()==true then--适配
		self.downPos={ccp(-866,-680),ccp(866,674)}--左右飞机战场内的到达坐标
		self.lStartPos={["p1"]=ccp(755,862),["p2"]=ccp(755,862),["p3"]=ccp(755,862),["p4"]=ccp(755,862)}--飞机进场前起始坐标
		self.rStartPos={["p1"]=ccp(-113,444),["p2"]=ccp(-113,444),["p3"]=ccp(-113,444),["p4"]=ccp(-113,444)}
	else
		self.downPos={ccp(-866,-680),ccp(866,674)}--左右飞机战场内的到达坐标
		self.lStartPos={["p1"]=ccp(755,862),["p2"]=ccp(755,862),["p3"]=ccp(755,862),["p4"]=ccp(755,862)}--飞机进场前起始坐标
		self.rStartPos={["p1"]=ccp(-113,444),["p2"]=ccp(-113,444),["p3"]=ccp(-113,444),["p4"]=ccp(-113,444)}
	end
	self.skillNameColor={G_ColorWhite,G_ColorEquipGreen,G_ColorBlue,G_ColorPurple,G_ColorYellow}
end
--实例化飞机
function plane:new(tid,area,picNum,sId,isSpace,parent,isBoss,newShellsNum)
	local nc = {}
	setmetatable(nc,self)
	self.__index=self
	nc.tid	  = tid
	nc.area   = area
	nc.picNum = picNum
	nc.parent = parent
	nc.isSpace = isSpace
	nc.sId = sId  
	nc.skillCD =0
	nc.curPlaneShells = {}
	nc.curPlaneShellsTop = newShellsNum or 5----飞机能量点数最大值（5以上的能量值 = 飞机 + 飞机技能）
	-- nc.skillId = planeCfg.skillCfg[sId].planeAnim
	nc.colorId = sId and planeGrowCfg.grow[sId]["color"] or nil
	nc.skillGroup = sId and planeCfg.skillCfg[sId].skillGroup+1 or nil
	nc.SpStPos = ccp(0,0)

	if isBoss==true then
		nc:initCurShells()
	else
		nc:init()
	end
	
	return nc
end

function plane:init()
	self:initPlanesCfg()
	self.isWillDie = false
	self.inBattle = false
	self.curPlaneShells = {}--玩家信息下面显示的当前回合的炸弹数量
	self.curShellsNum = 1
	self.container = CCNode:create()
	if self.isSpace == true then
		self.container:setVisible(false)
	end
	-- local replacePic = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
	-- replacePic:setContentSize(CCSizeMake(100,100))
	-- self.container:addChild(replacePic,5)

	local planeFrameName = self.tid.."_"..self.picNum..".png"--第5层
	self.sprite = CCSprite:createWithSpriteFrameName(planeFrameName)
	self.container:addChild(self.sprite,5)--飞机本身
	self.SpStPos.x,self.SpStPos.y = self.sprite:getPositionX(),self.sprite:getPositionY()

 	local stPos = self.area == 1 and self.rStartPos[self.tid] or self.lStartPos[self.tid]
    self.container:setPosition(stPos)

    if self.area == 1 then
    	if self.parent and self.parent.planeLayer then
	         self.parent.planeLayer:addChild(self.container,2) --添加到战场
	    end	
    else
    	if self.parent and self.parent.planeLayer then
	         self.parent.planeLayer:addChild(self.container,2) --添加到战场
	    end
    end
    self:initCurShells()
    if self.skillGroup and self.parent and self.parent.container and self.colorId then
    	self:initSkillName(self.parent.container)
    end
end

function plane:refNewShells( newShellsNum )
	newShellsNum = newShellsNum > self.curPlaneShellsTop and self.curPlaneShellsTop or newShellsNum
	if newShellsNum <= self.curPlaneShellsTop then
		self.curShellsNum = newShellsNum
		for k,v in pairs(self.curPlaneShells) do
			if k < self.curShellsNum+1 then
				if k==tonumber(self.curShellsNum) then
					self:showNewPlaneShells(self.curPlaneShells[k])
				else
					self.curPlaneShells[k]:setVisible(true)
				end
			else
				self.curPlaneShells[k]:setVisible(false)
			end
		end
	end
end

function plane:showNewPlaneShells(showSp)
	if showSp then
		local actionSp = CCSprite:createWithSpriteFrameName("plane_energy_effect_1.png")
		actionSp:setPosition(getCenterPoint(showSp))
		showSp:addChild(actionSp)
		local pzArr=CCArray:create()
		for kk=1,10 do
		    local nameStr="plane_energy_effect_"..kk..".png"
		    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
		    pzArr:addObject(frame)
		end
		local animation=CCAnimation:createWithSpriteFrames(pzArr)
		animation:setDelayPerUnit(0.07/self.parent.warSpeed)
		local animate=CCAnimate:create(animation)
		local fadeOut = CCFadeOut:create(0.3)
		-- local showShellsFunc = CCCallFuncN:create(showShellsCallBack)
		local showSeq = CCSequence:createWithTwoActions(animate,fadeOut)
		actionSp:runAction(showSeq)
		showSp:setVisible(true)
	end
end

function plane:initCurShells( )
	if self.parent==nil then
		do return end
	end
	local heightSize = 60
	local addSize = 0--(self.tid =="p2" or self.tid =="p4") and 15 or 5--"p2 和 p4 两架飞机图片更宽"
	if self.area  == 1 and self.parent.leftPlayerSp then
		
		local shellBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
		shellBg:setContentSize(CCSizeMake(self.parent.leftPlayerSp:getContentSize().width-20,heightSize))
		shellBg:setAnchorPoint(ccp(0,1))
		shellBg:setOpacity(200)
		shellBg:setPosition(ccp(0,29))
		self.parent.leftPlayerSp:addChild(shellBg,-1)
		-- print("self.tid---->",self.tid)
		local fjIcon = CCSprite:createWithSpriteFrameName("plane_icon_"..self.tid..".png")
		fjIcon:setAnchorPoint(ccp(0,1))
		fjIcon:setPosition(ccp(0,heightSize))
		fjIcon:setScale(heightSize*0.5/fjIcon:getContentSize().height)
		shellBg:addChild(fjIcon)

		for i=1,self.curPlaneShellsTop do
			local shellsSp = CCSprite:createWithSpriteFrameName("planeEnergy.png")
			shellsSp:setAnchorPoint(ccp(0,0))
			shellsSp:setPosition((shellsSp:getContentSize().width)*(i-1),0)
			shellBg:addChild(shellsSp)
			shellsSp:setVisible(false)
			self.curPlaneShells[i] = shellsSp
		end
		self.curPlaneShells[1]:setVisible(true)

	elseif self.area == 2 and self.parent.rightPlayerSp then
		
		local shellBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
		shellBg:setContentSize(CCSizeMake(self.parent.rightPlayerSp:getContentSize().width-20,heightSize))
		shellBg:setAnchorPoint(ccp(1,1))
		shellBg:setOpacity(200)
		shellBg:setPosition(ccp(self.parent.rightPlayerSp:getContentSize().width,29))
		self.parent.rightPlayerSp:addChild(shellBg,-1)

		local fjIcon = CCSprite:createWithSpriteFrameName("plane_icon_"..self.tid..".png")
		fjIcon:setAnchorPoint(ccp(1,1))
		fjIcon:setPosition(ccp(shellBg:getContentSize().width,heightSize))
		fjIcon:setScale(heightSize*0.5/fjIcon:getContentSize().height)
		shellBg:addChild(fjIcon)		

		for i=1,self.curPlaneShellsTop do
			local shellsSp = CCSprite:createWithSpriteFrameName("planeEnergy.png")
			shellsSp:setAnchorPoint(ccp(1,0))
			shellsSp:setPosition(shellBg:getContentSize().width-(shellsSp:getContentSize().width)*(i-1),0)
			shellBg:addChild(shellsSp)
			shellsSp:setVisible(false)
			self.curPlaneShells[i] = shellsSp
		end
		self.curPlaneShells[1]:setVisible(true)
	end

	if self.parent and self.parent.getShellsNum and self.parent.superEquipData then
		local num=self.parent:getShellsNum(1,self.area)
		if num then 
			for i=1,num do
				self.curPlaneShells[i]:setVisible(true)
			end
		end
	end
end

function plane:runSkillAction( )
	if self.skillBg ==nil then
		printf("self.skillBg is nil ~~~")
		do return end
	end
	self.skillBg:setPosition(getCenterPoint(self.pppParent))
	self.skillName:setScale(1.4)

	local lbScaleSmall = CCScaleTo:create(0.3/self.parent.warSpeed,0.88)
	local lbScaleBig = CCScaleTo:create(0.1/self.parent.warSpeed,1)
	local lbFadeOut = CCFadeOut:create(0.6/self.parent.warSpeed)
	local function callBack()
		self.skillBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*2))
		self.skillName:setVisible(false)
		self.nameLine1:setVisible(false)
		self.nameLine2:setVisible(false)
		self.planeBgSp:setVisible(false)
		self.planeSp:setVisible(false)
	end
	local callFunc = CCCallFuncN:create(callBack)
	local acArr = CCArray:create()
	acArr:addObject(lbScaleSmall)
	acArr:addObject(lbScaleBig)
	acArr:addObject(lbFadeOut)
	acArr:addObject(callFunc)
	local seq = CCSequence:create(acArr)
	self.nameLine1:setVisible(true)
	self.nameLine2:setVisible(true)
	self.planeBgSp:setVisible(true)
	self.planeSp:setVisible(true)
	self.skillName:setVisible(true)
	self.skillName:runAction(seq)

	local bgFadeIn = CCFadeIn:create(0.15/self.parent.warSpeed)
	local bgDelayTime = CCDelayTime:create(0.7/self.parent.warSpeed)
	local bgFadeOut = CCFadeOut:create(0.15/self.parent.warSpeed)
	local bgAcArr = CCArray:create()
	bgAcArr:addObject(bgFadeIn)
	bgAcArr:addObject(bgDelayTime)
	bgAcArr:addObject(bgFadeOut)
	local bgSeq = CCSequence:create(bgAcArr)
	self.skillNameBg:runAction(bgSeq)

	local lineMovTo = CCMoveTo:create(0.2/self.parent.warSpeed,ccp(self.skillNameBg:getContentSize().width,self.nameLine1:getPositionY()))
	local lineFadeOut = CCFadeOut:create(0.8/self.parent.warSpeed)
	local seqL1 = CCSequence:createWithTwoActions(lineMovTo,lineFadeOut)
	self.nameLine1:runAction(seqL1)

	local lineMovTo2 = CCMoveTo:create(0.2/self.parent.warSpeed,ccp(0,self.nameLine2:getPositionY()))
	local lineFadeOut2 = CCFadeOut:create(0.8/self.parent.warSpeed)
	local function lineCallBack2()
		if self.nameLine1 then
			self.nameLine1:setPosition(ccp(0,self.nameLine1:getPositionY()))
		end
		if self.nameLine2 then
			self.nameLine2:setPosition(ccp(self.skillNameBg:getContentSize().width,self.nameLine2:getPositionY()))
		end
	end
	local lineCallFunc2 = CCCallFuncN:create(lineCallBack2)
	local lineArrL2 = CCArray:create()
	lineArrL2:addObject(lineMovTo2)
	lineArrL2:addObject(lineFadeOut2)
	lineArrL2:addObject(lineCallFunc2)
	local seqL2 = CCSequence:create(lineArrL2)
	self.nameLine2:runAction(seqL2)

	local pzArr=CCArray:create()
	for kk=1,8 do
	    local nameStr="plane_skill_show_"..kk..".png"
	    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
	    pzArr:addObject(frame)
	end
	local animation=CCAnimation:createWithSpriteFrames(pzArr)
	animation:setDelayPerUnit(0.0625/self.parent.warSpeed)
	local animate=CCAnimate:create(animation)
	local reverseAc = animate:reverse()
	local planeBgSeq = CCSequence:createWithTwoActions(animate,reverseAc)
	self.planeBgSp:runAction(planeBgSeq)

	local planeTargetPos1 = ccp(10,self.planeSp:getPositionY())
	local planeTargetPos3 = ccp(self.skillBg:getContentSize().width,self.planeSp:getPositionY())
	if self.area==2 then
		planeTargetPos1 = ccp(self.skillBg:getContentSize().width-10-self.planeSp:getContentSize().width,self.planeSp:getPositionY())
		planeTargetPos3 = ccp(-self.skillBg:getContentSize().width-self.planeSp:getContentSize().width,self.planeSp:getPositionY())
	end

	local planeMove1 = CCMoveTo:create(0.25/self.parent.warSpeed,planeTargetPos1)
	local planeDelayTime = CCDelayTime:create(0.15)
	local planeMove3 = CCMoveTo:create(0.5/self.parent.warSpeed,planeTargetPos3)
	local planeFlyArr = CCArray:create()
	planeFlyArr:addObject(planeMove1)
	planeFlyArr:addObject(planeDelayTime)
	planeFlyArr:addObject(planeMove3)
	local function planeResetCallBack()
		if self.area==2 then
			self.planeSp:setPosition(ccp(self.skillBg:getContentSize().width,self.planeSp:getPositionY()))
		else
			self.planeSp:setPosition(ccp(-self.planeSp:getContentSize().width,self.planeSp:getPositionY()))
		end
	end
	local planeRestFunc = CCCallFuncN:create(planeResetCallBack)
	planeFlyArr:addObject(planeRestFunc)
	local callFunc = CCCallFuncN:create(planeResetCallBack)
	local planeFlySeq = CCSequence:create(planeFlyArr)
	self.planeSp:runAction(planeFlySeq)

	local needSp = CCSprite:createWithSpriteFrameName("BlackAlphaBg.png")
	needSp:setOpacity(0)
	self.sprite:addChild(needSp)
	local function runAudio( )
		PlayEffect(audioCfg.planeSkill)
		needSp:removeFromParentAndCleanup(true)
	end

	local delayT2 = CCDelayTime:create(0.3)
	local runA = CCCallFuncN:create(runAudio)
	local acArr2 = CCArray:create()
	acArr2:addObject(delayT2)
	acArr2:addObject(runA)
	local seq2 = CCSequence:create(acArr2)
	needSp:runAction(seq2)
end

function plane:initSkillName(pppParent)
	self.pppParent = pppParent
	self.skillBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
	self.skillBg:setOpacity(0)
	self.skillBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	self.skillBg:setAnchorPoint(ccp(0.5,0.5))
	self.skillBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*2))
	pppParent:addChild(self.skillBg,25)

	self.skillNameBg = CCSprite:createWithSpriteFrameName("plane_skill_name_bg.png")
	self.skillNameBg:setPosition(self.skillBg:getContentSize().width/2,self.skillBg:getContentSize().height/2+150)
	self.skillBg:addChild(self.skillNameBg)
	self.skillNameBg:setOpacity(0)

	self.nameLine1 = CCSprite:createWithSpriteFrameName("plane_skill_name_line.png")
	self.nameLine1:setAnchorPoint(ccp(1,0.5))
	self.nameLine1:setPosition(0,self.skillNameBg:getContentSize().height)
	self.skillNameBg:addChild(self.nameLine1)

	self.nameLine2 = CCSprite:createWithSpriteFrameName("plane_skill_name_line.png")
	self.nameLine2:setAnchorPoint(ccp(0,0.5))
	self.nameLine2:setPosition(self.skillNameBg:getContentSize().width,0)
	self.skillNameBg:addChild(self.nameLine2)		

	local bigStrSize,smlStrSize = 50,35
	self.skillName = GetTTFLabel(getlocal("plane_skill_name_s"..self.skillGroup),bigStrSize)
	if self.skillName:getContentSize().width > G_VisibleSizeWidth*0.5 then
		self.skillName = GetTTFLabelWrap(getlocal("plane_skill_name_s"..self.skillGroup),smlStrSize,CCSizeMake(G_VisibleSizeWidth*0.5,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	end
	self.skillName:setColor(self.skillNameColor[self.colorId])
	self.skillName:setAnchorPoint(ccp(0.5,0.5))
	self.skillName:setVisible(false)

	self.skillName:setPosition(getCenterPoint(self.skillNameBg))
	self.skillNameBg:addChild(self.skillName,1)

	self.planeBgSp=CCSprite:createWithSpriteFrameName("plane_skill_show_1.png")
	self.planeBgSp:setAnchorPoint(ccp(0.5,0.5))
	self.planeBgSp:setScale(2)
	self.planeBgSp:setPosition(self.skillNameBg:getPositionX(),self.skillBg:getContentSize().height/2)
	if self.area==2 then
		self.planeBgSp:setFlipX(true)
	end
	self.skillBg:addChild(self.planeBgSp)

	self.planeSp=CCSprite:createWithSpriteFrameName(self.tid.."_3.png")
	self.planeSp:setAnchorPoint(ccp(0,0.5))
	if self.area==2 then
		self.planeSp:setFlipX(true)
		self.planeSp:setPosition(self.skillBg:getContentSize().width,self.skillBg:getContentSize().height/2)
	else
		self.planeSp:setPosition(-self.planeSp:getContentSize().width,self.skillBg:getContentSize().height/2)
	end
	
	self.skillBg:addChild(self.planeSp)

	self.nameLine1:setVisible(false)
	self.nameLine2:setVisible(false)
	self.planeBgSp:setVisible(false)
	self.planeSp:setVisible(false)
end
function plane:beginAttAction( )
	
	if self.sprite then
		-- print("flyAction----self.tid---slf.picNum--->",self.tid,self.picNum)
		local movTo = CCMoveTo:create(0.8/self.parent.warSpeed,self.downPos[self.picNum])
		local delayT = CCDelayTime:create(1)
		local function callBack()
				local stPos = self.area == 1 and self.rStartPos[self.tid] or self.lStartPos[self.tid]
				self.sprite:setPosition(self.SpStPos)
		end
		local callFunc = CCCallFuncN:create(callBack)
		local acArr=CCArray:create()
		acArr:addObject(delayT)
		acArr:addObject(movTo)
		acArr:addObject(callFunc)
		local seq=CCSequence:create(acArr)
		self.sprite:runAction(seq)

		local needSp = CCSprite:createWithSpriteFrameName("BlackAlphaBg.png")
		needSp:setOpacity(0)
		self.sprite:addChild(needSp)
		local function runAudio( )
			PlayEffect(audioCfg.planeFly)
			needSp:removeFromParentAndCleanup(true)
		end

		local delayT2 = CCDelayTime:create(0.5)
		local runA = CCCallFuncN:create(runAudio)
		local acArr2 = CCArray:create()
		acArr2:addObject(delayT2)
		acArr2:addObject(runA)
		local seq2 = CCSequence:create(acArr2)
		needSp:runAction(seq2)


	end
end

function plane:runSkillAnimation(pareantLayer,layer,stDelay,whiNum)
	do return end
	local addPosX,addPosY = G_VisibleSizeWidth*0.29,G_VisibleSizeHeight*0.45
	local effPos = whiNum == 2 and {ccp(250,150),ccp(350,250),ccp(100,200),ccp(230,230),ccp(200,400),ccp(450,220)} or {ccp(250+addPosX,250+addPosY),ccp(350+addPosX,350+addPosY),ccp(100+addPosX,300+addPosY),ccp(100+addPosX,500+addPosY),ccp(200+addPosX,400+addPosY),ccp(400+addPosX,350+addPosY)}
	for ii=1,6 do
	  local beAttcEff="plane_bigShells_1.png" --开火动画
      local m_beAttcEff=CCSprite:createWithSpriteFrameName(beAttcEff)
      pareantLayer:addChild(m_beAttcEff,layer) --开火动画   
      m_beAttcEff:setVisible(false)
      local beFireArr=CCArray:create()
      for i=1,16 do
         local nameStr = "plane_bigShells_"..i..".png"
         local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
         beFireArr:addObject(frame)
      end
      local animation=CCAnimation:createWithSpriteFrames(beFireArr)
      animation:setDelayPerUnit(0.05)
      local animate=CCAnimate:create(animation)
      m_beAttcEff:setPosition(effPos[ii])
      
      local function removeFireSp()
          m_beAttcEff:removeFromParentAndCleanup(true)
          m_beAttcEff=nil
      end
      local ffunc=CCCallFuncN:create(removeFireSp)
      local acArr=CCArray:create()
      local delayT = CCDelayTime:create(stDelay+0.1*ii)
      acArr:addObject(delayT)
      acArr:addObject(animate)
      acArr:addObject(ffunc)
      local seq=CCSequence:create(acArr)
      m_beAttcEff:setVisible(true)
      m_beAttcEff:runAction(seq)


		local needSp = CCSprite:createWithSpriteFrameName("BlackAlphaBg.png")
		needSp:setOpacity(0)
		m_beAttcEff:addChild(needSp)
		local function runAudio( )
		PlayEffect(audioCfg.planeBomb)
		needSp:removeFromParentAndCleanup(true)
		end
		local delayT2 = CCDelayTime:create(stDelay+0.1*ii)
		local runA = CCCallFuncN:create(runAudio)
		local acArr2 = CCArray:create()
		acArr2:addObject(delayT2)
		acArr2:addObject(runA)
		local seq2 = CCSequence:create(acArr2)
		needSp:runAction(seq2)

	end
end

function plane:dispose( )
	self.tid	= nil
	self.area   = nil
	self.picNum = nil
	self.parent = nil
	self.isSpace = nil
	self.skillGroup = nil
	self.SpStPos = nil
	self.isWillDie = nil
	self.inBattle = nil
	self.container = nil
	self.skillBg = nil
	self.skillName = nil
	self.nameLine1 = nil
	self.nameLine2 = nil
	self.pppParent = nil
	self.sprite = nil
	self.SpStPos = nil
	self.colorId = nil
	self.curPlaneShells =nil
end