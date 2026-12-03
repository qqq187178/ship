-- 夺海奇兵接口  by 刘蓬勃 2017/05/10
killRaceVoApi={
	
	isSignUp = 0, -- 玩家是否已经报名参加
	nowPoint = 0, -- 当前积分
	kCoin = 0, -- k币数量
	standardFight = 0, -- 标准战力

	nowGrade = 0, -- 当前大段位
	maxGrade = 0, -- 最高大段位
	nowQueue = 0, -- 当前小段位
	maxQueue = 0, -- 最高小段位
	nowRank = 0, -- 当前排名
	maxRank = 0, -- 最高排名

	bestGrade = 0, -- 最佳段位
	bestDamageRate = 0, -- 最佳战损率
	bestKillRate = 0, -- 最佳击杀率

	dayKillNum = 0, -- 当日击杀数
	dayResetMarry = 0, -- 当日重置匹配次数
	dayVictoryNum = 0, -- 当日胜利次数
	dayBattleNum = 0, -- 当日战斗次数
	dayMaxContinueVictoryNum = 0, -- 当日最大连胜次数
	dayContinueVictoryNum = 0, -- 当前连胜次数(战败就断掉)
	dayTroopGiveFlag = 0, -- 每日兵池赠送标记

	totalKillNum = 0, -- 总击杀数
	totalBattleNum = 0, -- 最高段位战斗次数（用于检测升级任务）

	troopPool = {}, -- 可用兵池
	troopGivePool = {}, -- -- 当日免费赠送的部队信息(赠送过之后不会再返，以dayTroopGiveFlag为标识)
	troopTotalExchange = 0, -- 兵池兑换总次数
	troopDayExchange = 0, -- 当日兵池兑换次数
	troopBuyRecordTb = {}, -- 兵池兑换记录

	marryInfo = nil, -- 当前匹配的选手数据
	marryGrade = 0, -- 匹配的段位
	marryWeather = 0, -- 匹配天气
	marryOcean = 0, -- 海域

	editTroopTd = nil, -- 当前的布阵编辑界面
	isAutoExchange = 0, -- 是否为自动补兵模式

	dayGrade = 0, -- 每日零点结算的大段位，用于判断每日任务
	dayRewardFlag = {}, -- 每日奖励领取标识
	gradeRewardFlag = {}, -- 段位奖励领取标识

	gradeRankList = {}, -- 段位排行榜
	gradeRankTime = 0, -- 段位排行榜请求时间戳，用于延时请求
	battleRankList = {}, -- 战斗排行榜
	battleRankTime = 0, -- 段位排行榜请求时间戳，用于延时请求

	shopBuyNum = {}, -- 商店已经购买的数量

	battleRecordList = {}, -- 战报列表
	battleRecordContent = {}, -- 战报详情

	startTime = 0, -- 系统开始时间（用于计算赛季）
	endTime = 0, -- 系统结束时间
	seasonOffSet = 0, -- 赛季偏移
	season = 0, -- 低级赛季
	seasonStartTime = 0, -- 赛季开始时间
	seasonEndTime = 0, -- 赛季结束时间

	initDataTime = 0, -- 数据初始化时间戳，用于0点重置
	checkGradeLessFlag = false, -- 初始化时是否检查段位降低

	battleBuyAddNum = 0, -- 今日已购买挑战次数
}

-- 清理
function killRaceVoApi:clear()
    self.isSignUp = 0 -- 玩家是否已经报名参加
	self.nowPoint = 0 -- 当前积分
	self.kCoin = 0 -- k币数量
	self.standardFight = 0 -- 标准战力

	self.nowGrade = 0 -- 当前大段位
	self.maxGrade = 0 -- 最高大段位
	self.nowQueue = 0 -- 当前小段位
	self.maxQueue = 0 -- 最高小段位
	self.nowRank = 0 -- 当前排名
	self.maxRank = 0 -- 最高排名

	self.bestGrade = 0 -- 最佳段位
	self.bestDamageRate = 0 -- 最佳战损率
	self.bestKillRate = 0 -- 最佳击杀率

	self.dayKillNum = 0 -- 当日击杀数
	self.dayResetMarry = 0 -- 当日重置匹配次数
	self.dayVictoryNum = 0 -- 当日胜利次数
	self.dayBattleNum = 0 -- 当日战斗次数
	self.dayMaxContinueVictoryNum = 0 -- 当日最大连胜次数
	self.dayContinueVictoryNum = 0 -- 当前连胜次数(战败就断掉)
	self.dayTroopGiveFlag = 0 -- 每日兵池赠送标记

	self.totalKillNum = 0 -- 总击杀数
	self.totalBattleNum = 0 -- 最高段位战斗次数（用于检测升级任务）

	self.troopPool = {} -- 可用兵池
	self.troopGivePool = {} -- -- 当日免费赠送的部队信息(赠送过之后不会再返，以dayTroopGiveFlag为标识)
	self.troopTotalExchange = 0 -- 兵池兑换总次数
	self.troopDayExchange = 0 -- 当日兵池兑换次数
	self.troopBuyRecordTb = {} -- 兵池兑换记录

	self.marryInfo = nil -- 当前匹配的选手数据
	self.marryGrade = 0 -- 匹配的段位
	self.marryWeather = 0 -- 匹配天气
	self.marryOcean = 0 -- 海域

	self.editTroopTd = nil -- 当前的布阵编辑界面
	self.isAutoExchange = 0 -- 是否为自动补兵模式

	self.dayGrade = 0 -- 每日零点结算的大段位，用于判断每日任务
	self.dayRewardFlag = nil -- 每日奖励领取标识
	self.gradeRewardFlag = nil -- 段位奖励领取标识

	self.gradeRankList = {} -- 段位排行榜
	self.gradeRankTime = 0 -- 段位排行榜请求时间戳，用于延时请求
	self.battleRankList = {} -- 战斗排行榜
	self.battleRankTime = 0 -- 段位排行榜请求时间戳，用于延时请求

	self.shopBuyNum = {} -- 商店已经购买的数量

	self.battleRecordList = {} -- 战报列表
	self.battleRecordContent = {} -- 战报详情

	self.startTime = 0 -- 系统开始时间（用于计算赛季）
	self.endTime = 0 -- 系统结束时间
	self.seasonOffSet = 0 -- 赛季偏移
	self.season = 0 -- 低级赛季
	self.seasonStartTime = 0 -- 赛季开始时间
	self.seasonEndTime = 0 -- 赛季结束时间

	self.initDataTime = 0 -- 数据初始化时间戳，用于0点重置
	self.checkGradeLessFlag = false

	self.battleBuyAddNum = 0
end

