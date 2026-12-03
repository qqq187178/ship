acDxwjVo = activityVo:new()

function acDxwjVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/dxwjCfg"
    return nc
end

function acDxwjVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = dxwjCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

        if data.bx then -- 宝箱数据
            self.bx = data.bx
        end
        if data.p then -- 积分
            self.p = data.p
        end
        if data.r then -- 进度奖励领取状态
            self.r = self:formatBoxR(data.r)
        end
        if data.f then -- 剩余免费抽奖次数
            self.f = data.f
        end
        if data.a1 then -- 活动道具
            self.a1 = data.a1
        end
    end
end

function acDxwjVo:formatBoxR(tb)
    local format = {}
    for k, v in pairs(tb) do
        format["b"..v] = 1
    end
    return format
end