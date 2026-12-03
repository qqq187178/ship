-- 幸运采购 商店页签
acXycgTab2=commonDialog:new()

function acXycgTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    
    G_ap("public/supplyShop/supplyShopImages")

    return nc
end 

function acXycgTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acXycgTab2:initTableView()
    -- banner
    local bkg = G_addSp_noPlist(self.bgLayer,"public/acXycg/ac_xycg_tab2Banner.jpg",ccp(G_SW/2,G_SH-80),{anchorCcp=ccp(0.5,1),childNum=0})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-80), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW-10, 310), {anchorCcp=ccp(0.5,1), childNum=1, layerNum=self.layerNum,touchNum=5, opacity=0})

    -- 活动时间
    local timeBg = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-190), "ac_xycg_timeBg.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
    local timeLbY = G_SH-190
    local timeStr = acXycgVoApi:getTimeStr()
    G_addLb(timeBg, getCenterPoint(timeBg), timeStr, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-52, timeBg:getPositionY()), 4, "ac_xycg_info",{touchNum=6, childNum=4, paramTb={{}, {}}})

    -- 描述信息
    local descBg = G_addSp(self.bgLayer, ccp(G_SW, G_SH-242), "ac_xycg_txtBg.png" , {anchorCcp=ccp(1, 1), childNum=1})
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(G_getW(descBg)-45, G_getH(descBg)-17),getlocal("ac_xycg_lb_tab2Desc"),G_getLS(20,18),kCCTextAlignmentLeft, G_ColorBlack)
	desTv:setAnchorPoint(ccp(0,0))
	desTv:setPosition(ccp(40, 12))
	descBg:addChild(desTv)
	desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
	desTv:setMaxDisToBottomOrTop(20)	

    -- 积分值
    self.coinInfo = acXycgVoApi:getCoinInfo()
    local iconSize = 40
    local itemIcon = G_getItemIcon(self.coinInfo, iconSize, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    itemIcon:setAnchorPoint(ccp(0.5, 0.5))
    itemIcon:setPosition(190, -42)
    descBg:addChild(itemIcon,4)
    
    local ownNum = acXycgVoApi:getCoinNum()
    self.coinNumLb = G_addLb(descBg, ccp(itemIcon:getPositionX()+iconSize/2+5, itemIcon:getPositionY()), FormatNumber(ownNum), G_getLS(20,18), {anchorCcp=ccp(0, 0.5), fColor=G_ColorBlack})

    -- 商品TV
    self.shopData = acXycgVoApi:getShopInfo()

    local tvY = 10
    local tvH = G_SH - 390 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tvShop = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_SW, tvH), nil)
    self.tvShop:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.tvShop:setAnchorPoint(ccp(0, 0))
    self.tvShop:setPosition(ccp(0, tvY))
    self.tvShop:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tvShop, 1)

end

