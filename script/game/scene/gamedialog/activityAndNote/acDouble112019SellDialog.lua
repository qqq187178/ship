acDouble112019SellDialog={}

function acDouble112019SellDialog:new(parent)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.tv=nil
	nc.sellID=1
	nc.bgLayer=nil
	nc.parent=parent
    nc.sellGold=nil
    nc.oldScratchTb={}--保留旧代币数量
	return nc
end

function acDouble112019SellDialog:init(layerNum,sellID)	
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.sellID=sellID
	self:initTableView()
	return self.bgLayer
end

function acDouble112019SellDialog:initTableView( )
    local vo=acDouble112019VoApi:getAcVo()
    local sellStr2 = G_getLS(24,20)
    local groupPosY = G_VisibleSizeHeight-540

    local subGoldTb = acDouble112019VoApi:getScratchTb( )
    local subGold =0
    local otherData,whiShop = acDouble112019VoApi:getwhiSelfShop(self.sellID)
    if subGoldTb and subGoldTb["g"..whiShop] then
        subGold = tonumber(subGoldTb["g"..whiShop])
    end

    local p1Num = vo.p1 or 0
    local totalSubGold = subGold + p1Num
    self.oldScratchTb["g"..whiShop] = totalSubGold

    local sellgoldtext = getlocal("activity_double112019_sellShopGoldShow",{totalSubGold})

    if acDouble112019VoApi:isVer2021() == true then
        sellgoldtext = totalSubGold
    end
    self.sellGold=GetTTFLabel(sellgoldtext,sellStr2)
    self.sellGold:setPosition(ccp(G_VisibleSizeWidth*0.5,groupPosY))
    self.sellGold:setAnchorPoint(ccp(0.5,0.5));
    self.bgLayer:addChild(self.sellGold,2)

    -- yylm代金券金额展示
    local txtH = 0
    if vo and (vo.cfg == 14 or vo.cfg == 15) then
        local txt2 = getlocal("acSsy_voucherValue", {subGold, p1Num})
        self.sellGold2 = G_addLb(self.bgLayer, ccp(G_SW/2, self.sellGold:getPositionY()-G_getH(self.sellGold)-3), txt2, sellStr2, {anchorCcp=ccp(0.5, 0.5), childNum=2})
        txtH = G_getH(self.sellGold2)+3
    end

    if acDouble112019VoApi:isVer2021() == true or (vo and vo.appear == 3) then
        local iconSp = G_addSp(self.sellGold, ccp(-5,G_getH(self.sellGold)/2), "ac_double112021_p"..whiShop..".png", {anchorCcp=ccp(1,0.5),scale=0.4})
        local function openDialog()
            local td = acDouble112021BoxSDialog:new()
            local params = {layerNum = self.layerNum+10, titleStr = getlocal("ac_double112021_sd_title"), width = 620, height = 750}
            td:init(params)
        end
        if vo and vo.appear == 3 then
            iconSp:setVisible(false)
            self.sellGold:setPosition(ccp(G_VisibleSizeWidth*0.5,groupPosY+5))
        else
            G_addBtn(self.sellGold, self.layerNum+1, ccp(70,G_getH(self.sellGold)/2), nil, "ac_double112021_Tab1_plus.png", "ac_double112021_Tab1_plus.png", openDialog, {anchorCcp=ccp(0,0.5)})
        end
    end

    self.sellGoldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    self.sellGoldIcon:setPosition(ccp(self.sellGold:getPositionX()+self.sellGold:getContentSize().width*0.5+self.sellGoldIcon:getContentSize().width/2,groupPosY))
    self.bgLayer:addChild(self.sellGoldIcon,1)
    if acDouble112019VoApi:isVer2021() == true then
        self.sellGoldIcon:setOpacity(0)
    end

    local tvY = 40
    local tvH = groupPosY - self.sellGold:getContentSize().height * 0.5 - 50
    if vo and vo.appear == 3 then
        self.sellGoldIcon:setPosition(ccp(self.sellGold:getPositionX()+self.sellGold:getContentSize().width*0.5+self.sellGoldIcon:getContentSize().width/2,self.sellGold:getPositionY()))
        tvY = 10
        tvH = G_SH-560-tvY
    end
    tvH = tvH - txtH

    local function touchDialog( )  end 

    local function callBack(...)
         return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,tvH),nil)-- -200
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,tvY))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)--120

    local maskBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    maskBg2:setTouchPriority(-(self.layerNum-1)*20-3)
    maskBg2:setContentSize(CCSizeMake(G_VisibleSizeWidth,600))
    maskBg2:setOpacity(0)
    maskBg2:setAnchorPoint(ccp(0,0))
    maskBg2:setIsSallow(true) -- 点击事件透下去
    maskBg2:setPosition(ccp(0,groupPosY - self.sellGold:getContentSize().height * 0.5 - 10))
    self.bgLayer:addChild(maskBg2,2)
