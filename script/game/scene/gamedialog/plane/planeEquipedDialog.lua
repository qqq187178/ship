planeEquipedDialog={}

function planeEquipedDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.planeLvLbTb = {}

	return nc
end

function planeEquipedDialog:init(layerNum,parent,planeId)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self.nameFontSize=23
	self.desFontSize=20
	self.iconSize=80
	if planeId then
		self.planeList=planeVoApi:getPlaneList()
		for k,v in pairs(self.planeList) do
			if v.pid==planeId then
				self.selectIdx=k
			end
		end
	end
	self:initPlaneList()
	self:initSkillLayer()

	local function refreshSkills(event,data)
		self.planeList=planeVoApi:getPlaneList()
		local planeId=data.pid
		local slotIdx=data.idx
		local activeFlag=data.activeFlag
		if planeId and slotIdx and activeFlag~=nil then
			self.planeVo=planeVoApi:getPlaneVoById(planeId)
			self:refreshSkillSlot(slotIdx,activeFlag)
			self:initPlaneInfo(true)
		end
	end
	self.refreshListener=refreshSkills
	eventDispatcher:addEventListener("plane.skill.refresh",self.refreshListener)

	local function planeRefresh(event,data)
		self.planeList=planeVoApi:getPlaneList()
		if self.planeVo and self.planeVo.idx and self.planeList[self.planeVo.idx] then
			self.planeVo=self.planeList[self.planeVo.idx]
		end
		self:refreshPlaneList()
	end
	self.expeditionListener=planeRefresh
	eventDispatcher:addEventListener("plane.expedition.refresh",self.expeditionListener)

	-- otherGuideMgr:endGuideStep(33)
  	
	-- eventDispatcher:dispatchEvent("plane.guide.show")
   
	return self.bgLayer
end

