alienWeaponStoneDialogTab4={}

function alienWeaponStoneDialogTab4:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.shopTb = nil
    nc.itemNum = 0
    nc.tv = nil

    return nc
end

function alienWeaponStoneDialogTab4:resetTab()
    for k,v in pairs(self.allTabs) do
        v:setEnabled(false)
        v:setVisible(false)
        v:setPosition(ccp(9999,9999))
    end
    self.panelLineBg:setVisible(false) 
end

function alienWeaponStoneDialogTab4:init(layerNum,parent)

    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local funcBg = CCSprite:create("public/alienStone/alien_stone_shop_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    funcBg:setAnchorPoint(ccp(0.5,1))
    funcBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-145)
    self.bgLayer:addChild(funcBg)

    local function onInfoFunc()
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("aw_stone_shop_info_3"),getlocal("aw_stone_shop_info_2"),getlocal("aw_stone_shop_info_1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem = GetButtonItem("ladder_help_btn.png","ladder_help_btn_down.png","ladder_help_btn_down.png",onInfoFunc)
    infoItem:setPosition(ccp(funcBg:getContentSize().width-55,funcBg:getContentSize().height-35))

    -- 小助手
    local girlImg = CCSprite:createWithSpriteFrameName("alien_stone_shop_girl.png")
    -- girlImg:setScale((funcBg:getContentSize().height)/girlImg:getContentSize().height)
    girlImg:setAnchorPoint(ccp(0,0))
    girlImg:setPosition(ccp(15,0))
    funcBg:addChild(girlImg,1)

    local descBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("alien_stone_effect_label_bg.png",CCRect(45,25,5,5),function()end)
    descBgSp:setContentSize(CCSizeMake(funcBg:getContentSize().width-girlImg:getContentSize().width-50,120))
    descBgSp:setAnchorPoint(ccp(0,0.5))
    descBgSp:setPosition(girlImg:getPositionX()+girlImg:getContentSize().width+10,funcBg:getContentSize().height/2+15)
    funcBg:addChild(descBgSp,2)

    -- 提示文字
    local descLb=GetTTFLabelWrap(getlocal("aw_stone_shop_desc"),G_getLS(22,18),CCSizeMake(descBgSp:getContentSize().width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(getCenterPoint(descBgSp))
    descBgSp:addChild(descLb,1)

    local function onSaleFunc()
        local function closeCallBack()
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
            self:refreshResNum()
        end
        alienWeaponStoneVoApi:showStoneSaleSmallDialog(self.layerNum+1,closeCallBack)
    end
    local saleItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",onSaleFunc,nil,getlocal("aw_stone_sale"),25)
    saleItem:setScale(0.7)
    saleItem:setAnchorPoint(ccp(1,0))
    saleItem:setPosition(ccp(funcBg:getContentSize().width-30,25))

    local btnMenu = CCMenu:createWithItem(saleItem)
    btnMenu:addChild(infoItem)
    btnMenu:setPosition(ccp(0,0))
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    funcBg:addChild(btnMenu)

    local resSp1 = CCSprite:createWithSpriteFrameName("alien_stone_prop_1.png")
    resSp1:setAnchorPoint(ccp(0,0.5))
    resSp1:setPosition(girlImg:getPositionX()+girlImg:getContentSize().width-20,saleItem:getPositionY()+saleItem:getContentSize().height*0.7/2)
    local resScale = 50/resSp1:getContentSize().height
    resSp1:setScale(resScale)
    funcBg:addChild(resSp1)

    self.resNumLb1 = GetTTFLabel(FormatNumber(alienWeaponStoneVoApi:getHasCoinNum(1)),22)
    self.resNumLb1:setAnchorPoint(ccp(0,0.5))
    self.resNumLb1:setPosition(resSp1:getPositionX()+resSp1:getContentSize().width*resScale,resSp1:getPositionY())
    funcBg:addChild(self.resNumLb1)

    local resSp2 = CCSprite:createWithSpriteFrameName("alien_stone_prop_2.png")
    resSp2:setAnchorPoint(ccp(0,0.5))
    resSp2:setPosition(resSp1:getPositionX()+resSp1:getContentSize().width*resScale+62,resSp1:getPositionY())
    resSp2:setScale(resScale)
    funcBg:addChild(resSp2)

    self.resNumLb2 = GetTTFLabel(FormatNumber(alienWeaponStoneVoApi:getHasCoinNum(2)),22)
    self.resNumLb2:setAnchorPoint(ccp(0,0.5))
    self.resNumLb2:setPosition(resSp2:getPositionX()+resSp2:getContentSize().width*resScale,resSp1:getPositionY())
    funcBg:addChild(self.resNumLb2)

    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("adCommonBg.png",CCRect(318, 2, 2, 1),function()end)
    tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-445))
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(ccp(G_VisibleSizeWidth/2,0))
    self.bgLayer:addChild(tvBg)

    local topLineSp = CCSprite:createWithSpriteFrameName("aD_line2.png")
    topLineSp:setAnchorPoint(ccp(0.5,0))
    topLineSp:setPosition(ccp(G_VisibleSizeWidth/2,tvBg:getPositionY()+tvBg:getContentSize().height))
    self.bgLayer:addChild(topLineSp)

    self:initTableView()

    local function refreshListener(event,data)
        self:refreshResNum()
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("alienWeapon.stone.refreshProp",refreshListener)

    base:addNeedRefresh(self)

    return self.bgLayer
end

function alienWeaponStoneDialogTab4:initTableView()

    self.shopTb = alienStoneCfg.shopList
    self.itemNum = SizeOfTable(self.shopTb)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-455),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,10))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv,1)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
