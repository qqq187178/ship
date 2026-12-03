acJyndVo = activityVo:new()

function acJyndVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/jyndCfg"
    return nc
end

function acJyndVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = jyndCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end
        -- 当日累计获得的vip点数
        if data.vp then
            self.vp = data.vp
        end
        -- 当日剩余的抽奖次数
        if data.ln then
            self.ln = data.ln
        end
        -- 已经选择的奖励信息
        if data.cr then
            self.selectR = data.cr
        end
        -- 已经抽到的大奖的位置
        if data.nr then
            self.rData = data.nr
        end
        -- 每天抽奖的信息
        if data.l then
            self.l = data.l
        end
    end
end
