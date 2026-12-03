acRjdj2Vo = activityVo:new()

function acRjdj2Vo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/rjdj2Cfg"
    return nc
end

function acRjdj2Vo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = rjdj2Cfg["cfg"..data.cfg]
        end

        if data.task and data.cfg then
            self.task=data.task --// 任务数据   // 1可领 0不可领  // 1已领 0未领 // 当天充值数
            self.boxState = {"1","1","1","1","1"}--1未完成 2已完成未领取 3已领取
            for k, v in pairs(self.task) do
                if v[1] == 0 then
                    self.boxState[k] = "1"
                else
                    if v[2] == 0 then
                        self.boxState[k] = "2"
                    else
                        self.boxState[k] = "3"
                    end
                end
            end
        end

        if data.d then
            self.d=data.d -- 第几日(读取任务配置索引)
            if self.d > 5 then
                self.d = 5
            end
        end

        if data.vippoints then
            self.points=data.vippoints -- 获得的vip点数
        end
    end
end