function planeEquipedDialog:initPlaneList()
	self.planeTb={}
	self.planeList=planeVoApi:getPlaneList()
	local num=SizeOfTable(planeCfg.plane)
	local space=10
	local iconW=140
	local posX=(G_VisibleSizeWidth-(num-1)*space-num*iconW)/2
	if self.selectIdx==nil then
		self.selectIdx=1
	end
	self.planeVo=self.planeList[self.selectIdx]
	local openCfg=planeVoApi:getOpenLevelCfg()
	for i=1,num do
		local lockFlag=planeVoApi:checkPlaneLockByPlaneId(i)
		local iconBg
		function touchHandler()
			if planeVoApi:checkPlaneLockByPlaneId(i)==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane_unlock_str",{openCfg[i]}),30)
				do return end
			end
			if self.selectIdx~=i then
				self.selectIdx=i
				if self.selectSp then
					self.selectSp:setPosition(iconBg:getPositionX()-8,iconBg:getPositionY()-15)
				end
				self.planeVo=self.planeList[self.selectIdx]
				self:initPlaneInfo(true)
				self:refershSkillLayer()
			end
		end
		local picBg="plane_unlockbg.png"
		local pic="plane_lock_icon.png"
		local scale=0.7
		local unlockStr
		if lockFlag then
			picBg="plane_lockbg.png"
			unlockStr=getlocal("plane_unlock_str",{openCfg[i]})
			scale=0.9
		else
			local planeVo=self.planeList[i]
			if planeVo then
				pic=planeVo:getPic()
			end
		end
		iconBg=LuaCCSprite:createWithSpriteFrameName(picBg,touchHandler)
		iconBg:setAnchorPoint(ccp(0,0))
		iconBg:setTouchPriority(-(self.layerNum-1)*20-4)
		-- iconBg:setScale(iconW/iconBg:getContentSize().width)
		iconBg:setPosition(posX+(i-1)*(space+iconW),G_VisibleSizeHeight-260)
		self.bgLayer:addChild(iconBg)
		self.planeTb[i]=iconBg

		local planeSp=CCSprite:createWithSpriteFrameName(pic)
		planeSp:setPosition(getCenterPoint(iconBg))
		planeSp:setScale(scale)
		iconBg:addChild(planeSp)

		if unlockStr then
			local unlockLb=GetTTFLabelWrap(getlocal("plane_unlock_str",{openCfg[i]}),18,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
		    unlockLb:setAnchorPoint(ccp(0.5,0))
			unlockLb:setColor(G_ColorRed)
			unlockLb:setPosition(iconBg:getContentSize().width/2,5)
			iconBg:addChild(unlockLb)
		else
			local planeLvLb = GetTTFLabel(G_LV()..planeVoApi:getPlaneLevel(),20)
			planeLvLb:setAnchorPoint(ccp(1,0))
			planeLvLb:setPosition(iconBg:getContentSize().width-3,3)
			iconBg:addChild(planeLvLb)
			self.planeLvLbTb[i] = planeLvLb
		end

		if i==self.selectIdx then
			local capInSet=CCRect(46,46,2,2)
			local function nilFunc()
			end
			local selectSp=LuaCCScale9Sprite:createWithSpriteFrameName("plane_selectFrame.png",CCRect(24,24,2,2),nilFunc)
			selectSp:setAnchorPoint(ccp(0,0))
			-- selectSp:setContentSize(iconBg:getContentSize())
			selectSp:setPosition(iconBg:getPositionX()-8,iconBg:getPositionY()-15)
			self.bgLayer:addChild(selectSp,2)
			self.selectSp=selectSp
		end
		local battleFlag=planeVoApi:getIsBattleEquip(i)
		if battleFlag==true then
			local pos=getCenterPoint(iconBg)
			local lbBg=CCSprite:createWithSpriteFrameName("plane_unlockbg.png")
			local lb=GetTTFLabel(getlocal("superEquip_battle"),22)
			lbBg:setPosition(pos)
			lbBg:setTag(1001)
			lbBg:setScaleX(iconBg:getContentSize().width/lbBg:getContentSize().width)
			lbBg:setScaleY((lb:getContentSize().height+20)/lbBg:getContentSize().height)
			lbBg:setOpacity(150)
			iconBg:addChild(lbBg,6)
			lb:setColor(G_ColorGreen)
			lb:setPosition(pos)
			lb:setTag(1002)
			iconBg:addChild(lb,7)
		end
	end
	self:initPlaneInfo()
end

function planeEquipedDialog:refreshPlaneList()
	for k,planeBg in pairs(self.planeTb) do
		local battleFlag=planeVoApi:getIsBattleEquip(k)
		local lbBg=tolua.cast(planeBg:getChildByTag(1001),"CCSprite")
		local lb=tolua.cast(planeBg:getChildByTag(1002),"CCLabelTTF")
		if battleFlag==true then
			if lbBg==nil and lb==nil then
				local pos=getCenterPoint(planeBg)
				local lbBg=CCSprite:createWithSpriteFrameName("plane_unlockbg.png")
				local lb=GetTTFLabel(getlocal("superEquip_battle"),22)
				lbBg:setPosition(pos)
				lbBg:setTag(1001)
				lbBg:setScaleX(planeBg:getContentSize().width/lbBg:getContentSize().width)
				lbBg:setScaleY((lb:getContentSize().height+20)/lbBg:getContentSize().height)
				lbBg:setOpacity(150)
				planeBg:addChild(lbBg,6)
				lb:setColor(G_ColorGreen)
				lb:setPosition(pos)
				lb:setTag(1002)
				planeBg:addChild(lb,7)
			end
		else
			if lbBg and lb then
				lbBg:removeFromParentAndCleanup(true)
				lbBg=nil
				lb:removeFromParentAndCleanup(true)
				lb=nil
			end
		end
	end
end

function planeEquipedDialog:initPlaneInfo(refreshFlag)
	if self.planeVo==nil then
		do return end
	end
	local planeVo=self.planeVo
	self.tvWidth=G_VisibleSizeWidth-300
	self.normalHeight=260
	self.tvHeight=self.normalHeight-45
	local cfg=planeVoApi:getPlaneCfgById(planeVo.pid)
	if cfg then
		local strengthV=planeVo:getStrength()
		local strengthStr=getlocal("skill_power",{FormatNumber(strengthV)})
		self.cellHeightTb,self.detailTb=self:getCellHeight(planeVo)
		if self.infoBg==nil then

			CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		    local showContentBg = CCSprite:create("public/player/playerPhoto_titleBg.png")
		    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		    showContentBg:setAnchorPoint(ccp(0.5,1))
		    showContentBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-265))
		    -- showContentBg:setScaleY(1.2)
		    self.bgLayer:addChild(showContentBg)

			local function nilFunc()
			end
			local infoBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(5,5,1,1),nilFunc)
			infoBg:setAnchorPoint(ccp(0.5,1))
			infoBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.normalHeight))
			infoBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,G_VisibleSizeHeight-265))
			infoBg:setOpacity(0)
			self.bgLayer:addChild(infoBg)
			self.infoBg=infoBg

			--飞机名字
		    local nameLb=GetTTFLabelWrap(planeVo:getName(),self.nameFontSize,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		    nameLb:setAnchorPoint(ccp(0,0.5))
			nameLb:setPosition(ccp(70,self.normalHeight-28))
			infoBg:addChild(nameLb)
			self.nameLb=nameLb

			local function touchHandler()
			end
			local planeSp=LuaCCSprite:createWithSpriteFrameName(planeVo:getPic(),touchHandler)
			planeSp:setPosition(planeSp:getContentSize().width/2+40,self.normalHeight/2)
			infoBg:addChild(planeSp)
			self.planeSp=planeSp

			--飞机强度
		    local strengthLb=GetTTFLabelWrap(strengthStr,self.nameFontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
		    strengthLb:setAnchorPoint(ccp(0.5,0))
			strengthLb:setColor(G_ColorYellowPro)
			strengthLb:setPosition(ccp(planeSp:getPositionX()-10,20))
			infoBg:addChild(strengthLb)
			self.strengthLb=strengthLb

			local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("plane_content_bg.png",CCRect(24,24,2,2),function()end)
			tvBg:setContentSize(CCSizeMake(self.tvWidth,self.tvHeight+10))
			tvBg:setAnchorPoint(ccp(0,0))
			tvBg:setPosition(ccp(230,20))
			infoBg:addChild(tvBg,1)

			local function callBack(...)
		        return self:eventHandler(...)
		    end
		    local hd=LuaEventHandler:createHandler(callBack)
		    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvWidth,self.tvHeight),nil)
		    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
		    self.tv:setPosition(ccp(230,20))
		    self.tv:setMaxDisToBottomOrTop(80)
		    infoBg:addChild(self.tv,2)

	    	local function showInfo()
				if G_checkClickEnable()==false then
					do return end
				else
					base.setWaitTime=G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)
				local tabStr={}
				for i=1,8 do
					table.insert(tabStr,getlocal("plane_rule_"..i))
				end
				local titleStr=getlocal("activity_baseLeveling_ruleTitle")
		        local textSize = 25
		        if G_getCurChoseLanguage() =="ru" then
			        textSize = 20 
			    end
		        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,titleStr,tabStr,nil,textSize)
			end
			local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,11,nil,nil)
			infoItem:setScale(0.75)
			local infoBtn=CCMenu:createWithItem(infoItem)
			infoBtn:setPosition(ccp(35,infoBg:getContentSize().height-28))
			-- infoBtn:setPosition(ccp(200,190))

			infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
			local rect=CCSizeMake(100,100)
		    local addTouchBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),showInfo)
		    addTouchBg:setTouchPriority(-(self.layerNum-1)*20-4)
		    addTouchBg:setContentSize(rect)
		    addTouchBg:setOpacity(0)
		    addTouchBg:setPosition(infoBtn:getPosition())
		    infoBg:addChild(addTouchBg)
			infoBg:addChild(infoBtn)
		elseif refreshFlag and refreshFlag==true then
			if self.planeSp and self.nameLb and self.strengthLb and self.tv then
				self.planeSp:initWithSpriteFrameName(planeVo:getPic())
				self.nameLb:setString(planeVo:getName())
				self.strengthLb:setString(strengthStr)
				self.tv:reloadData()
			end
		end
	end
