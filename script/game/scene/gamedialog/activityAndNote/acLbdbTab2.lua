-- 下水试航 页签二：礼包
acLbdbTab2=commonDialog:new()

function acLbdbTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end


function acLbdbTab2:dispose()


    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acLbdbTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()

    return self.bgLayer
end

function acLbdbTab2:initTableView()
    local vo = acLbdbVoApi:getAcVo()
    local shopList = vo.acCfg.shopList

    local bannerBkg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), "ac_lbdb_banner_tab2.png", {anchorCcp=ccp(0.5,1),childNum=0})
    local bw = G_getW(bannerBkg)
    local bh = G_getH(bannerBkg)

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.st, vo.acEt, ccp(G_SW*0.5, G_SH - 160), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb2:setColor(G_ColorWhite)

    local paramTb = {{},{},{},{},{},{vo.acCfg.rankLimit}}
    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 6, "ac_lbdb_info",{touchNum=9, scale=1, paramTb=paramTb})

    G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-240), "ac_lbdb_titleBkg.png", {anchorCcp=ccp(0.5,0.5),childNum=0})
    local itemData = FormatItem(vo.acCfg.acPoint, true, true)[1]
    G_addItem(self.bgLayer, self.layerNum, ccp(G_SW*0.5-20, G_SH-240), 50, itemData, {anchorCcp=ccp(1,0.5), touchNum=5})
    self.p1Lb = G_addLb(self.bgLayer, ccp(G_SW*0.5-10, G_SH-240), vo.p1, 22, {anchorCcp=ccp(0, 0.5), childNum=3})

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tvShop = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_SW, G_SH-280), nil)
    self.tvShop:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tvShop:setAnchorPoint(ccp(0, 0))
    self.tvShop:setPosition(ccp(0, 20))
    self.tvShop:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tvShop, 1)
end

function acLbdbTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(acLbdbVoApi:getAcVo().acCfg.shopList)/4)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,190)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo = acLbdbVoApi:getAcVo()
        local shopList = vo.acCfg.shopList

        local hasResNum = vo.p1

        local cellH = 190
        local itemBgW = 150
        local itemW = 90
        local itemInterval = 10

        local function checkTvScroll()
            if self.tvShop:getScrollEnable() == true and self.tvShop:getIsScrolled() == false then
                return true
            else
                return false
            end
        end

        local shopNum = 4
        local beginX = (G_SW - itemBgW * shopNum - itemInterval * (shopNum - 1))/2 + itemBgW/2
        for i = 1, shopNum do
            
            local cellIndex = idx*shopNum+i
            local shopCfg = shopList[cellIndex]
            local buyNum = vo.shopDataList and vo.shopDataList["i"..cellIndex] or 0
            if shopCfg then -- 某一个商品数据
                -- 奖励道具
                local itemCfg = FormatItem(shopCfg.r)[1]
                -- 需要花费的资源
                local needRes = FormatItem(shopCfg.needProp)[1]
                local costRes = shopCfg.cost

                -- 道具背景
                local itemBg = G_addSp(cell, ccp(beginX,cellH), "supplyShop_itemBg.png", {anchorCcp=ccp(0.5, 1)})
                
                -- 道具图标
                local icon, iconScale = G_getItemIcon(itemCfg, itemW, true, self.layerNum, checkTvScroll)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0.5, 1))
                icon:setPosition(ccp(itemBgW/2, G_getH(itemBg) - 25))
                itemBg:addChild(icon, 1)
                if itemCfg.type == "p" then
                    G_showPropDetail2(itemCfg.key,icon,nil,nil,self.layerNum+1,88,0)
                end
        
                local numLabel = GetTTFLabel("x"..FormatNumber(itemCfg.num), 20/iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 5)
                icon:addChild(numLabel, 1)


                -- 消耗资源
                local btnY = 18
                if shopCfg.limit and buyNum>=shopCfg.limit then
                    G_addLb(itemBg, ccp(itemBgW/2, btnY), getlocal("soldOut"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
                else
                    local needX = itemBgW/2 - 5
                    local iconNeed = G_addSp(itemBg, ccp(needX, btnY), "ac_lbdb_p1.png", {anchorCcp = ccp(1, 0.5), childNum = 3})
                    iconNeed:setScale(40/G_getW(iconNeed))
                    local needNumLabel = G_addLb(itemBg, ccp(needX, btnY), FormatNumber(costRes), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=3})
                    if costRes > hasResNum then
                        needNumLabel:setColor(G_ColorRed)
                    end
                    if shopCfg.limit then
                        G_addLb(itemBg, ccp(itemBgW*0.5, 50), (shopCfg.limit-buyNum).."/"..shopCfg.limit, 20, {anchorCcp=ccp(0.5, 0.5), childNum=3})
                    end
                end

                -- 按钮
                local function buyFunc()
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    
                    local function realShow(fn,data)
                        local ret,sData = base:checkServerData(data)
                        if ret==true then
                            if sData and sData.data and sData.data.lbdb then
                                acLbdbVoApi:updateData(sData.data.lbdb)
                                FormatItem2(sData.data.lbdb.reward, true, true)
                                self:updateUI()
                            end
                        end
                    end
                    local function secondConfirm(num)
                        socketHelper:lbdb_shop(cellIndex, num, realShow)
                    end
                   
                    -- 批量购买弹板 
                    local costTb = {}
                    local params = {}
                    params.layerNum = self.layerNum + 1
                    params.titleStr = ""
                    params.width = 540
                    params.height = 500
                    params.jpgBg = true

                    params.dataTb = {} -- newSmall的特殊处理参数
                    params.dataTb.selectCallBack = secondConfirm
                    params.dataTb.item = itemCfg
                    params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
                    params.dataTb.selectMax = math.min(shopCfg.limit and shopCfg.limit-buyNum or 999, math.floor(vo.p1/shopCfg.cost))
                    params.dataTb.selectMin = 1
                    params.dataTb.costItem = { pic = "ac_lbdb_p1.png", num = shopCfg.cost, scale=0.4}
                    G_showSelectNumNewSD(params)
                end
                local buyItem, buyMenu, btnLb = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2, 0), "", "supplyShop_btn_itemBuy.png", "supplyShop_btn_itemBuy.png", buyFunc, {touchNum=2, anchorCcp=ccp(0.5, 0), childNum=1})
                buyItem:setEnabled(shopCfg.limit==nil or shopCfg.limit>buyNum)
                if vo.p1<costRes then
                    buyItem:setEnabled(false)
                    btnLb:setColor(G_ColorRed)
                end

                beginX = beginX + (itemBgW + itemInterval)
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

function acLbdbTab2:updateUI()
    local acVo = acLbdbVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
            if self.tvShop then
                local recordPoint=self.tvShop:getRecordPoint()
                self.tvShop:reloadData()
                self.tvShop:recoverToRecordPoint(recordPoint)
            end
            if self.p1Lb then
                self.p1Lb:setString(acVo.p1)
            end
        end
    end
end

