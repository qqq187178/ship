
shipFMShopDialog=commonDialog:new()

function shipFMShopDialog:new()
    
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.needRefresh = true
    G_ap("public/supplyShop/supplyShopImages")
    return nc
end

function shipFMShopDialog:initView()

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_SH - 341)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local banner = G_addSp(self.bgLayer, ccp(G_SW / 2,G_SH -75),"sf_shop_banner.jpg", {anchorCcp=ccp(0.5,1)})
    self.refreshTimeLb = G_addWrapLb(self.bgLayer,ccp(G_SW / 2,G_SH - 113),"",G_getLS(18,16),G_SW, {fColor = ccc3(183, 247, 255),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})



    local rd = shipFormationVoApi:getShopCost() 
    local tfloor = G_addSp(self.bgLayer, ccp(G_SW - 49,G_SH -287), "sf_shop_pf.png", {anchorCcp=ccp(0.5,0.5)})
    local item = G_addItem(tfloor,self.layerNum,ccp(5,G_getH(tfloor) / 2),46,rd, {isNoBg = true,childNum = 1,anchorCcp=ccp(0.5,0.5)})
    self.proNum = G_addLb(tfloor, ccp(G_getW(tfloor) / 2,G_getH(tfloor) / 2),"", G_getLS(18,16), {anchorCcp=ccp(0.5,0.5), childNum=1})
    self:updateUI()

    -- local tb = {anchorCcp = ccp(0.5,0.5)}
    -- G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 600, G_SH-113), 4, "ac_merge_info",tb)
end

function shipFMShopDialog:updateUI()
    local cost = shipFormationVoApi:getShopCost()
    self.proNum:setString(cost.num)
end

function shipFMShopDialog:initTableView()
    self:initView()
    self.taskLayer=CCLayer:create()
    self.taskLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.taskLayer:setPosition(0,0)
    self.bgLayer:addChild(self.taskLayer)

    self.shopData = shipFormationVoApi:getShopSortData()

    -- self.shopData = {
    --     {{},{},{},{},{},{}},
    --     {{},{},{},{},{},{}},
    --     {{},{},{},{},{},{}},
    --     {{},{},{},{},{},{}},
    --     {{},{},{},{},{},{}},
    -- }

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH - 341),nil)
    -- self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setPosition(ccp(0,0))
    self.taskLayer:addChild(self.tv)
end

function shipFMShopDialog:eventHandler(handler,fn,idx,cel)
    local width = G_SW
    local height = 181
    local size = CCSizeMake(width,height)
    if fn=="numberOfCellsInTableView" then
        if(next(self.shopData)==nil)then
            return 0
        end
        return #self.shopData
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=size
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local cellNode
        local itemW1 = 148
        local midW1 = 35
        local sx = 70
        local cellData = self.shopData[idx + 1]
        if cellData then
            local posXTb = G_getIconSequencePosx(1,itemW1 + midW1,sx + itemW1 / 2,SizeOfTable(cellData))
            for key, value in pairs(cellData) do
                local itemBg = G_addSp(cell, ccp(posXTb[key],height / 2), "supplyShop_itemBg.png", {anchorCcp=ccp(0.5, 0.5)})
                local bW,bH = G_getW(itemBg),G_getH(itemBg)
                --奖励

                local icon
                local rd = value.rd[1]
                local cost = shipFormationVoApi:getShopCost()
                -- if string.match(rd.key, "^f") == "f" then
                --     icon = shipFormationVoApi:createGemDebrisIcon(rd.key,itemBg,ccp(bW / 2, bH - 30),{scale = 0.8,anchorCcp = ccp(0.5,1)})
                -- else
                    icon = G_addItem(itemBg,self.layerNum,ccp(bW / 2, bH -42),80,rd,{isShowNum = true,anchorCcp = ccp(0.5,1)})
                -- end

                if rd and rd.type == "p" then
                    G_showPropDetail2(rd.key,icon,nil,nil,self.layerNum,88,0)
                end

                -- 已经购买的次数
                local getLb = G_addLb(itemBg, ccp(bW / 2, bH - 17),"", G_getLS(18,16), {anchorCcp=ccp(0.5,1), childNum=2})
               
                --购买按钮
                local function buyFunc(idx)
                    self:buyItem(idx,value)
                end
                local buyItem, buyMenu = G_addBtn(itemBg, self.layerNum, ccp(bW / 2, 0), "", "supplyShop_btn_itemBuy.png", "supplyShop_btn_itemBuy.png", buyFunc, {tag = value.sortIndex,touchNum=2, anchorCcp=ccp(0.5, 0), childNum=1})
                
                local priceLb = G_addLb(buyItem, ccp(bW / 2, G_getH(buyItem) / 2),"", G_getLS(22,22), {anchorCcp=ccp(0, 0.5), childNum=1})
                
                local itemIcon = G_addSp(buyItem, ccp(bW / 2, G_getH(buyItem) / 2), cost.pic, {anchorCcp=ccp(1, 0.5),scale = 0.4})
                
                cellNode = {itemIcon = itemIcon,getLb = getLb,priceLb = priceLb,buyItem = buyItem,idx = value.index}
                
                self:updateCell(cellNode,value)
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

