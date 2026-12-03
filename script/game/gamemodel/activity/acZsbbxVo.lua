acZsbbxVo = activityVo:new()

function acZsbbxVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/zsbbxCfg"
    return nc
end

function acZsbbxVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = zsbbxCfg["cfg"..data.cfg]
        end

        if data.task then
            self.task=data.task --// "1"~"8" [任务进度，任务是否已领取]
        end

        if data.s then
            self.s=data.s --// 每日存储钻石以及上限的状况
        end

        if data.dimPercent then
            self.dimPercent=data.dimPercent --// 返利比
        end

        if data.getFlag then
            self.getFlag=data.getFlag --// 是否已经领奖
        end

        if data.totalGem then
            self.totalGem=data.totalGem --// 总共的钻石
        end

    end
end