-- 火线补给 第2页（VIP特权商店）
supplyShopMainDialogTab2=commonDialog:new()

function supplyShopMainDialogTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.headBg=nil
    self.tvLen = nil

    return nc
end 

function supplyShopMainDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    require "luascript/script/game/gamemodel/activity/acVipShop2VoApi"
    local acVo = acVipShop2VoApi:getAcVo()
	if acVo then
		local function show( ... )
            local function callFun()
                if self and self:checkCanRefresh() == true then
                    self:initTableView()
                end
            end

            -- 请求军装模块数据
            if base.armyUniformSwitch==1 then
                armyUniformVoApi:requestInit(callFun)
            else
                callFun()
            end
		end
		acVipShop2VoApi:getAcData(show)
	end

    return self.bgLayer
end

function supplyShopMainDialogTab2:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.headBg = CCSprite:create("public/supplyShop/supplyVipShop_banner.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.headBg:setAnchorPoint(ccp(0.5,0))
    self.headBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-self.headBg:getContentSize().height-80))
    self.bgLayer:addChild(self.headBg)

    G_addWrapLb(self.headBg, ccp(180, 160), getlocal("vipShop2_desc"), G_getLS(20,14), G_SW-200, {anchorCcp=ccp(0,1)})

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
        self.parent:close()
    end
    local rechargeItem=GetButtonItem("supplyVipShop_charge.png","supplyVipShop_charge.png","supplyVipShop_charge.png",rechargeHandler,nil,"",G_getLS(22,18))
    local rechargeMenu=CCMenu:createWithItem(rechargeItem)
    rechargeMenu:setPosition(ccp(490,40))
    rechargeMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.headBg:addChild(rechargeMenu)

    local tipLb=GetTTFLabelWrap(getlocal("vipShop2_tip"),G_getLS(20,18),CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    tipLb:setAnchorPoint(ccp(0.5,1))
    tipLb:setPosition(ccp(G_VisibleSizeWidth*0.5,30+tipLb:getContentSize().height))
    self.bgLayer:addChild(tipLb)
    tipLb:setColor(G_weakWarningColor)
        
    local tvY = tipLb:getPositionY()+10
    local tvH = self.headBg:getPositionY() - tvY - 10

    self.tvLen = acVipShop2VoApi:getShopListLen()
    self.hangNum = 4--一行显示数量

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

    --以下代码处理上下遮挡层
    local function forbidClick()
    
    end
    local topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),forbidClick)
    topforbidSp:setTouchPriority(-(self.layerNum-1)*20-3)
    topforbidSp:setAnchorPoint(ccp(0,0))
    local bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),forbidClick)
    bottomforbidSp:setTouchPriority(-(self.layerNum-1)*20-3)
    bottomforbidSp:setAnchorPoint(ccp(0,1))

    self.bgLayer:addChild(topforbidSp)
    self.bgLayer:addChild(bottomforbidSp)

    local topY=tvY+tvH
    local topHeight=G_VisibleSizeHeight-topY
    topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,topHeight))
    topforbidSp:setPosition(0,topY)
 
    bottomforbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))

    topforbidSp:setVisible(false)
    bottomforbidSp:setVisible(false)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function supplyShopMainDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvLen
    elseif fn=="tableCellSizeForIndex" then
        local len = acVipShop2VoApi:getShopListLenByIndex(idx+1)
        return  CCSizeMake(G_VisibleSizeWidth-10,190 * math.ceil(len/self.hangNum)+10)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local len = acVipShop2VoApi:getShopListLenByIndex(idx+1)
        local cellWidth,cellHeight = G_VisibleSizeWidth-10,190 * math.ceil(len/self.hangNum)+10
        local function touch( ... )
        end

        G_addSp(cell, ccp(cellWidth/2,cellHeight-8), "supplyVipShop_headerBg.png", {anchorCcp=ccp(0.5,1)})
        local cellBg =LuaCCScale9Sprite:createWithSpriteFrameName("vipshop2_bg.png",CCRect(67, 49, 1, 2),touch)
        cellBg:setContentSize(CCSizeMake(cellWidth-4,cellHeight-10))
        cellBg:setAnchorPoint(ccp(0.5,0))
        cellBg:setPosition(ccp(cellWidth/2,8))
        cellBg:setOpacity(0)
        cell:addChild(cellBg,1)

        cellWidth = cellWidth
        cellHeight = cellHeight-10

        local minVip = acVipShop2VoApi:getMinVipByIndex(idx+1)
        local vipSp = CCSprite:createWithSpriteFrameName("Vip"..minVip..".png")
        vipSp:setAnchorPoint(ccp(0.5,0.5))
        vipSp:setPosition(cellWidth*0.5,cellHeight - 23)
        cellBg:addChild(vipSp)
        local spaceW = (cellWidth-20)/self.hangNum
        local posX,posY = spaceW * 0.5 + 0,cellHeight - 45
        for i=1,len do
            local cellSp = CCSprite:createWithSpriteFrameName("supplyShop_itemBg.png")
            cellSp:setAnchorPoint(ccp(0.5,1))
            cellSp:setPosition(posX,posY)
            cellBg:addChild(cellSp)

            self:initCell(cellSp,idx+1,i)
            if i % self.hangNum == 0 then
                posX = spaceW * 0.5 + 0
                posY = posY - 180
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

