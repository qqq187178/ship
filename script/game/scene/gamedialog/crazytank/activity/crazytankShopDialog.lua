--[[
	商店 ：金币商店、道具商店
]]

local crazytankShopDialog = class("crazytankShopDialog", smallDialog:new())

function crazytankShopDialog:dispose()
    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
    eventDispatcher:dispatchEvent("crazytank.mountget.refresh")
    eventDispatcher:dispatchEvent("crazytank.mount.refresh", {action = "prop"})
    eventDispatcher:dispatchEvent("crazytank.tower.provide.refresh")

    -- G_rp("public/acDbsc_images", 1)
    eventDispatcher:removeEventListener("overADay",self.listener)
    self.listener = nil

    crazytankVoApi:removeShowedDialog(self)
end

function crazytankShopDialog:ctor(layerNum, tabIndex, defaultId)
    crazytankVoApi:addShowedDialog(self)
    -- G_ap("public/acDbsc_images", 1)

    self.defaultId = defaultId --默认点击的商品

    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage2.plist")

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum

    local size = CCSizeMake(600,900)
    local titleStr = getlocal("acMayDay_tab2_title")
    local titleCfg = { titleStr }

    self.bgLayer = G_CreateCrazytank_SmallDialog1(size, titleCfg, handler(self, self.close) , self.layerNum,{addBlackBg = true})
    self.dialogLayer=CCLayer:create()
    self.bgSize= size
    self:show()

    G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1),
                        CCSizeMake(G_SW, (G_SH-G_getH(self.bgLayer)-5)/2), { opacity = 0, layerNum = self.layerNum, touchNum = 9, anchorCcp = ccp(0.5, 0),callFun=handler(self, self.close)})

    G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, 0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1),
                        CCSizeMake(G_SW, (G_SH-G_getH(self.bgLayer)-5)/2), { opacity = 0,layerNum = self.layerNum, touchNum = 9, anchorCcp = ccp(0.5, 1),callFun=handler(self, self.close)})

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,self.layerNum)

    --两个页签
    self.tabBtnMap={}

    local width =  math.floor(G_getW(self.bgLayer) / 2)   - 16
    local btnY = G_getH(self.bgLayer) - 60

    local tabList = {}
          tabList[1] = {}
          tabList[1].str = getlocal("crazytank_shop_tab1")
          tabList[1].anchor = ccp(1, 1)
          tabList[1].pos = ccp( G_getW(self.bgLayer) * 0.5 -1 , btnY)
          tabList[2] = {}
          tabList[2].str = getlocal("crazytank_shop_tab2")
          tabList[2].anchor = ccp(0, 1)
          tabList[2].pos = ccp( G_getW(self.bgLayer) * 0.5 +1, btnY)

    for index = 1, 2 do
        local info = tabList[index]
        local pic = "crazytank_newBtn7.png"
        local color = ccc3(200,200,200)
        if self.selectTabIdx == index then
            pic = "crazytank_newBtn6.png"
            color = ccc3(0,0,0)
        end

        local tabBtn = G_addSp3(self.bgLayer, info.pos ,pic, 
                { anchorCcp = info.anchor,clickWait = true, touchNum = 7, layerNum = self.layerNum, callFun = function()
                    self:onClickTab(index)
                end} )
        local scaleX = (width) / G_getW(tabBtn)
        local tabLb =G_addLb(tabBtn, ccp(G_getW(tabBtn,true)* 0.5, G_getH(tabBtn) * 0.5),
                            info.str , G_getLS(25, 21),{ fColor = color, scaleX = 1/ scaleX, anchorCcp = ccp(0.5, 0.5)})
        tabBtn:setScaleX(scaleX)

        self.tabBtnMap[index] = {}
        self.tabBtnMap[index].btn = tabBtn
        self.tabBtnMap[index].lb = tabLb
    end

   	self:refreshTv()

   	self.panelSize = CCSizeMake(G_getW(self.bgLayer), G_getPy(self.tabBtnMap[1].btn) - G_getH(self.tabBtnMap[1].btn))
  	self:createTab1()
  	self:createTab2()

    if not tabIndex then
        tabIndex = 1
    end

  	self:onClickTab(tabIndex)
    
    local function listener(event,data)
        crazytankVoApi:sockRequest("get", {}, function ()
            self:refreshTv()
        end)
    end
    self.listener = listener
    if(eventDispatcher:hasEventHandler("overADay",self.listener)==false)then
        eventDispatcher:addEventListener("overADay",self.listener)
    end 
