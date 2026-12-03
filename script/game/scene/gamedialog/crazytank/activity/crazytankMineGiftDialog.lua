--[[
	采矿礼包
]]

local crazytankMineGiftDialog = class("crazytankMineGiftDialog", smallDialog:new() )


function crazytankMineGiftDialog:dispose()

    eventDispatcher:removeEventListener("crazytank.minegf.push",self.pushListener)
    base:removeFromNeedRefresh(self)
    G_rp("public/crazytank/acCrazyMineFirst", 1)
    G_rp("public/crazytank/acCrazytankFirst_smoke", 1)
    G_rp("public/crazytank/acCrazytankFirst_fire", 1, true)
    G_rp("public/acydcz_images", 1)

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/crazytank/acCrazyMineFirst_Bg.png")

    crazytankVoApi:removeShowedDialog(self)
end

function crazytankMineGiftDialog:ctor(layerNum)
    crazytankVoApi:addShowedDialog(self)
    G_ap("public/crazytank/acCrazyMineFirst", 1, true)
    G_ap("public/crazytank/acCrazytankFirst_smoke", 1)
    G_ap("public/crazytank/acCrazytankFirst_fire", 1, true)
    G_ap("public/acydcz_images", 1)

    self:refreshTv()

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum
    self.dialogLayer=CCLayer:create()
    self:show()
    local function touchLuaSpr()
        --PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.bgLayer:setOpacity(210)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    sceneGame:addChild(self.dialogLayer,self.layerNum)
   
    local bg = G_addSp_noPlist(self.bgLayer, "public/crazytank/acCrazyMineFirst_Bg.png", ccp(G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight * 0.5), 
                    { layerNum = self.layerNum, touchNum = 2 , anchorCcp = ccp(0.5, 0.5)})
    self.bg = bg


    G_addWrapLb2(bg, ccp(G_getW(bg) * 0.5, -50 ), getlocal("crazytank_first_close"), G_getLS(26, 22), G_getW(bg), 
            { lbType = "center" , anchorCcp = ccp(0.5, 1)})


    self.selectedTabIndex = 1 --默认选第一个

    --显示奖励
    local tvWidth = G_getW(bg)
    local cellSize = CCSizeMake(tvWidth, 260 )
    local tvSize = CCSizeMake(tvWidth, cellSize.height )
    self.tv = G_createTableView(tvSize,  1, cellSize, handler(self, self.tableCellAtIndex))
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, -20)
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 6)
    bg:addChild(self.tv, 1)    

    --两个个按钮
    self.itemSpace = 3 --按钮间隔
    local btnCellSize = CCSizeMake( G_getW(bg), 120 )
    local btnTvSize = CCSizeMake(G_getW(bg), btnCellSize.height )
    self.btntv = G_createTableView(btnTvSize,  1, btnCellSize, handler(self, self.tabTableCellAtIndex), true)
    self.btntv:setAnchorPoint(ccp(0, 0))
    self.btntv:setPosition(0, G_getPy(self.tv) + tvSize.height - 30 )
    self.btntv:setMaxDisToBottomOrTop(0)
    self.btntv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 7)
    bg:addChild(self.btntv, 1)    



    self.pushListener= function(event,data)
        crazytankMineVoApi:get(function()
            eventDispatcher:dispatchEvent("mini.res.refresh")

            self.rechargeId = nil
            self:refreshTv()
        end)
    end
    eventDispatcher:addEventListener("crazytank.minegf.push",self.pushListener) 
    base:addNeedRefresh(self)
end

