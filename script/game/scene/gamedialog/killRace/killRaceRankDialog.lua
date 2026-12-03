require "luascript/script/game/scene/gamedialog/killRace/killRaceRankDialogTab1"
require "luascript/script/game/scene/gamedialog/killRace/killRaceRankDialogTab2"
killRaceRankDialog=commonDialog:new()

-- 夺海奇兵 排行榜主界面
function killRaceRankDialog:new(parent)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.tab1=nil
	nc.tab2=nil
	nc.layerTab1=nil
	nc.layerTab2=nil
	nc.parent = parent
	return nc
end

function killRaceRankDialog:resetTab()
	local index=0
	local tabHeight=0
	for k,v in pairs(self.allTabs) do
		local  tabBtnItem=v
		if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
    	else
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
		end
		if index==self.selectedTabIndex then
	     	tabBtnItem:setEnabled(false)
		end
		index=index+1
	end
	self.panelLineBg:setAnchorPoint(ccp(0.5,0))
	self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,20))
	self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,self.panelLineBg:getContentSize().height+13))
	self.topforbidSp:setPosition(ccp(-9999,-9999))
    self.bottomforbidSp:setPosition(ccp(-9999,-9999))
end

function killRaceRankDialog:tabClick(idx)
	PlayEffect(audioCfg.mouseClick)
	for k,v in pairs(self.allTabs) do
		if v:getTag()==idx then
			v:setEnabled(false)
			self.selectedTabIndex=idx
		else
			v:setEnabled(true)
		end
	end
	self:getDataByType(idx+1)
end

function killRaceRankDialog:getDataByType(type)
	if(type==nil)then
		type=1
	end
	if(type==1)then
		if(self.tab1==nil)then
			self.tab1=killRaceRankDialogTab1:new()
			self.layerTab1=self.tab1:init(self.layerNum,self)
			self.bgLayer:addChild(self.layerTab1)
			self:switchTab(self.selectedTabIndex+1)
		else
			self:switchTab(1)
		end
	elseif(type==2)then
		if(self.tab2==nil)then
			self.tab2=killRaceRankDialogTab2:new()
			self.layerTab2=self.tab2:init(self.layerNum,self)
			self.bgLayer:addChild(self.layerTab2)
			self:switchTab(self.selectedTabIndex+1)
		else
			self:switchTab(2)
		end
	end
end

function killRaceRankDialog:switchTab(type)
	if type==nil then
		type=1
	end
	for i=1,2 do
		if(i==type)then
			if(self["layerTab"..i]~=nil)then
				self["layerTab"..i]:setPosition(ccp(0,0))
				self["layerTab"..i]:setVisible(true)
			end
		else
			if(self["layerTab"..i]~=nil)then
				self["layerTab"..i]:setPosition(ccp(999333,0))
				self["layerTab"..i]:setVisible(false)
			end
		end
	end
end

function killRaceRankDialog:tick()

end

function killRaceRankDialog:dispose()

	for i=1,2 do
		if (self["tab"..i]~=nil and self["tab"..i].dispose) then
			self["tab"..i]:dispose()
		end
	end
	self.tab1=nil
	self.tab2=nil
	self.layerTab1=nil
	self.layerTab2=nil

	if self.parent and self.parent.backToMainDialogHandler then
		self.parent:backToMainDialogHandler()
		self.parent = nil
	end
	
end