function supplyShopMainDialogTab2:initCell(cellSp,index,subIndex)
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
        --剩余购买数量
        local lastNumLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{canBuyNum,shopCfg.limit}),fontSize)
        lastNumLb:setAnchorPoint(ccp(0.5,0))
        lastNumLb:setPosition(posX,40)
        if G_isIphoneX() == true then
            lastNumLb:setPosition(posX,35)
        end
        cellSp:addChild(lastNumLb,1)
        
        -- if vipEnought == false then
        --     cellSp:addChild(lastNumLb,11)
        --     lastNumLb:setColor(G_PropertyColor26)
        -- else
        --     cellSp:addChild(lastNumLb,1)
        -- end

        -- 需要消耗的道具类型index
        local costType = shopCfg.valueType
        -- 对应的需要消耗的道具
        local costItem = FormatItem(acVo.acCfg.needTypeC[costType])[1]
        -- 对应资源当前拥有的数量
        local ownRes = 0
        if costItem.key == "gems" then -- 钻石
            ownRes = playerVoApi:getGems()
        elseif costItem.type == "aum" then -- 军装
            ownRes = armyUniformVoApi:getPropList(costItem.key)
        elseif costItem.type == "svip" then -- vip红钻
            ownRes = vipVoApi:getVipPropCount(costItem.key)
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
                    elseif costItem.type == "aum" then -- 军装
                        G_showTipsDialog(getlocal("ac_wxtm_lb3"))
                        do return end
                    elseif costItem.type == "svip" then -- 红钻
                        G_showTipsDialog(getlocal("notenoughprop"))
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
                            GemsNotEnoughDialog(nil,nil,totalCost-playerVoApi:getGems(),self.layerNum+2,totalCost)
                            do return end
                        elseif costItem.type == "aum" then -- 军装
                            G_showTipsDialog(getlocal("ac_wxtm_lb3"))
                            do return end
                        elseif costItem.type == "svip" then -- 红钻
                            G_showTipsDialog(getlocal("notenoughprop"))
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
                            G_showBuyResDialog(self.layerNum+2, rType, totalCost, callBack)
                            do return end
                        end
                    end

                    local function buyCallBack()
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("buyPropPrompt",{buyItem.name}),30)
                        self:update()
                    end
                    acVipShop2VoApi:buy(index,subIndex,selectNum,buyCallBack)
                end

                -- local costTb = {}
                -- costTb[costItem.type.."_"..costItem.key] = shopCfg.value
                -- smallDialog:showBuyPropsDialogWithSlider(self.layerNum+1,buyItem,costTb,sureToBuy,maxBuyNum)

                local params = {} -- newSmall的基础参数
                params.layerNum = self.layerNum + 1
                params.titleStr = " "
                params.width = 540
                params.height = 500
                params.jpgBg = true

                params.dataTb = {} -- newSmall的特殊处理参数
                params.dataTb.selectCallBack = sureToBuy
                params.dataTb.item = buyItem
                params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
                params.dataTb.selectMax = maxBuyNum
                params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
                params.dataTb.costItem = { pic = costItem.pic, num = shopCfg.value, scale = 0.35}
                G_showSelectNumNewSD(params)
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
        icon:setPosition(posX,cellSp:getContentSize().height-35)
        cellSp:addChild(icon,1)
        if showItem.type == "p" then
            G_showPropDetail2(showItem.key,icon,nil,nil,self.layerNum,88,0)
        end

        local picNumsStr = GetTTFLabel("x"..showItem.num,fontSize)
        picNumsStr:setAnchorPoint(ccp(1,0))
        picNumsStr:setPosition(ccp(posX+40,icon:getPositionY()-80))
        cellSp:addChild(picNumsStr,2)

        local btnLb = FormatNumber(shopCfg.value)
        if canBuyNum < 1 then
            btnLb =  getlocal("ac_zlhk_sellOut")
        end
        if costItem.key == "gems" then
            btnLb = shopCfg.value
        end
        local btnItem1=GetButtonItem("supplyShop_btn_itemBuy.png","supplyShop_btn_itemBuy.png","supplyShop_btn_itemBuy.png",touch,idx,btnLb,fontSize,11)
        btnItem1:setAnchorPoint(ccp(0.5,0))
        local btn1=CCMenu:createWithItem(btnItem1)
        btn1:setTouchPriority(-(self.layerNum-1)*20-2)
        btn1:setPosition(ccp(posX,0))
        cellSp:addChild(btn1,5)
        local tabBtnLabel=tolua.cast(btnItem1:getChildByTag(11),"CCLabelTTF")
        if ownRes<shopCfg.value then
            tabBtnLabel:setColor(G_notOwnedColor)
        end
        
        local goldIcon2 = G_getItemIcon(costItem, 30, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
        goldIcon2:setAnchorPoint(ccp(0,0.5))
        goldIcon2:setPosition(20,G_getH(btnItem1)/2)
        goldIcon2:setTouchPriority(-(self.layerNum-1)*20-3)
        btnItem1:addChild(goldIcon2,4)

        if canBuyNum<1 or vipEnought == false then
            btnItem1:setEnabled(false)
        end
        if canBuyNum<1 then
            goldIcon2:setVisible(false)
        end

        if zheNum>0 then
            -- local costStr = GetTTFLabel(shopCfg.price,fontSize)
            -- costStr:setAnchorPoint(ccp(0,0.5))
            -- costStr:setPosition(posX-10,103)
            -- cellSp:addChild(costStr,6)
            -- costStr:setColor(G_ColorRed)

            -- local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
            -- goldIcon:setAnchorPoint(ccp(1,0.5))
            -- goldIcon:setPosition(costStr:getPositionX(),costStr:getPositionY())
            -- cellSp:addChild(goldIcon,7)

            -- local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
            -- rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
            -- rline:setPosition(ccp(costStr:getPositionX(),costStr:getPositionY()))
            -- rline:setAnchorPoint(ccp(0,0.5))
            -- cellSp:addChild(rline,8)

            local pic = "supplyShop_discount_1.png"
            if shopCfg.color == 2 then
                pic = "supplyShop_discount_2.png"
            elseif shopCfg.color > 2 then
                pic = "supplyShop_discount_3.png"
            end
            local sellIcon = CCSprite:createWithSpriteFrameName(pic)
            sellIcon:setAnchorPoint(ccp(0,1))
            sellIcon:setPosition(0, cellSp:getContentSize().height)
            cellSp:addChild(sellIcon,10)

            G_addLb(sellIcon, ccp(10, G_getH(sellIcon)/2), getlocal("ac_ghost_lb3", {-zheNum}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
        else
            -- costStr2:setPositionY(90)
            -- goldIcon2:setPositionY(costStr2:getPositionY())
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

function supplyShopMainDialogTab2:update()
    if self.headBg then
        local vipRechargeLabel = tolua.cast(self.headBg:getChildByTag(22),"CCLabelTTF")
        if vipRechargeLabel then
            vipRechargeLabel:setString(tostring(playerVoApi:getGems()))
        end
        local redGemLb = tolua.cast(self.headBg:getChildByTag(23),"CCLabelTTF")
        if redGemLb then
            redGemLb:setString(vipVoApi:getVipPropCount("p1"))
        end
    end
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

--用户处理特殊需求,没有可以不写此方法
function supplyShopMainDialogTab2:doUserHandler()
end

function supplyShopMainDialogTab2:tick()

end

function supplyShopMainDialogTab2:updateUI()
    if self ~= nil and self.tv ~= nil then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function supplyShopMainDialogTab2:updateGemShow()
    local vipLevel=playerVoApi:getVipLevel()
    local vipLevelCfg=Split(playerCfg.vipLevel,",")
    local gem4vipCfg=Split(playerCfg.gem4vip,",")
    local maxVip = playerVoApi:getMaxLvByKey("maxVip")
    -- 显示钻石数量
    local gemY = 55
    local iconX = G_getW(self.headBg) - 120
    local lbX = iconX + 20

    if vipLevel < maxVip then
        gemY = 40
    else -- 红钻数量
        local lb_redGem = G_addLb(self.headBg, ccp(lbX, gemY - 30), vipVoApi:getVipPropCount("p1"), 20, {anchorCcp=ccp(0, 0.5), childNum=1, tag=23})
        local redVipSp = G_addSp(self.headBg, ccp(iconX, G_getPy(lb_redGem)), "other_pIcon_svip_p1.png", {anchorCcp=ccp(0.5, 0.5), scale=0.35})
    end

    local vipRechargeLabel=G_addLb(self.headBg, ccp(lbX, gemY), playerVoApi:getGems(), 20, {anchorCcp=ccp(0, 0.5), childNum=1, tag=22})
    local goldSp=G_addSp(self.headBg, ccp(iconX, G_getPy(vipRechargeLabel)), "IconGold.png", {anchorCcp=ccp(0.5, 0.5), scale=1})
    local percentage=0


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
    AddProgramTimer(self.headBg,ccp(330,40),10,13,precentStr,"supplyVipShop_proBg.png", "supplyVipShop_pro.png",11,1,1,nil,18)
    local timerSprite = tolua.cast(self.headBg:getChildByTag(10),"CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(13),"CCLabelTTF")
    timerSprite:setPercentage(percentage*100)
    timerLabel:setString(precentStr)
    if tonumber(vipLevel) >= tonumber(playerVoApi:getMaxLvByKey("maxVip")) then
       timerSprite:setPercentage(100)
    end
    G_addSp(timerSprite, ccp(10,G_getH(timerSprite)/2), "vipPoint.png", {anchorCcp=ccp(1,0.5),scale=0.6})
    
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
    vipDescLabel:setPosition(ccp(200,60))
    self.headBg:addChild(vipDescLabel)
    vipDescLabel:setColor(ccc3(254,228,71))

    --VIP图标显示
    local vipLevelIcon=CCSprite:createWithSpriteFrameName("Vip"..vipLevel..".png")
    vipLevelIcon:setAnchorPoint(ccp(0,0.5))
    vipLevelIcon:setPosition(50,40)
    self.headBg:addChild(vipLevelIcon)
end

function supplyShopMainDialogTab2:dispose()
    self.headBg=nil
    self.tvLen = nil
    self.hangNum = nil
    self.tv = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/vipshop2_topBg.jpg")
end
