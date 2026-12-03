--技能升级详情的面板
playerSkillDetailDialog=smallDialog:new()

function playerSkillDetailDialog:new(data)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.data=data
	nc.targetLv=nil

	nc.dialogWidth = 540
    nc.dialogHeight = 0

    nc.skillDetailH = 250 --技能基础信息的高度
    nc.arrowSpace = 40 --两级之间箭头的高度
    nc.downH = 0 --最底部升级花费高度
    G_ap("public/allianceDomain/allianceDomainImage2")

	return nc
end

function playerSkillDetailDialog:init(layerNum)
	self.canUpgrade=skillVoApi:checkCanUpgrade(self.data.id)
    self.layerNum=layerNum
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(266,60,2,1),function()end)
    self:resetDialogHeight()
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self.dialogLayer:setBSwallowsTouches(true)

    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-5)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width-12,self.dialogHeight-closeBtnItem:getContentSize().height-10))
    dialogBg:addChild(self.closeBtn)

    self.titleLb=GetTTFLabel(getlocal("heroSkillUpdate"),22)
    self.titleLb:setAnchorPoint(ccp(0.5,0.5))
    self.titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(self.titleLb)


    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
        
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

	self:initUp()
	if(self.canUpgrade~=3)then
		self:initCenter()
		self:initDown()
	end
end

--重新计算面板高度
function playerSkillDetailDialog:resetDialogHeight()
	self.dialogHeight = 46 + self.skillDetailH + 10--上部分技能当前信息高度
	if(self.canUpgrade~=3)then
		if(self.canUpgrade==0)then--可升级
			local upLv,upProp=skillVoApi:getSkillUpLv(self.data.id)
			local propTb=FormatItem({p=upProp})
			--40升级消耗标题文字高度，升级所需道具所占空间70，120 是按钮的高度
			self.downH = 40 + math.ceil(SizeOfTable(propTb)/2) * 70 + 120
			if(upLv>1)then--可选择升级数 60 是选择条所占高度
			    self.downH = self.downH + 60 + 18
			end
		else--不可升级，tv滚动显示条件
			local tvShowH = self:initTvContent(200)
	        self.downH = tvShowH + 20
        end
        self.dialogHeight = self.dialogHeight + self.arrowSpace + self.skillDetailH + 10 + self.downH
    else--已满级
       self.dialogHeight = self.dialogHeight + 100--10是最下边预留的高度
	end
end

-- function playerSkillDetailDialog:initUp()
-- 	G_addSp(self.bgLayer, ccp(self.dialogWidth*0.5, self.dialogHeight-50), "newUI_bkg10.png", {anchorCcp=ccp(0.5,1), childNum=0})

-- end

