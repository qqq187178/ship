acJscsVo = activityVo:new()

function acJscsVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/jscsCfg"
    return nc
end

function acJscsVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = jscsCfg["cfg"..data.cfg]
        end

        if data.n then -- 已经抽奖的次数
            self.n = data.n
        end

        if data.p then -- 进度值
            self.p = data.p
        end

        if data.b then -- 奖励领取
            self.b = data.b
        end

        if data.f then -- 今日已免费抽奖次数
            self.f = data.f
        end

        if data.task then -- 任务
            self.task = data.task
        end

        if data.l then -- 免费抽奖重置时间戳
            self.l = data.l
        end
    end
end