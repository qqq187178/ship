acCcmzTab3=commonDialog:new()

function acCcmzTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/supplyShop/supplyShopImages")

    return nc
end

function acCcmzTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acCcmzTab3:dispose()
    G_rp("public/supplyShop/supplyShopImages")

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end

function acCcmzTab3:initTableView()
    if G_isNull(self.panelLineBg) == false then
        self.panelLineBg:setVisible(false)
    end
    self:initContent()
end

function acCcmzTab3:getCurrencyNum(item)
    local targetItem = item or self.costData
    if targetItem == nil then
        return 0
    end

    local itemId = tonumber(targetItem.id)
    if itemId == nil and targetItem.key then
        itemId = tonumber(RemoveFirstChar(targetItem.key))
    end
    if itemId == nil then
        return 0
    end

    return bagVoApi:getItemNumId(itemId)
end

function acCcmzTab3:updateUI()
    if self.proNum then
        self.proNum:setString(self:getCurrencyNum(self.costData))
    end

    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acCcmzTab3:initContent()

    if G_isNull(self.contentBg) == false then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.vo = acCcmzVoApi:getAcVo()
    self.cfg = acCcmzVoApi:getShopList()
    self.costData = acCcmzVoApi:getPowderItem()
    if self.costData == nil then
        for _, shopCfg in pairs(self.cfg) do
            if shopCfg and shopCfg.costItem then
                self.costData = shopCfg.costItem
                break
            end
        end
    end
    self.coinItem = self.costData

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 1)

    local pbg = G_addSp(self.contentBg,ccp(G_SW - 11,G_SH - 208),"common_numbg.png",{layerNum = self.layerNum,scale = 1,anchorCcp = ccp(1,1)})
    if self.costData then
        G_addItem(pbg,self.layerNum +1,ccp(0,G_getH(pbg) / 2),50,self.costData,{isNoBg = true,isShowNum = false,callFun = nil,anchorCcp = ccp(0,0.5)})
    end
    local proNum = G_addLb(pbg,ccp(G_getCx(pbg) + 14,G_getCy(pbg)),self:getCurrencyNum(self.costData),20,{anchorCcp = ccp(0.5,0.5)})
    self.proNum = proNum

    self.tvCellH=190
    self.tvLen=math.ceil(SizeOfTable(self.cfg)/4)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-246),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,0)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)
end