--两个页签按钮
function crazytankMineGiftDialog:tabTableCellAtIndex(cell, cSize, idx, cellCount)
    local cellW, cellH = cSize.width, cSize.height
    local btnNum = SizeOfTable(self.giftList)

    local isize = 304
    local firstPosX = G_getCenterSx(cSize.width, isize, btnNum, self.itemSpace)


    for index = 1, btnNum do
        local info = self.giftList[index]
        local pic1 = nil
        if self.selectedTabIndex == index then
            pic1 = "acCrazyMineFirst_Btn" .. index ..  "_1.png"
        else
            pic1 = "acCrazyMineFirst_Btn" .. index ..  "_2.png"
        end
        
        local px = firstPosX + (2 * index - 1) * isize / 2 + (index - 1) * self.itemSpace - isize / 2
        
        local btn = G_createBotton(cell, ccp(px, cSize.height * 0.5), nil, pic1, pic1, pic1, function (...)
            if self.btntv and self.btntv:getIsScrolled() then
                return --滑动不让点
            end

            if self.selectedTabIndex == index then --点同一个按钮
                return 
            end
            self.selectedTabIndex = index

            self:refreshTv()
        end, 1, -(self.layerNum - 1) * 20 - 9, 5, nil, ccp(0.5, 0.5))

        --文字
        local btnStr = getlocal("crazytank_mine_firstgift_tab" .. index )
        G_addWrapLb2(btn, ccp(((G_getCurChoseLanguage() == "ar") and -100 or 15), G_getH(btn) * 0.5 - 10), btnStr, G_getLS(30, 25), G_getW(btn), 
                        { fColor = G_ColorBlack, anchorCcp = ccp(0,0.5)})

        if info.isBuy then
            local buySp = G_addSp3(btn, ccp(G_getW(btn)* 0.5, G_getH(btn) * 0.5 - 5 ), "crazytank_circle_flagbg.png",
                            {anchorCcp = ccp(0.5, 0.5)})
            G_addLb(buySp, ccp(G_getW(buySp) * 0.5, G_getH(buySp) * 0.5), getlocal("hasBuy"), 20, 
                            { rotate = -23, bold = true, anchorCcp = ccp(0.5, 0.5)})
    
        end
    end
       
end

