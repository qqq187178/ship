-- 杂货铺 市集界面
acZhpTab1=commonDialog:new()

local acZhpV1ShopOffsetY = 70
local acZhpV1SellItemNodeOffsetY = 45
local acZhpV1ShopBtnTopY = 240

function acZhpTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    nc.showType = 1 -- 默认展示酒庄 2=集市

    return nc
end

function acZhpTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.myCode = acZhpVoApi:getSelfCode() -- 自己的分享码
    self.curShopCode = acZhpVoApi:getCurZHPCode() -- 当前商店对应的分享码
    self.shopInfo = nil -- 当前需要展示的商店信息
    self.refreshWt = acZhpVoApi:getWT() -- 当天的刷新时间

    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.picTV = G_addTv(self.bgLayer, ccp(9999,0), self.layerNum, CCSizeMake(G_SW, G_SH-80), callFun, callFun2, G_SH-80, 1)
    self.picTV:setTableViewTouchPriority(-(layerNum - 1) * 20 - 1)
    self:initTableView()

    return self.bgLayer
end

function acZhpTab1:tvHandler(cell,idx,cellH)
    local acAppear = acZhpVoApi:getAppear()
    local bgY = self:getBgY()
    G_addSp_noPlist(cell, "public/acZhp/acZhpV"..acAppear.."_bkg2.jpg", ccp(G_SW/2, bgY), {anchorCcp=ccp(0.5, 1), childNum=1, {childNum=1}})
    return cell
end

function acZhpTab1:initTableView()
    self:reqShopData(self.curShopCode)
end

-- 根据分享码拉取杂货铺数据
function acZhpTab1:reqShopData(code, contentType)
    -- 判断这个分享码是不是过期的
    local reqCode = code
    if code and code ~= self.myCode then
        local lastShopRT = acZhpVoApi:getLastShopRTime()
        if lastShopRT and G_getWeeTs(base.serverTime) ~= lastShopRT then
            reqCode = self.myCode
        end
    end
    local function callFunc(rData)
        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
            self.shopInfo = rData
            self:refreshItemNode()
            local acAppear = acZhpVoApi:getAppear()
            if acAppear == 3 or acAppear ==  4 then
                self:ver3Item(0)
            end
            acZhpVoApi:setCurZHPCode(reqCode)
            self.curShopCode = acZhpVoApi:getCurZHPCode()
            self:removeShopContent()
            self:removeSellContent()

            if contentType == 1 then -- 展示商店的数据
                self:addShopContent()
                local acAppear = acZhpVoApi:getAppear()
                if acAppear == 3 or acAppear ==  4 then
                    self:ver3Item(1)
                end
            else -- 杂货铺收购的展示部分
                self:addSellContent()
            end
        end
    end
    if reqCode == self.myCode then
        acZhpVoApi:getZhpInfo(nil, callFunc)
    else 
        acZhpVoApi:getZhpInfo(reqCode, callFunc)
    end
end

