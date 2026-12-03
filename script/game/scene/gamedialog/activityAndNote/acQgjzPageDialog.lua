acQgjzPageDialog={}

function acQgjzPageDialog:new(parent)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    G_ap("public/newYearImages")
	return nc
end

function acQgjzPageDialog:init(layerNum,pageNum,sy,callFun)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self:initTableView(layerNum,pageNum,sy,callFun)
	return self.bgLayer
end

function acQgjzPageDialog:initTableView(layerNum,pageNum,sy,callFun)
    local vo=acQgjzVoApi:getAcVo()

    local titleBkg = CCSprite:createWithSpriteFrameName("ac_double112018_bkg3.png")
    local btnStr1, btnStr2 = "BtnOkSmall.png","BtnOkSmall_Down.png"
    local giftNameColor = ccc3(101,227,254)
    local btnY = 80

    if vo and vo.appear then
        if vo.appear == 6 then
            titleBkg = CCSprite:createWithSpriteFrameName("ac_qgjz_giftTitle_v"..vo.appear..".png")
            titleBkg:setAnchorPoint(ccp(0.5, 1))
            btnStr1, btnStr2 = "newUI_btn5.png","newUI_btn5.png"
            giftNameColor = G_ColorWhite
            btnY = G_is5x(195, 60)
        elseif vo.appear >= 4 then
            titleBkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_qgjz_giftNameBg_v4.png",CCRect(42,5,2,1),function () end)
            titleBkg:setContentSize(CCSizeMake(400, 41))
            btnStr1, btnStr2 = "newYear_btn_yellow.png","newYear_btnDown_yellow.png"
            giftNameColor = ccc3(254, 198, 225)
        end
    end
    titleBkg:setPosition(G_VisibleSizeWidth*0.5,sy)
    self.bgLayer:addChild(titleBkg)

    local titleStr
    if vo and vo.appear and vo.appear>1 then
        local wordVer = vo.appear
        if vo.appear == 6 then
            wordVer = 5
        end
        titleStr = getlocal("ac_qgjz_tab2_gift_title"..pageNum.."_v"..wordVer)
    else
        titleStr = getlocal("ac_qgjz_tab2_gift_title"..pageNum)
    end
    local titleLb=GetTTFLabel(titleStr,G_getLS(25,18))
    titleLb:setPosition(titleBkg:getContentSize().width*0.5,titleBkg:getContentSize().height*0.5)
    titleLb:setColor(giftNameColor)
    titleBkg:addChild(titleLb)

    local cost=vo.sellGift[pageNum].price

    if vo and vo.appear == 6 then
        titleLb:setPositionY(G_getH(titleBkg)/2+2)
        self:addItemInfoV6(titleBkg, pageNum)
    else
        self:addItemInfo(titleBkg, pageNum)
    end

    local costNum=vo.sellGift[pageNum].price
    local function buyHandler()
        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.qgjz then
                    acQgjzVoApi:updata(sData.data.qgjz)
                end
                FormatItem2(sData.data.qgjz.r,true,true)

                local playerGem=playerVoApi:getGems()
                playerVoApi:setGems(playerGem-costNum)

                G_dadian2("ac_qgjz_a"..pageNum,1)

               callFun()
            end
        end
        if vo.buy-vo.bought<1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qgjz_lb30"),30)
        else
            local function sureFun()
                socketHelper:qgjz_shop(1,pageNum,getRawardCallback)
            end
            G_checkGem(costNum,getlocal("ac_jhxg_lb4",{costNum}),self.layerNum,sureFun)
        end
    end

    local buyItem=GetButtonItem(btnStr1, btnStr2,btnStr2,buyHandler,2,getlocal("youhua_buyNum"),25)
    local buyMenu=CCMenu:createWithItem(buyItem)
    buyMenu:setAnchorPoint(ccp(0.5,0))
    buyMenu:setPosition(G_SW/2, btnY)
    buyMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer:addChild(buyMenu)

    local goldIconAddH=18
    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(1,0.5))
    goldIcon1:setPosition(buyItem:getContentSize().width/2,buyItem:getContentSize().height+goldIconAddH)
    buyItem:addChild(goldIcon1)

    local costLb1 = GetTTFLabel(cost, 25)
    costLb1:setAnchorPoint(ccp(0,0.5))
    costLb1:setPosition(ccp(buyItem:getContentSize().width/2,buyItem:getContentSize().height+goldIconAddH))
    buyItem:addChild(costLb1)
