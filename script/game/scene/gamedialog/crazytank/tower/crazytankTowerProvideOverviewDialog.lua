--[[
	塔养成 总览
]]

local crazytankTowerProvideOverviewDialog = class("crazytankTowerProvideOverviewDialog", smallDialog:new())

function crazytankTowerProvideOverviewDialog:dispose()
	G_rp("public/crazytank/crazytank_mount", 1)
	G_rp("public/crazytank/crazytank_tower", 1)

    crazytankVoApi:removeShowedDialog(self)
	self = nil
end


function crazytankTowerProvideOverviewDialog:ctor(layerNum, isPreview, previewVo)
	G_ap("public/crazytank/crazytank_mount", 1, true)
	G_ap("public/crazytank/crazytank_tower", 1, true)

	self.layerNum = layerNum
    crazytankVoApi:addShowedDialog(self)

    self.isTouch= true
    local size = CCSizeMake(400, 630)
    local dialogBg, closeBtn, closeMenu = G_CreateCrazytank_SmallDialog2(size, handler(self, self.close), self.layerNum ,{addBlackBg = true})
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


    --图标
    local quality = crazytankVoApi:getTowerProvideQuality(previewVo)
    local iconBg = G_addSp3(self.bgLayer, ccp(35, G_getH(self.bgLayer) - 50 )  , "crazytank_eq" .. quality .. ".png", {  anchorCcp = ccp(0, 1)})
    local iconSp = G_addSp3(iconBg, getCenterPoint(iconBg), "crazytank_tower_provide.png", {  anchorCcp = ccp(0.5, 0.5)})
    iconSp:setScale(G_getW(iconBg) / G_getW(iconSp))

    local function formatAttributeValue(ek, ev)
        if ek == "spd" then
            return ev
        else
            if ev == 0 then
                return "0%"
            end
            return string.format("%.2f%%", ev * 100)
        end
    end

    --系统名字
    local lbPx = G_getPx(iconBg) + G_getW(iconBg) + 20
    G_addWrapLb2(self.bgLayer, ccp( lbPx, G_getPy(iconBg) - G_getH(iconBg) * 0.5 + 20 ), getlocal("crazytank_provide_title"),  G_getLS(22, 18), size.width - lbPx ,{anchorCcp = ccp(0, 0.5) })
		
    --总等级
    local totalLv = crazytankVoApi:getTowerProvideTotalLv(previewVo)
    local lvStr = getlocal("fightLevel", {totalLv})
    G_addWrapLb2(self.bgLayer, ccp( lbPx, G_getPy(iconBg) - G_getH(iconBg) * 0.5 - 20 ), lvStr,  G_getLS(22, 18), size.width - lbPx ,{anchorCcp = ccp(0, 0.5) })


    --属性背景
    local attTvBg = G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5 , G_getH(self.bgLayer) - 150 ), "crazytank_dialog_kuang.png", CCRect(60, 60, 2, 2), 
    					CCSizeMake(size.width - 60, 345), { opacity = 160, anchorCcp = ccp(0.5, 1)})
    
    --作战属性
    local fightTitleBg = G_addSp3(attTvBg, ccp(G_getW(attTvBg) * 0.5, G_getH(attTvBg) - 10 ), "crazytank_tower_center_titlebg.png", {anchorCcp = ccp(0.5, 1)})
    G_addLb(fightTitleBg, ccp( 20, G_getH(fightTitleBg) * 0.5 ),  getlocal("crazytank_provide_sys_fight")  , G_getLS(21, 18), { anchorCcp = ccp(0, 0.5)})

	local fightBg = G_addScale9Sp2(attTvBg, ccp( G_getW(attTvBg) * 0.5, G_getPy(fightTitleBg) - G_getH(fightTitleBg) - 10 ), "comBlackMask.png", CCRect(5, 5, 1, 1), 
				CCSizeMake( G_getW(attTvBg) - 30, 46 ), { opacity = 50,  anchorCcp = ccp(0.5, 1)})
    local fightTb = crazytankVoApi:getTowerProvideCurrentFightAtt(previewVo)
    if fightTb and next(fightTb) then
		--属性名字
		local attNameStr = getlocal("crazytank_property_" ..fightTb.attrKey, {" "})
		G_addLb(fightBg, ccp( 20, G_getH(fightBg) * 0.5 ),  attNameStr  , G_getLS(20, 17), 
				{ fColor = ccc3(200, 200, 200), bold = true, anchorCcp = ccp(0, 0.5)})

		--属性值
		local attValueStr = formatAttributeValue(fightTb.attrKey, fightTb.value)
		G_addLb(fightBg, ccp( G_getW(fightBg) - 20 , G_getH(fightBg) * 0.5 ),  attValueStr  , G_getLS(20, 17), 
				{ fColor = ccc3(200, 200, 200), bold = true, anchorCcp = ccp(1, 0.5)})

    end


    local sysatt = crazytankVoApi:getTowerProvideSys(previewVo)
    local needShowAtt = {}
    for _, info in ipairs(sysatt) do
    	if info.isOpen then
    		table.insert(needShowAtt, info)
    	end
    end

    local attNum = SizeOfTable(needShowAtt)

    --养成属性
    local attTitleBg = G_addSp3(attTvBg, ccp(G_getW(attTvBg) * 0.5, G_getPy(fightBg) - G_getH(fightBg) - 10  ), "crazytank_tower_center_titlebg.png", {anchorCcp = ccp(0.5, 1)})
    G_addLb(attTitleBg, ccp( 20, G_getH(attTitleBg) * 0.5 ),  getlocal("crazytank_provide_sys_att")  , G_getLS(21, 18), { anchorCcp = ccp(0, 0.5)})

	local attTvSize = CCSizeMake( G_getW(attTvBg), G_getPy(attTitleBg) - G_getH(attTitleBg) - 20 )  
	local attCellSize = CCSizeMake(attTvSize.width, 50)
	local attTv = G_createTableView(attTvSize, attNum, attCellSize, function(cell, cSize, idx, cellCount) 
			local attbg = G_addScale9Sp2(cell, ccp( cSize.width * 0.5,cSize.height * 0.5 ), "comBlackMask.png", CCRect(5, 5, 1, 1), 
    					CCSizeMake( cSize.width - 30, cSize.height - 4 ), { opacity = 50,  anchorCcp = ccp(0.5, 0.5)})
            local index = idx + 1
            local attValue = needShowAtt[index].value
            local curKey = needShowAtt[index].key
			--属性名字
			local attNameStr = getlocal("crazytank_property_" ..curKey, {" "})
			G_addLb(attbg, ccp( 20, G_getH(attbg) * 0.5 ),  attNameStr  , G_getLS(20, 17), 
					{ fColor = ccc3(200, 200, 200), bold = true, anchorCcp = ccp(0, 0.5)})

			--属性值
			local attValueStr = formatAttributeValue(curKey, attValue)
			G_addLb(attbg, ccp( G_getW(attbg) - 20 , G_getH(attbg) * 0.5 ),  attValueStr  , G_getLS(20, 17), 
					{ fColor = ccc3(200, 200, 200), bold = true, anchorCcp = ccp(1, 0.5)})

	end)
    attTv:setAnchorPoint(ccp(0, 0))
    attTv:setPosition(0, 10)
    attTv:setMaxDisToBottomOrTop(0)
    attTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    attTvBg:addChild(attTv)


    --进入
    local btnScale = 1
    if isPreview then
        local btn = G_createBotton(self.bgLayer, ccp( size.width * 0.5, 60 ), nil, "crazytank_mount_get2.png", "crazytank_mount_get_down2.png", "crazytank_mount_get2.png", function (...)
            self:close()
        end, btnScale, -(self.layerNum - 1) * 20 - 3, 0, nil, ccp(0.5, 0))  

        G_addLb(btn, ccp(G_getW(btn) * 0.5, G_getH(btn) * 0.5 ), getlocal("confirm"), G_getLS(25,21),  { fColor = ccc3(0,0,0),anchorCcp = ccp(0.5, 0.5)})
    else
        local btn = G_createBotton(self.bgLayer, ccp( size.width * 0.5, 60 ), nil, "crazytank_mount_get2.png", "crazytank_mount_get_down2.png", "crazytank_mount_get2.png", function (...)
            crazytankVoApi:openTowerProvideMainDialog(self.layerNum + 1)
            self:close()
        end, btnScale, -(self.layerNum - 1) * 20 - 3, 0, nil, ccp(0.5, 0))  

        G_addLb(btn, ccp(G_getW(btn) * 0.5, G_getH(btn) * 0.5 ), getlocal("allianceWar_enter"), G_getLS(25,21),  { fColor = ccc3(0,0,0),anchorCcp = ccp(0.5, 0.5)})

    end
end


return crazytankTowerProvideOverviewDialog
