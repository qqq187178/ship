--[[
	头像 头像框
]]

local crazytankSetHeadChangeDialog = class("crazytankSetHeadChangeDialog", smallDialog:new())

function crazytankSetHeadChangeDialog:dispose()
	if self.callback then
		self.callback()
	end
    crazytankVoApi:removeShowedDialog(self)
    local bgpic = "public/crazytank/crazytank_set_big_bg.jpg"
    -- if G_isApplyVersion() then
    -- 	bgpic = "public/crazytank/hxtextures/crazytank_set_big_bg.jpg"
    -- end
    CCTextureCache:sharedTextureCache():removeTextureForKey(bgpic)
	self = nil
end


function crazytankSetHeadChangeDialog:ctor(layerNum, callback)
    crazytankVoApi:addShowedDialog(self)
    self.callback = callback
 	self.selectTabIdx = 1 --默认头像

    self.headList =crazytankVoApi:getHeadData()
    self.currentHeadIndex = 1 --选中的头像
    local useHead = crazytankVoApi:getHead()
    for index, info in ipairs(self.headList) do
    	if info.headId == useHead then
    		self.currentHeadIndex = index
    		break
    	end
    end

    self.currentFrameIndex = nil --选中的头像框
    self.headFrameList = crazytankVoApi:getHeadFrameData()
    local useFrame = crazytankVoApi:getHfid()
    if useFrame then
	    for index, info in ipairs(self.headFrameList) do
	    	if info.headFrameId == useFrame then
	    		self.currentFrameIndex = index
	    		break
	    	end
	    end
    end

    self.colNum = 5 --5列
    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum 


    self.dialogLayer=CCLayer:create()
    --背景
    local bgpic = "public/crazytank/crazytank_set_big_bg.jpg"
    -- if G_isApplyVersion() then
    -- 	bgpic = "public/crazytank/hxtextures/crazytank_set_big_bg.jpg"
    -- end
	local dialogBg = G_addSp_noPlist(self.dialogLayer, bgpic, 
							ccp( G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight * 0.5), { childNum = 1, anchorCcp = ccp(0.5, 0.5)})
    self.bgLayer=dialogBg
    self:show()

    local function touchLuaSpr()

    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    --关闭
    local closeBtn = G_createBotton(self.bgLayer, ccp(G_getW(self.bgLayer) - 40,  G_getH(self.bgLayer) - 27 ), nil, "crazytank_set_btn_close.png", "crazytank_set_btn_close.png", "crazytank_set_btn_close.png", handler(self, self.close), 1, -(self.layerNum - 1) * 20 - 10, 0, nil, ccp(0.5, 0.5))     
    local titleStr = getlocal("mainOpt")
    G_addLb(self.bgLayer, ccp( 30, G_getH(self.bgLayer) - 27 ), titleStr, G_getLS(30,30),  {bold = true, fColor = ccc3(186,186,186), anchorCcp = ccp(0, 0.5)})
   
    self.bgSize=CCSizeMake(G_getW(dialogBg), G_getH(dialogBg))
    G_addScale9Sp2(self.bgLayer, ccp( self.bgSize.width * 0.5,  5 ), "crazytank_set_small_bg.png", CCRect(10, 10, 1, 1),
                            CCSizeMake(self.bgSize.width - 8, self.bgSize.height - 58 ), { anchorCcp = ccp(0.5, 0)})  

	G_addSp3(self.bgLayer, ccp( self.bgSize.width * 0.5, 8), "crazytank_set_bottom_bg.png", {anchorCcp = ccp( 0.5, 0)})

    --两个页签
    self.tabBtnMap={}

    local width =  math.floor(G_getW(self.bgLayer) / 2)   - 16
    local btnY = G_getH(self.bgLayer) - 60

    local tabList = {}
     	  tabList[1] = {}
    	  tabList[1].str = getlocal("player_icon")
    	  tabList[1].anchor = ccp(1, 1)
    	  tabList[1].pos = ccp( G_getW(self.bgLayer) * 0.5 -1 , btnY)
    	  tabList[2] = {}
    	  tabList[2].str = getlocal("head_frame")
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
 
	--列表
	local tvWidth = G_getW(self.bgLayer)
	local cellSize = CCSizeMake(tvWidth, 90)
	local tvHeight = btnY - 240
	local tvSize = CCSizeMake(tvWidth, tvHeight)
	self.tv = G_createTableView(tvSize,  handler(self, self.getCellNum), cellSize, handler(self, self.tableCellAtIndex))
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 170)
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.bgLayer:addChild(self.tv)

    --上下两个屏蔽
   G_addScale9Sp2(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, btnY - 70 ) , "comBlackMask.png", CCRect(3, 3, 1, 1), CCSizeMake( G_VisibleSizeWidth , G_VisibleSizeHeight),
            {anchorCcp=ccp(0.5, 0), opacity = 0, touchNum = 6, layerNum = self.layerNum,callFun = function() end } )
                    
   G_addScale9Sp2(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, 170 ) , "comBlackMask.png", CCRect(3, 3, 1, 1), CCSizeMake( G_VisibleSizeWidth , G_VisibleSizeHeight),
            {anchorCcp=ccp(0.5, 1), opacity = 0, touchNum = 6, layerNum = self.layerNum,callFun = function() end } )

   self:refreshBtn()
