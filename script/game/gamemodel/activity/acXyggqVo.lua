acXyggqVo = activityVo:new()

function acXyggqVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.lastTime = base.serverTime
    require "luascript/script/config/gameconfig/xyggqCfg"
    return nc
end

function acXyggqVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = xyggqCfg["cfg"..data.cfg]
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
       
        if (data.t) then           -- 时间戳
            self.t = data.t
        end

         if (data.c ~= nil) then           -- 代币
            self.c = data.c
        end

        -- "shop": {
        --         "s1": 1 -- s 下标 =1 是购买数量 有没有限购的不会存
        --     },
        if data.shop then
            self.shop = data.shop
        end
     
        --“f”:1 已经使用过免费次数根据t字段来重置免费次数
        if (data.f ~= nil) then          
            self.f = data.f
         elseif self.f == nil then
            self.f = 0
        end

        -- "dice": [ --骰子
        --     5,
        --     5
        -- ],
        if (data.dice ~= nil) then           -- 骰子信息
            self.dice = data.dice
        end

    --    "b": [ --中间亮的格子
    --             6,
    --             7,
    --             8,
    --             9,
    --             10,
    --             11,
    --             12
    --         ],
        if (data.b) then          
            self.b = data.b
        end

        --  "s": { --商店购买记录
        --         "i2": 1
        --     },
        if (data.s) then           --商店购买记录
            self.s = data.s
        end
       
        -- "v": 0,--本轮抽奖次数
        if (data.v ~= nil) then         
            self.v = data.v
        end

         --  "r": 1, --自选奖励的key
        if (data.r ~= nil) then           
            self.r = data.r
        end

        --  "p": [ --已经抽出来的大奖有在奖励池的位置
        --         {},
        --         {},
        --         1
        --     ],
        if (data.p) then
            self.p = data.p
        else
            self.p = {}
        end

        -- "o": 本轮是否已抽过（存在即已抽）
        -- 兼容服务端返回 null(userdata) / 省略字段 的场景，避免残留旧值
        if data.o ~= nil then
            self.o = data.o
        elseif data.v ~= nil and tonumber(data.v) == 0 then
            self.o = nil
        end
    end
end