--奖励内容
function crazytankMineGiftDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
    local info = self.giftList[self.selectedTabIndex]
    self.rechargeId = nil

    local py = 60

    local chargeId = info.pid
    local payNum = info.rmb
    local cost = info.gems
    local depid = info.depid
    local isMoney = G_isMoneyPurchase(depid)
    if isMoney then
        if G_isGermony() then
            payNum = G_getSevengaMoneyByRechargeId(depid)
            payStr = G_getRechargeMoney(payNum)
            chargeId = depid
        else
            payStr = G_getRechargeMoney(payNum, chargeId)
        end
    else 
        payStr = getlocal("warTale_lb7", {cost})
    end
    self.btnStr = payStr

    if info.isBuy then
        payStr = getlocal("hasBuy")
    end

    --购买的按钮
    local btn = G_createBotton(cell, ccp(cSize.width * 0.5, py), {payStr, G_getLS(30, 25), G_ColorBlack}, "acCrazyMineFirst_BuyBtn.png", "acCrazyMineFirst_BuyBtn2.png", "acCrazyMineFirst_BuyBtn.png", function (...)
         
        if self.selectedTabIndex == 1 then
            --达到上限
            local num = crazytankVoApi:getPetLeftGrid()
            if num <= 0 then
                local tipStr = getlocal("crazytank_pet_slotfull")
                --飘字
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                        tipStr, 28)
                return
            end
        end         

        if isMoney then
            --去充值
            G_rechargeHandler(chargeId, payNum, nil, self.layerNum + 1)
            --需要来个冷却倒计时
            self:setPurchaseCooling(chargeId)            
        else 
            --金币不足弹充值金币
            local gems = playerVoApi:getGems()
            if cost > gems then
                GemsNotEnoughDialog(nil, nil, cost - gems, self.layerNum + 1, cost)
            else
                local descTb = {getlocal("jxcard_res_operateTip3", {cost}), {nil, G_ColorYellowPro2, nil}}
                G_showSecondConfirm(self.layerNum + 1, true, true, getlocal("dialog_title_prompt"), descTb, false, function ()
                    
                    crazytankMineVoApi:buyGift(chargeId, function()

                        playerVoApi:setGems(playerVoApi:getGems() - cost)

                        local tipStr = getlocal("vip_tequanlibao_goumai_success")
                        --飘字
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                                tipStr, 28)

                        eventDispatcher:dispatchEvent("mini.res.refresh")
                        self:refreshTv()
                    end)
   
                end)
            end
        end 
    end, 1, -(self.layerNum - 1) * 20 - 4, 5)

    
    self.btnBuy = btn

    if info.isBuy then
        btn:setEnabled(false)
    end


    py = py + 50
    local height = cSize.height - py
    --奖励背景框
    local rewardBg = G_addScale9Sp2(cell, ccp(cSize.width * 0.5, py) , "acCrazyMineFirst_downbg.png", CCRect(8, 8, 1, 1),
                    CCSizeMake(600, height), {anchorCcp = ccp(0.5, 0)})

    local width = G_getW(rewardBg)
    local iconNum = SizeOfTable(info.rewardList)
    local itemSpace = 10
    local isize = 78
    local firstPosX = G_getCenterSx(width, isize, iconNum, itemSpace)

    local py = G_getH(rewardBg) * 0.5
    for index, value in ipairs(info.rewardList) do
        local px = firstPosX + (2 * index - 1) * isize / 2 + (index - 1) * itemSpace - isize / 2
        local icon,iconScale
        icon,iconScale=G_getItemIcon(value, isize ,true,self.layerNum,function() 
            return true--G_showNewPropInfo(self.layerNum + 1, true, true, nil, value, nil, nil, nil, nil, true)
        end)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setPosition(px, py)

        local numLb=GetTTFLabel("x"..FormatNumber(value.num),20)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition( G_getW(icon) - 6, 6)
        rewardBg:addChild(icon, 1)

        icon:addChild(numLb,4)
        numLb:setScale(1/iconScale)

        local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
        numBg:setAnchorPoint(ccp(1,0))
        numBg:setContentSize(CCSizeMake(numLb:getContentSize().width*numLb:getScale()+5,numLb:getContentSize().height*numLb:getScale()-3))
        numBg:setPosition(ccp(icon:getContentSize().width-5,5))
        numBg:setOpacity(150)
        icon:addChild(numBg,3)
    end    


    G_addLb(cell, ccp(cSize.width * 0.5, 130), getlocal("crazytank_mine_firstgift_des" .. self.selectedTabIndex ), 
    			22, { fColor = G_ColorYellowPro, bold = true, anchorCcp = ccp(0.5, 0.5)})

end

function crazytankMineGiftDialog:setPurchaseCooling(rechargeId)
    G_saveMoneyPurchaseCT("crazytankMineFirst", rechargeId)
    self.rechargeId = rechargeId
    self:checkPurchaseCooling(rechargeId)
end

function crazytankMineGiftDialog:checkPurchaseCooling(rechargeId)
    if(not self.btnBuy) then
        return
    end
    local rid = tostring(rechargeId)
    local btnLb =  tolua.cast(self.btnBuy:getChildByTag(101), "CCLabelTTF")
    if btnLb then
        local purchaseCT = G_getMoneyPurchaseCT("crazytankMineFirst", rid)
        if base.serverTime < purchaseCT then
            btnLb:setString(GetTimeStr(purchaseCT - base.serverTime))
            self.btnBuy:setEnabled(false)
            --冷却中
        else
            btnLb:setString(self.btnStr)
            self.btnBuy:setEnabled(true)
            --结束
            self.rechargeId = nil
        end
    end
end

function crazytankMineGiftDialog:tick()
    if self and self.rechargeId then
        self:checkPurchaseCooling(self.rechargeId)
    end
end

function crazytankMineGiftDialog:refreshTv()
    self.giftList = crazytankMineVoApi:getMineFirstGiftData()

    if self.btntv then --刷新页面
        self.btntv:reloadData()
    end
    if self.tv then --刷新页面
        self.tv:reloadData()
    end
end


return crazytankMineGiftDialog