end

function crazytankSetHeadChangeDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
	local baseIndex = idx * self.colNum

	local isize = 82
	local itemSpace = 10
	local firstPosX = G_getCenterSx(cSize.width, isize, self.colNum, itemSpace)
	if self.selectTabIdx == 1 then --头像
		local useHead = crazytankVoApi:getHead()

		for index = 1, self.colNum do
	        local realIndex = baseIndex + index
	        local info = self.headList[realIndex]
	        if info then
	        	local headId = info.headId
	        	local pos = ccp(firstPosX + (2 * index - 1) * isize / 2 + (index - 1) * itemSpace - isize / 2, cSize.height * 0.5 )

	        	local onClickFunc = function()
	        		if self.tv:getIsScrolled() then return end
	        		if self.currentHeadIndex == realIndex then return end
	        		self.currentHeadIndex = realIndex
	        		self:refreshTv(true)
	        	end
		        local itemBg = G_addScale9Sp2(cell, pos, "crazytank_set_change_head.png", CCRect(5, 5, 1, 1),
                            		CCSizeMake(isize, isize), { anchorCcp = ccp(0.5, 0.5)})  
		        local headSp = G_addSp3(itemBg,ccp(G_getW(itemBg) * 0.5, 2),info.pic , 
					            { anchorCcp = ccp(0.5, 0), clickWait = true, touchNum = 4, layerNum = self.layerNum, callFun = onClickFunc} )
		        if self.currentHeadIndex == realIndex then
	        		 G_addScale9Sp2(itemBg, getCenterPoint(itemBg), "crazytank_tankselectbg.png", CCRect(30, 30, 2, 2), 
	        		 			CCSizeMake( isize + 3, isize + 3), {anchorCcp = Anchor.MiddleCenter})
		        end

		        headSp:setScale( G_getW(itemBg) / (G_getW(headSp) + 5) )

		        if info.status == 1 or info.status == 2 then -- 没解锁 
        			G_addScale9Sp2(itemBg, ccp(G_getW(itemBg) * 0.5, G_getH(itemBg) * 0.5 ) , "comBlackMask.png", CCRect(2,2,2,2), 
        		 			CCSizeMake( G_getW(itemBg), G_getH(itemBg)), { opacity = 150, anchorCcp = ccp(0.5, 0.5)})
					G_addSp3(itemBg,ccp(G_getW(itemBg), 0), "crazytank_mount_lock.png" , {  scale = 0.5, anchorCcp = ccp(1, 0)} )	
		        end

		        if useHead and useHead == headId then --使用中
	        		local usebg = G_addScale9Sp2(itemBg, ccp(G_getW(itemBg) * 0.5, 0) , "comBlackMask.png", CCRect(2,2,2,2), 
	        		 			CCSizeMake( G_getW(itemBg), 30), { opacity = 150, anchorCcp = ccp(0.5, 0)})
		        	G_addLb(usebg, getCenterPoint(usebg), getlocal("in_use"), G_getLS(22,22),  {fColor = G_ColorYellow, anchorCcp = ccp(0.5, 0.5)})
		        end
		    end
		end
	else --头像框
		local useFrame = crazytankVoApi:getHfid()
		for index = 1, self.colNum do
	        local realIndex = baseIndex + index
	        local info = self.headFrameList[realIndex]
	        if info then
	        	local frameId = info.headFrameId
	        	local pos = ccp(firstPosX + (2 * index - 1) * isize / 2 + (index - 1) * itemSpace - isize / 2, cSize.height * 0.5 )

	        	local onClickFunc = function()
	        		if self.tv:getIsScrolled() then return end
	        		if self.currentFrameIndex == realIndex then return end
	        		self.currentFrameIndex = realIndex
	        		self:refreshTv(true)
	        	end
		        local itemBg = G_addScale9Sp2(cell, pos, "crazytank_set_change_head.png", CCRect(5, 5, 1, 1),
                            		CCSizeMake(isize, isize), { anchorCcp = ccp(0.5, 0.5)})  
		        local headSp = G_addSp3(itemBg,ccp(G_getW(itemBg) * 0.5, G_getH(itemBg) * 0.5),info.pic, 
					            { anchorCcp = ccp(0.5,0.5), clickWait = true, touchNum = 4, layerNum = self.layerNum, callFun = onClickFunc} )
		        headSp:setScale( isize/ G_getW(headSp))
		        if self.currentFrameIndex and self.currentFrameIndex == realIndex then
	        		 G_addScale9Sp2(itemBg, getCenterPoint(itemBg), "crazytank_tankselectbg.png", CCRect(30, 30, 2, 2), 
	        		 			CCSizeMake( isize + 3, isize + 3), {anchorCcp = Anchor.MiddleCenter})
		        end

		        if info.status == 1 or info.status == 2 then -- 没解锁 
        			G_addScale9Sp2(itemBg, ccp(G_getW(itemBg) * 0.5, G_getH(itemBg) * 0.5 ) , "comBlackMask.png", CCRect(2,2,2,2), 
        		 			CCSizeMake( G_getW(itemBg), G_getH(itemBg)), { opacity = 150, anchorCcp = ccp(0.5, 0.5)})
					G_addSp3(itemBg,ccp(G_getW(itemBg), 0), "crazytank_mount_lock.png" , { scale = 0.5, anchorCcp = ccp(1, 0)} )	
		        end

		        if useFrame and useFrame == frameId then --使用中
	        		local usebg = G_addScale9Sp2(itemBg, ccp(G_getW(itemBg) * 0.5, 0) , "comBlackMask.png", CCRect(2,2,2,2), 
	        		 			CCSizeMake( G_getW(itemBg), 30), { opacity = 150, anchorCcp = ccp(0.5, 0)})
		        	G_addLb(usebg, getCenterPoint(usebg), getlocal("in_use"), G_getLS(22,22),  {fColor = G_ColorYellow, anchorCcp = ccp(0.5, 0.5)})
		        end

		    end
		end
	end
