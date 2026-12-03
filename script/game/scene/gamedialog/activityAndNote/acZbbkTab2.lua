-- 装扮宝库 商店页签
acZbbkTab2=commonDialog:new()

function acZbbkTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
	self.tabTb={}
	self.tabIndex = 1

    G_ap("public/acDouble112021/acDouble112021_2")
    G_ap("public/acDouble112022/acDouble112022Img")

    return nc
end

function acZbbkTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.verStr = ""
    local acVo = acZbbkVoApi:getAcVo()
    if acVo and acVo.appear > 1 then
        self.verStr = "_v"..acVo.appear
    end
    
    self:initTableView()

    return self.bgLayer
end

function acZbbkTab2:initTableView()
    self.shopList = acZbbkVoApi:getAcCfg("shopList")
    self.shopProp = acZbbkVoApi:getShopPropInfo()
    -- 背景图
    local bannerBg = G_addSp_noPlist(self.bgLayer, "public/acZbbk/ac_zbbk_tab2Banner"..self.verStr..".jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})
    self.bannerBg = bannerBg
    -- 页签按钮底
    G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5, bannerBg:getPositionY()-G_getH(bannerBg)), "ac_double112022_btnBg.png", CCRect(15, 5, 1, 1), CCSizeMake(G_SW, 73), {anchorCcp=ccp(0.5, 1), chilNum=0})

    local sy=G_SH-180
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local timeStr1 = acZbbkVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel").."\n"..timeStr1, fontSize, {anchorCcp=ccp(0.5, 0.5),childNum=12})

    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, sy), 5, "ac_zbbk_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{}, {acZbbkVoApi:getAcCfg("giftcard")}}, touchNum=7})

    -- 兑换券数量展示
    self:refreshItemNode()

    -- 页签按钮
    local totalTabCount = SizeOfTable(self.shopList)
    local btnW=61
	local midW=20
	local sx=G_getCenterSx(G_SW, btnW, totalTabCount, midW)

	local btnPosY = G_SH-445
	for i=1, totalTabCount do -- 总的奖励type数
		local rewardType = self.shopList[i][1].shopID -- 哪种类型

		local opacity1=self.tabIndex==i and 0 or 255
		local opacity2=self.tabIndex==i and 255 or 0
		local function clkTabFun(a,b,tag)
			if tag==self.tabIndex then
				do return end
			end
			self.tabTb[self.tabIndex][1]:setOpacity(255)
			self.tabTb[self.tabIndex][2]:setOpacity(0)

			self.tabIndex=tag
			
			self.tabTb[self.tabIndex][1]:setOpacity(0)
			self.tabTb[self.tabIndex][2]:setOpacity(255)

			self:updateUI(true)

            self:refreshCostFlag()
		end

		local btnX=sx + (i-1)*(btnW + midW)

		local picStr1 = "ac_zbbk_subTab_down_"..rewardType..".png"
        local picStr2 = "ac_zbbk_subTab_up_"..rewardType..".png"

		local btn1=G_addSp(self.bgLayer, ccp(btnX, btnPosY), picStr1, {layerNum=self.layerNum, touchNum=7, callFun=clkTabFun, anchorCcp=ccp(0.5, 0.5), tag=i, opacity=opacity1})
		local btn2=G_addSp(self.bgLayer, ccp(btnX, btnPosY), picStr2, {layerNum=self.layerNum, touchNum=7, callFun=clkTabFun, anchorCcp=ccp(0.5, 0.5), tag=i, opacity=opacity2})
		table.insert(self.tabTb, {btn1, btn2})

	end

    -- 商品信息
    self.shopData = self.shopList[self.tabIndex]
    local tvY = 10
    self.tvH = btnPosY - 45 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(G_SW, self.tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(5)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
	self.bgLayer:addChild(self.tv,1)

    -- 刷新礼券使用的勾选状态
    self:refreshCostFlag()

    -- 防止点穿
    G_addScale9Sp(self.bgLayer, ccp(0, tvY+self.tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

function acZbbkTab2:refreshCostFlag()
    if self.useCoinBg and tolua.cast(self.useCoinBg, "LuaCCScale9Sprite") then
        self.useCoinBg:removeFromParentAndCleanup(true)
        self.useCoinBg = nil
    end

    local coinType = self.shopData[1].coinType
    if coinType == 3 then
        local useCoinBg = G_addScale9Sp(self.bgLayer, ccp(0, self.itemBg:getPositionY()-G_getH(self.itemBg)/2+10), "ac_zbbk_txtBg2.png", CCRect(30,10,1,1), CCSizeMake(280, 60), {anchorCcp=ccp(0, 0.5), childNum=3, touchNum=6, layerNum=self.layerNum})
        self.useCoinBg = useCoinBg

        local checkBg
        local selSp
        local checkX = 30
        local checkY = G_getH(useCoinBg)/2

        local function refreshCostShow()
            local useCoinFlag = acZbbkVoApi:getCoinUseFlag() -- 默认使用代币
            if useCoinFlag == 0 then -- 不用礼券
                selSp:setOpacity(0)
            elseif useCoinFlag == 1 then -- 用礼券
                selSp:setOpacity(255)
            end
        end

        local function selectFun()
            local useCoinFlag = acZbbkVoApi:getCoinUseFlag() -- 默认使用代币
            -- 刷新消耗节点的展示
            if useCoinFlag == 0 then -- 没有礼券
                acZbbkVoApi:setCoinUseFlag(1)
            elseif useCoinFlag == 1 then
                acZbbkVoApi:setCoinUseFlag(0)
            end
            refreshCostShow()
        end

        checkBg = G_addSp(useCoinBg, ccp(checkX, checkY), "newUI_select2.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        selSp = G_addSp(useCoinBg, ccp(checkX, checkY), "newUI_select1.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=selectFun, touchNum=7, childNum=2})
        refreshCostShow()
        G_addWrapLb(useCoinBg, ccp(checkX+G_getW(selSp)/2+15, checkY), getlocal("ac_zbbk_lbUseCoin"), G_getLS(20, 18), 200, {anchorCcp=ccp(0, 0.5),lbType="left", childNum=2})

    end
end

function acZbbkTab2:eventHandler(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
    local eachLineNum = 4
    local cellHeight = 195
    local bgW=150
    local midW=10
    local sx=G_getCenterSx(G_SW, bgW, eachLineNum, midW)
    
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.shopData)/eachLineNum)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(G_SW, cellHeight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
		cell:autorelease()
		
        picName1 = "ac_double112022_itemBg.png"
        picName2 = "ac_double112022_shopBtn.png"
        picName3 = "ac_double112022_shopBtn.png"

        for i = 1, eachLineNum, 1 do
            local itemIndex = idx*eachLineNum+i
            local itemCfg = self.shopData[itemIndex]
            if itemCfg then
                local limitNum = itemCfg.limit -- 限购次数
                local curBuyNum = acZbbkVoApi:getShopBuyNum(self.tabIndex, itemIndex) -- 当前购买次数
                local leftBuyNum = limitNum - curBuyNum -- 剩余购买次数
                local batchBuyFlag = itemCfg.isBulk

                -- 背景
                local itemBg = G_addSp(cell, ccp(sx+(i-1)*(bgW+midW), cellHeight), "ac_double112022_itemBg.png", {anchorCcp=ccp(0.5, 1)})
                -- 折扣值
                local discount = itemCfg.showDiscount
                if discount then
                    local disBgPic = "ac_double112021_shopDiscount.png"
                    if discount <= 0.2 then
                        disBgPic = "ac_double112021_shopDiscount1.png"
                    elseif discount >= 0.2 and discount <= 0.5 then
                        disBgPic = "ac_double112021_shopDiscount2.png"
                    end
                    local disBg = G_addSp(itemBg, ccp(-3, G_getH(itemBg)), disBgPic, {anchorCcp=ccp(0, 1), childNum=3})
                    G_addLb(disBg, ccp(10, G_getH(disBg)/2), getlocal("ac_ghost_lb3", {discount*100}), 20, {anchorCcp=ccp(0, 0.5), childNum=2})
                end

                -- 图标
                local iconW = 80
                local rewardData = FormatItem(itemCfg.r)[1]
                local pic, picScale = G_getItemIcon(rewardData,iconW,true,self.layerNum)
                pic:setTouchPriority(-(self.layerNum-1)*20-2)
                pic:setAnchorPoint(ccp(0.5, 0.5))
                pic:setPosition(ccp(G_getW(itemBg)/2, G_getH(itemBg)-75))
                itemBg:addChild(pic,1)

                if rewardData.type == "p" then
                    G_showPropDetail2(rewardData.key,pic, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
                end
                G_addLb(itemBg, ccp(pic:getPositionX()+iconW/2-5, pic:getPositionY()-iconW/2+5), "x"..rewardData.num, 20, {anchorCcp=ccp(1, 0), childNum=2})

                -- 价格 （1=纯钻石，2=纯礼券，3=钻石+礼券）
                local coinType = itemCfg.coinType
                local ownPropNum = acZbbkVoApi:getAcItemNum(self.shopProp.key)
                local ownGemNum = playerVoApi:getGems()
                local coinPic = "IconGold.png"
                local price = itemCfg.price
                local lbColor = G_ColorWhite
                local coinW = 40
                local isEnough = true

                if coinType == 2 then -- 纯礼券的
                    coinPic = self.shopProp.pic
                    if ownPropNum < price then
                        isEnough = false
                    end
                else
                    if coinType == 1 then -- 纯钻石
                        if ownGemNum < price then
                            isEnough = false
                        end
                    elseif coinType == 3 then -- 钻石 + 礼券 (优先消耗礼券 1:1)
                        coinPic = self.shopProp.pic
                        if ownPropNum + ownGemNum < price then
                            isEnough = false
                        end
                    end
                end

                local nodeY = 20
                local nodeW = 0
                local costNode = CCNode:create()
                costNode:setAnchorPoint(ccp(0.5,0.5))
                itemBg:addChild(costNode, 4)
                if limitNum > 0 and leftBuyNum <= 0 then -- 售罄的
                    local lbSoldOut = G_addLb(costNode, ccp(nodeW, 0), getlocal("soldOut"), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
                    nodeW = nodeW + G_getW(lbSoldOut)
                else
                    -- 代币图标
                    local coinSp = G_addSp(costNode, ccp(nodeW, 0), coinPic, {anchorCcp=ccp(0, 0.5), childNum=1})
                    coinSp:setScale(coinW/G_getW(coinSp))
                    nodeW = nodeW + coinW
    
                    -- 代币拥有数量
                    local ownNumLb = G_addLb(costNode, ccp(nodeW, 0), price, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
                    nodeW = nodeW + G_getW(ownNumLb)
                    if isEnough == false then
                        ownNumLb:setColor(G_ColorRed)
                    end
                end
                costNode:setContentSize(CCSizeMake(nodeW,1))
                costNode:setPosition(ccp(pic:getPositionX(), nodeY))

                -- 限购次数展示
                if limitNum > 0 then
                    G_addLb(itemBg, ccp(pic:getPositionX(), 57), getlocal("ac_qgjz_lb15",{leftBuyNum,limitNum}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
                end

                -- 购买按钮
                local function btnHandler()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    local function exchangeItem(num)

                        local totalCost = price*num
                        local function reqCallFunc()
                            self:updateUI()
    
                            -- 刷新钻石数量
                            if coinType == 1 then
                                playerVoApi:setGems(playerVoApi:getGems()-totalCost)
                            end
                        
                        end
                        -- 确认购买
                        local function confirmBuy()
                            acZbbkVoApi:buyShopItem(self.tabIndex, itemIndex, num, reqCallFunc)
                        end

                        -- 确认提示
                        if coinType == 2 then
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmBuy,getlocal("dialog_title_prompt"),getlocal("ac_gpsj_lb13",{totalCost, rewardData.num*num, rewardData.name, self.shopProp.name}),nil,self.layerNum+1)
                        elseif coinType == 1 then
                            G_checkGem(totalCost,getlocal("acYcy_buyGiftPrompt",{totalCost, rewardData.num*num, rewardData.name}),self.layerNum,confirmBuy)
                        end
                    end
                    
                    if coinType == 2 then -- 消耗礼券的
                        if batchBuyFlag == 1 then -- 批量购买
                            local maxBuyNum = math.min(leftBuyNum, math.floor(ownPropNum/price))
                            self:showBatchPurchaseSD(maxBuyNum, rewardData, price, self.shopProp, 0.4, itemIndex, exchangeItem)
                        else            
                            exchangeItem(1)
                        end
                    elseif coinType == 1 then -- 钻石
                        if batchBuyFlag == 1 then -- 批量购买
                            local maxBuyNum = math.min(leftBuyNum, math.floor(ownGemNum/price))
                            self:showBatchPurchaseSD(maxBuyNum, rewardData, price, nil, 1, itemIndex, exchangeItem)
                        else            
                            exchangeItem(1)
                        end
                    elseif coinType == 3 then -- 礼券+钻石
                        -- 组合消耗的选择数量弹板
                        local function selectCallBack(num, useProp)
                            local needGemWithoutProp = num*price
                            local realCostGem = num*price
                            local costPropNum
                            if useProp == 1 then
                                realCostGem = math.max(0, needGemWithoutProp-ownPropNum)
                            end

                            local function reqCallFunc()
                                self:updateUI()
        
                                -- 刷新钻石数量
                                if realCostGem > 0 then
                                    playerVoApi:setGems(playerVoApi:getGems()-realCostGem)
                                end
                            
                            end

                            local function realBuy()
                                acZbbkVoApi:buyShopItem(self.tabIndex, itemIndex, num, reqCallFunc, useProp)
                            end

                            if realCostGem > 0 then -- 实际需要花费钻石的数量
                                G_checkGem(realCostGem,getlocal("acYcy_buyGiftPrompt",{realCostGem, num*rewardData.num, rewardData.name}),self.layerNum,realBuy)
                            else -- 只消耗礼券
                                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),realBuy,getlocal("dialog_title_prompt"),getlocal("ac_gpsj_lb13",{needGemWithoutProp, rewardData.num, rewardData.name, self.shopProp.name}),nil,self.layerNum+1)
                            end
                        end
                        local maxBuyNum = math.min(leftBuyNum, math.floor((ownPropNum+ownGemNum)/price))
                        acZbbkVoApi:showSelectNumSD(self.layerNum+1, self.tabIndex, itemIndex, maxBuyNum, selectCallBack)
                    end
                end
                local btnBuy = G_addBtn(itemBg, self.layerNum, ccp(pic:getPositionX(), 0), "", "ac_double112022_shopBtn.png", "ac_double112022_shopBtn.png", btnHandler, {anchorCcp=ccp(0.5, 0), childNum=3})
                btnBuy:setEnabled(isEnough)

                if limitNum > 0 and leftBuyNum <= 0 then -- 售罄的
                    btnBuy:setEnabled(false)
                end
            end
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

-- 批量购买弹板
function acZbbkTab2:showBatchPurchaseSD(maxBuyNum, item, eachCost, costItem, iconScale, itemIndex, confirmCallFun)
    local function selectCallBack(selectNum)
        local totalCost = selectNum*eachCost
        confirmCallFun(selectNum, totalCost)
    end

    local params = {} -- newSmall的基础参数
    params.layerNum = self.layerNum + 1
    params.titleStr = getlocal("buy")
    params.width = 540
    params.height = 450
    params.jpgBg = true

    params.dataTb = {} -- newSmall的特殊处理参数
    params.dataTb.selectCallBack = selectCallBack
    params.dataTb.item = item
    params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
    params.dataTb.selectMax = maxBuyNum
    params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
    params.dataTb.costItem = { pic = costItem and costItem.pic or "IconGold.png", num = eachCost, scale = iconScale and iconScale or 1}
    G_showSelectNumNewSD(params)
end

function acZbbkTab2:refreshItemNode()
    if self.itemBg and tolua.cast(self.itemBg, "LuaCCScale9Sprite") then
        self.itemBg:removeFromParentAndCleanup(true)
        self.itemBg = nil
    end

    local itemBg = G_addScale9Sp(self.bgLayer, ccp(G_SW-5, G_SH-360), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(108, 32), {anchorCcp=ccp(1, 1), opacity=0, childNum=3})
    self.itemBg = itemBg

    local numBg = G_addSp(itemBg, ccp(G_getW(itemBg)/2, G_getH(itemBg)/2), "item_numBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=0})
    numBg:setRotationY(180)
    local iconSize = 60

    -- 折扣券
    local shopProp = acZbbkVoApi:getShopPropInfo()
    local itemSp1, iconScale = G_getItemIcon(shopProp, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    itemSp1:setTouchPriority(-(self.layerNum-1)*20-7)
    itemSp1:setAnchorPoint(ccp(0.5, 0.5))
    itemSp1:setPosition(ccp(10, G_getH(itemBg)/2))
    itemBg:addChild(itemSp1, 1)

    local ownNum1 = acZbbkVoApi:getAcItemNum(shopProp.key)
    local itemNumLb=G_addLb(itemBg, ccp(itemSp1:getPositionX()+iconSize/2 + 5, itemSp1:getPositionY()), "x"..FormatNumber(ownNum1), 20, {anchorCcp=ccp(0,0.5), childNum=1})
end

function acZbbkTab2:updateUI(resetTvPos)
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        self:refreshItemNode()
        self.shopData = self.shopList[self.tabIndex]
        if self ~= nil and self.tv ~= nil then
            if resetTvPos == true then
                self.tv:reloadData()
            else
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acZbbkTab2:dispose()
    G_rp("public/acDouble112021/acDouble112021_2")
    G_rp("public/acDouble112022/acDouble112022Img")
    G_rj("public/acZbbk/ac_zbbk_tab2Banner"..self.verStr..".jpg")

    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end