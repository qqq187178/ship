acZjqlVo = activityVo:new()

function acZjqlVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/zjqlCfg"
    return nc
end

function acZjqlVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = zjqlCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end
        if data.task then -- 任务进度
            self.task = data.task
        end
        if data.c then -- 任务重置时间戳
            self.c = data.c
        end
        if data.tr then -- 任务奖励领取次数
            self.tr = data.tr
        end
        if data.l then -- 进度数据
            self.l = data.l
        end
        if data.t then -- 免费抽奖的时间戳
            self.t = data.t
        end
        if data.v then -- 领了几个进度奖励
            self.v = data.v
        end

        self.refreshTs = base.serverTime
    end
end