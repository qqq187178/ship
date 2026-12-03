acYhzcVo = activityVo:new()

function acYhzcVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/yhzcCfg"
    return nc
end

function acYhzcVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = yhzcCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end
        -- 活动积分
        if data.p1 then
            self.score = data.p1
        end
        -- 直购列表
        if data.zglist then
            self.buyRecord = data.zglist
        end

        -- 奖励数据
        if data.rewardList then
            self.rewardGotRecord = data.rewardList
        end

        -- 任务数据
        if data.taskList then
            self.task = data.taskList
        end
    end
end
