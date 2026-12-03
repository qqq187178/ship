powerGuideNewDialog=commonDialog:new()

function powerGuideNewDialog:new(classIndex)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.guidTb = nil--大类集合
	self.cellNum = nil
	self.tv = nil
	self.classType = classIndex -- 默认弹出的小面板类别

	self.bg = nil
	self.tickIndex = 0
	self.cellInitIndex=0
	self.cellTb={}
	require "luascript/script/game/gamemodel/player/powerGuideVoApi"
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/powerGuid/powerGuidImages.plist")
	return nc
end

function powerGuideNewDialog:initTableView()
	self.guidTb = powerGuideVoApi:getClassTb()
    self.cellNum = SizeOfTable(self.guidTb)
    self.cellInitIndex = self.cellNum

	self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-36,G_VisibleSizeHeight-105))
	self.panelLineBg:setAnchorPoint(ccp(0.5,0))
	self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,20))

	local blackLayer = CCLayerColor:create(ccc4(4,31,43,255))
	blackLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight-109))
	blackLayer:setPosition(ccp(20,22))
	self.bgLayer:addChild(blackLayer,1)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
	self.bg=CCSprite:create("public/powerGuid/powerGuid_bg.jpg")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	local theY = G_VisibleSizeHeight - 85 - self.bg:getContentSize().height/2
	self.bg:setAnchorPoint(ccp(0.5,0.5))
	self.bg:setPosition(G_VisibleSizeWidth/2, theY)
	self.bgLayer:addChild(self.bg,2)

	local bgLineL=CCSprite:createWithSpriteFrameName("powerGuid_bgLine.png")
	bgLineL:setAnchorPoint(ccp(1,0.5))
	bgLineL:setPosition(self.bg:getPositionX(),theY + 25)
	self.bgLayer:addChild(bgLineL,3)

	local bgLineR=CCSprite:createWithSpriteFrameName("powerGuid_bgLine.png")
	bgLineR:setAnchorPoint(ccp(0,0.5))
	bgLineR:setPosition(self.bg:getPositionX()-2,theY + 25)
	self.bgLayer:addChild(bgLineR,4)
	bgLineR:setFlipX(true)

    -- 渐显渐隐
    local repeatForeverL=CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(0.35,50),CCFadeTo:create(0.35,255)))
    local repeatForeverR=CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(0.35,50),CCFadeTo:create(0.35,255)))
	bgLineL:runAction(repeatForeverL)
	bgLineR:runAction(repeatForeverR)
    
    theY = theY - self.bg:getContentSize().height/2 
	local bottomLine=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	bottomLine:setAnchorPoint(ccp(0.5,0.5))
	bottomLine:setScaleX((G_VisibleSizeWidth - 40)/bottomLine:getContentSize().width)
	bottomLine:setPosition(ccp(G_VisibleSizeWidth/2,theY))
	self.bgLayer:addChild(bottomLine,5)
    
	local titleBg = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
	theY = theY - 5 - titleBg:getContentSize().height/2
	titleBg:setAnchorPoint(ccp(0.5,0.5))
    titleBg:setPosition(G_VisibleSizeWidth/2,theY)
    self.bgLayer:addChild(titleBg,6)
    
    local titleLb=GetTTFLabel(getlocal("powerGuide_classTitle"),G_t11)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(G_VisibleSizeWidth/2,theY)
    self.bgLayer:addChild(titleLb,7)

	local tvX,tvY=25,40
	local tvHeight = theY - titleBg:getContentSize().height/2 - 5 - tvY

	local function callBack(...)
		return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-50,tvHeight),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setPosition(ccp(tvX,tvY))
	self.tv:setMaxDisToBottomOrTop(110)
	self.bgLayer:addChild(self.tv,8)

	
	local topHeight=self.bgSize.height-tvHeight
	self.topforbidSp:setContentSize(CCSize(self.bgSize.width,topHeight))
	self.topforbidSp:setPosition(0,tvY+theY)
    self.bottomforbidSp:setContentSize(CCSizeMake(self.bgSize.width,tvY))
    -- self.topforbidSp:setVisible(true)
    -- self.bottomforbidSp:setVisible(true)

	self:initUp()
end