-- 初始化接口数据
function killRaceVoApi:initData(data)

	if data.entry then
		self.isSignUp = data.entry -- 是否报名，报名=1
	end
	if data.score then
		self.nowPoint = data.score -- 当前积分
	end
	if data.kcoin then
		self.kCoin = data.kcoin -- K币数量
	end
	if data.fight then
		self.standardFight = data.fight -- 标准战力
	end
	if data.grade and data.queue then -- 当前大小段位
		self:setGradeAndQueue(data.grade,data.queue)
	end
	if data.max_grade then
		self.maxGrade = data.max_grade -- 本赛季最高大段位
	end
	if data.max_queue then
		self.maxQueue = data.max_queue -- 本赛季最高小段位
	end
	-- self.nowRank = data. or 1, -- 当前排名
	if data.max_ranking then
		self.maxRank = data.max_ranking -- 最高排名
	end
	if data.max_dmg_rate then
		self.bestDamageRate = data.max_dmg_rate -- 最佳战损率
	end
	if data.best_kill_rate then
		self.bestKillRate = data.best_kill_rate -- 最佳击杀率
	end
	if data.day_killed then
		self.dayKillNum = data.day_killed -- 当日击杀数
	end
	if data.day_match_num then
		self.dayResetMarry = data.day_match_num -- 当日重置匹配次数
	end
	if data.day_wins then
		self.dayVictoryNum = data.day_wins -- 当日胜利次数
	end
	if data.day_battle_num then
		self.dayBattleNum = data.day_battle_num -- 当日战斗次数
	end
	if data.day_max_continue_wins then
		self.dayMaxContinueVictoryNum = data.day_max_continue_wins -- 当日最大连胜次数
	end
	if data.day_continue_wins then
		self.dayContinueVictoryNum = data.day_continue_wins -- 当前连胜次数(战败就断掉)
	end
	if data.day_troops_give then
		self.dayTroopGiveFlag = data.day_troops_give -- 每日兵池赠送标记
	end
	if data.day_at then
		self.dayResetTime = data.day_at -- 当日时间戳,以此为依据跨天清数据
	end
	if data.total_killed then
		self.totalKillNum = data.total_killed -- 总击杀数
	end
	if data.grade_battle_num then
		self.totalBattleNum = data.grade_battle_num -- 最高段位战斗次数（用于检测升级任务）
	end
	if data.troops then
		self:initTroopPool(data.troops)
	end
	if data.total_change then
		self.troopTotalExchange = data.total_change -- 兵池兑换次数
	end
	if data.day_change then
		self.troopDayExchange = data.day_change -- 当日兵池兑换次数
	end
	if data.match_info then
		self:initMarryInfo(data.match_info)
	end
	if data.match_grade then
		self.marryGrade = data.match_grade -- 匹配的段位
	end
	if data.match_weather then
		self.marryWeather = data.match_weather -- 匹配的天启
	end
	if data.match_ocean then
		self.marryOcean = data.match_ocean -- 匹配的海域
	end
	if data.day_grade then
		self.dayGrade = data.day_grade -- 每日零点结算的大段位，用于判断每日任务
	end
	if data.day_reward_flags then
		self.dayRewardFlag = data.day_reward_flags -- 每日奖励领取标识
	end
	if data.grade_reward_flags then
		self.gradeRewardFlag = data.grade_reward_flags -- 段位晋级奖励领取标识
	end
	if data.shop then
		self.shopBuyNum = data.shop -- 商店商品已经购买次数，用于限购
	end
	if data.switch then
		self.isAutoExchange = data.switch -- 自动补兵设置开关 1=开 0=关
	end
	if data.day_at then
		self.initDataTime = data.day_at -- 数据初始化时间戳，用于0点重置
	end
	if data.day_buy_num then
		self.battleBuyAddNum = data.day_buy_num -- 今日增加的挑战次数（已购买）
	end
end

-- 初始化赛季时间数据
function killRaceVoApi:initSeasonTimeData(st,et,offSet)
	self.startTime = st -- 系统开始时间（用于计算赛季）
	self.endTime = et -- 系统结束时间
	self.seasonOffSet = offSet -- 赛季偏移
end

-- 计算赛季与赛季起始时间
function killRaceVoApi:computeSeason()
    local season = 0
    local seasonSt = 0  
    local seasonEt = 0
    local ts = base.serverTime -- 当前服务器时间
    -- 起始时间开始需要有一个等于休赛期的等待时间
    local st = self.startTime+killRaceCfg.offSeason*3600*24
    -- 赛季持续时间    
    local sTime = (killRaceCfg.season+killRaceCfg.offSeason)*3600*24
    -- 休赛期持续时间
    local offTime = killRaceCfg.offSeason*3600*24
    -- 时差
    local t = ts - st
    -- 循环计算
    while(true) do
        if t > 0 then
            season = math.floor(t / sTime) + 1
            if season + self.seasonOffSet > 0 then
                seasonSt = st + (season-1) * sTime
                seasonEt = seasonSt + sTime - 1
            end
        end

        if seasonSt>0 then 
        	do break end
        end
        t = t + offTime
    end
    -- 实际赛季数需要处理赛季的偏移值
    season = season + self.seasonOffSet
    if season < 0 then 
        season = 0
    end
    self.season = season -- 第几赛季
    self.seasonStartTime = seasonSt -- 赛季开始时间
    self.seasonEndTime = seasonEt -- 赛季结束时间
end

-- 通过赛季开始时间计算当前状态
function killRaceVoApi:getSeasonStatus()
    local status = 0 -- 准备期
    local cdTime = 0 -- 此状态倒计时
    local rt = base.serverTime - self.seasonStartTime
    if rt > 0 then
    	-- 开战期 14天
        local battleTime = killRaceCfg.season * 3600 * 24
        -- 休赛期 6.5天
        local offTime = (killRaceCfg.offSeason - 0.5) * 3600 * 24
        -- 数据清理期 0.5天
        local resetTime = 0.5 * 3600 * 24
        if rt<battleTime then -- 战斗器
            status = 1
            cdTime = battleTime - rt
        elseif rt<(battleTime+offTime) then -- 休赛期
            status = 2
            cdTime = battleTime + offTime - rt 
        elseif rt<(battleTime+offTime+resetTime) then -- 数据维护期
            status = 3
            cdTime = battleTime+offTime+resetTime-rt
        end
    else
    	cdTime = 0-rt
    end

    return status,cdTime
end

-- 是否显示技巧战
function killRaceVoApi:isShowKillRace()
	if self.startTime<base.serverTime and self.endTime>base.serverTime then
		return true
	else
		return false
	end
end

-- 读取赛季配置
function killRaceVoApi:loadSeasonConfig()
	if killRaceCfgVer then
		killRaceCfgVer = nil
		G_removeRequiredByName("luascript/script/config/gameconfig/killRaceCfgVer1")
		G_removeRequiredByName("luascript/script/config/gameconfig/killRaceCfgVer5")
	end
	if self:getSeason()<5 then
		require "luascript/script/config/gameconfig/killRaceCfgVer1"
	else
		require "luascript/script/config/gameconfig/killRaceCfgVer5"
	end
end

-- 获取当前赛季
function killRaceVoApi:getSeason()
	return self.season
end

-- 获取当前赛季
function killRaceVoApi:getSeasonStartTime()
	return self.seasonStartTime
end

-- 获取当前赛季
function killRaceVoApi:getSeasonEndTime()
	return self.seasonEndTime
end

-- 获取k币数量
function killRaceVoApi:getKCoinNum()
	return self.kCoin
end

-- 获取匹配段位
function killRaceVoApi:getMarryGrade()
	return self.marryGrade
end

-- 获取匹配天气
function killRaceVoApi:getMarryWeather()
	return self.marryWeather
end

-- 获取匹配环境
function killRaceVoApi:getMarryOcean()
	return self.marryOcean
end

