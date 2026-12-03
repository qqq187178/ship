--[[
    兑换商店 
]]
acLldjShopDialog = commonDialog:new()
function acLldjShopDialog:new()
    local nc = {
    }
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acLldjShopDialog:initTableView()
    G_ap("public/supplyShop/supplyShopImages")
    self.refreshPageLis = handler(self, self.refreshPage)
    eventDispatcher:addEventListener("lldj.shop.refresh", self.refreshPageLis)  
    self:initMain()  
end

function acLldjShopDialog:dispose()
    G_rp("public/supplyShop/supplyShopImages")
    G_rj("public/lldj/lldj_shop_banner.jpg")
    eventDispatcher:removeEventListener("lldj.shop.refresh", self.refreshPageLis)
end

--刷新页面
function acLldjShopDialog:refreshPage()
    local recordPoint = nil
    if self.tv then 
        recordPoint=self.tv:getRecordPoint()
    end
    self:initMain()
    if recordPoint then 
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acLldjShopDialog:initMain()
    self.panelLineBg:setVisible(false)

    self.bgSize=CCSizeMake(G_SW,G_SH)
    self.voApi = acLldjVoApi
    self.shopData = self.voApi:getVo():getShopData()
    --页面自定义UI放在 self.panel 上
    if self.panel and not tolua.isnull(self.panel) then
        self.panel:removeFromParentAndCleanup(true)
    end
    self.panel = CCNode:create()
    self.panel:setAnchorPoint(ccp(0.5, 0))
    self.panel:setContentSize(CCSizeMake(G_SW,G_SH))
    self.panel:setPosition( self.bgSize.width * 0.5, 0 )
    self.bgLayer:addChild(self.panel)

    local posY = self.bgSize.height - 80
    --加一个底图
    G_addScale9Sp(self.panel, ccp(0, posY), "BlackAlphaBg.png", CCRect(3, 3, 1, 1), self.bgSize,{anchorCcp=ccp(0, 1)} )
    local bannerSp = G_addSp_noPlist(self.bgLayer, "public/lldj/lldj_shop_banner.jpg", ccp(self.bgSize.width * 0.5, posY), {anchorCcp=ccp(0.5,1), childNum=1})
    --开启倒计时
    self.leftTime = G_addLb(bannerSp, ccp( G_getW(bannerSp) * 0.5, G_getH(bannerSp) - 15), "", G_getLS(22, 18),
                    { anchorCcp = ccp(0.5, 1)})
    self:refreshTime()
    --提示
    local function showRuleInfo()
        G_showInfoTips(self.layerNum, 3, "lldj_shop_i_")
    end

    G_createBotton(bannerSp,ccp( G_getW(bannerSp) - 25, G_getH(bannerSp) - 60 ),nil,"new_info_btn.png","new_info_btn.png","new_info_btn.png",showRuleInfo, 
                        1, -(self.layerNum - 1) * 20 - 5, 10, nil, ccp(1, 1))

    --描述文
    G_addWrapLb(bannerSp, ccp(360, G_getH(bannerSp) * 0.5), getlocal("lldj_shop_des"), G_getLS(22, 18), 270, { lbType = "left", anchorCcp = ccp(0, 1)} )

    --代币
    local djId = nil
    for kkk, vvv in pairs(self.shopData) do
        if vvv.type == 1 then 
            djId = vvv.dj
            break
        end
    end  

    local iconPic = propCfg[djId].icon

    local gemSp = G_addSp(bannerSp, ccp(G_getW(bannerSp) - 100, 37), iconPic, { scale = 0.5, anchorCcp = ccp(0.5, 0.5)})
    --代币数量
    local lbX = G_getPx(gemSp) + 20
    local lbY = G_getPy(gemSp)

    --寻找下代币图标和数量
    local propId = tonumber(RemoveFirstChar(djId))
    local haveNum = bagVoApi:getItemNumId(propId)
    local gemLb = G_addLb(bannerSp, ccp(lbX, lbY), haveNum, 22, { anchorCcp = ccp(0, 0.5)})
    
    -- --最下面那个
    -- local bottomSp = G_addSp(self.panel, ccp(self.bgSize.width * 0.5,0) , "lldj_shop_gem_bg.png",{ anchorCcp = ccp(0.5, 0), opacity=0})
    -- local desStr2 = getlocal("lldj_shop_buttom_des")
    -- G_addWrapLb(bottomSp, ccp(G_getW(bottomSp) * 0.5, G_getH(bottomSp) * 0.5), desStr2, G_getLS(22, 18), G_getW(bottomSp) * 0.9, 
    --         { lbType = "center", anchorCcp = ccp(0.5, 0.5)} )

    --商店列表
    local cellNum = 0
    if self.shopData and next(self.shopData) then
        cellNum = math.ceil(#self.shopData / 4)
    end
    local tvWidth = self.bgSize.width
    local tvHeight = G_getPy(bannerSp) - G_getH(bannerSp)+2
    local tvSize = CCSizeMake(tvWidth, tvHeight)
    local cellSize = CCSizeMake( tvWidth, 190) 
    self.tv = G_createTableView(tvSize, cellNum, cellSize, handler(self,self.tableCellAtIndex))
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 0)
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.panel:addChild(self.tv,10)
end

function acLldjShopDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
    local index = idx * 4
    --一行三个
    for i = 1, 4 do
        local info = self.shopData[ index + i ]
        if info then
            local iconSize = 70
            -- dump(info, "aa=====>", 10)
            --支付类型
            local propId = nil
            local haveNum = nil 
            local payPic = nil
            local payNumStr = info.db
            if info.type == 2 then --金币
                haveNum = playerVoApi:getGems()
                payPic = "IconGold.png"
            else --支付的代币 
                local payProp = propCfg[info.dj]
                propId = tonumber(RemoveFirstChar(info.dj))
                haveNum = bagVoApi:getItemNumId(propId)
                payPic = payProp.icon
            end

            local canBuyNum = math.floor(haveNum/info.db) --最大能买的数量
            local rewardList = FormatItem(info.r,nil,true)
            local posX = 80+160*(i-1)
            local itemBg = G_addSp(cell, ccp(posX , cSize.height*0.5), "supplyShop_itemBg.png", {anchorCcp = ccp(0.5, 0.5)})
            
            local bgCenterX = G_getW(itemBg) * 0.5
            local bgHeight = G_getH(itemBg)

            if info.rank and info.rank > 0 then
                local buyLimitStr = getlocal("lldj_shop_limit", {info.rank})
                local posY = 
                G_addWrapLb(itemBg, ccp(bgCenterX, bgHeight - 20), buyLimitStr, G_getLS(18, 15), G_getW(itemBg) - 5, 
                    { childNum = 3, fColor = G_ColorRed, lbType = "center", anchorCcp = ccp(0.5, 0.5)} )
            end

            --兑换按钮
            local function clickBuy()
                print("jfsdljfdlsjfdslf")
                if self.getState == 0 then --商店没开启
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                        getlocal("lldj_shop_noStart"), 28)
                    return
                elseif self.getState == 2 then --商店结束 
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                        getlocal("lldj_shop_isEnd"), 28)                                
                    return
                end

                -- 天梯科技处理
                if info.warTech then
                    local canBuy = warTechVoApi:checkCanBuy(info.warTech)
                    if canBuy == false then
                        do return end
                    end
                end

                --如果限购大于1， 弹窗批量选择
                local buyCall = function(num)
                    local costNum=info.db * num
                    local tipStr = nil
                    if info.type == 1 then 
                        tipStr = getlocal("lldj_dbBuyTip",{costNum, haveNum})
                    else 
                        tipStr = getlocal("lldj_gemBuyTip",{costNum, haveNum})
                    end
                    local function buyCall()
                        --去购买
                        if info.type == 1 then --1-代币，2-金币
                            self.voApi:shopbuy( {1, costNum}, info.id, num, function()
                                --刷新下页面
                                self:refreshPage()
                            end)
                        else --金币购买
                            self.voApi:shopbuy( {2, costNum}, info.id, num, function()
                                --刷新下页面
                                self:refreshPage()
                            end)
                        end
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nilFunc,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1,nil,nil,buyCall,getlocal("cancel"),getlocal("confirm"))
                    
                end

                if (info.max - info.haveBuy) > 1 then 
                    local data = G_clone(info)
                    data.canBuyNum = canBuyNum
                    data.payPic = payPic
                    data.haveNum = haveNum
                    self.voApi:openShopSelect(self.layerNum + 1, data, buyCall )
                else 
                    buyCall(1)
                end
            end
            local btn = G_createBotton(itemBg,ccp(bgCenterX, 10),nil,"supplyShop_btn_itemBuy.png","supplyShop_btn_itemBuy.png","supplyShop_btn_itemBuy.png",clickBuy, 
                    1, -(self.layerNum - 1) * 20 - 5, 2, nil, ccp(0.5, 0))
            