end

function acDouble112019SellDialog:tick( )
    local vo = acDouble112019VoApi:getAcVo()
    local subGold,subGoldOld =0,0
    local otherData,whiShop = acDouble112019VoApi:getwhiSelfShop(self.sellID)
    if self.oldScratchTb and self.oldScratchTb["g"..whiShop] then
        subGoldOld = tonumber(self.oldScratchTb["g"..whiShop])
    end
    local subGoldTb = acDouble112019VoApi:getScratchTb()
    if subGoldTb and subGoldTb["g"..whiShop] then
        subGold = tonumber(subGoldTb["g"..whiShop])
    end

    local p1Num = vo.p1 or 0
    local totalSubGold = subGold + p1Num

    if totalSubGold ~= subGoldOld then
        self.oldScratchTb["g"..whiShop] = totalSubGold

        local sellgoldtext = getlocal("activity_double112019_sellShopGoldShow",{totalSubGold})

        -- 通用代金券金额展示
        if vo and (vo.cfg == 14 or vo.cfg == 15) then
            local txt2 = getlocal("acSsy_voucherValue", {subGold, p1Num})
            self.sellGold2:setString(txt2)
        end

        self.sellGold:setString(sellgoldtext)
        if acDouble112019VoApi:isVer2021() == true then
            self.sellGold:setString(totalSubGold)
        end
        self.sellGoldIcon:setPositionX(self.sellGold:getPositionX()+self.sellGold:getContentSize().width*0.5+self.sellGoldIcon:getContentSize().width/2)
    end
end

function acDouble112019SellDialog:eventHandler( handler,fn,idx,cel)
    local vo=acDouble112019VoApi:getAcVo()

    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local larNums   = acDouble112019VoApi:getShowSelfAllNums(3,self.sellID)
        if acDouble112019VoApi:isVer2021() == true then
            local larNums   = acDouble112019VoApi:getShowSelfAllNums(4,self.sellID)
            return  CCSizeMake(G_VisibleSizeWidth,190*larNums)
        elseif vo and vo.appear == 3 then
            local larNums = acDouble112019VoApi:getShowSelfAllNums(4,self.sellID)
            return CCSizeMake(G_VisibleSizeWidth,195*larNums)
        else
            return  CCSizeMake(G_VisibleSizeWidth,250*larNums)
        end
        
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        self:initSellTab(cell)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end