end

function alienWeaponStoneDialogTab4:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.itemNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(G_VisibleSizeWidth,150)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellWidth = G_VisibleSizeWidth
        local cellHeight = 150

        local index = idx + 1
        local shelfId = "i"..index
        if self.shopTb[shelfId] then
            local shelfData = self.shopTb[shelfId]

            local function cellClick(hd,fn,idx)
            end
            local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),cellClick)
            backSprie:setContentSize(CCSizeMake(cellWidth,cellHeight))
            backSprie:ignoreAnchorPointForPosition(false)
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:setAnchorPoint(ccp(0.5,0.5))
            backSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
            backSprie:setOpacity(0)
            cell:addChild(backSprie,1)

            local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("ladder_rank_cell_line.png",CCRect(39, 1, 1, 1),function()end)
            lineSp:setContentSize(CCSizeMake(cellWidth-30,lineSp:getContentSize().height))
            lineSp:setAnchorPoint(ccp(0.5,0))
            lineSp:setPosition(ccp(cellWidth/2,0))
            cell:addChild(lineSp)

            local propData = shelfData.reward
            propData = FormatItem(propData)
            propData = propData[1]
            -- 货品icon
            local propIcon=propData.pic
            -- 货品名称
            local namestr=propData.name
            -- 货品数量
            local propNum=propData.num
                
            local posX = 40
            if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                posX = 25
            end

            local propSp=G_getItemIcon(propData,80)
            local iconScale = 80/propSp:getContentSize().width
            propSp:setScale(iconScale)
            propSp:setAnchorPoint(ccp(0,0.5))
            propSp:setPosition(ccp(posX,backSprie:getContentSize().height/2))
            backSprie:addChild(propSp,1)

            local fontSize = 22
            if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                fontSize = 20
            end
            -- 名称
            local lbName=GetTTFLabelWrap(namestr,fontSize,CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            lbName:setAnchorPoint(ccp(0,1))
            lbName:setPosition(ccp(propSp:getPositionX()+propSp:getContentSize().width*iconScale+7,propSp:getPositionY()+propSp:getContentSize().height*iconScale/2))
            lbName:setColor(ccc3(77,192,255))
            backSprie:addChild(lbName,2)

            local descLb = GetTTFLabelWrap(getlocal(propData.desc),fontSize-2,CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            descLb:setAnchorPoint(ccp(0,1))
            descLb:setPosition(lbName:getPositionX(),lbName:getPositionY()-lbName:getContentSize().height-10)
            backSprie:addChild(descLb,2)
            
            -- 数量
            local pointLb=GetTTFLabel("x"..propNum,23)
            pointLb:setAnchorPoint(ccp(1,0))
            pointLb:setPosition(ccp(propSp:getContentSize().width-5,5))
            pointLb:setScale(1/iconScale)
            propSp:addChild(pointLb)

            local leftNum = shelfData.limit-alienWeaponStoneVoApi:getShopItemBuyId(shelfId)
            if shelfData.limit<=0 then
                leftNum = getlocal("infinity")
            end
            -- 价格
            local moneyNum = alienWeaponStoneVoApi:getShopItemPrice(shelfId)
            moneyNum=alienWeaponStoneVoApi:getBuff35Value(shelfId, moneyNum)
            -- 已有货币
            local hasCoinNum = alienWeaponStoneVoApi:getHasCoinNum(shelfData.costType)
            -- 兑换方法
            local function exchange()
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if type(leftNum)=="number" then
                        if leftNum<=0 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_shop_no_item"),28)
                            do return end
                        end
                    end
                    -- 货币不足
                    if hasCoinNum<moneyNum then
                        if shelfData.costType==3 then
                            local function sureCallBack( ... )
                                if self.parent then
                                    self.parent:close()
                                end
                            end
                            GemsNotEnoughDialog(nil,nil,moneyNum-hasCoinNum,self.layerNum+1,moneyNum,sureCallBack)
                        else
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_shop_no_prop",{getlocal("aw_stone_prop_name_"..shelfData.costType)}),28)
                        end
                        do return end
                    end

                    local maxBuyNum = 99
                    if type(leftNum)=="number" then
                        maxBuyNum = math.min(leftNum, maxBuyNum)
                    end

                    local function sureToBuy( buyNum )
                        local totalCost = alienWeaponStoneVoApi:getShopItemTotalCost(shelfId,buyNum)
                        totalCost=alienWeaponStoneVoApi:getBuff35Value(shelfId, totalCost)
                        -- 货币不足
                        if hasCoinNum<totalCost then
                            if shelfData.costType==3 then
                                local function sureCallBack( ... )
                                    if self.parent then
                                        self.parent:close()
                                    end
                                end
                                GemsNotEnoughDialog(nil,nil,totalCost-hasCoinNum,self.layerNum+1,totalCost,sureCallBack)
                            else
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_shop_no_prop",{getlocal("aw_stone_prop_name_"..shelfData.costType)}),28)
                            end
                            do return end
                        end

                        local function buyCallBack(rewardData)
                            alienWeaponStoneVoApi:addShopItem(shelfId,buyNum)
                            -- 扣掉花费钻石
                            if shelfData.costType==3 then
                                playerVoApi:setGems(playerVoApi:getGems()-totalCost)
                            end
                            if rewardData then
                                local reward = FormatItem(rewardData)
                                -- 处理获得的道具
                                if reward then
                                    -- 添加道具
                                    for k,v in pairs(reward) do
                                        G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num))
                                    end
                                    -- 显示获得动画
                                    G_showRewardTip(reward)
                                end
                            end
                            if self.tv then
                                local recordPoint=self.tv:getRecordPoint()
                                self.tv:reloadData()
                                self.tv:recoverToRecordPoint(recordPoint)
                            end
                            self:refreshResNum()
                        end
                        alienWeaponStoneVoApi:requestShopBuy(buyCallBack,shelfId,buyNum,shelfData.costType,totalCost)
                    end

                    local costTb = {}
                    if shelfData.costType==3 then
                        costTb["gem"]="alienStone_"..shelfId
                    else
                        costTb["alienStone_"..shelfData.costType]="alienStone_"..shelfId
                    end

                    smallDialog:showBuyPropsDialog("TankInforPanel.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,propData,costTb,sureToBuy,maxBuyNum,nil,getlocal("code_gift"))
                end
            end
            local exchangeItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",exchange)
            exchangeItem:setAnchorPoint(ccp(0.5,1))
            exchangeItem:setScale(0.7)
            exchangeItem:setPosition(ccp(backSprie:getContentSize().width-exchangeItem:getContentSize().width*0.7/2-30,backSprie:getContentSize().height/2+20))
            local exchangeBtn=CCMenu:createWithItem(exchangeItem)
            exchangeBtn:setTouchPriority(-(self.layerNum-1)*20-2)
            exchangeBtn:setPosition(0,0)
            backSprie:addChild(exchangeBtn,1)

            local picName = "alien_stone_prop_"..shelfData.costType..".png"
            if shelfData.costType==3 then
                picName = "IconGold.png"
            end
            local priceSp = CCSprite:createWithSpriteFrameName(picName)
            priceSp:setAnchorPoint(ccp(1,0.5))
            priceSp:setPosition(exchangeItem:getContentSize().width/2-13,exchangeItem:getContentSize().height/2)
            priceSp:setScale(50/priceSp:getContentSize().height)
            exchangeItem:addChild(priceSp)

            local priceLb = GetTTFLabel(FormatNumber(moneyNum),23)
            priceLb:setAnchorPoint(ccp(0,0.5))
            priceLb:setPosition(exchangeItem:getContentSize().width/2-4,exchangeItem:getContentSize().height/2)
            exchangeItem:addChild(priceLb)
            if hasCoinNum<moneyNum then
                priceLb:setColor(G_ColorRedFlower)
            end

            local leftNumLb = GetTTFLabelWrap(getlocal("aw_stone_shop_left",{leftNum}),20,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            leftNumLb:setAnchorPoint(ccp(0.5,0))
            leftNumLb:setPosition(exchangeItem:getPositionX(),backSprie:getContentSize().height/2+25)
            backSprie:addChild(leftNumLb,1)
            if type(leftNum)=="number" and leftNum<=0 then
                leftNumLb:setColor(G_ColorRedFlower)
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
        
    elseif fn=="ccScrollEnable" then
    end
end

function alienWeaponStoneDialogTab4:refreshResNum()
    if self.resNumLb1 then
        self.resNumLb1:setString(FormatNumber(alienWeaponStoneVoApi:getHasCoinNum(1)))
    end
    if self.resNumLb2 then
        self.resNumLb2:setString(FormatNumber(alienWeaponStoneVoApi:getHasCoinNum(2)))
    end
end

function alienWeaponStoneDialogTab4:tick()
    if G_isToday(alienWeaponStoneVoApi:getShopInitTime())==false then
        alienWeaponStoneVoApi:resetShopData()
        if self.tv then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function alienWeaponStoneDialogTab4:dispose()
    eventDispatcher:removeEventListener("alienWeapon.stone.refreshProp",self.refreshListener)
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.shopTb = nil
    self.itemNum = 0
    self.tv = nil
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienStone/alien_stone_shop_bg.jpg")
end