-- a)可兑换，常亮显示“兑换”；
-- b)不可兑换，置灰显示“代币不足”；
-- c)兑换上限，置灰，显示“已达上限”；
-- d)未开启时，置灰显示“兑换”。

            local btnShowStr =  getlocal("code_gift") --兑换
            if info.status == 1 then --满足限购
                --次数满足？
                if info.surplus > 0 then --没买到最大次数
                    --道具数量
                    if haveNum >= info.db then 

                    else --支付的数量不足
                        btn:setEnabled(false)
                        if info.type == 1 then 
                            btnShowStr = getlocal("lldj_show_limit_insufficient")
                        else 
                            btnShowStr = getlocal("backstage25128")
                        end
                    end
                else --买到最大次数了
                    btnShowStr = getlocal("lldj_show_limit_max")
                    btn:setEnabled(false)
                end
            else 
                btnShowStr =  getlocal("lldj_shop_get_limit")
                --不满足限购条件
                btn:setEnabled(false)
            end

            -- G_addLb(btn, ccp(G_getW(btn) * 0.5, G_getH(btn) * 0.5), btnShowStr , G_getLS(22, 16), { fColor = G_ColorBlack, anchorCcp = ccp(0.5, 0.5)} )


            
            --限购次数
            local curNum = info.haveBuy --当前购买次数
            local limitMaxNum = info.max
            local limitMaxStr = curNum .. "/" .. limitMaxNum
            local maxLb = G_addLb(itemBg, ccp(bgCenterX, G_getH(btn)), limitMaxStr, 20,
                     { anchorCcp = ccp(0.5, 0)} )

            local gemSp = G_addSp(itemBg, ccp(bgCenterX - 20, 12), payPic, { anchorCcp = ccp(0.5, 0.5), childNum=6})
            gemSp:setScale(40 / G_getW(gemSp))
            local payLb = G_addLb(itemBg, ccp( G_getPx(gemSp)+15, 9 ), payNumStr, 20,{ anchorCcp = ccp(0, 0.5), childNum=6, fColor=(haveNum<info.db and G_ColorRed)} )
            
            --奖励
            if rewardList[1] then
                local item=G_addItem(itemBg, self.layerNum, ccp(G_getW(itemBg) * 0.5, G_getH(itemBg) * 0.5 + 8), iconSize, rewardList[1], {anchorCcp=ccp(0.5,0.5),isShowNum=true,childNum=2})
                if rewardList[1].type=="p" then
                   G_showPropDetail2(rewardList[1].key,item,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-4)--宝箱
                end
            end

        end
    end

end

function acLldjShopDialog:refreshTime()
    if self.leftTime and not tolua.isnull(self.leftTime) then
        local timeStr, getState = self.voApi:getVo():getShopTime()
        self.getState = getState --记录下状态
        self.leftTime:setString(timeStr)
    end 
end

function acLldjShopDialog:tick()
    self:refreshTime()
end

return acLldjShopDialog