end

function acQgjzPageDialog:addItemInfoV6(titleBkg, pageNum)
    local vo=acQgjzVoApi:getAcVo()

    local item=FormatItem(vo.sellGift[pageNum].r,nil,true)
    local itemNum = #item
    local eachLineNum = math.min(itemNum, 5)
    local iconSpaceX = 20
    local iconSpaceY = 20
    local iconW = 80

    local iconBeginX = (G_SW-(iconSpaceX+iconW)*eachLineNum+iconSpaceX)/2+iconW/2
    local iconBeginY = titleBkg:getPositionY() - 115
    if itemNum <= eachLineNum then
        iconBeginY = titleBkg:getPositionY() - 180
    end

    local rowNum = math.ceil(itemNum/4)
    for i = 1, rowNum, 1 do
        for ii = 1, eachLineNum, 1 do
            local itemIdx = (i - 1)*eachLineNum + ii
            if item[itemIdx] then
                local iconX = iconBeginX + (ii-1)*(iconSpaceX+iconW)
                local iconY = iconBeginY - (i-1)*(iconSpaceY+iconW)
                G_addItem(self.bgLayer, self.layerNum, ccp(iconX, iconY), iconW, item[itemIdx], {anchorCcp = ccp(0.5,0.5),isShowNum=true,touchNum=2,showFdj=true,layerNum=self.layerNum})
            end
        end
    end
end

function acQgjzPageDialog:addItemInfo(titleBkg, pageNum)
    local vo=acQgjzVoApi:getAcVo()

    local item=FormatItem(vo.sellGift[pageNum].r,nil,true)
    local len=math.min(#item,5)
    local cellH,cellSpace = 75,0
    if G_isIphone5() == true or G_isIphoneX() == true then
        cellH = 80
        cellSpace = 5
    end
    for i=1,len do
        local cellBkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(25, 25, 5, 5), function () end)
        cellBkg:setContentSize(CCSizeMake(460,cellH))
        cellBkg:setAnchorPoint(ccp(0, 1))
        cellBkg:setPosition(90,titleBkg:getPositionY()-G_getH(titleBkg)*0.5-cellSpace-(i-1)*(cellH+cellSpace))
        local itemSize = 60
        local iconPosX = 15
        if vo and vo.appear and vo.appear >= 4 then
            cellBkg:setOpacity(0)
            local cellBkg1 = LuaCCScale9Sprite:createWithSpriteFrameName("ac_qgjz_cellBg_v4.png", CCRect(44, 46, 1, 1), function () end)
            cellBkg1:setContentSize(CCSizeMake(460,94))
            cellBkg1:setAnchorPoint(ccp(0, 0.5))
            cellBkg1:setScaleY((cellH - 5)/94)
            cellBkg1:setPosition(0, cellH/2)
            cellBkg:addChild(cellBkg1, 1)

            itemSize = 50
            iconPosX = 20
        end
        self.bgLayer:addChild(cellBkg)
        local bgW=cellBkg:getContentSize().width
        local bgH=cellBkg:getContentSize().height

        local item1=item[i]
        local icon = G_getItemIcon(item1,itemSize,true,self.layerNum)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(iconPosX,bgH*0.5)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        cellBkg:addChild(icon, 2)

        if item1.type ~= "minister" then
            G_showPropDetail2(item1.key,icon,nil,nil,self.layerNum,88,0)
        end

        local nameLb=GetTTFLabelWrap(item1.name,G_getLS(25,20),CCSizeMake(280,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,0.5))
        nameLb:setPosition(100,bgH*0.5)
        cellBkg:addChild(nameLb, 2)

        local numLb=GetTTFLabel("x"..item1.num,22)
        numLb:setAnchorPoint(ccp(0,0.5))
        numLb:setPosition(390,bgH*0.5)
        cellBkg:addChild(numLb, 2)
    end    
end

function acQgjzPageDialog:tick( )
    
end

function acQgjzPageDialog:dispose()
    G_rp("public/newYearImages")
end