end



function crazytankShopDialog:createTab2()
	self.tab2Panel = G_requireLua("componet/basePanel"):create(self.panelSize, ccp(0, 0))
	self.bgLayer:addChild(self.tab2Panel, 10)

    local propSp = G_addSp3(self.tab2Panel, ccp(40, G_getH(self.tab2Panel) - 30), "IconGold.png", 
                            { anchorCcp = ccp(0, 0.5), scale = 1   } )
    self.tab2Lb = G_addLb(self.tab2Panel, ccp(G_getPx(propSp) + G_getW(propSp,true) + 2, G_getPy(propSp)), FormatNumber(playerVoApi:getGems()), 
                        G_getLS(20,18), {anchorCcp = ccp(0, 0.5)}  )    
 
	--列表
	local tvWidth = self.panelSize.width
	local tmpSp = CCSprite:createWithSpriteFrameName("crazytank_shop_goods_bg.png")
	local cellSize = CCSizeMake(tvWidth, G_getH(tmpSp) + 5 )
	--特权
	local tvHeight = self.panelSize.height - 70
	local tvSize = CCSizeMake(tvWidth, tvHeight)
	local cellNum = math.ceil( SizeOfTable(self.r1shop) / 3)
	self.tab2Tv = G_createTableView(tvSize,  cellNum, cellSize, function(cell, cSize, idx, cellCount)
        self:tableCellAtIndex(cell, cSize, idx, cellCount, self.r1shop)
    end )
    self.tab2Tv:setAnchorPoint(ccp(0, 0))
    self.tab2Tv:setPosition(0, 20)
    self.tab2Tv:setMaxDisToBottomOrTop(0)
    self.tab2Tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.tab2Panel:addChild(self.tab2Tv)
    
end

function crazytankShopDialog:createTab1()
	self.tab1Panel = G_requireLua("componet/basePanel"):create(self.panelSize, ccp(0, 0))
	self.bgLayer:addChild(self.tab1Panel, 10)

    local propSp = G_addSp3(self.tab1Panel, ccp(40, G_getH(self.tab1Panel) - 30), "commonPropIcon_crazytank_p2.png", 
                            { anchorCcp = ccp(0, 0.5), scale = 0.3  } )
    self.tab1Lb = G_addLb(self.tab1Panel, ccp(G_getPx(propSp) + G_getW(propSp,true) + 2, G_getPy(propSp)), FormatNumber(self.propNum), 
                        G_getLS(20,18), {anchorCcp = ccp(0, 0.5)}  )    
 
	--列表
	local tvWidth = self.panelSize.width
	local tmpSp = CCSprite:createWithSpriteFrameName("crazytank_shop_goods_bg.png")
	local cellSize = CCSizeMake(tvWidth, G_getH(tmpSp) + 5 )
	--特权
	local tvHeight = self.panelSize.height - 70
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


