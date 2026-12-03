--[[
	历练对决 挑战界面 详情
]]

acLldjJjcChallDetailPanel = commonDialog:new()

function acLldjJjcChallDetailPanel:new()
    local nc = {
    }
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acLldjJjcChallDetailPanel:initTableView(layerNum,size, data )
	self.size = size --大小
	self.layerNum = layerNum
	self.data = data --数据
    self.troopsInfo = self.data[7]
    self.troops = self.troopsInfo.troops
    self.plane = self.troopsInfo.plane
    self.equip = self.troopsInfo.equip
    self.ap = self.troopsInfo.ap
    self.aitroops = self.troopsInfo.aitroops
	self.hero = self.troopsInfo.hero
	self.pinfo = self.troopsInfo.pinfo
	self.buff = self.troopsInfo.buff --buff的id

	self.buffTb = {}
	if self.buff then
		if type(self.buff) == "table" then 
			for k, id in pairs(self.buff) do
				local item = {}
					  item.id = id
					  item.info = acLldjVoApi:getVo():getJdById(item.id)
				table.insert(self.buffTb, item)
			end
		elseif type(self.buff) == "number" then 
			local item = {}
			item.id = self.buff
			item.info = acLldjVoApi:getVo():getJdById(item.id)
			table.insert(self.buffTb, item)
		end
	end
	--标题
    local titleSp = G_addSp(self, ccp(self.size.width * 0.5, self.size.height - 3), "lldj_task_titleBg.png",{ anchorCcp=ccp(0.5, 1)})
    G_addLb(titleSp, getCenterPoint(titleSp),getlocal("world_war_help_title1"), G_getLS(23, 17),{ anchorCcp = ccp(0.5, 0.5)})
	self.startY = self.size.height - G_getH(titleSp)- 5
	self:showTroopsPage()

end

--显示部队
function acLldjJjcChallDetailPanel:showTroopsPage()
    local posY = self.startY
    local centerX = self.size.width * 0.5

	local page = basePanel:create( CCSizeMake(self.size.width, posY), ccp(0.5, 0))
	page:setPosition(centerX, 0 )
	self:addChild(page)
	local itemSize = CCSizeMake(300, 150)
	local idx = 1 --计数用的
	for i = 1, 3 do
		for j =1, 2 do
			local tankInfo = self.troops[idx]
			if tankInfo then 
				local posX = centerX - 3
				local anchorCcp = ccp(1, 1)
				if j == 2 then
					posX = centerX + 3
					anchorCcp = ccp(0, 1)
				end
	    		local itemSp = G_addScale9Sp(page, ccp(posX, posY), "equipBg_gray3.png", CCRect(30, 30, 2, 2), itemSize,{anchorCcp=anchorCcp} )
	    		--图标
				local iconSp = G_addSp(itemSp,ccp( 20, G_getH(itemSp) * 0.5 ),"Icon_BG.png", 
					{ anchorCcp = ccp(0, 0.5), layerNum = self.layerNum, callFun = function()
						if not G_checkClickEnable() then
							do return end
						else
							base.setWaitTime = G_getCurDeviceMillTime()
						end
						PlayEffect(audioCfg.mouseClick)


					end} )
				local tankId = tankInfo[1]
                local tankSp = tankVoApi:getTankIconSp(tankId, nil, nil, false)
                local scale = G_getW(iconSp) / G_getW(tankSp)
                tankSp:setScale(scale)
                tankSp:setPosition( getCenterPoint(iconSp))
                iconSp:addChild(tankSp, 1)

				--文字
				local tkId = tonumber(RemoveFirstChar(tankId))
				local nameStr = getlocal(tankCfg[tkId].name)
				local desX = G_getPx(iconSp) + G_getW(iconSp) + 10
				local desY = G_getPy(iconSp) + G_getH(iconSp) * 0.5 - 5
				local lbMaxWidth = G_getW(itemSp) - desX
	    		local lb1 =  G_addWrapLb(itemSp, ccp(desX, desY), nameStr, G_getLS(20, 16), lbMaxWidth, 
	            					{ lbType = "left", anchorCcp = ccp(0,1)} )
				--文字2
				local desStr = tankInfo[2]
				desY = desY - G_getH(lb1) - 4
				G_addWrapLb(itemSp, ccp(desX, desY), desStr, G_getLS(20, 16), lbMaxWidth, 
	            					{ lbType = "left", anchorCcp = ccp(0,1)} )
			end

			idx = idx + 1
		end
		posY = posY - itemSize.height - 3
	end

	return page
end

------------------------------------------------------------------------------------------------------------------------
--显示BUFF
function acLldjJjcChallDetailPanel:showBuffPage()
    local posY = self.startY
    local centerX = self.size.width * 0.5

	local page = basePanel:create( CCSizeMake(self.size.width, posY), ccp(0.5, 0))
	page:setPosition(centerX, 0 )
	self:addChild(page)
	local iconSize = 100
	local tableCellAtIndex = function(cell, cSize, idx, cellCount)
		local index = idx + 1
		local item = self.buffTb[index]
		local bg = G_addScale9Sp(cell, ccp(cSize.width * 0.5, cSize.height * 0.5), "rankKuang.png",CCRect(15, 15, 2, 2),
						CCSizeMake( cSize.width - 20, cSize.height - 10), {anchorCcp = ccp(0.5, 0.5)} )
		--图标
		if item.info then 
            local effId = buffKeyMatchCodeCfg[ item.info.id ]
            local buffCfgItem = buffEffectCfg[effId]
            local nameStr = getlocal(buffCfgItem.name)
            local valueStr = "+" .. G_getPropertyValueStr(item.info.id, item.info.value) 
            local desc = nameStr .. valueStr 
            local buffSp = G_addSp(bg, ccp( 40, G_getH(bg) * 0.5), buffCfgItem.icon, {anchorCcp = ccp(0,0.5), layerNum = self.layerNum, callFun = function()

            end } )
            buffSp:setScale( G_getW(buffSp)/iconSize )

		    local posX = G_getPx(buffSp) + G_getW(buffSp, true) + 20
		    local posY = G_getPy(buffSp)
            --等级
            local lvStr = getlocal("uper_level") .. item.id
            G_addLb(bg, ccp(posX, posY + 5), lvStr, 23, {anchorCcp = ccp(0, 0)})
            --描述
            G_addLb(bg, ccp(posX, posY - 5), desc, 23, {anchorCcp = ccp(0, 1)})			

		end
	end

    --创建列表
    local cellNum = #self.buffTb
    local tvWidth = self.size.width
    local tvHeight = posY - 10
    local tvSize = CCSizeMake(tvWidth, tvHeight)
    local cellSize = CCSizeMake(tvWidth, 170)
    local tv = G_createTableView(tvSize, cellNum, cellSize , tableCellAtIndex)
    tv:setAnchorPoint(ccp(0, 0))
    tv:setPosition(0, 5)
    tv:setMaxDisToBottomOrTop(0)
    tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    page:addChild(tv)

    if cellNum == 0 then --一个buff都没有加个提示
	    local buffStr = getlocal("lldj_chal_no_buff_tip" )
		G_addLb(page, ccp(centerX, posY * 0.5), buffStr, G_getLS(22,18), {anchorCcp = ccp(0.5, 0.5)})
    end

	return page
end
return acLldjJjcChallDetailPanel