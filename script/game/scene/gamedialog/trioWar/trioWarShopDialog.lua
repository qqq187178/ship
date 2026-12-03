-- 王者之争 3v3 商店界面
trioWarShopDialog=commonDialog:new()

function trioWarShopDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/supplyShop/supplyShopImages")
    return nc
end

function trioWarShopDialog:dispose()
    G_displayAllCommonDialog()
    base:removeFromNeedRefresh(self)
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    G_rp("public/supplyShop/supplyShopImages")
    G_rj("public/trioWar/trioWar_bkg_2.jpg")
end

function trioWarShopDialog:initTableView()
    if G_isNull(self.panelLineBg) == false then
        self.panelLineBg:setVisible(false)
    end
    G_addSp_noPlist(self.bgLayer, "public/trioWar/trioWar_bkg_2.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})
    self:initContent()
    base:addNeedRefresh(self)
end

function trioWarShopDialog:initContent()

    if G_isNull(self.contentBg) == false then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 1)
    
    local coinIconSp = G_addItem(self.contentBg, self.layerNum, ccp(540, G_SH-300), 35, trioWarVoApi:getCoinItem(), {isNoBg=true,isShowNum=false,anchorCcp=ccp(1,0.5),childNum=3})
    self.coinNumLb = G_addLb(self.contentBg, ccp(545, G_getPy(coinIconSp)), "x"..trioWarVoApi:getCoinNum(), 22, {childNum=3,anchorCcp=ccp(0,0.5)})
    
    local blackBgSp = G_addSp(self.contentBg,ccp(G_getPx(coinIconSp)-35,G_getPy(coinIconSp)),"item_numBg.png",{anchorCcp=ccp(0,0.5), noTouch=true, childNum=1})
    blackBgSp:setFlipX(true)

    self.tvCellH=190
    self.cfg=trioWarVoApi:getShopList()
    self.tvLen=math.ceil(SizeOfTable(self.cfg)/4)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-350),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,0)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)
end

function trioWarShopDialog:eventHandler(handler,fn,idx,cel)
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
            local key = index
            local curCfg = cfg[key]

            if curCfg == nil then
                return cell
            end
            G_addSp(cell,ccp(centerX,cellH/2),"supplyShop_itemBg.png",{anchorCcp=ccp(0.5,0.5)})
            local cellItem = FormatItem(curCfg.item)[1]
            local iconSize= 80
            local iconSp = G_getItemIcon(cellItem,iconSize,true,self.layerNum,checkTvScroll)
            iconSp:setAnchorPoint(ccp(0.5,0.5))
            iconSp:setPosition(centerX,cellH/2+15)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(iconSp, 2)

            if cellItem.type == "p" then
                G_showPropDetail2(cellItem.key,iconSp,nil,nil,self.layerNum,nil,-326, nil, -(self.layerNum - 1) * 20 - 3)
            end

            -- 道具数量
            G_addLb(cell, ccp(iconSp:getPositionX()+iconSize*0.5-5, iconSp:getPositionY()-iconSize*0.5+5), "x"..cellItem.num, 20, {anchorCcp=ccp(1,0), childNum=3})

            local costNum = curCfg.cost
            local function buyFunc()
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    if costNum > trioWarVoApi:getCoinNum() then
                        do return end
                    end

                    local function sureToBuy(selectNum)
                        local function requestCallBack()
                            trioWarVoApi:useCoinNum(costNum*selectNum)
                            self:refresh()
                        end
                        trioWarVoApi:requestShopBuy(requestCallBack,key,selectNum)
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
                    params.dataTb.selectMax = math.min(trioWarVoApi:getShopLeftNum(key), math.floor(trioWarVoApi:getCoinNum()/costNum))
                    params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
                    params.dataTb.costItem = { pic = trioWarVoApi:getCoinItem().pic, num = curCfg.cost, scale = 0.35}
                    G_showSelectNumNewSD(params)
                end
            end
            
            local btn,btnmenu,btnlb = G_addBtn(cell,self.layerNum,ccp(centerX,0),""..costNum,"supplyShop_btn_itemBuy.png","supplyShop_btn_itemBuy.png",buyFunc,{touchNum=3,anchorCcp=ccp(0.5,0)})
            
            G_addSp(cell,ccp(centerX-40,18),trioWarVoApi:getCoinItem().pic,{scale=0.35, anchorCcp=ccp(0.5,0.5)})
            if curCfg.limit then
                local curTimes = trioWarVoApi:getShopLeftNum(key)
                local lb = G_addLb(cell,ccp(centerX,cellH/2-40),curTimes.."/"..curCfg.limit,18,{anchorCcp=ccp(0.5,0.5)})
                if curTimes <= 0 then
                    btn:setEnabled(false)
                    lb:setColor(G_ColorRed)
                end
            end
            
            if costNum > trioWarVoApi:getCoinNum() then
                btnlb:setColor(G_ColorRed)
                btn:setEnabled(false)
            end
        end
        
        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function trioWarShopDialog:refresh()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self.coinNumLb then
        self.coinNumLb:setString("x"..trioWarVoApi:getCoinNum())
    end
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function trioWarShopDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self.pauseTick == true then
        do return end
    end
    -- if G_isNull(self.leftTimeLb) == false then
    --     local leftTime = trioWarVoApi:getShopRefreshLeftTime()
    --     if leftTime <= 0 then 
    --         self.pauseTick = true
    --         G_showLoginLoading()
    --         self:refresh()
    --         G_cancleLoginLoading()
    --         self.pauseTick = false
    --     end
    --     self.leftTimeLb:setString(getlocal("serverSeaWarTeam_shop_time",{GetTimeStrForDayAndFleetSlot(leftTime)}))
    -- end
end

function trioWarShopDialog:showCompleted()
    G_hideAllCommonDialog(self)
end