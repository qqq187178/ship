-- 夺海奇兵 排行榜第一页 段位榜
killRaceRankDialogTab1={}

function killRaceRankDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.subTabs = {}
	nc.tab1=nil
	nc.layerTab1=nil
	nc.tab2=nil
	nc.layerTab2=nil
	nc.tab3=nil
	nc.layerTab3=nil
	nc.curTab=1
	nc.tabNum = 0
	return nc
end

function killRaceRankDialogTab1:init(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceRankDialogSubTab11"
	require "luascript/script/game/scene/gamedialog/killRace/killRaceRankDialogSubTab12"
	require "luascript/script/game/scene/gamedialog/killRace/killRaceRankDialogSubTab13"
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initSubTab()
	return self.bgLayer
end

function killRaceRankDialogTab1:initSubTab()
	local tabStr={getlocal("killRace_rank_now_grade"),getlocal("killRace_grade_4"),getlocal("killRace_grade_5")}
	if killRaceVoApi:getNowGrade()>=4 then -- 白金段位及以上
		tabStr={getlocal("killRace_grade_4"),getlocal("killRace_grade_5")}
	end
	self.tabNum = 0
	for k,v in pairs(tabStr) do
		local subTabBtn=CCMenu:create()
		local tabPicName,tabPicNameDown = G_getTabPicName(3)
		local subTabItem=CCMenuItemImage:create(tabPicName, tabPicNameDown,tabPicNameDown)
		subTabItem:setAnchorPoint(ccp(0,0))
		local function tabSubClick(idx)
			return self:switchSubTab(idx,true)
		end
		subTabItem:registerScriptTapHandler(tabSubClick)
		local lb=GetTTFLabelWrap(v,20,CCSizeMake(subTabItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		lb:setPosition(CCPointMake(subTabItem:getContentSize().width/2,subTabItem:getContentSize().height/2))
		subTabItem:addChild(lb)
		self.subTabs[k]=subTabItem
		subTabBtn:addChild(subTabItem)
		subTabItem:setTag(k)
		subTabBtn:setPosition(ccp((k-1)*(subTabItem:getContentSize().width+1)+23,self.bgLayer:getContentSize().height-210))
		subTabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
		self.bgLayer:addChild(subTabBtn)

		self.tabNum = self.tabNum + 1
	end
	self:switchSubTab(1)
end

function killRaceRankDialogTab1:switchSubTab(tabType,isEffect)
	
	if isEffect==false then
	else
		PlayEffect(audioCfg.mouseClick)
	end

	if tabType==nil then
		tabType=1
	end

	for k,v in pairs(self.subTabs) do
		if k==tabType then
			v:setEnabled(false)
			self.curTab=tabType
		else
			v:setEnabled(true)
		end
	end

	-- 如果只有两个页签，则没有当前页签
	if self.tabNum==2 then
		tabType = tabType + 1
	end

	if(tabType==1)then
		if(self.tab1==nil)then
			local function formatRankListHandler()
				self.tab1=killRaceRankDialogSubTab11:new()
				self.layerTab1=self.tab1:init(self.layerNum,self)
				self.bgLayer:addChild(self.layerTab1,1)
			end
			if killRaceVoApi:getNowGrade()>1 then
				killRaceVoApi:requestGradeRank(formatRankListHandler,killRaceVoApi:getNowGrade(),killRaceVoApi:getNowQueue())
			else
				formatRankListHandler()
			end
		end
	elseif tabType==2 then
		if(self.tab2==nil)then
			local function formatRankListHandler()
				self.tab2=killRaceRankDialogSubTab12:new()
				self.layerTab2=self.tab2:init(self.layerNum,self)
				self.bgLayer:addChild(self.layerTab2,1)
			end
			killRaceVoApi:requestGradeRank(formatRankListHandler,4,4)
		end
	elseif tabType==3 then
		if(self.tab3==nil)then
			local function formatRankListHandler()
				self.tab3=killRaceRankDialogSubTab13:new()
				self.layerTab3=self.tab3:init(self.layerNum,self)
				self.bgLayer:addChild(self.layerTab3,1)
			end
			killRaceVoApi:requestGradeRank(formatRankListHandler,5,1)
		end
	end

	for k=1,3 do
		if tabType==k then
			if self["layerTab"..k] then
				self["layerTab"..k]:setPositionX(0)
				self["layerTab"..k]:setVisible(true)
			end
		else
			if self["layerTab"..k] then
				self["layerTab"..k]:setPositionX(999333)
				self["layerTab"..k]:setVisible(false)
			end
		end
	end
end

function killRaceRankDialogTab1:refresh()

end

function killRaceRankDialogTab1:tick()

end

function killRaceRankDialogTab1:dispose()
	if(self.tab1)then
		self.tab1:dispose()
	end
	if(self.tab2)then
		self.tab2:dispose()
	end
	if(self.tab3)then
		self.tab3:dispose()
	end
	self.subTabs = nil
	self.tab1=nil
	self.layerTab1=nil
	self.tab2=nil
	self.layerTab2=nil
	self.tab3=nil
	self.layerTab3=nil
	self.curTab=1
	self.tabNum = nil
end
