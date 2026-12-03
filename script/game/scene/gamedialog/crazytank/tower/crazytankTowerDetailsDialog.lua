--[[
	塔-BOSS详情	
]]

local crazytankTowerDetailsDialog = class("crazytankTowerDetailsDialog", smallDialog:new())

function crazytankTowerDetailsDialog:dispose()
    eventDispatcher:removeEventListener("crazytank.tower.details.close", self.closeListener)
    self.closeListener = nil

    crazytankVoApi:removeShowedDialog(self)
	self = nil
end


function crazytankTowerDetailsDialog:ctor(layerNum)
	self.layerNum = layerNum
    crazytankVoApi:addShowedDialog(self)

    self.isTouch= true
    local size = CCSizeMake(400, 600)

    local dialogBg = G_CreateCrazytank_SmallDialog2(size, handler(self, self.close),  layerNum,{addBlackBg = true})
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    local normalChance = crazytankVoApi:getCfg().mountref1.chance
    local highChance = crazytankVoApi:getCfg().mountref2.chance


    local details = crazytankVoApi:getTowerBossDetails()
    local roleattr = nil --找到主角
    for _, value in pairs(details.attr) do
        if value.role == 1 then
            roleattr = value
            break
        end
    end

    local attTb = {} --统计显示属性
    for key, value in pairs(roleattr) do
        if key ~= "role" and value > 0 then
            attTb[key] = value
        end
    end

    local needShowAtt = {}
    for _, key in ipairs(crazytankVoApi.attributesKeySort) do
        if attTb[key] then
            local item = {}
                  item.key = key
                  item.value = attTb[key]
            table.insert(needShowAtt, item)
        end
    end
    local attNum = SizeOfTable(needShowAtt)

    --关卡奖励
    local rewardList = FormatItem(details.re, nil, true)

    --属性背景
    local attTvBg = G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5 , G_getH(self.bgLayer) - 50 ), "crazytank_tower_smallbg.png", CCRect(6, 6, 2, 2), 
    					CCSizeMake(size.width - 60, 300), {anchorCcp = ccp(0.5, 1)})
    --怪物属性
    local attTitleBg = G_addScale9Sp2(attTvBg, ccp( G_getW(attTvBg) * 0.5, G_getH(attTvBg)  ), "crazytank_tower_titlebg.png", CCRect(6, 6, 2, 2), 
                        CCSizeMake(340, 35), { anchorCcp = ccp(0.5, 1)})

    G_addSp3(attTitleBg, ccp(12, G_getH(attTitleBg) * 0.5 ), "crazytank_tower_title_white.png", {anchorCcp = ccp(0.5, 0.5)})
    G_addLb(attTitleBg, ccp( 20, G_getH(attTitleBg) * 0.5 ),  getlocal("crazytank_tower_details_boss")  , G_getLS(21, 18), { bold = true, anchorCcp = ccp(0, 0.5)})

	local attTvSize = CCSizeMake( G_getW(attTvBg), G_getPy(attTitleBg) - G_getH(attTitleBg) - 20 )  
	local attCellSize = CCSizeMake(attTvSize.width, 50)
	local attTv = G_createTableView(attTvSize, attNum, attCellSize, function(cell, cSize, idx, cellCount) 
			local attbg = G_addScale9Sp2(cell, ccp( cSize.width * 0.5,cSize.height * 0.5 ), "crazytank_newUIBg1.png", CCRect(5, 5, 1, 1), 
    					CCSizeMake( cSize.width - 30, cSize.height - 4 ), { opacity = 100,  anchorCcp = ccp(0.5, 0.5)})
            local index = idx + 1
            local attValue = needShowAtt[index].value
            local curKey = needShowAtt[index].key

            --属性值
            local attValueStr = crazytankVoApi:formatAttributeValue(curKey, attValue)
            local attValueLb = G_addLb(attbg, ccp( G_getW(attbg) - 20 , G_getH(attbg) * 0.5 ),  attValueStr  , G_getLS(20, 17), 
                                    { fColor = ccc3(200, 200, 200), bold = true, anchorCcp = ccp(1, 0.5)})

			--属性名字
			local attNameStr = getlocal("crazytank_property_" ..curKey, {""})
            G_addWrapLb2(attbg, ccp( 20, G_getH(attbg) * 0.5 ), attNameStr,  G_getLS(20, 17), G_getW(attbg) - 40 -  G_getW(attValueLb),
                    { fColor = ccc3(200, 200, 200), bold = true, lbType = "left", anchorCcp = ccp(0, 0.5) })


	end)
    attTv:setAnchorPoint(ccp(0, 0))
    attTv:setPosition(0, 10)
    attTv:setMaxDisToBottomOrTop(0)
    attTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    attTvBg:addChild(attTv)

    --奖励背景
    local rewardTvBg = G_addScale9Sp2(self.bgLayer, ccp( G_getPx(attTvBg), G_getPy(attTvBg) -  G_getH(attTvBg) - 15  ), "crazytank_tower_smallbg.png", CCRect(6, 6, 2, 2), 
                        CCSizeMake(size.width - 60, 200), { anchorCcp = ccp(0.5, 1)})
    --怪物属性
    local rewardTitleBg = G_addScale9Sp2(rewardTvBg, ccp( G_getW(rewardTvBg) * 0.5, G_getH(rewardTvBg)  ), "crazytank_tower_titlebg.png", CCRect(6, 6, 2, 2), 
                        CCSizeMake(340, 35), { anchorCcp = ccp(0.5, 1)})
    G_addSp3(rewardTitleBg, ccp(12, G_getH(rewardTitleBg) * 0.5 ), "crazytank_tower_title_white.png", {anchorCcp = ccp(0.5, 0.5)})
    
    --通关奖励
    G_addLb(rewardTitleBg, ccp( 20, G_getH(rewardTitleBg) * 0.5 ),  getlocal("crazytank_tower_details_reward")  , G_getLS(21, 18), { bold = true, anchorCcp = ccp(0, 0.5)})
    
	local rewardTvSize = CCSizeMake( G_getW(rewardTvBg), G_getPy(rewardTitleBg) - G_getH(rewardTitleBg))  
	local rewardNum = SizeOfTable(rewardList)

    local isize = 78
    local itemSpace = 10
    local rewardCellWidth = rewardNum * isize + (rewardNum - 1) * 10 + 50
    if rewardCellWidth < rewardTvSize.width then
        rewardCellWidth = rewardTvSize.width
    end

    local firstPosX = G_getCenterSx(rewardCellWidth, isize, rewardNum, itemSpace)
	local rewardCellSize = CCSizeMake(rewardCellWidth, rewardTvSize.height)
	local rewardTv = G_createTableView(rewardTvSize, 1, rewardCellSize, function(cell, cSize, idx, cellCount) 

            for index, reward in ipairs(rewardList) do
                local px = firstPosX + (2 * index - 1) * isize / 2 + (index - 1) * itemSpace - isize / 2
        
                local rewardBg = G_addSp3(cell, ccp(px, cSize.height * 0.5), "crazytank_eq1.png", {anchorCcp = ccp(0.5, 0.5)})
                local icon,iconScale
                icon,iconScale=G_getItemIcon(reward, isize ,true,self.layerNum,function() 
                    if self.rewardTv and self.rewardTv:getIsScrolled() then return end

                    return true--G_showNewPropInfo(self.layerNum + 1, true, true, nil, reward, nil, nil, nil, nil, true)
                end)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0.5, 0.5))
                icon:setPosition(getCenterPoint(rewardBg))

                local numLb=GetTTFLabel("x"..FormatNumber(reward.num),20)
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
	end, true)
    rewardTv:setAnchorPoint(ccp(0, 0))
    rewardTv:setPosition(0, 0)
    rewardTv:setMaxDisToBottomOrTop(0)
    rewardTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    rewardTvBg:addChild(rewardTv)
    self.rewardTv = rewardTv


    self.closeListener = function (event, data)
        self:close()
    end
    eventDispatcher:addEventListener("crazytank.tower.details.close", self.closeListener)     
end


return crazytankTowerDetailsDialog
