acCcmzVo = activityVo:new()

function acCcmzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.lastTime = base.serverTime
    require "luascript/script/config/gameconfig/ccmzCfg"
    return nc
end

function acCcmzVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = ccmzCfg["cfg"..data.cfg]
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

        if self.bl == nil then
            self.bl = 0
        end
        if data.bl ~= nil then -- 补领状态（1 已领）
            self.bl = data.bl
        end
       
        if (data.t) then           -- 时间戳
            self.t = data.t
        end

        if data.level ~= nil then
            self.level = data.level
        end

        if data.bp1 ~= nil then
            self.bp1 = data.bp1
        end

        if data.bprd then
            self.bprd = data.bprd
        end

        --“f”:1 已经使用过免费次数根据t字段来重置免费次数


        if (data.f) then          
            self.f = data.f
        else
            self.f = 0
        end

        -- "task": [
        --         [
        --             0,
        --             0
        --         ],
        --         ],
        if (data.task) then           -- 任务信息
            self.task = data.task
        end

        -- "b": [
        --         0,--开过的0
        --         0,
        --         1,
        --         1,
        --         3,
        --         1,
        --         3,
        --         1,
        --         1
        --     ],
        if (data.b) then           --开过的箱子信息
            self.b = data.b
        end
        --  "s": { --商店购买记录
        --         "i2": 1
        --     },
        if (data.s) then           --商店购买记录
            self.s = data.s
        end
        --"exp": 280, --经验
        if data.exp ~= nil then           --经验
            self.exp = data.exp
        end
        -- "vr": [  --领取特权奖励
        --         21,  --普通到那个档位了
        --         21   --直购后领取的标识
        --     ],
        if (data.vr) then          
            self.vr = data.vr
        end


        if not self.zg then
            self.zg = 0
        end

        if (data.zg) then            -- 直购状态（第几天购买，最后按天数算补领）
            self.zg = data.zg
        end

        -- "v": 0,-- 已使用免费开箱子次数
        if (data.v ~= nil) then            -- 已使用免费开箱子次数
            self.v = data.v
        end
    end
end
