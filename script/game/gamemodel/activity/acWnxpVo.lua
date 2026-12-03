acWnxpVo = activityVo:new()

function acWnxpVo:new()
    local nc = {}
    setmetatable(nc, self)
    nc.progress=0--收集进度值
    nc.proReTb={}--收集奖励领取状态集合
    nc.taskTb = {}--每日任务完成度和领奖状态集合
    nc.taskTs = 0--每日任务时间戳
    nc.gems=0--累计充值钻石数
    nc.rechargeTb={}--累计充值任务奖励领取状态集合
    nc.selectRewardTb={}--收集进度大奖选择index
    self.__index = self
    return nc
end

function acWnxpVo:updateSpecialData(data)
    if data ~= nil then
        --数据结构
        if data.cfg then
            self.version = data.cfg

            require "luascript/script/config/gameconfig/wnxpCfg"
            self.acCfg = wnxpCfg["cfg"..data.cfg]

            self.appear=self.acCfg.appear
        end

        if data.s and type(data.s) == "number" then

            self.progress=data.s
        end
        if data.t and type(data.t) == "table" then
            self.taskTb=data.t
        end
        if data.rl and type(data.rl) == "table" then
            self.rechargeTb=data.rl
        end
        if data.r and type(data.r) == "number" then
            self.gems = data.r
        end
        if data.g and type(data.g) == "table" then
            self.proReTb = data.g
        end
        if data.last and type(data.last) == "number" then
            self.taskTs = data.last
        end
        if data.cs and type(data.cs) == "table" then
            self.selectRewardTb = data.cs
        end

    end
end