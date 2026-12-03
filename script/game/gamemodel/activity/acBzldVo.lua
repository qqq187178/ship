acBzldVo = activityVo:new()

function acBzldVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.lastTime = base.serverTime
    require "luascript/script/config/gameconfig/bzldCfg"
    return nc
end

function acBzldVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = bzldCfg["cfg"..data.cfg]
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

        if data.bl  then -- 补领状态（1 已领）
            self.bl=data.bl
        end
      
        if (data.info) then         
            self.info = data.info
        end
    --    "task":[  -- 任务
    --             [
    --                 1,  -- 完成次数
    --                 1  -- 领取状态（1 已领取单倍，2 双倍）
    --             ],
    --         ]

        if (data.task) then                --任务
            self.task = data.task
        end

        --  "br":[  -- 购买次数（不等等级不同）
        --         7,  -- 雷达一级已购买次数
        --         0,
        --         0,
        --         0,
        --         0
        --     ],

        if (data.br) then          
            self.br = data.br
        end

        if (data.dl) then           -- 登录时间（判断登录任务）
            self.dl = data.dl
        end

        if not self.lvl then
            self.lvl = 1
        end

        if (data.lvl) then           -- 雷达等级
            self.lvl = data.lvl
        end

         if not self.zg then
            self.zg = 0
        end

        if (data.zg) then            -- 直购状态（第几天购买，最后按天数算补领）
            self.zg = data.zg
        end
    end
end


