acXzzzVo = activityVo:new()

function acXzzzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/xzzzCfg"
    return nc
end

function acXzzzVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = xzzzCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

        -- 抽奖道具
        if data.p1 then
            self.p1 = data.p1
        end

        -- 购买抽奖道具的次数
        if data.bt then
            self.bt = data.bt
        end

        -- 每个区域抽到的奖励次数
        if data.p then
            self.p = data.p
        end

        -- 每个大奖位置选择的奖励信息
        if data.cr then
            self.cr = data.cr
        end

        -- 已经抽奖的次数
        if data.ln then
            self.ln = data.ln
        end

    end
end
