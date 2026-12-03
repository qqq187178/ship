acXrzzVo = activityVo:new()

function acXrzzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/xrzzCfg"
    return nc
end

function acXrzzVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = xrzzCfg["cfg"..data.cfg]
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

          -- 已经抽奖的次数
        if data.g then
            self.gift = data.g
        end
        -- 当前轮次初始为1
        if data.rd then
            self.rd = data.rd
        end

        -- 自选大奖选择情况 跨轮次清除
        if data.cr1 then
            self.cr1 = data.cr1
        end

        if data.a then
            self.a = data.a
        end
    end
end
