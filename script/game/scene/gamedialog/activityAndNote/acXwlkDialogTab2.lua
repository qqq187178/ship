-- 活动星外来客 第2页
acXwlkDialogTab2={}

function acXwlkDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acXwlkDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function acXwlkDialogTab2:initContent()
	
	G_addSp_noPlist(self.bgLayer, "public/acXwlk/acXwlk_tab1Bg.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})

    local paramTb = {}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-170), 2, "acXwlk_tab2_info", {touchNum=6, anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=5})

	G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH-220), "acXwlk_bgFragment.png", CCRect(5, 15, 2, 2), CCSizeMake(G_SW, 30), {anchorCcp=ccp(0.5,0.5), childNum=5})
    
	local item = FormatItem(acXwlkVoApi:getCfg("ticket"),nil,true)[1]
	G_addItem(self.bgLayer, self.layerNum, ccp(G_SW/2-35,G_SH-220), 35, item, {isNoBg=true, childNum=3, anchorCcp=ccp(0.5,0.5),touchNum=6,isShowNum=false})

    self.coinNumLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-5,G_SH-220), acXwlkVoApi:getVoData("coinNum") or 0, 20, 120, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="center", fColor=ccc3(101,227,254)})

	G_addWrapLb(self.bgLayer, ccp(G_SW/2,50), getlocal("acXwlk_shop_bottomPrompt"), 20, 400, {anchorCcp=ccp(0.5,0.5), childNum=5, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})

	self:initShop()
end