-- 初始化匹配对手数据
function killRaceVoApi:initMarryInfo(data)
	self.marryInfo = nil -- 先清除
	if SizeOfTable(data)>0 then -- 再赋值
		self.marryInfo = {}
		self.marryInfo.name = self:getRobotNameStr(data[1]) -- 名字
		self.marryInfo.level = data[2] -- 等级
		self.marryInfo.pic = data[3]==-1 and self:getRobotHeadPic(data[1]) or data[3] -- 头像
		self.marryInfo.grade = data[4] -- 大段位
		self.marryInfo.queue = data[5] -- 小段位
		self.marryInfo.killRate = data[6] -- 击杀数
		self.marryInfo.fight = data[7] -- 战斗力
		self.marryInfo.troop = data[8] -- 部队
		if data[9] and data[10] and data[9]~="" and data[10]~="" then -- 头像框
			self.marryInfo.picBoxAdd = {data[9],data[10]}
		end
	end
end

-- 获取匹配对手数据
function killRaceVoApi:getMarryInfo()
	return self.marryInfo
end

-- 检测当前是否有匹配对手
function killRaceVoApi:checkHasMarryInfo()
	if self.marryInfo==nil then
		return false
	else
		return true
	end
end

-- 获取当日已经重置匹配的次数
function killRaceVoApi:getDayResetMarry()
	return self.dayResetMarry
end

-- 是否已经报过名
function killRaceVoApi:getIsSignUp()
	return self.isSignUp
end

-- 获取最佳战绩 返回段位id
function killRaceVoApi:getBestGrade()
	return self.bestGrade
end

-- 设置初始化是否检查段位降低
function killRaceVoApi:setCheckGradeLessFlag(flag)
	self.checkGradeLessFlag = flag==true and true or false
end

-- 设置当前大小段位
-- checkLow:是否检查段位是否降低
function killRaceVoApi:setGradeAndQueue(grade,queue)

	if self.checkGradeLessFlag==true then
		-- 是否有最近段位
		local lastGrade,lastQueue = self:getLastGrade()
		if lastGrade>0 and lastQueue>0 then
			-- 段位降低
			if (lastGrade>grade) or (lastGrade==grade and lastQueue>queue) then
				self:gradeChangeHandler(1,lastGrade,lastQueue,grade,queue)
			end
		end
	end

	self.nowGrade = grade
	self.nowQueue = queue
	-- 更新本赛季最高大段位
	if self.maxGrade<grade then
		self.maxGrade = grade
	end
	-- 更新本赛季最高小段位
	if self.maxQueue<queue then
		self.maxQueue = queue
	end
	-- 将最新段位存储到本地
	self:saveLastGrade(grade,queue)
end

-- 获取当前大段位
function killRaceVoApi:getNowGrade()
	return self.nowGrade
end

-- 获取本赛季最高大段位
function killRaceVoApi:getMaxGrade()
	return self.maxGrade
end

-- 获取当前小段位
function killRaceVoApi:getNowQueue()
	return self.nowQueue
end

-- 获取本赛季最高小段位
function killRaceVoApi:getMaxQueue()
	return self.maxQueue
end

-- 获取当前排名
function killRaceVoApi:getNowRank()
	return self.nowRank
end

-- 获取当前积分
function killRaceVoApi:getNowPoint()
	return self.nowPoint
end

-- 获取最佳战损率
function killRaceVoApi:getBestDamageRate()
	return self.bestDamageRate
end

-- 获取部队兑换的总次数
function killRaceVoApi:getTroopTotalExchange()
	return self.troopTotalExchange
end

-- 获取当日部队兑换的次数
function killRaceVoApi:getTroopDayExchange()
	return self.troopDayExchange
end

-- 获取当日段位，用于日常任务
function killRaceVoApi:getDayGrade()
	return self.dayGrade
end

-- 获取当日战斗胜利次数
function killRaceVoApi:getDayVictoryNum()
	return self.dayVictoryNum
end

-- 获取当日战斗次数
function killRaceVoApi:getDayBattleNum()
	return self.dayBattleNum
end

-- 获取当日击杀敌军舰队数量
function killRaceVoApi:getDayKillNum()
	return self.dayKillNum
end

-- 获取总击杀数
function killRaceVoApi:getTotalKillNum()
	return self.totalKillNum
end

-- 获取当日最大连胜次数
function killRaceVoApi:getDayMaxContinueVictoryNum()
	return self.dayMaxContinueVictoryNum
end

-- 获取每日奖励领取标识
function killRaceVoApi:getDayRewardFlag(idx)
	return self.dayRewardFlag[idx]
end

-- 获取段位奖励领取标识
function killRaceVoApi:getGradeRewardFlag(idx)
	return self.gradeRewardFlag[idx]
end

-- 获取日常任务的完成进度
function killRaceVoApi:getDayTaskSchedule(idx)
	local ret = 0
	if idx==1 then -- 战胜次数
		ret = self:getDayVictoryNum()
	elseif idx==2 then -- 战斗次数
		ret = self:getDayBattleNum()
	elseif idx==3 then -- 击杀敌军数
		ret = self:getDayKillNum()
	elseif idx==4 then -- 兵池兑换次数
		ret = self:getTroopDayExchange()
	elseif idx==5 then -- 连胜次数
		ret = self:getDayMaxContinueVictoryNum()
	end
	return ret
end

-- 获取是否可以领奖的
function killRaceVoApi:getCanRewardNum()
	-- 是否可领奖
	local flag = 0
	for k=1,3 do
		flag = flag + self:getCanRewardByType(k)
	end
	return flag
end

-- 获取rType奖励是否可以领奖
-- rType: 1=每日奖励  2=段位奖励  3=赛季奖励
function killRaceVoApi:getCanRewardByType(rType)
	-- 是否可领奖
	local flag = 0
	if rType==1 then -- 每日奖励
		local cfg = self:getDailyTaskCfg()
		-- 每日任务配置
		local dailyCfg = cfg[self:getDayGrade()]
		if dailyCfg then
			for k,v in pairs(dailyCfg) do
				if self:getDayTaskSchedule(k)>=v[1] and self:getDayRewardFlag(k)~=1 then
					flag = flag + 1
				end
			end
		end
	elseif rType==2 then -- 段位奖励
		for k=2,5 do
			if self:getMaxGrade()>=k and self:getGradeRewardFlag(k)~=1 then
				flag = flag + 1
			end
		end
	elseif rType==3 then -- 赛季奖励
		if self:getSeasonStatus()==2 and self:getGradeRewardFlag(1)~=1 then
			flag = flag + 1
		end
	end
	return flag
end

-- 获取商店中商品已经购买的次数
function killRaceVoApi:getShopBuyNum(grade,item)
	local buyNum = 0
	local gradeStr = tostring(grade)
	if self.shopBuyNum[gradeStr] and self.shopBuyNum[gradeStr][item] then
		buyNum = tonumber(self.shopBuyNum[gradeStr][item])
	end
	return buyNum
end