end


function crazytankSetHeadChangeDialog:getCellNum()
	if self.selectTabIdx == 1 then --头像
		return math.ceil(SizeOfTable(self.headList) / self.colNum)
	else
		return math.ceil(SizeOfTable(self.headFrameList) / self.colNum)
	end
end

function crazytankSetHeadChangeDialog:onClickTab(tabIdx)
    if next(self.tabBtnMap) then

        if self.selectTabIdx and self.selectTabIdx == tabIdx then
            --这次选择与上次一样
            return
        end
        self.tabBtnMap[self.selectTabIdx].tvPos = self.tv:getRecordPoint()
        self.selectTabIdx = tabIdx

        for id, info in pairs(self.tabBtnMap) do
            if tabIdx == id then --选中
                if info.btn then
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_newBtn6.png")
                    info.btn:setDisplayFrame(frame)
                end
                if info.lb and not tolua.isnull(info.lb) then
                    info.lb:setColor(ccc3(0,0,0))
                end
            else --没选中
                if info.btn then
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_newBtn7.png")
                    info.btn:setDisplayFrame(frame)
                end
                if info.lb and not tolua.isnull(info.lb) then
                    info.lb:setColor(ccc3(200,200,200))
                end
            end
        end

        self:refreshTv()

        if self.tabBtnMap[self.selectTabIdx].tvPos then
        	self.tv:recoverToRecordPoint(self.tabBtnMap[self.selectTabIdx].tvPos)
        end
    end
