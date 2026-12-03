acQxzzVo = activityVo:new()

function acQxzzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.lastTime = base.serverTime
    require "luascript/script/config/gameconfig/qxzzCfg"
    return nc
end

function acQxzzVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = qxzzCfg["cfg"..data.cfg]
                self.appear = self.acCfg.version
            end
        end

        if self.acCfg then
            --local rd = FormatItem(self.acCfg.activeProp)
            local max = 8--SizeOfTable(rd)
             for k = 1, max do
                local fkey = string.format("p%d", k)
                if data[fkey] then
                    self[fkey] = data[fkey]
                end
            end
        end

        --t 时间戳 f 已使用的免费抽奖次数 每天0点重置为0
        --weapon 武器栏位
        --score 积分
        --rw 排行榜领奖标识
        if (data.t) then           -- 时间戳
            self.t = data.t
        end

        if (data.f) then           -- 已使用的免费抽奖次数
            self.f = data.f
        end

        -- weapon = {"w8","w19","w18"}

        if (data.weapon) then           -- 武器栏位
            self.weapon = data.weapon
        end

        if (data.score) then           -- 积分
            self.score = data.score
        end

        if (data.rw) then           -- 排行榜领奖标识
            self.rw = data.rw
        end
    end
end


