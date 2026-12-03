planeSkillBookDialog=commonDialog:new()

function planeSkillBookDialog:new(parent)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.allSkills={}
	nc.btnColorTb = {G_ColorWhite,G_ColorEquipGreen,G_ColorBlue,G_ColorPurple,G_ColorOrange}
	nc.freeGetFlagIcon = nil--免费获取提示图标
	nc.qualityTabTb={}
	nc.selectedQuality=0
	nc.parent = parent

	return nc
end

function planeSkillBookDialog:resetTab()
	self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-110))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90))
	self:initLayer(self.layerNum,self.parent)
end

function planeSkillBookDialog:initLayer(layerNum,parent)

	local strSize2 = 19
	local addPosX = 0
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage()=="ja" or G_getCurChoseLanguage() =="tw" or G_getCurChoseLanguage() =="ko" then
        strSize2 =23
    elseif G_getCurChoseLanguage() =="ru" then
    	addPosX =25
    end

	local posY = G_VisibleSizeHeight - 150
	local posX=170

	local selectTabSp = CCSprite:createWithSpriteFrameName("planeSkillTabSelect.png")
    selectTabSp:setPosition(75,posY)
    self.bgLayer:addChild(selectTabSp,5)

	local function onSelectQuality(object,fn,tag)
		if(tag)then
			if(tag==99)then
				if(self.selectedQuality==0)then
					do return end
				end
				for k,v in pairs(self.qualityTabTb) do
					v:setColor(ccc3(120,120,120))
					v:setScale(1)
				end
				if selectTabSp then
					selectTabSp:setPosition(75,posY)
				end
				self.selectedQuality=0
				local lb=tolua.cast(self.viewBtn:getChildByTag(101),"CCLabelTTF")
				lb:setColor(G_ColorWhite)
			elseif(self.selectedQuality==tag)then
				do return end
			else
				if tag>1000 then
					tag=tag-1000
				end
				self.selectedQuality=tag
				for k,v in pairs(self.qualityTabTb) do
					if(k==tag)then
						v:setColor(G_ColorWhite)
						v:setScale(1)
						if selectTabSp then
							selectTabSp:setPosition(v:getPositionX(),v:getPositionY()-3)
						end
					else
						v:setColor(ccc3(120,120,120))
						v:setScale(1)
					end
				end
				local lb=tolua.cast(self.viewBtn:getChildByTag(101),"CCLabelTTF")
				lb:setColor(ccc3(150,150,150))
			end
			self:refreshList(true)
		end
	end
	local viewLb=GetTTFLabel(getlocal("world_war_sub_title21"),strSize2)
	self.viewBtn=LuaCCScale9Sprite:createWithSpriteFrameName("planeSkillTabBg.png",CCRect(5,5,1,1),onSelectQuality)
	self.viewBtn:setTag(99)
	self.viewBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.viewBtn:setPosition(75,posY)
	self.bgLayer:addChild(self.viewBtn)
	viewLb:setTag(101)
	viewLb:setPosition(self.viewBtn:getContentSize().width/2,self.viewBtn:getContentSize().height/2)
	self.viewBtn:addChild(viewLb)
	for i=1,5 do
		local tabBtn=LuaCCSprite:createWithSpriteFrameName("planeSkillTab"..i..".png",onSelectQuality)
		tabBtn:setTag(i)
		tabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
		tabBtn:setPosition(posX+addPosX,posY)
		self.bgLayer:addChild(tabBtn,1)
		tabBtn:setColor(ccc3(120,120,120))
		self.qualityTabTb[i]=tabBtn

	    local rect=CCSizeMake(90,90)
	    local addTouchBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),onSelectQuality)
	    addTouchBg:setTouchPriority(-(self.layerNum-1)*20-4)
	    addTouchBg:setContentSize(rect)
	    addTouchBg:setOpacity(0)
	    addTouchBg:setTag(1000+i)
	    addTouchBg:setPosition(tabBtn:getPosition())
	    self.bgLayer:addChild(addTouchBg)

		posX=posX + 100
	end
	self:refreshList(true)

	local function callBack(...)
	   return self:eventHandler(...)
	end

	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 40,G_VisibleSizeHeight - 230),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setPosition(ccp(20,25))
	self.bgLayer:addChild(self.tv)
	self.tv:setMaxDisToBottomOrTop(80)
	local function onRefresh(event,data)		
		if data then
			if data.sid then
				local scfg,gcfg=planeVoApi:getSkillCfgById(data.sid)
				if (gcfg.color==self.selectedQuality) or self.selectedQuality==0 then
					self:refreshList()
				end
			end
		else
			self:refreshList()
		end
	end
	self.refreshListener=onRefresh
	eventDispatcher:addEventListener("plane.skillbag.refresh",self.refreshListener)
	return self.bgLayer
end

