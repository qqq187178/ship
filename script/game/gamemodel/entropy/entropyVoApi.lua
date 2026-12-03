-- 皮肤负熵系统
entropyVoApi={
	groupMap = {}
}

function entropyVoApi:clear()

end

-- 数据刷新
function entropyVoApi:initData(data)
	if data then
		if data.info then -- 等级信息
			self.info = data.info
		end

		if data.score then
			self.score = data.score
		end
	end
end

-- 配置
function entropyVoApi:getCfg(key)
	if key then
		return entropyCfg[key]
	else
		return entropyCfg
	end
end

-- 开启等级
function entropyVoApi:getOpenLv()
	return self:getCfg("levelLimit")
end

-- 开关
function entropyVoApi:checkSwitchOpen(showTips)
	local isOpen = G_checkSwitchOpen("entropySwitch")
	if showTips == true and isOpen == false then
		G_showTipsDialog(getlocal("backstage180"))
	end
	return isOpen
end

function entropyVoApi:checkSysOpen(showTips)
    local isOpen = true
	if playerVoApi:getPlayerLevel() < self:getOpenLv() then
        isOpen = false
		if showTips == true then
			G_showTipsDialog(getlocal("joinNeedLv",{self:getOpenLv()}))
		end
    end
	if self:checkSwitchOpen(showTips) == false then
		isOpen = false
	end
    return isOpen
end

-- 当前的负熵值
function entropyVoApi:getEntropyValue()
	return self.score or 0
end

-- 某个节点当前的等级
function entropyVoApi:getNodeLv(nodeIndex)
	local lv = 0
	if self.info and self.info[nodeIndex] then
		lv = self.info[nodeIndex]
	end
	return lv
end

-- 某个节点某一级的配置
function entropyVoApi:getLvCfg(shipType, nextLv)
	local allCfg = self:getCfg("attrList")
	local groupIndex = self:getUpgradeCostIndex(shipType)
	if allCfg[groupIndex] then
		if nextLv then
			return allCfg[groupIndex][nextLv]
		else
			return allCfg[groupIndex]
		end
	end
end

-- 属性加成
function entropyVoApi:getTotalAtt(shipType)
	local attTb = {}
	-- 全体生效的
	local cfgIdnex1 = entropyVoApi:getUpgradeCostIndex(0)
	local lv1 = self:getNodeLv(cfgIdnex1)
	if lv1 > 0 then
		local cfg1 = self:getLvCfg(0)
		for i = 1, lv1, 1 do
			if cfg1[i].attr then
				for k, v in pairs(cfg1[i].attr) do
					if attTb[k] then
						attTb[k] = attTb[k] + v
					else
						attTb[k] = v
					end
				end
			end
		end
	end
	-- 对应类型生效的
	local cfgIdnex2 = entropyVoApi:getUpgradeCostIndex(shipType)
	local lv2 = self:getNodeLv(cfgIdnex2)
	if lv2 > 0 then
		local cfg1 = self:getLvCfg(shipType)
		for i = 1, lv2, 1 do
			if cfg1[i].attr then
				for k, v in pairs(cfg1[i].attr) do
					if attTb[k] then
						attTb[k] = attTb[k] + v
					else
						attTb[k] = v
					end
				end
			end
		end
	end
    return attTb
end

-- 每个节点升级对应的配置分组
function entropyVoApi:getUpgradeCostIndex(shipType)
	if self.groupMap and self.groupMap["type"..shipType] then
		return self.groupMap["type"..shipType]
	end
	local costCfg = self:getCfg("attrList")
	for k, v in pairs(costCfg) do
		self.groupMap["type"..(v[1].shipType)] = k
	end
	return self.groupMap["type"..shipType]
end

-- 主界面
function entropyVoApi:showMainDialog(layerNum)
	if self:checkSysOpen(true) then
		G_closeAllCommonDialog()

		require "luascript/script/game/scene/gamedialog/entropy/entropyMainDialog"
		local td=entropyMainDialog:new()
		local tbArr={}
		local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("entropy_title"),true,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
end

-- 属性弹板
function entropyVoApi:showAttSD(layerNum, shipType)
	require "luascript/script/game/scene/gamedialog/entropy/entropyAttSD"
	local td = entropyAttSD:new()
	local titleStr = getlocal("entropy_lb_attTitle")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 536, height = 600, closeCallBack=callFunc, noTouch=true, shipType=shipType}
	td:init(params)
end

-- 刷新数据
function entropyVoApi:refreshData(callback)
	local function reqCallFunc(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
				callback()
			end
		end
	end
	socketHelper:entropy_get(reqCallFunc)
end
-- 升级
function entropyVoApi:upLv(callback, index, level)
	local function reqCallFunc(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
				callback()
			end
		end
	end
	socketHelper:entropy_upLv(reqCallFunc, index, level)
end