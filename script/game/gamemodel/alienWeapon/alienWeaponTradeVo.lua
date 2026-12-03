alienWeaponTradeVo={} -- 异星武器  护航舰队的vo  一个队列对应一个vo

function alienWeaponTradeVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.id = nil -- 任务id或者掠夺玩家id -- 护航与掠夺需要数据
    nc.st = nil -- 任务开始时间 -- 护航需要数据
    nc.et = nil -- 结束时间 -- 护航需要数据
    nc.color = nil -- 任务的等级 -- 护航与掠夺需要数据
    nc.isRobbed = nil -- 是否被掠夺过
    nc.robber = nil -- 掠夺者名字
    nc.rewardRate = nil -- 奖励倍数
    nc.reward = nil -- 任务奖励 -- 护航与掠夺需要数据
    nc.userInfo = nil -- 玩家基础信息 -- 掠夺需要数据
    nc.troop = nil -- 玩家部队 -- 掠夺需要数据

    return nc
end

function alienWeaponTradeVo:initWithData(param)

	self.id = param.id 
	self.st = param.st 
	self.et = param.et
	self.color = tonumber(param.tid)
	self.isRobbed = param.rob
    self.robber = param.rname or ""
    self.rewardRate = param.rate or 1
    self.reward = param.cr or {}
    self.userInfo = param.userInfo or {}
    self.troop = param.troops or {}
end