function playerSkillDetailDialog:initUp()
	local upBgSize=CCSizeMake(self.dialogWidth - 20,self.skillDetailH)
	-- local upBg=LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),function () end)
	-- upBg:setTag(101)
	-- upBg:setContentSize(upBgSize)
	-- upBg:setAnchorPoint(ccp(0.5,1))
	-- upBg:setPosition(self.dialogWidth/2,self.dialogHeight - 46 - 10)
	-- self.bgLayer:addChild(upBg)
	-- local curBg=CCSprite:createWithSpriteFrameName("aD_bgLight.png")
	-- curBg:setPosition(upBgSize.width/2,upBgSize.height - 25)
	-- upBg:addChild(curBg)
	-- local curLb=GetTTFLabel(getlocal("current_attribute"),G_subTitleSize)
	-- curLb:setColor(G_textColor)
	-- curLb:setPosition(curBg:getPosition())
	-- upBg:addChild(curLb)

	local upBg=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight - 46 - 10), "newUI_bkg9.png", CCRect(14,14,1,1), upBgSize, {anchorCcp=ccp(0.5,1), childNum=1, tag=101} )
    local sp2=G_addSp(upBg, ccp(G_getW(upBg)*0.5,G_getH(upBg)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(sp2, G_getC(sp2), getlocal("current_attribute"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

	local skillIcon=skillVoApi:getSkillIconById(self.data.id)
	skillIcon:setPosition(80,upBgSize.height - 100)
	upBg:addChild(skillIcon)
	local nameStr=getlocal(skillVoApi:getSkillNameById(self.data.id))
	if(self.data.level>0)then
		nameStr=nameStr.." "..getlocal("fightLevel",{self.data.level})
	end
	local nameLb=GetTTFLabel(nameStr,G_textSize)
	nameLb:setAnchorPoint(ccp(0,0.5))
	nameLb:setPosition(140,upBgSize.height - 65)
	upBg:addChild(nameLb)
	if(self.data.cfg.needTankType and self.data.cfg.needTankNum)then
		local tankStr
		if(self.data.cfg.needTankType==1)then
			tankStr=getlocal("tanke")
		elseif(self.data.cfg.needTankType==2)then
			tankStr=getlocal("jianjiche")
		elseif(self.data.cfg.needTankType==4)then
			tankStr=getlocal("zixinghuopao")
		else
			tankStr=getlocal("huojianche")
		end
		local conditionLb=GetTTFLabelWrap(getlocal("nbSkill_effectiveCondition",{self.data.cfg.needTankNum,tankStr}),G_getLS(20,16),CCSizeMake(upBgSize.width - 155,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		-- conditionLb:setColor(G_weakWarningColor)
		conditionLb:setAnchorPoint(ccp(0,1))
		conditionLb:setPosition(140,upBgSize.height - 90)
		upBg:addChild(conditionLb)
	end
	local descLb
	if(self.data.level>0)then
		local addValue1,addValue2=skillVoApi:getSkillAddPerStrById(self.data.id)
		if(addValue1)then
			addValue1=string.gsub(addValue1,"%%","%%%%")
		end
		if(addValue2)then
			addValue2=string.gsub(addValue2,"%%","%%%%")
		end
		descLb=GetTTFLabelWrap(getlocal(self.data.cfg.description1,{addValue1,addValue2}),G_getLS(20,16),CCSizeMake(upBgSize.width - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	else
		descLb=GetTTFLabelWrap(getlocal("nbSkill_skillNotGet"),G_getLS(20,16),CCSizeMake(upBgSize.width - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	end
	descLb:setAnchorPoint(ccp(0,1))
	descLb:setPosition(20,upBgSize.height - 165)
	if G_isLongLanguage()=="thai" then
		descLb:setPosition(20,upBgSize.height - 200)
	end
	upBg:addChild(descLb)
	if(self.canUpgrade==3)then
		local maxLb=GetTTFLabel(getlocal("alliance_lvmax"),24)
		maxLb:setColor(G_weakWarningColor)
		maxLb:setPosition(self.dialogWidth/2,50)
		self.bgLayer:addChild(maxLb)
	end
end

function playerSkillDetailDialog:initCenter()
	local downBgSize=CCSizeMake(self.dialogWidth - 20,self.skillDetailH)

	local downBg=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight - 46 - 10 - self.skillDetailH - self.arrowSpace), "newUI_bkg9.png", CCRect(14,14,1,1), downBgSize, {anchorCcp=ccp(0.5,1), childNum=1, tag=102} )
    local sp2=G_addSp(downBg, ccp(G_getW(downBg)*0.5,G_getH(downBg)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(sp2, G_getC(sp2), getlocal("nbSkill_upgradeEffectStr"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

	-- local downBg=LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),function () end)
	-- downBg:setTag(102)
	-- downBg:setContentSize(downBgSize)
	-- downBg:setAnchorPoint(ccp(0.5,1))
	-- downBg:setPosition(self.dialogWidth/2,self.dialogHeight - 46 - 10 - self.skillDetailH - self.arrowSpace)
	-- self.bgLayer:addChild(downBg)

	local arrowSp = CCSprite:createWithSpriteFrameName("nbSkillUpgradeArrow.png")
	arrowSp:setAnchorPoint(ccp(0.5,0.5))
	arrowSp:setPosition(self.dialogWidth/2,downBgSize.height + self.arrowSpace/2)
	downBg:addChild(arrowSp)

	-- local nextBg=CCSprite:createWithSpriteFrameName("aD_bgLight.png")
	-- nextBg:setPosition(downBgSize.width/2,downBgSize.height - 25)
	-- downBg:addChild(nextBg)

	-- local nextLb=GetTTFLabel(getlocal("nbSkill_upgradeEffectStr"),G_subTitleSize)
	-- nextLb:setColor(G_textColor)
	-- nextLb:setPosition(nextBg:getPosition())
	-- downBg:addChild(nextLb)

	local skillIcon=skillVoApi:getSkillIconById(self.data.id)
	skillIcon:setPosition(80,downBgSize.height - 100)
	downBg:addChild(skillIcon)

	self.nextNameLb=GetTTFLabel(getlocal(skillVoApi:getSkillNameById(self.data.id)).." "..getlocal("fightLevel",{self.data.level + 1}),G_textSize)
	self.nextNameLb:setAnchorPoint(ccp(0,0.5))
	self.nextNameLb:setPosition(140,downBgSize.height - 65)
	downBg:addChild(self.nextNameLb)

	if(self.data.cfg.needTankType and self.data.cfg.needTankNum)then
		local tankStr
		if(self.data.cfg.needTankType==1)then
			tankStr=getlocal("tanke")
		elseif(self.data.cfg.needTankType==2)then
			tankStr=getlocal("jianjiche")
		elseif(self.data.cfg.needTankType==4)then
			tankStr=getlocal("zixinghuopao")
		else
			tankStr=getlocal("huojianche")
		end
		local conditionLb=GetTTFLabelWrap(getlocal("nbSkill_effectiveCondition",{self.data.cfg.needTankNum,tankStr}),G_getLS(20,16),CCSizeMake(downBgSize.width - 155,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		-- conditionLb:setColor(G_weakWarningColor)
		conditionLb:setAnchorPoint(ccp(0,1))
		conditionLb:setPosition(140,downBgSize.height - 90)
		downBg:addChild(conditionLb)
	end
	local addValue1,addValue2=skillVoApi:getSkillAddPerStrById(self.data.id,self.data.level + 1)
	if(addValue1)then
		addValue1=string.gsub(addValue1,"%%","%%%%")
	end
	if(addValue2)then
		addValue2=string.gsub(addValue2,"%%","%%%%")
	end
	self.nextDescLb=GetTTFLabelWrap(getlocal(self.data.cfg.description1,{addValue1,addValue2}),G_getLS(20,16),CCSizeMake(downBgSize.width - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	self.nextDescLb:setAnchorPoint(ccp(0,1))
	self.nextDescLb:setPosition(20,downBgSize.height - 165)
	downBg:addChild(self.nextDescLb)

	if G_isLongLanguage()=="thai" then
		self.nextDescLb:setPosition(20,downBgSize.height - 200)
	end
end

function playerSkillDetailDialog:initDown()
	local downBgSize=CCSizeMake(self.dialogWidth - 4,self.downH)
	local downBg=LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),function () end)
	downBg:setTag(103)
	downBg:setContentSize(downBgSize)
	downBg:setAnchorPoint(ccp(0.5,0))
	downBg:setPosition(self.dialogWidth/2,0)
	self.bgLayer:addChild(downBg)
	downBg:setOpacity(0)

	local posY=self.downH

	if(self.canUpgrade==0)then
		local costLb=GetTTFLabel(getlocal("heroUpgradeCost"),G_textSize)
		costLb:setAnchorPoint(ccp(0,1))
		costLb:setPosition(ccp(30,posY))
		downBg:addChild(costLb)
		posY=posY - 40

		local upLv,upProp=skillVoApi:getSkillUpLv(self.data.id)
		local propTb=FormatItem({p=upProp})
		local costLbTb={}
		for k,v in pairs(propTb) do
			local propIcon=G_getItemIcon(v,60,false)
			propIcon:setAnchorPoint(ccp(0,0.5))
			propIcon:setPosition(30 + 250*(k - 1),posY - 35)--空间70
			downBg:addChild(propIcon)
			
			local propName=GetTTFLabelWrap(v.name,20,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			propName:setAnchorPoint(ccp(0,0.5))
			propName:setPosition(propIcon:getPositionX() + 65,propIcon:getPositionY() + 15)
			downBg:addChild(propName)

            --拥有
            local ownNum = bagVoApi:getItemNumId(v.id)
			local ownLb=GetTTFLabel(FormatNumber(ownNum),20)
			ownLb:setAnchorPoint(ccp(0,0.5))
			ownLb:setPosition(propName:getPositionX(),propIcon:getPositionY()-15)
			downBg:addChild(ownLb)
			if ownNum < v.num then
				ownLb:setColor(G_notOwnedColor)
			else
				ownLb:setColor(G_ownedColor)
			end

			--需要
			local needLb=GetTTFLabel("/"..FormatNumber(v.num),20)
			needLb:setAnchorPoint(ccp(0,0.5))
			needLb:setPosition(ownLb:getPositionX() + ownLb:getContentSize().width,ownLb:getPositionY())
			downBg:addChild(needLb)

			costLbTb[tonumber(v.id)]={ownLb,needLb}
		end
		if(upLv>1)then
			local upLvBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_numBkg.png",CCRect(20, 20, 1, 1),function ( ... )end)
			upLvBg:setContentSize(CCSizeMake(80,60))
			upLvBg:setPosition(50,150)
			downBg:addChild(upLvBg)
			local upLvLb=GetTTFLabel(upLv,20)
			upLvLb:setPosition(upLvBg:getPosition())
			downBg:addChild(upLvLb)
			local function sliderTouch(handler,object)
				local count = math.floor(object:getValue())
				upLvLb:setString(count)
				self.targetLv=count + self.data.level
				local propTb={}
				for i=1,count do
					local lvRequireTb=skillVoApi:getPropRequireByIdAndLv(self.data.id,self.data.level + i)
					for pid,pNum in pairs(lvRequireTb) do
						if(propTb[pid]==nil)then
							propTb[pid]=pNum
						else
							propTb[pid]=propTb[pid] + pNum
						end
					end
				end
				for pid,pNum in pairs(propTb) do
					local pNumID=tonumber(RemoveFirstChar(pid))
					if(costLbTb[pNumID])then
						local ownNum = bagVoApi:getItemNumId(pNumID)
						local ownLb = costLbTb[pNumID][1]
						local needLb = costLbTb[pNumID][2]
						ownLb:setString(FormatNumber(ownNum))
						if ownNum < pNum then
							ownLb:setColor(G_notOwnedColor)
						else
							ownLb:setColor(G_ownedColor)
						end
						needLb:setString("/"..FormatNumber(pNum))
						needLb:setPosition(ownLb:getPositionX() + ownLb:getContentSize().width,ownLb:getPositionY())
					end
				end
				if(self.nextNameLb)then
					self.nextNameLb:setString(getlocal(skillVoApi:getSkillNameById(self.data.id)).." "..getlocal("fightLevel",{self.targetLv}))
				end
				if(self.nextDescLb)then
					local addValue1,addValue2=skillVoApi:getSkillAddPerStrById(self.data.id,self.targetLv)
					if(addValue1)then
						addValue1=string.gsub(addValue1,"%%","%%%%")
					end
					if(addValue2)then
						addValue2=string.gsub(addValue2,"%%","%%%%")
					end
					self.nextDescLb:setString(getlocal(self.data.cfg.description1,{addValue1,addValue2}))
				end
			end
			local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg.png");
		    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro.png");
		    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png");
			local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
			slider:setTouchPriority(-(self.layerNum-1)*20-2)
			slider:setIsSallow(true)
			slider:setMinimumValue(1)
			slider:setMaximumValue(upLv)
			slider:setValue(upLv)
			slider:setPosition(ccp(305,150))
			slider:setTag(99)
			downBg:addChild(slider)
			local function touchAdd()
				slider:setValue(slider:getValue()+1)
			end  
			local function touchMinus()
				if slider:getValue()-1>0 then
					slider:setValue(slider:getValue()-1)
				end
			end  
			local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
			addSp:setTouchPriority(-(self.layerNum-1)*20-3)  
			addSp:setPosition(ccp(self.dialogWidth - 30,150))
			downBg:addChild(addSp)
			local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
			minusSp:setTouchPriority(-(self.layerNum-1)*20-3)
			minusSp:setPosition(ccp(120,150))
			downBg:addChild(minusSp)
		else
			self.targetLv=self.data.level + 1
		end
		local function onUpgrade()
			if(self.targetLv)then
				local function callback()
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("skillLevelUp",{getlocal(skillVoApi:getSkillNameById(self.data.id)),self.data.level}),28)
					self:refresh()
					eventDispatcher:dispatchEvent("player.skill.change")
				end
				skillVoApi:upgrade(self.data.id,self.targetLv,callback)
			end
		end
		local upgradeItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onUpgrade,nil,getlocal("upgradeBuild"),22)
		local upgradeBtn=CCMenu:createWithItem(upgradeItem)
		upgradeBtn:setTouchPriority(-(self.layerNum-1)*20-5)
		upgradeBtn:setPosition(self.dialogWidth/2,60)
		downBg:addChild(upgradeBtn)
	else
		local tvHeight=posY - 20
		local function callback(...)
			return self:eventHandler(...)
		end
		local hd=LuaEventHandler:createHandler(callback)
		local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth,tvHeight),nil)
		tv:setTableViewTouchPriority(-(self.layerNum-1)*20 - 2)
		tv:setPosition(ccp(0,20))
		tv:setMaxDisToBottomOrTop(20)
		downBg:addChild(tv)
		-- tv:recoverToRecordPoint(ccp(0,tvHeight - self.tvHeight))
	end
end

function playerSkillDetailDialog:initTvContent(maxHeight)
	local height=0
	local btnFsiz=22
	if G_isLongLanguage()==true then
	    btnFsiz=18
	end
	self.tvSpTb={}
	local needTitle=GetTTFLabelWrap(getlocal("nbSkill_needSkillLv"),G_getLS(20,16),CCSizeMake(self.dialogWidth - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	-- needTitle:setColor(G_weakWarningColor)
	needTitle:setAnchorPoint(ccp(0,1))
	needTitle:setPosition(20,maxHeight)
	table.insert(self.tvSpTb,needTitle)
	height=height + needTitle:getContentSize().height + 5

	local lvNeed=skillVoApi:getLvRequireByIdAndLv(self.data.id)
	local addValue = strategyCenterVoApi:getAttributeValue(13)
	local playerLv = playerVoApi:getPlayerLevel()
	if addValue and addValue > 0 and self.data.cfg.nblv == 1 and playerVoApi:getPlayerLevel() == playerVoApi:getMaxLvByKey("roleMaxLevel") then
		playerLv = playerLv + addValue
	end
	if(playerLv<lvNeed)then
		local lvNeedLb=GetTTFLabel(getlocal("playerLevel")..": "..getlocal("fightLevel",{lvNeed}),G_getLS(20,16))
		lvNeedLb:setColor(G_ColorRed)
		lvNeedLb:setAnchorPoint(ccp(0,0.5))
		lvNeedLb:setPosition(30,maxHeight - height - 30)
		table.insert(self.tvSpTb,lvNeedLb)

		local sp=CCSprite:createWithSpriteFrameName("aD_iconFault.png")
		sp:setPosition(self.dialogWidth/2 + 100,maxHeight - height - 30)
		-- table.insert(self.tvSpTb,sp)
		height=height + 60
	end
	local needSkillID=self.data.cfg.needSkillID
	if(needSkillID)then
		local flag=true
		for sid,paramTb in pairs(needSkillID) do
			local preSkill=skillVoApi:getAllSkills()[sid]
			local needLv=(self.data.level + 1)*paramTb[1] + paramTb[2]
			if(preSkill.level<needLv)then
				flag=false
				break
			end
		end
		if(flag==false)then
			local needSkillID=self.data.cfg.needSkillID
			local preSkillTb={}
			for sid,paramTb in pairs(needSkillID) do
				local preSkill=skillVoApi:getAllSkills()[sid]
				local needLv=(self.data.level + 1)*paramTb[1] + paramTb[2]
				table.insert(preSkillTb,{preSkill,needLv})
			end
			local function sortFunc(a,b)
				return a[1].cfg.sid<b[1].cfg.sid
			end
			table.sort(preSkillTb,sortFunc)
			for k,v in pairs(preSkillTb) do
				local tmpY=maxHeight - height - (k - 1)*70 - 35
				local icon=skillVoApi:getSkillIconById(v[1].id)
				icon:setScale(60/icon:getContentSize().width)
				icon:setAnchorPoint(ccp(0,0.5))
				icon:setPosition(30,tmpY)
				table.insert(self.tvSpTb,icon)
				local nameLb=GetTTFLabelWrap(getlocal(skillVoApi:getSkillNameById(v[1].id)).." "..getlocal("fightLevel",{v[2]}),G_getLS(20,16),CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
				nameLb:setAnchorPoint(ccp(0,0.5))
				nameLb:setPosition(icon:getPositionX() + 65,tmpY)
				table.insert(self.tvSpTb,nameLb)
				local sp,showGoto
				if(v[1].level>=v[2])then
					nameLb:setColor(G_ColorGreen)
					sp=CCSprite:createWithSpriteFrameName("aD_iconCheck.png")
					showGoto=false
				else
					nameLb:setColor(G_ColorRed)
					sp=CCSprite:createWithSpriteFrameName("aD_iconFault.png")
					showGoto=true
				end
				sp:setPosition(self.dialogWidth/2 + 100,tmpY)
				-- table.insert(self.tvSpTb,sp)
				if(showGoto)then
					local function onGoto()
						local saveLayerNum = self.layerNum
						self:close()
						local td=playerSkillDetailDialog:new(v[1])
						td:init(saveLayerNum)
					end
					local gotoItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onGoto,nil,getlocal("activity_heartOfIron_goto"),btnFsiz)
					local gotoBtn=CCMenu:createWithItem(gotoItem)
					gotoBtn:setTouchPriority(-(self.layerNum-1)*20-2)
					gotoBtn:setPosition(self.dialogWidth - 80,tmpY)
					gotoItem:setScale(0.8)
					table.insert(self.tvSpTb,gotoBtn)
				end
			end
			height=height + #preSkillTb*70
		end
	end
	if(self.canUpgrade==5)then
		local relationSid
		for k,sid in pairs(self.data.cfg.relationSkill) do
			if(sid~=self.data.id and skillVoApi:getAllSkills()[sid].level>0 and skillVoApi:getAllSkills()[sid].level<skillVoApi:getSkillMaxLv(sid))then
				local tmpY=maxHeight - height - 35
				local icon=skillVoApi:getSkillIconById(sid)
				icon:setScale(60/icon:getContentSize().width)
				icon:setAnchorPoint(ccp(0,0.5))
				icon:setPosition(30,tmpY)
				table.insert(self.tvSpTb,icon)
				local nameLb=GetTTFLabel(getlocal(skillVoApi:getSkillNameById(sid)).." "..getlocal("fightLevel",{skillVoApi:getSkillMaxLv(sid)}),G_getLS(20,16))
				nameLb:setAnchorPoint(ccp(0,0.5))
				nameLb:setPosition(icon:getPositionX() + 65,tmpY)
				table.insert(self.tvSpTb,nameLb)
				local sp=CCSprite:createWithSpriteFrameName("aD_iconFault.png")
				sp:setPosition(self.dialogWidth/2 + 100,tmpY)
				-- table.insert(self.tvSpTb,sp)
				local function onGoto()
					local saveLayerNum = self.layerNum
					self:close()
					local td=playerSkillDetailDialog:new(skillVoApi:getAllSkills()[sid])
					td:init(saveLayerNum)
				end
				local gotoItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onGoto,nil,getlocal("activity_heartOfIron_goto"),btnFsiz)
				local gotoBtn=CCMenu:createWithItem(gotoItem)
				gotoBtn:setTouchPriority(-(self.layerNum-1)*20-2)
				gotoBtn:setPosition(self.dialogWidth - 80,tmpY)
				gotoItem:setScale(0.8)
				table.insert(self.tvSpTb,gotoBtn)
				height=height + 70
			end
		end
	end

	local upProp=skillVoApi:getPropRequireByIdAndLv(self.data.id)
	local propTb=FormatItem({p=upProp})
	local costLbTb={}
	for k,v in pairs(propTb) do
		local propIcon=G_getItemIcon(v,60,false)
		propIcon:setAnchorPoint(ccp(0,0.5))
		propIcon:setPosition(30,maxHeight - height - 35)
		table.insert(self.tvSpTb,propIcon)

		local propName=GetTTFLabel(v.name,G_getLS(20,16))
		propName:setAnchorPoint(ccp(0,0.5))
		propName:setPosition(propIcon:getPositionX() + 65,propIcon:getPositionY()+15)
		table.insert(self.tvSpTb,propName)

        local sp
		local ownNum=bagVoApi:getItemNumId(v.id)
		local ownLb=GetTTFLabel(FormatNumber(ownNum),G_getLS(20,18))
		if(ownNum<v.num)then
			ownLb:setColor(G_notOwnedColor)
			sp=CCSprite:createWithSpriteFrameName("aD_iconFault.png")
		else
			ownLb:setColor(G_ownedColor)
			sp=CCSprite:createWithSpriteFrameName("aD_iconCheck.png")
		end
		ownLb:setAnchorPoint(ccp(0,0.5))
		ownLb:setPosition(propName:getPositionX(),propIcon:getPositionY()-15)
		table.insert(self.tvSpTb,ownLb)

        local needLb=GetTTFLabel("/"..FormatNumber(v.num),G_getLS(20,18))
		needLb:setAnchorPoint(ccp(0,0.5))
		needLb:setPosition(ownLb:getPositionX() + ownLb:getContentSize().width,ownLb:getPositionY())
		table.insert(self.tvSpTb,needLb)

		sp:setPosition(self.dialogWidth/2 + 100,propIcon:getPositionY())
		-- table.insert(self.tvSpTb,sp)

		if(v.id==19 and ownNum<v.num)then
			local function onBuy()
				local costGems=playerSkillCfg.getPropList.p19.costGem
				if(playerVoApi:getGems()<costGems)then
					local str=getlocal("buyItemGemNotEnough",{playerSkillCfg.getPropList.p19.getNum,v.name,costGems,playerVoApi:getGems(),costGems - playerVoApi:getGems()})
					GemsNotEnoughDialog(nil,str)
					do return end
				end
				confirmStr=getlocal("buyConfirm",{costGems,playerSkillCfg.getPropList.p19.getNum,getlocal(propCfg["p19"].name)})
				local pid="p19"
				local function onConfirm()
					local function callback()
						self:refresh()
						smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
						eventDispatcher:dispatchEvent("player.skill.change")
					end
					skillVoApi:changeProp(pid,callback)
				end
				local sd=smallDialog:new()
				sd:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),confirmStr,nil,self.layerNum+1)
			end
			local buyItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onBuy,nil,getlocal("buy"),btnFsiz)
			local buyBtn=CCMenu:createWithItem(buyItem)
			buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
			buyBtn:setPosition(self.dialogWidth - 80,maxHeight - height - 35)
			buyItem:setScale(0.8)
			table.insert(self.tvSpTb,buyBtn)
		end
		height=height + 70
	end
 

    --tv的高度以内容全部显示为准，但是高度超出显示区域时会有问题
	-- if(height>maxHeight)then
	-- 	for k,v in pairs(self.tvSpTb) do
	-- 		v:setPositionY(v:getPositionY() + height - maxHeight)
	-- 	end
	-- end
	-- self.tvHeight=math.max(height,maxHeight)
    
    --tv的高度设定最大值300
	for k,v in pairs(self.tvSpTb) do
		v:setPositionY(v:getPositionY() + (height - maxHeight))
	end
	self.tvHeight = height

	return math.min(self.tvHeight,350)
end

function playerSkillDetailDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return 1
	elseif fn=="tableCellSizeForIndex" then
		return CCSizeMake(G_VisibleSizeWidth - 50,self.tvHeight)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		for k,v in pairs(self.tvSpTb) do
			cell:addChild(v)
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

function playerSkillDetailDialog:refresh()
	local upBg=tolua.cast(self.bgLayer:getChildByTag(101),"CCScale9Sprite")
	if(upBg)then
		upBg:removeFromParentAndCleanup(true)
	end
	self.tvSpTb={}
	self.targetLv=nil
	self.tvHeight=nil
	self.nextNameLb=nil
	self.nextDescLb=nil
	local centerBg=tolua.cast(self.bgLayer:getChildByTag(102),"CCScale9Sprite")
	if(centerBg)then
		centerBg:removeFromParentAndCleanup(true)
	end

	local downBg=tolua.cast(self.bgLayer:getChildByTag(103),"CCScale9Sprite")
	if(downBg)then
		downBg:removeFromParentAndCleanup(true)
	end
	self.canUpgrade=skillVoApi:checkCanUpgrade(self.data.id)
	self:resetDialogHeight()
	self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
	self.closeBtn:setPosition(ccp(self.dialogWidth-45,self.dialogHeight-40))
    self.titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
	self:initUp()
	if(self.canUpgrade~=3)then
		self:initCenter()
		self:initDown()
	end
end

function playerSkillDetailDialog:dispose()
    G_rp("public/allianceDomain/allianceDomainImage2")

	self.data=nil
	self.targetLv=nil
end
