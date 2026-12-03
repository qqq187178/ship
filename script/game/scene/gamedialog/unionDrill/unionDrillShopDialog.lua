-- 联合军演 商店
unionDrillShopDialog=commonDialog:new()

function unionDrillShopDialog:new(initData)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.initData = initData

    nc.shopBuyNums = {}
    nc.resetTime = nil
    nc.score = 0
    nc.scores1 = 0
        
    if G_isPressedPkg()==false then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
    end
    G_ap("public/supplyShop/supplyShopImages")
    return nc
end

function unionDrillShopDialog:dispose()
    G_rp("public/supplyShop/supplyShopImages")
    spriteController:removeTexture("public/unionDrill/unionDrill_vs.jpg")
    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil  
end

--设置或修改每个Tab页签
function unionDrillShopDialog:resetTab()

end

function unionDrillShopDialog:refreshData()
    self.shopBuyNums = self.initData.shop or {}
    self.resetTime = self.initData.reftime or 0
    self.score = self.initData.scores or 0
    self.scores1 = self.initData.scores1 or 0
end

--设置对话框里的tableView
function unionDrillShopDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    local bannerSp = G_addSp_noPlist(self.bgLayer, "public/unionDrill/unionDrill_shop.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=1, layerNum=self.layerNum, touchNum=5, callFun=function()end})
    self:refreshData()

    G_addWrapLb(bannerSp, ccp(10, G_getH(bannerSp)-10), getlocal("unionDrill_shopDesc"), 20, 600, {anchorCcp=ccp(0, 1),lbType="left"})
    local resBkg = G_addScale9Sp(bannerSp, ccp(0, 0), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, 36), {anchorCcp=ccp(0, 0), childNum=1, opacity=200})
    G_addSp(resBkg, ccp(10, G_getH(resBkg)*0.5), "unionDrill_coin.png", {anchorCcp=ccp(0,0.5), childNum=2, scale=0.4})
    self.coinLb=G_addLb(resBkg, ccp(55, G_getH(resBkg)*0.5-2), FormatNumber(self.score), 22, {anchorCcp=ccp(0, 0.5)})
    G_addSp(resBkg, ccp(110, G_getH(resBkg)*0.5), "unionDrill_coin2.png", {anchorCcp=ccp(0,0.5), childNum=2, scale=0.36})
    self.coin2Lb=G_addLb(resBkg, ccp(155, G_getH(resBkg)*0.5-2), FormatNumber(self.scores1), 22, {anchorCcp=ccp(0, 0.5)})

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    self.propList = unionDrillCfg.shop
    self.tvNum = math.ceil(#self.propList/4)

    self.cellWidth = G_SW-20
    self.cellHeight = 190
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_SH-G_getH(bannerSp)-80),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,0)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    base:addNeedRefresh(self)
end