end

function planeEquipedDialog:initSkillLayer()
	self.skillInfoH=340
	local skillBgPosY=G_VisibleSizeHeight-522
	if G_isIphone5()==true or G_isIphoneX()==true then
		self.skillInfoH=516
	end
	local function nilFunc()
	end
	local skillBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(5,5,2,2),nilFunc)
	skillBg:setAnchorPoint(ccp(0.5,1))
	skillBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.skillInfoH))
	skillBg:setPosition(G_VisibleSizeWidth/2,skillBgPosY)
	skillBg:setOpacity(100)
	self.bgLayer:addChild(skillBg)
	self.skillBg=skillBg

	local leftBg = LuaCCScale9Sprite:createWithSpriteFrameName("plane_content_bg.png",CCRect(24,24,2,2),function()end)
	leftBg:setContentSize(CCSizeMake(skillBg:getContentSize().width/3+5,skillBg:getContentSize().height))
	leftBg:setAnchorPoint(ccp(0,0))
	leftBg:setPosition(ccp(0,0))
	skillBg:addChild(leftBg)

	local rightBg = LuaCCScale9Sprite:createWithSpriteFrameName("plane_content_bg.png",CCRect(24,24,2,2),function()end)
	rightBg:setContentSize(CCSizeMake(skillBg:getContentSize().width*2/3-10,skillBg:getContentSize().height))
	rightBg:setAnchorPoint(ccp(1,0))
	rightBg:setPosition(ccp(skillBg:getContentSize().width,0))
	skillBg:addChild(rightBg)

	local function getTitle(titleStr,px,py,parent)
		local  skillTitleBg=CCSprite:createWithSpriteFrameName("BlackAlphaBg.png")
		skillTitleBg:setAnchorPoint(ccp(0.5,1))
		skillTitleBg:setPosition(px,py)
		skillTitleBg:setOpacity(0)
		parent:addChild(skillTitleBg)

		local nameLb=GetTTFLabel(titleStr,self.nameFontSize)
		nameLb:setAnchorPoint(ccp(0.5,0.5))
		nameLb:setPosition(skillTitleBg:getContentSize().width/2,skillTitleBg:getContentSize().height/2)
		nameLb:setColor(G_subTitleColor)
		skillTitleBg:addChild(nameLb)
	end
	getTitle(getlocal("plane_skill_active"),leftBg:getContentSize().width/2,leftBg:getContentSize().height,leftBg)
	getTitle(getlocal("plane_skill_passive"),rightBg:getContentSize().width/2,rightBg:getContentSize().height,rightBg)

	self.aSlotSpTb={}
	self.pSlotSpTb={}
	if self.planeVo==nil then
		do return end
	end
	--初始化主动技能槽
 	local function clickSkillSlot()
		local battleFlag=planeVoApi:getIsBattleEquip(self.planeVo.idx)
		if battleFlag==true then
        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane_battling"),30)
			do return end
		end
		planeVoApi:showSelectDialog(self.planeVo,1,true,self.layerNum+1)
		-- if otherGuideMgr.isGuiding and otherGuideMgr.curStep==37 then
	 --        otherGuideMgr:toNextStep()
	 --    end
	end
	local slotSp=self:getSkillSlot(skillBg,100,skillBg:getContentSize().height/2+10,clickSkillSlot,true,1)
	slotSp:setScale(1)
	self.aSlotSpTb[1]=slotSp
	self:refreshSkillSlot(1,true)
	--初始化被动技能槽
	local firstX=G_VisibleSizeWidth/2-20
	-- local posTb = G_getIconSequencePosx(2,135,skillBg:getContentSize().width/2,4)
    local py=skillBg:getContentSize().height-80
	local addH=0
	if G_isIphone5()==true or G_isIphoneX()==true then
		addH=-40
	end
    for i=1,4 do
    	local px=firstX
    	if i%2==0 then
    		px=firstX+180
		elseif i>1 and i%2==1 then
			if G_isIphone5()==true or G_isIphoneX()==true then
				py=py-220
    		else
	    		py=py-145
	    	end
    	end
    	local function clickSkillSlot()
			local battleFlag=planeVoApi:getIsBattleEquip(self.planeVo.idx)
			if battleFlag==true then
            	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane_battling"),30)
				do return end
			end
			planeVoApi:showSelectDialog(self.planeVo,i,false,self.layerNum+1)
    	end
    	local slotSp=self:getSkillSlot(skillBg,px,py+addH,clickSkillSlot,false,i+1)
    	self.pSlotSpTb[i]=slotSp
		self:refreshSkillSlot(i,false)
	end
