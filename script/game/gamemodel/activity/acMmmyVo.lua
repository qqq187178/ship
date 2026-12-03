acMmmyVo = activityVo:new()

function acMmmyVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/mmmyCfg"
    return nc
end

function acMmmyVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = mmmyCfg["cfg"..data.cfg]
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
    end
end
