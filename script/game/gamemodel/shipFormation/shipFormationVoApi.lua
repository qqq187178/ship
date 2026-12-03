shipFormationVoApi = {
	lightneed1 = {},
	lightneed2 = {},
	mstore = {},	-- 系统道具
	lights = {},	-- 历史已激活阵型点
	gemList = {},	-- 已经镶嵌的宝石列表
	gemByPlan = {},	-- 宝石对应的编制和方案
	buyplans = {},
	activplan = {},
	product = {},	--生产部署令
	gmerge = {},	--宝石拼合
	gift = {},		--直购礼包数据
	gemSpCfg = {},	--整合宝石碎片配置
	shipuse = 0,
	lineStart = {{{},{},{}},{{},{},{}},{{},{},{}},{{},{},{}}},
}

function shipFormationVoApi:clear()
	if self == nil then
		do return end
	end
end

function shipFormationVoApi:isOpen()
	return base.shipFormationSwitch == 1
end

function shipFormationVoApi:isCanEnter(isShowTips)
	if self:isOpen() == false then
		if isShowTips then
			G_showTipsDialog(getlocal("backstage180"))
		end
		return false
	end
	local openLv = self:getOpenLv()
	if playerVoApi:getPlayerLevel() < openLv then
		if isShowTips then
			G_showTipsDialog(getlocal("elite_challenge_unlock_level", {openLv}))
		end
		return false
	end
	return true
end

function shipFormationVoApi:isOpen2( )
	if not self:isOpen() then
		return false
	end

	local openLv = self:getOpenLv()
	return playerVoApi:getPlayerLevel() >= openLv
end

--获取基础战略开启等级
function shipFormationVoApi:getOpenLv()
	local cfg = self:getShipFormationCfg()
	return cfg.openLevel
end


--获取战略中心的配置
function shipFormationVoApi:getShipFormationCfg()
	if self.shipFormationCfg == nil then
		G_requireLua("config/gameconfig/shipFormationCfg")
		self.shipFormationCfg = shipFormationCfg
	end
	return self.shipFormationCfg
end

--主入口界面(舰队编制)
function shipFormationVoApi:showMainDialog(layerNum,isOpenBs)
	if self:isCanEnter(true) == true then
		shipFormationVoApi:requestInit(function()
			self:initLineStateArr()
			require "luascript/script/game/scene/gamedialog/shipFormation/shipFormationDialog"
			require "luascript/script/game/scene/gamedialog/shipFormation/shipFMPlanPointCfg"
			local td = shipFormationDialog:new(layerNum,isOpenBs)
		    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("sample_build_name_125"), true, layerNum)
		    sceneGame:addChild(dialog, layerNum)
		end)
	end
end

function shipFormationVoApi:initLineStateArr()
	self.lineStart = {}
	local tList = self:getCfg("tList")
	local size1 = SizeOfTable(tList)
	local size2 = self:getCfg("planNums")
	for i = 1,size1 do
		self.lineStart[i] = {}
		for j = 1,size2 do
			self.lineStart[i][j] = {}
		end
	end

	local gfList = self:getCfg("gfList")
	for key, value in pairs(gfList) do
		for k, v in pairs(value) do
			local data = G_clone(v)
			data.key = key
			self.gemSpCfg[k] =  data
		end
	end
end

-- 宝石碎片配置
function shipFormationVoApi:getGfCfg(propKey)
	local temp = self:getGemSPCfg(key)
	if temp and next(temp) then
		return temp
	end

	local cfg
	local gfList = self:getCfg("gfList")
	for key, value in pairs(gfList) do
		if value[propKey] then
			cfg = value[propKey]
			do break end
		end
	end

	return cfg
end

--编队列表
function shipFormationVoApi:getShipList()
	local temp = {}
	local tList = self:getCfg("tList")
	local size1 = SizeOfTable(tList)
	for i = 1,size1 do
		local activeId = self:getActivePlanId(i) 
		temp[i] = {
			name = getlocal("ship_formation_ship_name" ..i),
			pname = getlocal("ship_formation_plan_title" ..activeId)
		}
	end
	return temp
end

--方案界面
function shipFormationVoApi:showPlanMainDialog(layerNum)
	-- shipFormationVoApi:requestInit(function()
		-- self:initLineStateArr()
		self:initGemList()
		require "luascript/script/game/scene/gamedialog/shipFormation/shipFormationPlanDialog"
		local td = shipFormationPlanDialog:new(layerNum)
		local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("sample_build_name_125"), true, layerNum)
		sceneGame:addChild(dialog, layerNum)
	-- end)
end

--编辑方案界面
function shipFormationVoApi:showPlanEditDialog(layerNum,shipId,planId)
	require "luascript/script/game/scene/gamedialog/shipFormation/shipFormationPlanEditDialog"
	local td = shipFormationPlanEditDialog:new(layerNum,shipId,planId)
	local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ship_formation_ship_name" ..shipId), true, layerNum)
	sceneGame:addChild(dialog, layerNum)
end

--背包界面
function shipFormationVoApi:showFMBagDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/shipFormation/shipFormationBagDialog"
	local td = shipFormationBagDialog:new(layerNum)
	local tabTb = {getlocal("ship_formation_bag_tab1"),getlocal("ship_formation_bag_tab2"),getlocal("ship_formation_bag_tab3")}
	local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),tabTb, nil, nil, getlocal("sample_build_name_10"), true, layerNum)
	sceneGame:addChild(dialog, layerNum)
end

--生产部署令界面 shipFMProduceDialog
function shipFormationVoApi:showFMProduceDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/shipFormation/play/shipFMProduceDialog"   
	local td = shipFMProduceDialog:new(layerNum)
	local tabTb = {getlocal("sf_produce_tab1"),getlocal("sf_produce_tab2")}
	local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),tabTb, nil, nil, getlocal("ship_formation_pm_1"), true, layerNum)
	sceneGame:addChild(dialog, layerNum)
end

--直购界面
function shipFormationVoApi:showFMGiftSD(layerNum,callback)
	require "luascript/script/game/scene/gamedialog/shipFormation/play/shipFMGiftSD"
	local td = shipFMGiftSD:new()
    local initData = {
        layerNum = layerNum,
        titleStr ="",
        noTouch = false,
        dataTb = {
			callback = callback,
		}
    }
    td:init(initData)
end

--拼合宝石界面 shipFMMergeGemDialog
function shipFormationVoApi:showFMMergeGemDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/shipFormation/play/shipFMMergeGemDialog"
	local td = shipFMMergeGemDialog:new(layerNum)
	local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),nil, nil, nil, getlocal("ac_mining_btn_title2"), true, layerNum)
	sceneGame:addChild(dialog, layerNum)
end