function acXwlkDialogTab2:initShop()

	if G_isNull(self.contentLayer) == false then
        self.contentLayer:removeFromParentAndCleanup(true)
        self.contentLayer = nil
    end

    self.contentLayer = CCLayer:create()
    self.contentLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.contentLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.contentLayer)
    
    local posTb = {ccp(128.5, 339),ccp(328.5, 450),ccp(515.5, 339),ccp(128.5, 585),ccp(514.5, 585),ccp(128.5, 844),ccp(328.5, 718),ccp(514.5, 844)}

	self.blackBgTb = {}
	self.leftNumLbTb = {}
	self.goldNumLbTb = {}
	local cfg = acXwlkVoApi:getCfg("shopList")
	local function clickHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
		local idx = tag - 100
		local item = FormatItem(cfg[idx].r, nil, true)[1]

		if acXwlkVoApi:getShopLeftNum(idx) <= 0 then
			G_showTipsDialog(getlocal("aw_stone_shop_no_item"))
			do return end
		end

		local function sureToBuy(selectNum)
			if acXwlkVoApi:getVoData("coinNum") < cfg[idx].ticketConsume*selectNum then
				G_showTipsDialog(getlocal("acXwlk_shop_buyPrompt1"))
				do return end
			end
			local needGemsNum = cfg[idx].price*selectNum
			if needGemsNum>playerVoApi:getGems() then --钻石不足
				GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),self.layerNum+2,needGemsNum)
				do return end
			end
			local function requestCallBack(fn,data)
				local ret,sData=base:checkServerData(data)
				if ret==true then
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("buyPropPrompt",{item.name}),28)
					if sData.data and sData.data.xwlk then
						acXwlkVoApi:updateData(sData.data.xwlk)
						if sData.data.xwlk.reward then
							FormatItem2(sData.data.xwlk.reward, true, true)
						end
					end
					playerVoApi:setGems(playerVoApi:getGems()-needGemsNum)
					self:refreshShopStatus(idx)
					G_dadian2("acXwlk_buy_index_"..idx, selectNum)
				end
			end
			socketHelper:acXwlk_ShopBuy(requestCallBack,idx,selectNum,cfg[idx].price*selectNum)
		end

		if acXwlkVoApi:getVoData("coinNum") < cfg[idx].ticketConsume then
			G_showTipsDialog(getlocal("acXwlk_shop_buyPrompt1"))
			do return end
		end
		local needGemsNum = cfg[idx].price
		if needGemsNum>playerVoApi:getGems() then --钻石不足
			GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),self.layerNum+2,needGemsNum)
			do return end
		end

		local params = {} -- newSmall的基础参数
		params.layerNum = self.layerNum + 1
		params.titleStr = getlocal("buy")
		params.width = 530
		params.height = 520
		params.jpgBg = true
		
		params.dataTb = {} -- newSmall的特殊处理参数
		params.dataTb.selectCallBack = sureToBuy
		params.dataTb.item = item
		params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
		params.dataTb.selectMax = math.min(acXwlkVoApi:getShopLeftNum(idx), math.floor(playerVoApi:getGems()/cfg[idx].price))
		params.dataTb.selectMax = math.min(params.dataTb.selectMax, math.floor(acXwlkVoApi:getVoData("coinNum")/cfg[idx].ticketConsume))
		params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or 0
		local propItem = FormatItem(acXwlkVoApi:getCfg("ticket"),nil,true)[1]
		params.dataTb.costItem = { pic = "commonPropIcon_xwlk_p1.png", num = cfg[idx].ticketConsume, scale = 0.35}
		params.dataTb.costItem2 = { pic = "IconGold.png", num = cfg[idx].price, scale = 1}
		G_showSelectNumNewSD(params)
	end
	local iconHeight = 80
	for k, v in pairs(cfg) do
		local posY = G_SH - posTb[k].y
		local iconBgSp = G_addSp(self.contentLayer, ccp(posTb[k].x,posY), "acXwlk_shopCellBg.png", {tag=100+v.index, callFun=clickHandler, anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=3})

		local item = FormatItem(v.r, nil, true)[1]
		local itemIconSp,itemIconScale = G_addItem(iconBgSp, self.layerNum, ccp(G_getW(iconBgSp)/2+5,G_getH(iconBgSp)/2), iconHeight, item, {anchorCcp=ccp(0.5,0.5),touchNum=2,isShowNum=true})

		if v.limit and v.limit > 0 then
			local leftNumLb = G_addLb(iconBgSp, ccp(G_getPx(itemIconSp),G_getPy(itemIconSp)+80/2+3), getlocal("ac_redbagback_lb3",{acXwlkVoApi:getShopLeftNum(k),v.limit}), 18, {anchorCcp=ccp(0.5,0), childNum=3})
			self.leftNumLbTb[k] = leftNumLb
		end

		local goldSp = G_addSp(iconBgSp, ccp(G_getPx(itemIconSp)-5,G_getPy(itemIconSp)-80/2-12), "IconGold.png", {noTouch=true, anchorCcp=ccp(1,0.5), childNum=3,})
        
        local goldNumLb = G_addLb(iconBgSp, ccp(G_getPx(itemIconSp)-5,G_getPy(goldSp)), v.price, 20, {anchorCcp=ccp(0,0.5), childNum=3})
		
		local blackBg = G_addSp(self.contentLayer, ccp(G_getPx(iconBgSp),G_getPy(iconBgSp)), "acXwlk_shopCellBg1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10,})
		blackBg:setVisible(false)
		self.blackBgTb[k] = blackBg
		self.goldNumLbTb[k] = goldNumLb

		self:refreshShopStatus(k)
	end

end

function acXwlkDialogTab2:refreshShopStatus(idx)
	if self.parent and  self.parent:checkCanRefresh() == true then
        if self.blackBgTb and self.blackBgTb[idx] and G_isNull(self.blackBgTb[idx]) == false then
			if acXwlkVoApi:getShopStatus(idx) == 1 then
				self.blackBgTb[idx]:setVisible(true)
			else
				self.blackBgTb[idx]:setVisible(false)
			end	
		end
		if self.leftNumLbTb and self.leftNumLbTb[idx] and G_isNull(self.leftNumLbTb[idx]) == false then
			local leftNum = acXwlkVoApi:getShopLeftNum(idx)
			local cfg = acXwlkVoApi:getCfg("shopList")[idx]
			self.leftNumLbTb[idx]:setString(getlocal("ac_redbagback_lb3",{leftNum,cfg.limit}))
			if leftNum < 1 then
				self.leftNumLbTb[idx]:setColor(G_ColorRedFlower)
			end
		end
		if self.goldNumLbTb and self.goldNumLbTb[idx] and G_isNull(self.goldNumLbTb[idx]) == false then
			local cfg = acXwlkVoApi:getCfg("shopList")[idx]
			if cfg.price > playerVoApi:getGems() then
				self.goldNumLbTb[idx]:setColor(G_ColorRedFlower)
			else
				self.goldNumLbTb[idx]:setColor(G_ColorWhite)
			end
		end
    end
end

function acXwlkDialogTab2:tick()
	if self.parent and self.parent:checkCanRefresh() == true then
		if G_isNull(self.coinNumLb) == false then
			self.coinNumLb:setString(acXwlkVoApi:getVoData("coinNum") or 0)
		end
	end
end

function acXwlkDialogTab2:dispose()
    self.tv = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

	G_rj("public/acXwlk/acXwlk_tab1Bg.jpg")
end