function powerGuideNewDialog:initUp()
	local rankLb=GetTTFLabel(getlocal("youhua_fightRank",{""}),G_t4)
	rankLb:setAnchorPoint(ccp(0,0))
	rankLb:setPosition(ccp(10,12))
	self.bg:addChild(rankLb)

    local rank = powerGuideVoApi:getFcRank()
    local rankStr
    if rank > 0 then
    	rankStr = tostring(rank) 
    else
    	rankStr = getlocal("dimensionalWar_out_of_rank")
    end
	local rankValueLb=GetTTFLabel(rankStr,G_t11)
	rankValueLb:setAnchorPoint(ccp(0,0.5))
	rankValueLb:setPosition(ccp(10 + rankLb:getContentSize().width,10 + rankLb:getContentSize().height/2))
	self.bg:addChild(rankValueLb)
	-- rankValueLb:setColor(G_ColorYellow)

	local function gotoRankDialog()
		G_goToDialog2("rankDialog",self.layerNum+1,true)
	end
	local rankItem=GetButtonItem("mainBtnRank.png","mainBtnRank_Down.png","mainBtnRank_Down.png",gotoRankDialog)
	rankItem:setAnchorPoint(ccp(0.5,0.5))
	rankItem:setScale(0.8)
	local rankBtn=CCMenu:createWithItem(rankItem)
	rankBtn:setTouchPriority(-(self.layerNum-1)*20-5)
	rankBtn:setPosition(ccp(self.bg:getContentSize().width - 40,rankValueLb:getPositionY() + 15))
	self.bg:addChild(rankBtn)

	local power=playerVoApi:getPlayerPower()
	local powerLb=GetTTFLabel(getlocal("showAttackRank")..":",G_t4)
	powerLb:setAnchorPoint(ccp(0,0))
	powerLb:setPosition(ccp(10,16+ rankLb:getContentSize().height))
	self.bg:addChild(powerLb)

	local powerValueLb = GetTTFLabel(G_getNumberString(power).."("..FormatNumber(power)..")",G_t11)
	powerValueLb:setAnchorPoint(ccp(0,0.5))
	powerValueLb:setPosition(ccp(10+powerLb:getContentSize().width,powerLb:getPositionY() + powerLb:getContentSize().height/2))
	self.bg:addChild(powerValueLb)
	-- powerValueLb:setColor(G_ColorYellow)

	local maxPowerDescLb=GetTTFLabel(getlocal("powerGuide_maxPower"),G_t4)
	maxPowerDescLb:setPosition(ccp(self.bg:getContentSize().width/2,self.bg:getContentSize().height/2 + 65))
	self.bg:addChild(maxPowerDescLb)
	-- maxPowerDescLb:setColor(G_ColorYellow)

	

	local percent=0	
	-- for i=1,self.cellNum do
	-- 	local classData = powerGuideVoApi:getClassContentData(i)
	-- 	percent=percent+classData[3]
	-- end
	-- percent=(percent/self.cellNum) * 100

	-- if(percent>100)then
	-- 	percent=100
	-- end
	AddProgramTimer(self.bg,ccp(self.bg:getContentSize().width/2,self.bg:getContentSize().height/2 + 20),11,22,string.format("%.2f",percent).."%","powerGuid_barBg.png","powerGuid_bar.png",33)
	local bar = tolua.cast(self.bg:getChildByTag(11),"CCProgressTimer")
	bar:setPercentage(percent)
end

function powerGuideNewDialog:refreshUp()
	local percent=0	
	for i=1,self.cellNum do
		local ixs=self.guidTb[i]
		local classData = powerGuideVoApi:getClassContentData(ixs)
		percent=percent+classData[3]
	end
	percent=(percent/self.cellNum) * 100

	if(percent>100)then
		percent=100
	end
	local bar = tolua.cast(self.bg:getChildByTag(11),"CCProgressTimer")
	bar:setPercentage(percent)

	local barLb = tolua.cast(bar:getChildByTag(22),"CCLabelTTF")
	barLb:setString(string.format("%.2f",percent).."%")
end


function powerGuideNewDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return math.ceil(self.cellNum/3)
	elseif fn=="tableCellSizeForIndex" then
		return  CCSizeMake(G_VisibleSizeWidth-50,230)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local classIndex = 0
		
		local function showDetailPanel(tag,object)
			if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
				self:showSmallDialog(self.guidTb[tag])
			end
		end
		local singW = (G_VisibleSizeWidth-50)/3
		local cellH = 230
		local theX
		for i=1,3 do
			classIndex = idx * 3 + i
			if classIndex <= self.cellNum then
				local classData = powerGuideVoApi:getClassContentData(self.guidTb[classIndex],false)
				if classData then
					theX = singW * i - singW * 0.5

					local selectN = CCSprite:createWithSpriteFrameName("powerGuid_classBg.png")
				    local selectS = CCSprite:createWithSpriteFrameName("powerGuid_classSelectedBg.png")
				    local selectD = GraySprite:createWithSpriteFrameName("powerGuid_classSelectedBg.png")

				    local classIconN = CCSprite:createWithSpriteFrameName("powerGuid_icon"..self.guidTb[classIndex].."_0.png")--classData[2]
					classIconN:setAnchorPoint(ccp(0.5,0.5))
					classIconN:setPosition(ccp(selectN:getContentSize().width/2,selectN:getContentSize().height/2 - 6))
					selectN:addChild(classIconN,2)


					local classIconS = CCSprite:createWithSpriteFrameName("powerGuid_icon"..self.guidTb[classIndex].."_1.png")--classData[2]
					classIconS:setAnchorPoint(ccp(0.5,0.5))
					classIconS:setPosition(ccp(selectS:getContentSize().width/2,selectS:getContentSize().height/2 - 6))
					selectS:addChild(classIconS,2)

				    local itemBg = CCMenuItemSprite:create(selectN,selectS,selectD)
				    itemBg:setAnchorPoint(ccp(0.5,0.5))
				    itemBg:registerScriptTapHandler(showDetailPanel)
				    itemBg:setTag(classIndex)

					local itemMenu=CCMenu:createWithItem(itemBg)
					
					itemMenu:setTouchPriority(-(self.layerNum-1)*20-2)
					itemMenu:setPosition(ccp(theX, cellH/2))
					cell:addChild(itemMenu,1)

					local fsize = 25
				    if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
				        fsize=18
				    end

					local titleLb=GetTTFLabelWrap(classData[1],G_getLS(22,18),CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
					titleLb:setAnchorPoint(ccp(0.5,0.5))
					titleLb:setPosition(ccp(itemBg:getContentSize().width/2,itemBg:getContentSize().height - 18))
					itemBg:addChild(titleLb)

					
					local percent = classData[3] * 100
					AddProgramTimer(selectN,ccp(-1+selectN:getContentSize().width/2,-9+selectN:getContentSize().height/2),10+classIndex,nil,nil,"powerGuid_barBig.png","powerGuid_barBig.png",20+classIndex,nil,nil,nil,nil,1)
					local barN = tolua.cast(selectN:getChildByTag(10+classIndex),"CCProgressTimer")
					barN:setPercentage(percent)
					barN:setRotation(-90)

					local barBgN = tolua.cast(selectN:getChildByTag(20+classIndex),"CCSprite")
					barBgN:setRotation(-90)
					barBgN:setOpacity(0)

					AddProgramTimer(selectS,ccp(-1+selectS:getContentSize().width/2,-9+selectS:getContentSize().height/2),10+classIndex,nil,nil,"powerGuid_barBig.png","powerGuid_barBig.png",20+classIndex,nil,nil,nil,nil,1)
					local barS = tolua.cast(selectS:getChildByTag(10+classIndex),"CCProgressTimer")
					barS:setPercentage(percent)
					barS:setRotation(-90)

					local barBgS = tolua.cast(selectS:getChildByTag(20+classIndex),"CCSprite")
					barBgS:setRotation(-90)
					barBgS:setOpacity(0)

					local perLb = GetTTFLabel(string.format("%.2f",percent).."%",G_t11)
					perLb:setAnchorPoint(ccp(0.5,0.5))
					perLb:setPosition(ccp(theX,itemMenu:getPositionY()- itemBg:getContentSize().height/2 + 15))
					-- perLb:setColor(G_ColorYellow)
					cell:addChild(perLb,3)



					--[[
					-- loading背景光圈
				    local loadingBgSp = CCSprite:createWithSpriteFrameName("loading_circle.png")
				    loadingBgSp:setAnchorPoint(ccp(0.5,0.5))
				    loadingBgSp:setScale(0.5)
				    loadingBgSp:setPosition(theX,itemMenu:getPositionY())
				    cell:addChild(loadingBgSp,5)
				    
					-- 光圈一直转
				    local rotate = CCRotateBy:create(2,360)
					local delay = CCDelayTime:create(1)

					local seq = CCSequence:createWithTwoActions(rotate,delay)	
					local rotateForever = CCRepeatForever:create(seq)			    
				    loadingBgSp:runAction(rotateForever)

					self.cellTb[classIndex]={barN,barS,perLb,loadingBgSp}
					]]
					self.cellTb[classIndex]={barN,barS,perLb}
				end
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

function powerGuideNewDialog:refreshCellTb(classIndex)
	local tb = self.cellTb[classIndex]
	if tb then
		local classData = powerGuideVoApi:getClassContentData(self.guidTb[classIndex])
		if classData then
			local percent = classData[3] * 100
			local barN = tolua.cast(tb[1],"CCProgressTimer")
			local barS = tolua.cast(tb[2],"CCProgressTimer")
			local perLb = tolua.cast(tb[3],"CCLabelTTF")
			-- local loadingBgSp = tolua.cast(tb[4],"CCSprite")
			if barN then
				barN:setPercentage(percent)
			end
			if barS then
				barS:setPercentage(percent)
			end
			if perLb then
				perLb:setString(string.format("%.2f",percent).."%")
			end
			-- if loadingBgSp then
			-- 	loadingBgSp:stopAllActions()
			-- 	loadingBgSp:removeFromParentAndCleanup(true)
			-- 	loadingBgSp = nil
			-- end
			self.cellTb[classIndex] = nil
		end
	end
end

function powerGuideNewDialog:fastTick()
	self.tickIndex=self.tickIndex+1
	if(self.tickIndex%5==0)then
		self:refreshCellTb(self.cellInitIndex)
		self.cellInitIndex=self.cellInitIndex-1
	end
	if(self.cellInitIndex==0)then
		self:refreshUp()
		base:removeFromNeedRefresh(self)
	end
end

function powerGuideNewDialog:showSmallDialog(classIndex)
	local function gotoFun(class,index)
		self:redirect(class,index)
	end
	powerGuideVoApi:showDetailPanel(classIndex,gotoFun,self.layerNum+1)
end


function powerGuideNewDialog:redirect(classIndex,idx)
	self:close()
	if classIndex == powerGuideVoApi.CLASS_player then--角色
		if(idx==1)then--统率等级
            playerVoApi:showPlayerDialog(1,self.layerNum)
		elseif(idx==2)then--技能等级
            playerVoApi:showPlayerDialog(2,self.layerNum)
		elseif(idx==3)then--科技等级
			G_goto(GT_tech, self.layerNum, 1)
		elseif(idx==4)then--军团科技等级
            require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSkillDialog"
			local td=allianceSkillDialog:new(self.layerNum)
			local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_technology"),true,self.layerNum)
			sceneGame:addChild(dialog,self.layerNum)
		elseif idx==5 or idx==6 then--兵种强度
			G_goto(GT_tankfactory, self.layerNum, 1)
		elseif(idx==7)then--个人繁荣度
			playerVoApi:showPlayerDialog(1,3)
		end
	elseif classIndex == powerGuideVoApi.CLASS_armor then--海兵方阵(海兵方阵品质/海兵方阵强化等级)
		G_goToDialog2("armorMatrix",4,true)
	elseif classIndex == powerGuideVoApi.CLASS_accessory then--配件
		if(idx==1 or idx==3 or idx==4 )then--已装配件品质
			accessoryVoApi:showAccessoryDialog(sceneGame,self.layerNum)
		elseif(idx==2)then--配件强化等级
			local canUpgrade=powerGuideVoApi:checkCanUpgrade()
			if(canUpgrade==2)then
                local td=shopVoApi:showPropDialog(self.layerNum,true,1)
				--td:tabClick(1,false)
			elseif(canUpgrade==0)then
				accessoryVoApi:showAccessoryDialog(sceneGame,self.layerNum)
			end
		end
	elseif classIndex == powerGuideVoApi.CLASS_hero then--将领
		if(idx==4)then--将领装备强度
			G_goToDialog("hu",4,true)
		else--将领品质/将领等级/将领技能等级
			G_goToDialog("js",4,true)
		end
	elseif classIndex == powerGuideVoApi.CLASS_alienweapon then--异星武器(异星武器品质/异星武器等级)
		G_goToDialog2("alienWeapon",4,true)
	elseif classIndex == powerGuideVoApi.CLASS_alientech then--异星科技
		if((idx==1)or(idx==2))then--常规军舰/特战军舰
			G_goToDialog("rt",4,true)
		end
	elseif classIndex == powerGuideVoApi.CLASS_superequip then--超级装备
		G_goToDialog("fb",4,true)
	elseif classIndex == powerGuideVoApi.CLASS_plane then--打飞机
		planeVoApi:showMainDialog(4)
	elseif classIndex == powerGuideVoApi.CLASS_tender then-- 补给舰
		if idx == 3 then
			tenderVoApi:showTechDialog(3)
		else
			tenderVoApi:showMainDialog(3,0)
		end
	elseif classIndex == powerGuideVoApi.CLASS_medal then--指挥官徽章
		medalVoApi:showMedalDialog(4)
	elseif classIndex == powerGuideVoApi.CLASS_alienArms then--指挥官徽章
		G_goToDialog("alienCenter",3,true)
		alienArmsVoApi:showEnterDialog(5,(idx-1)%3)
	elseif classIndex == powerGuideVoApi.CLASS_tactical then--战术组件
		if idx <= 3 then
			tacticalVoApi:showMainDialog(3)
		else
			zjtzVoApi:showMainDialog(3)
		end
	elseif classIndex == powerGuideVoApi.CLASS_ai then--ai
		AITroopsFleetVoApi:showDialog(3)
	elseif classIndex == powerGuideVoApi.CLASS_eliteShip then--战术组件
		eliteShipVoApi:showCenterDialog(3)
	elseif classIndex == powerGuideVoApi.CLASS_armyUniform then-- 军装
		playerVoApi:showPlayerDialog(4, 3)
	elseif classIndex == powerGuideVoApi.CLASS_coordination then -- 协同指挥
		if idx == 1 then -- 战争塑像界面
			warStatueVoApi:showWarStatueDialog(3)
		else -- 协同中心主界面
			-- 没达到星级的最低要求
			if coordinationCommandVoApi:checkStarCountEnough(false) == false then
				warStatueVoApi:showWarStatueDialog(3)
			else
				coordinationCommandVoApi:showMainDialog(3)
			end
		end
	elseif classIndex == powerGuideVoApi.CLASS_mecha then
		mechaVoApi:showMainDialog(3)
	elseif classIndex == powerGuideVoApi.CLASS_strategy then
		strategyCenterVoApi:showMainDialog(3)
	elseif classIndex == powerGuideVoApi.CLASS_shipformation then
		shipFormationVoApi:showMainDialog(3)
	elseif classIndex == powerGuideVoApi.CLASS_dockRefit then
		dockRefitVoApi:showMainDialog(3)
	elseif classIndex == powerGuideVoApi.CLASS_shipArc then
		shipArcVoApi:showMainDialog(3)
	elseif classIndex == powerGuideVoApi.CLASS_spy then
		spyVoApi:showMainDialog(3)
	end
end

-- 此方法仅用于延迟弹小面板，修改需谨慎，此方法在大面板出现的动画结束之后会调用一次
function powerGuideNewDialog:getDataByType()
	if self.classType~=nil then
		self:showSmallDialog(self.classType)
		self.classType = nil
	end
end

function powerGuideNewDialog:dispose()
    powerGuideVoApi:clear()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/powerGuid/powerGuid_bg.jpg")
	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/powerGuid/powerGuidImages.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/powerGuid/powerGuidImages.pvr.ccz")
	self.guidTb = nil--大类集合
	self.cellNum = nil
	self.tv = nil
	self.classType = nil
	self.bg = nil
	self.tickIndex = nil
	self.cellInitIndex=nil
	self.cellTb=nil
end