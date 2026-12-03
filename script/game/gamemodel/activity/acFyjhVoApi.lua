-- 活动 飞鹰计划
acFyjhVoApi={
	rankList = nil,
}

function acFyjhVoApi:getAcVo()
	return activityVoApi:getActivityVo("fyjh")
end

function acFyjhVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acFyjhVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acFyjhVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acFyjhVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acFyjhVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acFyjhVoApi:canReward()
	return self:checkRankCanReward()
end

function acFyjhVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acFyjhVoApi:getActiveDate()
	local vo=self:getAcVo()
	return vo.st,G_getWeeTs(vo.et-40000)
end

function acFyjhVoApi:getDisplayDate()
	local vo=self:getAcVo()
	return G_getWeeTs(vo.et-40000), vo.et
end

function acFyjhVoApi:checkIsDisplayStatus()
	local st, et = self:getDisplayDate()
	if base.serverTime >= st and base.serverTime < et then
		return true
	else
		return false
	end
end

function acFyjhVoApi:requestGet(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.fyjh then
			self:updateData(sData.data.fyjh)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:acFyjh_init(requestCallBack)
end

function acFyjhVoApi:requestRankList(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			self.rankList = sData.data.rlist or {}
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:acFyjh_rankList(requestCallBack)
end

function acFyjhVoApi:requestRankReward(callBack,rank)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.fyjh then
			self:updateData(sData.data.fyjh)
			if sData.data.fyjh.reward then
				FormatItem2(sData.data.fyjh.reward, true, true)
			end
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:acFyjh_rankReward(requestCallBack,rank)
end

function acFyjhVoApi:requestOpen(callBack,idx,gid,gids)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.fyjh then
			self:updateData(sData.data.fyjh)
            if callBack then
            	callBack()
            end
		else
			if callBack then
            	callBack(false)
            end
        end
    end
	socketHelper:acFyjh_open(requestCallBack,idx,gid,gids)
end

function acFyjhVoApi:requestEnter(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.fyjh then
			self:updateData(sData.data.fyjh)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:acFyjh_enter(requestCallBack)
end

function acFyjhVoApi:showDialog(layerNum)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acFyjhDialog"
		local td=acFyjhDialog:new()
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("activity_fyjh_title"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	self:requestGet(showDialog)
end

function acFyjhVoApi:showGameDialog(layerNum)

	if acFyjhVoApi:checkIsDisplayStatus() == true then
		G_showTipsDialog(getlocal("activity_kuangnuzhishi_endToReward"))
		do return end
	end
    
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acFyjhGameDialog"
		local td=acFyjhGameDialog:new()
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,self:getCurMapNameStr(),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end

	if self:checkCurMapIsPass() == true then
		self:requestEnter(showDialog)
	else
		showDialog()
	end
end

function acFyjhVoApi:showRwdDisplaySD(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFyjhRwdDisplaySD"
    local td=acFyjhRwdDisplaySD:new()
    local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_ryml_tab1"), width=540, height=760}
    td:init(params)
end

function acFyjhVoApi:showRankRwdSD(layerNum,parent,myRank)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFyjhRankRwdSD"
    local td=acFyjhRankRwdSD:new()
    local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_ryml_tab1"), width=540, height=760, myRank=myRank}
    td:init(params)
end

function acFyjhVoApi:showRankDialog(layerNum)
	local function rCallBack()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acFyjhRankDialog"
		local td=acFyjhRankDialog:new()
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("mainRank"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	acFyjhVoApi:requestRankList(rCallBack)
end

function acFyjhVoApi:showPassRwdSD(layerNum,parent,chapterId,mapId)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFyjhPassRwdSD"
    local td=acFyjhPassRwdSD:new()
    local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_fyjh_pass"), width=530, height=470, jpgBg=true, mapId=mapId, chapterId=chapterId}
    td:init(params)
end

function acFyjhVoApi:getRowNum()
	local num = self:getCfg("boxNum")
	return math.sqrt(num)
end

function acFyjhVoApi:xyToIndex(x,y)
	return (y - 1) * self:getRowNum() + x
end

function acFyjhVoApi:indexToXy(index)
	local x = (index - 1) % self:getRowNum() + 1
	local y = math.floor((index - 1) / self:getRowNum()) + 1
	return x, y
end

function acFyjhVoApi:getCostItem()
	local cfg = self:getCfg("drawProp")
	if cfg then
		return FormatItem(cfg,nil,true)[1]
	end
end

function acFyjhVoApi:getPropNum(key)
	local vo = self:getAcVo()
	return vo[key] or 0
end

function acFyjhVoApi:getMapData()
	local vo = self:getAcVo()
	return vo.map
end

-- 测试专用
function acFyjhVoApi:setCurMapId(id)
	local mapData = self:getMapData()
	if mapData then
		mapData[1] = id
	end
end

function acFyjhVoApi:getCurMapId()
	local mapData = self:getMapData()
	if mapData then
		return mapData[1]
	end
end

function acFyjhVoApi:getCurChapterId()
	local chapterId = 1
	local vo = self:getAcVo()
	if vo and vo.curChapter then
		chapterId = vo.curChapter
	end
	return chapterId
end

function acFyjhVoApi:getCurMapNameStr()
	return getlocal("ac_fyjh_mapName",{self:getCurChapterId()})
end

function acFyjhVoApi:getMapCfg(mapId)
	return self:getCfg("randList")[mapId]
end

-- 获取格子的真实值 -1：禁地  0：空地  >=10：宝贝
function acFyjhVoApi:getMapCellValue(x,y)
	local value = -1 -- 值
	local mapCfg = self:getMapCfg(self:getCurMapId())
	if mapCfg and mapCfg.map and mapCfg.map[y] and mapCfg.map[y][x] then
		value = mapCfg.map[y][x]
	end
	return value
end

-- 格子上是否有特殊道具 0=无 11=火箭(横) 12=火箭(竖) 21=炸弹
function acFyjhVoApi:checkMapSpecialProp(x,y)
	local bRet = 0
	local value = self:getMapCellValue(x,y)
	if value == -1 then
		return bRet
	end
	local mapData = self:getMapData()
	if mapData then
		-- 地块已经打开，则肯定没有特殊道具了
		if self:getMapCellStatus(x,y) <= 0 then
			return bRet
		end
		-- 判断是不是火箭
		if mapData[2] and mapData[2][2] and mapData[2][2][1] and next(mapData[2][2][1]) ~= nil then
			for k, v in pairs(mapData[2][2][1]) do
				if self:xyToIndex(x,y) == v then
					bRet = 10
					if mapData[2][2][2] and mapData[2][2][2][k] then
						bRet = bRet + mapData[2][2][2][k]
					end
					return bRet
				end
			end
		end
		-- 判断是不是地雷
		if mapData[2] and mapData[2][3] and next(mapData[2][3]) ~= nil then
			for k, v in pairs(mapData[2][3]) do
				if self:xyToIndex(x,y) == v then
					bRet = 21
					return bRet
				end
			end
		end
	end
	return bRet
end

-- 获取特殊道具的类型和方向
function acFyjhVoApi:getSpecialPropType(specialPropId)
	local sType = math.floor(specialPropId / 10)
	local direct = specialPropId % 10
	return sType, direct
end

-- 地图格子的状态 -1=禁地 0=已打开 1=普通地块 2=坚硬地块(需要挖两次) 3=坚硬地块(裂开，需要再挖一次)
function acFyjhVoApi:getMapCellStatus(x,y)
	local status = -1
	local mapCfg = self:getMapCfg(self:getCurMapId())
	if mapCfg then
		local value = self:getMapCellValue(x,y)
		if value >= 0 then -- 都是可挖的格子,判断状态
			status = 1 -- 默认是普通地块
			local mapData = self:getMapData()
			if mapData then
				-- 判断是否为坚硬地块
				if mapData[2] and mapData[2][1] and next(mapData[2][1]) ~= nil then
					for k, v in pairs(mapData[2][1]) do
						if self:xyToIndex(x,y) == v then
							status = 2 -- 此处为坚硬地块
						end
					end
				end
			end
			-- 此处被挖几次
			local openNum = self:getOpenNum(x, y)
			if status == 2 then
				if openNum >= 2 then
					status = 0
				elseif openNum == 1 then
					status = 3 -- 此处为坚硬地块(裂开)
				end
			else
				if openNum >= 1 then
					status = 0
				end
			end
		end
	end
	return status
end

function acFyjhVoApi:getGidList(mapId)
	local mapCfg = self:getMapCfg(mapId or self:getCurMapId())
	if mapCfg then
		return mapCfg.gId
	end
end

function acFyjhVoApi:getCurMapScore()
	local bRet = 0
	local vo = self:getAcVo()
	if vo and vo.curGidTb then
		for k, v in pairs(vo.curGidTb) do
			local gCfg = self:getGoldCfg(v)
			bRet = bRet + gCfg.point
		end
	end
	return bRet
end

function acFyjhVoApi:getMyRank()
	local bRet = nil
	local list = self:getRankList()
	if list then
		for k, v in pairs(list) do
			if G_checkIsSameNumber(v[1], base.curZoneID) and G_checkIsSameNumber(v[2], playerVoApi:getUid()) then
				bRet = k
			end
		end
	end
	return bRet
end

function acFyjhVoApi:getMyRankScore()
    local bRet = 0
	local vo = self:getAcVo()
	if vo and vo.myScore then
		bRet = vo.myScore
	end
    return bRet
end

function acFyjhVoApi:checkRankCanReward()
	local list = self:getRankList()
	local myRank = nil
	if list then
		for k, v in pairs(list) do
			if G_checkIsSameNumber(v[1], base.curZoneID) and G_checkIsSameNumber(v[2], playerVoApi:getUid()) then
				myRank = k
			end
		end
	end
	if myRank and self:checkCanRankReward() == true and self:checkIsDisplayStatus() == true then
		return true
	end
	return false
end

function acFyjhVoApi:getRankList(rank)
	if rank then
		if self.rankList and self.rankList[rank] then
			return self.rankList[rank]
		end
	else
		return self.rankList
	end
end

-- 找到一个可以挖掘的格子
function acFyjhVoApi:getOneCanOpenCell()
	local x, y = nil, nil
	local canOpenList = {}
	local num = self:getCfg("boxNum")
	for i = 1, num, 1 do
		local tmpX, tmpY = self:indexToXy(i)
		-- 可以挖的地块
		if self:getMapCellStatus(tmpX, tmpY) > 0 then
			table.insert(canOpenList, i)
		end
	end
	local maxIdx = #canOpenList
	if maxIdx > 0 then
		local idx = math.random(1, maxIdx)
		x, y = self:indexToXy(canOpenList[idx])
	end
	return x, y
end

function acFyjhVoApi:getGoldCfg(gId)
	return self:getCfg("goldList")[gId]
end

function acFyjhVoApi:getMapPassScore(mapId)
	local bRet = 0
	local gIdList = self:getGidList(mapId)
	if gIdList then
		for k, v in pairs(gIdList) do
			local cfg = self:getGoldCfg(v)
			bRet = bRet + cfg.point
		end
	end
	return bRet
end

function acFyjhVoApi:getMapPassRwd(mapId)
	local cfg = self:getCfg("levelList")
	if cfg then
		if mapId >= self:getCfg("loopLevel") then
			return cfg[self:getCfg("loopLevel")].r
		else
			return cfg[mapId].r
		end
	end
end

function acFyjhVoApi:checkIsPass(mapId)
	local bRet = false
	local chapterId = self:getCurChapterId()
	if chapterId > mapId then
		bRet = true
	end
	return bRet
end

function acFyjhVoApi:checkCanRankReward()
	local vo = self:getAcVo()
	if vo and vo.rankFlag == nil then
		return true
	end
	return false 
end

function acFyjhVoApi:getGidByValue(value)
	return math.floor(value / 10)
end

-- 判断是否可以一次敲碎
function acFyjhVoApi:checkCellCanOpenByOnce(x,y)
	local status = self:getMapCellStatus(x,y)
	if status == 1 or status == 3 then
		return true
	end
	return false
end

-- 获取此次挖掘所打开的所有格子
function acFyjhVoApi:openGetCellIdList(x,y)
	local list = {}
	-- print("openGetCellIdList === ",x,y,self:checkCellCanOpenByOnce(x,y))
	if self:checkCellCanOpenByOnce(x,y) == true then -- 可以敲碎
		-- 先判断
		local specialPropId = self:checkMapSpecialProp(x,y)
		-- print("specialPropId == ",specialPropId)
		-- 有特殊道具
		if specialPropId > 0 then
			local sType, direct = self:getSpecialPropType(specialPropId)
			-- print("sType == ",sType,"direct == ",direct)
			if sType == 1 then -- 火箭
				if direct == 1 then -- 横向
					for i = 1, self:getRowNum(), 1 do
						-- print("i,y === ",i,y,self:getMapCellStatus(i,y))
						-- 所有未敲碎的都可以敲碎
						if self:getMapCellStatus(i,y) > 0 then
							-- print("insert i,y == ",i,y,self:xyToIndex(i,y))
							table.insert(list, self:xyToIndex(i,y))
						end
					end
				elseif direct == 2 then -- 纵向
					for i = 1, self:getRowNum(), 1 do
						-- 所有未敲碎的都可以敲碎
						if self:getMapCellStatus(x,i) > 0 then
							table.insert(list, self:xyToIndex(x,i))
						end
					end
				end
			elseif sType == 2 then -- 炸弹
				for m = x-1, x+1, 1 do
					for n = y-1, y+1, 1 do
						if self:getMapCellStatus(m, n) > 0 then
							table.insert(list, self:xyToIndex(m,n))
						end
					end
				end
			end
		else
			table.insert(list, self:xyToIndex(x,y))
		end
	end
	return list
end

-- 检测此格子是否是宝贝
function acFyjhVoApi:checkValueIsGold(value)
	return value >= 10
end

function acFyjhVoApi:getOpenWithGids(x,y)
	local gidTb, gidCellTb = nil, nil
	-- 可以敲碎
	if self:checkCellCanOpenByOnce(x,y) == true then
		-- 获取此次挖掘所打开的所有格子
		local cellIdList = self:openGetCellIdList(x,y)
		-- print("cellIdList ===")
		-- G_dayin(cellIdList)
		-- 映射，方便下面判断
		local tmpIdTb = {}
		for k, v in pairs(cellIdList) do
			tmpIdTb[tostring(v)] = 1
		end
		-- print("tmpIdTb ===")
		-- G_dayin(tmpIdTb)
		for k, v in pairs(cellIdList) do
			local x1, y1 = self:indexToXy(v)
			local tmpValue = self:getMapCellValue(x1, y1)
			-- print("x1,y1 == ",x1,y1,tmpValue)
			if self:checkValueIsGold(tmpValue) == true then
				-- 宝贝id
				local gId = self:getGidByValue(tmpValue)
				-- print("gId == ",gId,self:checkGoldIsGet(gId))
				if self:checkGoldIsGet(gId) == false then
					local allList = self:getGoldAllCellIdList(gId)
					-- print("allList ===")
					-- G_dayin(allList)
					local canGet = true
					for kk, vv in pairs(allList) do
						local x2, y2 = self:indexToXy(vv)
						-- print("x2, y2 == ",x2, y2, self:getMapCellStatus(x2, y2),vv,tmpIdTb[tostring(vv)])
						-- 未打开并且这次也不会打开，则此宝贝此次无法获得
						if self:getMapCellStatus(x2, y2) ~= 0 and tmpIdTb[tostring(vv)] ~= 1 then
							canGet = false
							do break end
						end
						-- print("canGet == ",canGet)
					end
					-- 此次会获得
					if canGet == true then
						if gidTb == nil then
							gidTb = {}
						end
						local isExist = false
						for kk, vv in pairs(gidTb) do
							if vv == gId then
								isExist = true
								do break end
							end
						end
						if isExist == false then
							table.insert(gidTb, gId)
							if gidCellTb == nil then
								gidCellTb = {}
							end
							table.insert(gidCellTb, allList)
						end
					end
				end
			end
		end
	end
	return gidTb, gidCellTb
end

function acFyjhVoApi:getOpenNum(x,y)
	local bRet = 0
	local vo = self:getAcVo()
	if vo and vo.curOpenTb then
		for k, v in pairs(vo.curOpenTb) do
			if self:xyToIndex(x,y) == v then
				bRet = bRet + 1
				if bRet >= 2 then
					do return bRet end
				end
			end
		end
	end
	return bRet
end

-- 获取此地图内此宝贝的所有格子id
function acFyjhVoApi:getGoldAllCellIdList(gId)
	local list = {}
	for i = 1, self:getCfg("boxNum"), 1 do
		local tmpX, tmpY = self:indexToXy(i)
		local tmpValue = self:getMapCellValue(tmpX, tmpY)
		if self:getGidByValue(tmpValue) == gId then
			table.insert(list, i)
		end
	end
	return list
end

-- 检测此宝贝是否已经获得
function acFyjhVoApi:checkGoldIsGet(gId)
	local vo = self:getAcVo()
	if vo and vo.curGidTb then
		for k, v in pairs(vo.curGidTb) do
			if G_checkIsSameNumber(v, gId) == true then
				return true
			end
		end
	end
	return false
end

function acFyjhVoApi:checkCurMapIsPass()
	-- local curMapId = self:getCurMapId()
	-- local mapCfg = self:getMapCfg(curMapId)
	-- if mapCfg and mapCfg.gId then
	-- 	local isPass = true
	-- 	for k, v in pairs(mapCfg.gId) do
	-- 		if self:checkGoldIsGet(v) == false then
	-- 			isPass = false
	-- 		end
	-- 	end
	-- 	if isPass == true then
	-- 		return true
	-- 	end
	-- end
	local vo = self:getAcVo()
	if vo and vo.passFlag == 1 then
		return true
	end
	return false
end

function acFyjhVoApi:getCurMapOpenNum()
	local vo = self:getAcVo()
	if vo and vo.curOpenNum then
		return vo.curOpenNum
	end
	return 0
end

function acFyjhVoApi:switchTestMode()
	local key = "acFyjhTestMode"
	local value = G_getCache(key)
	if value and tonumber(value) == 1 then
		G_setCache(key,"0")
	else
		G_setCache(key,"1")
	end
end

function acFyjhVoApi:checkTestMode()
	if G_curPlatName() == "0" then
		local key = "acFyjhTestMode"
		local value = G_getCache(key)
		if value and tonumber(value) == 1 then
			return true
		end
	end
	return false
end

function acFyjhVoApi:checkShowAutoTips()
	local value = G_getCache("acFyjhAutoTips")
	if value and tonumber(value) then
		local lastTime = tonumber(value)
		if G_isToday(lastTime) == true then
			return false
		end
	end
	return true
end