-- 初始化兵池
function killRaceVoApi:initTroopPool(troopTb)
	-- 当前拥有的舰队数组 k="a10005",v=数量
	local hasFleetTb = G_clone(troopTb)
	self.troopPool = {}
	local fleetTb = {}
	-- 取配置，当前段位可用的兵池
	local canUseFleetCfg = killRaceCfgVer.troopPoolLimit[self:getNowGrade()]
	-- 不显示的船列表（版本控制，哈希表）
	local noShowFleet = nil 
    if G_isGermony()==true then
    	noShowFleet = {}
    	noShowFleet["a10163"] = true
    	noShowFleet["a10164"] = true
    	noShowFleet["a10165"] = true
    end
	local vo = nil
	local num = nil
	local key = nil
	for k,v in pairs(canUseFleetCfg) do
		for kk,vv in pairs(tankCfg) do
			if vv.level==v then
				vo = {}
				num = 0
				key = "a"..kk
				if noShowFleet and noShowFleet[key]==true then
				else
					-- 如果后台传了剩余舰船，则取后台数量
					if hasFleetTb[key] then
						num = hasFleetTb[key]
						hasFleetTb[key] = nil
					end
					table.insert(fleetTb,{kk,num,vv.sortId})
				end
			end
		end
	end
	-- 可用的舰队先排序
	local function sortAsc(a,b)
        if a and b and a[3] and b[3] then
            return a[3]>b[3]
        end
    end
    table.sort(fleetTb,sortAsc)
    -- 限制的船
    local lockFleet = {}
    -- 当前数组内只有兵池配置中的船，再加入玩家之前兑换剩余的船（此情况只有段位下降才会出现）
	for k,v in pairs(hasFleetTb) do
		vo = {}
		key = tonumber(RemoveFirstChar(k))
		vo[1] = key --tankId
		vo[2] = v -- 数量
		vo[3] = tankCfg[key].sortId -- 排序id
		vo[4] = true -- 虽然有，但是段位限制，不能使用
		table.insert(lockFleet,vo)
	end
	-- 限制的船排序
	table.sort(lockFleet,sortAsc)
	-- 可用的在前面
    for k,v in pairs(fleetTb) do
    	table.insert(self.troopPool,{v[1],v[2],v[4]})
    end
    -- 限制的在后面
    for k,v in pairs(lockFleet) do
    	table.insert(self.troopPool,{v[1],v[2],v[4]})
    end
end

-- 获取可用的兵池数据
function killRaceVoApi:getCanUseTroopPool()
	-- 当前兵池
	local poolTb = G_clone(self.troopPool)
	-- 已经选择的舰队
	local selectFleetTb = tankVoApi:getTanksTbByType(40)
	for k,v in pairs(selectFleetTb) do
		for kk,vv in pairs(poolTb) do
			if v[1]==vv[1] then
				poolTb[kk][2] = poolTb[kk][2] - v[2]
				do break end
			end
		end
	end
	local fleetTb = {}
	-- 遍历兵池，筛掉段位限制状态的舰队
	for k,v in pairs(poolTb) do
		if v[3]==nil then -- 未限制
			table.insert(fleetTb,{v[1],v[2]})
		end
	end
	return fleetTb
end

-- 检查阵型是否可以读取
function killRaceVoApi:checkTroopGradeLock(troopTb)
	local flag = true
	-- 取配置，当前段位可用的兵池
	local canUseFleetCfg = killRaceCfgVer.troopPoolLimit[self:getNowGrade()]
	-- 先找到船的品级
	-- 再去查是否在可用兵池内
	local level
	local canUse
	for k,v in pairs(troopTb) do
		if v[1] then
			level = tankCfg[v[1]].level -- 几级船
			canUse = false -- 不可用
			for kk,vv in pairs(canUseFleetCfg) do
				if level==vv then
					canUse = true -- 找到，可用
					do break end
				end
			end
			-- 此船限制，不可上阵
			if canUse==false then
				flag = false -- 有一个受限制，则阵型不可读取
				do break end
			end
		end
	end
	return flag
end

-- 获取兵池数据
-- v[1]=舰队id
-- v[2]=舰队数量
-- v[3]=是否锁定: true=锁定，不能上阵
function killRaceVoApi:getTroopPool()
	if self.troopPool==nil then
		self.troopPool = {}
	end
	return self.troopPool
end

-- 是否自动补兵
function killRaceVoApi:checkAutoExchange()
	return (self.isAutoExchange==1 and true or false)
end

-- 获取兵池兑换记录
function killRaceVoApi:getTroopBuyRecordData()
	return self.troopBuyRecordTb 
end

-- 获取最高段位的战斗次数
function killRaceVoApi:getTotalBattleNum()
	return self.totalBattleNum
end

-- 段位变化逻辑处理
-- gives:赠送部队 不为空的时候才需要显示
function killRaceVoApi:gradeChangeHandler(cType,oldGrade,oldQueue,newGrade,newQueue,gives)
	print("gradeChangeHandler",oldGrade,oldQueue,newGrade,newQueue)
	-- 段位无变化
	if cType==1 and newGrade==oldGrade and newQueue==oldQueue then
		do return end
	end
	if cType==1 then -- 显示段位变化小面板
        -- 封装变化数据
		local changeData = {}
        changeData.oldGrade = oldGrade
        changeData.oldQueue = oldQueue
        changeData.newGrade = newGrade
        changeData.newQueue = newQueue
        eventDispatcher:dispatchEvent("killRace.main.refresh",{eType=cType,info=changeData,gives=gives})
	else -- 只刷新主页面数据
        eventDispatcher:dispatchEvent("killRace.main.refresh",{eType=cType})
	end
end

-- 获取段位图标名称
-- grade:大段位
-- queue:小段位用星星显示
function killRaceVoApi:getGradeIcon(grade,queue)
	-- 大段位
	local gradeSp = CCSprite:createWithSpriteFrameName("killRace_grade_icon_"..grade..".png")
	-- 小段位
	if queue and queue>0 and grade~=1 and grade~=5 then
		local defaultStar = CCSprite:createWithSpriteFrameName("killRace_star_icon.png")
		local posTb = G_getIconSequencePosx(2,defaultStar:getContentSize().width,gradeSp:getContentSize().width/2,queue)
		for k=1,queue,1 do
			local starIcon = CCSprite:createWithSpriteFrameName("killRace_star_icon.png")
			starIcon:setAnchorPoint(ccp(0.5,0.5))
			starIcon:setPosition(ccp(posTb[k],defaultStar:getContentSize().height/2+5))
			starIcon:setTag(10+k)
			gradeSp:addChild(starIcon,1)
		end
	end
	return gradeSp
end

-- 获取段位名称
-- grade:大段位
-- queue:小段位用星星显示
function killRaceVoApi:getGradeName(grade,queue)
	local nameStr = ""
	-- 小段位
	if queue and queue>0 and grade~=1 and grade~=5 then
		nameStr = getlocal("killRace_grade_"..grade.."_"..queue)
	else
		nameStr = getlocal("killRace_grade_"..grade)
	end
	return nameStr
end

-- 设置当前的布阵编辑界面
function killRaceVoApi:setEditTroopDialog(td)
	self.editTroopTd = td
end

-- 获取当前的布阵编辑界面
function killRaceVoApi:getEditTroopDialog()
	return self.editTroopTd
end

-- 获取当前兑换需要消耗的舰船数量
function killRaceVoApi:getTroopExchangeCostNum(idx)
	-- 当前第几次,单次兑换时idx=1，意见兑换是idx=1~6
	local exchangeNum = self.troopDayExchange + idx
	-- 兑换比例配置
	local costCfg = killRaceCfg.changeRate
	-- 配置长度
	local costCfgLen = SizeOfTable(costCfg)
	exchangeNum = math.ceil(exchangeNum/killRaceCfg.changeLimit)
	exchangeNum = exchangeNum<=costCfgLen and exchangeNum or costCfgLen
	-- 消耗数量
	local costNum = costCfg[exchangeNum]
	if costNum==nil then
		costNum = costCfg[costCfgLen]
	end
	return costNum
