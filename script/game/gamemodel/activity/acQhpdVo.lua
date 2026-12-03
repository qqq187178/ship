acQhpdVo = activityVo:new()

function acQhpdVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/qhpdCfg"
    require "luascript/script/config/gameconfig/zgmatchCfg"
    return nc
end

function acQhpdVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = qhpdCfg["cfg"..data.cfg]
        end

        local buyDay=0 --累计购买天数
        if data.day then
            local tb={}
            for k,v in pairs(data.day) do
                local isBuy=false
                local dayTb={}
                for k2,v2 in pairs(v) do
                    local cfg=self.acCfg.dailyReward[k][k2]
                    table.insert(dayTb, {cfg=cfg, info=v2})
                    if v2[1]>0 then
                        isBuy=true
                    end
                end
                table.insert(tb, dayTb)
                if isBuy==true then
                    buyDay=buyDay+1
                end
            end
            self.buyDay=buyDay
            self.dayTb=tb
        end

        if data.total then
            self.total=data.total
        end

    end
end