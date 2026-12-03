acZnjyVo = activityVo:new()

function acZnjyVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/znjyCfg"
    return nc
end

function acZnjyVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = znjyCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

        if data.task then -- 任务数据
            self.task = data.task
        end

        if data.rec then -- 接收字图次数
            self.rec = data.rec
        end

        if data.p then -- 代币数量 znjy_p1、znjy_p2、znjy_p3、znjy_p4、znjy_p5、p(红包数量)
            self.p = data.p
        end

        if data.give then -- 赠送字图次数
            self.give = data.give
        end
    end
end

-- function acZnjyVo:initRefresh()
--     self.needRefresh = true
--     self.refresh = false
--     self.refreshTs = G_getWeeTs(base.serverTime)+86400
-- end