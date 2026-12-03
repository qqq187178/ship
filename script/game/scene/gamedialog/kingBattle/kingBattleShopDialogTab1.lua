-- 王者之争 商店第一、二页 屌丝币or王者币
kingBattleShopDialogTab1={}
function kingBattleShopDialogTab1:new(shopType)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.shopType = shopType  -- 1=屌丝 2=王者

	return nc
end

function kingBattleShopDialogTab1:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTabLayer()
	return self.bgLayer
end

function kingBattleShopDialogTab1:initTabLayer()

    local posY = G_SH-155
    local st = kingBattleVoApi:getMatchSt()
    local dateCfg = kingBattleVoApi:getActiveCfg("shopOpenDays")[self.shopType]
    local dateStr = G_getDateStr(st+(dateCfg[1]-1)*kingBattleVoApi:getOneDayTimes()) .. " ~ " .. G_getDateStr(st+dateCfg[2]*kingBattleVoApi:getOneDayTimes())
    G_addWrapLb(self.bgLayer, ccp(G_SW/2,posY), dateStr, 22, 500, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
    
    local itemWidth = 35
    self.coinItemTb = FormatItem(kingBattleVoApi:getActiveCfg("shopP"..self.shopType),nil,true)
    self.coinNumLb = {}
    for k,v in pairs(self.coinItemTb) do
        local coinBgSp = G_addScale9Sp(self.bgLayer, ccp(20+150*(k-1), G_SH-376), "ac_common_bkg.png", CCRect(1,1,2,2), CCSizeMake(150, 40), {opacity=180, anchorCcp=ccp(0,0), childNum=1})
        local coinItemSp = G_addItem(coinBgSp, self.layerNum, ccp(20,G_getH(coinBgSp)/2), itemWidth, v, {isNoBg=true,isShowNum=false,anchorCcp=ccp(0.5,0.5)})
        self.coinNumLb[k] = G_addWrapLb(coinBgSp, ccp(G_getPx(coinItemSp)+itemWidth/2+5, G_getPy(coinItemSp)), FormatNumber(bagVoApi:getItemNumId(v.id)), 20, 85, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end

    -- local function clickHandler()
    --     if G_checkClickEnable()==false then
    --         do return end
    --     else
    --         base.setWaitTime=G_getCurDeviceMillTime()
    --     end
    --     PlayEffect(audioCfg.mouseClick)
    --     kingBattleVoApi:showBetCoinGetWay(1,self.layerNum+1)
    -- end
    -- G_addBtn(coinBgSp, self.layerNum, ccp(G_getW(coinBgSp), G_getH(coinBgSp)/2), nil, "newUI_plus1.png","newUI_plus1.png", clickHandler, {scale=itemWidth/50, useBtn6=true, anchorCcp=ccp(1,0.5), touchNum=6, childNum=1})

    self.cellWidth = G_SW
    self.cellHeight = 180
    self.dataList = kingBattleVoApi:getActiveCfg("shopList")[self.shopType]
    self.tvNum = math.ceil(SizeOfTable(self.dataList) / 2)
    -- print("dataList  num == ",self.tvNum)
    -- G_dayin(self.dataList)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tvHeight = G_SH-390
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(0,10)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    local forbidSp = G_addScale9Sp(self.bgLayer, ccp(0,G_getPy(self.tv)+tvHeight), "newUI_bkg3.png", CCRect(9,9,2,2), CCSizeMake(G_SW, G_SH), {layerNum=self.layerNum,touchNum=6,anchorCcp=ccp(0,0), childNum=1})
    forbidSp:setVisible(false)
end

function kingBattleShopDialogTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function checkTvScroll()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end

        local bgWidth, bgHeight = 300, 160
        local itemWidth = 100
        for i=1,2,1 do

            local cellIdx = kingBattleVoApi:getShopStartIdx(self.shopType) + idx * 2 + i
            local propKey = "i"..cellIdx
            local cellData = self.dataList[propKey]
            if cellData then
                local cellBg = G_addScale9Sp(cell, ccp(self.cellWidth/2+math.pow(-1,i)*(bgWidth/2+5),self.cellHeight/2), "kingBattle_bet_cell2.png", CCRect(15,15,2,2), CCSizeMake(bgWidth, bgHeight), {anchorCcp=ccp(0.5,0.5), childNum=1})
                local propItem = FormatItem(cellData.r,nil,true)[1]
                local propItemSp = G_addItem(cellBg, self.layerNum, ccp(20,bgHeight-16), itemWidth, propItem, {showFdj=propItem.type=="p", callFun=checkTvScroll, isShowNum=true, touchNum=2,anchorCcp=ccp(0,1)})
                local numEnough = true
                local leftNum = nil
                if cellData.limit then
                    leftNum = kingBattleVoApi:getShopLeftNum(self.shopType,propKey)
                    local limitNum = cellData.limit
                    local leftNumLb = G_addWrapLb(cellBg, ccp(G_getPx(propItemSp)+itemWidth/2, G_getPy(propItemSp)-itemWidth-5), getlocal("ac_redbagback_lb3",{FormatNumber(leftNum),FormatNumber(limitNum)}), 20, 110, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
                    if leftNum < 1 then
                        numEnough = false
                        leftNumLb:setColor(G_ColorRedFlower)
                    end
                end

                local costProp = FormatItem(cellData.useP,nil,true)
                local posX,posY = 160, bgHeight-20
                if #costProp == 1 then
                    posY = posY - 20
                end
                local costItemWidth = 35
                local coinEnough = true
                local canBuyMaxNum = leftNum
                for k,v in pairs(costProp) do
                    local costItem = G_addItem(cellBg, self.layerNum, ccp(posX,posY-costItemWidth*(k-1)), costItemWidth, v, {isNoBg=true, callFun=checkTvScroll, touchNum=3,anchorCcp=ccp(0,1)})
                    local costNumLb = G_addWrapLb(cellBg, ccp(posX+costItemWidth+5, G_getPy(costItem)-costItemWidth/2), FormatNumber(v.num), 20, 80, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
                    local ownNum = bagVoApi:getItemNumId(v.id)
                    if ownNum < v.num then
                        costNumLb:setColor(G_ColorRedFlower)
                        coinEnough = false
                    end
                    if canBuyMaxNum then
                        canBuyMaxNum = math.min(canBuyMaxNum, math.floor(ownNum/v.num))
                    else
                        canBuyMaxNum = math.floor(ownNum/v.num)
                    end
                end

                local function clickBuyHandler()
                    if checkTvScroll() == false then
                        do return end
                    end
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if numEnough == false then
                        -- G_showTipsDialog(getlocal("aw_stone_shop_no_item"))
                        do return end
                    end
                    if coinEnough == false then
                        -- G_showTipsDialog(getlocal("heroAdjutant_costItemTips"))
                        do return end
                    end
                    local function selectNumCallBack(selectNum)
                        local function buyCallBack()
                            self:refreshTv(true)
                        end
                        kingBattleVoApi:requestShopBuy(buyCallBack,propKey,selectNum)
                    end
                    local params = {} -- newSmall的基础参数
                    params.layerNum = self.layerNum + 1
                    params.titleStr = " "
                    params.width = 540
                    params.height = 500
                    params.jpgBg = true

                    params.dataTb = {} -- newSmall的特殊处理参数
                    params.dataTb.selectCallBack = selectNumCallBack
                    params.dataTb.item = propItem
                    params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("code_gift")}
                    params.dataTb.selectMax = canBuyMaxNum
                    params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
                    params.dataTb.costItem = { pic = costProp[1].pic, num = costProp[1].num, scale = 0.35}
                    if costProp[2] then
                        params.dataTb.costItem2 = { pic = costProp[2].pic, num = costProp[2].num, scale = 0.35}
                    end
                    G_showSelectNumNewSD(params)
                end
                local buyBtnItem = G_addBtn(cellBg, self.layerNum, ccp(bgWidth-80, 35), getlocal("code_gift"), "newUI_btn6.png","newUI_btn6.png", clickBuyHandler, {lbTag=37, useBtn6=true, fsize=G_getLS(22,18), scale=0.9, anchorCcp=ccp(0.5,0.5), touchNum=3, childNum=1})
                buyBtnItem:setEnabled(numEnough and coinEnough)


                if cellData.isLimit == 1 and kingBattleVoApi:checkMemberInSign() == false then
                    local blackBg = G_addScale9Sp(cellBg, getCenterPoint(cellBg), "kingBattle_bet_cell3.png", CCRect(15,15,2,2), CCSizeMake(bgWidth, bgHeight), {layerNum=self.layerNum, touchNum=4, anchorCcp=ccp(0.5,0.5), childNum=10})
                    G_addWrapLb(blackBg, getCenterPoint(blackBg), getlocal("kingBattle_shopStagePrompt2"), G_getLS(20,16), 250, {fColor=G_ColorRedFlower,anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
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

function kingBattleShopDialogTab1:refreshTv(recordPos)
    if self.parent and self.parent:checkCanRefresh() == true then
        G_showLoginLoading()
        if self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            if recordPos == true then
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
        self:refreshPropNumLb()
        G_cancleLoginLoading()
    end
end

function kingBattleShopDialogTab1:refreshPropNumLb()
    if self.coinNumLb then
        for k,v in pairs(self.coinNumLb) do
            v:setString(FormatNumber(bagVoApi:getItemNumId(self.coinItemTb[k].id)))
        end
    end
end

function kingBattleShopDialogTab1:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
