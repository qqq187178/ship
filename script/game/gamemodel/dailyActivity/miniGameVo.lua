miniGameVo=dailyActivityVo:new()
function miniGameVo:new(type)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.type=type

	nc.isFromBackground = false
	nc.isPlaying = false 
	nc.needSyncData = false -- 游戏中收到军团协助后暂时不同步资源,而是记录下来等游戏结束再同步
	
    return nc
end

function miniGameVo:canReward()
	return false
end


function miniGameVo:updateData(data)
	print_r(data,"miniGameVo")

	if data.cfg and data.cfg.rewardTb.pool then -- 奖池
        self.pool = data.cfg.rewardTb.pool
    end

    if data.cfg and data.cfg.rewardTb.achievement then -- 成就配置
        self.achievement = data.cfg.rewardTb.achievement
    end

    if data.cfg and data.cfg.playLimit then -- 每日可玩次数
        self.playLimit = data.cfg.playLimit
    end

    if data.cfg and data.cfg.vipLimit then -- vip加盾等级
        self.vipLimit = data.cfg.vipLimit
    end

    if data.cfg and data.cfg.levelLimit then -- 等级限制
        self.levelLimit = data.cfg.levelLimit
    end

    if data.cfg and data.cfg.itemLimit then -- 金币上限
        self.itemLimit = data.cfg.itemLimit
    end

    if data.info then
    	self.weekHighScore = data.info[1] --本周最高距离
    	self.overPlayer = data.info[2] -- 超过多少百分比的玩家
    	-- self.dayHighScore = data.info[3]
    	self.dayHighScore = data.info[4] -- 今日最高分
    end

    if data.report then -- 排行榜数据
    	self.report = data.report
    end

    if data.report1 then -- 排行榜数据
    	self.report1 = data.report1
    end

    if data.tasklist then -- 成就玩家数据
    	self.tasklist = data.tasklist
    end

    if data.playnum then -- 本日已玩次数
    	base.playnum = data.playnum
    end

    if data.cfg and data.cfg.doubleTime then -- 双倍时间（双倍时间进入游戏则结算时奖励翻倍）
        self.doubleTime = data.cfg.doubleTime
    end
end

function miniGameVo:dispose()
	
end