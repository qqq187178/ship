acYylmVo = activityVo:new()

function acYylmVo:new()
    local nc = {
        costNum = 0,
        rollData = {},
        drawInfo = {},
        appear = 1
    }
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acYylmVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            local yylm = G_requireLua("config/gameconfig/yylm")
            self.acCfg = yylm[self.version]
            self.appear = self.acCfg.version -- 外观版本
        end

        -- if data._activeCfg then
        --     self.acCfg=data._activeCfg
        --     self.appear = self.acCfg.version -- 外观版本
        -- end

        if data.yylm then
            if data.yylm.v then -- 已投放锦鲤券数量
                self.costNum = data.yylm.v
            end
        end

        if data.ranklist then -- 投放滚动展示数据
            self.rollData = data.ranklist
        end

        if data.rank then -- 获奖名单
            self.drawInfo = data.rank
        end
    end
end