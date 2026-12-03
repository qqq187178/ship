--[[
	塔 商店 
]]

local crazytankTowerShopDialog = class("crazytankTowerShopDialog", smallDialog:new())

function crazytankTowerShopDialog:dispose()

    eventDispatcher:removeEventListener("crazytank.tower.shop.close", self.closeListener)
    self.closeListener = nil

    
    G_rp("public/warTale/warTale1")
    -- G_rp("public/acDbsc_images", 1)

    crazytankVoApi:removeShowedDialog(self)
end

function crazytankTowerShopDialog:ctor(layerNum)
    crazytankVoApi:addShowedDialog(self)
    G_ap("public/warTale/warTale1")
    -- G_ap("public/acDbsc_images", 1)

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage2.plist")

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum

    local size = CCSizeMake(546, 750)
    local titleStr = getlocal("acMayDay_tab2_title")
    local titleCfg = { titleStr }
    self.bgLayer, self.titleLb = G_CreateCrazytank_SmallDialog1(size, titleCfg, handler(self, self.close), self.layerNum,{addBlackBg = true})

    G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1),
                        CCSizeMake(G_SW, (G_SH-G_getH(self.bgLayer)-5)/2), { opacity = 0, layerNum = self.layerNum, touchNum = 9, anchorCcp = ccp(0.5, 0),callFun=handler(self, self.close)})

    G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, 0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1),
                        CCSizeMake(G_SW, (G_SH-G_getH(self.bgLayer)-5)/2), { opacity = 0,layerNum = self.layerNum, touchNum = 9, anchorCcp = ccp(0.5, 1),callFun=handler(self, self.close)})

    self.dialogLayer=CCLayer:create()
    self.bgSize=size
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,self.layerNum)
   
    local btnY = G_getH(self.bgLayer) - 57


   	self:refreshTv()

   	self.panelSize = CCSizeMake(G_getW(self.bgLayer), btnY)

    G_addScale9Sp2(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, 5), "crazytank_newUIBg3.png", CCRect(75, 75, 1, 1), CCSizeMake(self.panelSize.width - 20, self.panelSize.height - 30), {anchorCcp = ccp(0.5, 0)})

    G_addSp3(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, 0), "crazytank_newUIBg7.png", { anchorCcp = ccp(0.5, 0) } )

  	self:createView()


    --上下两个屏蔽
   G_addScale9Sp2(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, btnY ) , "comBlackMask.png", CCRect(3, 3, 1, 1), CCSizeMake( G_VisibleSizeWidth , G_VisibleSizeHeight),
            {anchorCcp=ccp(0.5, 0), opacity = 0, touchNum = 6, layerNum = self.layerNum,callFun = function() end } )
                    
   G_addScale9Sp2(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, 0 ) , "comBlackMask.png", CCRect(3, 3, 1, 1), CCSizeMake( G_VisibleSizeWidth , G_VisibleSizeHeight),
            {anchorCcp=ccp(0.5, 1), opacity = 0, touchNum = 6, layerNum = self.layerNum,callFun = function() end } )
 

    self.closeListener = function (event, data)
        self:close()
    end
    eventDispatcher:addEventListener("crazytank.tower.shop.close", self.closeListener)       
end


function crazytankTowerShopDialog:createView()
	self.tab1Panel = G_requireLua("componet/basePanel"):create(self.panelSize, ccp(0, 0))
	self.bgLayer:addChild(self.tab1Panel, 10)

	local pic = "crazytank_" .. self.payKey .. ".png"
    local propSp = G_addSp3(self.tab1Panel, ccp(40, G_getH(self.tab1Panel) - 15), pic, 
                            { anchorCcp = ccp(0, 0.5), scale = 0.3  } )
    self.tab1Lb = G_addLb(self.tab1Panel, ccp(G_getPx(propSp) + G_getW(propSp,true) + 2, G_getPy(propSp)), FormatNumber(self.propNum), 
                        G_getLS(20,18), {anchorCcp = ccp(0, 0.5)}  )    
 
	--列表
	local tvWidth = self.panelSize.width
	local tmpSp = CCSprite:createWithSpriteFrameName("warTale_shopBg.png")
	local cellSize = CCSizeMake(tvWidth, G_getH(tmpSp) + 10 )
	--特权
	local tvHeight = self.panelSize.height - 40
	local tvSize = CCSizeMake(tvWidth, tvHeight)

	local cellNum = math.ceil( SizeOfTable(self.propshop) / 3)
	self.tab1Tv = G_createTableView(tvSize,  cellNum, cellSize, function(cell, cSize, idx, cellCount)
        self:tableCellAtIndex(cell, cSize, idx, cellCount, self.propshop)
    end )
    self.tab1Tv:setAnchorPoint(ccp(0, 0))
    self.tab1Tv:setPosition(0, 20)
    self.tab1Tv:setMaxDisToBottomOrTop(0)
    self.tab1Tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.tab1Panel:addChild(self.tab1Tv)
  
end