function acXycgTab2:eventHandler(handler,fn,idx,cel)
    local eachLineItemNum = 4
    local cellHeight = 180
    if fn=="numberOfCellsInTableView" then
        return math.ceil(#self.shopData/4)
    elseif fn=="tableCellSizeForIndex" then

        return CCSizeMake(G_SW,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        for i = 1, 4, 1 do
            local shopIdx = idx*eachLineItemNum + i
            local shopInfo = self.shopData[shopIdx]
            if shopInfo then

                local bgX = 85+(i - 1)*158
                local itemBg = G_addSp(cell, ccp(bgX, cellHeight), "supplyShop_itemBg.png", {anchorCcp=ccp(0.5, 1)})
                -- 折扣值
                local discountNum = 1
                if discountNum < 1 then
                    -- 折扣背景
                    local discountType = supplyShopVoApi:getDiscountTypeByValue(discountNum)
                    local spStr = "supplyShop_discount_"..discountType..".png"
                    local zheBg = G_addSp(itemBg, ccp(-5, G_getH(itemBg) - 15), spStr, {anchorCcp=ccp(0, 1)})
    
                    -- 折扣值
                    local disPer = 1 - discountNum
                    G_addLb(zheBg, ccp(10, G_getH(zheBg)/2), "-"..getlocal("ac_ghost_lb3", {disPer * 100}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
                end

                -- 道具图标
                local shopCfg = shopInfo.cfg
                local buyNum = shopInfo.buyNum
                local itemInfo = FormatItem(shopCfg.r)[1]
                local itemW = 80
                local price = shopCfg.cost
                
                local icon,iconScale
                local function checkTvScroll()
                    if self.tvShop:getScrollEnable() == true and self.tvShop:getIsScrolled() == false then
                        return true
                    else
                        return false
                    end
                end
                icon,iconScale = G_getItemIcon(itemInfo,itemW,true,self.layerNum,checkTvScroll)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0.5, 1))
                icon:setPosition(ccp(G_getW(itemBg)/2,G_getH(itemBg)-37))
                itemBg:addChild(icon)

                local numLb=GetTTFLabel("x"..FormatNumber(itemInfo.num),20/iconScale)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setTag(88)
                numLb:setPosition(icon:getContentSize().width-5,5)
                icon:addChild(numLb)

                if itemInfo.type == "p" then
                    G_showPropDetail2(itemInfo.key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
                end

                -- 限购次数
                if shopCfg.limit then
                    G_addLb(itemBg, ccp(icon:getPositionX(), icon:getPositionY()-itemW-2), getlocal("ac_redbagback_lb3", {math.max(0, shopCfg.limit-buyNum), shopCfg.limit}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 1), childNum=3})
                end
    
                -- 购买按钮
                local function buyFunc(tag, object)
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    local ownCoinNum = acXycgVoApi:getCoinNum()
                    
                    local function sureToBuy(selectNum)
                        local needCoinNum=price*selectNum
                        if needCoinNum > ownCoinNum then
                            -- G_showTipsDialog(getlocal("ac_qcbs_ybjhwjbzygjt"))
                        else
                            local function secondConfirm()
                                local function reqCallback(fn,data)
                                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
                                        self:updateUI()
                                    end
                                end
                                acXycgVoApi:exchangeItem(tag, selectNum, reqCallback)
                            end

                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),secondConfirm,getlocal("dialog_title_prompt"),getlocal("supplyShop_lb2",{needCoinNum, self.coinInfo.name}),nil,self.layerNum+1) 

                        end
                    end
                    local maxBuyNum = math.floor(ownCoinNum/price)
                    if shopCfg.limit then
                        maxBuyNum = math.min(math.floor(ownCoinNum/price), shopCfg.limit-buyNum)
                    end
                    local params = {} -- newSmall的基础参数
                    params.layerNum = self.layerNum + 1
                    params.titleStr = " "
                    params.width = 540
                    params.height = 500
                    params.jpgBg = true
            
                    params.dataTb = {} -- newSmall的特殊处理参数
                    params.dataTb.selectCallBack = sureToBuy
                    params.dataTb.item = itemInfo
                    params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
                    params.dataTb.selectMax = maxBuyNum
                    params.dataTb.selectMin = 1
                    params.dataTb.costItem = {pic = self.coinInfo.pic, num = price, scale=0.4}
                    G_showSelectNumNewSD(params)
                end
    
                local buyBtn = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2, 0), "", "supplyShop_btn_itemBuy.png", "supplyShop_btn_itemBuy.png", buyFunc, {touchNum=2, anchorCcp=ccp(0.5, 0), childNum=1, tag=shopCfg.index})
                if shopCfg.limit and buyNum >= shopCfg.limit then -- 达到购买上限
                    buyBtn:setEnabled(false)
                    G_addLb(buyBtn, ccp(buyBtn:getContentSize().width/2, buyBtn:getContentSize().height/2), getlocal("soldOut"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
                else
                    -- 代币图标
                    local coinSize = 40
                    local sp1 =  G_addSp(buyBtn, ccp(60,buyBtn:getContentSize().height/2), self.coinInfo.pic, {anchorCcp=ccp(0.5, 0.5), scale=coinSize/100})
                    local ownCoinNum = acXycgVoApi:getCoinNum()

                    local lb1 = G_addLb(buyBtn, ccp(sp1:getPositionX()+coinSize*0.5,sp1:getPositionY()), FormatNumber(price), 20)
                    if ownCoinNum < price then
                        lb1:setColor(ccc3(249, 78 , 65))
                        buyBtn:setEnabled(false)
                    end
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

function acXycgTab2:updateUI()
    if self.tvShop then
        self.shopData = acXycgVoApi:getShopInfo()
        local recordPoint=self.tvShop:getRecordPoint()
        self.tvShop:reloadData()
        self.tvShop:recoverToRecordPoint(recordPoint)
    end
    if self.coinNumLb and tolua.cast(self.coinNumLb, "CCLabelTTF") then
        local ownNum = acXycgVoApi:getCoinNum()
        self.coinNumLb:setString(FormatNumber(ownNum))
    end
end

function acXycgTab2:dispose()
    G_rj("public/acXycg/ac_xycg_tab2Banner.jpg")
    G_rp("public/supplyShop/supplyShopImages")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end