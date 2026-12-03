-- 活动 汤圆抽奖 第3页 商店
acTycjDialogTab3={}
function acTycjDialogTab3:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    G_ap("public/acDouble112022/acDouble112022Img")
	return nc
end

function acTycjDialogTab3:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initContent()
	return self.bgLayer
end

function acTycjDialogTab3:initContent()

    self.contentBg = CCLayer:create()
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 1)

    local bgStr = "public/acTycj/acTycj_shopBg.jpg"
    local vo=acTycjVoApi:getAcVo()
    local itemX = 530
    if vo and vo.appear >= 2 then
        bgStr = "public/acTycj/acTycj_v2_shopBg.jpg"
        itemX = 70
    end
    local bkgSp=G_addSp_noPlist(self.contentBg, bgStr, ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})
        
    self.shopProp = acTycjVoApi:getShopProp()
    local costItemSp = G_addItem(self.contentBg, self.layerNum, ccp(itemX, G_SH-340), 55, self.shopProp, {isHideInfoPanelNum=true, isNoBg=true,isShowNum=false,childNum=3,anchorCcp=ccp(1,0.5)})
    self.coinNumLb = G_addLb(self.contentBg, ccp(G_getPx(costItemSp)+30, G_getPy(costItemSp)-3), FormatNumber(acTycjVoApi:getShopPropNum()), 22, {anchorCcp=ccp(0.5,0.5),childNum=2})
    G_addScale9Sp(self.contentBg, ccp(G_getPx(costItemSp)-25,G_getPy(self.coinNumLb)), "BlackBg.png", CCRect(2,2,1,1), CCSizeMake(110,25), {anchorCcp=ccp(0,0.5), childNum=1, opacity=125})

    self.tvCellH=190
    self.cfg=acTycjVoApi:getCfg("shopList")
    self.tvNum=math.ceil(SizeOfTable(self.cfg)/4)
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-80-G_getH(bkgSp)),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,0)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acTycjDialogTab3:eventHandler(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
    local eachLineNum = 4
    local cellHeight = self.tvCellH
    local bgW=150
    local midW=10
    local sx=G_getCenterSx(G_SW, bgW, eachLineNum, midW)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        return CCSizeMake(G_SW,self.tvCellH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        picName1 = "ac_double112022_itemBg.png"
        picName2 = "ac_double112022_shopBtn.png"
        picName3 = "ac_double112022_shopBtn.png"

        for i = 1, eachLineNum, 1 do
            local itemIndex = idx*eachLineNum+i
            local itemCfg = self.cfg[itemIndex]
            if itemCfg then
                local limitNum = itemCfg.buyLimit -- 限购次数
                local leftBuyNum = acTycjVoApi:getShopLeftNum(itemIndex) -- 剩余购买次数
                local batchBuyFlag = 1

                -- 背景
                local itemBg = G_addSp(cell, ccp(sx+(i-1)*(bgW+midW), cellHeight), "ac_double112022_itemBg.png", {anchorCcp=ccp(0.5, 1)})
                -- -- 折扣值
                -- local discount = itemCfg.showDiscount
                -- if discount then
                --     local disBgPic = "ac_double112021_shopDiscount.png"
                --     if discount <= 0.2 then
                --         disBgPic = "ac_double112021_shopDiscount1.png"
                --     elseif discount >= 0.2 and discount <= 0.5 then
                --         disBgPic = "ac_double112021_shopDiscount2.png"
                --     end
                --     local disBg = G_addSp(itemBg, ccp(-3, G_getH(itemBg)), disBgPic, {anchorCcp=ccp(0, 1), childNum=3})
                --     G_addLb(disBg, ccp(10, G_getH(disBg)/2), getlocal("ac_ghost_lb3", {discount*100}), 20, {anchorCcp=ccp(0, 0.5), childNum=2})
                -- end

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
                local coinType = 3
                local ownPropNum = acTycjVoApi:getShopPropNum()
                local ownGemNum = playerVoApi:getGems()
                local coinPic = "IconGold.png"
                local price = itemCfg.price
                local lbColor = G_ColorWhite
                local coinW = 40
                local isEnough = true

                if coinType == 2 then -- 纯礼券的
                    if ownPropNum < price then
                        isEnough = false
                    end
                else
                    if coinType == 1 then -- 纯钻石
                        if ownGemNum < price then
                            isEnough = false
                        end
                    elseif coinType == 3 then -- 钻石 + 礼券 (优先消耗礼券 1:1)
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
                if limitNum and limitNum > 0 and leftBuyNum <= 0 then -- 售罄的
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
                if limitNum and limitNum > 0 then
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
                            acTycjVoApi:requestShopBuy(reqCallFunc,itemIndex,num,totalCost)
                        end

                        -- 确认提示
                        if coinType == 2 then
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmBuy,getlocal("dialog_title_prompt"),getlocal("ac_gpsj_lb13",{totalCost, rewardData.num*num, rewardData.name, self.shopProp.name}),nil,self.layerNum+1)
                        elseif coinType == 1 then
                            G_checkGem(totalCost,getlocal("acYcy_buyGiftPrompt",{totalCost, rewardData.num*num, rewardData.name}),self.layerNum,confirmBuy)
                        end
                    end
                    ownPropNum = acTycjVoApi:getShopPropNum()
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
                                acTycjVoApi:requestShopBuy(reqCallFunc,itemIndex,num,realCostGem,useProp)
                            end

                            if realCostGem > 0 then -- 实际需要花费钻石的数量
                                G_checkGem(realCostGem,getlocal("acYcy_buyGiftPrompt",{realCostGem, num*rewardData.num, rewardData.name}),self.layerNum,realBuy)
                            else -- 只消耗礼券
                                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),realBuy,getlocal("dialog_title_prompt"),getlocal("ac_gpsj_lb13",{needGemWithoutProp, num*rewardData.num, rewardData.name, self.shopProp.name}),nil,self.layerNum+1)
                            end
                        end
                        local maxBuyNum
                        if leftBuyNum then
                            maxBuyNum = math.min(leftBuyNum, math.floor((ownPropNum+ownGemNum)/price))
                        else
                            maxBuyNum = 99
                        end
                        require "luascript/script/game/gamemodel/activity/acZbbkVoApi"
                        local titleStr = getlocal("acTycj_btnStr3")
                        local vo=acTycjVoApi:getAcVo()
                        if vo and vo.appear >= 2 then
                            titleStr = getlocal("acTycj_v"..vo.appear.."_btnStr3")
                        end
                        acZbbkVoApi:showSelectNumSD(self.layerNum+1, self.tabIndex, itemIndex, maxBuyNum, selectCallBack, itemCfg, 1, self.shopProp, ownPropNum, titleStr)
                    end
                end
                local btnBuy = G_addBtn(itemBg, self.layerNum, ccp(pic:getPositionX(), 0), "", "ac_double112022_shopBtn.png", "ac_double112022_shopBtn.png", btnHandler, {anchorCcp=ccp(0.5, 0), childNum=3})
                btnBuy:setEnabled(isEnough)

                if limitNum and limitNum > 0 and leftBuyNum <= 0 then -- 售罄的
                    btnBuy:setEnabled(false)
                end
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

-- 批量购买弹板
function acTycjDialogTab3:showBatchPurchaseSD(maxBuyNum, item, eachCost, costItem, iconScale, itemIndex, confirmCallFun)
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

function acTycjDialogTab3:updateUI()
    if self.parent:checkCanRefresh() == false then
        do return end
    end
    if self.contentBg and G_isNull(self.contentBg) == true then
        do return end
    end
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    if self.coinNumLb and G_isNull(self.coinNumLb) == false then
        self.coinNumLb:setString(FormatNumber(acTycjVoApi:getShopPropNum()))
    end
end

function acTycjDialogTab3:tick()
    if self.parent:checkCanRefresh() == false then
        do return end
    end
    if self.contentBg and G_isNull(self.contentBg) == true then
        do return end
    end
    if self.coinNumLb and G_isNull(self.coinNumLb) == false then
        self.coinNumLb:setString(FormatNumber(acTycjVoApi:getShopPropNum()))
    end
end


function acTycjDialogTab3:dispose()

	if self.bgLayer and G_isNull(self.bgLayer) == false then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
    G_rp("public/acDouble112022/acDouble112022Img")
end
