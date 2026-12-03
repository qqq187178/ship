acTzjhVo = activityVo:new()

function acTzjhVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/tzjhCfg"
    return nc
end

function acTzjhVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = tzjhCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

        -- 派遣信息
        if data.qdata then
            self.qdata = data.qdata
        end

        --道具数量
        for i = 1, 4, 1 do
            if data["b"..i] then
                self["b"..i] = data["b"..i]
            end
        end

        -- 进度
        if data.prog then
            self.prog = data.prog
        end

        -- 进度奖励领取情况
        if data.prd then
            self.prd = data.prd
        end

        -- 加速道具购买次数
        if data.f then
            self.f = data.f
        end

        -- 时间戳
        if data.t then
            self.t = data.t
        end

        -- 加速道具数量
        if data.p1 then
            self.p1 = data.p1
        end

        -- 加速道具购买数量
        if data.f then
            self.f = data.f
        end

        -- 每日奖励
        if data.dw then
            self.dw = data.dw
        end

        -- 礼包
        if data.g1 then
            self.g1 = data.g1
        end
        if data.g2 then
            self.g2 = data.g2
        end
        if data.g3 then
            self.g3 = data.g3
        end
        -- 活跃度
        if data.da then
            self.da = data.da
        end

        -- 任务数据
        if data.tk then
            self.tk = data.tk
        end
    end
end
