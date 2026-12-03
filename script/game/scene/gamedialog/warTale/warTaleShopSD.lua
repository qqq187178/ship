-- 商店弹板
warTaleShopSD=newSmallDialog:new()

function warTaleShopSD:new(tabIdx)
    local nc={
        tabIdx = tabIdx,
        count = 0,
    }
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function warTaleShopSD:disposeOther() 
    base:removeFromNeedRefresh(self)
    G_rj("public/warTale/warTale_sdBg_M.png")
end

function warTaleShopSD:initContent()
    base:addNeedRefresh(self)
    self.openTime = base.serverTime

    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setPosition(9999,9999)

    -- 背景图
    local bgSp = G_addSp_noPlist(self.bgLayer, "public/warTale/warTale_sdBg_M.png", ccp(self.dialogWidth/2,self.dialogHeight/2), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local bgH = G_getH(bgSp)
    self.bgSp = bgSp
    self.bgH = bgH
    self.bgW = G_getW(bgSp)
    -- 关闭按钮
    local function closeFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    G_addBtn(bgSp, self.layerNum, ccp(516, bgH), "", "warTale_btnClose.png", "warTale_btnClose.png", closeFunc, {anchorCcp=ccp(0.5,0),childNum=1,touchNum=8})
    -- 标题
    self.titleLb:setVisible(false)
    local titleBg = G_addSp(bgSp, ccp(self.bgW/2, bgH-40), "warTale_sdTitleBg.png", {childNum=2,anchorCcp=ccp(0.5, 1)})
    G_addLb(titleBg, getCenterPoint(titleBg), self.titleStr, G_getLS(20,18), {anchorCcp = ccp(0.5, 0.5)})
    G_addSp(bgSp, ccp(self.bgW/2, titleBg:getPositionY()-G_getH(titleBg)-5), "warTale_sdTitleLine.png", {childNum=2,anchorCcp=ccp(0.5, 1)})

    -- 页签按钮
    local tabArr = {getlocal("warTale_pShopTitle"), getlocal("warTale_sShopTitle")}
    local function clickTab()
		if self.tabIdx==1 and self.tab1Btn and self.tab2Btn then
			self.tabIdx=2
			self.tab1Btn:setEnabled(true)
			self.tab2Btn:setEnabled(false)
		elseif self.tabIdx==2 and self.tab1Btn and self.tab2Btn then
			self.tabIdx=1
			self.tab2Btn:setEnabled(true)
			self.tab1Btn:setEnabled(false)
		end
		if self.tv then
			self.tv:reloadData()
            self:coinAndStore()
		end
	end

    local tabBtn=CCMenu:create()
	local tabNum = SizeOfTable(tabArr)
	local btnW1=225
	local midW1=5
	local sx=G_getCenterSx(self.bgW, btnW1, tabNum, midW1)
	local tabPosY = bgH - 90
	for k,v in pairs(tabArr) do
		local btnX = sx + (k-1)*(btnW1 + midW1)

		local picName,picNameDown = "warTale_tabBtn0.png", "warTale_tabBtn1.png"
		local tabBtnItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
		tabBtnItem:setAnchorPoint(CCPointMake(0.5, 1))
		tabBtnItem:registerScriptTapHandler(clickTab)
		tabBtnItem:setPosition(ccp(btnX, tabPosY))
		tabBtn:addChild(tabBtnItem)
		self["tab"..k.."Btn"]=tabBtnItem

		local lb=GetTTFLabelWrap(v,G_getLS(20,18),CCSizeMake(230,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		lb:setPosition(ccp(btnX, tabPosY-20))
		bgSp:addChild(lb, 3)
	end
	tabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
	tabBtn:setPosition(ccp(0,0))
	bgSp:addChild(tabBtn, 2)

	if self.tabIdx==1 and self.tab1Btn and self.tab2Btn then
		self.tab1Btn:setEnabled(false)
		self.tab2Btn:setEnabled(true)
	elseif self.tabIdx==2 and self.tab1Btn and self.tab2Btn then
		self.tab2Btn:setEnabled(false)
		self.tab1Btn:setEnabled(true)
	end

    local cellH = 180
	local function getLenFun()
        self.shopList = self:getShopList()
        return math.ceil(#self.shopList/3)
    end
	local isMoved
	local function callFun(cell,idx,cellH)
		self:tvHandler(cell,idx,cellH)
	end
	local function callFun2(isMoved)
		isMoved = isMoved
	end
	self.tv = G_addTv2(self.bgSp, ccp(0, 40), self.layerNum, CCSizeMake(self.bgW,bgH-170-40), callFun, callFun2, cellH, nil, {childNum=3,touchNum=7,getLenFun=getLenFun})

    self:coinAndStore()

    -- 防止点穿
    G_addScale9Sp(bgSp, ccp(0, 0), "BlackAlphaBg.png", CCRect(4,4,1,1), CCSizeMake(self.bgW, G_SH), {anchorCcp=ccp(0,1),childNum=5,callFun=function ()end,layerNum=self.layerNum,touchNum=8,opacity=0})
end

function warTaleShopSD:coinAndStore() 
    if self ~= nil and self.CSNode ~= nil then
		self.CSNode:removeFromParentAndCleanup(true)
		self.CSNode = nil
	end

	self.CSNode = CCNode:create()
	self.CSNode:setPosition(0,0)
	self.bgSp:addChild(self.CSNode,3)
    local vo = warTaleVoApi:getVo()

    G_addScale9Sp(self.CSNode, ccp(0,self.bgH-30), "BlackAlphaBg.png", CCRect(4,4,1,1), CCSizeMake(self.bgW, 140), {anchorCcp=ccp(0,1),childNum=5,callFun=function ()end,layerNum=self.layerNum,touchNum=6,opacity=0})

    local storeBtnY = self.bgH - 150
    local topLbColor = ccc3(112, 55, 55)
    -- 仓库
    local function openStoreDialog()
        self:close()
        warTaleVoApi:showStoreDialog(self.layerNum+5)
    end
    local storeBtn = G_addSp(self.CSNode, ccp(60,storeBtnY), "warTale_storeBtn.png", {childNum=2,anchorCcp=ccp(0,0.5),scale=1})
    local storeLb = G_addLb(self.CSNode, ccp(100,storeBtnY), getlocal("sample_build_name_10"), G_getLS(20,18), {anchorCcp = ccp(0, 0.5),childNum=2, fColor=topLbColor})
    G_addScale9Sp(self.CSNode, ccp(60,storeBtnY), "BlackAlphaBg.png", CCRect(4,4,1,1), CCSizeMake(70, 30), {anchorCcp=ccp(0,0.5),childNum=5,callFun=openStoreDialog,layerNum=self.layerNum,touchNum=8,opacity=0})

    local pInfo = (self.tabIdx == 1) and FormatItem(warTaleVoApi:getCfg().cpCoin)[1] or FormatItem(warTaleVoApi:getCfg().csCoin)[1]
    local costItem = G_getItemIcon(pInfo, 30, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    costItem:setTouchPriority(-(self.layerNum-1)*20-8)
    costItem:setAnchorPoint(ccp(0, 0.5))
    costItem:setPosition(ccp(storeLb:getPositionX()+G_getW(storeLb)+2, storeBtnY))
    self.CSNode:addChild(costItem, 1)

    G_addLb(self.CSNode, ccp(costItem:getPositionX()+35,storeBtnY), (self.tabIdx == 1) and vo.pCoin or vo.sCoin, 20, {anchorCcp = ccp(0, 0.5),childNum=2, fColor=topLbColor})

    if self.tabIdx == 1 then
        local refreshBtnPosX = G_getLS(400, 320)
        local goldSp, refreshBtn
        local function refreshPShop()
            local function socketCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    playerVoApi:setGems(playerVoApi:getGems() - warTaleVoApi:getRefreshShopCost())
                    warTaleVoApi:updateData(sData.data)
                    local vo = warTaleVoApi:getVo()
                    vo.pShopBuyNum = {}
                    if self.tv then
                        self.shopList = self:getShopList()
                        self.tv:reloadData()
                        -- self:coinAndStore()
                    end
                    if self.tempLb and tolua.cast(self.tempLb, "CCLabelTTF") then
                        if warTaleVoApi:getRefreshShopCost() > playerVoApi:getGems() then
                            self.tempLb:setColor(G_ColorRed)
                        end
                        self.tempLb:setString((warTaleVoApi:getRefreshShopCost() == 0) and getlocal("warTale_lb6") or getlocal("fireLand_bloodNum",{warTaleVoApi:getRefreshShopCost()}))
                        if warTaleVoApi:getRefreshShopCost() == 0 then
                            goldSp:setVisible(false)
                            self.tempLb:setPositionX(refreshBtnPosX+G_getW(refreshBtn)+5)
                        else
                            goldSp:setVisible(true)
                            self.tempLb:setPositionX(goldSp:getPositionX()+G_getW(goldSp)+5)
                        end
                    end
                end
            end	
            if warTaleVoApi:getRefreshShopCost() > playerVoApi:getGems() then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("notEnoughGem"), 30, nil, true)
            else
                smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), function ()
                    socketHelper:warTaleRefreshShop(socketCallback)
                end, getlocal("dialog_title_prompt"), getlocal("warTale_lb9", {warTaleVoApi:getRefreshShopCost()}), nil, self.layerNum+1)
            end
        end
        G_addScale9Sp(self.CSNode, ccp(refreshBtnPosX,storeBtnY), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(100,40), {opacity=0,anchorCcp=ccp(0,0.5),childNum=10,callFun=refreshPShop,layerNum=self.layerNum,touchNum=9})
        refreshBtn = G_addBtn(self.CSNode, self.layerNum, ccp(refreshBtnPosX,storeBtnY), "", "warTale_refreshBtn.png", "warTale_refreshBtn.png", function ()end, {anchorCcp=ccp(0,0.5),childNum=1,touchNum=1,scale=1})
        goldSp = G_addSp(self.CSNode, ccp(refreshBtnPosX+G_getW(refreshBtn)+5, storeBtnY), "IconGold.png", {anchorCcp=ccp(0, 0.5)})
        self.tempLb = G_addWrapLb(self.CSNode, ccp(refreshBtnPosX+G_getW(refreshBtn)+5,storeBtnY), (warTaleVoApi:getRefreshShopCost() == 0) and getlocal("warTale_lb6") or getlocal("fireLand_bloodNum",{warTaleVoApi:getRefreshShopCost()}), G_getLS(20,18), 250,{anchorCcp = ccp(0, 0.5),lbType="left",lbTypeV="center",zorder=2})
        if warTaleVoApi:getRefreshShopCost() > playerVoApi:getGems() then
            self.tempLb:setColor(G_ColorRed)
        else
            self.tempLb:setColor(topLbColor)
        end

        if warTaleVoApi:getRefreshShopCost() == 0 then
            goldSp:setVisible(false)
            self.tempLb:setPositionX(refreshBtnPosX+G_getW(refreshBtn)+5)
        else
            goldSp:setVisible(true)
            self.tempLb:setPositionX(goldSp:getPositionX()+G_getW(goldSp)+5)
        end
    else
        local cfg = warTaleVoApi:getCfg()
        local refreshTimeLb = G_addWrapLb(self.CSNode, ccp(self.dialogWidth - 25,storeBtnY), getlocal("warTale_lb32",{getlocal("week_day_"..cfg.ReT[1]),cfg.ReT[2]}), G_getLS(20,18), 250,{anchorCcp = ccp(1, 0.5),hAlignment=kCCTextAlignmentRight,vAlignment=kCCVerticalTextAlignmentCenter,childNum=2})
        refreshTimeLb:setColor(topLbColor)
    end

end

function warTaleShopSD:getShopList() 
    local cfg = warTaleVoApi:getCfg()
    local vo = warTaleVoApi:getVo()
    local result = {}
    local temp1 = {}
    local temp2 = {}
    local temp3 = {}
    if self.tabIdx==1 then
        for k, v in pairs((vo.pShopList or {})) do
            cfg.pShop[v].boughtNum = vo.pShopBuyNum["i"..k] or 0
            cfg.pShop[v].key = k
            cfg.pShop[v].id = v
            if k > cfg.shopN[1] and warTaleVoApi:getShopNIsUnlocked() == false then
                table.insert(temp3,cfg.pShop[v])
            else
                if vo.pShopBuyNum["i"..k] and vo.pShopBuyNum["i"..k] >= cfg.pShop[v].num then
                    table.insert(temp1,cfg.pShop[v])
                elseif cfg.pShop[v].pReal <= vo.pCoin then
                    table.insert(result,cfg.pShop[v])
                else
                    table.insert(temp2,cfg.pShop[v])
                end
            end
        end
    else
        for k, v in pairs((vo.sShopList or {})) do
            cfg.sShop[v].tBoughtNum = math.min(vo.sShopTBuyNum[k],cfg.sShop[v].num)
            cfg.sShop[v].boughtNum = vo.sShopPBuyNum["i"..k] or 0
            cfg.sShop[v].key = k
            cfg.sShop[v].id = v
            if vo.sShopTBuyNum[k] and vo.sShopTBuyNum[k] >= cfg.sShop[v].num then
                table.insert(temp1,cfg.sShop[v])
            elseif vo.sShopPBuyNum["i"..k] and vo.sShopPBuyNum["i"..k] >= cfg.sShop[v].limit then
                table.insert(temp1,cfg.sShop[v])
            elseif cfg.pShop[v].pReal <= vo.sCoin then
                table.insert(result,cfg.sShop[v])
            else
                table.insert(temp2,cfg.sShop[v])
            end
        end
    end
    for k, v in pairs(temp2) do
        table.insert(result,v)
    end
    for k, v in pairs(temp1) do
        table.insert(result,v)
    end
    for k, v in pairs(temp3) do
        table.insert(result,v)
    end
    return result
end

function warTaleShopSD:tvHandler(cell,idx,cellH)
    local vo = warTaleVoApi:getVo()
    if self.tabIdx==1 and idx > 1 and warTaleVoApi:getShopNIsUnlocked() == false then -- 没解锁的加个遮罩
        local function showTips()
            local temp,idx = warTaleVoApi:getShopNIsUnlocked()
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("warTale_lb34", {getlocal("warTale_subName"..idx)}), 30)
        end
        local maskSp = G_addScale9Sp(cell, ccp(self.bgW/2,cellH), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(self.bgW-100, cellH-5), {anchorCcp=ccp(0.5, 1),childNum=9,callFun=showTips,layerNum=self.layerNum,touchNum=6})
        G_addSp(maskSp, getCenterPoint(maskSp), "newUI_lock.png", {anchorCcp=ccp(0.5,0.5)})
    end
    local iconSize = 75
    local lbColor = ccc3(34, 43, 61)
    local coinInfo = (self.tabIdx == 1) and FormatItem(warTaleVoApi:getCfg().cpCoin)[1] or FormatItem(warTaleVoApi:getCfg().csCoin)[1]
    for i = 1, 3, 1 do
        if self.shopList[idx*3+i] then
            local shopCfg = self.shopList[idx*3+i]
            local item = FormatItem(self.shopList[idx*3+i].citem)[1]
            local cost = self.shopList[idx*3+i].pReal
            local discount = math.floor(100*(self.shopList[idx*3+i].pShow-self.shopList[idx*3+i].pReal)/self.shopList[idx*3+i].pShow)
            local itemBg = G_addSp(cell, ccp(50+(i-1)*155,cellH), "warTale_shopBg.png", {anchorCcp=ccp(0, 1),childNum=1})
            -- 图标
            local itemIcon = G_getItemIcon(item, iconSize, true, self.layerNum)
            itemIcon:setTouchPriority(-(self.layerNum-1)*20-4)
            itemIcon:setAnchorPoint(ccp(0.5,1))
            itemIcon:setPosition(ccp(G_getW(itemBg)/2,G_getH(itemBg)-15))
            itemBg:addChild(itemIcon, 1)

            -- 数量
            local numBg = G_addScale9Sp(itemBg, ccp(itemIcon:getPositionX()+iconSize/2, itemIcon:getPositionY()-iconSize+5), "warTale_itemNumBg.png", CCRect(20,7,1,1), CCSizeMake(50, 20), {anchorCcp=ccp(1, 0),childNum=3})
            local itemNum = G_addLb(numBg, ccp(G_getW(numBg)/2, G_getH(numBg)/2), "x"..item.num, 20, {anchorCcp = ccp(0.5, 0.5), childNum=1})
            -- 名字
            -- G_addLb(itemBg, ccp(G_getW(itemBg)/2,G_getH(itemBg)-5), item.name, G_getLS(20,18), {anchorCcp = ccp(0.5, 1),childNum=2})
            -- 限购次数
            local limitNum = shopCfg.limit or shopCfg.num
            local buyLimit = G_addLb(itemBg, ccp(G_getW(itemBg)/2,itemIcon:getPositionY()-iconSize-10), getlocal("warTale_lb4",{math.max(0, limitNum - shopCfg.boughtNum), limitNum}), G_getLS(18,16), {anchorCcp = ccp(0.5, 1),childNum=2,fColor=lbColor})

            -- 总数量
            if shopCfg.limit and shopCfg.num then
                itemIcon:setPositionY(G_getH(itemBg)-5)
                numBg:setPositionY(itemIcon:getPositionY()-iconSize+5)
                buyLimit:setPositionY(itemIcon:getPositionY()-iconSize)
                G_addLb(itemBg, ccp(G_getW(itemBg)/2,buyLimit:getPositionY()-G_getH(buyLimit)-1), getlocal("warTale_lb5",{math.max(0, shopCfg.num - shopCfg.tBoughtNum),shopCfg.num}), G_getLS(18,16), {anchorCcp = ccp(0.5, 1),childNum=2,fColor=lbColor})
            end
            -- 折扣展示
            -- if discount > 0 then
            --     G_addSp(itemBg, ccp(110,132), "supplyShop_discount_1.png", {childNum=2,anchorCcp=ccp(0.5,0.5),scale=0.5})
            --     G_addLb(itemBg, ccp(115,137), "-"..discount.."%", 17, {anchorCcp = ccp(0.5, 0.5),childNum=3})
            -- end

            -- 购买按钮
            local function buy()
                local function socketCallback(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        G_dadian2("warTale_shop_"..self.tabIdx.."_"..shopCfg.id, 1)
                        FormatItem2(sData.data.reward,true,true,nil)
                        warTaleVoApi:updateData(sData.data)
                        if self.tv then
                            self.shopList = self:getShopList()
                            local recordPoint = self.tv:getRecordPoint()
                            self.tv:reloadData()
                            self.tv:recoverToRecordPoint(recordPoint)
                            self:coinAndStore()
                        end
                    end
                end	

                smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), function ()
                    socketHelper:warTaleShopBuy(self.tabIdx,shopCfg.id,shopCfg.key,socketCallback)
                end, getlocal("dialog_title_prompt"), getlocal("warTale_lb8", {item.name}), nil, self.layerNum+1)
            end
            local buyBtn = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2, G_getH(itemBg)-130), "", "warTale_shopBtn.png", "warTale_shopBtn.png", buy, {anchorCcp=ccp(0.5, 1),childNum=1,touchNum=4})
            -- 价格
            local priceLb = G_addLb(itemBg, ccp(G_getW(itemBg)/2+3,25), cost, 20, {anchorCcp = ccp(0, 0.5),childNum=2,fColor=lbColor})
            -- 货币图标
            local coinSp = G_getItemIcon(coinInfo, 30, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
            coinSp:setTouchPriority(-(self.layerNum-1)*20-1)
            coinSp:setAnchorPoint(ccp(1, 0.5))
            coinSp:setPosition(ccp(G_getW(itemBg)/2-3,priceLb:getPositionY()))
            itemBg:addChild(coinSp, 1)

            if shopCfg.limit then
                if (shopCfg.limit <= shopCfg.boughtNum) or (shopCfg.num <= shopCfg.tBoughtNum) or (vo.sCoin < cost) then
                    buyBtn:setEnabled(false)
                end
            else
                if (shopCfg.num <= shopCfg.boughtNum) or (vo.pCoin < cost) then
                    buyBtn:setEnabled(false)
                end
            end
        end
    end
end

function warTaleShopSD:tick() 
    local function refresh()
        self.shopList = self:getShopList()
        self.tv:reloadData()
        self:coinAndStore()
    end
    if G_isToday(self.openTime) == false then
        refresh()
        self.count = self.count + 1
    end
    if self.count >= 5 then
        self.openTime = base.serverTime
    end
    if G_getFormatWeekDay(base.serverTime) == 5 then
        if G_getWeeTs(base.serverTime+86400)-base.serverTime < 43199 and G_getWeeTs(base.serverTime+86400)-base.serverTime > 43196 then
            warTaleVoApi:refreshData(refresh, true)
        end
    end
end