function crazytankShopDialog:tableCellAtIndex(cell, cSize, idx, cellCount, list)

	local pic = "commonPropIcon_crazytank_p2.png"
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

            local icon =G_getItemIcon2(reward, iconSize, true,self.layerNum,nil,{priority = -(self.layerNum-1)*20-5, clickWait=true})
            icon:setAnchorPoint(ccp(0.5, 0.5))
            icon:setPosition(G_getW(bg) * 0.5, G_getH(bg) * 0.5 + 10)
            bg:addChild(icon)

            local payIcon = G_addSp3(bg, ccp(G_getW(bg) * 0.5 - 15, 15 ), info.pic, 
                         { scale = payIconScale, childNum = 1, anchorCcp = ccp(0.5, 0.5)})

            --支付数量
            G_addLb(bg, ccp( G_getPx(payIcon) + G_getW(payIcon,true) * 0.5 + 2, G_getPy(payIcon)), info.num, G_getLS(20,18), 
                            {childNum = 1, bold = true, anchorCcp = ccp(0, 0.5), fColor = ccc3(0,0,0) } )

    		--消耗
	        local buyFunc = function()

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
                costItem.pic = info.pic

                crazytankVoApi:openBuyDialog(self.layerNum + 1, reward, costItem, info.max, function(realNum)
                    --shop = 1是购买propshop这个配置的商店 否则购买r1shop 这个商店
                    crazytankVoApi:sockRequest("active.shop", { num = realNum , shop = self.selectTabIdx , id = index}, function(data)
                        if data.reward then
                            local rewardList = FormatItem2(data.reward,nil,true)
                            -- G_takeReward(rewardList, nil, true)
                        end
                        
                        --自己把军费扣了
                        local needNum = realNum * info.num
                        local b1 = crazytankVoApi:getB1()
                        if costItem.pic and costItem.pic == "resourse_normal_gem.png" then 
                            playerVoApi:setGems(playerVoApi:getGems()-needNum)
                        end
                        -- playerVoApi:setB1(b1 - needNum)

                        crazytankVoApi:sockRequest("get", {}, function ()
                            self:refreshTv()

                            eventDispatcher:dispatchEvent("crazytank.shopbuy", {reward = {type = reward.type, key = reward.key}})
                        end)
                        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
                    end)
                end)
	        end

            local buyGray = nil 
            local limitColor = G_ColorWhite
            if info.status == 1 then --可以买
                if self.defaultId and self.defaultId == info.id then
                    buyFunc()
                end
            elseif info.status == 0 then --数量不够
                buyGray = true
                limitColor = G_ColorRed
            else --上限了
                buyGray = true
                limitColor = G_ColorRed
            end

	        --购买按钮 
		   	local buyBtn = G_addSp3(bg, ccp(G_getW(bg) * 0.5, 0 ), "crazytank_shop_btn1.png", 
		   						{isgray = buyGray, anchorCcp = ccp(0.5, 0)})

            if info.limit then
                --限购
                local limitStr = getlocal("activity_dbsc_limitPurchase", { info.buyNum, info.limit})
                G_addWrapLb2(bg, ccp(G_getW(bg) * 0.5, G_getPy(icon) - G_getH(icon, true) * 0.5 - 1 ), limitStr, G_getLS(20, 17), G_getW(bg) , { lbType = "center", fColor = limitColor, anchorCcp = ccp(0.5, 1)})
            end

            --大按钮
            G_addSp3(bg, ccp(0, 0), "crazytank_shop_btn1.png",{ clickWait = true, opacity = 0, anchorCcp = ccp(0, 0), layerNum = self.layerNum ,touchNum = 4, clickWait=true, callFun = function()
                buyFunc()
            end})

        end
    end	
end



function crazytankShopDialog:onClickTab(tabIdx)
    if next(self.tabBtnMap) then

        if self.selectTabIdx and self.selectTabIdx == tabIdx then
            --这次选择与上次一样
            return
        end
       
        self.selectTabIdx = tabIdx

        for id, info in pairs(self.tabBtnMap) do
            if tabIdx == id then --选中
                if info.btn then
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_newBtn6.png")
                    info.btn:setDisplayFrame(frame)
                end
                if info.lb and not tolua.isnull(info.lb) then
                    info.lb:setColor(G_ColorBlack)
                end
            else --没选中
                if info.btn then
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_newBtn7.png")
                    info.btn:setDisplayFrame(frame)
                end
                if info.lb and not tolua.isnull(info.lb) then
                    info.lb:setColor(G_ColorWhite)
                end
            end
        end

		if self.selectTabIdx == 1 then
			self.tab1Panel:setPositionX(0)
			self.tab2Panel:setPositionX(10000000)
		else
			self.tab1Panel:setPositionX(10000000)
			self.tab2Panel:setPositionX(0)
		end
    end
end

function crazytankShopDialog:refreshTv()
	self.propshop, self.r1shop, self.propNum =crazytankVoApi:getAcShopData()

    if G_isTableviewNull(self.tab1Tv) or G_isTableviewNull(self.tab2Tv) then
        do return end
    end

    if self.tab1Tv then
        local recordPoint = self.tab1Tv:getRecordPoint()
        self.tab1Tv:reloadData()
        self.tab1Tv:recoverToRecordPoint(recordPoint)
    end

    if self.tab2Tv then
        local recordPoint = self.tab2Tv:getRecordPoint()
        self.tab2Tv:reloadData()
        self.tab2Tv:recoverToRecordPoint(recordPoint)
    end

    if self.tab2Lb then
        self.tab2Lb:setString(tostring( FormatNumber(playerVoApi:getGems()) ))
    end
    if self.tab1Lb then
        self.tab1Lb:setString(tostring(FormatNumber(self.propNum)))
    end

end


return crazytankShopDialog