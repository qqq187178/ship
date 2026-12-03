-- 活动 据点攻防
acJdgfVo = activityVo:new()

function acJdgfVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/jdgfCfg"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJdgfCfg"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJdgfMapItem"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJdgfTouchManager"

    return nc
end

function acJdgfVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = jdgfCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end

        if self.level == nil then
            self.level = 0
        end

        if self.acCfg then
            local max = 4
             for k = 1, max do
                local fkey = string.format("p%d", k)
                if data[fkey] then
                    self[fkey] = data[fkey]
                end
            end
        end
        
        if data.level then         --已通关的关卡
            self.level = data.level
        end
    --     "levelData": {--在进入关卡和结束关卡的时候会重置
    --     "total": 1,--关卡内道具总使用数量
    --     "p1": 1--道具使用数量 按pid记
    -- },
        if data.levelData then
            self.levelData = data.levelData
        end
        --"f": 1,--购买入场的次数
        if data.f then
            self.f = data.f
        end
     
        --rd": 2, --已经领取的关卡奖励
        if data.rd then
            self.rd = data.rd
        end

        --"bp1": 1,--钻石奖励的标示 直购奖励的字段是bp2
        if data.bp1 then
            self.bp1 = data.bp1
        end

        --"bp2": 1,--钻石奖励的标示 直购奖励的字段是bp2
        if data.bp2 then
            self.bp2 = data.bp2
        end

        -- "bprd": [--战令奖励领取情况 第三位是直购解锁的高级奖励
        --         2,--普通奖励   值为领取到的关卡ID
        --         2--钻石解锁的奖励
        --     ],
        if data.bprd then
            self.bprd = data.bprd
        end
        
        --"ct": 104,--入场次数
        if data.ct then
            self.ct = data.ct
        end
    end
end