end

--获取第几个阵型的坦克和将领
function killRaceVoApi:getFormationByIndex(index,type)
    local tank={{},{},{},{},{},{}}
    local zoneId=base.curZoneID
    local uid=playerVoApi:getUid()
    local isSaved=false
    if index then
        local key="killRace"..zoneId.."@"..uid.."@"..index
        local valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key)
        if valueStr and valueStr~="" then
            if valueStr then
                if G_Json.decode(valueStr) then
                    tank=G_Json.decode(valueStr)
                    isSaved=true
                end
            end
        end
    end
    return isSaved,tank
end

-- 保存第几个阵型的坦克和将领
function killRaceVoApi:saveFormationByIndex(index,tankTb)
    if index then
        local tank={{},{},{},{},{},{}}
        if tankTb and SizeOfTable(tankTb)>0 then
            tank=tankTb
        end
        local zoneId=base.curZoneID
        local uid=playerVoApi:getUid()
        local key="killRace"..zoneId.."@"..uid.."@"..index
        local valueStr=G_Json.encode(tank)
        CCUserDefault:sharedUserDefault():setStringForKey(key,valueStr)
        CCUserDefault:sharedUserDefault():flush()
    end
end

-- 清空阵型
function killRaceVoApi:clearFormationByIndex(index)
    if index then
        local zoneId=base.curZoneID
        local uid=playerVoApi:getUid()
        local key="killRace"..zoneId.."@"..uid.."@"..index
        local valueStr=""
        CCUserDefault:sharedUserDefault():setStringForKey(key,valueStr)
        CCUserDefault:sharedUserDefault():flush()
    end
end

-- 夺海奇兵开放等级
function killRaceVoApi:getPermitLevel()
	local permitLevel = 10
	if killRaceCfg and killRaceCfg.levelLimit then
		permitLevel = killRaceCfg.levelLimit
	end
	return permitLevel
end

-- 段位排行榜刷新时间戳
function killRaceVoApi:checkCanRequestGradeRank(grade,queue)
	-- local flag = false
	-- -- 一分钟内只能请求一次
	-- if (base.serverTime-self.gradeRankTime)>60 then
	-- 	flag = true
	-- else

	-- end
	-- if flag==true then
	-- 	self:gradeRankListClear()
	-- 	self.gradeRankTime = base.serverTime
	-- end
end

-- 段位排行榜添加数据
function killRaceVoApi:gradeRankListInit(rankData,grade,queue)
	if rankData==nil then
		do return end
	end
	self:gradeRankListClear()
	if self.gradeRankList[grade]==nil then
		self.gradeRankList[grade] = {}
	end
	if queue==nil then
		self.gradeRankList[grade] = rankData
	else
		self.gradeRankList[grade][queue] = rankData
	end
end

-- 段位排行榜获取数据
function killRaceVoApi:gradeRankListGet(grade,queue)
	if queue==nil then
		return self.gradeRankList[grade]
	else
		if self.gradeRankList[grade]==nil then
			self.gradeRankList[grade] = {}
		end
		return self.gradeRankList[grade][queue]
	end
end

-- 段位排行榜清空数据
function killRaceVoApi:gradeRankListClear()
	self.gradeRankList = {}
end

-- 战斗排行榜刷新时间戳
function killRaceVoApi:checkCanRequestBattleRank()
	-- -- 一分钟内只能请求一次
	-- if (base.serverTime-self.battleRankTime)>60 then
	-- 	self:gradeRankListClear()
	-- 	self.gradeRankTime = base.serverTime
	-- 	return true
	-- else
	-- 	return false
	-- end
end

-- 战斗排行榜初始化
-- rankType: 1=击杀榜 2=战损榜
function killRaceVoApi:battleRankListInit(rankData,rankType)
	if rankData==nil then
		do return end
	end
	-- 清空排行榜
	self:battleRankListClear()
	-- 初始化
	self.battleRankList[rankType] = rankData
end

-- 战斗排行榜获取数据
-- rankType: 1=击杀榜 2=战损榜
function killRaceVoApi:battleRankListGet(rankType)
	return self.battleRankList[rankType]
end

-- 战斗排行榜清空数据
function killRaceVoApi:battleRankListClear()
	self.battleRankList = {}
end

--- 获取战报列表
function killRaceVoApi:getBattleRecordList()
	return self.battleRecordList
end

--- 获取战报详情
function killRaceVoApi:getBattleRecordContent(id)
	return self.battleRecordContent[id]
end

-- 重置每日类数据
function killRaceVoApi:resetDailyData()
	self.dayKillNum = 0 -- 当日击杀数
	self.dayResetMarry = 0 -- 当日重置匹配次数
	self.dayVictoryNum = 0 -- 当日胜利次数
	self.dayBattleNum = 0 -- 当日战斗次数
	self.dayMaxContinueVictoryNum = 0 -- 当日最大连胜次数
	self.dayContinueVictoryNum = 0 -- 当前连胜次数(战败就断掉)
	self.dayTroopGiveFlag = 0 -- 每日兵池赠送标记
	self.troopDayExchange = 0 -- 每日兑换的次数
	self.isAutoExchange = 0 -- 自动补兵
end

-- 获取机器人镜像的头像
function killRaceVoApi:getRobotHeadPic(name)
	local firstStr = string.sub(name,1,4)
	if firstStr=="npc_" then
		local robId = string.sub(name,5,string.len(name))
		-- 个位
		local geWei = math.floor(robId%10) + 1
		return 10+geWei
	else
		return tonumber(name)
	end
end

-- 获取机器人镜像名字
function killRaceVoApi:getRobotNameStr(name)
	local firstStr = string.sub(name,1,4)
	if firstStr=="npc_" then
		local robId = string.sub(name,5,string.len(name))
		robId = robId%1000
		-- 个位
		local geWei = math.floor(robId%10) + 1
		-- 十位
		local shiWei = math.floor((robId%100)/10) + 1
		-- 百位
		local baiWei = math.floor(robId/100) + 1
		baiWei = (geWei+shiWei+baiWei)%10 + 1 -- 百位数字容易重复，所以再加一层算法
		local robName = getlocal("alienWeapon_npc_name_1_"..geWei)..getlocal("alienWeapon_npc_name_2_"..shiWei)..getlocal("alienWeapon_npc_name_3_"..baiWei)
		return robName
	else
		return name
	end
end

-- 获取当前上阵部队的总战斗力
function killRaceVoApi:getTroopFight(tType)
	-- 当前上阵部队
	local troopTb = tankVoApi:getTanksTbByType(tType)
	-- 战斗力
	local fight = 0
	for k,v in pairs(troopTb) do
		if v[1] and v[2] and v[2]>0 then
			fight = fight + tonumber(tankCfg[v[1]].fighting)*math.pow(v[2],0.7)
		end
	end
	if math.floor(fight) then
		fight = math.floor(fight)
	end
	return fight
end

