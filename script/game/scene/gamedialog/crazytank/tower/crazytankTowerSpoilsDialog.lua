--[[
	战利品选择
]]

local crazytankTowerSpoilsDialog = class("crazytankTowerSpoilsDialog", smallDialog:new())

function crazytankTowerSpoilsDialog:dispose()
	crazytankVoApi:removeShowedDialog(self)
    eventDispatcher:removeEventListener("crazytank.tower.select.close", self.closeListener)
    self.closeListener = nil
    eventDispatcher:removeEventListener("crazytank.tower.select.guide", self.guideListener)
    self.guideListener = nil

	self = nil
end

function crazytankTowerSpoilsDialog:ctor(layerNum)
	crazytankVoApi:addShowedDialog(self)

	self.currentSelect = nil --当前选择
	self.slotsList = crazytankVoApi:getTowerMySpoils()

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum 

    local size = CCSizeMake(546, 860 )
    local titleStr = getlocal("crazytank_tower_spoils_title")
    local titleCfg = { titleStr}
    self.bgLayer= G_CreateCrazytank_SmallDialog1(size, titleCfg, handler(self, self.close) , self.layerNum,{addBlackBg = true})
    self.dialogLayer=CCLayer:create()
    self.bgSize=CCSizeMake(size.width,size.height)

    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setBSwallowsTouches(true);

	G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1),
                        CCSizeMake(G_SW, (G_SH-G_getH(self.bgLayer)-5)/2), { opacity = 0, layerNum = self.layerNum, touchNum = 9, anchorCcp = ccp(0.5, 0),callFun=handler(self, self.close)})

    G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, 0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1),
                        CCSizeMake(G_SW, (G_SH-G_getH(self.bgLayer)-5)/2), { opacity = 0,layerNum = self.layerNum, touchNum = 9, anchorCcp = ccp(0.5, 1),callFun=handler(self, self.close)})

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setTag(10811)

    local bgPy = G_getH(self.bgLayer) - 55
    --我的战利品背景
    local mySpoilsBg = G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, bgPy) , "crazytank_newUIBg1.png", CCRect(4,4,1,1),
	                                            CCSizeMake(526, 267), { opacity = 150, anchorCcp = ccp(0.5, 1)})

	G_addSp3(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, bgPy - 22 )  ,"crazytank_newtitlebg.png", { anchorCcp = ccp(0.5, 0.5)})
    G_addLb(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, bgPy - 22 ), getlocal("crazytank_tower_spoils"), 25, {bold = true, anchorCcp = ccp(0.5, 0.5) })
    
    self.rowNum = 4
	local mySpoilsCellNum = math.ceil(SizeOfTable(self.slotsList) / self.rowNum)

	local mySpoilsTvSize = CCSizeMake(G_getW(self.bgLayer), G_getH(mySpoilsBg) - 70 )
	local mySpoilsCellSize = CCSizeMake(mySpoilsTvSize.width, mySpoilsTvSize.height / 2 )
	local mySpoilsTv = G_createTableView(mySpoilsTvSize, mySpoilsCellNum, mySpoilsCellSize, function(cell, cSize, idx, cellCount) 
		local isize = 78
	    local itemSpace = 30
	    local firstPosX = G_getCenterSx(cSize.width, isize, self.rowNum, itemSpace)	

	    for index = 1, self.rowNum do
	    	local realIndex = idx * self.rowNum + index
	    	local px = firstPosX + (2 * index - 1) * isize / 2 + (index - 1) * itemSpace - isize / 2
	    	local headPos = ccp(px, cSize.height - 10 )
	    	local spoils = self.slotsList[realIndex]

	        if spoils.unlock then 
	            if spoils.id then --有战利品

	                local onClickIconFunc = function()
	                    self:removeBubble()

	                    local nodePos = self.bgLayer:convertToNodeSpace(cell:convertToWorldSpace(headPos)) 
	                    local bubPos = nil
	                    local rect = nil
	                    if self.rowNum == index then
	                        bubPos = ccp(nodePos.x - 125 , nodePos.y)
	                        rect = CCRect(13, 5, 1, 1)
	                    else
	                        bubPos = ccp(nodePos.x + 125 , nodePos.y)
	                        rect = CCRect(40, 5, 1, 1)
	                    end

	                    local bubbleBg = G_addScale9Sp2(self.bgLayer, bubPos , "crazytank_buff_info_bubble.png", rect,
	                                            CCSizeMake(290, 100), { zorder = 10, anchorCcp = ccp(0.5, 0)})
	          
	                    G_addScale9Sp2(bubbleBg, getCenterPoint(bubbleBg), "crazytank_buff_info_bubble.png", rect,
                        		CCSizeMake( G_VisibleSizeWidth * 3, G_VisibleSizeHeight * 3 ), { opacity = 0, layerNum = self.layerNum, callFun = handler(self, self.removeBubble), anchorCcp = ccp(0.5, 0.5)})
                   
	                    --一条线
	                    local lineSp = G_addSp3(bubbleBg, ccp(G_getW(bubbleBg) * 0.5, G_getH(bubbleBg) * 0.5 + 10 )  ,"crazytank_buff_info_line.png", { anchorCcp = ccp(0.5, 0.5)})

	                    --名字
	                    local nameStr = getlocal("crazytank_tower_spoils_name_" .. spoils.buff)
	                    local valueStr = crazytankVoApi:formatAttributeValue(spoils.buff, spoils.buffvalue)
	                    local desStr = getlocal("crazytank_tower_spoils_desc_" .. spoils.buff) .. " <rayimg>" .. valueStr .. "<rayimg>"

	                    G_addWrapLb2(bubbleBg, ccp( 10, G_getPy(lineSp) + 20), nameStr, G_getLS(21, 17), 200 , 
	                        { bold = true, anchorCcp = ccp(0, 0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

	                    local desPos = ccp( 10, G_getPy(lineSp) - 20)
	                    local lb, rh = G_addRichLabel(bubbleBg, desPos, desStr,
	                                        {anchorCcp = ccp(0, 1), ft = G_getLS(21, 17), fw =  G_getW(bubbleBg) , 
	                                        color = {G_ColorWhite, G_ColorGreen, G_ColorGreen, G_ColorGreen},
	                                        kAlignment = kCCTextAlignmentLeft})
	                    lb:setPositionY(desPos.y + rh * 0.5 )

	                    --等级
	                    local lvBg = G_addSp3(bubbleBg, ccp(G_getW(bubbleBg), G_getPy(lineSp) + 20 )  ,"crazytank_fumotimebg.png", { scaleX = 0.6 ,  anchorCcp = ccp(1, 0.5)})
	                    G_addLb(bubbleBg, ccp(G_getW(bubbleBg) - 30, G_getPy(lineSp) + 20 ), getlocal("fightLevel", {spoils.lv}), G_getLS(21, 17), {  anchorCcp = ccp(1, 0.5)})

	                    self.bubbleBg = bubbleBg
	                end


	                local qPic = "crazytank_eq" .. spoils.ra .. ".png"
	                local qBg = G_addSp3(cell, headPos ,qPic, { callFun = onClickIconFunc ,
	                        layerNum = self.layerNum, clickWait = true, touchNum = 1, anchorCcp = ccp(0.5, 1)})
	                local spPic = "crazytank_tower_" .. spoils.buff .. ".png"
	                local iconSp = G_addSp3(qBg,  getCenterPoint(qBg), spPic, { anchorCcp = ccp(0.5, 0.5)})
	                iconSp:setScale(G_getW(qBg) / G_getW(iconSp))
	                --等级
	                G_addLb(qBg, ccp(G_getW(qBg) * 0.5,1), getlocal("fightLevel", {spoils.lv}), G_getLS(19, 19), {  anchorCcp = ccp(0.5, 0)})

	            else
	                G_addScale9Sp2(cell, headPos, "crazytank_air_change_bg.png", CCRect(20, 20, 1, 1),
	                   	CCSizeMake(isize, isize), { anchorCcp = ccp(0.5, 1)})
	            end
	        else --点了解锁

	            local headBg = G_addScale9Sp2(cell, headPos, "crazytank_air_change_bg.png", CCRect(20, 20, 1, 1),
	                   	CCSizeMake(isize, isize), { callFun = handler(self, self.onClickBuySlot) ,
                                layerNum = self.layerNum, clickWait = true, touchNum = 1, anchorCcp = ccp(0.5, 1)})
	            G_addSp3(headBg,  getCenterPoint(headBg), "crazytank_mount_lock.png", { anchorCcp = ccp(0.5, 0.5)})
	        end
	    end	

	end)
    mySpoilsTv:setAnchorPoint(ccp(0, 0))
    mySpoilsTv:setPosition(0, G_getPy(mySpoilsBg) - G_getH(mySpoilsBg) + 15 )
    mySpoilsTv:setMaxDisToBottomOrTop(0)
    mySpoilsTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(mySpoilsTv)
    self.mySpoilsTv = mySpoilsTv

    --选择战利品背景
    local bgPy2 = G_getPy(mySpoilsBg) - G_getH(mySpoilsBg) - 10
    local selectSpoilsBg = G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, bgPy2) , "crazytank_newUIBg1.png", CCRect(4,4,1,1),
	                                            CCSizeMake(526, 510), { opacity = 150, anchorCcp = ccp(0.5, 1)})
	G_addSp3(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, bgPy2 - 22 )  ,"crazytank_newtitlebg.png", { anchorCcp = ccp(0.5, 0.5)})
    G_addLb(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, bgPy2 - 22 ), getlocal("crazytank_tower_spoils_select"), 25, {bold = true, anchorCcp = ccp(0.5, 0.5)})
    

    local btnPy = 70
    --放弃
    local function onClickCannel()
        crazytankVoApi:sockRequest("tower.ckeckbuff", {id = 0 }, function ()
        	eventDispatcher:dispatchEvent("crazytank.tower.chall.refresh")
        	self:close()
        end)	
    end
    local btnStrInfo = {}
    	  btnStrInfo[1] = getlocal("dailyTaskCancel")
    	  btnStrInfo[3] = G_ColorBlack
    G_createBotton(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.25 + 10 , btnPy ), btnStrInfo, "crazytank_mount_get1.png", "crazytank_mount_get_down1.png", "crazytank_mount_get1.png", onClickCannel, 1, -(self.layerNum - 1) * 20 - 5, 0, nil, ccp(0.5, 0.5))     

    local selectList = crazytankVoApi:getTowerSelectSpoils()

    --确定
    local function onClickSure()
    	if not self.currentSelect then
            local tipStr = getlocal("crazytank_tower_select_spoils")
            --飘字
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),tipStr, 28)
    		return
    	end
		local curSel = selectList[self.currentSelect]
		local isGet, isMaxLv = crazytankVoApi:checkTowerUpLv(curSel.id)
		if isGet and not isMaxLv then --选择的和已有的相同，升级
	        crazytankVoApi:sockRequest("tower.ckeckbuff", {id = self.currentSelect}, function ()
	            local tipStr = getlocal("alien_tech_upgrade_success")
	            --飘字
	            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),tipStr, 28)	        	

	            eventDispatcher:dispatchEvent("crazytank.tower.chall.refresh")

	            self:close()
	        end)
	    elseif isGet and isMaxLv then
	    	--满级 啥都不让做
		else
	    	if crazytankVoApi:checkTowerFull() then --如果满了打开替换页面
	    		crazytankVoApi:openTowerChangeDialog(self.layerNum + 1, curSel)
	    	else
		        crazytankVoApi:sockRequest("tower.ckeckbuff", {id = self.currentSelect}, function ()
		            local tipStr = getlocal("crazytank_tower_get_tip")
		            --飘字
		            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),tipStr, 28)	        	

		            eventDispatcher:dispatchEvent("crazytank.tower.chall.refresh")

		            self:close()
		        end)
	    	end

		end
    end
    local btnStrInfo = {}
    	  btnStrInfo[1] = getlocal("confirm")  
    	  btnStrInfo[3] = G_ColorBlack  
    local sureBtn = G_createBotton(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.75 - 10, btnPy ), btnStrInfo, "crazytank_mount_get2.png", "crazytank_mount_get_down2.png", "crazytank_mount_get2.png", onClickSure, 1, -(self.layerNum - 1) * 20 - 5, 0, nil, ccp(0.5, 0.5))     
    

    local function refreshPage()
		if self.selectSpoilsTv then
			self.selectSpoilsTv:reloadData()
		end

		local curSel = selectList[self.currentSelect]
		local isGet, isMaxLv = crazytankVoApi:checkTowerUpLv(curSel.id)
		--刷新下按钮显示
		if sureBtn then
			local lb = sureBtn:getChildByTag(101)
			if lb then lb:removeFromParentAndCleanup(true) end

			if isGet and isMaxLv then
				local desStr =  getlocal("crazytank_tower_lvmax")
				local btnLb = G_addWrapLb2(sureBtn, getCenterPoint(sureBtn), desStr,  G_getLS(25, 25), G_getW(sureBtn),{ fColor = G_ColorBlack, lbType = "center", anchorCcp = ccp(0.5, 0.5) })
				sureBtn:setEnabled(false)
				btnLb:setTag(101)
			else
				local desStr =  getlocal("confirm")
				local btnLb = G_addWrapLb2(sureBtn, getCenterPoint(sureBtn), desStr,  G_getLS(25, 25), G_getW(sureBtn),{ fColor = G_ColorBlack,lbType = "center", anchorCcp = ccp(0.5, 0.5) })
				sureBtn:setEnabled(true)
				btnLb:setTag(101)
			end
		end
	end

    local selectTvPy = btnPy + 60
    --待选择的战利品
	local selectSpoilsTvSize = CCSizeMake(G_getW(self.bgLayer), bgPy2 -  selectTvPy )
	local selectSpoilsCellSize = selectSpoilsTvSize
	local selectSpoilsTv = G_createTableView(selectSpoilsTvSize, 1, selectSpoilsCellSize, function(cell, cSize, idx, cellCount) 
		

		--奖励的属性
		local desBg = G_addScale9Sp2(cell, ccp(cSize.width * 0.5, 30), "crazytank_eq1.png", CCRect(10, 10, 1, 1),
     					CCSizeMake(464, 112), {  anchorCcp = ccp(0.5, 0)})
		desBg:setOpacity(0)

		if self.currentSelect then
			local curSel = selectList[self.currentSelect]

			--属性名
			local nameStr = getlocal("crazytank_tower_spoils_name_" .. curSel.buff)
			local nameLb = G_addLb(desBg, ccp( 20, G_getH(desBg) * 0.5 + 25 ), nameStr, G_getLS(22, 18), {bold = true, fColor = ccc3(200, 200, 200), anchorCcp = ccp(0, 0.5)})
	    
			--属性描述
			local valueStr = crazytankVoApi:formatAttributeValue(curSel.buff, curSel.buffvalue)
			local desStr =  getlocal("crazytank_tower_spoils_desc_" .. curSel.buff ) .. " <rayimg>" .. valueStr .. "<rayimg>"

            local desPos = ccp( G_getPx(nameLb), G_getH(desBg) * 0.5 - 25)
            local lb, rh = G_addRichLabel(desBg, desPos, desStr,
                                {anchorCcp = ccp(0, 1), ft = G_getLS(21, 18), fw =  G_getW(desBg)  -G_getPx(nameLb) , 
                                color = {G_ColorWhite, G_ColorGreen, G_ColorGreen, G_ColorGreen},
                                kAlignment = kCCTextAlignmentLeft})
            lb:setPositionY(desPos.y + rh * 0.5 )
		else
			local desStr = getlocal("crazytank_tower_select_spoils")
			G_addWrapLb2(desBg, ccp( G_getW(desBg)* 0.5, G_getH(desBg) * 0.5), desStr,  G_getLS(21, 18), G_getW(desBg),{ lbType = "center", anchorCcp = ccp(0.5, 0.5) })

		end


		--三个战利品
		local rowNum = 3
		local isize = 78
	    local itemSpace = 30
	    local firstPosX = G_getCenterSx(cSize.width, isize, rowNum, itemSpace)	
	    local spoilsPy = G_getPy(desBg) + G_getH(desBg) + 85
	    for index = 1, rowNum do
	    	local spoils = selectList[index]
	    	local px = firstPosX + (2 * index - 1) * isize / 2 + (index - 1) * itemSpace - isize / 2
	    	local spoilsPos = ccp(px, spoilsPy)

	    	local onClickIconFunc = function ( ... )
	    		if self.currentSelect and self.currentSelect == index then
	    			return
	    		end
	    		self.currentSelect = index

	    		if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 203 then
	    			crazyTankGuideMgr:toNextStep()
	    		end
	    		refreshPage()
	    	end

			local spoilsBg = G_addSp3(cell, spoilsPos , "crazytank_eq1.png", { callFun = onClickIconFunc,
								layerNum = self.layerNum, touchNum = 4, clickWait = true, anchorCcp = ccp(0.5, 0.5)})
            
            local qPic = "crazytank_eq" .. spoils.ra .. ".png"
            local qBg = G_addSp3(spoilsBg, getCenterPoint(spoilsBg) ,qPic, { anchorCcp = ccp(0.5, 0.5)})
            local spPic = "crazytank_tower_" .. spoils.buff .. ".png"
            local iconSp = G_addSp3(qBg,  getCenterPoint(qBg), spPic, { anchorCcp = ccp(0.5, 0.5)})
            iconSp:setScale(G_getW(qBg) / G_getW(iconSp))
            --等级
            G_addLb(qBg, ccp(G_getW(qBg) * 0.5,1), getlocal("fightLevel", {spoils.lv}), G_getLS(19, 19), {  anchorCcp = ccp(0.5, 0)})


            if self.currentSelect and self.currentSelect == index then --选中
            	G_addScale9Sp2(spoilsBg, ccp( G_getW(spoilsBg) * 0.5, G_getH(spoilsBg) * 0.5), "crazytank_tankselectbg.png", CCRect(28, 28, 1, 1),
     					CCSizeMake(G_getW(spoilsBg) + 2, G_getH(spoilsBg) + 2), {  anchorCcp = ccp(0.5, 0.5)})

            end
            if index == 1 then
            	self.guideBtn = spoilsBg
            end
	    end	

	end)
    selectSpoilsTv:setAnchorPoint(ccp(0, 0))
    selectSpoilsTv:setPosition(0, selectTvPy  )
    selectSpoilsTv:setMaxDisToBottomOrTop(0)
    selectSpoilsTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(selectSpoilsTv)
    self.selectSpoilsTv = selectSpoilsTv

    self.closeListener = function (event, data)
    	self:close()
    end
    eventDispatcher:addEventListener("crazytank.tower.select.close", self.closeListener)   


    self.guideListener = function (event, data)
        if self.guideBtn and crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 202 then
            crazyTankGuideMgr:setGuideStepField(203, self.guideBtn)
            crazyTankGuideMgr:setGuideStepField(204, sureBtn)

            crazyTankGuideMgr:toNextStep()
        end

    end
    eventDispatcher:addEventListener("crazytank.tower.select.guide", self.guideListener)   