-- 出售的部分
function acZhpTab1:addSellContent()
    self.picTV:setPositionX(9999)
    local acAppear = acZhpVoApi:getAppear()
    local sellBg = G_addSp_noPlist(self.bgLayer, "public/acZhp/acZhpV"..acAppear.."_bkg1.jpg", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=3})
    self.sellBg = sellBg
    local bgH = G_getH(self.sellBg)
    local isSelfShop = (self.myCode == self.curShopCode) -- 当前是不是自己的杂货铺
    local sellPropInfo = acZhpVoApi:getSellPropInfo() -- 可以出售的道具信息
    local shopPropInfo = acZhpVoApi:getShopPropInfo() -- 商店代币
    local ownPropNum = acZhpVoApi:getAcItemNum(sellPropInfo.key)
    local sellLimit = acZhpVoApi:getAcCfg("sellLimit")
    local curSellNum = self.shopInfo.selln -- 当前杂货铺已经收购的数量
    local canSellMaxNum = math.min(sellLimit-curSellNum, ownPropNum)
    local ownerName = self.shopInfo.nickname

    local titleStr
    if isSelfShop == true then
        titleStr = getlocal("ac_zhpV"..acAppear.."_shopTitleSelf")
        
        local function btnHandler(tag,object)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            acZhpVoApi:showShareSD(self.layerNum+1)
        end
        -- 分享按钮
        local shareBtn = G_addBtn(sellBg,self.layerNum,ccp(G_getW(sellBg)-40,bgH-165),nil,"ac_zhpV2_btnShare.png","ac_zhpV2_btnShare.png",btnHandler,{anchorCcp=ccp(0.5, 0.5)})

        local function showCollectBtn()
            -- 钱袋
            local function btnHandler(tag,object)
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local function callBack()
                    self:removeSellContent()
                    self:addSellContent()
                    self:refreshItemNode()
                    local acAppear = acZhpVoApi:getAppear()
                    if acAppear == 3 or acAppear ==  4 then
                        self:ver3Item(0)
                    end
                end
                acZhpVoApi:showRecordSD(self.layerNum+1, callBack)
            end
            local bagPos = ccp(185,bgH-317)
            if acAppear == 2 then
                bagPos = ccp(80,bgH-350)
            end
            if acAppear == 3 or acAppear ==  4 then
                bagPos = ccp(75,bgH-360)
            end
            local bagBtnPic = acZhpVoApi:checkBeerBagCanReward() == true and "ac_zhpV"..acAppear.."_collectFull.png" or "ac_zhpV"..acAppear.."_collectEmpty.png"
            local bagBtn = G_addBtn(sellBg,self.layerNum,bagPos,nil,bagBtnPic,bagBtnPic,btnHandler,{anchorCcp=ccp(0.5, 0.5)})
            if acZhpVoApi:checkBeerBagCanReward() == true then
                local redSp = G_addSp(bagBtn, ccp(G_getW(bagBtn)-3, G_getH(bagBtn)-3), "newNumBg.png", {noTouch=true,
                anchorCcp=ccp(0.5, 0.5)})
            end
        end
        if acZhpVoApi:getBeerBagData() == nil then
            acZhpVoApi:getRecord(showCollectBtn)
        else
            showCollectBtn() 
        end
    else
        titleStr = getlocal("ac_zhpV"..acAppear.."_shopTitleOther", {ownerName})
        -- 返回按钮（回到自己的杂货铺）
        local function retHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            self:reqShopData()
        end
        local retBtn = G_addBtn(sellBg,self.layerNum,ccp(G_getW(sellBg),bgH-185),"","ac_zhpV2_btnRet.png","ac_zhpV2_btnRet.png",retHandler,{anchorCcp=ccp(1, 0.5)})
    end
    -- 杂货铺标题
    local titleLb = G_addLb(sellBg, ccp(G_getW(self.sellBg)/2, bgH - 154), titleStr, G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorWhite})
    if acAppear == 3 or acAppear ==  4 then
        titleLb:setPositionX(140)
        titleLb:setPositionY(bgH - 164)
        if acAppear ==  4 then
            titleLb:setPositionY(bgH - 174)
        end
    elseif acAppear == 2 then
        titleLb:setPosition(145,bgH-162)
    end

    -- 出售价格的展示
    local sellItemIcon = nil
    if acAppear == 2 then
        sellItemIcon = CCSprite:createWithSpriteFrameName("ac_zhp_beerBox.png")
    else
        sellItemIcon = G_getItemIcon(sellPropInfo, 100, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    end
    sellItemIcon:setAnchorPoint(ccp(0.5, 1))
    sellItemIcon:setPosition(105, bgH - 298)
    if acAppear == 2 then
        sellItemIcon:setAnchorPoint(ccp(0.5, 0.5))
        sellItemIcon:setPosition(80, bgH - 425)
    end
    if acAppear == 3 or acAppear ==  4 then
        sellItemIcon:setPosition(70, bgH - 380)
    end
    sellBg:addChild(sellItemIcon, 1)

    local sellDescLb = G_addWrapLb(sellBg, ccp(sellItemIcon:getPositionX(),sellItemIcon:getPositionY()-G_getH(sellItemIcon)+5), getlocal("ac_zhpV"..acAppear.."_lb_priceToday"), G_getLS(20,15), G_getLS(150,100),{anchorCcp=ccp(0.5, 1),lbType="center",fColor=G_ColorWhite})

    local shopItemIcon = G_getItemIcon(shopPropInfo, 40, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    shopItemIcon:setAnchorPoint(ccp(1, 0.5))
    shopItemIcon:setPosition(sellItemIcon:getPositionX(), sellDescLb:getPositionY()-G_getH(sellDescLb)-25)
    sellBg:addChild(shopItemIcon, 1)

    local priceLb = G_addLb(sellBg, ccp(shopItemIcon:getPositionX() + 5, shopItemIcon:getPositionY()), self.shopInfo.price, G_getLS(20,18), {anchorCcp=ccp(0, 0.5), fColor=G_ColorWhite})
    
    if acAppear == 3 or acAppear ==  4 then
        sellDescLb:setColor(G_ColorBlack)
        priceLb:setColor(G_ColorBlack)
    elseif acAppear == 2 then
        sellDescLb:setPosition(80,bgH-486)
        shopItemIcon:setPosition(80,bgH-530)
        priceLb:setPosition(80,bgH-530)
    end
    -- 按钮响应事件
    local function btnClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 3 then -- 集市
            self.showType = 2
            self:removeSellContent()
            self:addShopContent()
            self:refreshItemPos()
            if acAppear == 3 or acAppear ==  4 then
                self:ver3Item(1)
            end
        elseif tag == 4 then -- 串门
            local function inputCallBack(code)
                if code and code ~= "" then
                    self:reqShopData(code)
                end
            end
            acZhpVoApi:showVisitSD(self.layerNum+1, inputCallBack)
        elseif tag == 5 then -- 选出售数量
            local canSellNum = sellLimit-curSellNum
            -- 自己没有零件
            if ownPropNum <= 0 then -- 自己没有道具了
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zhp_lb_tipsNoSellItem", {sellPropInfo.name}),30)
                do return end
            elseif canSellNum <= 0 then -- 出售次数达到上限
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zhpV"..acAppear.."_lb_sellLimit"),30)
                do return end
            end

            local function selectCallback(selectNum)
                if selectNum and selectNum > 0 then
                    local function reqCallFunc()
                        self:reqShopData(self.curShopCode)
                    end
                    acZhpVoApi:sellProp(selectNum, self.shopInfo.price, self.curShopCode, reqCallFunc)
                end
            end            
            acZhpVoApi:showSelectSellNumSD(self.shopInfo.price, canSellMaxNum, self.layerNum+1, selectCallback)
        end

    end

    -- 集市按钮
    local shopBtn, _, shopBtnLb = G_addBtn(sellBg,self.layerNum,ccp(355,bgH-625),getlocal("ac_zhpV"..acAppear.."_lb_btnShop"),"ac_zhpV2_btnShop.png","ac_zhpV2_btnShop.png",btnClick,{anchorCcp=ccp(0.5, 0.5), tag=3})
    if shopBtnLb then
        shopBtnLb:setPositionY(33)
        shopBtnLb:setColor(G_ColorBlack)
    end


    -- 串门按钮
    local visitBtn, _, visitBtnLb = G_addBtn(sellBg,self.layerNum,ccp(485,bgH-625),getlocal("ac_zhpV"..acAppear.."_lb_visit"),"ac_zhpV2_btnShop.png","ac_zhpV2_btnShop.png",btnClick,{anchorCcp=ccp(0.5, 0.5), tag=4})
    if visitBtnLb then
        visitBtnLb:setPositionY(33)
        visitBtnLb:setColor(G_ColorBlack)
    end

    -- 出售按钮
    local sellBtn, sellMenu = G_addBtn(sellBg,self.layerNum,ccp(G_getW(sellBg)/2, G_is5x(bgH-920, bgH-850)),getlocal("ac_zhpV"..acAppear.."_lb_btnSell"),"newUI_btn8.png","newUI_btn8.png",btnClick,{anchorCcp=ccp(0.5, 0), tag=5})

    -- 限售次数进度条
    AddProgramTimer(sellBg, ccp(G_getW(sellBg)/2,sellMenu:getPositionY() + G_getH(sellBtn) + 25), 101, 102, "", "ac_zhpV2_proBg.png", "ac_zhpV2_pro.png", 103, nil, nil, nil, G_getLS(20, 16))
    local timerSprite = tolua.cast(sellBg:getChildByTag(101), "CCProgressTimer")
    local proBg = tolua.cast(sellBg:getChildByTag(103), "CCSprite")
    local timerLabel = G_addWrapLb(proBg, ccp(0, G_getH(proBg)+5), "", G_getLS(20,16), 580,{anchorCcp=ccp(0, 0),lbType="left",fColor=ccc3(243, 220, 175)})
    timerSprite:setPercentage(math.min(curSellNum/sellLimit*100,100))
    if curSellNum >= sellLimit then
        timerLabel:setString(getlocal("ac_zhpV"..acAppear.."_lb_sellLimit"))
    else
        timerLabel:setString(getlocal("ac_zhpV"..acAppear.."_lb_sellLeft", {sellLimit-curSellNum, sellPropInfo.name}))
    end
end

function acZhpTab1:removeSellContent()
    self.picTV:setPositionX(0)
    if self.sellBg and tolua.cast(self.sellBg, "LuaCCScale9Sprite") then
        self.sellBg:removeFromParentAndCleanup(true)
        self.sellBg = nil
    end
end

function acZhpTab1:getBgY()
    local bgY = G_is5x(G_SH-80, G_SH-80+120)
    -- if acAppear == 1 then
    --     bgY = G_is5x(G_SH-80, G_SH-80+120)
    -- else
    --     bgY = G_is5x(G_SH-80, G_SH-80+110)
    -- end
    return bgY
end

-- 购买的部分
function acZhpTab1:addShopContent()
    self.picTV:setPositionX(0)
    local acAppear = acZhpVoApi:getAppear()
    local shopContentOffsetY = acAppear == 1 and acZhpV1ShopOffsetY or 0
    local bgY = self:getBgY()
    local shopBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, bgY), "BlackAlphaBg.png", CCRect(9,9,1,1), CCSizeMake(G_SW, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=3, opacity=0, layerNum=self.layerNum, touchNum=2})
    self.shopBg = shopBg
    local bgH = G_getH(shopBg)
    local isSelfShop = (self.myCode == self.curShopCode) -- 当前是不是自己的杂货铺
    local shopPropInfo = acZhpVoApi:getShopPropInfo() -- 商店代币
    local ownCoinNum = acZhpVoApi:getAcItemNum(shopPropInfo.key)
    local shopWT = self.shopInfo.dt
    local ownerName = self.shopInfo.nickname
    
    local titleStr
    if isSelfShop == true then
        titleStr = getlocal("ac_zhpV"..acAppear.."_shop1TitleSelf")
    else
        titleStr = getlocal("ac_zhpV"..acAppear.."_shop1TitleOther", {ownerName})
    end
    -- 集市标题
    local titleBgY = G_is5x(bgH, bgH-(bgY-bgH)+15)
    local nameStr = "ac_zhp_nameBg.png"
    if acAppear == 3 or acAppear ==  4 then
        nameStr = "ac_zhpV"..acAppear.."_nameBg.png"
    end
    local titleBg = G_addSp(shopBg, ccp(G_getW(shopBg)/2, titleBgY), nameStr, {anchorCcp=ccp(0.5, 1)})
    local titleLb = G_addWrapLb(titleBg, ccp(G_getW(titleBg)/2, 40), titleStr, G_getLS(22,16), 270,{anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center"})
    
    if acAppear == 3 or acAppear ==  4 then
        titleBg:setPositionX(140)
        titleLb:setPositionY(30)
    else
        titleBg:setPositionX(140)
        titleLb:setPositionY(35)
        titleBg:setOpacity(0)
    end
    
    -- 按钮响应事件
    local function btnClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 6 then -- 杂货铺
            self.showType = 1
            self:removeShopContent()
            self:addSellContent()
            self:refreshItemPos()
            if acAppear == 3 or acAppear ==  4 then
                self:ver3Item(0)
            end
        elseif tag == 7 then -- 串门
            local function inputCallBack(code)
                if code and code ~= "" then
                    self:reqShopData(code)
                end
            end
            acZhpVoApi:showVisitSD(self.layerNum+1, inputCallBack)
        end
    end

    local shopBtnY = bgH - 385
    if acAppear == 1 then
        shopBtnY = bgH - acZhpV1ShopBtnTopY
    end

    -- 杂货铺按钮
    local sellBtn, _, sellBtnLb = G_addBtn(shopBg,self.layerNum,ccp(385,shopBtnY),getlocal("ac_zhpV1_lb_btnShop"),"ac_zhpV2_btnShop.png","ac_zhpV2_btnShop.png",btnClick,{anchorCcp=ccp(0.5, 0.5), tag=6, touchNum=4})
    if sellBtnLb then
        sellBtnLb:setPositionY(33)
        sellBtnLb:setColor(G_ColorBlack)
    end

    -- 串门按钮
    local visitBtn, _, visitBtnLb = G_addBtn(shopBg,self.layerNum,ccp(515,shopBtnY),getlocal("ac_zhpV"..acAppear.."_lb_visit"),"ac_zhpV2_btnShop.png","ac_zhpV2_btnShop.png",btnClick,{anchorCcp=ccp(0.5, 0.5), tag=7, touchNum=4})
    if visitBtnLb then
        visitBtnLb:setPositionY(33)
        visitBtnLb:setColor(G_ColorBlack)
    end

    -- 道具展示部分
    local showNumflag = 1 -- 1 自己的限购次数 2 好友的限购次数
    if isSelfShop == false then
        showNumflag = 2
    end

    local bgY = titleLb:getPositionY()-G_getH(titleLb)-10
    local function refreshItemContent()
        local itemBg = shopBg:getChildByTag(111)
        if itemBg and tolua.cast(itemBg, "LuaCCScale9Sprite") then
            itemBg:removeFromParentAndCleanup(true)
            itemBg = nil
        end
        itemBg = G_addScale9Sp(shopBg, ccp(G_getW(shopBg)/2, G_getH(shopBg)), "BlackAlphaBg.png", CCRect(9,9,1,1), CCSizeMake(G_SW, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1, opacity=0})
        itemBg:setTag(111)
        local itemBgH = G_getH(itemBg)

        local shopList = acZhpVoApi:getAcCfg("shopList") -- 商品配置
        local itemPosCfg = {
            ccp(220, itemBgH - 400), 
            ccp(432, itemBgH - 405), 
            ccp(215, itemBgH - 635), 
            ccp(432, itemBgH - 635),
            ccp(215, itemBgH - 870),
            ccp(432, itemBgH - 870),
        }

        if acAppear == 2 then
            itemPosCfg = {
                ccp(135, itemBgH - 445), 
                ccp(320, itemBgH - 445), 
                ccp(505, itemBgH - 445), 
                ccp(135, itemBgH - 650),
                ccp(320, itemBgH - 650),
                ccp(505, itemBgH - 650),
            }
        end
        if acAppear == 3 or acAppear ==  4 then
            itemPosCfg = {
                ccp(220, itemBgH - 320), 
                ccp(432, itemBgH - 320), 
                ccp(215, itemBgH - 550), 
                ccp(432, itemBgH - 550),
                ccp(215, itemBgH - 780),
                ccp(432, itemBgH - 780),
            }
        end

        local buyInfo = self.shopInfo.shop

        for k, v in pairs(shopList) do

            -- 道具背景
            local itemInfo = FormatItem(buyInfo[k][1])[1]
            local buyNum1 = buyInfo[k][3]
            local buyNum2 = buyInfo[k][4]
            local itemPrice = buyInfo[k][5]
            -- 限购次数展示
            local numBgStr
            local numStr
            local numLbColor
            local soldout1 = (buyNum1 >= v.buyLimit1)
            local soldout2 = (buyNum2 >= v.buyLimit2)
            if showNumflag == 1 then
                numBgStr = "ac_zhpV"..acAppear.."_selfNumBg.png"
                if acAppear == 4 then
                    numBgStr = "ac_zhpV3_selfNumBg.png"
                end
                numLbColor = ccc3(223, 211, 176)
                numStr = getlocal("ac_zhp_lb_itemNumTitle1", {v.buyLimit1-buyNum1, v.buyLimit1})
                if soldout1 == true then
                    numStr = getlocal("soldOut")
                end
            elseif showNumflag == 2 then
                numBgStr = "ac_zhpV"..acAppear.."_otherNumBg.png"
                if acAppear == 4 then
                    numBgStr = "ac_zhpV3_otherNumBg.png"
                end
                numLbColor = ccc3(174, 215, 240)
                numStr = getlocal("ac_zhp_lb_itemNumTitle2", {v.buyLimit2-buyNum2, v.buyLimit2})
                if soldout2 == true then
                    numStr = getlocal("soldOut")
                end
            end
            local numBgY = itemPosCfg[k].y + 90
            if acAppear == 2 then
                numBgY = itemPosCfg[k].y
            end
            local numBg = G_addScale9Sp(itemBg, ccp(itemPosCfg[k].x, numBgY), numBgStr, CCRect(75, 15, 1, 1), CCSizeMake(170, 32), {anchorCcp=ccp(0.5, 0.5), childNum=1})
            G_addLb(numBg, ccp(G_getW(numBg)/2, G_getH(numBg)/2), numStr, G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), fColor=numLbColor})

            -- 道具图标
            local iconShowSize = 80
            local itemIcon, iconScale = G_getItemIcon(itemInfo, iconShowSize, true, self.layerNum)
            itemIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            itemIcon:setAnchorPoint(ccp(0.5, 0.5))
            local itemIconY = itemPosCfg[k].y - 70 + shopContentOffsetY
            itemIcon:setPosition(itemPosCfg[k].x, itemIconY)
            itemBg:addChild(itemIcon, 1)

            if itemInfo.type == "p" then
                G_showPropDetail2(itemInfo.key, itemIcon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
            end

            local bgScale = iconShowSize/100
            local itemNumBg = G_addSp(itemBg, ccp(itemPosCfg[k].x + iconShowSize/2-2, G_getPy(itemIcon) - iconShowSize/2+2), "item_numBg.png", {anchorCcp=ccp(1, 0), childNum=2, scale=bgScale, opacity=200})

            local numLb=GetTTFLabel("x"..FormatNumber(itemInfo.num),20/bgScale)
            numLb:setAnchorPoint(ccp(1, 0.5))
            numLb:setPosition(G_getW(itemNumBg) - 5, G_getH(itemNumBg)/2)
            itemNumBg:addChild(numLb, 1)

            -- 购买按钮
            local function buyHandler(object, name, tag)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                if G_getWeeTs(base.serverTime) ~= shopWT then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zhp_lb_tipsShopRefresh"),30)
                    self:reqShopData(self.curShopCode, 1)
                    self:refreshItemNode()
                    local acAppear = acZhpVoApi:getAppear()
                    if acAppear == 3 or acAppear ==  4 then
                        self:ver3Item(1)
                    end
                    do return end
                end

                -- 代币不够
                if ownCoinNum < itemPrice then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("adjutant_tip_notEnough", {shopPropInfo.name}),30)
                    do return end
                end

                -- 剩余数量不够了
                if (showNumflag == 1 and soldout1 == true) or (showNumflag == 2 and soldout2 == true) or (isSelfShop == true and soldout1 == true) then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_shop_no_item"),30)
                    do return end
                end

                local function reqCallFunc()
                    self:reqShopData(self.curShopCode, 1)
                end

                local function sureFun()
                    if self.curShopCode == self.myCode then
                        acZhpVoApi:exchangeItem(nil, 1, tag, reqCallFunc)
                    else
                        acZhpVoApi:exchangeItem(self.curShopCode, 1, tag, reqCallFunc)
                    end
                end
                -- 确认提示
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),getlocal("ac_gpsj_lb13",{itemPrice, itemInfo.num, itemInfo.name, shopPropInfo.name}),nil,self.layerNum+1)
            end
            local btnBuy 
            if acAppear == 1 then
                btnBuy = G_addSp(itemBg, ccp(itemPosCfg[k].x, itemPosCfg[k].y - 100), "ac_zhp_txtBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=255, tag=k, layerNum=self.layerNum, callFun=buyHandler, touchNum=4})
            elseif acAppear == 2 then
                btnBuy = G_addScale9Sp(itemBg, ccp(itemPosCfg[k].x, G_getPy(itemIcon) - 68), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(120, 25), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=180, tag=k, layerNum=self.layerNum, callFun=buyHandler, touchNum=4})
            elseif acAppear == 3 or acAppear ==  4 then
                btnBuy = G_addSp(itemBg, ccp(itemPosCfg[k].x, itemPosCfg[k].y - 80), "ac_zhp_txtBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=255, tag=k, layerNum=self.layerNum, callFun=buyHandler, touchNum=4})
            end
            -- 价格展示
            local price = acZhpVoApi:getSelfPrice()
            
            local coinIcon = G_getItemIcon(shopPropInfo, 40, false, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
            coinIcon:setAnchorPoint(ccp(0.5, 0.5))
            coinIcon:setPosition(0, G_getH(btnBuy)/2)
            btnBuy:addChild(coinIcon, 1)
            
            local priceLb = G_addLb(btnBuy, ccp(G_getW(btnBuy)/2, G_getH(btnBuy)/2), FormatNumber(itemPrice), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1, fColor=G_ColorWhite})
            if ownCoinNum < itemPrice then
                priceLb:setColor(G_ColorRed)
            end

        end
    end

    refreshItemContent()

    if isSelfShop == true then
        -- 切换
        local topBtnX = G_getW(shopBg) - 40
        local function changeCallFunc()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if showNumflag == 1 then
                showNumflag = 2
            else
                showNumflag = 1
            end
            refreshItemContent()
        end
        local picStr = "ac_zhpV2_btnSwitch.png"
        local changSp = G_addSp(shopBg, ccp(topBtnX, bgH-315), picStr, {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=4, callFun=changeCallFunc})

        -- 刷新商店
        local function refreshHandler(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local curRefreshNum = acZhpVoApi:getCurRefreshNum()
            local refreshLimit = acZhpVoApi:getAcCfg("refreshNum")
            local needGem = acZhpVoApi:getRefreshCost()

            -- 刷新次数到上限了
            if curRefreshNum >= refreshLimit then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zhp_lb_tipsRefreshLimit"),30)
                do return end
            end

            local function confirmCallBack()
                local function reqcallBack()
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
                        -- refreshItemContent()
                        self:reqShopData(self.curShopCode, 1)
                        self:refreshItemNode()
                        local acAppear = acZhpVoApi:getAppear()
                        if acAppear == 3 or acAppear == 4 then
                            self:ver3Item(1)
                        end
                    end
                end
                acZhpVoApi:refreshShop(needGem, reqcallBack)
            end

            local costData = {u={gems=needGem}}
            local descStr = getlocal("ac_zhp_lb_refreshDesc", {curRefreshNum, refreshLimit})
            acZhpVoApi:showConfirmSD(self.layerNum+1, FormatItem(costData)[1], descStr, confirmCallBack)
        end
        local refreshBtn = G_addBtn(shopBg,self.layerNum,ccp(topBtnX, bgH-240),nil,"ac_zhpV2_btnRefresh.png","ac_zhpV2_btnRefresh.png",refreshHandler,{anchorCcp=ccp(0.5, 0.5), touchNum=4})

        -- 分享
        local function shareHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            acZhpVoApi:showShareSD(self.layerNum+1)
        end
        local shareBtn = G_addBtn(shopBg,self.layerNum,ccp(topBtnX,bgH-165),nil,"ac_zhpV2_btnShare.png","ac_zhpV2_btnShare.png",shareHandler,{anchorCcp=ccp(0.5, 0.5), touchNum=4})
    end
end

function acZhpTab1:removeShopContent()
    self.picTV:setPositionX(9999)
    if self.shopBg and tolua.cast(self.shopBg, "LuaCCScale9Sprite") then
        self.shopBg:removeFromParentAndCleanup(true)
        self.shopBg = nil
    end
end

function acZhpTab1:refreshItemNode()
    if self.itemNode and tolua.cast(self.itemNode, "CCNode") then
        self.itemNode:removeFromParentAndCleanup(true)
        self.itemNode = nil
    end

    -- 相关道具
    local itemNode=CCNode:create()
    itemNode:setAnchorPoint(ccp(0, 0.5))
    itemNode:setPosition(ccp(10, G_SH - 292))
    self.bgLayer:addChild(itemNode, 4)
    self.itemNode = itemNode

    local nodeW = 40

    -- 钻石
    self.goldSp = G_addSp(itemNode, ccp(nodeW, -5), "IconGold.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    -- nodeW = nodeW + G_getW(self.goldSp) + 5
    self.gemNumLb = G_addLb(itemNode, ccp(nodeW+50, G_getPy(self.goldSp)), FormatNumber(playerVoApi:getGems()), 20, {anchorCcp=ccp(0.5,0.5), childNum=1})
    -- nodeW = nodeW + G_getW(self.gemNumLb) + 5 + 30
    -- 代币
    local iconSize = 40
    local shopPropInfo = acZhpVoApi:getShopPropInfo() 
    self.shopIcon,self.scale=G_getItemIcon(shopPropInfo, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    if self.shopIcon then
        -- 图标
        self.shopIcon:setAnchorPoint(ccp(0.5, 0.5))
        self.shopIcon:setPosition(ccp(nodeW, -45))
        self.shopIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        itemNode:addChild(self.shopIcon,1)
        -- nodeW = nodeW + iconSize + 5
        
        -- 数量
        local ownNum = acZhpVoApi:getAcItemNum(shopPropInfo.key)
        self.numLb1 = G_addLb(itemNode, ccp(nodeW+50, self.shopIcon:getPositionY()), FormatNumber(ownNum), 20, {anchorCcp=ccp(0.5, 0.5), childNum=1})
        -- nodeW = nodeW + G_getW(self.numLb1) + 5 + 30

        -- 获取途径
        -- local getSp = G_addSp(itemNode, ccp(nodeW, shopIcon:getPositionY()), "newUI_plusBtn.png", {anchorCcp=ccp(0, 0.5), tag=k, layerNum=self.layerNum, callFun=getHandler, touchNum=2})
        -- nodeW = nodeW + G_getW(getSp) + 25
    end

    -- 零件
    local sellPropInfo = acZhpVoApi:getSellPropInfo()
    self.sellIcon,self.scale=G_getItemIcon(sellPropInfo, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    if self.sellIcon then
        -- 图标
        self.sellIcon:setAnchorPoint(ccp(0.5, 0.5))
        self.sellIcon:setPosition(ccp(nodeW, -85))
        self.sellIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        itemNode:addChild(self.sellIcon,1)
        -- nodeW = nodeW + iconSize + 5
        
        -- 数量
        local ownNum = acZhpVoApi:getAcItemNum(sellPropInfo.key)
        self.numLb2 = G_addLb(itemNode, ccp(nodeW+50, self.sellIcon:getPositionY()), FormatNumber(ownNum), 20, {anchorCcp=ccp(0.5, 0.5), childNum=1})
        -- nodeW = nodeW + G_getW(self.numLb2) + 5

        -- 获取途径
        -- local getSp = G_addSp(itemNode, ccp(nodeW, sellIcon:getPositionY()), "newUI_plusBtn.png", {anchorCcp=ccp(0, 0.5), tag=k, layerNum=self.layerNum, callFun=getHandler, touchNum=2})
        -- nodeW = nodeW + G_getW(getSp) + 25
    end

    -- itemNode:setContentSize(CCSizeMake(nodeW,1))

    self:refreshItemPos()
end

function acZhpTab1:ver3Item(type)
    if type == 0 then
        self.goldSp:setPosition(35,-20)
        self.gemNumLb:setPosition(80,-20)
        self.shopIcon:setPosition(35,-50)
        self.numLb1:setPosition(80,-50)
        self.sellIcon:setPosition(35,-90)
        self.numLb2:setPosition(80,-90)
    else
        self.goldSp:setPosition(240,0)
        self.gemNumLb:setPosition(280,0)
        self.shopIcon:setPosition(340,-30)
        self.numLb1:setPosition(380,-30)
        self.sellIcon:setPosition(440,-60)
        self.numLb2:setPosition(480,-60)
    end
end

function acZhpTab1:refreshItemPos()
    if G_isNull(self.itemNode) == true then
        return
    end
    if self.showType == 1 then -- 酒庄
        local itemNodeY = G_SH - 292
        if acZhpVoApi:getAppear() == 1 then
            itemNodeY = itemNodeY + acZhpV1SellItemNodeOffsetY
        end
        self.itemNode:setPosition(10, itemNodeY)
    else
        -- 集市
        local itemNodeY = G_SH - 340
        if acZhpVoApi:getAppear() == 1 then
            itemNodeY = itemNodeY + acZhpV1ShopOffsetY
        end
        self.itemNode:setPosition(55, itemNodeY)
    end
end

function acZhpTab1:tick()
    -- 处理跨天刷新
    local nowWT = G_getWeeTs(base.serverTime)
    if self.refreshWt ~= nowWT then
        local function refreshFunc()
            self:reqShopData(self.curShopCode)
        end
        acZhpVoApi:requestInitData(refreshFunc)
        self.refreshWt = nowWT
    end
end

function acZhpTab1:dispose()
    local acAppear = acZhpVoApi:getAppear()
    G_rj("public/acZhp/acZhpV"..acAppear.."_bkg1.jpg")
    G_rj("public/acZhp/acZhpV"..acAppear.."_bkg2.jpg")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

