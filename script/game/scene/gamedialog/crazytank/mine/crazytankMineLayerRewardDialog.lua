--[[

]]

local crazytankMineLayerRewardDialog = class("crazytankMineLayerRewardDialog", smallDialog:new())

function crazytankMineLayerRewardDialog:dispose()
	G_rp("public/crazytank/crazytank_mount", 1)
    crazytankVoApi:removeShowedDialog(self)
end


function crazytankMineLayerRewardDialog:ctor(layerNum, rewardTb)
	G_ap("public/crazytank/crazytank_mount", 1, true)
    crazytankVoApi:addShowedDialog(self)
    self.layerNum = layerNum

    self.iconSize = 80
    self.colNum = 5

	self.rewardList = {}
	for _, value in ipairs(rewardTb) do
		for __, item in ipairs(value.reward) do
			table.insert(self.rewardList, item)
		end
	end
	local cellNum = math.ceil( SizeOfTable(self.rewardList) / self.colNum)

    local size = CCSizeMake(546,500)
    local titleStr = getlocal("award")    
    local titleCfg = { titleStr }

    self.bgLayer = G_CreateCrazytank_SmallDialog1(size, titleCfg, handler(self, self.close) , self.layerNum)
    self.dialogLayer=CCLayer:create()
    self.bgSize= size
    self:show()

    local function touchLuaSpr() end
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



	local cellSize = CCSizeMake(size.width, 100 )
	local tvHeight = size.height - 70 - 150
	local tvSize = CCSizeMake(size.width, tvHeight)
	self.tv = G_createTableView(tvSize,  cellNum, cellSize, handler(self, self.tableCellAtIndex))
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 150)
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.bgLayer:addChild(self.tv)


    local function onClick()
    	crazytankMineVoApi:draw(function(reward)
    		FormatItem2(reward, nil, true)
    		self:close()
    		eventDispatcher:dispatchEvent("crazy.mine.layer")
    	end)

    end
    local btn2 = G_createBotton(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5 , 70 ), nil, "crazytank_mount_get2.png", "crazytank_mount_get_down2.png", "crazytank_mount_get2.png", onClick, 1, -(self.layerNum - 1) * 20 - 3, 0, nil, ccp(0.5, 0.5))     
    G_addLb(btn2, ccp(G_getW(btn2)/2, G_getH(btn2) / 2 ), getlocal("daily_scene_get"), G_getLS(25,20),  {fColor = ccc3(0,0,0), anchorCcp = ccp(0.5, 0.5)})
    
end


function crazytankMineLayerRewardDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
	local cellW, cellH = cSize.width, cSize.height
	local baseIndex = idx * self.colNum

	local itemSpace = 15
	local firstPosX = G_getCenterSx(cSize.width, self.iconSize, self.colNum, itemSpace)


    --每行三个
    for i = 1, self.colNum do
        local index = baseIndex + i
        local value = self.rewardList[index]
        if value then
        	local pos = ccp(firstPosX + (2 * i - 1) * self.iconSize / 2 + (i - 1) * itemSpace - self.iconSize / 2, cellH / 2)

		    local icon,iconScale = G_getItemIcon(value, self.iconSize ,true,self.layerNum,function() 
				return true--G_showNewPropInfo(self.layerNum + 1, true, true, nil, value, nil, nil, nil, nil, true)
		    end)
		    icon:setTouchPriority(-(self.layerNum-1)*20-2)
		    icon:setAnchorPoint(ccp(0.5, 0.5))
		    icon:setPosition(pos)

		    local numLb=GetTTFLabel("x"..FormatNumber(value.num),20)
		    numLb:setAnchorPoint(ccp(1,0))
		    numLb:setPosition( G_getW(icon) - 6, 6)
		    cell:addChild(icon, 1)

		    icon:addChild(numLb,4)
		    numLb:setScale(1/iconScale)

		    local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
		    numBg:setAnchorPoint(ccp(1,0))
		    numBg:setContentSize(CCSizeMake(numLb:getContentSize().width*numLb:getScale()+5,numLb:getContentSize().height*numLb:getScale()-3))
		    numBg:setPosition(ccp(icon:getContentSize().width-5,5))
		    numBg:setOpacity(150)
		    icon:addChild(numBg,3)	
        end
    end
end

return crazytankMineLayerRewardDialog