function crazytankTowerShopDialog:tableCellAtIndex(cell, cSize, idx, cellCount, list)
	local pic = "crazytank_" .. self.payKey .. ".png"
	local payIconScale = 0.4
	local baseIndex = idx * 3
	local cellW, cellH = cSize.width, cSize.height
	local spaceX = 40 --背景的间隔
	local bgWidth = math.floor(( cellW - spaceX * 4 ) / 3)
	local baseIndex = idx * 3
	local iconSize = 95 --奖励图标大小

    --每行三个
    for i = 1, 3 do
        local index = baseIndex + i
        local info = list[index]
        if info then
 
	        local bg = G_addSp3(cell, ccp(spaceX + bgWidth / 2 + (i - 1) * ( bgWidth + spaceX ), 0),
	                        "crazytank_shop_goods_bg.png",{ scale = 0.95, anchorCcp = ccp(0.5, 0)}  )


            local reward = info.reward
            --道具名称
	        local propStr = reward.name
	        G_addWrapLb2(bg, ccp(G_getW(bg) * 0.5, G_getH(bg) - 15 ), propStr, G_getLS(19, 17), G_getW(bg) , { lbType = "center", anchorCcp = ccp(0.5, 0.5)})

            local icon =G_getItemIcon2(reward, iconSize, true,self.layerNum,nil,{priority = -(self.layerNum-1)*20-5})
            icon:setAnchorPoint(ccp(0.5, 0.5))
            icon:setPosition(G_getW(bg) * 0.5, G_getH(bg) * 0.5 + 10)
            bg:addChild(icon)

            local payIcon = G_addSp3(bg, ccp(G_getW(bg) * 0.5 - 15, 15 ), pic, 
                         { scale = payIconScale, childNum = 1, anchorCcp = ccp(0.5, 0.5)})

            --支付数量
            G_addLb(bg, ccp( G_getPx(payIcon) + G_getW(payIcon,true) * 0.5 + 2, G_getPy(payIcon)), info.num, G_getLS(20,18), 
                            {childNum = 1, bold = true, anchorCcp = ccp(0, 0.5), fColor = ccc3(0,0,0) } )

            local buyGray = nil 
            local limitColor = G_ColorWhite
            if info.status == 1 then --可以买

            elseif info.status == 0 then --数量不够
                buyGray = true
                limitColor = G_ColorRed
            else --上限了
                buyGray = true
                limitColor = G_ColorRed
            end

    		--消耗
	        local buyFunc = function()
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                --PlayEffect(audioCfg.mouseClick)


                if info.status == 0 then
                    local tipStr = getlocal("activity_generalRecall_lackPay")
                    --飘字
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                            tipStr, 28)
                    return
                end

                if info.status == 3 then
                    local tipStr = getlocal("serverwar_buy_num_full")
                    --飘字
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                            tipStr, 28)
                    return
                end

                --去买
                local costItem = {}
                costItem.price = info.num
                costItem.pic = pic

                crazytankVoApi:openBuyDialog(self.layerNum + 1, reward, costItem, info.max, function(realNum)
                    
                    crazytankVoApi:sockRequest("tower.shop", { num = realNum , id = index}, function(data)
                        if data.reward then
                            FormatItem2(data.reward, nil, true)
                        end
                        
                        self:refreshTv()

                        eventDispatcher:dispatchEvent("crazytank.tower.provideattchange.refresh")
                        eventDispatcher:dispatchEvent("crazytank.tower.provide.refresh")
                        eventDispatcher:dispatchEvent("crazytank.shopbuy", {reward = {type = reward.type, key = reward.key}})
                        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
                    end)
                end)
	        end
	        --购买按钮 
		   	local buyBtn = G_addSp3(bg, ccp(G_getW(bg) * 0.5, 0 ), "crazytank_shop_btn1.png", 
		   						{ isgray = buyGray, anchorCcp = ccp(0.5, 0)})

            if info.limit then
                --限购
                local limitStr = getlocal("activity_dbsc_limitPurchase", { info.buyNum, info.limit})
                G_addWrapLb2(bg, ccp(G_getW(bg) * 0.5, G_getPy(icon) - G_getH(icon, true) * 0.5 - 1 ), limitStr, G_getLS(20, 17), G_getW(bg) , { lbType = "center", fColor = limitColor, anchorCcp = ccp(0.5, 1)})
            end

            --大按钮
            G_addSp3(bg, ccp(0, 0), "crazytank_shop_btn1.png",{ opacity = 0, anchorCcp = ccp(0, 0), layerNum = self.layerNum ,touchNum = 4, callFun = function()
                buyFunc()
            end})

        end
    end	
end

function crazytankTowerShopDialog:refreshTv()
	self.propshop, self.propNum, self.payKey = crazytankVoApi:getTowerShopData()

    if self.tab1Tv then
        local recordPoint = self.tab1Tv:getRecordPoint()
        self.tab1Tv:reloadData()
        self.tab1Tv:recoverToRecordPoint(recordPoint)
    end

    if self.tab1Lb then
        self.tab1Lb:setString(tostring(FormatNumber(self.propNum)))
    end

end


return crazytankTowerShopDialog