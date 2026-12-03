acWyjzVo = activityVo:new()

function acWyjzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/wyjzCfg"
    return nc
end

function acWyjzVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = wyjzCfg[data.cfg]
        end

        if data.task then -- 任务数据
            self.task = data.task
        end

        if data.rec then -- 接收字图次数
            self.rec = data.rec
        end

        if data.p then -- 代币数量 wyjz_p1~4
            self.p=data.p
            self.p.p1 = data.p.wyjz_p1
            self.p.p2 = data.p.wyjz_p2
            self.p.p3 = data.p.wyjz_p3
            self.p.p4 = data.p.wyjz_p4
        end

        if data.give then -- 赠送字图次数
            self.give = data.give
        end

    end
end