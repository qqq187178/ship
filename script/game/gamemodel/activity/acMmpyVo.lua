acMmpyVo = activityVo:new()

function acMmpyVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.lastTime = base.serverTime
    require "luascript/script/config/gameconfig/mmpyCfg"
    self.p1=0
    return nc
end

function acMmpyVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = mmpyCfg["cfg"..data.cfg]
                self.appear = self.acCfg.version
            end
        end

        if self.acCfg then
            --local rd = FormatItem(self.acCfg.activeProp)
            local max = 3--SizeOfTable(rd)
             for k = 1, max do
                local fkey = string.format("p%d", k)
                if data[fkey] then
                    self["mmpy_" ..fkey] = data[fkey]
                end
            end
        end

        if data.t  then --当前关有多少个密码
            self.t=data.t
        end
      
        if (data.info) then         
            self.info = data.info
        end
        -- [ --关卡密码数 收走一个 我这里直接移除
        --         [
        --             1, -- 颜色key
        --             { --后台奖励格式
        --                 "props_p5483": 2
        --             },
        --             { --前台奖励格式
        --                 "p": {
        --                     "p5483": 2
        --                 }
        --             }
        --         ],
        --  ]
        if (data.c) then           --当前第几关
            self.c = data.c
        end

        if (data.r) then           --领取过特权奖励标识
            self.r = data.r
        end

        if (data.v) then           --特权标识  =1有特权 不等于 没有特权
            self.v = data.v
        end

        if (data.rank) then                
            self.rank = data.rank
        end
       
        if (data.task) then                --任务
            self.task = data.task
        end

        if (data.tr) then                --任务领取的数据 limit=-1的我直接task数据直接减了相应的值没做存储大于配置就是能领
            self.tr = data.tr
        end

        if (data.b) then                --任务
            self.b = data.b
        end

        if data.p1 then
            self.p1 = data.p1
        end
        
    end
end