function unionDrillShopDialog:refreshTv()

    self:refreshData()

    if self.bgLayer and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end

    if self.coinLb then
        self.coinLb:setString(FormatNumber(self.score))
    end
    if self.coin2Lb then
        self.coin2Lb:setString(FormatNumber(self.scores1))
    end

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function unionDrillShopDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local itemW = 80
        for i = 1, 4, 1 do
            local shopIdx = idx*4 + i
            local cellData = self.propList[shopIdx]
            if cellData then
                local costItem = FormatItem(cellData.cost)
                costItem = costItem[1]
                local limitNum = cellData.limit

                local leftNum = cellData.limit - (self.shopBuyNums[shopIdx] or 0)
                local numFlag,priceFlag = true,true
                if leftNum<=0 then
                    numFlag = false
                end
                if costItem.key=="score" and self.score<costItem.num then
                    priceFlag = false
                elseif costItem.key=="s1" and self.scores1<costItem.num then
                    priceFlag = false
                end

                local rewardTb = FormatItem(cellData.r)
                local reward = rewardTb[1]
                local price = costItem.num
                local itemW = 80

                local bgX = 90+(i - 1)*158
                local itemBg = G_addSp(cell, ccp(bgX, self.cellHeight), "supplyShop_itemBg.png", {anchorCcp=ccp(0.5, 1)})
                local icon,iconScale
                local function checkTvScroll()
                    if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                        return true
                    else
                        return false
                    end
                end
                icon,iconScale = G_getItemIcon(reward,itemW,true,self.layerNum,checkTvScroll)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0.5, 1))
                icon:setPosition(ccp(G_getW(itemBg)/2,G_getH(itemBg)-37))
                itemBg:addChild(icon)

                local numLb=GetTTFLabel("x"..FormatNumber(reward.num),20/iconScale)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setTag(88)
                numLb:setPosition(icon:getContentSize().width-5,5)
                icon:addChild(numLb)

                if reward.type == "p" then
                    G_showPropDetail2(reward.key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
                end

                -- 限购次数
                if limitNum then
                    G_addLb(itemBg, ccp(icon:getPositionX(), icon:getPositionY()-itemW-2), getlocal("ac_redbagback_lb3", {math.max(0, leftNum), limitNum}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 1), childNum=3})
                end
    
                local function buyHandler()
                    if self.bgLayer and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        if numFlag==false then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_shop_num_not_tip"),28)
                            do return end
                        end
                        if priceFlag==false then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8490"),28)
                            do return end
                        end
                        local function buyHandler(buyNum)
                            local function requestCallBack(fn,data)
                                local ret,sData=base:checkServerData(data)
                                if ret==true then
                                    if sData.data.useruniondrill then
                                        self.initData = sData.data.useruniondrill
                                        self:refreshTv()
                                        local rewardTmp = G_clone(rewardTb)
                                        for k,v in pairs(rewardTmp) do
                                            rewardTmp[k].num = v.num*buyNum
                                            G_addPlayerAward(v.type,v.key,v.id,tonumber(rewardTmp[k].num),false,true)
                                        end
                                        G_showRewardTip(rewardTmp,true)
                                    end
                                end
                            end
                            local scores = nil
                            local scores1 = nil
                            if costItem.key=="score" then
                                scores = costItem.num*buyNum
                            elseif costItem.key=="s1" then
                               scores1 = costItem.num*buyNum
                            end
                            socketHelper:unionDrillShopBuy(requestCallBack,shopIdx,scores,buyNum,scores1)
                        end
                        tenderVoApi:showSelectNumSmallDialog(self.layerNum+1,self,leftNum,buyHandler)
                    end
                end
    
                local buyBtn = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2, 0), "", "supplyShop_btn_itemBuy.png", "supplyShop_btn_itemBuy.png", buyHandler, {touchNum=2, anchorCcp=ccp(0.5, 0), childNum=1})
                if leftNum<1 then -- 达到购买上限
                    buyBtn:setEnabled(false)
                    G_addLb(buyBtn, ccp(buyBtn:getContentSize().width/2, buyBtn:getContentSize().height/2), getlocal("soldOut"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
                else
                    -- 代币图标
                    local coinSize = 36
                    local sp1 =  G_addSp(buyBtn, ccp(0,buyBtn:getContentSize().height/2), costItem.pic, {anchorCcp=ccp(0.5, 0.5), scale=coinSize/100})
                    local lb1 = G_addLb(buyBtn, ccp(0,sp1:getPositionY()), FormatNumber(price), 20, {anchorCcp=ccp(0,0.5)})
                    local mx = G_getW(buyBtn)*0.5 - (coinSize + G_getW(lb1)+5)*0.5-5
                    sp1:setPositionX(mx+coinSize*0.5)
                    lb1:setPositionX(G_getPx(sp1)+coinSize*0.5)

                    if costItem.key=="score" and self.score<price then
                        lb1:setColor(ccc3(249, 78 , 65))
                        buyBtn:setEnabled(false)
                    elseif costItem.key=="s1" and self.scores1<price then
                       lb1:setColor(ccc3(249, 78 , 65))
                        buyBtn:setEnabled(false)
                    end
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

function unionDrillShopDialog:tick()
    if self.resetTime and self.refreshFlag~=true and base.serverTime>=self.resetTime then
        self.refreshFlag = true
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.useruniondrill then
                    self.initData = sData.data.useruniondrill
                    self:refreshTv()
                end
            end
        end
        socketHelper:unionDrillShopInit(requestCallBack)
    end
end

