
-- 船坞改造厂 商店
dockRefitShopDialogTab1={}

function dockRefitShopDialogTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.buyFlag = false

    G_ap("public/supplyShop/supplyShopImages")
    return nc
end

function dockRefitShopDialogTab1:dispose()
    if self.buyFlag == true then
        eventDispatcher:dispatchEvent("dockRefit.main.refresh",{oType="list"})
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    G_rj("public/dockRefit/dockRefit_bkg4.jpg")
    G_rp("public/supplyShop/supplyShopImages")
end

function dockRefitShopDialogTab1:init(layerNum,parent)

    self.layerNum = layerNum
    self.parent = parent

    self.bgLayer = CCLayer:create()
    self.bgLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:setPosition(0,0)

    G_addSp_noPlist(self.bgLayer, "public/dockRefit/dockRefit_bkg4.jpg", ccp(G_SW/2,G_SH-79), {anchorCcp=ccp(0.5,1), childNum=0})

    local costItem = FormatItem(dockRefitVoApi:getCfg("shopProp"), nil, nil)[1]
    local costItemSp = G_addItem(self.bgLayer, self.layerNum, ccp(25,G_SH-210), 40, costItem, {showFdj=true,anchorCcp=ccp(0,0.5),touchNum=6,isShowNum=false,isNoBg=true})
    self.costOwnNumLb = G_addWrapLb(self.bgLayer, ccp(G_getPx(costItemSp)+50, G_getPy(costItemSp)), dockRefitVoApi:getPropNum(costItem.key), 20, 120,{anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center"})

    self.nextRefreshLb = G_addWrapLb(self.bgLayer, ccp(G_SW-G_getPx(costItemSp), G_getPy(costItemSp)), " ", G_getLS(20,16), 280,{anchorCcp=ccp(1,0.5),lbType="right",lbTypeV="center"})

    self:initContent()
    
    return self.bgLayer
end

function dockRefitShopDialogTab1:initContent()

    if G_isNull(self.bgLayer) == true then
        do return end
    end

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    local shopList = dockRefitVoApi:getShopList()
    self.priceLbTb = {}

    local function clickCellHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        print(tag)
        local cellData = shopList[tag]
        local function buyCallBack(flag)
            if flag then
                FormatItem2(cellData.prop, nil, true)
            end
            if G_isNull(self.priceLbTb[tag]) == false then
                self.priceLbTb[tag]:setString("x"..dockRefitVoApi:getShopItemPrice(cellData))
            end
            if cellData.shop == 2 then
                self.buyFlag = true
            end
        end
        local getProp = FormatItem(cellData.prop, nil, true)[1]
        local costProp = FormatItem(cellData.price, nil, true)[1]
        local function confirm()
            local useProp = {[costProp.key]=dockRefitVoApi:getShopItemPrice(cellData)}
            dockRefitVoApi:requestShopBuy(buyCallBack,cellData.shop or 1,cellData.index,1,useProp) -- 只支持一次购买一个
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("dockRefit_shopBuyPrompt1",{getProp.name,dockRefitVoApi:getShopItemPrice(cellData),costProp.name}),nil,self.layerNum+1)
    end

    local oneRowNum = 3
    local posXTb = G_getIconSequencePosx(2, 200, G_SW/2, oneRowNum)
    local startPosY = G_SH - G_is5x(300, 250)
    local cellHeight = 200
    for k, v in pairs(shopList) do
        local idx = (k - 1) % oneRowNum
        local posY = startPosY-cellHeight*math.floor((k-1)/oneRowNum)
        local cellBg = G_addSp(self.contentBg, ccp(posXTb[idx+1], posY), "supplyShop_itemBg.png", {noTouch=true,anchorCcp=ccp(0.5,1), childNum=1})

        local item = FormatItem(v.prop, nil, nil)[1]
        G_addItem(cellBg, self.layerNum, ccp(G_getW(cellBg)/2,G_getH(cellBg)/2+15), 80, item, {anchorCcp=ccp(0.5,0.5),touchNum=3,isShowNum=true})
        
        local btn, btnmenu = G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg)/2,0), nil, "supplyShop_btn_itemBuy.png","supplyShop_btn_itemBuy.png", clickCellHandler, {tag=k, touchNum=3, anchorCcp=ccp(0.5,0), textWidth=90})

        local costItem = FormatItem(v.price, nil, nil)[1]
        local costItemSp = G_addItem(btn, self.layerNum, ccp(G_getW(btn)/2-10,G_getH(btn)/2), 45, costItem, {anchorCcp=ccp(1,0.5),touchNum=0,isShowNum=false,isNoBg=true})

        local priceLb = G_addWrapLb(btn, ccp(G_getW(btn)/2, G_getPy(costItemSp)), dockRefitVoApi:getShopItemPrice(v), 20, 80, {anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center"})
        self.priceLbTb[k] = priceLb
    end    
end

function dockRefitShopDialogTab1:tick()
    if G_isNull(self.bgLayer) == true then
        do return end
    end
    if G_isNull(self.costOwnNumLb) == false then
        local costItem = FormatItem(dockRefitVoApi:getCfg("shopProp"), nil, nil)[1]
        self.costOwnNumLb:setString(dockRefitVoApi:getPropNum(costItem.key))
    end
    if G_isNull(self.nextRefreshLb) == false then
        local leftTime = dockRefitVoApi:getShopRefreshLeftTime()
        self.nextRefreshLb:setString(getlocal("serverSeaWarTeam_shop_time",{GetTimeStrForFleetSlot(leftTime)}))
    end
end

