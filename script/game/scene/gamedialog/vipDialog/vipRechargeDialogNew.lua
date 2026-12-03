vipRechargeDialogNew=commonDialog:new()

function vipRechargeDialogNew:new()
	local nc=commonDialog:new()
	setmetatable(nc,self)
	self.__index=self
	self.layerTab1=nil
	self.rechargeTab1=nil
	self.layerTab2=nil
	self.rechargeTab2=nil
	self.viewTab=0
	return nc
end

function vipRechargeDialogNew:resetTab()
	local index=0
	for k,v in pairs(self.allTabs) do
		local  tabBtnItem=v
		if index==0 then
			tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
		elseif index==1 then
			tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
		end
		if index==self.selectedTabIndex then
			tabBtnItem:setEnabled(false)
		end
		index=index+1
	end
	self:tabClick(0)
end

function vipRechargeDialogNew:tabClick(idx)
	for k,v in pairs(self.allTabs) do
		if v:getTag()==idx then
			v:setEnabled(false)
			self.selectedTabIndex=idx
		else
			v:setEnabled(true)
		end
	end
	self:resetForbidLayer()
	self:switchTab(idx+1)
end

function vipRechargeDialogNew:switchTab(type)
	if type==nil then
		type=1
	end
	if self["rechargeTab"..type]==nil then
		local tab
		if(type==1)then
			require "luascript/script/game/scene/gamedialog/vipDialogNew/vipAndRechargeTabNew"
            tab=vipAndRechargeTabNew:new()

			-- 第四个参数代表显示充值还是vip   充值=0  vip=1
			self["layerTab"..type]=tab:init(self.layerNum,self,CCSizeMake(G_VisibleSizeWidth - 20, self.bgLayer:getContentSize().height-190),self.viewTab)
			self["layerTab"..type]:setPosition(ccp(0,30))
		elseif(type==2)then
			require "luascript/script/game/scene/gamedialog/vipDialog/vipRechargeDialogNewTabMonthly"
			tab=vipRechargeDialogNewTabMonthly:new()
			self["layerTab"..type]=tab:init(self.layerNum,self,layerSize)
		end
		self["rechargeTab"..type]=tab
		self.bgLayer:addChild(self["layerTab"..type])
	end
	for i=1,2 do
		if(i==type)then
			if(self["layerTab"..i]~=nil)then
				self["layerTab"..i]:setPositionX(10)
				self["layerTab"..i]:setVisible(true)
			end
		else
			if(self["layerTab"..i]~=nil)then
				self["layerTab"..i]:setPositionX(999333)
				self["layerTab"..i]:setVisible(false)
			end
		end
	end
end


function vipRechargeDialogNew:displayRecharge()
	self.viewTab = 0
end

function vipRechargeDialogNew:displayVip()
	self.viewTab = 1
end

function vipRechargeDialogNew:tick()
	for i=1,2 do
		if(self["rechargeTab"..i] and self["rechargeTab"..i].tick)then
			self["rechargeTab"..i]:tick()
		end
	end
end

function vipRechargeDialogNew:dispose()
	vipVoApi:clearOpenDialog()-- 标识当前已经没有打开的充值面板
	for i=1,2 do
		if(self["rechargeTab"..i] and self["rechargeTab"..i].dispose)then
			self["rechargeTab"..i]:dispose()
		end
		self["rechargeTab"..i]=nil
		self["layerTab"..i]=nil
	end
	self.viewTab=nil
end