function acDouble112019SellDialog:initSellTab(inBglayer)
    local vo=acDouble112019VoApi:getAcVo()
    local strSize2 = G_getLS(20,18)
    local otherData,whiShop = acDouble112019VoApi:getwhiSelfShop(self.sellID)
    local function showBuy(idx)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            PlayEffect(audioCfg.mouseClick)
            local costNum,halfNum,lastNums,rewardData,initRewardTb = acDouble112019VoApi:getSelfShopTbData(idx,self.sellID)
            -- print("tag------>",idx,costNum,halfNum,lastNums,rewardData)        
            --action  =grab     开始抢购      shop=1  是第几个抢购的商店   sid='i1'   是那个物品
            local subGoldTb = acDouble112019VoApi:getScratchTb( )
            local subGold =nil
            if subGoldTb and SizeOfTable(subGoldTb)>0 and subGoldTb["g"..whiShop] then
                subGold = subGoldTb["g"..whiShop]
            end

            if vo.p1 and vo.p1 > 0 then
                local p1Num = vo.p1
                if subGold then
                    subGold = subGold + p1Num
                else
                    subGold = p1Num
                end
            end

            local function panicBack( ... )
                self:panicBack(idx,rewardData,costNum,halfNum,lastNums,subGold,initRewardTb)
            end 
            require "luascript/script/game/scene/gamedialog/activityAndNote/acDouble112019SellShowSureDialog"
            local td=acDouble112019SellShowSureDialog:new()
            td:init(panicBack,nil,false,costNum,halfNum,true,subGold,sceneGame,rewardData[1],self.layerNum+1,nil,nil,nil,nil,nil,nil,nil,true)
        end
    end

    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        if tag > 100 then
            showBuy(tag - 100)
        end
    end

    local function clickRewardIcon(tag)
        if tag > 100 then
            showBuy(tag - 100)
        end
    end
    local picNums = 10

    local costNum = "1000"--------------假数据 用配置里的数据 
    local halfNum = "100"
    local lastNums = nil
    local rewardData = nil

    local lastNums2--当前剩余数量

    local needSubHeight = 250
    local larNums,resNums = acDouble112019VoApi:getShowSelfAllNums(3,self.sellID)--拿到可显示的板子数量，num 页面可放置几列,idx 第几列
    if acDouble112019VoApi:isVer2021() == true then
        larNums,resNums = acDouble112019VoApi:getShowSelfAllNums(4,self.sellID)
        needSubHeight = 200
    end
    if (vo and vo.appear == 3) then
        larNums,resNums = acDouble112019VoApi:getShowSelfAllNums(4,self.sellID)
        needSubHeight = 195
    end
    local needHeight = needSubHeight*larNums
    
    local buyedShopTb = acDouble112019VoApi:getbuyShopNums()
    local spaceW = (G_VisibleSizeWidth - 40)/3
    local m = 0
    local n = 100
    local iNum = 3
    if acDouble112019VoApi:isVer2021() == true or (vo and vo.appear == 3) then
        iNum = 4
        spaceW = (G_VisibleSizeWidth - 10)/4
        if (vo and vo.appear == 3) then
            spaceW = 155
        end
    end
    for j=1,larNums do
        for i=1,iNum do
            m=m+1
            n =n+1
            if m<= resNums then
                costNum,halfNum,lastNums,rewardData = acDouble112019VoApi:getSelfShopTbData(m,self.sellID)
                lastNums2 = lastNums
                if buyedShopTb and SizeOfTable(buyedShopTb) >0 and buyedShopTb[whiShop]["i"..m] then
                    lastNums2 = lastNums-buyedShopTb[whiShop]["i"..m]
                    if lastNums2 <0 then
                        lastNums2 =0
                    end
                end
                
                local picName1 = "vipshop2_cellBg.png"
                local picName2 = "vipshop2_btn2.png"
                local picName3 = "vipshop2_btn2_down.png"
                local picName4 = "common_zhe.png"
                local picW = 90
                if acDouble112019VoApi:isVer2021() == true then
                    picName1 = "ac_double112021_shopBg.png"
                    picName2 = "ac_double112021_shopBtn.png"
                    picName3 = "ac_double112021_shopBtn.png"
                    picName4 = "ac_double112021_shopDiscount.png"
                    local discount = (costNum - halfNum)/costNum
                    if discount <= 0.2 then
                        picName4 = "ac_double112021_shopDiscount1.png"
                    elseif discount >= 0.2 and discount <= 0.5 then
                        picName4 = "ac_double112021_shopDiscount2.png"
                    end
                end
                local cellBkBeginX = 20
                if vo and vo.appear == 3 then
                    picW = 75
                    picName1 = "ac_double112022_itemBg.png"
                    picName2 = "ac_double112022_shopBtn.png"
                    picName3 = "ac_double112022_shopBtn.png"
                    picName4 = "ac_double112021_shopDiscount.png"
                    local discount = (costNum - halfNum)/costNum
                    if discount <= 0.2 then
                        picName4 = "ac_double112021_shopDiscount1.png"
                    elseif discount >= 0.2 and discount <= 0.5 then
                        picName4 = "ac_double112021_shopDiscount2.png"
                    end
                    cellBkBeginX = 10
                end
                local cellBkg = CCSprite:createWithSpriteFrameName(picName1)
                cellBkg:setAnchorPoint(ccp(0.5, 0.5))
                cellBkg:setPosition(cellBkBeginX + spaceW * (i-0.5),needHeight-needSubHeight*(j-0.5))
                inBglayer:addChild(cellBkg,1)

                if rewardData and SizeOfTable(rewardData)> 0 then
                    -- 道具图标
                    local pic = G_getItemIcon(rewardData[1],100,false,self.layerNum,clickRewardIcon,nil,nil,nil,n)
                    pic:setTouchPriority(-(self.layerNum-1)*20-2)
                    if pic == nil then
                        pic = CCSprite:createWithSpriteFrameName("Icon_BG.png")
                    end

                    local picScale = picW/pic:getContentSize().width
                    pic:setScale(picScale)
                    pic:setAnchorPoint(ccp(0.5,0.5))
                    pic:setPosition(ccp(cellBkg:getPositionX(),cellBkg:getPositionY()+40))-- +33
                    inBglayer:addChild(pic,1)

                    local strHeightPos = cellBkg:getPositionY()-20

                    -- 道具数量
                    local picNumsStr = GetTTFLabel("x"..rewardData[1].num,22)
                    picNumsStr:setAnchorPoint(ccp(1,0))
                    picNumsStr:setPosition(ccp(pic:getPositionX()+40,pic:getPositionY()-40))
                    inBglayer:addChild(picNumsStr,2)

                    -- 数量底
                    local strBg = CCSprite:createWithSpriteFrameName("BlackAlphaBg.png")
                    strBg:setAnchorPoint(ccp(1,0))
                    strBg:setOpacity(150)
                    strBg:setScaleX((picNumsStr:getContentSize().width+5)/strBg:getContentSize().width)
                    strBg:setScaleY((picNumsStr:getContentSize().height-3)/strBg:getContentSize().height)
                    strBg:setPosition(ccp(pic:getPositionX()+40,pic:getPositionY()-40))
                    inBglayer:addChild(strBg,1)

                    -- 剩余数量
                    local lastNumsStr = GetTTFLabel(getlocal("ac_qgjz_lb15",{lastNums2,lastNums}),strSize2)
                    lastNumsStr:setAnchorPoint(ccp(0.5,0))
                    lastNumsStr:setPosition(ccp(pic:getPositionX(),cellBkg:getPositionY()+85))-- -35
                    inBglayer:addChild(lastNumsStr,1)

                    -- 原价
                    local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
                    goldIcon:setScale(0.8)
                    goldIcon:setAnchorPoint(ccp(1,0.5))
                    goldIcon:setPosition(ccp(pic:getPositionX()-10,strHeightPos+2))
                    inBglayer:addChild(goldIcon,9)

                    local costStr = GetTTFLabel(costNum,20)
                    costStr:setAnchorPoint(ccp(0,0.5))
                    costStr:setPosition(ccp(goldIcon:getPositionX()+10,strHeightPos+2))
                    inBglayer:addChild(costStr,9)
                    costStr:setColor(G_ColorRed)

                    local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
                    rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
                    rline:setPosition(ccp(costStr:getPositionX(),strHeightPos))
                    rline:setAnchorPoint(ccp(0,0.5))
                    inBglayer:addChild(rline,10)

                    -- 现价
                    local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
                    goldIcon2:setAnchorPoint(ccp(1,0.5))
                    goldIcon2:setPosition(ccp(goldIcon:getPositionX(),strHeightPos-20))
                    inBglayer:addChild(goldIcon2,9)

                    local costStr2 = GetTTFLabel(halfNum,20)
                    costStr2:setAnchorPoint(ccp(0,0.5))
                    costStr2:setPosition(ccp(costStr:getPositionX(),strHeightPos-20))
                    inBglayer:addChild(costStr2,9)

                    -- 折扣展示
                    local sellIcon = CCSprite:createWithSpriteFrameName(picName4)
                    sellIcon:setPosition(ccp(cellBkg:getPositionX()-48,cellBkg:getPositionY()+86))
                    sellIcon:setAnchorPoint(ccp(0.5,0.5))
                    inBglayer:addChild(sellIcon,2)

                    local saleNum = string.format("%.2f",(costNum - halfNum)/costNum)*100
                    local saleNumStr = GetTTFLabel("-"..saleNum.."%",25)
                    saleNumStr:setAnchorPoint(ccp(0.5,0.5))
                    saleNumStr:setPosition(ccp(sellIcon:getContentSize().width*0.5-12,sellIcon:getContentSize().height*0.5+14))
                    sellIcon:addChild(saleNumStr)
                    saleNumStr:setRotation(-45)

                    -- 购买按钮
                    local btnLb = getlocal("buy")
                    local canBuy = true
                    if lastNums2 == 0 then
                        canBuy = false
                        btnLb = getlocal("ac_zlhk_sellOut")
                    end
                    if acDouble112019VoApi:isVer2021() == true or (vo and vo.appear == 3) then
                        btnLb = nil
                    end
                    local sellBtn=GetButtonItem(picName2,picName3,picName3,touch,n,btnLb,strSize2)
                    sellBtn:setEnabled(canBuy)

                    local sellMenu=CCMenu:createWithItem(sellBtn)
                    sellMenu:setPosition(ccp(cellBkg:getPositionX(),cellBkg:getPositionY()-needSubHeight*0.5+36))
                    sellMenu:setTouchPriority(-(self.layerNum-1)*20-2)
                    inBglayer:addChild(sellMenu,1)

                    if acDouble112019VoApi:isVer2021() == true or (vo and vo.appear == 3) then
                        -- sellMenu:setScale(0.9)
                        -- cellBkg:setScale(0.9)
                        inBglayer:setScale(0.95)
                        strBg:setPosition(ccp(pic:getPositionX()+40,pic:getPositionY()-80))
                        picNumsStr:setPosition(ccp(pic:getPositionX()+40,pic:getPositionY()-80))
                        rline:setPosition(ccp(costStr:getPositionX(),strHeightPos-40999))
                        costStr:setPosition(ccp(goldIcon:getPositionX()+10,strHeightPos-38999))
                        goldIcon:setPosition(ccp(pic:getPositionX()-10,strHeightPos-38999))
                        lastNumsStr:setPosition(ccp(pic:getPositionX(),cellBkg:getPositionY()-60))
                        pic:setPosition(ccp(cellBkg:getPositionX(),cellBkg:getPositionY()+5))
                        sellIcon:setPosition(ccp(cellBkg:getPositionX()-35,cellBkg:getPositionY()+70))
                        sellMenu:setPosition(ccp(cellBkg:getPositionX(),cellBkg:getPositionY()-80))
                        costStr2:setPosition(ccp(costStr:getPositionX(),sellMenu:getPositionY()))
                        goldIcon2:setPosition(ccp(goldIcon:getPositionX(),sellMenu:getPositionY()))
                        saleNumStr:setRotation(0)
                        saleNumStr:setScale(0.8)
                        saleNumStr:setPosition(ccp(sellIcon:getContentSize().width*0.5-12,sellIcon:getContentSize().height*0.5))

                        if vo and vo.appear == 3 then
                            inBglayer:setScale(1)
                            sellMenu:setPosition(ccp(cellBkg:getPositionX(),cellBkg:getPositionY()-70))
                            sellIcon:setPosition(ccp(cellBkg:getPositionX()-G_getW(cellBkg)/2+G_getW(sellIcon)/2,cellBkg:getPositionY()+G_getH(cellBkg)/2-G_getH(sellIcon)/2))
                            pic:setPosition(ccp(cellBkg:getPositionX(),cellBkg:getPositionY()+G_getH(cellBkg)/2-40-picW/2))
                            picNumsStr:setPosition(ccp(pic:getPositionX()+picW/2-5,pic:getPositionY()-picW/2+5))
                            picNumsStr:setFontSize(18)
                            strBg:setPosition(ccp(picNumsStr:getPositionX(),picNumsStr:getPositionY()))
                            lastNumsStr:setPosition(ccp(pic:getPositionX(),pic:getPositionY()-picW/2-25))
                            local oldPriceY = pic:getPositionY() - picW/2 - 36
                            goldIcon:setAnchorPoint(ccp(0.5, 0.5))
                            goldIcon2:setAnchorPoint(ccp(0.5, 0.5))
                            goldIcon:setScale(0.7)
                            goldIcon:setPosition(ccp(pic:getPositionX()-25,oldPriceY))
                            costStr:setPosition(ccp(goldIcon:getPositionX()+20,oldPriceY))
                            rline:setPosition(ccp(costStr:getPositionX(),oldPriceY))
                            costStr2:setPosition(ccp(costStr:getPositionX(),strHeightPos-58))
                            goldIcon2:setPosition(ccp(goldIcon:getPositionX(),strHeightPos-58))
                        end
                    end
                end
            end
        end
    end 
