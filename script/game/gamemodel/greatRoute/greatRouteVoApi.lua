require "luascript/script/config/gameconfig/greatRouteCfg"

-- 伟大航线
greatRouteVoApi=
{	
	troopType = 43, -- 部队type
	initFlag = false, -- 数据初始化标记
	initTime = 0, -- 初始化时间戳
	st = 0, -- 活动开始时间 ,base.serverTime+6*86400
	et = 0, -- 活动结束时间
	matchId = 0, -- 赛场id
	serverList = nil, -- 参赛服务器列表
	serverNum = 0,
	crossServerIp = "", -- 跨服机器ip地址

	signUpFlag = 0, -- 军团是不已经报名
	allianceScore = 0, -- 军团积分
	allianceRank = 1001, -- 军团排名
	rankList = nil, -- 排行榜数据
	troopFlag = false, -- 是否已经设置部队

	myScore = 0, -- 我的积分
	myFeats = 0, -- 我的贡献
	actionPoint = 0, -- 行动点数
	acPointBuyNum = 0, -- 行动点购买次数
	lastAcPointTime = 0, -- 最近一次行动点数恢复时间
	invaderList = {}, -- 入侵者列表
	invaderTroopList = {}, -- 入侵者剩余部队列表
	rebelList = {}, -- 叛军列表
	shopBuyNum = {}, -- 商店已经购买次数
	landList = {}, -- 所有海岛数据
	invaderNextTime = 0, -- 下次入侵时间
	exploredTb = nil, -- 已经探索过的海岛
	bossData = {}, -- 存储所有要塞boss的数据

	aRankingList = nil, -- 军团排行数据
	uRankingList = nil, -- 个人排行数据
	mRankingList = nil, -- 军团内成员排行数据
	oceanRecordList = nil, -- 航海记录
	battleLogDetailList = {}, -- 战斗报告详细数据
	battleLogList = nil, -- 战报
}

function greatRouteVoApi:clear()
	self.initFlag = false -- 数据初始化标记
	self.initTime = 0 -- 初始化时间戳
	self.st = 0 -- 活动开始时间 ,base.serverTime+6*86400
	self.et = 0 -- 活动结束时间
	self.matchId = 0 -- 赛场id
	self.serverList = nil -- 参赛服务器列表
	self.serverNum = 0
	self.crossServerIp = "" -- 跨服机器ip地址

	self.signUpFlag = 0 -- 军团是不已经报名
	self.allianceScore = 0 -- 军团积分
	self.allianceRank = 1001 -- 军团排名
	self.rankList = nil -- 排行榜数据
	self.troopFlag = false -- 是否已经设置部队

	self.myScore = 0 -- 我的积分
	self.myFeats = 0 -- 我的贡献
	self.actionPoint = 0 -- 行动点数
	self.acPointBuyNum = 0 -- 行动点购买次数
	self.lastAcPointTime = 0 -- 最近一次行动点数恢复时间
	self.invaderList = {} -- 入侵者列表
	self.invaderTroopList = {} -- 入侵者剩余部队列表
	self.rebelList = {} -- 叛军列表
	self.shopBuyNum = {} -- 商店已经购买次数
	self.landList = {} -- 所有海岛数据
	self.invaderNextTime = 0 -- 下次入侵时间
	self.exploredTb = nil -- 已经探索过的海岛
	self.bossData = {} -- 存储所有要塞boss的数据

	self.aRankingList = nil -- 军团排行数据
	self.uRankingList = nil -- 个人排行数据
	self.mRankingList = nil -- 军团内成员排行数据
	self.oceanRecordList = nil -- 航海记录
	self.battleLogDetailList = {} -- 战斗报告详细数据
	self.battleLogList = nil -- 战报
end

-- 同步数据
function greatRouteVoApi:formatData(data)

	self.initFlag = true
	self.initTime = base.serverTime

	if data then

		if data.crossIp then
			self.crossServerIp = data.crossIp
		end

		if data.bid then
			self.matchId = data.bid
		end

		if data.servers then
			self.serverList = data.servers
		end

		if data.ugreatroute then -- 个人数据

			local pData = data.ugreatroute

			if pData.actionpoint then
				self.actionPoint = tonumber(pData.actionpoint)
			end

			if pData.shop then
				self.shopBuyNum = pData.shop
			end

			if pData.day_buycnt then
				self.acPointBuyNum = tonumber(pData.day_buycnt)
			end

			if pData.explored then
				self.exploredTb = pData.explored
			end

			if pData.feat then
				self.myFeats = pData.feat
			end

			if pData.ap_at then
				self.lastAcPointTime = tonumber(pData.ap_at)
			end

			if pData.score then
				self.myScore = tonumber(pData.score)
			end

			if pData.troopInfo then -- 自己设置的部队
				local troopInfo = pData.troopInfo
				local troopType = 43
				if troopInfo.troops then
					tankVoApi:setGreatRouteTempTanks(troopInfo.troops)
					for k,v in pairs(troopInfo.troops) do
						if v[1] and v[2] then
							self.troopFlag = true -- 设置过部队了
							tankVoApi:setTanksByType(troopType,k,tonumber(RemoveFirstChar(v[1])),v[2])
						else
							tankVoApi:deleteTanksTbByType(troopType,k)
						end
					end
				end
				if troopInfo.hero then
					heroVoApi:setGreatRouteHeroList(troopInfo.hero)
				end
				if troopInfo.equip~=0 then
					superEquipVoApi:setBattleEquip(troopType,troopInfo.equip)
			        superEquipVoApi:setTmpEquip(troopInfo.equip,troopType)
				end
				if troopInfo.plane~=0 then
					planeVoApi:setBattleEquip(troopType,troopInfo.plane)
				end
				if troopInfo.sequipSkill then
					redEquipVoApi:setBattleEquipSkill(troopType,troopInfo.sequipSkill)
				end

				if troopInfo.aitroops then
					AITroopsFleetVoApi:setAITroopsByType(troopType,troopInfo.aitroops)
				end
				GF_setTroops(troopType,troopInfo)
			end
		end

		if data.agreatroute then -- 军团数据

			local aData = data.agreatroute

			-- 报名状态
			if aData.apply then
				self.signUpFlag = tonumber(aData.apply)
			end

			-- 军团积分
			if aData.score then
				self.allianceScore = tonumber(aData.score)
			end

			-- 下次入侵时间
			if aData.invade_at then
				self.invaderNextTime = aData.invade_at
			end 

			-- npc叛军
			if aData.rebel then
				for k,v in pairs(aData.rebel) do
					self:formatRebelList(k,v)
				end
			end
		end

		if data.map then -- 地图数据初始化
			self:pushRefreshMap(data)
		end
	end
