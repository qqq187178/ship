acJwdjVo = activityVo:new()

function acJwdjVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.lastTime = base.serverTime
    require "luascript/script/config/gameconfig/jwdjCfg"
    return nc
end

function acJwdjVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = jwdjCfg["cfg"..data.cfg]
                self.appear = self.acCfg.version
            end
        end

        if self.acCfg then
            --local rd = FormatItem(self.acCfg.activeProp)
            local max = 3--SizeOfTable(rd)
             for k = 1, max do
                local fkey = string.format("p%d", k)
                if data[fkey] then
                    self[fkey] = data[fkey]
                end
            end
        end
        --服务器进度信息
        -- "sr": [
        --         "5231", --进度条
        --         "3" --可以领几次进度奖励
        --     ],

        if data.sr then 
            self.sr=data.sr
        end

        --"t": 0, --是否用了免费次数 用了是当天凌晨时间戳
        if data.t then
            self.t = data.t
        end

        --"c": 33 --充能次数
        if (data.c) then         
            self.c = data.c
        end
        --r": 5, --已经领取过的进度奖励次数
        if data.r then
            self.r = data.r
        end

        --"v": 13, -- 表彰进度条
        if data.v then
            self.v = data.v
        end
    end
end


