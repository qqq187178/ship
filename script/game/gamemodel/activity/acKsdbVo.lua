acKsdbVo = activityVo:new()

function acKsdbVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.lastTime = base.serverTime
    require "luascript/script/config/gameconfig/ksdbCfg"
    return nc
end

function acKsdbVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = ksdbCfg["cfg"..data.cfg]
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
       
        if (data.t) then           -- 时间戳
            self.t = data.t
        end

        --"c": 1,--买过几次原石。第一次免费一直做累加的
        if (data.c) then           -- 买过几次原石
            self.c = data.c
        end

        -- "se": [
        --         2, --原石等级
        --         4, --需要打磨次数
        --         3 --已打磨次数
        --     ],

        if (data.se) then           -- 石头信息
            self.se = data.se
        end

        --"v": 3,--  钻石打磨次数单次才会技术（打折用的）
        if (data.v) then           -- 积分
            self.v = data.v
        end

        -- "b": {
        --     "i1": 2  --商店够买记录 i后年是商店下标
        -- },
        if (data.b) then           -- 商店够买记录
            self.b = data.b
        end

    end
end
