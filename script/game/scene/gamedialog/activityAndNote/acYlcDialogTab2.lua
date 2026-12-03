-- 活动幽灵船 第2页
acYlcDialogTab2={}

function acYlcDialogTab2:new()
	local nc={
		rNum = 4,
	}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acYlcDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:getShopList()
	self:initContent()

	return self.bgLayer
end

function acYlcDialogTab2:getShopList()
	local vo = acYlcVoApi:getAcVo()
    local cfg = acYlcVoApi:getCfg()
	self.shopList = {}
	local temp1 = {} 
	for k, v in pairs(cfg.shopList) do
		if vo.sp["s"..v.index] and vo.sp["s"..v.index] >= (v.buyLimit or 99999999) then
			table.insert(temp1,v)
		else
			table.insert(self.shopList,v)
		end
	end
	for k, v in pairs(temp1) do
		table.insert(self.shopList,v)
	end

	self.shopList = cfg.shopList
end

function acYlcDialogTab2:initContent()
	local vo = acYlcVoApi:getAcVo()
    local cfg = acYlcVoApi:getCfg()
	local cellH=186
    local len=math.ceil(#self.shopList/self.rNum)
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,10), self.layerNum, CCSizeMake(G_VisibleSizeWidth, G_SH - 240), callFun, callFun2, cellH, len,{touchNum = 9})

	local costItem = FormatItem(cfg.shopProp)[1]
	G_addSp(self.bgLayer, ccp(50,G_SH-207), costItem.pic, {anchorCcp=ccp(1,0.5), childNum=0, scale = 0.35})
	self.p2Num = G_addLb(self.bgLayer, ccp(55,G_SH-207), vo.p2, G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
end

function acYlcDialogTab2:tvHandler(cell,idx,cellH)
	local vo = acYlcVoApi:getAcVo()
    local cfg = acYlcVoApi:getCfg()
	local costItem = FormatItem(cfg.shopProp)[1]
	for i = 1, self.rNum, 1 do
		local shopItemCfg = self.shopList[idx*self.rNum+i]
		if shopItemCfg then
			local itemBg = G_addSp(cell, ccp(10+158*(i-1),cellH/2), "acYlc_itemBg.png", {anchorCcp=ccp(0,0.5), childNum=3})
			local icon = G_addItem(itemBg, self.layerNum, ccp(G_getW(itemBg)/2,105), 75, FormatItem(shopItemCfg.r)[1], {anchorCcp=ccp(0.5,0.5),isShowNum=true,isHideHasNum=true})

			-- 限购次数
			if shopItemCfg.buyLimit then
				G_addLb(itemBg, ccp(icon:getPositionX(), icon:getPositionY()-40), getlocal("ac_redbagback_lb3", {math.max(0, shopItemCfg.buyLimit-(vo.sp["s"..shopItemCfg.index] or 0)), shopItemCfg.buyLimit}), G_getLS(20, 16), {anchorCcp=ccp(0.5, 1), childNum=3})
			end

			-- 购买按钮
			local function buyFunc(tag, object)
				local price = shopItemCfg.shopPropNums
				if G_checkClickEnable() == false then
					do return end
				else
					base.setWaitTime = G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)

				local ownCoinNum = vo.p2
				
				local function sureToBuy(selectNum)
					local needCoinNum=price*selectNum
					if needCoinNum > ownCoinNum then
						-- G_showTipsDialog(getlocal("ac_qcbs_ybjhwjbzygjt"))
					else
						local function secondConfirm()
							local function realSwitchSubTab(fn,data)
								local ret,sData=base:checkServerData(data)
								if ret==true and sData.data.ylc then
									acYlcVoApi:updateData(sData.data.ylc)
									if sData.data.ylc.reward then
										FormatItem2(sData.data.ylc.reward, true, true)
									end
									self:refresh()
								end
							end
							socketHelper:acYlc_shopBuy(shopItemCfg.index,selectNum,realSwitchSubTab)
						end

						smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),secondConfirm,getlocal("dialog_title_prompt"),getlocal("supplyShop_lb2",{needCoinNum, costItem.name}),nil,self.layerNum+1) 

					end
				end
				local maxBuyNum = math.floor(ownCoinNum/price)
				if shopItemCfg.buyLimit then
					maxBuyNum = math.min(math.floor(ownCoinNum/price), shopItemCfg.buyLimit-(vo.sp["s"..shopItemCfg.index] or 0))
				end
				local params = {} -- newSmall的基础参数
				params.layerNum = self.layerNum + 1
				params.titleStr = " "
				params.width = 540
				params.height = 500
				params.jpgBg = true
		
				params.dataTb = {} -- newSmall的特殊处理参数
				params.dataTb.selectCallBack = sureToBuy
				params.dataTb.item = FormatItem(shopItemCfg.r)[1]
				params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
				params.dataTb.selectMax = maxBuyNum
				params.dataTb.selectMin = 1
				params.dataTb.costItem = {pic = costItem.pic, num = price, scale=0.4}
				G_showSelectNumNewSD(params)
			end
			local buyBtn = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2,0), nil, "acYlc_btn_itemBuy.png", "acYlc_btn_itemBuy.png", buyFunc, {anchorCcp=ccp(0.5,0)})
			local costItem = FormatItem(cfg.shopProp)[1]
			G_addSp(itemBg, ccp(G_getW(itemBg)/2-0,19), costItem.pic, {anchorCcp=ccp(1,0.5), childNum=3, scale = 0.35})
			local tempLb = G_addLb(itemBg, ccp(G_getW(itemBg)/2-0,19), shopItemCfg.shopPropNums, G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=3})
			if shopItemCfg.shopPropNums > vo.p2 then
				tempLb:setColor(G_ColorRed)
				buyBtn:setEnabled(false)
			end
			if vo.sp["s"..shopItemCfg.index] and vo.sp["s"..shopItemCfg.index] >= (shopItemCfg.buyLimit or 99999999) then
				buyBtn:setEnabled(false)
			end
		end
	end
end

function acYlcDialogTab2:tick()
	-- if self.parent and self.parent:checkCanRefresh() == true then
	-- 	if G_isNull(self.coinNumLb) == false then
	-- 		self.coinNumLb:setString(acXwlkVoApi:getVoData("coinNum") or 0)
	-- 	end
	-- end
end

function acYlcDialogTab2:refresh()
	if self and self.tv and tolua.cast(self.tv, "LuaCCTableView") then
		self.tv = tolua.cast(self.tv, "LuaCCTableView")
		local recordPoint = self.tv:getRecordPoint()
		self.tv:reloadData()
		self.tv:recoverToRecordPoint(recordPoint)
	end

	if self and self.p2Num and G_isNull(self.p2Num) == false then
		local vo = acYlcVoApi:getAcVo()
    	local cfg = acYlcVoApi:getCfg()
		self.p2Num:setString(vo.p2)
	end
end

function acYlcDialogTab2:dispose()
    self.tv = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

end