-- 获取对手pos位置的舰船id
function killRaceVoApi:getMarryFleetIdByIdx(pos)
	local fleetId = nil
	if self.marryInfo and self.marryInfo.troop then
		fleetId = self.marryInfo.troop[pos]
		if fleetId then
			fleetId = tonumber(RemoveFirstChar(fleetId))
		end
	end
	return fleetId
end

-- 获取推荐克制舰船
function killRaceVoApi:getGoodFleet(posIdx,troopTb)
	-- 对手舰船id
	local targetFleetId = self:getMarryFleetIdByIdx(posIdx)
	-- 对手舰船的级别 比如5级5.5级
	local targetFleetLevel = tankCfg[targetFleetId].level
	-- 对手舰船类型
	local targetFleetType = tonumber(tankCfg[targetFleetId].buffType)
	-- 克制此舰船的type数组
	local goodFleetIdTb = {}
	if targetFleetType then
		-- 遍历克制关系配置，查找所有克制他的舰船
		for k,v in pairs(relativeCfg.attack) do
			if v[targetFleetType]>0 then
				goodFleetIdTb[k]=true
			end
		end
	end
	local buffType = nil
	local fleetLv = nil
	-- 遍历兵池，记录推荐
	for k,v in pairs(troopTb) do
		if v[1] and tankCfg[v[1]] then
			buffType = tonumber(tankCfg[v[1]].buffType)
			fleetLv = tonumber(tankCfg[v[1]].level)
			-- 既克制，也需要级别高
			if goodFleetIdTb[buffType]==true and fleetLv>=targetFleetLevel then
				troopTb[k][3] = true
			end
		end
	end
end

-- 获取本地存储的最近段位
function killRaceVoApi:getLastGrade()
	local retGrade,retQueue = 0,0
    local zoneId=base.curZoneID
    local uid=playerVoApi:getUid()
    local key="killRace_lastGrade"..zoneId.."@"..uid
    local valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key)
    if valueStr and valueStr~="" then
        if valueStr then
            valueStr = tonumber(valueStr)
            -- 最近段位
            retGrade = math.floor(valueStr/10)
	    	retQueue = math.floor(valueStr%10)
        end
    end
    return retGrade,retQueue
end

-- 将最新段位存储到本地保存
function killRaceVoApi:saveLastGrade(grade,queue)
    local zoneId=base.curZoneID
    local uid=playerVoApi:getUid()
    local key="killRace_lastGrade"..zoneId.."@"..uid
    local valueStr=grade*10+queue
    CCUserDefault:sharedUserDefault():setStringForKey(key,valueStr)
    CCUserDefault:sharedUserDefault():flush()
end

-- 获取拼接的天气效果字符串
function killRaceVoApi:getWeatherStr(weatherId)
	local retStr = ""
	local fontStr1 = "" -- 对象
    local fontStr2 = "" -- 属性
    local fontStr3 = "" -- 增加或减少
    local fontStr4 = "" -- 数值(百分比)
    local fleetNameMap = { [1]=getlocal("tanke"),[2]=getlocal("jianjiche"),[4]=getlocal("zixinghuopao"),[8]=getlocal("huojianche"),[15]=getlocal("killRace_all_fleet"), }
    for k,v in pairs(killRaceCfg.weather) do
    	if v.id==weatherId then
	        fontStr1 = fleetNameMap[v.effectType]
	        fontStr2 = getlocal("alien_tech_tree_buff_"..v.attType)
	        if v.attValue<0 then
	            fontStr3 = getlocal("killRace_effect_less")
	            fontStr4 = ((0-v.attValue)*100).."%%"
	        else
	            fontStr3 = getlocal("arena_numAdd")
	            fontStr4 = (v.attValue*100).."%%"
	        end
	        retStr = getlocal("killRace_marrr_weather_effect_"..v.id,{fontStr1,fontStr2,fontStr3,fontStr4})
    		do break end
    	end
    end
    return retStr
end

-------------------- 以下为请求数据接口 --------------------
-- 报名请求
function killRaceVoApi:requestSignUp(callback)
	local function requestCallBack(fn,data)
	    local ret,sData=base:checkServerData(data)
	    if ret==true then
	    	self.isSignUp = 1
	    	-- 清理阵型
	    	for k=1,4 do
	    		self:clearFormationByIndex(k)
	    	end
	    	if callback then
	    		callback()
	    	end
	    end
	end
	socketHelper:killRaceApply(requestCallBack)
end

-- 初始化请求
function killRaceVoApi:requestInitData(callback)
	local function requestCallBack(fn,data)
	    local ret,sData=base:checkServerData(data)
	    if ret==true then
	    	if sData and sData.data then
		    	-- 回调显示赠送部队
	    		if callback then
	    			if sData.data.gives then
			    		callback(sData.data.gives)
			    	else
			    		callback()
			    	end
		    	end
	    	end
	    end
	end
	socketHelper:killRaceInit(requestCallBack,playerVoApi:getPlayerName())
end



-- 匹配请求
function killRaceVoApi:requestMarry(callback,costGems)
	local function requestCallBack(fn,data)
	    local ret,sData=base:checkServerData(data)
	    if ret==true then
		    if costGems and costGems>0 then
			    playerVoApi:setGems(playerVoApi:getGems()-costGems)
		    end
	    	if callback then
	    		callback()
	    	end
	    end
	end
	socketHelper:killRaceMarry(requestCallBack,costGems)
end

-- 兑换舰队
function killRaceVoApi:requestTroopExchange(callback,fleetInfo)
	local function requestCallBack(fn,data)
	    local ret,sData=base:checkServerData(data)
	    if ret==true then
	    	if callback then
	    		callback()
	    	end
	    end
	end
	socketHelper:killRaceExchange(requestCallBack,fleetInfo)
end

-- 战斗匹配
function killRaceVoApi:requestBattle(callback,fleetInfo)
	local oldGrade = self:getNowGrade()
	local oldQueue = self:getNowQueue()
	local oldPoint = self:getNowPoint()
	local oldCoinNum = self:getKCoinNum()
	local function requestCallBack(fn,data)
	    local ret,sData=base:checkServerData(data)
	    if ret==true then
	    	if sData.data~=nil and sData.data.report and SizeOfTable(sData.data.report)>0 then
                local dataTb = {}
                dataTb.data = {}
                dataTb.data.report = sData.data.report
                dataTb.battleType = G_killRace_battleType
                dataTb.killRace = {}
                -- 当前大段位
                dataTb.killRace.grade = self:getNowGrade()
                -- 当前小段位
                dataTb.killRace.queue = self:getNowQueue()
                -- 旧积分
                dataTb.killRace.point = oldPoint
                -- 添加的积分
                dataTb.killRace.addPoint = self:getNowPoint()-oldPoint
                -- 添加的k币
                dataTb.killRace.kcoin = self:getKCoinNum()-oldCoinNum
                -- 本次战斗的战损率
                dataTb.killRace.lossPer = sData.data.dmgrate
                -- 播放战斗
                battleScene:initData(dataTb)
                -- r等于1，则代表胜利
	            if sData.data.report and sData.data.report.r and sData.data.report.r==1 then
			    	-- 段位变化
					if self:getNowGrade()~=oldGrade or (self:getNowGrade()==oldGrade and self:getNowQueue()~=oldQueue) then
						local givesTb = nil
						if sData.data.gives then
							givesTb = sData.data.gives
						end
						self:gradeChangeHandler(1,oldGrade,oldQueue,self:getNowGrade(),self:getNowQueue(),givesTb)
					else
						self:gradeChangeHandler(2)
					end
				else
					self:gradeChangeHandler(2)
	            end
	            if callback then
		    		callback()
		    	end
            end
	    	
	    end
	end
	socketHelper:killRaceBattle(requestCallBack,fleetInfo)
