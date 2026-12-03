acVipShopDialog=commonDialog:new()

function acVipShopDialog:new()
    local nc=commonDialog:new()
    setmetatable(nc,self)
    self.__index=self

	self.headBg=nil
    self.tvLen = nil

    spriteController:addPlist("public/vipShop2Images.plist")
    spriteController:addTexture("public/vipShop2Images.pvr.ccz")
    return nc
end

--设置对话框里的tableView
function acVipShopDialog:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.headBg = CCSprite:create("public/vipshop2_topBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.headBg:setAnchorPoint(ccp(0.5,0))
    self.headBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-self.headBg:getContentSize().height-90))
    self.bgLayer:addChild(self.headBg)

    local desTv, desLabel = G_LabelTableView(CCSizeMake(295, 98), getlocal("vipShop2_desc"), 20, kCCTextAlignmentLeft)
    self.headBg:addChild(desTv)
    desTv:setPosition(ccp(273, 134))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(10)

    self:updateGemShow()

    local function rechargeHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        vipVoApi:showRechargeDialog(self.layerNum)
        self:close()
    end
    local rechargeItem=GetButtonItem("vipshop2_btn.png","vipshop2_btn_down.png","vipshop2_btn_down.png",rechargeHandler,nil,getlocal("recharge"),G_getLS(22,18))
    local rechargeMenu=CCMenu:createWithItem(rechargeItem)
    rechargeMenu:setPosition(ccp(419,30))
    rechargeMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.headBg:addChild(rechargeMenu)

    local lineSp = CCSprite:createWithSpriteFrameName("vipshop2_line2.png")
    lineSp:setAnchorPoint(ccp(0.5,0.5))
    lineSp:setPosition(ccp(G_VisibleSizeWidth*0.5,self.headBg:getPositionY()))
    self.bgLayer:addChild(lineSp)

    local tipLb=GetTTFLabelWrap(getlocal("vipShop2_tip"),G_getLS(20,18),CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    tipLb:setAnchorPoint(ccp(0.5,1))
    tipLb:setPosition(ccp(G_VisibleSizeWidth*0.5,30+tipLb:getContentSize().height))
    self.bgLayer:addChild(tipLb)
    tipLb:setColor(G_ColorBlue)
        
    local tvY = tipLb:getPositionY()+10
    local tvH = self.headBg:getPositionY() - tvY - 10

    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,tvH+10))
    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth* 0.5,tvY))

    self.tvLen = acVipShop2VoApi:getShopListLen()
    self.hangNum = 3--一行显示数量

	local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-24,tvH),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(12,tvY))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    local topY=tvY+tvH
    local topHeight=G_VisibleSizeHeight-topY
    self.topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,topHeight))
    self.topforbidSp:setPosition(0,topY)
 
    self.bottomforbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,tvY))

    -- self.topforbidSp:setVisible(true)
    -- self.bottomforbidSp:setVisible(true)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acVipShopDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvLen
    elseif fn=="tableCellSizeForIndex" then
        local len = acVipShop2VoApi:getShopListLenByIndex(idx+1)
        return  CCSizeMake(G_VisibleSizeWidth-24,260 * math.ceil(len/self.hangNum)+60)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local len = acVipShop2VoApi:getShopListLenByIndex(idx+1)
        local cellWidth,cellHeight = G_VisibleSizeWidth-24,260 * math.ceil(len/self.hangNum)+60
        local function touch( ... )
        end
        local cellBg =LuaCCScale9Sprite:createWithSpriteFrameName("vipshop2_bg.png",CCRect(67, 49, 1, 2),touch)
        cellBg:setContentSize(CCSizeMake(cellWidth-4,cellHeight-10))
        cellBg:setAnchorPoint(ccp(0.5,0))
        cellBg:setPosition(ccp(cellWidth/2,8))
        cell:addChild(cellBg,1)

        cellWidth = cellWidth-4
        cellHeight = cellHeight-10

        local minVip = acVipShop2VoApi:getMinVipByIndex(idx+1)
        local vipSp = CCSprite:createWithSpriteFrameName("Vip"..minVip..".png")
        vipSp:setAnchorPoint(ccp(0.5,0.5))
        vipSp:setPosition(cellWidth*0.5,cellHeight - 23)
        cellBg:addChild(vipSp)
        local spaceW = (cellWidth-20)/self.hangNum
        local posX,posY = spaceW * 0.5 + 10,cellHeight - 60
        for i=1,len do
            local cellSp = CCSprite:createWithSpriteFrameName("vipshop2_cellBg.png")
            cellSp:setAnchorPoint(ccp(0.5,1))
            cellSp:setPosition(posX,posY)
            cellBg:addChild(cellSp)

            self:initCell(cellSp,idx+1,i)
            if i % self.hangNum == 0 then
                posX = spaceW * 0.5 + 10
                posY = posY - 260
            else
                posX = posX + spaceW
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


