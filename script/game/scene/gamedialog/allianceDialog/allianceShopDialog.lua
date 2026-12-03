allianceShopDialog=commonDialog:new()
function allianceShopDialog:new(layerNum,initTab,addAccessPlist)
	local nc=commonDialog:new()
	setmetatable(nc,self)
	self.__index=self
	self.layerNum=layerNum
	self.initTabIndex = initTab
	self.shopTab1=nil
	self.layerTab1=nil
	self.shopTab2=nil
	self.layerTab2=nil
	self.addAccessPlist = addAccessPlist
	return nc
end

function allianceShopDialog:resetTab()
    if self.initTabIndex then
		self.selectedTabIndex = self.initTabIndex
	end
	local index=0
	local count=#self.allTabs
	local posX=(G_VisibleSizeWidth - count*self.allTabs[1]:getContentSize().width)/2
	for k,v in pairs(self.allTabs) do
		local  tabBtnItem=v
		tabBtnItem:setAnchorPoint(ccp(0,0))
		tabBtnItem:setPosition(posX,G_VisibleSizeHeight - 156)
		if index==self.selectedTabIndex then
			tabBtnItem:setEnabled(false)
		end
		index=index+1
		posX=posX + tabBtnItem:getContentSize().width
	end
	local value
    if self.selectedTabIndex == 3 then
    	value = allianceDomainVoApi:getMoney()
        self.myDonateDescLb=GetTTFLabel(getlocal("allianceDomain_myMoney"),28)
    else
    	value = allianceMemberVoApi:getCanUseDonate(playerVoApi:getUid())
		self.myDonateDescLb=GetTTFLabel(getlocal("allianceShop_myDonate"),28)
	end
	self.myDonateDescLb:setColor(G_ColorGreen)
	self.myDonateDescLb:setAnchorPoint(ccp(0,0.5))
	self.myDonateDescLb:setPosition(ccp(30,G_VisibleSizeHeight-180))
	self.bgLayer:addChild(self.myDonateDescLb)

	self.myDonateLb=GetTTFLabel(value,28)
	self.myDonateLb:setAnchorPoint(ccp(0,0.5))
	self.myDonateLb:setPosition(ccp(40+self.myDonateDescLb:getContentSize().width,G_VisibleSizeHeight-180))
	self.bgLayer:addChild(self.myDonateLb)

	self:tabClick(self.selectedTabIndex)
	self:tabClickColor(self.selectedTabIndex)
end

function allianceShopDialog:initTableView()
	
end

function allianceShopDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-260))
        self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 260))
        self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 30))
    end
end

function allianceShopDialog:tabClick(idx,isEffect)
	for k,v in pairs(self.allTabs) do
		if v:getTag()==idx then
			v:setEnabled(false)
			self.selectedTabIndex=idx
		else
			v:setEnabled(true)
		end
	end
	self:switchTab(idx+1)
end

function allianceShopDialog:switchTab(type)
	if type==nil then
		type=1
	end
	if self["shopTab"..type]==nil then
		local tab
		if(type==1)then
			require "luascript/script/game/scene/gamedialog/allianceDialog/allianceShopDialogTabP"
			tab=allianceShopDialogTabP:new()
		elseif(type==2)then
		    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceShopDialogTabA"
			tab=allianceShopDialogTabA:new()
		elseif(type==3)then
			require "luascript/script/game/scene/gamedialog/allianceDialog/allianceShopDialogTabD"
			tab=allianceShopDialogTabD:new()
		end
		self["shopTab"..type]=tab
		self["layerTab"..type]=tab:init(self.layerNum,self)
		self.bgLayer:addChild(self["layerTab"..type])
	end
	for i=1,3 do
		if(i==type)then
			if i == 3 then
                self.myDonateDescLb:setString(getlocal("allianceDomain_myMoney"))
                self.myDonateLb:setString(allianceDomainVoApi:getMoney())
                self.myDonateLb:setPosition(ccp(40+self.myDonateDescLb:getContentSize().width,G_VisibleSizeHeight-180))
			else
                self.myDonateDescLb:setString(getlocal("allianceShop_myDonate"))
                self.myDonateLb:setString(allianceMemberVoApi:getCanUseDonate(playerVoApi:getUid()))
                self.myDonateLb:setPosition(ccp(40+self.myDonateDescLb:getContentSize().width,G_VisibleSizeHeight-180))
			end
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

function allianceShopDialog:tick()
	for i=1,3 do
		if(self["shopTab"..i])then
			self["shopTab"..i]:tick()
		end
	end
end

function allianceShopDialog:refresh()
	for i=1,3 do
		if(self["shopTab"..i])then
			self["shopTab"..i].countdown=0
			self["shopTab"..i]:tick()
		end
	end
end

function allianceShopDialog:dispose()
	for i=1,3 do
		if(self["shopTab"..i])then
			self["shopTab"..i]:dispose()
			self["shopTab"..i]=nil
			self["layerTab"..i]=nil
		end
	end
	self.addAccessPlist = nil
	self.myDonateDescLb=nil
	self.myDonateLb=nil
	allianceShopVoApi.dialog=nil
end