function planeSkillBookDialog:refreshList()
	self.showList={}
	-- local newFlag=planeVoApi:getSkillRfreshFlag()
	-- if newFlag==true then
	-- 	planeVoApi:setSkillRfreshFlag(false)

		self.allSkills={}
		local listCfg=G_clone(planeGrowCfg.grow)
		local lockTb={}
		for k,v in pairs(listCfg) do
			if v.lv==nil or v.lv==0 then -- 筛选基础技能，高等级不显示
				local scfg,gcfg=planeVoApi:getSkillCfgById(k)
				local skillVo=planeSkillVo:new(scfg,gcfg)
				skillVo:initWithData(k,0)
				table.insert(lockTb,skillVo)
			end
		end
		planeVoApi:sortSkillList(lockTb)
		for k,v in pairs(lockTb) do
			table.insert(self.allSkills,v)
		end
	-- end
	if self.selectedQuality==0 then
		self.showList=self.allSkills
	else
		for k,v in pairs(self.allSkills) do
			local scfg,gcfg=planeVoApi:getSkillCfgById(v.sid)
			if(v and (self.selectedQuality==gcfg.color))then
				table.insert(self.showList,v)
			end
		end
	end
	self.cellNum=math.max(math.ceil((#self.showList)/4),1)

	if(self.tv) then
    	self.tv:reloadData()
	end
end

function planeSkillBookDialog:initTableView()

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function planeSkillBookDialog:eventHandler(handler,fn,idx,cel)
	local strSize2,strSize3 = 21,21
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage()=="ja" or G_getCurChoseLanguage() =="tw" or G_getCurChoseLanguage() =="ko" then
        strSize2,strSize3 =25,25
    elseif G_getCurChoseLanguage() =="ru" then
    	strSize3 = 15
    end
	if fn=="numberOfCellsInTableView" then
		return self.cellNum
	elseif fn=="tableCellSizeForIndex" then
		return  CCSizeMake(G_VisibleSizeWidth - 40,230)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local startIndex=idx*4
		--为了防止一次渲染太多造成卡顿，因此后面的做一个延迟展示处理
		local function realShow()
			if(self and self.bgLayer)then
				local startIndex=idx*4
				local bgWidth=(G_VisibleSizeWidth - 40)/4
				for i=1,4 do
					local skillVo=self.showList[startIndex + i]
					if(skillVo)then
						local skillIcon
						local function showInfo()
							if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
								if G_checkClickEnable()==false then
									do return end
								else
									base.setWaitTime=G_getCurDeviceMillTime()
								end
					            PlayEffect(audioCfg.mouseClick)
								local function realShow()
									planeVoApi:showInfoDialog(skillVo,self.layerNum + 1)
								end
								if skillIcon then
									G_touchedItem(skillIcon,realShow)
								end
							end
						end
						skillIcon=planeVoApi:getSkillIcon(skillVo.sid,nil,showInfo,skillVo.num,2)
						skillIcon:setTouchPriority(((-(self.layerNum-1)*20-2)))
						skillIcon:setAnchorPoint(ccp(0.5,0.5))
						skillIcon:setPosition(ccp(bgWidth/2 + (i - 1)*bgWidth,skillIcon:getContentSize().height*skillIcon:getScale()/2))
						cell:addChild(skillIcon)
						-- if skillVo.equipFlag==2 then
						-- 	local pos=getCenterPoint(skillIcon)
						-- 	local lbBg=CCSprite:createWithSpriteFrameName("allianceHeaderBg.png")
						-- 	lbBg:setPosition(pos)
						-- 	lbBg:setScaleX(skillIcon:getContentSize().width/lbBg:getContentSize().width)
						-- 	skillIcon:addChild(lbBg,6)
						-- 	local lb=GetTTFLabel(getlocal("skill_equiped"),strSize3)
						-- 	lb:setColor(G_ColorGreen)
						-- 	lb:setPosition(pos)
						-- 	skillIcon:addChild(lb,7)
						-- elseif(skillVo.num==0)then
						-- 	local pos=getCenterPoint(skillIcon)
						-- 	local lockBg=LuaCCScale9Sprite:createWithSpriteFrameName("plane_no_get_bg.png",CCRect(20,20,10,10),showInfo)
						-- 	lockBg:setOpacity(120)
						-- 	lockBg:setContentSize(CCSizeMake(skillIcon:getContentSize().width,lockBg:getContentSize().height))
						-- 	lockBg:setPosition(pos)
						-- 	skillIcon:addChild(lockBg,5)
						-- 	local lb=GetTTFLabel(getlocal("superEquip_noHad"),strSize2)
						-- 	lb:setColor(G_ColorRed)
						-- 	lb:setPosition(pos)
						-- 	skillIcon:addChild(lb,7)
						-- end
					end
				end
			end
		end
		if(idx<=4)then
			realShow()
		else
			local delay=CCDelayTime:create((idx + 1)*0.1)
			local callFunc=CCCallFunc:create(realShow)
			local seq=CCSequence:createWithTwoActions(delay,callFunc)
			cell:runAction(seq)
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

function planeSkillBookDialog:dispose()
	eventDispatcher:removeEventListener("plane.skillbag.refresh",self.refreshListener)

	self.allSkills = nil
	self.btnColorTb = nil
	self.freeGetFlagIcon = nil
	self.qualityTabTb = nil
	self.selectedQuality = nil
end