function acCcmzTab3:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvLen
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW, self.tvCellH)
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

        local cellH=self.tvCellH
        local cfg = self.cfg
        for i=1,4,1 do
            local centerX = 160*i-80
            local index=idx*4+i
            local key = "i"..index
            local curCfg = cfg[key]

            if curCfg == nil then
                return cell
            end
            G_addSp(cell,ccp(centerX,cellH/2 + 5),"supplyShop_itemBg.png",{anchorCcp=ccp(0.5,0.5)})
            local cellItem = FormatItem(curCfg.r)[1]

            local iconSize= 90
            local iconSp = G_getItemIcon(cellItem,iconSize,true,self.layerNum,checkTvScroll)
            iconSp:setAnchorPoint(ccp(0.5,1))
            iconSp:setPosition(centerX,cellH-28)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(iconSp, 2)

            if cellItem.type == "p" then
                G_showPropDetail2(cellItem.key,iconSp,nil,nil,self.layerNum,nil,-326, nil, -(self.layerNum - 1) * 20 - 3)
            end

            -- 道具数量
            G_addLb(cell, ccp(iconSp:getPositionX()+iconSize*0.5-5, iconSp:getPositionY()-iconSize+3), "x"..cellItem.num, 20, {anchorCcp=ccp(1,0), childNum=3})

            local costNum = tonumber(curCfg.cost) or 0
            local costItem = curCfg.costItem or self.coinItem
            local ownNum = self:getCurrencyNum(costItem)
            local costPic = (costItem and costItem.pic) or (self.coinItem and self.coinItem.pic) or "IconGold.png"
            local openTs = curCfg.openTs or 0
            local isOpen = base.serverTime >= openTs
            local function buyFunc()
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    if not isOpen then
                        do return end
                    end

                    local curOwnNum = self:getCurrencyNum(costItem)
                    if costNum <= 0 or costNum > curOwnNum then
                        do return end
                    end

                    local function sureToBuy(selectNum)
                        local function requestCallBack()
                            self:refresh()
                        end
                        acCcmzVoApi:requestShopBuy(key,selectNum,requestCallBack)
                    end

                    local params = {} -- newSmall的基础参数
                    params.layerNum = self.layerNum + 1
                    params.titleStr = " "
                    params.width = 540
                    params.height = 500
                    params.jpgBg = true

                    params.dataTb = {} -- newSmall的特殊处理参数
                    params.dataTb.selectCallBack = sureToBuy
                    params.dataTb.item = cellItem
                    params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
                    local leftNum = acCcmzVoApi:getShopLeftNum(key)
                    local coinMax = math.floor(curOwnNum / costNum)
                    if leftNum then
                        params.dataTb.selectMax = math.min(leftNum, coinMax)
                    else
                        params.dataTb.selectMax = coinMax
                    end
                    if params.dataTb.selectMax <= 0 then
                        do return end
                    end
                    params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
                    params.dataTb.costItem = {pic = costPic, num = costNum, scale = 0.35}
                    G_showSelectNumNewSD(params)
                end
            end
            
            local btn,btnmenu,btnlb = G_addBtn(cell,self.layerNum,ccp(centerX,0),""..costNum,"supplyShop_btn_itemBuy.png","supplyShop_btn_itemBuy.png",buyFunc,{touchNum=3,anchorCcp=ccp(0.5,0),isgray=false})
            btnlb:setVisible(false)
            local costNode = G_addNode(cell, ccp(centerX -8,17), {childNum = 1,anchorCcp=ccp(0.5,0.5)})
            local iconSp = G_addSp(costNode, ccp(0, 0), costPic, {scale=0.35, childNum=3, anchorCcp=ccp(0,0.5)})
            local costLb = G_addLb(costNode, ccp(G_getW(iconSp, true) + 5, 0), ""..costNum, G_getLS(22,16), {anchorCcp=ccp(0,0.5)})
            local totalW = G_getW(iconSp, true) + 5 + G_getW(costLb, true)
            local nodeH = math.max(G_getH(iconSp, true), G_getH(costLb, true))
            costNode:setContentSize(CCSizeMake(totalW, nodeH))
            local centerY = nodeH * 0.5
            iconSp:setPositionY(centerY)
            costLb:setPositionY(centerY)
            costNode:setPositionX(centerX - 8)
            if curCfg.limit then
                local curTimes = acCcmzVoApi:getShopLeftNum(key) or 0
                local limitStr = curTimes.."/"..curCfg.limit
                if curCfg.refresh == 1 then
                    limitStr = getlocal("today_str").." "..limitStr
                end
                -- local limitBg = G_addSp(cell, ccp(centerX,cellH/2-40), "ac_ksdb_limit_f.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
                local lb = G_addLb(cell, ccp(centerX,cellH/2-40), limitStr, 18, {anchorCcp=ccp(0.5,0.5), childNum=4})
                if curTimes <= 0 then
                    btn:setEnabled(false)
                    lb:setColor(G_ColorRed)
                end
            end
            
            if costNum <= 0 or costNum > ownNum then
                costLb:setColor(G_ColorRed)
                btn:setEnabled(false)
            end

            if not isOpen then
                local maskSp = G_addSp(cell,ccp(centerX,cellH/2),"ac_ksdb_kgm.png",{anchorCcp=ccp(0.5,0.5),childNum=5})
                local openStr = G_getDateStr(openTs,false,true,true)..getlocal("ac_ksdb_buy_tips")
                G_addWrapLb(maskSp, ccp(G_getW(maskSp)/2, G_getH(maskSp)/2), openStr, G_getLS(18,18), 150, {isBold=true, lbType="center", anchorCcp=ccp(0.5,0.5), fColor=ccc3(205, 204, 102)})
                btn:setEnabled(false)
                costLb:setColor(G_ColorRed)
            end
        end
        
        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function acCcmzTab3:refresh()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self.proNum then
        self.proNum:setString(self:getCurrencyNum(self.costData))
    end
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acCcmzTab3:tick()
    
end

function acCcmzTab3:showCompleted()
    -- G_hideAllCommonDialog(self)
end
