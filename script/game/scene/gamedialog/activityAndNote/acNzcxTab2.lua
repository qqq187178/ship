-- 活动 年中促销 第2页 积分商店
acNzcxTab2 ={}
function acNzcxTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/supplyShop/supplyShopImages")
    return nc
end

function acNzcxTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTop()
    self:initContent()
    return self.bgLayer
end

function acNzcxTab2:initTop()

    local propItem = acNzcxVoApi:getShopProp()
    local iconHei = 35
    local itemIconSp,itemIconScale = G_addItem(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth-125,G_VisibleSizeHeight-325), iconHei, propItem, {isNoBg=true,anchorCcp=ccp(0.5,0.5),touchNum=6})

    self.propNumLb = GetTTFLabel(acNzcxVoApi:getLeftScore(),20)
    self.propNumLb:setAnchorPoint(ccp(0,0.5))
    self.propNumLb:setPosition(itemIconSp:getPositionX()+itemIconSp:getContentSize().width*itemIconScale/2+5,itemIconSp:getPositionY())
    self.bgLayer:addChild(self.propNumLb)
end

function acNzcxTab2:initContent()
    -- tv
    local tvY = 15
    local tvH = G_VisibleSizeHeight - 350 - tvY

    self.rowNum = 4
    self.propList = acNzcxVoApi:getAcCfg("shopList")
    self.tvNum = math.ceil(SizeOfTable(self.propList) / self.rowNum)
    self.tvW = G_SW-30
    self.cellHeight = 190
    self.iconHeight = 80
    self.posXTb = G_getIconSequencePosx(2,self.tvW/self.rowNum,self.tvW/2,self.rowNum)
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tvShop = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.tvW, tvH), nil)
    self.tvShop:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tvShop:setAnchorPoint(ccp(0, 0))
    self.tvShop:setPosition((G_SW-self.tvW)/2, tvY)
    self.tvShop:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(self.tvShop, 1)

    local touchBlock = G_addScale9Sp(self.bgLayer, ccp(0, tvY + tvH), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, tvY), {anchorCcp=ccp(0, 0), childNum=1, touchNum=5, layerNum=self.layerNum, callFun=function()end,})
    touchBlock:setVisible(false)
end

function acNzcxTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tvW,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function checkTvScroll()
            if self.tvShop:getScrollEnable() == true and self.tvShop:getIsScrolled() == false then
                return true
            else
                return false
            end
        end

        for rowIdx = 1, self.rowNum, 1 do

            local cellIdx = idx * self.rowNum + rowIdx
            local cellData = self.propList[cellIdx]
            if cellData then
                -- 道具背景
                local itemBg = G_addSp(cell, ccp(self.posXTb[rowIdx],self.cellHeight/2), "supplyShop_itemBg.png", {anchorCcp=ccp(0.5,0.5)})
                local itemBgW = itemBg:getContentSize().width

                local itemData = FormatItem(cellData.prop)[1]
                -- 道具图标
                local icon, iconScale = G_addItem(itemBg, self.layerNum, ccp(itemBgW/2, G_getH(itemBg) - 35), self.iconHeight, itemData, {anchorCcp=ccp(0.5, 1),isShowNum=true,childNum=1,showFdj=true,touchNum=3})

                local leftNum = 999
                if cellData.buyLimit then
                    leftNum = cellData.buyLimit - acNzcxVoApi:getShopPropBuyTimes(cellData.index)
                    local leftNumLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{leftNum,cellData.buyLimit}), 20)
                    leftNumLb:setAnchorPoint(ccp(0.5, 1))
                    leftNumLb:setPosition(itemBgW/2, icon:getPositionY()-icon:getContentSize().height*iconScale-2)
                    itemBg:addChild(leftNumLb, 1)
                end

                local costItem = FormatItem(cellData.cost)[1]
                -- 按钮
                local function buyFunc()
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    if(checkTvScroll() == false)then
                        do return end
                    end

                    if acNzcxVoApi:getLeftScore() < costItem.num then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_nzcx_buyPrompt"),28)
                        do return end
                    end

                    local function buyCallBack()
                        self:refreshTv()
                    end
            
                    local function buyHandler()
                        acNzcxVoApi:requestBuy(buyCallBack,cellData.index)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyHandler,getlocal("dialog_title_prompt"),getlocal("supplyShop_lb2",{costItem.num, costItem.name}),nil,self.layerNum+2) 
                end
                local buyItem = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2, 0), "", "supplyShop_btn_itemBuy.png", "supplyShop_btn_itemBuy.png", buyFunc, {touchNum=3, anchorCcp=ccp(0.5, 0), childNum=1})

                if leftNum > 0 then
                    local coinSp = G_addItem(buyItem, self.layerNum, ccp(buyItem:getContentSize().width/2-5, buyItem:getContentSize().height/2), 40, costItem, {isShowTip=false,isNoBg=true,anchorCcp=ccp(1,0.5)})
                    local priceLb = G_addLb(buyItem, ccp(buyItem:getContentSize().width/2, buyItem:getContentSize().height/2), costItem.num, 20, {anchorCcp=ccp(0, 0.5)})
                    if acNzcxVoApi:getLeftScore() < costItem.num then
                        priceLb:setColor(G_ColorRed)
                    end
                else
                    buyItem:setEnabled(false)
                    G_addLb(buyItem, ccp(buyItem:getContentSize().width/2, buyItem:getContentSize().height/2), getlocal("soldOut"), 20, {anchorCcp=ccp(0.5, 0.5)})
                end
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

function acNzcxTab2:tick()
    
end

function acNzcxTab2:refreshTv(resetPos)
    if self and self.bgLayer and self.tvShop and tolua.cast(self.bgLayer,"CCLayer") then
        if self.propNumLb then
            self.propNumLb:setString(acNzcxVoApi:getLeftScore())
        end
        local recordPoint=self.tvShop:getRecordPoint()
        self.tvShop:reloadData()
        if resetPos ~= true then
            self.tvShop:recoverToRecordPoint(recordPoint)
        end
    end
end

function acNzcxTab2:updateUI()

end

function acNzcxTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    G_rp("public/supplyShop/supplyShopImages")
end
