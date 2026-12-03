acJzgfTab3 = commonDialog:new()

function acJzgfTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index = self
    self.duceNum  = 0
    return nc
end 

function acJzgfTab3:init(layerNum,parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent

    self:initTableView()
    return self.bgLayer
end

function acJzgfTab3:initTableView()
    local vo = acJzgfVoApi:getAcVo()
    local cfg = vo.acCfg
    local sy = G_VisibleSizeHeight - 160

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth, sy-20),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,20))
    self.bgLayer:addChild(self.tv,3)

end

function acJzgfTab3:eventHandler(handler,fn,idx,cel)
    local vo = acJzgfVoApi:getAcVo()
    local cfg = vo.acCfg
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(cfg.shopList)/4)    
    elseif fn=="tableCellSizeForIndex" then
        local cellHeight = 190
        return CCSizeMake(G_VisibleSizeWidth,cellHeight)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()
        for i = 1 , 4 do
            local posx
            if i == 1  then
                posx = 90
            elseif i == 2  then
                posx =  245
            elseif i == 3 then
                posx = 400
            elseif i == 4 then
                posx = 555
            end
            if  idx * 4  + i > SizeOfTable(cfg.shopList) then
                break
            end
            local itembgstr = "ac_shop_item_bg.png"
            if cfg.shopList[idx * 4  + i].cost == 0 then              
                itembgstr = "ac_jzgf_itembg2.png"
            end
            local itemBg = G_addSp(cell, ccp(posx,190), itembgstr, {anchorCcp=ccp(0.5, 1)})
            if cfg.shopList[idx * 4  + i].cost == 0 then 
                G_addWrapLb(itemBg, ccp(itemBg:getContentSize().width/2, itemBg:getContentSize().height  - 5), getlocal("ac_jzgf_shoponce"), G_getLS(18, 14), 140, {anchorCcp=ccp(0.5,1),fColor = ccc3(243,209,92), childNum=2, lbType="center"})
            end
            if cfg.shopList[idx * 4  + i].discount < 1 then
                -- 折扣背景
                local discountType = supplyShopVoApi:getDiscountTypeByValue(cfg.shopList[idx * 4  + i].discount)
                local spStr = "ac_shop_discount_"..discountType..".png"
                local zheBg = G_addSp(itemBg, ccp(-5, G_getH(itemBg) - 15), spStr, {anchorCcp=ccp(0, 1)})

                -- 折扣值
                local disPer = 1 - cfg.shopList[idx * 4  + i].discount
                G_addLb(zheBg, ccp(10, G_getH(zheBg)/2), "-"..getlocal("ac_ghost_lb3", {disPer * 100}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
            end

            local rd = FormatItem(cfg.shopList[idx * 4  + i].r, nil, true)
            local itemW1 = 90
            local midW1 = 10
            local sx = 60

            for k,v in pairs(rd) do
                local icon,iconScale
                local function checkTvScroll()
                    if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                        return true
                    else
                        return false
                    end
                end
                icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum,checkTvScroll)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0.5,0))
                icon:setPosition(ccp(75, G_getH(itemBg)/2  -  30))
                itemBg:addChild(icon)
                local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setTag(88)
                numLb:setPosition(icon:getContentSize().width-5,5)
                icon:addChild(numLb)

                if v.type == "p" then
                    G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
                end
            end

            local function buyFunc()
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    if  cfg.shopList[idx * 4  + i].cost > 0 then
                        local function sureToBuy(selectNum)
                            local function realSwitchSubTab(fn,data)
                                local ret,sData = base:checkServerData(data)
                                if ret == true and sData.data.jzgf then
                                    acJzgfVoApi:updateData(sData.data.jzgf) 
                                    playerVoApi:setGems(playerVoApi:getGems() - cfg.shopList[idx * 4  + i].cost *selectNum)
                                    FormatItem2(sData.data.reward, true ,true)
                                    self:updateUI()
                                end
                            end
                            socketHelper:jzgf_shopBuy(realSwitchSubTab, idx * 4  + i, selectNum, selectNum*cfg.shopList[idx * 4  + i].cost)
                        end
                
                        local costTb = {}
                        costTb["gem"] = cfg.shopList[idx * 4  + i].cost
                        local maxNum = cfg.shopList[idx * 4  + i].limit  - vo.shop[idx * 4  + i]
                        smallDialog:showBuyPropsDialogWithSlider(self.layerNum+1, rd[1], costTb, sureToBuy, maxNum) 
                    else
                        local function realSwitchSubTab(fn,data)
                            local ret,sData = base:checkServerData(data)
                            if ret == true and sData.data.jzgf then
                                acJzgfVoApi:updateData(sData.data.jzgf) 
                                FormatItem2(sData.data.reward, true ,true)
                                self:updateUI()
                            end
                        end
                        socketHelper:jzgf_shopBuy(realSwitchSubTab, idx * 4  + i, 1, cfg.shopList[idx * 4  + i].cost)
                    end
                end
            end  
            
            local buybtnstr = "ac_jzgf_shop_buy.png"
            if cfg.shopList[idx * 4  + i].cost == 0 then              
                buybtnstr = "ac_jzgf_shop_buy_1.png"
            end
            local buybtn = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2, 0), "", buybtnstr, buybtnstr, buyFunc, {touchNum=2, anchorCcp=ccp(0.5, 0), childNum=1})


            local limitStr = (cfg.shopList[idx * 4  + i].limit - vo.shop[idx * 4  + i]).."/"..cfg.shopList[idx * 4  + i].limit
            local limitlb = G_addWrapLb(itemBg, ccp(itemBg:getContentSize().width/2, 50), limitStr, G_getLS(18, 16), 180, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center"})
            if cfg.shopList[idx * 4  + i].limit <= vo.shop[idx * 4  + i] then
                limitlb:setColor(ccc3(249, 78, 65))
                buybtn:setEnabled(false)
            end
            if cfg.shopList[idx * 4  + i].cost > 0 then
                if cfg.shopList[idx * 4  + i].limit <= vo.shop[idx * 4  + i] then
                    local lb1 = G_addLb(buybtn, ccp(buybtn:getContentSize().width*0.5,buybtn:getContentSize().height/2), getlocal("soldOut"), 20, {anchorCcp=ccp(0.5,0.5)})
                else
                    local sp1 = G_addSp(buybtn, ccp(60,buybtn:getContentSize().height/2), "IconGold.png", {anchorCcp=ccp(0.5, 0.5)})
                    local lb1 = G_addLb(buybtn, ccp(sp1:getPositionX()+sp1:getContentSize().width*0.5,sp1:getPositionY()), FormatNumber(cfg.shopList[idx * 4  + i].cost), 20)
                    if cfg.shopList[idx * 4  + i].cost  > playerVoApi:getGems() then
                        lb1:setColor(ccc3(249, 78, 65))
                        buybtn:setEnabled(false)
                    end
                end
            else
                if cfg.shopList[idx * 4  + i].limit <= vo.shop[idx * 4  + i] then
                    local lb1 = G_addLb(buybtn, ccp(buybtn:getContentSize().width*0.5,buybtn:getContentSize().height/2), getlocal("soldOut"), 20, {anchorCcp=ccp(0.5,0.5)})
                else
                    local lb1 = G_addLb(buybtn, ccp(buybtn:getContentSize().width*0.5,buybtn:getContentSize().height/2), getlocal("crystalYield2"), 20, {anchorCcp=ccp(0.5,0.5)})
                end
            end
        end
         
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acJzgfTab3:updateUI()
    local vo = acJzgfVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            if self:checkCanRefresh() == true then
                local recordPoint = self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acJzgfTab3:dispose()
    self.layerNum = nil
    self.parent = nil
    self.refreshtimelb = nil
    if self.bgLayer ~= nil  and tolua.cast(self.bgLayer,"CCLayer") then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer=nil
	end
	self = nil
end