--q 前端的，r 后端， c 消耗，b 都买次数
function shipFMShopDialog:updateCell(cell,value)
    local value = value
    local cost = shipFormationVoApi:getShopCost()
    if value.limit then
        cell.getLb:setVisible(true)
        local str = value.limit - value.b
        cell.getLb:setString(str .. "/" .. value.limit)
        if str <= 0 then
            cell.priceLb:setString(getlocal("ac_yjqx_box_shop_tips"))
            cell.priceLb:setPositionX(74 - G_getW(cell.priceLb)  /  2)
            cell.getLb:setColor(G_ColorRed)
            cell.buyItem:setEnabled(false)
            cell.itemIcon:setVisible(false)
        else
            cell.priceLb:setPositionX(74)
            cell.getLb:setColor(G_ColorWhite)
            cell.itemIcon:setVisible(true)
            cell.buyItem:setEnabled(true)
            cell.priceLb:setString(FormatNumber(value.c))
            if value.c > cost.num then
                cell.priceLb:setColor(G_ColorRed)
            end
        end
    else
        cell.itemIcon:setVisible(true)
        cell.buyItem:setEnabled(true)
        cell.getLb:setVisible(false)
        cell.priceLb:setString(value.c)
        if value.c > cost.num then
            cell.priceLb:setColor(G_ColorRed)
        end
    end
end 

--q 前端的，r 后端， c 消耗，b 都买次数
function shipFMShopDialog:buyItem(idx,value)
    local cost = shipFormationVoApi:getShopCost()
    local able = value.limit - value.b < 0 and true or false
    if able then  
    else
        local isShipArcProp = shipFormationVoApi:getCfg("shopList")[idx].isright == 1
        local maxNum
        local proNum = cost.num
        local canNum = math.floor(proNum / value.c)
        if value.limit then
            maxNum = value.limit - value.b
        else
            maxNum = canNum
        end
        maxNum = maxNum > canNum and canNum or maxNum
        if maxNum <= 0 then
            G_showTipsDialog(getlocal("noenough_prop1"))
            return 
        end
        local function confirmFunc(selectNum)
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.shipFormation then
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                        shipFormationVoApi:initData(sData.data)
                        if sData.data.reward then
                            if isShipArcProp == true then
                                FormatItem2(sData.data.reward, true, true)
                            else
                                local award=FormatItem(sData.data.reward) or {}
                                G_showRewardTip(award,true)
                            end
                        end
                        self.shopData = shipFormationVoApi:getShopSortData()
                        self.tv:reloadData()
                        self:updateUI()
                    end
                end
            end
            socketHelper:shipFormation_buy(idx,selectNum,callback)
        end
        local params = {} -- newSmall的基础参数
        params.layerNum = self.layerNum + 1
        params.titleStr = " "
        params.width = 540
        params.height = 500
        params.jpgBg = true

        params.dataTb = {} -- newSmall的特殊处理参数
        params.dataTb.selectCallBack = confirmFunc
        params.dataTb.item = value.rd[1]
        params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
        params.dataTb.selectMax = maxNum
        params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
        params.dataTb.costItem = { pic = cost.pic, num = value.c, scale = 0.35}
        G_showSelectNumNewSD(params)
    end
end

function shipFMShopDialog:tick()
    if self.needRefresh == true and self.refreshTimeLb and tolua.cast(self.refreshTimeLb, "CCLabelTTF") then
        local time= shipFormationVoApi:getRefreshGemDebrisTime("shopRefresh")
        if time >= 0 then
            local timeTickStr = GetTimeStrForFleetSlot(time)
            self.refreshTimeLb:setString(getlocal("sc_refresh_shop_time_tips", {timeTickStr}))
        else
            --刷新
            self.needRefresh = false
            local function callback()
                self.shopData = shipFormationVoApi:getShopSortData()
                self.tv:reloadData()
                self:updateUI()
                self.needRefresh = true
            end
            shipFormationVoApi:requestInit(callback)
        end
    end
end

function shipFMShopDialog:dispose()
    G_rp("public/supplyShop/supplyShopImages")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end