end

function greatRouteVoApi:getPermitLevel()
	local permitLevel = oceanExpeditionCfg.levelLimit or 40
	return permitLevel
end

function greatRouteVoApi:checkOpen()
	local st,et = self:getTime()
	if base.serverTime>=st and base.serverTime<=et then
		return true
	else
		return false
	end
end

-- 设置起始结束时间
function greatRouteVoApi:setTime(st,et)
	self.st = st
	self.et = et
	local bRet = 0
	if base.serverTime>=self.st and base.serverTime<=self.et then
		bRet = 1
	end
	return bRet
end

-- 获取起始结束时间
function greatRouteVoApi:getTime()
    return self.st,self.et
end

-- 此次参赛服务器列表
function greatRouteVoApi:getServerList()
	return self.serverList or {}
end

-- 获取参赛服务器数量
function greatRouteVoApi:getServerNum()
	return self.serverNum
end

-- 获取当前状态
function greatRouteVoApi:getStatus()

	local startTime,endTime = self:getTime()

	-- 未开放
	if base.serverTime<startTime or base.serverTime>endTime then
		return -1,0
	end

	-- 报名结束
	local time1 = startTime + greatRouteCfg.main.timeSection[1]*86400
	-- 比赛结束
	local time2 = time1 + greatRouteCfg.main.timeSection[2]*86400 - greatRouteCfg.main.accountTime*60
	-- 比赛统计结束
	local time3 = time2 + greatRouteCfg.main.accountTime*60
	-- 领奖结束
	local time4 = time3 + greatRouteCfg.main.timeSection[3]*86400

	if base.serverTime>=startTime and base.serverTime<time1 then
		return 0,time1-base.serverTime  -- 报名期
	elseif base.serverTime>=time1 and base.serverTime<time2 then
		return 1,time2-base.serverTime  -- 比赛期
	elseif base.serverTime>=time2 and base.serverTime<time3 then
		return 2,time3-base.serverTime  -- 结算期
	elseif base.serverTime>=time3 and base.serverTime<time4 then
		return 3,time4-base.serverTime  -- 领奖期
	else 
		return -1,0
	end
end

-- 军团是否已经报名 
function greatRouteVoApi:checkSignUp()
	if self.signUpFlag==1 then
		return true
	else
		return false
	end
end

-- 已经设置部队
function greatRouteVoApi:flagSetTroops()
	self.troopFlag = true
end

-- 是否已经设置部队
function greatRouteVoApi:checkSetTroops()
	return self.troopFlag
end

-- 获取所有服排行数据
function greatRouteVoApi:getServerRankList()
	return self.rankList
end

-- 获取商品已购买数量
function greatRouteVoApi:getShopBuyNum(id)
	return self.shopBuyNum[id] or 0
end

-- 获取自己的贡献
function greatRouteVoApi:getMyFeats()
	return self.myFeats
end

-- 设置自己的积分
function greatRouteVoApi:setMyPoint(point)
	self.myScore = point
end

-- 获取自己的积分
function greatRouteVoApi:getMyPoint()
	return self.myScore
end

-- 获取军团的积分
function greatRouteVoApi:getAlliancePoint()
	return self.allianceScore
end

-- 获取战场id
function greatRouteVoApi:getBid()
	return self.matchId
end

-- 我的军团名次
function greatRouteVoApi:getMyAllianceRank()
	return self.allianceRank
end

