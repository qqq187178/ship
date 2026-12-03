vipAndRechargeDialog=commonDialog:new()

function vipAndRechargeDialog:new()
	local nc=commonDialog:new()
	setmetatable(nc,self)
	self.__index=self

	self.vipLayer=nil
	self.rechargeLayer=nil
	self.btnSelectIndex=0
	self.viewTab=0	--显示充值还是vip， 充值=0 vip=1
	self.vipRecharge=nil
	return nc
end

function vipAndRechargeDialog:initTableView()
	if base.dailyvipOpen == 1 then
    	if self.panelLineBg then
		 	self.panelLineBg:setVisible(false)
		end
	end
    require "luascript/script/game/scene/gamedialog/vipDialogNew/vipAndRechargeTabNew"
    self.vipRecharge = vipAndRechargeTabNew:new()

	local vipRechargeLayer = self.vipRecharge:init(self.layerNum,self,CCSizeMake(G_VisibleSizeWidth - 20, self.bgLayer:getContentSize().height-110),self.viewTab)
	self.bgLayer:addChild(vipRechargeLayer)
	vipRechargeLayer:setPosition(10,20)

	self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-35))
	self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, self.bgLayer:getContentSize().height-110))
end

function vipAndRechargeDialog:displayRecharge()
	self.viewTab = 0
	if self.vipRecharge ~= nil then
		self.vipRecharge:changePage(1)
	end
end

function vipAndRechargeDialog:displayVip()
	self.viewTab = 1
	if self.vipRecharge ~= nil then
		self.vipRecharge:changePage(0)
	end
end

function vipAndRechargeDialog:tick()
	if self.vipRecharge then
		self.vipRecharge:tick()
	end
end

function vipAndRechargeDialog:dispose()
	vipVoApi:clearOpenDialog()-- 标识当前已经没有打开的充值面板
	if self.vipRecharge and self.vipRecharge.dispose then
		self.vipRecharge:dispose()
	end
	self.vipLayer=nil
	self.rechargeLayer=nil
	self.btnSelectIndex=nil
	self.viewTab=nil
	self.vipRecharge=nil
	self=nil
end



