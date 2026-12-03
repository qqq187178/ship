--新技能系统的页签
playerDialogTabSkillNB={}

function playerDialogTabSkillNB:new(parent)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.parent=parent
	nc.selectedType=nil
	nc.typeSkills = nil
	nc.isGuide=nil
	nc.functionTab = nil
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	spriteController:addPlist("public/nbSkill.plist")
    spriteController:addTexture("public/nbSkill.pvr.ccz")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	return nc;
end

function playerDialogTabSkillNB:init(layerNum,isGuide)

	self.isGuide=isGuide
	self.layerNum=layerNum
	self.bgLayer=CCLayer:create()
	self:initFunctionBar()
	self:initTableView()
	local function eventListener(event,data)
		self:refresh()
	end
	self.eventListener=eventListener
	eventDispatcher:addEventListener("player.skill.change",eventListener)
	return self.bgLayer
end

function playerDialogTabSkillNB:initFunctionBar()
	local leftBg=LuaCCScale9Sprite:createWithSpriteFrameName("nbSkillSideBg.png",CCRect(25,25,1,1),function ( ... )end)
	leftBg:setContentSize(CCSizeMake(131,G_VisibleSizeHeight - 394))
	leftBg:setAnchorPoint(ccp(0,0))
	leftBg:setPosition(22,232)
	self.bgLayer:addChild(leftBg,3)

    self.functionTab = {}
	local function callback(...)
		return self:eventHandler2(...)
	end
	local hd=LuaEventHandler:createHandler(callback)
	self.tv2=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(leftBg:getContentSize().width + 50,leftBg:getContentSize().height),nil)
	self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20 - 4)
	self.tv2:setPosition(ccp(0,0))
	leftBg:addChild(self.tv2)
	self.tv2:setMaxDisToBottomOrTop(120)

	self:switchType(0)

	local propY = 175
	local propIcon1=CCSprite:createWithSpriteFrameName(propCfg["p19"].icon)
	propIcon1:setScale(80/propIcon1:getContentSize().width)
	propIcon1:setPosition(100,propY)
	self.bgLayer:addChild(propIcon1)
	local p19NumLb=GetTTFLabel(FormatNumber(bagVoApi:getItemNumId(19)),20)
	p19NumLb:setTag(1)
	p19NumLb:setAnchorPoint(ccp(0,0.5))
	p19NumLb:setPosition(140,propY)
	self.bgLayer:addChild(p19NumLb)
	local propIcon2=CCSprite:createWithSpriteFrameName(propCfg["p3302"].icon)
	propIcon2:setScale(80/propIcon1:getContentSize().width)
	propIcon2:setPosition(260,propY)
	self.bgLayer:addChild(propIcon2)
	local p3302NumLb=GetTTFLabel(FormatNumber(bagVoApi:getItemNumId(3302)),20)
	p3302NumLb:setTag(2)
	p3302NumLb:setAnchorPoint(ccp(0,0.5))
	p3302NumLb:setPosition(300,propY)
	self.bgLayer:addChild(p3302NumLb)
	local propIcon3=CCSprite:createWithSpriteFrameName(propCfg["p3303"].icon)
	propIcon3:setScale(80/propIcon1:getContentSize().width)
	propIcon3:setPosition(420,propY)
	self.bgLayer:addChild(propIcon3)
	local p3303NumLb=GetTTFLabel(FormatNumber(bagVoApi:getItemNumId(3303)),20)
	p3303NumLb:setTag(3)
	p3303NumLb:setAnchorPoint(ccp(0,0.5))
	p3303NumLb:setPosition(460,propY)
	self.bgLayer:addChild(p3303NumLb)
	local function onInfo()
		PlayEffect(audioCfg.mouseClick)
		local tabStr = {"\n",getlocal("nbSkill_info"),"\n"}
		local tabColor = {nil,G_ColorYellow,nil}
		local td=smallDialog:new()
		local dialog1=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
		sceneGame:addChild(dialog1,self.layerNum+1)
	end
	local infoItem=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",onInfo)
	local infoBtn=CCMenu:createWithItem(infoItem)
	infoBtn:setTouchPriority(-(self.layerNum-1)*20-5)
	infoBtn:setPosition(580,propY)
	self.bgLayer:addChild(infoBtn)

	local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
    lineSp:setAnchorPoint(ccp(0.5,0))
    lineSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,120))
    self.bgLayer:addChild(lineSp)
    
    local bottomMenu = CCMenu:create()

	local function onAuto()
		local canUpgrade=false
		for sid,sVo in pairs(skillVoApi:getAllSkills()) do
			if(skillVoApi:checkCanUpgrade(sid)==0)then
				canUpgrade=true
				break
			end
		end
		if(canUpgrade==false)then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("nbSkill_noSkillToUpgrade"),28)
			do return end
		end
		local function onConfirm()
			local function callback()
				self:refresh()
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_upgrade_success"),28)
			end
			skillVoApi:autoUpgrade(self.selectedType+1, callback)			
		end
		local sd=smallDialog:new()
		sd:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("nbSkill_autoUpgrade"),nil,self.layerNum+1)
	end
	local autoItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onAuto,nil,getlocal("hero_skills_automatic_update"),nil,nil,8)
	bottomMenu:addChild(autoItem)
	
	local function onReset()
		if(skillVoApi:getSkillIsAllZero())then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("no_skill_to_clear"),28)
			do return end
		end
		local costGems=playerSkillCfg.resetGem
		if(playerVoApi:getGems()<costGems)then
			GemsNotEnoughDialog(nil,nil,costGems - playerVoApi:getGems(),10,costGems)
			do return end
		end
		local function onConfirm()
			local function callback()
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
				self:refresh()
			end
			skillVoApi:reset(callback)
		end
		local sd=smallDialog:new()
		sd:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("player_info_clear_skill_tip",{costGems}),nil,self.layerNum+1)
	end
	local resetItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onReset,nil,getlocal("player_info_clear_skill"),nil,nil,8)
	bottomMenu:addChild(resetItem)

	local function onGetProp()
		self:showGetProp()
	end
	local getPropItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onGetProp,nil,getlocal("accessory_material"),nil,nil,8)
	bottomMenu:addChild(getPropItem)

	bottomMenu:alignItemsHorizontallyWithPadding(30)
    bottomMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,70))
    bottomMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(bottomMenu)
