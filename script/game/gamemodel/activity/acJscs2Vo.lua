acJscs2Vo = activityVo:new()

function acJscs2Vo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.haveData = false
    
    require "luascript/script/config/gameconfig/jscs2Cfg"
    return nc
end

function acJscs2Vo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = jscs2Cfg[data.cfg]
        end

        if data.gems then -- 充值数量
            self.gems = data.gems
            self.haveData = true
        end

        if data.jscs2_p1 then -- 道具数量
            self.jscs2_p1 = data.jscs2_p1
        end

        if data.f then -- 今日免费抽奖次数
            self.f = data.f
        end

        if data.set then -- 选择兑换类型
            self.set = data.set
        end

        if data.task then -- 任务
            self.task = data.task
        end

        if data.get then -- 基础获得布料(不包括翻倍,用于充值翻倍返利)
            self.get = data.get
        end

    end
end