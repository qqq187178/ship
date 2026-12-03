acBjwzTab2=commonDialog:new()

function acBjwzTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acBjwzTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    G_ap("public/supplyShop/supplyShopImages")

    self:initTableView()
    return self.bgLayer
end

function acBjwzTab2:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    
    local vo=acBjwzVoApi:getAcVo()

    local bannerStr = "public/acBjwzTiny/ac_bjwz_banner2.jpg"
    local bannerY = G_SH-150
    if vo.version == 5 then
        bannerStr = "public/acBjwzTiny/ac_bjwz_v5_banner2.png"
        bannerY = G_SH-80
    end

    -- info  活动Banner 时间和弹出信息
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.tab2Banner =CCSprite:create(bannerStr)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.tab2Banner:setAnchorPoint(ccp(1,1))
    self.tab2Banner:setPosition(G_SW, bannerY)
    self.tab2Banner:setScale(G_SW/self.tab2Banner:getContentSize().width)
    self.tab2Banner:setOpacity(255)
    self.bgLayer:addChild(self.tab2Banner, 2)

    local timeLbY = G_getH(self.tab2Banner) - 5
    if vo.version == 5 then
        timeLbY = G_getH(self.tab2Banner) - 85
    end

    --屏蔽层
    local topForbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    topForbidBg:setTouchPriority(-(self.layerNum)*20-1)
    topForbidBg:setContentSize(CCSizeMake(G_SW,G_getH(self.tab2Banner)))
    topForbidBg:setVisible(false)
    topForbidBg:setAnchorPoint(ccp(1,1))
    topForbidBg:setPosition(G_SW,G_SH-150)
    self.bgLayer:addChild(topForbidBg)
    local topForbidBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    topForbidBg2:setTouchPriority(-(self.layerNum)*20+17)
    topForbidBg2:setContentSize(CCSizeMake(G_SW,G_getH(self.tab2Banner)+150))
    topForbidBg2:setVisible(false)
    topForbidBg2:setAnchorPoint(ccp(1,1))
    topForbidBg2:setPosition(G_SW,G_SH)
    self.bgLayer:addChild(topForbidBg2)


    if vo.td < vo.acCfg.drawNums[2] then
        self.tempNumber=vo.acCfg.drawNums[2]-vo.td
        self.discountBj=1
    elseif vo.td < vo.acCfg.drawNums[3] and vo.td >= vo.acCfg.drawNums[2] then
        self.tempNumber=vo.acCfg.drawNums[3]-vo.td
        self.discountBj=2
    elseif vo.td < vo.acCfg.drawNums[4] and vo.td >= vo.acCfg.drawNums[3] then
        self.tempNumber=vo.acCfg.drawNums[4]-vo.td
        self.discountBj=3
    else
        self.tempNumber=0
        self.discountBj=4
    end
    local disNum = tostring(vo.acCfg.showRate*100)
    local timeLb =G_addAcTime(self.tab2Banner, vo.st, vo.acEt, ccp(G_getW(self.tab2Banner)/2, timeLbY), {anchorCcp=ccp(0.5,1), type=0, fsize=22, fColor=G_subTitleColor, childNum=3})
    timeLb:setColor(G_subTitleColor)
    if vo.appear == 2 then
        G_addInfoBtn(self.tab2Banner, self.layerNum, ccp(G_SW - 35, G_getH(self.tab2Banner)-20), 4, "ac_bjwz_v2_info",{touchNum=55, scale=1,paramTb={{},{},{},{vo.acCfg.showPerRate*100},{}}})
    else
        local reward2=FormatItem(vo.acCfg.p8, true, true)[21].name
        G_addInfoBtn(self.tab2Banner, self.layerNum, ccp(G_SW - 35, G_getH(self.tab2Banner)-20), 5, "ac_bjwz_info",{touchNum=55, scale=1,paramTb={{reward2},{reward2},{reward2},{reward2},{vo.acCfg.showPerRate*100}}})
    end

    if vo.version == 5 then
        local textBkg = G_addSp(self.tab2Banner, ccp(G_SW, G_getH(self.tab2Banner) - 265), "ac_bjwz_textBKG.png", {anchorCcp=ccp(1,0), scale=1, opacity=0})
        local lbEnd = G_addLb(textBkg, ccp(G_getW(textBkg)-20, 0), getlocal("ac_bjwz_lb11"), G_getLS(28,16), {anchorCcp=ccp(1,0)})
        local picper = G_addSp(textBkg, ccp(lbEnd:getPositionX() - G_getW(lbEnd), -10), "ac_bjwz_num_10.png", {anchorCcp=ccp(1,0), scale=1})
        local pic0 = G_addSp(textBkg, ccp(picper:getPositionX() -47, -10), "ac_bjwz_num_"..string.sub(disNum,2,2)..".png", {anchorCcp=ccp(1,0), scale=1})
        local pic3 = G_addSp(textBkg, ccp(pic0:getPositionX() - 65, -10), "ac_bjwz_num_"..string.sub(disNum,1,1)..".png", {anchorCcp=ccp(1,0), scale=1})
        G_addLb(textBkg, ccp(pic3:getPositionX() - 65-5, 0), getlocal("ac_bjwz_lb5"), G_getLS(28,16), {anchorCcp=ccp(1,0)})
    else
        local textBkg = G_addSp(self.tab2Banner, ccp(G_SW, G_getH(self.tab2Banner)/2), "ac_bjwz_textBKG.png", {anchorCcp=ccp(1,0), scale=1})
        local lbEnd = G_addLb(textBkg, ccp(G_getW(textBkg)-20, G_getH(textBkg)/2), getlocal("ac_bjwz_lb11"), G_getLS(28,16), {anchorCcp=ccp(1,0.5)})
        local picper = G_addSp(textBkg, ccp(lbEnd:getPositionX() - G_getW(lbEnd), G_getH(textBkg)/2), "WeaponEffects_per_mip_1.png", {anchorCcp=ccp(1,0.5), scale=1.3})
        local pic0 = G_addSp(textBkg, ccp(picper:getPositionX() - G_getW(picper), G_getH(textBkg)/2), "WeaponEffects_Num"..string.sub(disNum,2,2).."_mip_1.png", {anchorCcp=ccp(1,0.5), scale=1.3})
        local pic3 = G_addSp(textBkg, ccp(pic0:getPositionX() - G_getW(pic0), G_getH(textBkg)/2), "WeaponEffects_Num"..string.sub(disNum,1,1).."_mip_1.png", {anchorCcp=ccp(1,0.5), scale=1.3})
        G_addLb(textBkg, ccp(pic3:getPositionX() - G_getW(pic3)-5, G_getH(textBkg)/2), getlocal("ac_bjwz_lb5"), G_getLS(28,16), {anchorCcp=ccp(1,0.5)})    
    end

    if self.tempNumber~=0 then
        self.countLb=G_addWrapLb(self.tab2Banner, ccp(G_getW(self.tab2Banner)/2, -10), getlocal("ac_bjwz_lb6",{vo.td,self.tempNumber}), G_getLS(20,16),G_SW-10, {anchorCcp=ccp(0.5, 1),tag = 168, lbType="center"})
    else
        self.countLb=G_addWrapLb(self.tab2Banner, ccp(G_getW(self.tab2Banner)/2, -10), getlocal("ac_bjwz_lb2",{vo.td}), G_getLS(20,16),G_SW-10, {anchorCcp=ccp(0.5, 1),tag = 168, lbType="center"})
    end
    
    --G_addLb(self.tab2Banner, ccp(G_getW(self.tab2Banner)-10, 5), getlocal("ac_bjwz_lb9",{vo.acCfg.showPerRate*100}), G_getLS(20,16), {anchorCcp=ccp(1,0)})


    --tv容器
    self.tvW=G_SW
    self.cellH=180
    self.tvLen=math.ceil((#vo.acCfg.shopList)/4)
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,10), self.layerNum, CCSizeMake(self.tvW, bannerY-G_getH(self.tab2Banner)-10-G_getH(self.countLb)-15), callFun, callFun2, self.cellH, self.tvLen, {childNum=1})
end