end

function playerDialogTabSkillNB:switchType(sType)
	if self.selectedType == sType then
		do return end
	end

	local sideBg,iconBg
	if self.selectedType and self.functionTab[self.selectedType + 1] then
		sideBg = self.functionTab[self.selectedType + 1][1]
		iconBg = self.functionTab[self.selectedType + 1][2]
		if sideBg then
			sideBg:setOpacity(0)
		end
		if iconBg then
			iconBg:setVisible(true)
		end
	end
    
    if self.functionTab[sType + 1] then
		sideBg = self.functionTab[sType + 1][1]
		iconBg = self.functionTab[sType + 1][2]
		if sideBg then
			sideBg:setOpacity(255)
		end
	    if iconBg then
	    	iconBg:setVisible(false)
	    end
	end

	self.selectedType=sType

	local tankType
	if(sType==0)then
		tankType=0
	else
		tankType=math.pow(2,(sType - 1))
	end
	local typeSkills=skillVoApi:getSkillListByType(tankType)
	self.typeSkills={}
	for sid,sVo in pairs(typeSkills) do
		table.insert(self.typeSkills,sVo)
	end
	local function sortFunc(a,b)
		return a.cfg.sid<b.cfg.sid
	end
	table.sort(self.typeSkills,sortFunc)
	if(self.tv)then
		self.tv:reloadData()
	end
	----------------章节引导用逻辑start---------------------
	local state,taskCfg,step = chapterTaskVoApi:getGuideState()
	if state and state ~= "false" and taskCfg.type == "jq12" then
		self:startChapterTaskGuide("switch")
	end
	----------------章节引导用逻辑end---------------------
end

function playerDialogTabSkillNB:initTableView()
	local function nilFunc()
	end
	local topTouchBlock = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH-160), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW,160), {anchorCcp=ccp(0.5,0), chilNum=3, layerNum=self.layerNum, touchNum=4, callFun=nilFunc, opacity=0})
	local botTouchBlock = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,100), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW,120), {anchorCcp=ccp(0.5,0), chilNum=3, layerNum=self.layerNum, touchNum=4, callFun=nilFunc, opacity=0})

	local function callback(...)
		return self:eventHandler(...)
	end
	local hd=LuaEventHandler:createHandler(callback)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 155,G_VisibleSizeHeight - 400),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20 - 3)
	self.tv:setPosition(ccp(155,235))
	self.bgLayer:addChild(self.tv,2)
	self.tv:setMaxDisToBottomOrTop(120)