-- 帮助文字
function greatRouteVoApi:getHelpContentList(showType)
	local list = {}
	local colorList = {}
	local temNum = 20
	local headStr = "greatRoute_help"
	for titleIndex=1,temNum do
		local title=getlocal(headStr.."_title_"..titleIndex)
		if string.find(title,headStr)==nil then
			local tb = {}
			tb.title=title
			for subtitleIndex=1,temNum do
				local function addContent()
					local subtitle = getlocal(headStr.."_subtitle_"..titleIndex.."_"..subtitleIndex)
					if string.find(subtitle,headStr)==nil then
						tb["subtitle"..subtitleIndex]=subtitle
						-- print("---dmj-----su:".."subtitle"..subtitleIndex.."---titleIndex:"..titleIndex)
						for contentIndex=1,temNum do
							local content=getlocal(headStr.."_content_"..titleIndex.."_"..subtitleIndex.."_"..contentIndex)
							-- if showType==1 and titleIndex==1 and subtitleIndex==2 and contentIndex==1 then
							-- 	content = getlocal(headStr.."_content_"..titleIndex.."_"..subtitleIndex.."_"..contentIndex,{oceanExpeditionCfg.marLimit})
							-- else
							-- 	content = getlocal(headStr.."_content_"..titleIndex.."_"..subtitleIndex.."_"..contentIndex)
							-- end
							if string.find(content,headStr)==nil then
								-- print("---dmj-----su:".."titleIndex"..titleIndex.."---subtitleIndex:"..subtitleIndex.."---contentIndex"..contentIndex)
								tb["content"..subtitleIndex.."_"..contentIndex]=content
							end
						end
					end
				end
				addContent()
			end
			table.insert(list,tb)
		end
	end
	return list,colorList
end

-- 获取排行榜数据
function greatRouteVoApi:getRankList(rType)
	if rType==1 then
		return self.aRankingList or {}
	elseif rType==2 then
		return self.uRankingList or {}
	else
		return self.mRankingList or {}
	end
end

-- 获取我的战报
function greatRouteVoApi:getBattleLog()
	return self.battleLogList
end

-- 获取航海记录
function greatRouteVoApi:getOceanRecord()
	return self.oceanRecordList
end

function greatRouteVoApi:getBossHp(level)
    return math.floor(12500000000*2^(level-19)-15000000000)
end

function greatRouteVoApi:checkExplored(landId)
	if self.exploredTb then
		for k,v in pairs(self.exploredTb) do
			if tostring(v)==tostring(landId) then
				return true
			end
		end
	end
	return false
end

-- 获取海岛配置
function greatRouteVoApi:getIslandCfg(landId)
	return greatRouteCfg.map[landId]
end

-- 获取当前海岛的探索次数
function greatRouteVoApi:getIslandExploreTimes(landId)
	local landCfg = self:getIslandCfg(landId)
	local landVo = self:getIslandVo(landId)
	if landCfg.type==2 then
		return landVo.leftNum 
	elseif landCfg.type==6 then
		if landVo.leftNum>landCfg.completeNeed*2 then
			return landCfg.completeNeed
		else
			return landCfg.completeNeed-landVo.leftNum
		end
	else
		return landCfg.completeNeed-landVo.leftNum
	end
end

-- 设置海岛数据
function greatRouteVoApi:setIslandVo(landId,data)
	self.landList[landId] = data
end

-- 获取海岛数据
function greatRouteVoApi:getIslandVo(landId)
	return self.landList[landId]
end

-- 获取当前海岛状态
function greatRouteVoApi:getIslandStatus(landId)
	local status = 0
	local landVo = self:getIslandVo(landId)
	if landVo and landVo.status then
		status = landVo.status
	end
	return status
end

-- 获取当前剩余行动点数
function greatRouteVoApi:getActionPoint()
	-- 自然增长的行动点数
	local point = 0
	if self:getLastActionPointTime()>0 then
		point = math.floor((base.serverTime-self:getLastActionPointTime())/greatRouteCfg.main.pointRegain)
		-- 不能超过自然上限
		if point>(greatRouteCfg.main.initialPoint - self.actionPoint) then -- 行动点数自然恢复有上限上限
			point = greatRouteCfg.main.initialPoint - self.actionPoint
		end
		if point<0 then
			point = 0
		end
	end
	return self.actionPoint+point
end

-- 添加行动点数
-- function greatRouteVoApi:addActionPoint(point)
-- 	self.actionPoint = self.actionPoint + point
-- end

-- 后端最近一次刷新行动点数的时间戳
function greatRouteVoApi:getLastActionPointTime()
	return self.lastAcPointTime or 0
end

