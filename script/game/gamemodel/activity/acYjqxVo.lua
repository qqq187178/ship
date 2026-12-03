acYjqxVo = activityVo:new()

function acYjqxVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    require "luascript/script/config/gameconfig/yjqxCfg"
    return nc
end

function acYjqxVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = yjqxCfg["cfg"..data.cfg]
                self.appear = self.acCfg.version or 1
            end
        end

        if self.acCfg then
            local rd = FormatItem(self.acCfg.activeProp)
            for k, v in pairs(rd) do
                if data[v.key] then
                    self[v.key] = data[v.key]
                end
            end
        end

        if (data.p) then  -- 奖池中每个奖品获得次数
            self.p = data.p
        end

        if (data.ch) then  -- 0:未充值 1:已充值
            self.ch = data.ch
        end

        if (data.ln) then  -- 累计抽奖次数
            self.ln = data.ln
        end
        
        if (data.r1) then  -- reward1兑换次数
            self.r1 = data.r1
        end

        if (data.pnum) then  -- 历史获得花瓣的总和
            self.pnum = data.pnum
        end

        if (data.r2) then  -- reward1兑换次数
            self.r2 = data.r2
        end

        if (data.rl) then         --//兑换次数
            self.rl = data.rl
        end

        if (data.pn) then         --//全服获得花瓣数
            self.pn = data.pn
        end

        if (data.shop) then      --商店兑换次数
            self.shop = data.shop
        end

        if (data.task) then      --[1]任务进度 [2] 领奖次数
            self.task = data.task
        end
    end
end


