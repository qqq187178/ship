--[[
	选将领
]]

local crazytankFetterHouseDialog = class("crazytankFetterHouseDialog", smallDialog:new())

function crazytankFetterHouseDialog:dispose()
	crazytankVoApi:removeShowedDialog(self)

end

function crazytankFetterHouseDialog:ctor(layerNum, heroList, index, slot, mountId)
    crazytankVoApi:addShowedDialog(self)

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum 

    self.select = nil

    local size = CCSizeMake(546, 500 )
    local titleStr = getlocal("crazytank_fetter_select")

    local dialogBg = G_CreateCrazytank_SmallDialog3(size, {titleStr }, handler(self, self.close), self.layerNum,{addBlackBg = true} )
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(size.width,size.height)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,self.layerNum)



    local tvBg = G_addScale9Sp2(self.bgLayer, ccp(size.width * 0.5, 120), "crazytank_newUIBg1.png", CCRect(4, 4, 1, 1), CCSizeMake(size.width - 20, size.height - 170 ), 
                {opacity = 150, anchorCcp =ccp(0.5, 0)})

    self.heroList = heroList
    self.colNum = 5 
    local cellNum = math.ceil(SizeOfTable(self.heroList)/ self.colNum)

	local cellSize = CCSizeMake(G_getW(tvBg), 125 )
	local tvSize = CCSizeMake( G_getW(tvBg), G_getH(tvBg) )
	self.tv = G_createTableView(tvSize, cellNum, cellSize, handler(self, self.tableCellAtIndex))
	self.tv:setAnchorPoint(ccp(0, 0))
	self.tv:setPosition(0, 0)
	self.tv:setMaxDisToBottomOrTop(0)
	self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 6)
	tvBg:addChild(self.tv, 1)  


    local function onClick()
    	if not self.select then
            local tipStr = getlocal("crazytank_fetter_click")
            --飘字
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),tipStr, 28)
            return 
    	end
    	local heroInfo = self.heroList[self.select]
    	if heroInfo.mountId and heroInfo.mountId == mountId then
            local tipStr = getlocal("crazytank_fetter_suc")
            --飘字
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),tipStr, 28)            
            self:close()
    	else
	        crazytankVoApi:sockRequest("mount.trammels", {index = index, id = heroInfo.slotId, slot = slot }, function (...)
	            local tipStr = getlocal("crazytank_fetter_suc")
	            --飘字
	            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),tipStr, 28)            
	            
	            eventDispatcher:dispatchEvent("crazy.fetter.refresh", nil)

                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "attributes"})
                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "userinfo"})
                
	            self:close()
	        end)  
    	end
    end
    local btn2 = G_createBotton(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5 , 60 ), nil, "crazytank_mount_get2.png", "crazytank_mount_get_down2.png", "crazytank_mount_get2.png", onClick, 1, -(self.layerNum - 1) * 20 - 3, 0, nil, ccp(0.5, 0.5))     
    G_addLb(btn2, ccp(G_getW(btn2)/2, G_getH(btn2) / 2 ), getlocal("dailyAnswer_tab1_btn"), G_getLS(25,21),  {fColor = ccc3(0,0,0), anchorCcp = ccp(0.5, 0.5)})
    
end

function crazytankFetterHouseDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
	local baseIndex = idx * self.colNum
	local spaceX = 40 --背景的间隔
	local bgWidth = math.floor(( cSize.width - spaceX * (self.colNum + 1) ) / self.colNum)

	local py = cSize.height - 10
	for index = 1, self.colNum do
		local realIndex = baseIndex + index
		local heroInfo = self.heroList[realIndex]
		if heroInfo then
			local callFun = function()
				if self.tv then
					if self.tv:getIsScrolled() then return end
					if self.select and self.select == realIndex then return end
					self.select = realIndex

	                local recordPoint=self.tv:getRecordPoint()
	                self.tv:reloadData()
	                self.tv:recoverToRecordPoint(recordPoint)	
				end
			end
			local px = spaceX + bgWidth / 2 + (index - 1) * ( bgWidth + spaceX )
			local iconBg = G_addSp3(cell, ccp( px , py ), "crazytank_eq" .. heroInfo.ra .. ".png", { anchorCcp = ccp(0.5, 1), layerNum = self.layerNum, clickWait = true, callFun = callFun})
			local pic = "crazytank_mount_icon" .. heroInfo.mountId .. ".png"
			local nameStr = crazytankVoApi:getMountNameStr(heroInfo.mountId)
			G_addSp3(iconBg, getCenterPoint(iconBg), pic, { anchorCcp = ccp(0.5, 0.5)})
			local nameColor = crazytankVoApi.ecolor[heroInfo.ra]

			G_addWrapLb2(iconBg, ccp(G_getW(iconBg)/2 -0.5, -15 +0.5), nameStr, G_getLS(20,17), G_getW(iconBg) * 1.5, 
						{ fColor = ccc3(0,0,0), bold = true, anchorCcp = ccp(0.5, 0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter })
			G_addWrapLb2(iconBg, ccp(G_getW(iconBg)/2 +0.5, -15 - 0.5), nameStr, G_getLS(20,17), G_getW(iconBg) * 1.5, 
						{ fColor = ccc3(0,0,0), bold = true, anchorCcp = ccp(0.5, 0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter })		
			G_addWrapLb2(iconBg, ccp(G_getW(iconBg)/2, -15), nameStr, G_getLS(20,17), G_getW(iconBg) * 1.5, 
						{ fColor = nameColor,bold = true, anchorCcp = ccp(0.5, 0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter })

			G_addLb(iconBg, ccp(G_getW(iconBg) - 4, 4), "Lv." .. heroInfo.lv, G_getLS(20,17), {anchorCcp = ccp(1, 0)} )
		
			if self.select and self.select == realIndex then
        		G_addScale9Sp2(iconBg, getCenterPoint(iconBg), "crazytank_tankselectbg.png", CCRect(30, 30, 2, 2), CCSizeMake(G_getW(iconBg) + 2, G_getH(iconBg) + 2 ), {anchorCcp = Anchor.MiddleCenter})
			end
		end
	end
end

return crazytankFetterHouseDialog