-- 获取购买行动点数的花费
function greatRouteVoApi:getAcPointBuyCost()
	if greatRouteCfg.main.buyPrice[self.acPointBuyNum+1] then
		return greatRouteCfg.main.buyPrice[self.acPointBuyNum+1]
	else
		return greatRouteCfg.main.buyPrice[#(greatRouteCfg.main.buyPrice)]
	end
end

-- 获取下次入侵的倒计时
function greatRouteVoApi:getAcPointLeftTime()
	local time = math.floor((base.serverTime-self:getLastActionPointTime())/greatRouteCfg.main.pointRegain)
	time = time + 1
	time = self:getLastActionPointTime() + time*greatRouteCfg.main.pointRegain - base.serverTime
	return time
end

-- 海岛是否可能有敌人
function greatRouteVoApi:checkHasEnemy(landType)
	if landType==2 or landType==6 then
		return true
	else
		return false
	end
end

-- 格式化入侵者列表
function greatRouteVoApi:formatInvaderList(landId,list)
	self.invaderList[landId] = {}
	for k,v in pairs(list) do
		local vo = {}
		vo.serverId = v[1]
		vo.nickName = v[4]
		vo.power = v[3]
		vo.uid = v[2]
		vo.allianceName = v[5]
		vo.pic = v[6]
		vo.bic = v[7]
		vo.aic = v[8]
		table.insert(self.invaderList[landId],vo)
	end
end

-- 添加叛军或者入侵者部队信息
function greatRouteVoApi:addInvaderTroops(uid,troop)
	if troop==nil then
		do return end
	end
	for k,v in pairs(troop.troops) do
		if troop.troops[k] and troop.troops[k][1] then
			troop.troops[k][1] = tonumber(RemoveFirstChar(troop.troops[k][1]))
		end
	end
	self.invaderTroopList[tostring(uid)] = troop
end

-- 获取叛军或者入侵者部队信息
function greatRouteVoApi:getInvaderTroops(uid)
	return self.invaderTroopList[tostring(uid)]
end

-- 格式化叛军列表
function greatRouteVoApi:formatRebelList(landId,list)
	self.rebelList[landId] = {}
	for k,v in pairs(list) do
		local vo = {}
		vo.level = v[1]
		vo.nickName = rebelVoApi:getRebelName(vo.level,v[3])
		vo.troops = self:getRebelTroops(vo.level,v[2],v[3])
		table.insert(self.rebelList[landId],vo)
	end
end

function greatRouteVoApi:getRebelTroops(level,idx1,idx2)
	local troopTb = rebelCfg.troops.tank[idx1][idx2]
	local troops = {}
	for k,v in pairs(troopTb[2]) do
		troops[k] = {tonumber(RemoveFirstChar(v)),rebelCfg.troops.nums[level][k]}
	end
	return {troops=troops}
end

-- 获取港口npc敌军
function greatRouteVoApi:getEnemyList(landType,landId)
	if landType==3 then
		return self.rebelList[landId] or {}
	elseif landType==6 then
		return self.invaderList[landId] or {}
	end
	return {}
end

-- 获取当前海岛的产量
function greatRouteVoApi:getLandOutPut(landId)
	local output = 0
	local debuff = 0
	local landVo = self:getIslandVo(landId)
	if landVo and landVo.status==3 then
		local landCfg = self:getIslandCfg(landId)
		output = landCfg.aliScore
		if landCfg.type==6 and landVo.leftEnemy and landVo.leftEnemy>0 and landCfg.invadeDecrease then
			debuff = landVo.leftEnemy*landCfg.invadeDecrease
		end
		output = output*(1-debuff)
		output = math.floor(output)
	end
	return output,debuff
end

-- 获取海岛探索上限
function greatRouteVoApi:getIslandExploreMax(landId)
	local landCfg = self:getIslandCfg(landId)
	if landCfg.type==2 then
		return self:getBossHp(landCfg.bossLevel)
	else
		return landCfg.completeNeed
	end
end

function greatRouteVoApi:canExplore(landId)
	local landCfg = self:getIslandCfg(landId)
	if landCfg.type==6 then
		local landVo = self:getIslandVo(landId)
		if landVo then
			if landVo.status>2 then
				if landVo.leftEnemy and landVo.leftEnemy<=0 then
					return 1
				end
			else
				if self:checkExplored(landId)==true then
					return 2
				end
			end
		end
    else
    	if self:getIslandStatus(landId)>=3 then
    		return 1
    	end
    end
    return 0
end

-- 矿场是否封岛
function greatRouteVoApi:checkMineralLock()
	if base.serverTime>=(self.invaderNextTime-greatRouteCfg.main.preInvadeTime*60) and base.serverTime<=self.invaderNextTime then
		return true
	else
		return false
	end
end

function greatRouteVoApi:formatBossData(landId,data)
	self.bossData[landId]={bossLv=0,oldHp=0,maxHp=0,attackedHp=0,lastKillTime=0,killCount=0}
	if data.greatboss then
        self.bossData[landId].bossLv=data.greatboss[1] or self:getIslandCfg(landId).bossLevel
        self.bossData[landId].maxHp=data.greatboss[2] or 0
        self.bossData[landId].attackedHp=data.greatboss[3] or 0
        self.bossData[landId].lastKillTime=data.greatboss[4] or 0
        self.bossData[landId].oldHp=data.greatboss[5] or data.greatboss[2] or 0
    end
end

function greatRouteVoApi:getTankPaotouCfg()
	return {1,3,2,4,6,5} --炮头死亡顺序
end

function greatRouteVoApi:setBossOldHp(landId,hp)
    if self.bossData and self.bossData[landId] and self.bossData[landId].oldHp then
        self.bossData[landId].oldHp=self.bossData[landId].oldHp-hp
    end
end

function greatRouteVoApi:getDestoryPaotouByHP(landId)
    local maxHp=self.bossData[landId].maxHp
    local oldTankHP=self.bossData[landId].oldHp
    local bossHp=self.bossData[landId].maxHp-self.bossData[landId].attackedHp
    local paotouCfg=self:getTankPaotouCfg()
    
    local oldPaotou={}
    if oldTankHP<=0 then
        oldPaotou={}
    end
    for i=1,6 do
        if oldTankHP>maxHp/6*(i-1) then
            oldPaotou[paotouCfg[6-i+1]]=1
        end
    end

    local destoryPaotou={}
    local tankTb={}
    for i=1,6 do
        if bossHp>maxHp/6*(i-1) then
            tankTb[paotouCfg[6-i+1]]=1
        end
    end

    for k,v in pairs(oldPaotou) do
        if v and tankTb[k]==nil then
            table.insert(destoryPaotou,k)
        end
    end
    return destoryPaotou
end

function greatRouteVoApi:getBossPaotou(landId)
    local tankTb = {}
    local oldHp=self.bossData[landId].oldHp
    local maxHp=self.bossData[landId].maxHp
    local paotouCfg=self:getTankPaotouCfg()
    if oldHp<=0 then
        return tankTb
    end
    for i=1,6 do
        if oldHp>maxHp/6*(i-1) then
            tankTb[paotouCfg[6-i+1]]=1
        end
    end
    return tankTb
end

function greatRouteVoApi:checkPaoTouLive(index,landId)
    local paotou = self:getBossPaotou(landId)
    for k,v in pairs(paotou) do
        if k == index and v and v==1 then
            return true
        end
    end
    return false
end

function greatRouteVoApi:getMiniGameCfg(gameId)
	return greatRouteCfg.minigame[gameId]
end

-- 推送数据，刷新地图
function greatRouteVoApi:pushRefreshMap(data)

	local mapLength = SizeOfTable(data.map)

	-- 先同步数据
	for k,v in pairs(data.map) do
		local landVo = self:getIslandVo(k) or {}
		landVo.leftNum = v
		self:setIslandVo(k,landVo)
	end

	-- 判断landId的海岛是否可通过
	local function checkPass(landId)
		local landVo = self:getIslandVo(landId)
		-- 如果已经有状态了，则判断状态
		if landVo.status and landVo.status>1 then
			return true
		else
			-- 没有状态的，分析数据
			local landCfg = self:getIslandCfg(landId)
			local landValue = landVo.leftNum or landCfg.completeNeed
			if landCfg.type==6 then -- 矿场
				if landValue>landCfg.completeNeed*2 then -- 还有入侵敌人
					return true
				else
					if landValue==0 or landValue==landCfg.completeNeed*2 then
						return true
					elseif (landCfg.completeNeed-landValue)>=landCfg.passNeed then
						return true
					end
				end
			elseif landCfg.type==2 then -- 要塞必须击杀boss
				if landValue<=0 then
					return true
				end
			elseif landCfg.type==5 then -- 未知海域
				if (landCfg.passNeed-landValue)>=landCfg.passNeed then
					return true
				end
			elseif (landCfg.completeNeed-landValue)>=landCfg.passNeed then
				return true
			end
		end
		return false
	end

	local needRefreshLand = {} -- 需要刷新的海岛

	-- 再分析处理数据
	for k,v in pairs(data.map) do
		local landCfg = self:getIslandCfg(k)
		local landVo = self:getIslandVo(k)
		local oldStatus = landVo.status
		if landCfg.type==1 then -- 只有出生地默认开启
			landVo.status = 2 
		else -- 判断解锁的前置条件
			local pass = false
			for kk,vv in pairs(landCfg.condition) do
				if checkPass(vv)==true then
					pass = true
					do break end
				end
			end
			if pass==true then -- 可探索
				landVo.status = 1
			else
				landVo.status = 0
			end
			local landValue = landVo.leftNum
			if landVo.status>0 then -- 可探索的，才可以点击
				if landCfg.type==6 then -- 矿场
					local enemyFlag = false
					-- 再刷新数据之前，先检查是否还有入侵者
					if landVo.leftEnemy and landVo.leftEnemy>0 then
						enemyFlag = true
					end
					if mapLength==1 then -- 其他成员发送的同步数据，需要清空入侵者数据，重新判断
						landVo.leftEnemy = nil 
					end
					if landValue>landCfg.completeNeed*3 then -- 大于3倍敌人，说明据点的敌人全部被击杀了
						landVo.status = 3
						landVo.leftEnemy = nil
					elseif landValue>landCfg.completeNeed*2 then -- 还有入侵敌人
						landVo.status = 3 -- 只有完成状态才会有入侵者
						landVo.leftEnemy = landValue-landCfg.completeNeed*2 -- 剩余敌人
					else
						if landValue==0 or landValue==landCfg.completeNeed*2 then
							landVo.status = 3
						elseif (landCfg.completeNeed-landValue)>=landCfg.passNeed then
							landVo.status = 2
						end
					end
					if landVo.leftEnemy and landVo.leftEnemy>0 then -- 还有入侵者，不处理了
					else
						if enemyFlag==true then -- 之前有入侵者，攻击之后没有了，说明入侵者都被击杀，则刷新海岛状态，移除骷髅头
							table.insert(needRefreshLand,k)
						end
					end
				elseif landCfg.type==2 then -- 要塞
					if landValue<=0 then
						landVo.status = 3
					end
				elseif landCfg.type==5 then
					if (landCfg.passNeed-landValue)>=landCfg.passNeed then
						landVo.status = 2
					end
				else -- 其他
					if landValue<=0 then
						landVo.status = 3
					elseif (landCfg.completeNeed-landValue)>=landCfg.passNeed then
						landVo.status = 2
					end
				end
			end
		end
		self.landList[k] = landVo
	end
	-- 如果同步数据只有一个岛，那需要判断此岛pass之后会解锁航道
	if mapLength==1 then
		for k,v in pairs(data.map) do
			local landCfg = self:getIslandCfg(k)
			-- 此岛状态是pass，解锁其他岛屿
			if self:getIslandStatus(k)>1 and landCfg.unLock then
				for kk,vv in pairs(landCfg.unLock) do
					local landVo = self:getIslandVo(vv)
					if landVo and landVo.status<1 then
						landVo.status = 1
						self:setIslandVo(vv,landVo)
					end
					table.insert(needRefreshLand,vv)
				end
			end
			eventDispatcher:dispatchEvent("greatRoute.island.refresh",k)
		end
	end
	if SizeOfTable(needRefreshLand)>0 then -- 刷新地图显示
		eventDispatcher:dispatchEvent("greatRoute.map.refresh",needRefreshLand)
	end
end

-----------------------------------------------------------
-----------------------后端接口调用--------------------------
-- 初始化数据
function greatRouteVoApi:initData(callBack)
	local function initCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:greatRouteInit(initCallBack)
end

-- 报名
function greatRouteVoApi:signUp(callBack)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			self.signUpFlag = 1
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:greatRouteSign(requestCallBack)
end

-- 设置部队
function greatRouteVoApi:requestSaveTroops(callBack,fleetinfo,hero,equip,plane,heroList,sequipSkill,at)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:greatRouteSaveTroops(requestCallBack,fleetinfo,hero,equip,plane,heroList,sequipSkill,at)
end

-- 购买行动点数
function greatRouteVoApi:buyActionPoint(callBack,cost)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			-- self:addActionPoint(greatRouteCfg.main.buyGet)
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:greatRouteBuyActionPoint(requestCallBack,cost)
end

-- 商城兑换道具
function greatRouteVoApi:requestShopBuy(callBack,item,num,cost)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:greatRouteShopBuy(requestCallBack,item,num,cost)
end

-- 请求入侵者列表
function greatRouteVoApi:requestInvaderList(callBack,landId)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			-- 入侵者列表
			if sData.data.greatRoute.invaderList then
				self:formatInvaderList(landId,sData.data.greatRoute.invaderList) 
			end
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:greatRouteInvaderList(requestCallBack,landId)
end

function greatRouteVoApi:sendMsgToAllianceMember(landId,data)
	-- 给军团其他玩家同步数据
    local params={aid=playerVoApi:getPlayerAid()}
    params.map = {}
    params.map[landId] = data
    chatVoApi:sendUpdateMessage(156,params,playerVoApi:getPlayerAid()+1)
end

-- 据点探索
function greatRouteVoApi:requestExplore(callBack,landId,landType,pass,score,portCost)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData.data.greatRoute.map and sData.data.greatRoute.map[landId] then
				self:sendMsgToAllianceMember(landId,sData.data.greatRoute.map[landId])
			end
			if portCost and portCost>0 then
				playerVoApi:setGems(playerVoApi:getGems()-portCost)
			end
			if callBack then
				callBack(sData.data.greatRoute)
			end
		end
	end
	socketHelper:greatRouteExplore(requestCallBack,landId,landType,pass,score,portCost)
end

-- 获取地图数据
function greatRouteVoApi:requestMapGet(callBack)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:greatRouteMapGet(requestCallBack)
end

-- 矿点检测
function greatRouteVoApi:requestFoltCheck(callBack,landId)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:greatRouteFoltCheck(requestCallBack,landId)
end

-- 攻击入侵者
function greatRouteVoApi:requestAttackInvader(callBack,landId)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData.data.greatRoute.map and sData.data.greatRoute.map[landId] then
				self:sendMsgToAllianceMember(landId,sData.data.greatRoute.map[landId])
			end
			if callBack then
				callBack(sData.data.greatRoute)
			end
		end
	end
	socketHelper:greatRouteAttackInvader(requestCallBack,landId)
end

-- 排行榜
function greatRouteVoApi:requestRank(callBack,rType)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	local httpUrl="http://"..self.crossServerIp.."/tank-server/public/index.php/api/greatroute/"
	local reqStr="bid="..self:getBid()
	if rType==1 then
		httpUrl = httpUrl.."aRankingList"
	elseif rType==2 then
		httpUrl = httpUrl.."uRankingList"
	elseif rType==3 then
		httpUrl = httpUrl.."mRankingList"
		reqStr = reqStr.."&zid"..base.curZoneID.."&aid"..playerVoApi:getPlayerAid()
	end
	print("httpUrl",httpUrl.."?"..reqStr)
	local reqTb = {bid=self:getBid(),zid=base.curZoneID,aid=playerVoApi:getPlayerAid()}
	local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
    	local retData=G_Json.decode(retStr)
    	if retData and retData.ret==0 then
    		if rType==1 then
    			self.aRankingList = retData.data.list
			elseif rType==2 then
				self.uRankingList = retData.data.list
			elseif rType==3 then
				self.mRankingList = retData.data.list
			end 
			if callBack then
				callBack()
			end
		end
    end
end

-- 请求我的战报
function greatRouteVoApi:requestMyBattleRecord(callBack)
	local httpUrl="http://"..base.serverIp.."/tank-server/public/index.php/api/greatroute/myBattleLog"
	local reqTb = {bid=self:getBid(),zid=base.curZoneID,uid=playerVoApi:getUid()}
	local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
    	local retData=G_Json.decode(retStr)
    	if retData and retData.ret==0 then
    		self.battleLogList = retData.data
			if callBack then
				callBack(retData.data)
			end
		end
    end
end

-- 战报详细数据
function greatRouteVoApi:requestBattleRecordDetail(callBack,rid)
	if self.battleLogDetailList[rid] then
		if callBack then
			callBack(self.battleLogDetailList[rid])
		end
	else
		local httpUrl="http://"..base.serverIp.."/tank-server/public/index.php/api/greatroute/detail"
		local reqTb = {zid=base.curZoneID,rid=rid}
		local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
	    if(retStr~="")then
	    	local retData=G_Json.decode(retStr)
	    	if retData and retData.ret==0 then
	    		self.battleLogDetailList[rid] = retData.data
				if callBack then
					callBack(self.battleLogDetailList[rid])
				end
			end
	    end
	end
end

-- 请求航海记录
function greatRouteVoApi:requestOceanRecord(callBack)
	local httpUrl="http://"..base.serverIp.."/tank-server/public/index.php/api/greatroute/allianceEvents"
	local reqTb = {bid=self:getBid(),zid=base.curZoneID,aid=playerVoApi:getPlayerAid()}
	local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
    	local retData=G_Json.decode(retStr)
    	if retData and retData.ret==0 then
    		self.oceanRecordList = retData.data
			if callBack then
				callBack()
			end
		end
    end
end

-- 请求入侵者信息
function greatRouteVoApi:requestInvaderInfo(callBack,invader,invaderServerId)
	local httpUrl="http://"..base.serverIp.."/tank-server/public/index.php/api/greatroute/invaderInfo"
	local reqTb = {bid=self:getBid(),zid=invaderServerId,invader=invader}
	local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
    	local retData=G_Json.decode(retStr)
    	if retData and retData.ret==0 then
    		if retData.data and retData.data.troops then
	    		self:addInvaderTroops(invader,retData.data.troops)
			end
			if callBack then
				callBack()
			end
		end
    end
end



-----------------------------------------------------------
-----------------------前端窗口显示--------------------------
-- 主界面
function greatRouteVoApi:showMainDialog(layerNum)
	if self:checkOpen()==false then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage17000"),30)
		do return end
	end
	if playerVoApi:getPlayerLevel()<self:getPermitLevel() then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{self:getPermitLevel()}),30)
		do return end
	end
	if self:getStatus()<0 then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_over"),30)
		do return end
	end
	if allianceVoApi:isHasAlliance()~=true then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("greatRoute_prompt1"),30)
		do return end
	end
	local function shwoDialog()
		require "luascript/script/game/scene/gamedialog/greatRoute/greatRouteDialog"
	    local td=greatRouteDialog:new()
	    local tabStr = {getlocal("oceanExpedition_tab_1"),getlocal("fleetCard")}--getlocal("serverwar_schedule")
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("greatRoute_title"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	greatRouteVoApi:initData(shwoDialog)
end

-- 进入战场
function greatRouteVoApi:showMapDialog(layerNum)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/greatRoute/greatRouteMapDialog"
	    local td=greatRouteMapDialog:new()
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("greatRoute_title"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	self:requestMapGet(showDialog)
end

-- 排行榜
function greatRouteVoApi:showRankDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/greatRoute/greatRouteRankDialog"
    local td=greatRouteRankDialog:new()
    local tabStr = {getlocal("serverWarLocal_against_rank_tab2"),getlocal("serverWarLocal_against_rank_tab3"),getlocal("greatRoute_rankTab")}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("rank"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end


-- 我的战报
function greatRouteVoApi:showBattleRecordDialog(layerNum)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/greatRoute/greatRouteBattleRecordDialog"
	    local td=greatRouteBattleRecordDialog:new()
	    local tabStr = {getlocal("serverWarLocal_against_rank_tab2"),getlocal("serverWarLocal_against_rank_tab3"),getlocal("greatRoute_rankTab")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("greatRoute_btn_name2"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	self:requestMyBattleRecord(showDialog)
end

-- 航海记录
function greatRouteVoApi:showOceanRecordDialog(layerNum,parent)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/greatRoute/greatRouteOceanRecordDialog"
	    local td=greatRouteOceanRecordDialog:new(parent)
	    local tabStr = {getlocal("serverWarLocal_against_rank_tab2"),getlocal("serverWarLocal_against_rank_tab3"),getlocal("greatRoute_rankTab")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("greatRoute_btn_name3"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	self:requestOceanRecord(showDialog)
end

-- 帮助界面
function greatRouteVoApi:showHelpDialog(layerNum,showType)
	require "luascript/script/game/scene/gamedialog/greatRoute/greatRouteHelpDialog"
	local td=greatRouteHelpDialog:new(showType)
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("greatRoute_title"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 奖励界面
function greatRouteVoApi:showRewardDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/greatRoute/greatRouteRewardDialog"
    local td=greatRouteRewardDialog:new()
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("award"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 商店
function greatRouteVoApi:showShopDialog(layerNum)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/greatRoute/greatRouteShopDialog"
	    local td=greatRouteShopDialog:new()
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("serverwar_shop"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	if self:checkSignUp()==true and self:getStatus()==3 then
		local function initCallBack(fn,data)
			local ret,sData = base:checkServerData(data)
			if ret==true then
				if sData.data then
					self.myScore = sData.data.score
					self.allianceRank = sData.data.ranking
				end
				showDialog()
			end
		end
		socketHelper:greatRouteShopInit(initCallBack)
	else
		showDialog()
	end
end

--  海岛详情
function greatRouteVoApi:showIslandDetailDialog(layerNum,landId,landType)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/greatRoute/greatRouteIslandDetailDialog"
	    local td=greatRouteIslandDetailDialog:new(landId,landType)
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("playerInfo"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	if landType==6 then -- 请求入侵者列表
		self:requestInvaderList(showDialog,landId)
	else
		showDialog()
	end
end

-- 岛屿小面板 四种类型
function greatRouteVoApi:showIslandSmallDialog(layerNum,parent,landId)
    local function showDialog()
    	require "luascript/script/game/scene/gamedialog/greatRoute/greatRouteIslandSmallDialog"
	    local td=greatRouteIslandSmallDialog:new()
	    td:init(layerNum,parent,landId)
	end
    local landCfg = self:getIslandCfg(landId)
    -- 矿场需要判断是否到了入侵时间
    if landCfg.type==6 and self:getIslandStatus(landId)==3 then
    	if self:checkMineralLock()==true then
	        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("greatRoute_explore_prompt3",{greatRouteCfg.main.preInvadeTime}),nil,layerNum+1)
	        do return end
	    end
    	local function requestCallBack(fn,data)
    		local ret,sData = base:checkServerData(data)
			if ret==true then
				showDialog()
			end
    	end
		socketHelper:greatRouteCheckInvader(landId,requestCallBack)
	else
		showDialog()
	end
end

-- 小地图
function greatRouteVoApi:showMiniMapSmallDialog(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/greatRoute/greatRouteMiniMapSmallDialog"
    local td=greatRouteMiniMapSmallDialog:new()
    td:init(layerNum,parent)
end

-- 随机事件
function greatRouteVoApi:showRandEventSmallDialog(layerNum,parent,eventData)
    require "luascript/script/game/scene/gamedialog/greatRoute/greatRouteRandEventSmallDialog"
    local td=greatRouteRandEventSmallDialog:new()
    td:init(layerNum,parent,eventData)
end

function greatRouteVoApi:showTroopInfoSD(layerNum,parent,troop)
	require "luascript/script/game/scene/gamedialog/greatRoute/greatRouteTroopInfoSmallDialog"
    local td=greatRouteTroopInfoSmallDialog:new()
    td:init(layerNum,parent,troop)
end

-- 部队详细
function greatRouteVoApi:showTroopInfoSmallDialog(layerNum,parent,userinfo,landId,userServerId)
	local landType = self:getIslandCfg(landId).type
	if landType==3 then
		self:showTroopInfoSD(layerNum,parent,userinfo.troops)
	elseif landType==6 then
		local troopInfo = greatRouteVoApi:getInvaderTroops(userinfo)
		if troopInfo==nil then
			local function requestCallBack()
				self:showTroopInfoSD(layerNum,parent,greatRouteVoApi:getInvaderTroops(userinfo))
			end
			greatRouteVoApi:requestInvaderInfo(requestCallBack,userinfo,userServerId)
		else
			self:showTroopInfoSD(layerNum,parent,troopInfo)
		end 
	end
end

function greatRouteVoApi:showExploreReward(landId,winFlag,layerNum)
	local landCfg = self:getIslandCfg(landId)
	local reward = {}
	local personScore = landCfg.perScore
	local allianceScore = 0
	if winFlag==true then
		personScore = personScore + landCfg.killScore
		allianceScore = landCfg.aliExScore
	end
	if personScore>0 then
		table.insert(reward,{name=getlocal("greatRoute_eventAddPoint1"),value=personScore})
	end
	if allianceScore>0 then
        table.insert(reward,{name=getlocal("greatRoute_eventAddPoint2"),value=allianceScore})
	end
	local descStr = "greatRoute_explore_getReward"..landCfg.type
	if landCfg.type==6 then -- 矿场有两个操作，探索和攻击，所以描述文字不一样
		if winFlag~=nil then
			descStr = descStr.."1"
		end
	end
	descStr = getlocal(descStr)
	self:showGameRardSD(layerNum,nil,1,descStr,reward,function()end)
end

-- 播放战斗
function greatRouteVoApi:battlePlay(landId,data,isReport,layerNum)
	local landCfg = self:getIslandCfg(landId)
	local landType = landCfg.type
	local function showReward(winFlag)
		if isReport==true then
			do return end
		end
		self:showExploreReward(landId,winFlag,layerNum)
    end
	if data.report then
		if landType==2 then -- boss战斗
			local battleData = G_clone(data)
			battleData.greatboss = battleData.report.greatboss
			battleData.report.greatboss = nil
			battleData.map = nil
			battleData.ugreatroute = nil
	        self:formatBossData(landId,battleData)
	        local destoryPaotou=self:getDestoryPaotouByHP(landId)
	        local attackData={data=battleData,isAttacker=true,isReport=isReport,destoryPaotou=destoryPaotou,greatRouteLandId=landId}
	        attackData.greatRouteShowReward = showReward
	        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceBossBattleScene"
	        allianceBossBattleScene:initData(attackData)
	    elseif landType==3 or landType==6 then
	        if landType==3 then 
	        	if data.report and data.report.p and data.report.p[1][1] then
		            local strTb = Split(data.report.p[1][1],"-")
		            data.report.p[1][1] = rebelVoApi:getRebelName(tonumber(strTb[1]),tonumber(strTb[3]))
		            data.report.p[1][2] = tonumber(strTb[1])
		       	end
	        end
	        local battleData={data=data,isAttacker=true,isReport=isReport}
	        battleData.greatRouteShowReward = showReward
	        battleScene:initData(battleData,10)
	    end
	end
end

-- 显示小游戏
-- callBack 回调方法,需要啥数据,传参数就行了
function greatRouteVoApi:showGameDialog(layerNum,gameId,callBack)
	local gameType = greatRouteCfg.minigame[gameId].type
	miniGameVoApi:showGameDialog(layerNum,callBack,gameType,gameId)
end

-- 显示小游戏结果奖励
function greatRouteVoApi:showGameRardSD(layerNum,parent,showType,descStr,reward,callBack)
	local params = {type=showType,desc=descStr,reward=reward,handler=callBack}
	require "luascript/script/game/scene/gamedialog/greatRoute/greatRouteGameRewardSD"
    local td=greatRouteGameRewardSD:new()
    td:init(layerNum,parent,params)
end