end

function crazytankSetHeadChangeDialog:refreshBtn()
	if self.btnNode then
		self.btnNode:removeAllChildrenWithCleanup(true)
	else
		self.btnNode = CCNode:create()
		self.bgLayer:addChild(self.btnNode)
		self.btnNode:setPosition( G_getW(self.bgLayer) * 0.5, 0 )
	end

	if self.selectTabIdx == 1 then --头像
		local info = self.headList[self.currentHeadIndex]
		local headId = info.headId

		local btnStr = nil
		if info.status == 0 then --切换
			btnStr = getlocal("dailyAnswer_tab1_btn")
		elseif info.status == 2 then --活动获取
			btnStr = getlocal("accessory_get")
		elseif info.status == 1 then --购买
			btnStr = getlocal("buy")
		end


		local onClickFunc = function()
			if info.status == 1 then --去买

				local haveNum = crazytankVoApi:getB1()
				if info.get1 > haveNum then
                    local tipStr = getlocal("dbsc_excdisable3")
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tipStr, 28)
					return 
				end

				local realBuyFunc = function()
			        crazytankVoApi:sockRequest("user.buyhead", { id = headId, method = 1}, function (...)
                        local tipStr = getlocal("vip_tequanlibao_goumai_success")
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tipStr, 28)
						
                        -- playerVoApi:setB1(crazytankVoApi:getB1() - info.get1)
                        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})

						self.headList =crazytankVoApi:getHeadData()
                        self:refreshTv(true)
			        end)
				end

				local confirmStr = getlocal("crazytank_set_head_tip", { info.get1})
				-- G_dailyConfirm("crazytank.head.buy", confirmStr, realBuyFunc, self.layerNum + 1)
				
	            smallDialog:showSureAndCancle("graybg", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), 
	                    CCRect(168, 86, 10, 10), realBuyFunc, getlocal("dialog_title_prompt"), confirmStr, nil, self.layerNum + 1)


			elseif info.status == 0 then --切换
				local frameId = crazytankVoApi:getHfid()
		        crazytankVoApi:sockRequest("user.sethead", { pic = headId, bpic = frameId}, function (...)
                    local tipStr = getlocal("crazytank_set_head_succ")
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tipStr, 28)
					
					self.headList =crazytankVoApi:getHeadData()
                    self:refreshTv(true)

                    eventDispatcher:dispatchEvent("crazytank.set.change")
                    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources", isMilitaryRankChanged = true})
		        end)
		    elseif 	info.status == 2 then --去获取

			end
		end
		local btnStrInfo = {}
		      btnStrInfo[1] = btnStr
		      btnStrInfo[3] = G_ColorBlack
		local btn = G_createBotton(self.btnNode, ccp(0,  80 ), btnStrInfo, "newYellowBtn.png", "newYellowBtn.png", "newYellowBtn.png", onClickFunc, 1, -(self.layerNum - 1) * 20 - 10, 0, nil, ccp(0.5, 0.5))     
    		
		if info.status == 1 then
    		G_addSp_noTouch(self.btnNode, ccp(-2, 130), "commonPropIcon_crazytank_p1.png", {anchorCcp = ccp(1, 0.5), scale = 0.4})
        	local lb = G_addLb(self.btnNode, ccp( 2, 130), tostring(info.get1), G_getLS(22,22),  {bold = true, fColor = ccc3(186,186,186), anchorCcp = ccp(0, 0.5)})
        	local haveNum = crazytankVoApi:getB1()
        	if haveNum < info.get1 then
        		lb:setColor(G_ColorRed)
        	end
        elseif info.status == 2 then
        	btn:setVisible(false)
        	G_addWrapLb2(self.btnNode, ccp(0, 80), getlocal("crazytank_set_head_acget"), G_getLS(22,22), G_VisibleSizeWidth, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
   		end

	else --头像框
		if self.currentFrameIndex then

			local info = self.headFrameList[self.currentFrameIndex]
			local headFrameId = info.headFrameId

			local btnStr = nil
			if info.status == 0 then --切换
				btnStr = getlocal("dailyAnswer_tab1_btn")
			elseif info.status == 2 then --活动获取
				btnStr = getlocal("accessory_get")
			elseif info.status == 1 then --购买
				btnStr = getlocal("buy")
			end



			local onClickFunc = function()
				if info.status == 1 then --去买
					local haveNum = crazytankVoApi:getB1()
					if info.get1 > haveNum then
                        local tipStr = getlocal("dbsc_excdisable3")
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tipStr, 28)
						return 
					end

					local realBuyFunc = function()
				        crazytankVoApi:sockRequest("user.buyhead", { id = headFrameId, method = 2}, function (...)
	                        local tipStr = getlocal("vip_tequanlibao_goumai_success")
	                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tipStr, 28)
							
	                        -- playerVoApi:setB1(crazytankVoApi:getB1() - info.get1)
	                        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})

							self.headFrameList =crazytankVoApi:getHeadFrameData()
	                        self:refreshTv(true)
				        end)
					end

					local confirmStr = getlocal("crazytank_set_head_tip", { info.get1})
		            smallDialog:showSureAndCancle("graybg", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), 
		                    CCRect(168, 86, 10, 10), realBuyFunc, getlocal("dialog_title_prompt"), confirmStr, nil, self.layerNum + 1)

					
					-- G_dailyConfirm("crazytank.headframe.buy", confirmStr, realBuyFunc, self.layerNum + 1)				        					
				elseif info.status == 0 then --切换
					local headId = crazytankVoApi:getHead()
			        crazytankVoApi:sockRequest("user.sethead", { pic = headId, bpic = headFrameId}, function (...)
                        local tipStr = getlocal("crazytank_set_head_succ")
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tipStr, 28)
						
						self.headFrameList =crazytankVoApi:getHeadFrameData()
                        self:refreshTv(true)

                        eventDispatcher:dispatchEvent("crazytank.set.change")
                        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources", isMilitaryRankChanged = true})

			        end)
			    elseif info.status == 2 then --去获取

				end
			end
			local btnStrInfo = {}
			      btnStrInfo[1] = btnStr
			      btnStrInfo[3] = G_ColorBlack
			local btn = G_createBotton(self.btnNode, ccp(0,  80 ), btnStrInfo, "newYellowBtn.png", "newYellowBtn.png", "newYellowBtn.png", onClickFunc, 1, -(self.layerNum - 1) * 20 - 10, 0, nil, ccp(0.5, 0.5))     
    		
    		if info.status == 1 then
	    		G_addSp_noTouch(self.btnNode, ccp(-2, 130), "commonPropIcon_crazytank_p1.png", {anchorCcp = ccp(1, 0.5), scale = 0.4})
	        	local lb = G_addLb(self.btnNode, ccp( 2, 130), tostring(info.get1), G_getLS(22,22),  {bold = true, fColor = ccc3(186,186,186), anchorCcp = ccp(0, 0.5)})
	        	local haveNum = crazytankVoApi:getB1()
	        	if haveNum < info.get1 then
	        		lb:setColor(G_ColorRed)
	        	end
	        elseif info.status == 2 then
	        	btn:setVisible(false)
	        	G_addWrapLb2(self.btnNode, ccp(0, 80), getlocal("crazytank_set_head_acget"), G_getLS(22,22), G_VisibleSizeWidth, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
	   		end
		else

		end
	end
end

function crazytankSetHeadChangeDialog:refreshTv(useOldPos)
    if self.tv then
    	local recordPoint = self.tv:getRecordPoint()
    	self.tv:reloadData()
    	if useOldPos then
    		self.tv:recoverToRecordPoint(recordPoint)
    	end
    	self:refreshBtn()
    end
end

return crazytankSetHeadChangeDialog