end


-- 夺海奇兵奖励初始化
function killRaceVoApi:requestRewardInit(callback)
	local function requestCallBack(fn,data)
	    local ret,sData=base:checkServerData(data)
	    if ret==true then
	    	if callback then
	    		callback()
	    	end
	    end
	end
	socketHelper:killRaceRewardInit(requestCallBack)
end

-- 夺海奇兵每日奖励领取
function killRaceVoApi:requestDayRewardGet(callback,item)
	local function requestCallBack(fn,data)
	    local ret,sData=base:checkServerData(data)
	    if ret==true then
	    	if callback then
	    		callback()
	    	end
	    end
	end
	socketHelper:killRaceDayRewardGet(requestCallBack,item)
end

-- 夺海奇兵段位奖励领取
function killRaceVoApi:requestGradeRewardGet(callback,grade)
	local function requestCallBack(fn,data)
	    local ret,sData=base:checkServerData(data)
	    if ret==true then
	    	if callback then
	    		callback()
	    	end
	    end
	end
	socketHelper:killRaceGradeRewardGet(requestCallBack,grade)
end

-- 夺海奇兵赛季奖励领取
function killRaceVoApi:requestSeasonRewardGet(callback,grade,queue)
	local function requestCallBack(fn,data)
	    local ret,sData=base:checkServerData(data)
	    if ret==true then
	    	if callback then
	    		callback()
	    	end
	    end
	end
	socketHelper:killRaceSeasonRewardGet(requestCallBack,grade,queue)
end

-- 夺海奇兵商店购买
function killRaceVoApi:requestShopBuy(callback,item,grade)
	local function requestCallBack(fn,data)
	    local ret,sData=base:checkServerData(data)
	    if ret==true then
	    	if callback then
	    		callback()
	    	end
	    end
	end
	socketHelper:killRaceShopBuy(requestCallBack,item,grade)
end

-- 夺海奇兵 购买挑战次数
function killRaceVoApi:requestBuyBattleTimes(callback)
	local function requestCallBack(fn,data)
	    local ret,sData=base:checkServerData(data)
	    if ret==true then
	    	if callback then
	    		callback()
	    	end
	    end
	end
	socketHelper:killRaceBuyBatttleTimes(requestCallBack)
end

-- 夺海奇兵 设置自动补兵
function killRaceVoApi:requestAutoExchange(callback,switch)
	local function requestCallBack(fn,data)
	    local ret,sData=base:checkServerData(data)
	    if ret==true then
	    	self.isAutoExchange = switch
	    	if callback then
	    		callback()
	    	end
	    end
	end
	socketHelper:killRaceAutoExchange(requestCallBack,switch)
end

-- 请求段位排行榜
function killRaceVoApi:requestGradeRank(callback,grade,queue)
	local httpUrl="http://"..base.serverIp.."/tank-server/public/index.php/killrace/ranking/grade"
	-- local reqStr="uid="..playerVoApi:getUid().."&zoneid="..base.curZoneID.."&season="..self:getSeason().."&grade="..grade.."&queue="..queue.."&start="..killRaceVoApi:getSeasonStartTime()
	-- print("httpUrl",httpUrl.."?"..reqStr)
	local reqTb = {uid=playerVoApi:getUid(),zoneid=base.curZoneID,season=self:getSeason(),grade=grade,queue=queue,start=killRaceVoApi:getSeasonStartTime()}
	local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
    	local retData=G_Json.decode(retStr)
    	G_dayin(retData)
    	if retData and retData.ret==0 then
			-- 白金和王者的数据全部都要
			if grade>=4 then
				queue = nil
			end
			self:gradeRankListInit(retData.data.ranking,grade,queue)
			if callback then
				callback()
			end
		end
    end
end

-- 请求战斗排行榜
-- rankType: 1=击杀榜 2=战损榜
function killRaceVoApi:requestBattleRank(callback,rankType)
	local rankStr = "totalkilled"
	if rankType==2 then
		rankStr = "dmgrate"
	end
	local httpUrl="http://"..base.serverIp.."/tank-server/public/index.php/killrace/ranking/"..rankStr
	-- local reqStr="uid="..playerVoApi:getUid().."&zoneid="..base.curZoneID.."&season="..self:getSeason().."&start="..killRaceVoApi:getSeasonStartTime()
	-- print("httpUrl",httpUrl.."?"..reqStr)
	local reqTb = {uid=playerVoApi:getUid(),zoneid=base.curZoneID,season=self:getSeason(),start=killRaceVoApi:getSeasonStartTime()}
	local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
    	local retData=G_Json.decode(retStr)
    	G_dayin(retData)
    	if retData and retData.ret==0 then
    		self:battleRankListInit(retData.data.ranking,rankType)
    		if callback then
				callback()
			end
		end
    end
end

-- 请求兵池兑换记录
function killRaceVoApi:requestTroopExchangeRecord(callback)
	local httpUrl="http://"..base.serverIp.."/tank-server/public/index.php/killrace/report/changelist"
	-- local reqStr="uid="..playerVoApi:getUid().."&zoneid="..base.curZoneID.."&start="..killRaceVoApi:getSeasonStartTime()
	-- print("httpUrl",httpUrl.."?"..reqStr)
	local reqTb = {uid=playerVoApi:getUid(),zoneid=base.curZoneID,start=killRaceVoApi:getSeasonStartTime()}
	local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
    	local retData=G_Json.decode(retStr)
    	G_dayin(retData)
    	if retData and retData.ret==0 then
    		self.troopBuyRecordTb = retData.data.list
    		if callback then
				callback()
			end
		end
    end
end

-- 请求战报列表
function killRaceVoApi:requestBattleRecordList(callback)
	local httpUrl="http://"..base.serverIp.."/tank-server/public/index.php/killrace/report/battlelist"
	-- local reqStr="uid="..playerVoApi:getUid().."&zoneid="..base.curZoneID.."&start="..killRaceVoApi:getSeasonStartTime()
	-- print("httpUrl",httpUrl.."?"..reqStr)
	local reqTb = {uid=playerVoApi:getUid(),zoneid=base.curZoneID,start=killRaceVoApi:getSeasonStartTime()}
	local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
    	local retData=G_Json.decode(retStr)
    	G_dayin(retData)
    	if retData and retData.ret==0 then
    		self.battleRecordList = retData.data.list
    		if callback then
				callback()
			end
		end
    end
end

-- 请求战报详情
function killRaceVoApi:requestBattleRecordContent(callback,id)
	local httpUrl="http://"..base.serverIp.."/tank-server/public/index.php/killrace/report/battledetail"
	-- local reqStr="uid="..playerVoApi:getUid().."&zoneid="..base.curZoneID.."&id="..id.."&start="..killRaceVoApi:getSeasonStartTime()
	-- print("httpUrl",httpUrl.."?"..reqStr)
	local reqTb = {uid=playerVoApi:getUid(),zoneid=base.curZoneID,id=id,start=killRaceVoApi:getSeasonStartTime()}
	local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
    	local retData=G_Json.decode(retStr)
    	G_dayin(retData)
    	if retData and retData.ret==0 then
    		self.battleRecordContent[id] = retData.data.detail
    		if callback then
				callback()
			end
		end
    end