end

function planeEquipedDialog:refershSkillLayer()
	for slotIdx,v in pairs(self.aSlotSpTb) do
		self:refreshSkillSlot(slotIdx,true)
	end
	for slotIdx,v in pairs(self.pSlotSpTb) do
		self:refreshSkillSlot(slotIdx,false)
	end
end

function planeEquipedDialog:refreshSkillSlot(slotIdx,activeFlag)
	if self.aSlotSpTb and self.pSlotSpTb and slotIdx and self.skillBg then
		if self.planeVo==nil then
			do return end
		end
		local tag=1000
		if activeFlag and activeFlag==true then
			tag=2000
		end
		tag=tag+slotIdx
		local targetSp
		if activeFlag and activeFlag==true then --主动技能刷新
			targetSp=self.aSlotSpTb[slotIdx]
		else --被动技能刷新
			targetSp=self.pSlotSpTb[slotIdx]
		end
		local equipFlag,sid=self.planeVo:isSkillSlotEquiped(slotIdx,activeFlag)
		if targetSp then
			if activeFlag==true then
				self:refreshSkillSlotUnlock(targetSp,slotIdx)
			else
				self:refreshSkillSlotUnlock(targetSp,slotIdx+1)
			end

			local skillIcon=self.skillBg:getChildByTag(tag)
			local nameLb=self.skillBg:getChildByTag(tag*10)
			local strongLb=self.skillBg:getChildByTag(tag*100)
        	if skillIcon then
        		skillIcon:removeFromParentAndCleanup(true)
        		skillIcon=nil
        		nameLb:removeFromParentAndCleanup(true)
        		nameLb=nil
        		strongLb:removeFromParentAndCleanup(true)
        		strongLb=nil
        	end
			if equipFlag==true then
				-- if activeFlag and activeFlag==true and otherGuideMgr.curStep<37 then --如果主动技能已经装配了则结束教学
				-- 	planeVoApi:endPlaneGuide()
				-- end
				targetSp:setVisible(false)
  				local function showInfo()
					if G_checkClickEnable()==false then
						do return end
					else
						base.setWaitTime=G_getCurDeviceMillTime()
					end
		            PlayEffect(audioCfg.mouseClick)
  					local function realShow()
  						local battleFlag=planeVoApi:getIsBattleEquip(self.planeVo.idx)
  						if battleFlag==true then
			                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane_battling"),30)
  							do return end
  						end
						planeVoApi:showInfoSmallDialog(sid,self.layerNum+1,true,self.planeVo,slotIdx,activeFlag)
  					end
  					if skillIcon then
  						local scale=skillIcon:getScale()-0.1
  						G_touchedItem(skillIcon,realShow,scale)
  					end
		        end
				skillIcon=planeVoApi:getSkillIcon(sid,self.iconSize,showInfo)
				if activeFlag and activeFlag==true then
					skillIcon:setScale(1)
				end
				skillIcon:setTouchPriority(-(self.layerNum-1)*20-5)
	            skillIcon:setPosition(targetSp:getPosition())
	            skillIcon:setTag(tag)
	            self.skillBg:addChild(skillIcon,5)
				
				local scale=skillIcon:getScale()
				-- 装备名称
				local scfg,gcfg=planeVoApi:getSkillCfgById(sid)
				local nameStr=planeVoApi:getSkillInfoById(sid,true)
				nameLb=GetTTFLabelWrap(nameStr,self.nameFontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
				nameLb:setAnchorPoint(ccp(0.5,1))
				-- nameLb:setPosition(ccp(skillIcon:getContentSize().width/2,-3))
				-- skillIcon:addChild(nameLb,2)
				nameLb:setPosition(ccp(skillIcon:getPositionX(),skillIcon:getPositionY()-skillIcon:getContentSize().height*scale/2-3))
				nameLb:setScale(scale)
				nameLb:setTag(tag*10)
				self.skillBg:addChild(nameLb)
				local color=planeVoApi:getColorByQuality(gcfg.color)
				nameLb:setColor(color)

				-- 装备强度
				local strong=gcfg.skillStrength or 0
				strongLb=GetTTFLabelWrap(getlocal("skill_power",{strong}),self.nameFontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
				strongLb:setAnchorPoint(ccp(0.5,1))
				-- strongLb:setPosition(ccp(skillIcon:getContentSize().width/2,nameLb:getPositionY()-nameLb:getContentSize().height))
				-- skillIcon:addChild(strongLb)
				strongLb:setScale(scale)
				strongLb:setTag(tag*100)
				strongLb:setPosition(nameLb:getPositionX(),nameLb:getPositionY()-nameLb:getContentSize().height*scale)
				self.skillBg:addChild(strongLb)

				local betterFlag=planeVoApi:hasBetterEquip(self.planeVo.pid,sid,activeFlag)
				-- print("betterFlag-------->",betterFlag)
				if betterFlag==true then
					local function nilFunc()
					end
				    local tipSp=LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",CCRect(17,17,1,1),nilFunc)
		           	tipSp:setAnchorPoint(CCPointMake(0,0.5))
		           	tipSp:setScale(0.6)
		           	tipSp:setPosition(skillIcon:getContentSize().width/2+10,skillIcon:getContentSize().height-20)
		           	skillIcon:addChild(tipSp)
				end
			else
				targetSp:setVisible(true)
			end
		end
	end
end

-- slotIdx: 1=主动技能槽 2、3、4、5=被动技能槽
function planeEquipedDialog:getSkillSlot(target,px,py,callBack,activeFlag,slotIdx)
	if target==nil then
		return nil
	end
	local function clickHandler()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local slotUnlock,needLv = planeVoApi:checkSkillSlotUnlock(self.planeVo.pid,slotIdx)
        if slotUnlock==false then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane_skill_slot_lock",{needLv}),30)
        	do return end
        end
        if callBack then
        	callBack()
        end
	end
    local px=px or 0
    local py=py or 0
    local pic="passiveSelect.png"
    if activeFlag and activeFlag==true then
    	pic="activeSelect.png"
    end
	local slotSp=LuaCCSprite:createWithSpriteFrameName(pic,clickHandler)
	slotSp:setTouchPriority(-(self.layerNum-1)*20-2)
    slotSp:setPosition(ccp(px,py))
    target:addChild(slotSp,1)
    slotSp:setScale(self.iconSize/slotSp:getContentSize().width)

    self:refreshSkillSlotUnlock(slotSp,slotIdx)

    return slotSp
end

function planeEquipedDialog:getCellHeight(planeVo)
	local cellHeight1=0
	local cellHeight2=0
	local cfg=planeVoApi:getPlaneCfgById(planeVo.pid)
	if cfg==nil then
		return 0
	end
	local subWidth = 0
	if G_getCurChoseLanguage() =="ar" then
		subWidth = -20
	end
	local peculiarittyStr=getlocal("peculiarity",{planeVoApi:getPlanePeculiarityById(planeVo.pid)})
	local peculiarityLb=GetTTFLabelWrap(peculiarittyStr,self.desFontSize,CCSizeMake(self.tvWidth+subWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	cellHeight1=cellHeight1+peculiarityLb:getContentSize().height+15

	local descStr=planeVo:getDesc()
	local descLb=GetTTFLabelWrap(descStr,self.desFontSize,CCSizeMake(self.tvWidth+subWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	cellHeight1=cellHeight1+descLb:getContentSize().height+20
	local addStr=getlocal("add_attribute",{planeVoApi:getPlaneAddStr(planeVo.pid)})
	local addLb=GetTTFLabelWrap(addStr,self.desFontSize,CCSizeMake(self.tvWidth+subWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	cellHeight2=cellHeight2+addLb:getContentSize().height+20

	local addPointNum = planeVoApi:getAddEnergyPointLimit(planeVo.pid)
    local totalEneryNum = cfg.energy + addPointNum
	local energyStr=getlocal("energy_uplimit",{totalEneryNum})
	local energyLb=GetTTFLabelWrap(energyStr,self.desFontSize,CCSizeMake(self.tvWidth+subWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	cellHeight2=cellHeight2+energyLb:getContentSize().height+10

	local skillNumStr=getlocal("carry_skill_uplimit",{cfg.skillSlot})
	local skillNumLb=GetTTFLabelWrap(skillNumStr,self.desFontSize,CCSizeMake(self.tvWidth+subWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	cellHeight2=cellHeight2+skillNumLb:getContentSize().height+20

	local cellHeightTb={cellHeight1+10,cellHeight2+10}
	local detailTb={{peculiarittyStr,descStr},{addStr,energyStr,skillNumStr}}
	return cellHeightTb,detailTb
end
--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function planeEquipedDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
    	return 2
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(self.tvWidth,self.cellHeightTb[idx+1])
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellHeight=self.cellHeightTb[idx+1]
        local details=self.detailTb[idx+1]
		local posY=cellHeight-15
		local subWidth = 0
		if G_getCurChoseLanguage() =="ar" then
			subWidth = -20
		end
        if details then
        	for k,str in pairs(details) do
        		local strLb=GetTTFLabelWrap(str,self.desFontSize,CCSizeMake(self.tvWidth+subWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        		strLb:setAnchorPoint(ccp(0,1))
        		strLb:setPosition(10,posY)
        		cell:addChild(strLb)
        		if idx==0 and k==2 then
        			strLb:setColor(ccc3(101,227,254))
        		end
        		if idx==1 and k==2 then
        			local energyLb2=GetTTFLabel(str,self.desFontSize)
				    local realW=energyLb2:getContentSize().width
				    if realW>strLb:getContentSize().width then
				        realW=strLb:getContentSize().width
				    end
        			local energyIcon=CCSprite:createWithSpriteFrameName("planeEnergy.png")
				    energyIcon:setAnchorPoint(ccp(0,0.5))
				    energyIcon:setPosition(realW+5+subWidth*6,strLb:getContentSize().height/2)
				    strLb:addChild(energyIcon)
        		end
        		posY=posY-strLb:getContentSize().height
        		posY=posY-10
        	end
        end
        if idx==0 then
        	local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png",CCRect(9,0,2,2),function()end)
        	lineSp:setContentSize(CCSizeMake(self.tvWidth-40,lineSp:getContentSize().height))
        	lineSp:setAnchorPoint(ccp(0.5,0.5))
        	lineSp:setPosition(self.tvWidth/2,0)
        	cell:addChild(lineSp)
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

function planeEquipedDialog:refresh(idx)
end

function planeEquipedDialog:refreshSkillSlotUnlock(slotSp,slotIdx)
	if self.planeVo==nil then
		do return end
	end 
	if planeVoApi:checkSkillSlotUnlock(self.planeVo.pid,slotIdx)==true then
	    if slotSp:getChildByTag(1012)==nil then
		    self:createAddSp(slotSp)
		end
		if slotSp:getChildByTag(1011)~=nil then
			slotSp:getChildByTag(1011):removeFromParentAndCleanup(true)
		end
	else
		if slotSp:getChildByTag(1011)==nil then
			local lockSp = CCSprite:createWithSpriteFrameName("ad_build_lock.png")
			lockSp:setPosition(slotSp:getContentSize().width/2,slotSp:getContentSize().height/2)
		    lockSp:setTag(1011)
		    slotSp:addChild(lockSp)
		end
		if slotSp:getChildByTag(1012)~=nil then
			slotSp:getChildByTag(1012):removeFromParentAndCleanup(true)
		end
	end
end

function planeEquipedDialog:createAddSp(parentSp)
	-- 加号
    local addSp=CCSprite:createWithSpriteFrameName("skillPlus.png")
    addSp:setPosition(parentSp:getContentSize().width/2,parentSp:getContentSize().height/2)
    addSp:setTag(1012)
    parentSp:addChild(addSp)
    -- 忽隐忽现
    local fade1=CCFadeTo:create(0.8,55)
    local fade2=CCFadeTo:create(0.8,255)
    local seq=CCSequence:createWithTwoActions(fade1,fade2)
    local repeatEver=CCRepeatForever:create(seq)
    addSp:runAction(repeatEver)
end

function planeEquipedDialog:tick()
	if self.planeVo and self.aSlotSpTb and self.pSlotSpTb then
		for slotIdx=1,5 do
			local slotBgSp = nil 
			if slotIdx==1 then
				slotBgSp = self.aSlotSpTb[slotIdx]
			else
				slotBgSp = self.pSlotSpTb[slotIdx-1]
			end
			if slotBgSp then
				self:refreshSkillSlotUnlock(slotBgSp,slotIdx)
			end
		end
	end
	if self.planeLvLbTb then
		for k,v in pairs(self.planeLvLbTb) do
			v:setString(G_LV()..planeVoApi:getPlaneLevel())
		end
	end
end

function planeEquipedDialog:fastTick()
	
end

function planeEquipedDialog:refreshTv()
	if self.tv then
		self.cellHeightTb,self.detailTb=self:getCellHeight(self.planeVo)
		self.tv:reloadData()
	end
end

function planeEquipedDialog:dispose()
	eventDispatcher:removeEventListener("plane.skill.refresh",self.refreshListener)
	eventDispatcher:removeEventListener("plane.expedition.refresh",self.expeditionListener)
	self.refreshListener=nil
	self.planeLvLbTb = nil
end