function acVipShopDialog:initCell(cellSp,index,subIndex)
    local shopCfg = acVipShop2VoApi:getShopListCfgIndex(index,subIndex)
    local acVo = acVipShop2VoApi:getAcVo()
    if shopCfg and shopCfg.r then
        local reward = FormatItem(shopCfg.r)
        local showItem
        for k,v in pairs(reward) do
            if v then
                showItem = v
            end
        end
        local buyNum = acVipShop2VoApi:getBuyNumByIndex(index,subIndex)
        local canBuyNum= math.max(0,shopCfg.limit - buyNum)
        local zheNum=math.floor((shopCfg.price - shopCfg.value)/shopCfg.price *100)
        local minVip = acVipShop2VoApi:getMinVipByIndex(index)

        local posX = cellSp:getContentSize().width*0.5
        local fontSize = G_getLS(20,18)
        local vipEnought = false
        if playerVoApi:getVipLevel() >= minVip then
            vipEnought = true
        end
        local lastNumLb = GetTTFLabel(vipEnought == true and getlocal("ac_redbagback_lb3",{canBuyNum,shopCfg.limit}) or getlocal("vipShop2_vip_limit",{minVip}),fontSize)
        lastNumLb:setAnchorPoint(ccp(0.5,0))
        lastNumLb:setPosition(posX,cellSp:getContentSize().height-35)
        
        if vipEnought == false then
            cellSp:addChild(lastNumLb,11)
            lastNumLb:setColor(G_PropertyColor26)
        else
            cellSp:addChild(lastNumLb,1)
        end


        -- 需要消耗的道具类型index
        local costType = shopCfg.valueType
        -- 对应的需要消耗的道具
        local costItem = FormatItem(acVo.acCfg.needTypeC[costType])[1]
        -- 对应资源当前拥有的数量
        local ownRes = 0
        if costItem.key == "gems" then -- 钻石
            ownRes = playerVoApi:getGems()
        else -- 普通资源
            local resTb = supplyShopVoApi:getResNumNow(costItem.key)
            ownRes = resTb.ownNum
        end

        local function touch(tag,object)
            if vipEnought == false then
                do return end
            end
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                if ownRes<shopCfg.value then
                    if costItem.key == "gems" then -- 钻石
                        -- 钻石不足
                        GemsNotEnoughDialog(nil,nil,shopCfg.value-playerVoApi:getGems(),self.layerNum+2,shopCfg.value)
                        do return end
                    else -- 普通资源
                        -- 当前拥有的资源数量
                        local resTb = supplyShopVoApi:getResNumNow(costItem.key)
                        local rType = resTb.type
                        local function callBack()
                            if self:checkCanRefresh() == true then
                                self:update()
                            end
                        end
                        G_showBuyResDialog(self.layerNum+2, rType, shopCfg.value, callBack)
                        do return end
                    end
                end

                local maxBuyNum = math.min(99,canBuyNum)
                local reward = FormatItem(shopCfg.r)
                local buyItem
                for k,v in pairs(reward) do
                    if v then
                        buyItem = v
                    end
                end
                local function sureToBuy(selectNum)
                    local totalCost = shopCfg.value * selectNum
                    -- 货币不足
                    if ownRes<totalCost then
                        if costItem.key == "gems" then -- 钻石
                            GemsNotEnoughDialog(nil,nil,shopCfg.value-playerVoApi:getGems(),self.layerNum+2,shopCfg.value)
                            do return end
                        else -- 普通资源
                            -- 当前拥有的资源数量
                            local resTb = supplyShopVoApi:getResNumNow(costItem.key)
                            local rType = resTb.type
                            local function callBack()
                                if self:checkCanRefresh() == true then
                                    self:update()
                                end
                            end
                            G_showBuyResDialog(self.layerNum+2, rType, shopCfg.value, callBack)
                            do return end
                        end
                    end

                    local function buyCallBack()
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("buyPropPrompt",{buyItem.name}),30)
                        self:update()
                    end
                    acVipShop2VoApi:buy(index,subIndex,selectNum,buyCallBack)
                end

                local costTb = {}
                costTb[costItem.type.."_"..costItem.key] = shopCfg.value
                smallDialog:showBuyPropsDialogWithSlider(self.layerNum+1,buyItem,costTb,sureToBuy,maxBuyNum)
            end
        end
        -- 检查tableview是否滑动
        local function checkTvScroll()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
        local icon, iconScale = G_getItemIcon(showItem, 80, true, self.layerNum,checkTvScroll)
        icon:setAnchorPoint(ccp(0.5,1))
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setPosition(posX,lastNumLb:getPositionY())
        cellSp:addChild(icon,1)

        G_showPropDetail2(showItem.key,icon,nil,nil,self.layerNum,88,0)

        local picNumsStr = GetTTFLabel("x"..showItem.num,fontSize)
        picNumsStr:setAnchorPoint(ccp(1,0))
        picNumsStr:setPosition(ccp(posX+40,icon:getPositionY()-80))
        cellSp:addChild(picNumsStr,2)

        local costStr2 = GetTTFLabel(FormatNumber(shopCfg.value),fontSize)
        costStr2:setAnchorPoint(ccp(0,0.5))
        costStr2:setPosition(posX-10,78)
        cellSp:addChild(costStr2,3)
        costStr2:setColor(G_ColorGreenLine)

        local goldIcon2 = G_getItemIcon(costItem, 40, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
        goldIcon2:setScale(1.2)
        goldIcon2:setAnchorPoint(ccp(1,0.5))
        goldIcon2:setPosition(costStr2:getPositionX(),costStr2:getPositionY())
        cellSp:addChild(goldIcon2,4)

        local btnLb = getlocal("buy")
        -- local btnLb = FormatNumber(shopCfg.value)
        if canBuyNum < 1 then
            btnLb =  getlocal("ac_zlhk_sellOut")
        end
        local btnItem1=GetButtonItem("vipshop2_btn2.png","vipshop2_btn2_down.png","vipshop2_btn2_down.png",touch,idx,btnLb,fontSize)
        btnItem1:setAnchorPoint(ccp(0.5,0))
        local btn1=CCMenu:createWithItem(btnItem1)
        btn1:setTouchPriority(-(self.layerNum-1)*20-2)
        btn1:setPosition(ccp(posX,8))
        cellSp:addChild(btn1,5)

        if canBuyNum<1 or vipEnought == false then
            btnItem1:setEnabled(false)
        end

        if zheNum>0 then
            local costStr = GetTTFLabel(FormatNumber(shopCfg.price),fontSize)
            costStr:setAnchorPoint(ccp(0,0.5))
            costStr:setPosition(posX-10,103)
            cellSp:addChild(costStr,6)
            costStr:setColor(G_ColorRed)

            local goldIcon = G_getItemIcon(costItem, 40, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
            goldIcon:setAnchorPoint(ccp(1,0.5))
            goldIcon:setPosition(costStr:getPositionX(),costStr:getPositionY())
            cellSp:addChild(goldIcon,7)

            local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
            rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
            rline:setPosition(ccp(costStr:getPositionX(),costStr:getPositionY()))
            rline:setAnchorPoint(ccp(0,0.5))
            cellSp:addChild(rline,8)

            local pic = "vipshop2_green.png"
            if shopCfg.color == 2 then
                pic = "vipshop2_blue.png"
            elseif shopCfg.color > 2 then
                pic = "vipshop2_red.png"
            end
            local sellIcon = CCSprite:createWithSpriteFrameName(pic)
            sellIcon:setAnchorPoint(ccp(0.5,0.5))
            sellIcon:setPosition(10,cellSp:getContentSize().height-10)
            cellSp:addChild(sellIcon,10)

            -- local saleNumStr = GetTTFLabel("-"..zheNum.."%",fontSize)
            -- saleNumStr:setAnchorPoint(ccp(0.5,0.5))
            -- saleNumStr:setPosition(sellIcon:getContentSize().width*0.5,sellIcon:getContentSize().height*0.5)
            -- sellIcon:addChild(saleNumStr)
            -- saleNumStr:setRotation(-30)

            local saleNumBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function( ... ) end)
            sellIcon:addChild(saleNumBg)

            local midY = saleNumBg:getContentSize().height*0.5+4
            local scale=0.6
            local spPic="ac_zglb_red_"
            local sp=G_addSp(saleNumBg, ccp(0,midY), spPic.."10.png", {anchorCcp=ccp(0,0.5)})
            local sx=sp:getPositionX()+sp:getContentSize().width*scale
            sp:setScale(scale)

            local len = string.len(zheNum)
            for i=1,len do
                local picStr=spPic..string.sub(zheNum, i, i)..".png"
                local sp2=G_addSp(saleNumBg, ccp(sx,midY), picStr, {anchorCcp=ccp(0,0.5)})
                sp2:setScale(scale)
                sx = sp2:getPositionX()+sp2:getContentSize().width*scale
            end

            local sp=G_addSp(saleNumBg, ccp(sx,midY), spPic.."11.png", {anchorCcp=ccp(0,0.5)})
            sp:setScale(scale)
            sx = sp:getPositionX()+sp:getContentSize().width*scale
            saleNumBg:setContentSize(CCSizeMake(sx,sp:getContentSize().height*scale))
            saleNumBg:setAnchorPoint(ccp(0.5,0.5))
            saleNumBg:setPosition(sellIcon:getContentSize().width*0.5,sellIcon:getContentSize().height*0.5)
            saleNumBg:setRotation(-15)
            saleNumBg:setOpacity(0)
        else
            costStr2:setPositionY(90)
            goldIcon2:setPositionY(costStr2:getPositionY())
        end

        if vipEnought==false then
            local function tmpFunc()
          
            end
            local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
            maskSp:setOpacity(180)
            maskSp:setContentSize(cellSp:getContentSize())
            maskSp:setPosition(getCenterPoint(cellSp))
            cellSp:addChild(maskSp,9)
        end
    end
end


function acVipShopDialog:update()
    if self.headBg then
        local vipRechargeLabel = tolua.cast(self.headBg:getChildByTag(22),"CCLabelTTF")
        if vipRechargeLabel then
            vipRechargeLabel:setString(tostring(playerVoApi:getGems()))
        end
    end
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end


--用户处理特殊需求,没有可以不写此方法
function acVipShopDialog:doUserHandler()
end

function acVipShopDialog:tick()

end

function acVipShopDialog:updateGemShow()
    -- 显示钻石数量
    local vipRechargeLabel=GetTTFLabel(tostring(playerVoApi:getGems()),20,true)
    vipRechargeLabel:setAnchorPoint(ccp(1,0.5))
    vipRechargeLabel:setPosition(ccp(self.headBg:getContentSize().width - 20,30))
    self.headBg:addChild(vipRechargeLabel)
    vipRechargeLabel:setTag(22)

    local goldSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    goldSp:setAnchorPoint(ccp(1,0.5))
    self.headBg:addChild(goldSp)
    goldSp:setPosition(ccp(vipRechargeLabel:getPositionX() - vipRechargeLabel:getContentSize().width - 5,vipRechargeLabel:getPositionY()))

    local percentage=0
    local vipLevelCfg=Split(playerCfg.vipLevel,",")
    local gem4vipCfg=Split(playerCfg.gem4vip,",")

    local vipLevel=playerVoApi:getVipLevel()
    local nextLevelGems=0
    local needGems = 0
    if tostring(vipLevel) == tostring(vipLevelCfg[SizeOfTable(vipLevelCfg)]) then
      percentage=1
    else
      local curLevelGems=0
      if vipLevel>0 then
        curLevelGems=gem4vipCfg[vipLevel]
      end
      nextLevelGems=gem4vipCfg[vipLevel+1]
      local needGems=nextLevelGems-curLevelGems
      local buyGems=playerVoApi:getVipExp()-curLevelGems
      percentage=buyGems/needGems
    end
    if percentage<0 then
      percentage=0
    end
    if percentage>1 then
      percentage=1
    end
    local precentStr = getlocal("scheduleChapter",{playerVoApi:getVipExp(),nextLevelGems})
    AddProgramTimer(self.headBg,ccp(419,65),10,13,precentStr,"vipshop2_bar2.png", "vipshop2_bar1.png",11,0.9,0.9)
    local timerSprite = tolua.cast(self.headBg:getChildByTag(10),"CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(13),"CCLabelTTF")
    timerSprite:setPercentage(percentage*100)
    timerLabel:setString(precentStr)
    if tonumber(vipLevel) >= tonumber(playerVoApi:getMaxLvByKey("maxVip")) then
       timerSprite:setPercentage(100)
    end
    
    local vipStr = ""
    if tostring(vipLevel) == tostring(playerVoApi:getMaxLvByKey("maxVip")) then
        vipStr = getlocal("richMan")
    else
        local nextVip=vipLevel+1
        local nextGem=gem4vipCfg[nextVip]
        local needGem=nextGem-playerVoApi:getVipExp()
        vipStr = vipStr..getlocal("nextVip",{needGem,nextVip})
    end

    local vipDescLabel=GetTTFLabelWrap(vipStr,G_getLS(20,18),CCSizeMake(390,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom,"Helvetica-Bold")
    vipDescLabel:setAnchorPoint(ccp(0,0))
    vipDescLabel:setPosition(ccp(238,80))
    self.headBg:addChild(vipDescLabel)
    vipDescLabel:setColor(ccc3(254,228,71))

    --VIP图标显示
    local vipLevelIcon=CCSprite:createWithSpriteFrameName("Vip"..vipLevel..".png")
    vipLevelIcon:setAnchorPoint(ccp(0,0.5))
    vipLevelIcon:setPosition(238,30)
    self.headBg:addChild(vipLevelIcon)
end

function acVipShopDialog:dispose()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/vipshop2_topBg.jpg")
	self.headBg=nil
    self.tvLen = nil
    self.hangNum = nil
    self.tv = nil
    self=nil
    spriteController:removePlist("public/vipShop2Images.plist")
    spriteController:removeTexture("public/vipShop2Images.pvr.ccz")
end