end

function crazytankTowerSpoilsDialog:close()
	self.super.close(self)
	if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 204 then
		crazyTankGuideMgr:toNextStep()
	end	
end

--去买槽
function crazytankTowerSpoilsDialog:onClickBuySlot()
    local ret = crazytankVoApi:getTowerUnlockPay()
    local propNameStr = getlocal("crazytank_name_" .. ret.propId)
    local desStr = ret.pay .. propNameStr
    local tipStr = getlocal("crazytank_tower_unlock_tip", {desStr})

    smallDialog:showSureAndCancle("graybg", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), 
        CCRect(168, 86, 10, 10), function()

        local haveNum = crazytankVoApi:getPropNum(ret.propId)
        if haveNum < ret.pay then
            local tipStr = getlocal("activity_yrj_clownNotEnough", {propNameStr})
            --飘字
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                    tipStr, 28)    
        else
            crazytankVoApi:sockRequest("tower.buypos", {}, function ()
                local tipStr = getlocal("crazytank_tower_unlock_suc")
                --飘字
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                        tipStr, 28)

                self.slotsList = crazytankVoApi:getTowerMySpoils()
                if self.mySpoilsTv then self.mySpoilsTv:reloadData() end
                eventDispatcher:dispatchEvent("crazytank.tower.chall.refresh")
                
            end)
        end

    end, getlocal("dialog_title_prompt"), tipStr, nil, self.layerNum + 1)

end

function crazytankTowerSpoilsDialog:removeBubble()
    if self.bubbleBg then 
        self.bubbleBg:removeFromParentAndCleanup(true)
    end
    self.bubbleBg = nil
end

return crazytankTowerSpoilsDialog