end

function playerDialogTabSkillNB:eventHandler(handler,fn,idx,cel)
	local strSize2 = 16
	local strSize3 = 18
	local strH = 110
	local posw = 395
	local posh = 65
	if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="tw" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" then
		strSize2=G_subTabTitleSize
		strSize3 =20
		strH = 100
		posw = 390
		posh = 75
	end
	if fn=="numberOfCellsInTableView" then
		if self.typeSkills then
			return SizeOfTable(self.typeSkills)
		end
		return 0
	elseif fn=="tableCellSizeForIndex" then
		return CCSizeMake(G_VisibleSizeWidth - 155,130)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local data=self.typeSkills[idx + 1]
		local cellBg
		local function onTouchBg(object,fn,tag)
			if(self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false)then
				if(tag)then
					local index=tag - 100 + 1
					self:showSkillDetail(index)
				end
			end
		end
		cellBg=LuaCCScale9Sprite:createWithSpriteFrameName("nbSkillBorder"..data.cfg.nblv..".png",CCRect(79, 43, 1, 1),onTouchBg)
		cellBg:setTag(100 + idx)
		cellBg:setAnchorPoint(ccp(0,0))
		cellBg:setTouchPriority(-(self.layerNum-1)*20-1)
		cellBg:setContentSize(CCSizeMake(444,116))
		cellBg:setPosition(10,0)
		cell:addChild(cellBg)

		local skillIcon=skillVoApi:getSkillIconById(data.id)
		skillIcon:setScale(80/skillIcon:getContentSize().width)
		skillIcon:setPosition(50,cellBg:getContentSize().height/2)
		cellBg:addChild(skillIcon)

		local skillName=GetTTFLabel(getlocal(data.cfg.name).." "..getlocal("fightLevel",{data.level}),strSize2,true)
		skillName:setAnchorPoint(ccp(0,1))
		skillName:setPosition(100,cellBg:getContentSize().height-10)
		cellBg:addChild(skillName)

		local function onUpgrade(tag,object)
			if(tag)then
				local index=tag - 100 + 1
				local upData=self.typeSkills[index]
				if(upData)then
					local function callback()
						smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("skillLevelUp",{getlocal(skillVoApi:getSkillNameById(upData.id)),upData.level}),28)
						self:refresh()
						if newGuidMgr:isNewGuiding() then
							if idx==0 then
								newGuidMgr:toNextStep()
							end
						end
					end
					skillVoApi:upgrade(upData.id,upData.level + 1,callback)
				end
			end
		end
		local upItem=GetButtonItem("player_btn.png","player_btn_down.png","player_btn_down.png",onUpgrade,100 + idx)
		local upBtn=CCMenu:createWithItem(upItem)
		upBtn:setTouchPriority(-(self.layerNum-1)*20-2)
		upBtn:setPosition(cellBg:getContentSize().width - 50,cellBg:getContentSize().height/2)
		cellBg:addChild(upBtn)

		local canUpgrade=skillVoApi:checkCanUpgrade(data.id)
		if(canUpgrade~=0)then
			upItem:setEnabled(false)
			if(canUpgrade==3)then
				upBtn:setVisible(false)
				local maxLv=GetTTFLabel(getlocal("alliance_lvmax"),strSize3)
				maxLv:setColor(G_ColorGreen)
				maxLv:setAnchorPoint(ccp(0,0.5))
				maxLv:setPosition(100,55)
				cellBg:addChild(maxLv)
			else
				local conditionLb1=GetTTFLabel(getlocal("activity_dayRecharge_no"),strSize3)
				conditionLb1:setColor(G_ColorRed)
				conditionLb1:setAnchorPoint(ccp(0,0.5))
				conditionLb1:setPosition(100,60)
				cellBg:addChild(conditionLb1)
				local conditionLb2=GetTTFLabel(getlocal("activity_chunjiepansheng_click_kan"),strSize3)
				conditionLb2:setColor(G_ColorRed)
				conditionLb2:setAnchorPoint(ccp(0,0.5))
				conditionLb2:setPosition(conditionLb1:getPositionX(),conditionLb1:getPositionY() - 25)
				cellBg:addChild(conditionLb2)
			end
		else
			local propNeed=skillVoApi:getPropRequireByIdAndLv(data.id)
			local propTb={}
			for pid,pNum in pairs(propNeed) do
				table.insert(propTb,{pid,pNum})
			end
			local function sortFunc(a,b)
				return tonumber(RemoveFirstChar(a[1]))<tonumber(RemoveFirstChar(b[1]))
			end
			table.sort(propTb,sortFunc)
			for k,v in pairs(propTb) do
				local propIcon
				if(v[1]=="p19")then
					propIcon=CCSprite:createWithSpriteFrameName(propCfg["p19"].icon)
				elseif(v[1]=="p3302")then
					propIcon=CCSprite:createWithSpriteFrameName(propCfg["p3302"].icon)
				elseif(v[1]=="p3303")then
					propIcon=CCSprite:createWithSpriteFrameName(propCfg["p3303"].icon)
				end
				propIcon:setScale(50/propIcon:getContentSize().width)
				propIcon:setPosition(125 + 110*(k - 1),45)
				cellBg:addChild(propIcon)
				local propNumLb=GetTTFLabel(FormatNumber(v[2]),20)
				propNumLb:setAnchorPoint(ccp(0,0.5))
				propNumLb:setPosition(propIcon:getPositionX() + 30,propIcon:getPositionY())
				cellBg:addChild(propNumLb)
			end
		end
		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then
	elseif fn=="ccScrollEnable" then
		if newGuidMgr:isNewGuiding()==true then
			return 0
		else
			return 1
		end
	end
