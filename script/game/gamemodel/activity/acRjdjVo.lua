acRjdjVo = activityVo:new()

function acRjdjVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/rjdjCfg"
    return nc
end

function acRjdjVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = rjdjCfg[data.cfg]
        end

        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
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
            self.d=data.d -- // 第几日(读取任务配置索引)
        end

        if data.gems then
            self.gems=data.gems -- // 当天充值钻石数
        end
    end
end