end
-------------------- 以上为请求数据接口 --------------------

-- 夺海奇兵主界面
function killRaceVoApi:showKillRaceDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceDialog"
	local td=killRaceDialog:new()
	local tbArr={}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("killRace_title"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 排行榜
function killRaceVoApi:showRankDialog(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceRankDialog"
	local td=killRaceRankDialog:new(parent)
	local tbArr={getlocal("killRace_rank_tab_1"),getlocal("killRace_rank_tab_2")}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("mainRank"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 战报列表
function killRaceVoApi:showRecordDialog(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceRecordDialog"
	local td=killRaceRecordDialog:new(parent)
	local tbArr={}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("arena_fightRecord"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 战报详情
function killRaceVoApi:showRecordDetailDialog(layerNum,data,chatReport)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceRecordDetailDialog"
	local td=killRaceRecordDetailDialog:new(data,chatReport)
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("fight_content_fight_title"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 兑换商店
function killRaceVoApi:showShopDialog(layerNum,parent)
	if base.mergedShopSwitch == 1 then
        local td = allShopVoApi:showAllPropDialog(layerNum,"race")
    else
		require "luascript/script/game/scene/gamedialog/killRace/killRaceShopDialog"
		local td=killRaceShopDialog:new(parent)
		local tbArr={getlocal("killRace_grade_1"),getlocal("killRace_grade_2"),getlocal("killRace_grade_3"),getlocal("killRace_grade_4"),getlocal("killRace_grade_5")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("market"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
end

-- 部署阵型
function killRaceVoApi:showTroopDialog(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceTroopDialog"
	local td=killRaceTroopDialog:new(parent)
	local tbArr={}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("arrange_name"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 兵池
function killRaceVoApi:showTroopPoolDialog(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceTroopPoolDialog"
	local td=killRaceTroopPoolDialog:new(parent)
	local tbArr={}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("killRace_troop_title"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 补兵记录
function killRaceVoApi:showTroopBuyRecordDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceTroopBuyRecordDialog"
	local td=killRaceTroopBuyRecordDialog:new()
	local tbArr={}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("killRace_troop_buy_record"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 奖励界面
function killRaceVoApi:showRewardDialog(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceRewardDialog"
	local td=killRaceRewardDialog:new(parent)
	local tbArr={getlocal("killRace_reward_daily"),getlocal("killRace_reward_grade"),getlocal("killRace_reward_season")}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("award"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 段位介绍界面
function killRaceVoApi:showGradeInfoDialog(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceGradeInfoDialog"
	local td=killRaceGradeInfoDialog:new(parent)
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("killRace_grade_info_title"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 匹配小面板
function killRaceVoApi:showMarrySmallDialog(layerNum,callback)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceMarrySmallDialog"
	local td=killRaceMarrySmallDialog:new()
	td:init(layerNum,callback)
end

-- 匹配对手的信息面板
function killRaceVoApi:showMarryInfoDialog(layerNum,isShowBtn,parent)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceMarryInfoDialog"
	local td=killRaceMarryInfoDialog:new(isShowBtn,parent)
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("killRace_troop_look_marry"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 相生相克关系小面板
function killRaceVoApi:showMarryKeZhiSmallDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceMarryKeZhiSmallDialog"
	local td=killRaceMarryKeZhiSmallDialog:new()
	td:init(layerNum)
end

-- 补兵小面板
function killRaceVoApi:showTroopExchangeSmallDialog(layerNum,fleetId,callback)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceTroopExchangeSmallDialog"
	local td=killRaceTroopExchangeSmallDialog:new(fleetId)
	td:init(layerNum,callback)
end

-- 段位变化小面板
function killRaceVoApi:showGradeChangeSmallDialog(layerNum,data,callback)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceGradeChangeSmallDialog"
	local td=killRaceGradeChangeSmallDialog:new()
	td:init(layerNum,data,callback)
end

-- 布阵选择舰队小面板
function killRaceVoApi:showSelectFleetSmallDialog(layerNum,callback,posIdx)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceSelectFleetSmallDialog"
	local td=killRaceSelectFleetSmallDialog:new()
	td:init(layerNum,callback,posIdx)
end

-- 阵型小面板
function killRaceVoApi:showTroopFormationSmallDialog(layerNum,callback,layer)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceTroopFormationSmallDialog"
	local td=killRaceTroopFormationSmallDialog:new()
	td:init(layerNum,callback,layer)
end

-- 报名成功小面板
function killRaceVoApi:showKillRaceSignSuccess(layerNum,callback)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceSignSuccessSmallDialog"
	local td=killRaceSignSuccessSmallDialog:new()
	td:init(layerNum,callback)
end

-- 赠送部队小面板
function killRaceVoApi:showKillRaceTroopGiveDialog(layerNum,content,showType)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceTroopGiveSmallDialog"
	local td=killRaceTroopGiveSmallDialog:new()
	td:init(layerNum,content)
end

-- 一键补兵提示确认小面板
function killRaceVoApi:showKillRaceTroopOneKeyDialog(layerNum,fleet,callback)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceTroopOneKeySmallDialog"
	local td=killRaceTroopOneKeySmallDialog:new()
	td:init(layerNum,fleet,callback)
end

-- 战斗结算小面板
function killRaceVoApi:showKillRaceBattleResultDialog(layerNum,data,isVictory,callback)
	require "luascript/script/game/scene/gamedialog/killRace/killRaceBattleResultSmallDialog"
	local td=killRaceBattleResultSmallDialog:new()
	td:init(layerNum,data,isVictory,callback)
end

function killRaceVoApi:tick()
	-- 0点重置每日类数据
	if base.killRaceSwitch==1 then
		if self.initDataTime and self.initDataTime>0 then
			if G_isToday(self.initDataTime)==false then
				self:resetDailyData()
				self.initDataTime = base.serverTime+60
			end
		end
	end
end

-- 是否使用防刷版本
function killRaceVoApi:checkOptOpen()
	return G_checkSwitchOpen("killRaceOpt")
end

function killRaceVoApi:getDailyTaskCfg()
	return self:checkOptOpen() == true and killRaceCfg.dailyTask1 or killRaceCfg.dailyTask
end

function killRaceVoApi:getBuyGemsCost()
	return killRaceCfg.buy[1]
end

function killRaceVoApi:getBuyAddTimes()
	return killRaceCfg.buy[2]
end

function killRaceVoApi:getBattleBuyAddNum()
	return self.battleBuyAddNum
end

function killRaceVoApi:checkCanBuyBattleTimes()
	local times = math.floor(self.battleBuyAddNum / self:getBuyAddTimes())
	if self:checkOptOpen() and times < killRaceCfg.buyLimit then
		return true
	end
	return false
end

-- 获取当前剩余的挑战次数和最大值
function killRaceVoApi:getBattleTimes()
	local max = killRaceCfg.roundLimit + self:getBattleBuyAddNum()
	local cur = max - self:getDayBattleNum()
	return cur, max
end