end


function playerDialogTabSkillNB:eventHandler2(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return 5
	elseif fn=="tableCellSizeForIndex" then
		return CCSizeMake(135,70)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()


		local startX,startY = 65,35

		local function onSwitchType(object,fn,tag)
			if(tag)then
				local type=tag - 100
				self:switchType(type)
			end
		end
		
		local nameCfg = {getlocal("nbSkill_all"),getlocal("tanke"),getlocal("jianjiche"),getlocal("zixinghuopao"),getlocal("huojianche")}

		local iconBg=CCSprite:createWithSpriteFrameName("nbSkillSideBarBg.png")
		iconBg:setPosition(startX,startY)
		cell:addChild(iconBg)


		local sideBg=LuaCCSprite:createWithSpriteFrameName("nbSkillSideBar.png",onSwitchType)
		sideBg:setTag(100 + idx)
		sideBg:setPosition(startX,startY)
		sideBg:setTouchPriority(-(self.layerNum-1)*20-3)
		cell:addChild(sideBg)
		sideBg:setOpacity(0)

		local sideLb=GetTTFLabelWrap(nameCfg[idx+1],G_getLS(G_subTabTitleSize,18),CCSizeMake(125,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    sideLb:setPosition(startX,startY)
	    cell:addChild(sideLb)
	    sideLb:setColor(G_subTabTitleColorSelected)        

		table.insert(self.functionTab,{sideBg,iconBg})

		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then
	elseif fn=="ccScrollEnable" then
		if newGuidMgr:isNewGuiding()==true then
			return 0
		else
			return 1
		end
	end
end

function playerDialogTabSkillNB:showSkillDetail(index)
	if newGuidMgr:isNewGuiding() then --新手引导
		do return end
	end
	local data=self.typeSkills[index]
	if(data)then
		require "luascript/script/game/scene/gamedialog/playerDialog/playerSkillDetailDialog"
		local td=playerSkillDetailDialog:new(data)
		td:init(self.layerNum + 1)
	end
end

function playerDialogTabSkillNB:showGetProp()
	if newGuidMgr:isNewGuiding() then --新手引导
		do return end
	end
	require "luascript/script/game/scene/gamedialog/playerDialog/playerSkillPropDialog"
	local td=playerSkillPropDialog:new(data)
	local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("accessory_material"),true,self.layerNum + 1)
	sceneGame:addChild(dialog,self.layerNum + 1)
end

function playerDialogTabSkillNB:tick()
end

function playerDialogTabSkillNB:refresh()
	----------------章节引导用逻辑start---------------------
	local state,taskCfg,step = chapterTaskVoApi:getGuideState()
	if state and state ~= "false" and taskCfg.type == "jq12" then
		self:startChapterTaskGuide("refresh")
	end
	----------------章节引导用逻辑end---------------------
	if(self.tv)then
		local point=self.tv:getRecordPoint()
		self.tv:reloadData()
		self.tv:recoverToRecordPoint(point)
	end
	local p19NumLb=tolua.cast(self.bgLayer:getChildByTag(1),"CCLabelTTF")
	if(p19NumLb)then
		p19NumLb:setString(FormatNumber(bagVoApi:getItemNumId(19)))
	end
	local p3302NumLb=tolua.cast(self.bgLayer:getChildByTag(2),"CCLabelTTF")
	if(p3302NumLb)then
		p3302NumLb:setString(FormatNumber(bagVoApi:getItemNumId(3302)))
	end
	local p3303NumLb=tolua.cast(self.bgLayer:getChildByTag(3),"CCLabelTTF")
	if(p3303NumLb)then
		p3303NumLb:setString(FormatNumber(bagVoApi:getItemNumId(3303)))
	end
end

function playerDialogTabSkillNB:dispose()
	self.selectedTank=0
	self.typeSkills = nil
	self.functionTab = nil
	eventDispatcher:removeEventListener("player.skill.change",self.eventListener)
	spriteController:removePlist("public/nbSkill.plist")
    spriteController:removeTexture("public/nbSkill.pvr.ccz")
end

function playerDialogTabSkillNB:startChapterTaskGuide(type)
	local state,taskCfg,step = chapterTaskVoApi:getGuideState()
	if state and state ~= "false" and taskCfg.type == "jq12" then
	end
	--skillVoApi:checkCanUpgrade(data.id)
	--self:switchType(sType) 0~4
	--self.selectedType
	local temp0={}
	local temp1={}
	local temp2={}
	local temp4={}
	local temp8={}
	for sid,sVo in pairs(skillVoApi:getSkillListByType(0)) do
		table.insert(temp0,sVo)
	end
	for sid,sVo in pairs(skillVoApi:getSkillListByType(1)) do
		table.insert(temp1,sVo)
	end
	for sid,sVo in pairs(skillVoApi:getSkillListByType(2)) do
		table.insert(temp2,sVo)
	end
	for sid,sVo in pairs(skillVoApi:getSkillListByType(4)) do
		table.insert(temp4,sVo)
	end
	for sid,sVo in pairs(skillVoApi:getSkillListByType(8)) do
		table.insert(temp8,sVo)
	end
	local function guideSortFunc(a,b)
		return a.cfg.sid<b.cfg.sid
	end
	table.sort(temp0,guideSortFunc)
	table.sort(temp1,guideSortFunc)
	table.sort(temp2,guideSortFunc)
	table.sort(temp4,guideSortFunc)
	table.sort(temp8,guideSortFunc)

	-- USE_PRINT_R = 1
	-- print_r(temp0,"temp0")
	-- print_r(temp1,"temp1")
	-- print_r(temp2,"temp2")
	-- print_r(temp4,"temp4")
	-- print_r(temp8,"temp8")

	local skillCount = 0 --当前已满足条件的技能数量
	local curTabIdx = nil
	local curIdx = nil
	local curLv = -1
	local function processData(table,idx)
		for k, v in pairs(table) do
			if v.level >= taskCfg.num[2] then
				skillCount = skillCount + 1
			end
			if skillVoApi:checkCanUpgrade(v.id) == 0 and v.level < taskCfg.num[2] and v.level > curLv then
				curTabIdx = idx
				curIdx = k
				curLv = v.level
			end
		end
	end
	processData(temp0,0)
	processData(temp1,1)
	processData(temp2,2)
	processData(temp4,3)
	processData(temp8,4)


	if curIdx == nil then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("taskGuide_lb_noSkill"),30)
		chapterTaskVoApi:stopCurStep()
		return
	end

	if skillCount >= taskCfg.num[1] then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("taskGuide_lb_taskCompleted"),30)
		chapterTaskVoApi:stopCurStep()
		return
	end

	if self.selectedType ~= curTabIdx then
		chapterTaskVoApi:setGuideState(true,taskCfg,curTabIdx+2)
        chapterTaskVoApi:startCurStep()
	else
		chapterTaskVoApi:setGuideState(true,taskCfg,curIdx+6)
        chapterTaskVoApi:startCurStep()
	end

	if type == "switch" then
		
	elseif type == "refresh" then

	end
end