function acBjwzTab2:tvHandler(cell,idx,cellH)
    local vo=acBjwzVoApi:getAcVo()

    --商店
    local cantbuylist={}
    local shoplist={} --存放shop物品的排序
    for k,v in pairs(vo.acCfg.shopList) do
        if vo.shop[0][k] <  v.limit then
            shoplist[#shoplist+1] = k
        else
            cantbuylist[#cantbuylist+1] = k
        end
    end
    for k,v in pairs(cantbuylist) do
        shoplist[#shoplist+1] = v
    end

    local function G_addShopDiscountItem(cell,discount,x,y,itemIdx,itemW,boughtNum,limitNum,itemPrice,canBuyBj)--创建商店物品的函数
        local function buyBuyBuy()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.bjwz then
                    acBjwzVoApi:updateData(sData.data.bjwz)
    
                    local playerGem=playerVoApi:getGems()
                    playerVoApi:setGems(playerGem-itemPrice*self.buyNum)
    
                    --G_dadian2("ac_wlh_buy_"..(idx+1),self.buyNum)
    
                    FormatItem2(sData.data.bjwz.reward, true, true)
                    self:updateUI()
                end
            end
            local function sureBuy()
                socketHelper:bjwz_shop(itemIdx, self.buyNum, realSwitchSubTab)
            end
            local function sureFun(buyNum)
                self.buyNum=buyNum
                local smallD=smallDialog:new()
                smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureBuy,getlocal("dialog_title_prompt"),getlocal("ac_bjwz_lb7",{tonumber(itemPrice*buyNum)}),nil,self.layerNum+1)
            end
            
            -- G_checkGem(info.price,getlocal("ac_jhxg_lb4",{info.price}),self.layerNum,sureFun)
    
            local function gotoChargeFun()
                G_goToDialog("gb",self.layerNum,true)
            end
            if playerVoApi:getGems()<itemPrice then
                GemsNotEnoughDialog(nil,nil,itemPrice-playerVoApi:getGems(),self.layerNum+2,itemPrice)
            else
                local td = acBjwzBuyDialog:new()
                --local playerGem=playerVoApi:getGems()
                local playerGem=playerVoApi:getGems()
                local canBuyNum=math.min((limitNum-boughtNum),math.floor(playerGem/itemPrice))
                td:init(self.layerNum+1,sureFun,1,canBuyNum,itemPrice)
            end
        end

        local item = FormatItem(vo.acCfg.shopList[itemIdx].r)[1]
        local itemBgStr = "supplyShop_itemBg.png"
        local buyBtnPic = "supplyShop_btn_itemBuy.png"
        local goldIconY = 18
        local btnY = 0
        local ownGemNum = playerVoApi:getGems()

        local itemBkg = G_addSp(cell, ccp(x,y), itemBgStr, {anchorCcp=ccp(0,0)})
        local icon, iconScale = G_getItemIcon(item, itemW, true, self.layerNum)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        icon:setAnchorPoint(ccp(0.5, 1))
        icon:setPosition(ccp(G_getW(itemBkg)/2, G_getH(itemBkg) - 40))
        itemBkg:addChild(icon, 1)
        if item.type == "p" then
            G_showPropDetail2(item.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 2)
        end

        local numLabel = GetTTFLabel("x"..FormatNumber(item.num), 20/iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)

        -- G_addItem(itemBkg, self.layerNum, ccp(G_getW(itemBkg)/2,60), itemW, item, {anchorCcp=ccp(0.5,0), touchNum=1, isShowNum=true})
        local limitLb = G_addLb(itemBkg, ccp(G_getW(itemBkg)/2, 37), getlocal("ac_qgjz_lb15",{limitNum-boughtNum,limitNum}), G_getLS(20,18), {anchorCcp=ccp(0.5,0)})
        local priceLb = G_addLb(itemBkg, ccp(G_getW(itemBkg)/2-5, goldIconY), getlocal("alliance_email_content93",{itemPrice}), G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=2})
        if ownGemNum < itemPrice then
            priceLb:setColor(G_ColorRed)
        end
        local goldIcon = G_addSp(itemBkg, ccp(G_getW(itemBkg)/2-5, goldIconY), "IconGold.png", {anchorCcp=ccp(1,0.5), scale=1, childNum=2})
        local buyBtn = G_addBtn(itemBkg, self.layerNum, ccp(G_getW(itemBkg)/2,btnY), "", buyBtnPic, buyBtnPic, buyBuyBuy, {anchorCcp=ccp(0.5,0), touchNum=1, lbTag=itemIdx, childNum=1})
        if canBuyBj then
        else
            buyBtn:setEnabled(false)
        end

        if discount == 1 then
        else
            -- 折扣背景
            local discountType = 1
            if supplyShopVoApi then
                discountType = supplyShopVoApi:getDiscountTypeByValue(discount)
            end
            local spStr = "supplyShop_discount_"..discountType..".png"
            local zheBg = G_addSp(itemBkg, ccp(-5, G_getH(itemBkg) - 15), spStr, {anchorCcp=ccp(0, 1)})

            -- 折扣值
            local disPer = 1 - discount
            G_addLb(zheBg, ccp(10, G_getH(zheBg)/2), "-"..getlocal("ac_ghost_lb3", {disPer * 100}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
        end   
    end

    --商店物品界面
    local rx = 10
    local ry = 0
    local itemW = 80
    local xW = 158
    local yH = 300
    local eachLineNum = 4

    for k,v in pairs(shoplist) do     
        local discount=vo.acCfg.shopDiscount[self.discountBj]
        local itemPrice=vo.acCfg.shopList[v].price[self.discountBj]
        local itemIdx=v
        local boughtNum=vo.shop[0][v]
        local limitNum=vo.acCfg.shopList[v].limit

        if (idx*eachLineNum)<k and k<((idx+1)*eachLineNum + 1) then
            if (k + #cantbuylist)<= #shoplist then
                G_addShopDiscountItem(cell,discount,rx+(k-(1+(idx*eachLineNum)))*xW,ry,itemIdx,itemW,boughtNum,limitNum,itemPrice,true)
            else
                G_addShopDiscountItem(cell,discount,rx+(k-(1+(idx*eachLineNum)))*xW,ry,itemIdx,itemW,boughtNum,limitNum,itemPrice,false)
            end
        end
    end
end

function acBjwzTab2:updateUI()
    local vo = acBjwzVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          --在此刷新
          if acBjwzTab2:checkCanRefresh() == true then
            local lb=tolua.cast(self.tab2Banner:getChildByTag(168),"CCLabelTTF")
            if vo.td < vo.acCfg.drawNums[2] then
                self.tempNumber=vo.acCfg.drawNums[2]-vo.td
                self.discountBj=1
            elseif vo.td < vo.acCfg.drawNums[3] and vo.td >= vo.acCfg.drawNums[2] then
                self.tempNumber=vo.acCfg.drawNums[3]-vo.td
                self.discountBj=2
            elseif vo.td < vo.acCfg.drawNums[4] and vo.td >= vo.acCfg.drawNums[3] then
                self.tempNumber=vo.acCfg.drawNums[4]-vo.td
                self.discountBj=3
            else
                self.tempNumber=0
                self.discountBj=4
            end
            if(self.countLb)then
                self.countLb:setString(getlocal("ac_bjwz_lb6",{vo.td,self.tempNumber}))
                if self.tempNumber~=0 then
                    self.countLb:setString(getlocal("ac_bjwz_lb6",{vo.td,self.tempNumber}))
                else
                    self.countLb:setString(getlocal("ac_bjwz_lb2",{vo.td}))
                end
            end

            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
          end
        end
    end
end

function acBjwzTab2:dispose()
    G_rp("public/supplyShop/supplyShopImages")

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

    local vo=acBjwzVoApi:getAcVo()
    local bannerStr = "public/acBjwzTiny/ac_bjwz_banner2.jpg"
    if vo.version == 5 then
        bannerStr = "public/acBjwzTiny/ac_bjwz_v5_banner2.png"
    end
    spriteController:removeTexture(bannerStr)
end
