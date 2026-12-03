-- 军团总动员
acJtzdyVo = activityVo:new()

function acJtzdyVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/jtzdyCfg"
    return nc
end

function acJtzdyVo:updateSpecialData(data)
    if data.cfg then
        self.version = data.cfg
        self.acCfg = jtzdyCfg["cfg"..data.cfg]
        self.appear = self.acCfg.version
    end

    -- 任务列表
    if data.task then
        self.taskList = data.task
    end

    -- 任务次数（上限）
    if data.taskTimes then
        self.taskPropNum = data.taskTimes
    end

    -- 当日购买任务次数
    if data.bt then
        self.buyTaskNum = data.bt
    end

    -- 段位
    if data.stage then
        self.stage = data.stage
    end

    -- 当日购买任务次数
    if data.pScore then
        self.pScore = data.pScore
    end

    -- 当日购买任务次数
    if data.score then
        self.aScore = data.score
    end

    -- 自己军团排名
    if data.rank then
        self.rank = data.rank
    end

    -- 排行榜
    if data.ranklist then
        self.rankList = data.ranklist
    end

    -- 里程碑奖励领取标识
    if data.r then
        self.rewardFlag = data.r
    end

    -- 个人任务完成与放弃的次数 初始化为0
    if data.f then
        self.taskOkTimes = data.f
    end

    -- 军团排行榜实际上榜军团数
    if data.stagenum then
        self.stageHasNum = data.stagenum
    end
end

function acJtzdyVo:clearRankList()
    self.rankList = nil
end