--商店界面 
function shipFormationVoApi:showFMShopDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/shipFormation/play/shipFMShopDialog"
	local td = shipFMShopDialog:new(layerNum)
	local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),nil, nil, nil, getlocal("market"), true, layerNum)
	sceneGame:addChild(dialog, layerNum)
end

--玩法介绍界面
function shipFormationVoApi:showFMInfoDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/shipFormation/shipFormationInfoDialog"
	local td = shipFormationInfoDialog:new()
	local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),nil, nil, nil, getlocal("ship_formation_info_title"), true, layerNum)
	sceneGame:addChild(dialog, layerNum)
end

--道具列表
function shipFormationVoApi:showPropListNode(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/shipFormation/shipFormationPropNode"
	local td = shipFormationPropNode:new(layerNum)
	local dialog = td:init(layerNum,parent)
	return dialog
end


function shipFormationVoApi:initData(data)
	if data then
		local shipFormation = data.shipFormation
		if shipFormation then
			-- 编队激活的方案（默认跑p1）
			if shipFormation.activplan then
				self.activplan = shipFormation.activplan
			end
			-- 宝石
			if shipFormation.ginfo then
				self.ginfo = shipFormation.ginfo
			end

			-- 开启的方案（默认p1
			if shipFormation.buyplans then
				self.buyplans = shipFormation.buyplans
			end

			-- 系统道具
			if shipFormation.mstore then
				self.mstore = shipFormation.mstore
			end

			-- 历史已激活阵型点
			if shipFormation.lights then
				self.lights = shipFormation.lights
			end

			-- 额外加成统计的消耗道具
			if shipFormation.shipuse then
				self.shipuse = shipFormation.shipuse
			end

			-- 阵型
			if shipFormation.info then
				self.info = shipFormation.info
				self:initGemList()		--刷新已经装配宝石列表
			end

			
			if shipFormation.lightneed1 then		--已激活方案主战点激活的数量
				self.lightneed1 = shipFormation.lightneed1
			end

			if shipFormation.lightneed2 then		--已激活方案支援点激活的数量
				self.lightneed2 = shipFormation.lightneed2
			end

			--生产部署令
			if shipFormation.product then		
				self.product = shipFormation.product
			end

			--拼图数据
			if shipFormation.gmerge then		
				self.gmerge = shipFormation.gmerge
			end

			--商店数据
			if shipFormation.shop then		
				self.shop = shipFormation.shop
			end

			--商店数据
			if shipFormation.gift then		
				self.gift = shipFormation.gift
			end

			--商店刷新时间戳
			if shipFormation.lastSday then		
				self.lastSday = shipFormation.lastSday
			end

			--宝石刷新时间戳
			if shipFormation.lastMday then		
				self.lastMday = shipFormation.lastMday
			end

			--自动卸下的宝石-- 弹过一次面板之后就置空
			if shipFormation.gidTa then		
				self.gidTa = shipFormation.gidTa
			end
		end
	end
end

--请求初始化数据接口
function shipFormationVoApi:requestInit(callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then
        	if sData and sData.data then
        		self:initData(sData.data)
        		if type(callback) == "function" then
        			callback()
        		end
        	end
        end
	end
	socketHelper:shipFormation_get(socketCallback)
end

-- 检查开关
function shipFormationVoApi:checkSwitchOpen()
    return G_checkSwitchOpen("shipFormationSwitch")
end

-- 建筑可见等级限制
function shipFormationVoApi:getShowBuildLevel()
    local cfg = self:getShipFormationCfg()
	return cfg.showLv
end

function shipFormationVoApi:getCfg(key)
    local cfg = self:getShipFormationCfg()
    if cfg then
        if key then
            return cfg[key]
        else
            return cfg
        end
    end
    return nil
end

function shipFormationVoApi:getPointCfg(shipId,pointId)
	local tList = self:getCfg("tList")
	local tData = tList and tList[shipId] or {}
	local cfg = tData[pointId] or {}
	return cfg
end


--阵型点的状态
--shipId 编队id planId 方案id pointId 点位id
-- 0未解锁 1 已解锁未激活 2 已激活
function shipFormationVoApi:checkPointState(shipId,planId,pointId)
	local cfg = self:getPointCfg(shipId,pointId)
	local active , gemId= self:checkPointActive(shipId,planId,pointId)
	if active then
		local lines = cfg.lines
		if lines then
			for key, value in pairs(lines) do		--线的状态 1 暗 2 亮
				self.lineStart[shipId][planId][value] = 2
				local lcfg = self:getCfg("lineList")
				local lineArr = lcfg[shipId] 
				local lineCfg = lineArr and lineArr[value]
				if lineCfg and lineCfg.mutexTid then	--如果有互斥的线
					local active = self:checkPointActive(shipId,planId,lineCfg.mutexTid)
					if active then	
						self.lineStart[shipId][planId][value] = 1
					end
				end
			end
		end
		if cfg.mutexLine then --如果有互斥的线
			self.lineStart[shipId][planId][cfg.mutexLine] = 1
		end
		return 2,cfg,gemId
	end
	
	if cfg then
		--互斥阵型点	如果互斥点点亮了，则本点无法点亮
		if cfg.mutexTid then	
			local hcactive = self:checkPointActive(shipId,planId,cfg.mutexTid)
			if hcactive then
				return 0,cfg
			end
		end

		if cfg.preTid1 == nil then	--起点 默认解锁
			return 1,cfg
		elseif cfg.preTid1 then     --有前置点 
			local able = 1
			local able1 = 0
			for key, value in pairs(cfg.preTid1) do
				local active = self:checkPointActive(shipId,planId,value)
				if cfg.isEnd then	--如果是特殊点 前置点需全部点亮才能点亮
					if not active then
						able = 0
					end
				else
					if active then
						able1 = 1
					end
				end
			end
			if cfg.isEnd then
				return able,cfg
			else
				return able1,cfg
			end
		else
			print("配置不存在")
		end
	end
end

--线的状态 1 暗 2 亮
function shipFormationVoApi:checkLineState(shipId,planId,lineId)
	local shipData = self.lineStart and self.lineStart[shipId]
	local planData = shipData and shipData[planId]
	local state = planData and planData[lineId]
	if state and state > 1 then
		return 2
	else
		return 1
	end
end

--该点是否激活
function shipFormationVoApi:checkPointActive(shipId,planId,pointId)
	local fmData = self.info and self.info['l' .. shipId]
	if fmData then
		local pData = fmData['p' .. planId]
		if pData and pData[pointId] then
			if pData[pointId] and type(pData[pointId]) == "string" then
				return true,pData[pointId]
			else
				return true
			end
		end
	end
	return false
end


--方案列表
function shipFormationVoApi:getPlanList(shipId)
	local noLockNum= 99
    local nameList, idList = {}, {}
	local planNums = self:getCfg("planNums")
    local num = planNums or 3
    for k = 1, num, 1 do
		local id = 1
        local nameStr = getlocal("ship_formation_plan_title" .. k)
		local state = shipFormationVoApi:planIsUnlock(shipId,k)
		if not state then
			id = 99
			nameStr = getlocal("armyUniform_unlock", {getlocal("ship_formation_plan_title" .. k)})
			if k < noLockNum then
				noLockNum = k
			end
		end
        table.insert(nameList, nameStr)
        table.insert(idList, id)
    end
    return nameList, idList,noLockNum
end

--获得背景图的图案 不同连线图片不同
function shipFormationVoApi:getPlanBgPic(shipId,planId)
	local changeBgTid = self:getCfg("changeBgTid")[shipId]
	local img = "public/shipFormation/shipFormationBigPic/ship_fm_p_image" .. shipId .. "_1.png"
	if changeBgTid then
		for key, value in pairs(changeBgTid) do
			local active,cfg = self:checkPointState(shipId,planId,value)
			if active and active == 2 and cfg.changeBgPic then
				img = "public/shipFormation/shipFormationBigPic/ship_fm_p_image" .. shipId .."_" .. cfg.changeBgPic .. ".png"
			end
		end
	end
	return img
end

--激活阵型点
function shipFormationVoApi:optActivate(lid,planId,tid,callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then
        	if sData and sData.data then
        		self:initData(sData.data)
        		if type(callback) == "function" then
        			callback()
        		end
				--刷新道具数量
				eventDispatcher:dispatchEvent("shipFormation.ChangeGem",{type = "changeProp"})
        	end
        end
	end
	socketHelper:shipFormation_activate(lid,planId,tid,socketCallback)
end

--重置方案
function shipFormationVoApi:shipFormationReset(shipId,planId,callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then
        	if sData and sData.data then
        		self:initData(sData.data)
				self.lineStart[shipId][planId] = {}
        		if type(callback) == "function" then
        			callback()
        		end
				G_showTipsDialog(getlocal("alliance_successfulOperation"))
				eventDispatcher:dispatchEvent("shipFormation.ChangeGem",{type = "resetAll"})
        	end
        end
	end
	socketHelper:shipFormation_reset(shipId,planId,socketCallback)
end

--激活方案
function shipFormationVoApi:shipFormationActivPlan(shipId,planId,callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then
        	if sData and sData.data then
        		self:initData(sData.data)
        		if type(callback) == "function" then
        			callback()
        		end
        	end
        end
	end
	socketHelper:shipFormation_activplan(shipId,planId,socketCallback)
end

--方案是否已激活
function shipFormationVoApi:planIsActive(shipId,planId)
	local shipId = shipId or 999
	local planId = planId or 999
	local activplan = self.activplan
	local pid = activplan and activplan["l" .. shipId]
	local tpid = "p" .. planId
	local able = pid and pid == tpid
	return able
end

--获取当前激活方案的ID
function shipFormationVoApi:getActivePlanId(shipId)
	local activplan = self.activplan
	local pid = activplan and activplan["l" .. shipId]
	local number = string.match(pid, "^p(%d+)$")
	return tonumber(number)
end

--方案是否可以激活
function shipFormationVoApi:planCanActive(shipId)
	local able = false
	local max = self:getCfg("activateLimit")
	if self.lightneed1[shipId] >= max then
		able = true
	else
		able = false
	end
	return able,self.lightneed1[shipId],max
end

--方案是否已经解锁
function shipFormationVoApi:planIsUnlock(shipId,planId)
	local able = false
	local shipId = shipId or 999
	local buyplans = self.buyplans
	local pid = buyplans and buyplans["l" .. shipId]
	if pid then
		local value = "p" ..planId 
		if G_table_contains(pid,value) then
			able = true
		end
	end
	return able
end

--创建宝石icon
function shipFormationVoApi:createGemIcon(gdata,parent,pos,ptb)

	-- gid = 1   showGemDetailSD
	if not gdata then return end
	local ptb = ptb or {}
	local clickIcon = function()
		if ptb.noTouch then
			do return end
		end
		if ptb.callback then
			local callback = ptb.callback
			local show = callback()
			if show == false then
				do return end
			end
		end
		self:showGemDetailSD(ptb.layerNum + 1 or 1,gdata)
	end
	local cfg = self:getGemCfg(gdata[1])
	local bstr = G_iconBkg_new_tb[cfg.quality]
	local node = G_addNode(parent,pos,{childNum = 1,size = CCSizeMake(100, 100), anchorCcp = ptb.anchorCcp or ccp(0.5,0.5)})
	local bg = G_addSp(node,ccp(0,0),bstr,{anchorCcp=ccp(0,0)})
	local iimg = "shipFormation_" .. gdata[1] .. "_icon.png"

	local icon = G_addSp(bg,ccp(50,50),iimg,{layerNum = ptb.layerNum or 1,callFun = clickIcon,anchorCcp=ccp(0.5,0.5)})	
	local probg = AddProgramTimer(bg,ccp(83,11),101,102,nil,"ship_fm_dc2.png","ship_fm_dc1.png",103)
    local proSp = tolua.cast(bg:getChildByTag(101),"CCProgressTimer")
	local sp_zp = G_addSp(bg,ccp(0,G_getH(bg)),"ship_fm_azd.png",{anchorCcp=ccp(0,1)})	
	sp_zp:setVisible(shipFormationVoApi:getGemIsZp(gdata[5]))
	if ptb.scale then
		node:setScale(ptb.scale)
	end
	local syTime,max = 0,cfg.batteryTime
	
	if gdata[4] > 0 then  	--如果已经使用
		syTime = gdata[3] - (base.serverTime - gdata[4])
	else
		syTime = gdata[3]
    end
	
	local pre = syTime / max * 100
	if gdata[3] and gdata[3] == 0 and gdata[4] and gdata[4] == 0 then
		pre = 0
	end
	proSp:setPercentage(pre)
	return node,proSp
end

--创建宝石icon
function shipFormationVoApi:createGemDebrisIcon(gid,parent,pos,ptb)
	-- gid = 1   showGemDetailSD
	if not gid then return end
	local ptb = ptb or {}
	local clickIcon = function()
		if ptb.noTouch then
			do return end
		end
		if ptb.callback then
			local callback = ptb.callback
			local show = callback()
			if show == false then
				do return end
			end
		end
		self:showGemDebrisSD(ptb.layerNum + 1 or 1,gid)
	end
	local cfg = self:getGemSPCfg(gid)
	local bstr = G_iconBkg_new_tb[cfg.quality]

	local node = G_addNode(parent,pos,{childNum = 1,size = ptb.size or CCSizeMake(100, 100), anchorCcp = ptb.anchorCcp or ccp(0.5,0.5)})
	local bg = G_addSp(node,ccp(0,0),bstr,{anchorCcp=ccp(0,0)})
	local iimg = "shipFormation_" ..gid .. "_icon.png"
	local icon = G_addSp(bg,ccp(50,50),iimg,{layerNum = ptb.layerNum or 1,callFun = clickIcon,anchorCcp=ccp(0.5,0.5)})	
	if ptb.scale then
		node:setScale(ptb.scale)
	end
	local num = self:getPropNum(gid)
	local numLb = G_addLb(bg,ccp(97,2),"x" ..num,G_getLS(20,18),{anchorCcp = ccp(1,0)})
	return icon
end


function shipFormationVoApi:getPropNum(key)
	local num = 0
	if self.mstore[key] then
		num = self.mstore[key]
	end
	return num
end

--宝石是否装配
function shipFormationVoApi:getGemIsZp(gId)
	if G_table_contains(self.gemList,gId) then
		return true
	end
	return false
end

function shipFormationVoApi:getGemList(isFilter)
	local temp = {}
	local temp1 = {}
	for key, value in pairs(self.ginfo) do
		local tdata = G_clone(value)
		if G_table_contains(self.gemList,key) then
			tdata[6]= 1				--已装配	 
			if isFilter then		--过滤掉已经装配的
				tdata = nil
			end
		end
		local a,b,timeStr = self:getGemTime(value)
		if timeStr == "00:00:00" then ----过滤掉失效的
			if isFilter then		--过滤掉已经装配的
				tdata = nil
			end
		end
		if tdata then
			tdata[5]= key 
			table.insert(temp,tdata)
		end
	end
	--先排序 再5个一组 组装
	table.sort(temp, function(t1, t2)
		if t1[2] > t2[2] then
			return t1[2] > t2[2]
		elseif t1[2] == t2[2] then
			return t1[3] > t2[3]
		end
	end)

	local function sortFunc(data)
		local sub = 1
		local idx = 1
		for key, value in ipairs(data) do		--组装成5个一组
			if not temp1[sub] then
				temp1[sub] = {}
			end
			table.insert(temp1[sub],value)
			idx = idx + 1
			if idx > 5 then
				idx = 1
				sub = sub + 1
			end
		end
	end
	sortFunc(temp)
	return temp1
end

function shipFormationVoApi:getCurPlanGemList(shipId,planId,isFilter)
	local data = self.info["l" .. shipId] 
	if not data then return {} end
	
	local pkey = self.activplan["l" .. shipId]

	local ginfo = data and data[pkey]
	local ginfo1 = data and data["p" ..planId]

	local temp = {}
	local sub = 1
	local temp = {}
	local idx = 1
	for key, value in pairs(ginfo) do
		local tdata = {}
		if type(value) == "string" then
			tdata = self:getGemData(value)
			if G_table_contains(ginfo1,value) then
				tdata = nil
			end
			if tdata then
				local a,b,timeStr = self:getGemTime(tdata)
				if timeStr == "00:00:00" then ----过滤掉失效的
					if isFilter then		--过滤掉已经装配的
						tdata = nil
					end
				end
			end
			if tdata then
				if not temp[sub] then
					temp[sub] = {}
				end
				tdata[5] = value
				table.insert(temp[sub],tdata)
				idx = idx + 1
				if idx > 5 then
					idx = 1
					sub = sub + 1
				end
			end
		end
	end
	return temp
end


function shipFormationVoApi:getGemData(key)
	if self.ginfo[key] then
		return self.ginfo[key],key
	end
end

--所有已经镶嵌配的宝石列表
function shipFormationVoApi:initGemList()
	self.gemList = {}
	self.gemByPlan = {}
	for key, value in pairs(self.info) do
		for _k,_v in pairs(value) do
			for _k1,_v1 in pairs(_v) do
				if type(_v1) == "string" then
					self.gemList[_k1] = _v1
					local l = string.match(key, "%d+$")
					local p = string.match(_k, "%d+$")
					self.gemByPlan[_v1] = {l = tonumber(l),p = tonumber(p)} 
				end
			end
		end
	end
	local a
end

function shipFormationVoApi:isInlayGem(tid)
	if self.gemList[tid] then
		return self.gemList[tid]
	end
end

function shipFormationVoApi:getGemTime(gdata)
	local cfg = self:getGemCfg(gdata[1])
	local cur,max = 0,cfg.batteryTime

	local nowDay , timeTickStr
	if gdata[4] > 0 then  	--如果已经使用
        nowDay = gdata[3] - (base.serverTime - gdata[4])
        if nowDay < 0 then --如果已经过期
            timeTickStr = "00:00:00"
        else
            timeTickStr = GetTimeStrForFleetSlot(nowDay)
        end
    else                        --如果没有使用
        nowDay = gdata[3]
        timeTickStr = GetTimeStrForFleetSlot(nowDay)
    end
	if gdata[3] and gdata[3] == 0 and gdata[4] and gdata[4] == 0 then
		timeTickStr = "00:00:00"
	end
	local timeStr = getlocal("ship_formation_gem_time",{timeTickStr})
	return timeStr,nowDay,timeTickStr
end

--镶嵌/卸下宝石 卸下 gid不传
function shipFormationVoApi:shipFormationOperation(shipId,planId,pointId,gid,callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true then
		if sData and sData.data then
				self:initData(sData.data)
				--镶嵌成功
				-- G_showTipsDialog(getlocal("alliance_successfulOperation"))
				local isXq = gid and true or false
				eventDispatcher:dispatchEvent("shipFormation.ChangeGem",{isXq = isXq,type = "change",tid = pointId})
				if type(callback) == "function" then
        			callback()
        		end
			end
		else
			G_showTipsDialog(getlocal("backstage1989"))
		end
	end
	socketHelper:shipFormation_operation(shipId,planId,pointId,gid,socketCallback)
end

--转移宝石
function shipFormationVoApi:shipFormationReplace(shipId,planId,pointId1,pointId2,callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true then
		if sData and sData.data then
				self:initData(sData.data)
				--转移成功
				if type(callback) == "function" then
        			callback()
        		end
			end
		end
	end
	socketHelper:shipFormation_replace(shipId,planId,pointId1,pointId2,socketCallback)
end

--分解宝石
function shipFormationVoApi:shipFormationResolve(gid,callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true then
		if sData and sData.data then
				self:initData(sData.data)
				--转移成功
				if type(callback) == "function" then
        			callback()
        		end
				if sData.data and sData.data.reward then
                    FormatItem2(sData.data.reward,false,true)
                end
			end
		end
	end
	socketHelper:shipFormation_resolve(gid,socketCallback)
end

--生产部署令
function shipFormationVoApi:shipFormationPsroduce(gid,opt,callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true then
		if sData and sData.data then
				self:initData(sData.data)
				if type(callback) == "function" then
        			callback()
        		end
			end
		end
	end
	socketHelper:shipFormation_produce(gid,opt,socketCallback)
end

--拼合宝石
function shipFormationVoApi:shipFormationMerge(gfid,gmid,callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true then
		if sData and sData.data then
				self:initData(sData.data)
				--转移成功
				if type(callback) == "function" then
					if sData.data and sData.data.shipFormation and sData.data.shipFormation.mergegids then
        				callback(sData.data.shipFormation.mergegids)
					end
        		end
			end
		end
	end
	socketHelper:shipFormation_merge(gfid,gmid,socketCallback)
end

--刷新宝石碎片
function shipFormationVoApi:shipFormationRefreshgm(gmid,callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true then
		if sData and sData.data then
				self:initData(sData.data)
				--转移成功
				if type(callback) == "function" then
					callback()
        		end
			end
		end
	end
	socketHelper:shipFormation_refreshgm(gmid,socketCallback)
end

function shipFormationVoApi:getRtList(shipId)
	local rtList = self:getCfg("rtList")
	return rtList[shipId]
end

--推荐阵型
function shipFormationVoApi:shipFormationUseformation(shipId,planId,rtid,callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true then
		if sData and sData.data then
				self:initData(sData.data)
				--转移成功
				self.lineStart[shipId][planId] = {}
				if type(callback) == "function" then
        			callback()
        		end
				eventDispatcher:dispatchEvent("shipFormation.ChangeGem",{type = "resetAll"})
			end
		end
	end
	socketHelper:shipFormation_useformation(shipId,planId,rtid,socketCallback)
end

function shipFormationVoApi:getPropList()
	local isAdd = false
	local temp = {}
	local cfg = {shipFormation={{p1=1,index=1},{p2=1,index=2},{p3=1,index=3},{p4=1,index=4}}}
	local rd = FormatItem(cfg,nil,true)
	for key, value in pairs(rd) do
		value.num = self:getPropNum(value.key)
		if value.key == "p1" or value.key == "p2" then --部署令和编制令
			isAdd = true
		else
			isAdd = false
		end
		table.insert(temp,{value = value,isAdd = isAdd})
	end
	return temp
end

function shipFormationVoApi:getBagData(tab)
	local temp = {}

	local function sortFunc(data)
		local sub = 1
		local idx = 1
		for key, value in ipairs(data) do		--组装成5个一组
			if not temp[sub] then
				temp[sub] = {}
			end
			table.insert(temp[sub],value)
			idx = idx + 1
			if idx > 5 then
				idx = 1
				sub = sub + 1
			end
		end
	end

	if tab == 1 then	--材料
		local pList = self:getCfg("pList")
		local propData={shipFormation={}}
		for key, value in pairs(pList) do
			if value.tab == 1 then
				local num = self:getPropNum(key)
				if num > 0 then
					table.insert(propData.shipFormation,{[key] = num,index = value.index})
				end
			end
		end
		local data = FormatItem(propData,true,true)
		sortFunc(data)
		return temp
	elseif tab == 2 then  --宝石
		local list = shipFormationVoApi:getGemList()
		return list
	elseif tab == 3 then   --宝石碎片
		local t = {}
		for key, value in pairs(self.mstore) do
			if string.match(key, "^f") == "f" then
				table.insert(t,key)
			end
		end
		table.sort(t, function(t1, t2)
			local cfg1 = self:getGemSPCfg(t1)
			local cfg2 = self:getGemSPCfg(t2)
			return cfg1.quality > cfg2.quality
		end)
		sortFunc(t)
		-- for key, value in pairs(temp) do
		-- 	table.sort(value, function(t1, t2)
		-- 		local cfg1 = self:getGemSPCfg(t1)
		-- 		local cfg2 = self:getGemSPCfg(t2)
		-- 		return cfg1.quality > cfg2.quality
		-- 	end)
		-- end
		return temp
	end
	return {}
end


function shipFormationVoApi:showGemDetailSD(layerNum,gid)
    require "luascript/script/game/scene/gamedialog/shipFormation/shipFormationGemDetailSD"
    local td = shipFormationGemDetailSD:new()
    local initData = {
        layerNum = layerNum,
        titleStr = getlocal("shipFormation_"..gid[1].."_name"),
        gdata = gid,
        noTouch = true,
		needRefresh = true,
        dataTb = {}
    }
    td:init(initData)
end

function shipFormationVoApi:showGemDebrisSD(layerNum,gid)
    require "luascript/script/game/scene/gamedialog/shipFormation/shipFormationGemDebrisSD"
    local td = shipFormationGemDebrisSD:new()
    local initData = { --shipformation_f421_name
        layerNum = layerNum, 
        titleStr = getlocal("shipformation_"..gid.."_name"),
        gid = gid,
        noTouch = true,
		needRefresh = true,
        dataTb = {}
    }
    td:init(initData)
end

function shipFormationVoApi:showAttrBounSD(layerNum)
    require "luascript/script/game/scene/gamedialog/shipFormation/shipFormationAttrBonuSD"
    local td = shipFormationAttrBonuSD:new()
    local initData = {
        layerNum = layerNum,
        titleStr = getlocal("allianceDomain_main_add"),
        noTouch = true,
        dataTb = {}
    }
    td:init(initData)
end



function shipFormationVoApi:getCurAndMaxGemNum()
	local cur = SizeOfTable(self.ginfo)
	local gemStore = self:getCfg("gemStore")
	return cur,gemStore
end

-- type 1 激活效果 2 镶嵌宝石效果 rgRate 替换时候右侧的宝石效果
function shipFormationVoApi:getAttrDesc(shipId,planId,pointId,type,rgRate)
	local params = {}
	local color = ccc3(124, 128, 137)
	local cfg = self:getPointCfg(shipId,pointId)
	if not cfg then return  end
	local skillList = self:getCfg("skillList")
	if not skillList then return  end
	
	local isXq = false
	local rate = 100 --未镶嵌默认资质
	local skCfg,changeIndex
	if type == 1 then
		skCfg = skillList[cfg.baseSkill]
	elseif type == 2 then	
		if not cfg.inlaySkill then return "" ,color end
		skCfg = skillList[cfg.inlaySkill]
		local state,cfg,gemId = self:checkPointState(shipId,planId,pointId)
		if gemId then		--已经镶嵌
			isXq = true
			local gemData = shipFormationVoApi:getGemData(gemId)
			rate= gemData[2]	--真实资质
		end
		if rgRate then --替换时候右侧的宝石效果
			rate= rgRate
		end
		changeIndex = skCfg.changeIndex
	end

	if not skCfg then return  end

	local values = skCfg.values
	local valuesType = skCfg.valuesType
	for key, value in pairs(valuesType) do
		if value == 1 then 		--百分比型参数
			params[key] = values[key]	
		elseif value == 2 then   --数值型参数
			params[key] = values[key]
		elseif value == 3 then   --属性
			params[key] = getlocal("property_"..values[key])
		elseif value == 4 then   --战舰类型（1/2/4/8/0=战列舰/潜艇/护卫舰/航母/全体）
			params[key] = getlocal("ac_hllx_ship_name"..values[key])
		elseif value == 5 then   --技能id

		end
		if changeIndex and params[changeIndex] then
			params[changeIndex] = params[changeIndex] * rate / 100
			changeIndex = nil
		end
	end

	for key, value in pairs(valuesType) do --计算完然后添加百分号
		if value == 1 then 
			params[key] = params[key] * 100 .. "%%"
		end
	end

	local desc = getlocal("ship_formation_attr_des" .. skCfg.des,params)
	local isActive = shipFormationVoApi:checkPointActive(shipId,planId,pointId)
	if type == 2 and isXq then
		color = ccc3(102, 220, 107)
	end
	if type == 1 and isActive then
		color = ccc3(102, 220, 107)
	end
	-- if not isActive then
	-- 	color = ccc3(124, 128, 137)
	-- end
	return desc,color
end

--单独处理
function shipFormationVoApi:getSkillDesc(skillId)
	local params = {}
	local skillList = self:getCfg("skillList")
	if not skillList then return  end
	local skCfg = skillList[skillId]
	if not skCfg then return  end
	local values = skCfg.values
	local valuesType = skCfg.valuesType
	for key, value in pairs(valuesType) do
		if value == 1 then 		--百分比型参数
			params[key] = values[key]	
		elseif value == 2 then   --数值型参数
			params[key] = values[key]
		elseif value == 3 then   --属性
			params[key] = getlocal("property_"..values[key])
		elseif value == 4 then   --战舰类型（1/2/4/8/0=战列舰/潜艇/护卫舰/航母/全体）
			params[key] = getlocal("ac_hllx_ship_name"..values[key])
		elseif value == 5 then   --技能id

		end
	end

	for key, value in pairs(valuesType) do --计算完然后添加百分号
		if value == 1 then 
			params[key] = params[key] * 100 .. "%%"
		end
	end

	local desc = getlocal("ship_formation_attr_des" .. skCfg.des,params)
	return desc
end

-- 带兵量加成
function shipFormationVoApi:getTroopsAdd()
	local addNum = 0
	local buffList = self:getCfg("buffList")
	local skillList = self:getCfg("skillList")

	for key, value in pairs(buffList) do
		if value.need <= self.shipuse and skillList[value.sid] and skillList[value.sid].attrType == "add" then
			addNum = addNum + skillList[value.sid].attrValue
		end
	end
	if shipArcVoApi:checkSysOpen(false) then
		addNum = addNum + shipArcVoApi:getTroopsAdd()
	end
	return addNum
end

--type 1 主战点 2支援点
function shipFormationVoApi:getCurActivePointNum(shipId,planId,type)
	local size = 0
	local fmData = self.info and self.info['l' .. shipId]
	if fmData then
		local pData = fmData['p' .. planId]
		if pData then
			for key, value in pairs(pData) do
				local pcfg = self:getPointCfg(shipId,key)
				if pcfg.tType == type then	
					size = size + 1
				end
			end
		end
	end
	return size
end

function shipFormationVoApi:getCurPlanGemNum(shipId,planId)
	local size = 0
	local data = self.info["l" .. shipId] 
	if not data then return size end
	local ginfo = data and data["p" ..planId]
	if not ginfo then return size end
	for key, value in pairs(ginfo) do
		if type(value) == "string" then
			size = size + 1
		end
	end
	return size
end

function shipFormationVoApi:activePointIsFree(shipId,planId,type)
	local num = self:getCurActivePointNum(shipId,planId,type)
	--主战点
	if type == 1 then
		if num < self.lightneed1[shipId] then
			return true
		else
			return false
		end
	else
		--支援点
		if num < self.lightneed2[shipId] then
			return true
		else
			return false
		end
	end
end


-- 1未激活主战点 2未激活支援点 3宝石未镶嵌够 4可激活
function shipFormationVoApi:getPlanState(shipId,planId)
	local num1 = self:getCurActivePointNum(shipId,planId,1)
	local num2 = self:getCurActivePointNum(shipId,planId,2)
	--主战点
	if num1 < self.lightneed1[shipId] then
		return 1,num1,self.lightneed1[shipId]
	end

	--支援点
	if num2 < self.lightneed2[shipId] then
		return 2,num2,self.lightneed2[shipId]
	end

	
	local activeId = self:getActivePlanId(shipId) --激活方案的id
	--激活方案的宝石数量
	local gemNum1 = self:getCurPlanGemNum(shipId,activeId)
	--当前方案的宝石数量
	local gemNum2 = self:getCurPlanGemNum(shipId,planId)

	if gemNum2 < gemNum1 then
		return 3,gemNum2,gemNum1
	end

	return 4,0,0
end

--获得当前阵型历史激活的点的数量
function shipFormationVoApi:getLsMaxActivePoint(shipId)
	if self.lightneed1[shipId]  then
		return self.lightneed1[shipId]
	else
		return 0
	end
end


function shipFormationVoApi:isShowTjPlan(shipId)
	if self.lightneed1[shipId] > 0 or self.lightneed2[shipId] > 0 then
		return true
	else
		return false
	end
	-- return true
end

--获取宝石归属于那个编制
function shipFormationVoApi:getGemByPlanData(gid)
	if self.gemByPlan[gid] then
		return self.gemByPlan[gid]
	end
end

--获消耗奖励的列表
function shipFormationVoApi:getConsumeRewardList()
	local temp = {}
	local buffList = self:getCfg("buffList")
	local attrBuffProp = self:getCfg("attrBuffProp")
	local rd = FormatItem(attrBuffProp,nil,true)[1]
	for key, value in pairs(buffList) do
		local data = G_clone(rd)
		data.num = value.need
		local desc = shipFormationVoApi:getSkillDesc(value.sid)
		local color = ccc3(255, 255, 255)
		local state = 1
		if value.need <= self.shipuse then
			state = 2
			color = ccc3(102, 220, 107)
		end
		temp[key] = {sid = value.sid,rd = data,desc = desc,color = color,state = state }
	end
	return temp,self.shipuse
end

--获得舰队编制系统的属性加成
--dmg maxhp 这两个是百分比
function shipFormationVoApi:getShipFormationAttr(shipType)
	local temp = {}
	local addBack = function(attrType,attrValue)
		if attrType then
			if not temp[attrType] then
				temp[attrType] = attrValue
			else
				temp[attrType] = temp[attrType] + attrValue
			end
		end
	end
	for key, value in pairs(self.activplan) do
		local data = self.info[key]
		if data and data[value] then
			for k, v in pairs(data[value]) do
				local shipId = tonumber(string.match(key, "%d+$"))
				local cfg = self:getPointCfg(shipId,k)
				if cfg.baseSkill then	--激活的点
					local attrType,attrValue = self:getAttrByShipType(cfg.baseSkill,shipType)
					addBack(attrType,attrValue)
				end
				if type(v) == "string" then	--镶嵌了宝石
					if cfg.inlaySkill then	
						local attrType,attrValue = self:getAttrByShipType(cfg.inlaySkill,shipType)
						addBack(attrType,attrValue)
					end
				end
			end
		end
	end
	--额外加成
	local ewjcArr = self:getConsumeRewardList()
	for k, v in pairs(ewjcArr) do
		if v.state == 2 then
			local attrType,attrValue = self:getAttrByShipType(v.sid,shipType)
			addBack(attrType,attrValue)
		end
	end
	return temp
end

function shipFormationVoApi:getAttrByShipType(skillId,shipType)
	local skillList = self:getCfg("skillList")
	if not skillList then return  end
	local skCfg = skillList[skillId]
	if not skCfg then return  end
	if skCfg.isShow ~= 1 then
		return nil
	end
	local attrType = skCfg.attrType
	local type = skCfg.shipType
	local attrValue = skCfg.attrValue

	if type == tonumber(shipType) then
		return attrType,attrValue
	else
		return attrType,0
	end
end

-- 1开启准备 2暂停准备 3开启会议 4结束会议(领取部署令) 5会议中 6部署完成
function shipFormationVoApi:isShowProduceIcon()
	for i = 1,2 do
		local state = self:getProductState(i)
		if state == 2 then
			return true
		end	
	end
	return false
end

--type 3可以开始会议 4可以领取 1部署令 or 2编制令
function shipFormationVoApi:isShowProduceBuildIcon(type,gid)
	for i = 1,2 do
		local state = self:getProductState(i)
		if state == type then
			if type == 4 then
				if gid == i then
					return true
				end
			else
				return true
			end
		end	
	end
	return false
end

function shipFormationVoApi:getProductState(gid)
	local cfg,sData = {},{}
	local productList = self:getCfg("productList")
	local proCfg = productList[gid]
	local prodData= self.product["g" .. gid]
	if SizeOfTable(prodData) == 0 then
		cfg = proCfg[1]
		return 1,cfg
	end

	--部署完成
	if prodData[2] and prodData[2] > SizeOfTable(proCfg) then
		cfg = proCfg[SizeOfTable(proCfg)]
		return 6,cfg
	end

	cfg = proCfg[prodData[2]]

	--已经是开启准备状态 前端展示为暂停准备
	if prodData[1] and prodData[1] ~= 0 then
		--结束会议
		if prodData[4] and prodData[4] > 0  then
			if prodData[4] - base.serverTime <= 0 then
				return 4,cfg,prodData
			else
				return 5,cfg,prodData
			end
		end

		if prodData[3]  and SizeOfTable(prodData[3]) > 0 then
			local cur1=prodData[3].acPoint or 0
			local cur2=prodData[3].exp or 0
			local max1,max2 = cfg.acPoint,cfg.exp
			if cur1 >= max1 and cur2 >= max2 then
				return 3,cfg,prodData
			end
		end

		--已经是暂停准备状态 前端展示为开启准备
		if prodData[1] == 2 then
			return 1,cfg,prodData
		else
			return 2,cfg,prodData
		end
	end
	return 1,cfg,prodData
end

-- 1正在生产别的令牌 2达到生产最多可存储令牌数量上限
function shipFormationVoApi:checkProduct(gid)
	local id = gid == 1 and 2 or 1
	local prodData= self.product["g" .. id]	
	local state = self:getProductState(id)
	if state ~= 6 then
		if prodData and prodData[1] == 1 then
			return 1,getlocal("sf_produce_tips2",{getlocal("sf_produce_tab" ..id)})  
		end
	end
	
	local key = gid == 1 and "p1" or "p2"
	local proNum = self:getPropNum(key)
	local productLimit = self:getCfg("productLimit")
	if proNum >= productLimit then
		return 2,getlocal("backstage38029",{getlocal("sf_produce_tab" ..id)})
	end
end

function shipFormationVoApi:getProductBagAndLimitNum(gid)
	local cur = 0
	-- local prodData= self.product["g" .. gid]
	-- if prodData and prodData[2] then
	-- 	cur = prodData[2] - 1
	-- end
	local product = self:getCfg("maxP" .. gid)
	local rd = FormatItem(product,nil,true)[1]
	local max = self:getCfg("productLimit")
	local cur = self:getPropNum(rd.key)
	return cur,max
end

function shipFormationVoApi:getProductMaxProNum(gid)
	local cur = 0
	local prodData= self.product["g" .. gid]
	if prodData and prodData[2] then
		cur = prodData[2]
	end
	local product = self:getCfg("maxP" .. gid)
	local rd = FormatItem(product,nil,true)[1]
	return cur,rd.num
end

--令牌碎片
function shipFormationVoApi:getGemTabList()
	local temp = {}
	local gfList = self:getCfg("gfList")
	for key, value in pairs(gfList) do
		temp[key] = {}
		for k, v in pairs(value) do
			local data = G_clone(v)
			data.key = k
			if v.index == 1 then
				table.insert(temp[key],data)
			end
		end
	end
	for key, value in pairs(temp) do
		table.sort(value, function(t1, t2)
            if t1.quality < t2.quality then
                return t1.quality < t2.quality
            end
        end)
	end
	return temp
end

--获得宝石碎片的配置
function shipFormationVoApi:getGemSPCfg(gid)
	if self.gemSpCfg[gid] then
		return self.gemSpCfg[gid]
	else
		return {}
	end
	
end

--获得宝石碎片的配置
function shipFormationVoApi:getGemCfg(gid)
	local gList = self:getCfg("gList")
	if gList[gid] then
		return gList[gid]
	else
		return {}
	end
	
end
--随机的宝石碎片列表
function shipFormationVoApi:getGmergeList()
	local temp = {}
	local data = self.gmerge or {}
	for	key, value in pairs(data) do
		temp[key] = {cfg = self:getGemSPCfg(value[1]),data = value}
	end
	return temp
end

--刷新宝石的价格
function shipFormationVoApi:getRefreshGemDebrisCostNum(tag)
	local costNum = 5
   local mergeRefreshCost = self:getCfg("mergeRefreshCost")
   local data = self.gmerge[tag] 
   if data and data[3] then
		local fc = data[3] + 1
		local size = SizeOfTable(mergeRefreshCost)
		local max = fc > size and size or fc
		costNum = mergeRefreshCost[max]
   end
   return costNum
end

function shipFormationVoApi:getRefreshGemDebrisTime(type)
--    local type = type or "mergeRefresh"
--    local startTime = self:getCfg("startTime")
--    local mergeRefresh = self:getCfg(type)
--    local rtime = mergeRefresh * 3600
--    local num = math.floor((base.serverTime - startTime) / rtime)
--    local next_refresh_time = startTime + (num + 1) * rtime
--    local dtime = next_refresh_time - base.serverTime
   local dtime = 0
   if type == "shopRefresh" then
	 	dtime = self.lastSday - base.serverTime
   else
	 	dtime = self.lastMday - base.serverTime
   end
   return dtime 
end

function shipFormationVoApi:getShopCost()
	local cost={shipFormation={{p5=1,index=1}}}
	local rd = FormatItem(cost,nil,true)[1]
	local num = self:getPropNum(rd.key)
	rd.num = num
	return rd
end
function shipFormationVoApi:getShopSortData()
    local idx = 1
    local sub = 1
    local temp = {}

	local shopList = self:getCfg("shopList")
    for key, value in pairs(self.shop) do
		if shipArcVoApi:checkSysOpen(false) == false and shopList[key] and shopList[key].isright == 1 then -- 战舰档案的道具
		else
			local tempData = G_clone(value)
			tempData.sortIndex = key
			local rd = FormatItem(value.q,nil,true)
			if not temp[idx] then
				temp[idx] = {}
			end
			local cfg = shopList[key]
			tempData.rd = rd
			tempData.limit = cfg.limit 
			temp[idx][sub] = tempData
			sub = sub + 1
			if sub > 3 then
				sub = 1
				idx = idx + 1
			end
		end
	end
    return temp
end

function shipFormationVoApi:receiveGift(data)
	self.gift = data.shipFormationGift
end

function shipFormationVoApi:getGiftData()
	local temp = {}
	local giftList = self:getCfg("giftList")
	for	key, value in pairs(giftList) do
		local data = G_clone(value)
		data.ynum = self.gift[key][1]	--已经购买次数
		local state = self.gift[key][3]
		if self.gift[key][1] >= value.limit  and state ~= 1 then
			state = 2
		end
		data.state = state	--领取状态 1可领取 0已领取 2已买完
		data.gfId = key
		if key == "gf1" then
			temp[1] = data 
		else
			temp[2] = data
		end
	end
	return temp
end

function shipFormationVoApi:getGiftRedPoint()
	local data = self:getGiftData()
	for key, value in pairs(data) do
		if value.state == 1 then
			return true
		end
	end
	return false
end

function shipFormationVoApi:getGiftRMB(giftTb)
    local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil, true)
    local moneyNum = RMBTb[giftTb.rechargeCN].rmb
    local payCfg = G_getPayCfg("platCfgStoreCfg")

    if G_isZhCN() == false then
        moneyNum = G_getMoney_new(giftTb.rechargeGEM)
	end

	if kingBattleVoApi:getPlatId() == "ship_us" then
		moneyNum = G_getMoneyName(giftTb.rechargeNA)
    end
    local mType = payCfg.moneyType[GetMoneyName()]
    local costStr = getlocal("ac_dybjj_lb1", {moneyNum, mType})
    return costStr
end

--获得分解宝石得到的碎片数量
-- 分解可获得材料=配置数量+耐久剩余时间/电池单位时间unitTime*电池耐久对应分解系数dRate
function shipFormationVoApi:getGemFjNum(gdata)
	local sTime 
	if gdata == nil then return end
	local cfg = self:getGemCfg(gdata[1])
	if gdata[4] == 0 then --未使用
		sTime = gdata[3]
	else
		sTime = gdata[3] - (base.serverTime -  gdata[4])
	end
	local material = math.ceil(sTime / cfg.unitTime) * cfg.dRate
	local rd = FormatItem(cfg.decompose)[1]
	rd.num = rd.num + material
	return rd
end

--编制令生产是否开启 有任何一个阵型解锁过支援点就可以开启
function shipFormationVoApi:checkOpenBzTab()
	for k, v in pairs(self.lightneed1) do
		if v >= 12 then
			return true
		end
	end
	return false
end

--是否该阵型一个点都没有激活
function shipFormationVoApi:isOnePointActive(shipId)
	local able = false
	local fmData = self.info and self.info['l' .. shipId]
	if fmData then
		for k, v in pairs(fmData) do
			if SizeOfTable(v) > 0 then
				able = true
			end
		end
	else
		able = true
	end
	return able
end


function shipFormationVoApi:showBuffTipsSD(layerNum)
    require "luascript/script/game/scene/gamedialog/shipFormation/shipFormationBuffTipsSD"
    local td = shipFormationBuffTipsSD:new()
    local initData = {
        layerNum = layerNum,
        titleStr = getlocal("ship_formation_buff_tips"),
        noTouch = true,
    }
    td:init(initData)
end

function shipFormationVoApi:showGemTipsSD(layerNum)
    require "luascript/script/game/scene/gamedialog/shipFormation/shipFormationGemTipsSD"
    local td = shipFormationGemTipsSD:new()
    local initData = {
        layerNum = layerNum,
        titleStr = getlocal("ship_formation_buff_tips"),
        noTouch = true,
    }
    td:init(initData)
end

function shipFormationVoApi:showPopTips(layerNum,str)
	require "luascript/script/game/scene/gamedialog/shipFormation/play/shipFMTips"
	local td = shipFMTips:new()
	local initData = {
		layerNum = layerNum,
		titleStr ="",
		noTouch = false,
		dataTb = {
			tipsStr = str,
		}
	}
	td:init(initData)
end

function shipFormationVoApi:getProCfg(key)
	local pList = self:getCfg("pList")
	if pList[key] then
		return pList[key]
	end
end

function shipFormationVoApi:isShowGemTips()
	if self.gidTa and SizeOfTable(self.gidTa) > 0 then
		return true
	else
		return false
	end
end

--战力引导
function shipFormationVoApi:getShipFormationPercent(type)
	local percent, num,cur = 0,18,0
	local c1 = self.lightneed1[type] or 0
	local c2 = self.lightneed2[type] or 0
	cur = c1 + c2
	cur = cur > num and num or cur
	percent = cur / num
    if percent > 1 then
        percent = 1
    end
    return percent, num - cur 
end

function shipFormationVoApi:resetGidTa()
	self.gidTa = nil
end

function shipFormationVoApi:getGidTa()
	return self.gidTa
end

function shipFormationVoApi:getShipNum()
	local changeBgTid = self:getCfg("changeBgTid") or {}
	return SizeOfTable(changeBgTid)
end

function shipFormationVoApi:getReportShipPic(k,tid)
	local img = "ship_fm_report_1_11.png"
	local cfg = self:getPointCfg(k,tid)
	if cfg and cfg.changeBgPic then
		img =  "ship_fm_report_" .. k .. "_" .. cfg.changeBgPic .. ".png"
	end
	return img
end