end

function acDouble112019SellDialog:panicBack(idx,rewardData,costNum,halfNum,lastNums,subGold,initRewardTb)
    local vo=acDouble112019VoApi:getAcVo()
    subGold =tonumber(subGold)
    local halfNumOne=halfNum
    if subGold and subGold >0 then
        if halfNum-subGold >= math.floor(halfNum*(1-vo.rate)) then
            halfNumOne =halfNum-subGold
        else
            halfNumOne =halfNum -math.floor(halfNum*vo.rate)
        end
    end
    if playerVo.gems<halfNumOne then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notEnoughGem",{getlocal("notEnoughGem")}),30)
        do return end
    end
    local buyedShopTb = acDouble112019VoApi:getbuyShopNums()
    local otherData,whiShop = acDouble112019VoApi:getwhiSelfShop(self.sellID)
    if buyedShopTb and SizeOfTable(buyedShopTb)>0 and  buyedShopTb[whiShop]["i"..idx]  and buyedShopTb[whiShop]["i"..idx] >=lastNums then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_double112019_buyEndNums"),30)
        self:updateUI()
        do return end
    end
    local function getRawardCallback(fn,data)
        local ret,sData = base:checkServerData(data)--acDouble112019VoApi:getbuyShopNums( )
        if ret==true then
            -- print("yes~~~~~")
            playerVoApi:setGems(playerVoApi:getGems()-halfNumOne)
            if sData and sData.data and sData.data.double112019 then
                for k,v in pairs(rewardData) do
                    if v.type == "h" then
                        heroVoApi:addSoul(v.key, tonumber(v.num))
                    else
                        G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                    end
                end
                G_showRewardTip(initRewardTb,true)
                acDouble112019VoApi:updateData(sData.data.double112019)
                eventDispatcher:dispatchEvent("double112019.checkSp")
                self:updateUI()
            end
        end
    end
    socketHelper:double112019PanicBuying(getRawardCallback,"buy",whiShop,'i'..idx )
end 

function acDouble112019SellDialog:updateUI()
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acDouble112019SellDialog:dispose()
	self.tv=nil
	self.sellID=nil
	self.bgLayer=nil
	self.parent=nil
    self.sellGold=nil
    self.sellGoldIcon = nil
    self.oldScratchTb = nil
end
