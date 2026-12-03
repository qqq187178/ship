acSlhtVo = activityVo:new()

function acSlhtVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/slhtCfg"
    return nc
end

function acSlhtVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = slhtCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本

        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

        -- 奖励数量
        if data.draw then
            self.draw = data.draw
        end

        -- 选中大奖的下标
        if data.c then
            self.c = data.c
        end

        -- 任务数据
        if data.task then
            self.tk = data.task
        end

        -- 用掉的免费提取次数
        if data.v then
            self.v = data.v
        end

        -- 大奖提取次数
        if data.b then
            self.b = data.b
        end

        -- 线索道具购买次数
        if data.bl then
            self.bnum = data.bl
        elseif data.t and data.t < G_getWeeTs(base.serverTime) then
            self.bnum = 0
        end

        -- 道具
        for i = 1, 4, 1 do
            if data["p"..i] then
                self["p"..i] = data["p"..i]
            end
        end

        -- 格子解锁数据
        if data.box then
            self.box = data.box
        end

        -- 奖励个数
        if data.draw then
            self.draw = data.draw
        end

        if data.t then
            self.t = data.t
        end

        -- 线索累计获得数量
        if data.dn then
            self.dn = data.dn
        end
    end
end
