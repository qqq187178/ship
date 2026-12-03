--[[
	替换战利品
]]

local crazytankTowerChangeDialog = class("crazytankTowerChangeDialog", smallDialog:new())

function crazytankTowerChangeDialog:dispose()
	crazytankVoApi:removeShowedDialog(self)

    eventDispatcher:removeEventListener("crazytank.tower.change.close", self.closeListener)
    self.closeListener = nil

	self = nil
end

function crazytankTowerChangeDialog:ctor(layerNum, selectData)
	crazytankVoApi:addShowedDialog(self)

	self.slotsList = crazytankVoApi:getTowerMySpoils()
	self.changeIdx = nil

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum 

    local size = CCSizeMake(546, 830 )
    local titleStr = getlocal("crazytank_tower_spoils_title")
    local titleCfg = { titleStr}
    self.bgLayer=G_CreateCrazytank_SmallDialog1(size, titleCfg, handler(self, self.close) , self.layerNum)
	self.dialogLayer=CCLayer:create()
    self.bgSize=CCSizeMake(size.width,size.height)
    self:show()
   
    local function touchLuaSpr()

    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,self.layerNum)

    local bgPy = G_getH(self.bgLayer) - 55
    --选择战利品背景 
    local changeSpoilsBg = G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, bgPy) , "crazytank_newUIBg1.png", CCRect(4,4,1,1),
	                                            CCSizeMake(526, 267), { opacity = 150, anchorCcp = ccp(0.5, 1)})

	G_addSp3(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, bgPy - 22 )  ,"crazytank_newtitlebg.png", { anchorCcp = ccp(0.5, 0.5)})
    G_addLb(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, bgPy - 22 ), getlocal("crazytank_tower_spoils_select"), 25, {bold = true, anchorCcp = Anchor.MiddleCenter})
    

	local changeSpoilsTvSize = CCSizeMake(G_getW(self.bgLayer), G_getH(changeSpoilsBg))
	local changeSpoilsCellSize = changeSpoilsTvSize
	local changeSpoilsTv = G_createTableView(changeSpoilsTvSize, 1, changeSpoilsCellSize, function(cell, cSize, idx, cellCount) 
		--奖励的属性
		local desBg = G_addScale9Sp2(cell, ccp(cSize.width * 0.5, cSize.height * 0.5 - 20 ), "crazytank_eq1.png", CCRect(10, 10, 1, 1),
     					CCSizeMake(464, 112), {  anchorCcp = ccp(0.5, 0.5)})
		desBg:setOpacity(0)
		--图标
		local iconBg = G_addSp3(desBg, ccp( 40, G_getH(desBg) * 0.5) , "crazytank_eq1.png", { callFun = nil,
								layerNum = self.layerNum, touchNum = 1, anchorCcp = ccp(0, 0.5)})
		
        local qPic = "crazytank_eq" .. selectData.ra .. ".png"
        local qBg = G_addSp3(iconBg, getCenterPoint(iconBg) ,qPic, { anchorCcp = ccp(0.5, 0.5)})
        local spPic = "crazytank_tower_" .. selectData.buff .. ".png"
        local iconSp = G_addSp3(qBg,  getCenterPoint(qBg), spPic, { anchorCcp = ccp(0.5, 0.5)})
        iconSp:setScale(G_getW(qBg) / G_getW(iconSp))
        --等级
        G_addLb(qBg, ccp(G_getW(qBg) * 0.5,1), getlocal("fightLevel", {selectData.lv}), G_getLS(19, 19), {  anchorCcp = ccp(0.5, 0)})


		--属性名
		local nameStr =  getlocal("crazytank_tower_spoils_name_" .. selectData.buff)
		local nameLb = G_addLb(desBg, ccp( G_getPx(iconBg) + G_getW(iconBg) + 10, G_getH(desBg) * 0.5 + 22 ), nameStr, G_getLS(22, 18), {bold = true, fColor = ccc3(200, 200, 200), anchorCcp = ccp(0, 0.5)})
    
		--属性描述
		local valueStr = crazytankVoApi:formatAttributeValue(selectData.buff, selectData.buffvalue)
		local desStr = getlocal("crazytank_tower_spoils_desc_" .. selectData.buff) .. " <rayimg>" .. valueStr .. "<rayimg>"

        local desPos = ccp( G_getPx(nameLb), G_getH(desBg) * 0.5 - 22)
        local lb, rh = G_addRichLabel(desBg, desPos, desStr,
                            {anchorCcp = ccp(0, 1), ft = G_getLS(21, 18), fw =  G_getW(desBg) - desPos.x , 
                            color = {G_ColorWhite, G_ColorGreen, G_ColorGreen, G_ColorGreen},
                            kAlignment = kCCTextAlignmentLeft})
        lb:setPositionY(desPos.y + rh * 0.5 )

	end)
    changeSpoilsTv:setAnchorPoint(ccp(0, 0))
    changeSpoilsTv:setPosition(0, G_getPy(changeSpoilsBg) - G_getH(changeSpoilsBg))
    changeSpoilsTv:setMaxDisToBottomOrTop(0)
    changeSpoilsTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(changeSpoilsTv)

    --我的战利品背景
    local bgPy2 = G_getPy(changeSpoilsBg) - G_getH(changeSpoilsBg) - 10

    local mySpoilsBg = G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, bgPy2) , "crazytank_newUIBg1.png", CCRect(4,4,1,1),
	                                            CCSizeMake(526, 475), { opacity = 150, anchorCcp = ccp(0.5, 1)})
	G_addSp3(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, bgPy2 - 22 )  ,"crazytank_newtitlebg.png", { anchorCcp = ccp(0.5, 0.5)})
    G_addLb(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, bgPy2 - 22 ), getlocal("crazytank_tower_spoils"), 25, {bold = true, anchorCcp = Anchor.MiddleCenter})
    

    local btnPy = 80
    --替换
    local function onClickChange()
    	if not self.changeIdx then
            local tipStr = getlocal("crazytank_tower_change_tip")
            --飘字
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),tipStr, 28)	        	
	        return 
    	end

    	--去替换
        crazytankVoApi:sockRequest("tower.ckeckbuff", {id = selectData.index, slot = self.slotsList[self.changeIdx].index }, function ()
            local tipStr = getlocal("crazytank_tower_change_suc")
            --飘字
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),tipStr, 28)	        	

            eventDispatcher:dispatchEvent("crazytank.tower.select.close")
            eventDispatcher:dispatchEvent("crazytank.tower.chall.refresh")

            self:close()
        end)
    end
    local btnStrInfo = {}
    	  btnStrInfo[1] = getlocal("hero_honor_change")  
    	  btnStrInfo[3] = G_ColorBlack  
    G_createBotton(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, btnPy ), btnStrInfo, "crazytank_mount_get2.png", "crazytank_mount_get_down2.png", "crazytank_mount_get2.png", onClickChange, 1, -(self.layerNum - 1) * 20 - 4, 0, nil, ccp(0.5, 0.5))     
    
	--属性描述
	local desStr = getlocal("crazytank_tower_change_tip")
	G_addWrapLb2(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, btnPy + 60), desStr,  G_getLS(21, 18), G_getW(self.bgLayer),{ lbType = "center", anchorCcp = ccp(0.5, 0.5) })


	local mySpoilsSmallBg = G_addScale9Sp2(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, btnPy + 90), "crazytank_eq1.png", CCRect(10, 10, 1, 1),
 					CCSizeMake(464, 220), {  anchorCcp = ccp(0.5, 0)})
	mySpoilsSmallBg:setOpacity(0)

    self.rowNum = 4
	local mySpoilsCellNum = math.ceil(SizeOfTable(self.slotsList) / self.rowNum)   

    local myTvPy = btnPy + 60
    --待选择的战利品
	local mySpoilsTvSize = CCSizeMake(G_getW(mySpoilsSmallBg), G_getH(mySpoilsSmallBg) - 10 )
	local mySpoilsCellSize = CCSizeMake( mySpoilsTvSize.width, mySpoilsTvSize.height * 0.5 )
	local mySpoilsTv = G_createTableView(mySpoilsTvSize, mySpoilsCellNum, mySpoilsCellSize, function(cell, cSize, idx, cellCount) 
		
		local isize = 78
	    local itemSpace = 30
	    local firstPosX = G_getCenterSx(cSize.width, isize, self.rowNum, itemSpace)	

	    for index = 1, self.rowNum do
	    	local realIndex = idx * self.rowNum + index
	    	local px = firstPosX + (2 * index - 1) * isize / 2 + (index - 1) * itemSpace - isize / 2
	    	local headPos = ccp(px, cSize.height - 2 )

	        local spoils = self.slotsList[realIndex]
	        if spoils.unlock then 
	            if spoils.id then --有战利品
	            	local onClickIconFunc = function ( ... )
	            		if self.changeIdx and self.changeIdx == realIndex then
	            			return
	            		end
	            		self.changeIdx = realIndex
	            		self:removeBubble()

	                    local nodePos = mySpoilsSmallBg:convertToNodeSpace(cell:convertToWorldSpace(headPos)) 
	                    local bubPos = nil
	                    local rect = nil
	                    if self.rowNum == index then
	                        bubPos = ccp(nodePos.x - 125 , nodePos.y )
	                        rect = CCRect(13, 5, 1, 1)
	                    else
	                        bubPos = ccp(nodePos.x + 125 , nodePos.y )
	                        rect = CCRect(40, 5, 1, 1)
	                    end

	                    local bubbleBg = G_addScale9Sp2(mySpoilsSmallBg, bubPos , "crazytank_buff_info_bubble.png", rect,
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


	            		if self.mySpoilsTv then self.mySpoilsTv:reloadData() end
	            	end

	                local qPic = "crazytank_eq" .. spoils.ra .. ".png"
	                local qBg = G_addSp3(cell, headPos ,qPic, { callFun = onClickIconFunc ,
	                        layerNum = self.layerNum, clickWait = true, touchNum = 1, anchorCcp = ccp(0.5, 1)})
	                local spPic = "crazytank_tower_" .. spoils.buff .. ".png"
	                local iconSp = G_addSp3(qBg,  getCenterPoint(qBg), spPic, { anchorCcp = ccp(0.5, 0.5)})
	                iconSp:setScale(G_getW(qBg) / G_getW(iconSp))
	                --等级
	                G_addLb(qBg, ccp(G_getW(qBg) * 0.5,1), getlocal("fightLevel", {spoils.lv}), G_getLS(19, 19), {  anchorCcp = ccp(0.5, 0)})


		            if self.changeIdx and self.changeIdx == realIndex then --选中
		            	G_addScale9Sp2(qBg, ccp( G_getW(qBg) * 0.5, G_getH(qBg) * 0.5), "crazytank_tankselectbg.png", CCRect(28, 28, 1, 1),
		     					CCSizeMake(G_getW(qBg) + 2, G_getH(qBg) + 2), {  anchorCcp = ccp(0.5, 0.5)})
		            end
	            else
        			G_addScale9Sp2(cell, headPos, "crazytank_air_change_bg.png", CCRect(20, 20, 1, 1),
                     		CCSizeMake(78, 78), { anchorCcp = ccp(0.5, 1)})
	            end
	        else --点了解锁
        		local headBg =G_addScale9Sp2(cell, headPos, "crazytank_air_change_bg.png", CCRect(20, 20, 1, 1),
                     		CCSizeMake(78, 78), { anchorCcp = ccp(0.5, 1)})
	            G_addSp3(headBg,  getCenterPoint(headBg), "crazytank_mount_lock.png", { anchorCcp = ccp(0.5, 0.5)})
	        end
	    end	
	end)
    mySpoilsTv:setAnchorPoint(ccp(0, 0))
    mySpoilsTv:setPosition(0, 5  )
    mySpoilsTv:setMaxDisToBottomOrTop(0)
    mySpoilsTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    mySpoilsSmallBg:addChild(mySpoilsTv)
    self.mySpoilsTv = mySpoilsTv



    self.closeListener = function (event, data)
        self:close()
    end
    eventDispatcher:addEventListener("crazytank.tower.change.close", self.closeListener)     
end


function crazytankTowerChangeDialog:removeBubble()
    if self.bubbleBg then 
        self.bubbleBg:removeFromParentAndCleanup(true)
    end
    self.bubbleBg = nil
end

--我的战利品
function crazytankTowerChangeDialog:refreshMySpoils()

end

return crazytankTowerChangeDialog