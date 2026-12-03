acJsctVo = activityVo:new()

function acJsctVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    require "luascript/script/config/gameconfig/jsctCfg"
    return nc
end

function acJsctVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = jsctCfg["cfg"..data.cfg]
                self.appear = self.acCfg.version
            end
        end

        if self.acCfg then
            local rd = FormatItem(self.acCfg.activeProp)
            local max = SizeOfTable(rd)
             for k = 1, max do
                local fkey = string.format("p%d", k)
                if data[fkey] then
                    self[fkey] = data[fkey]
                end
            end
        end

        if (data.rr) then  -- 沙土奖励领取  0:未领奖  1:已领奖
            self.rr = data.rr
        end
       
        if (data.rl) then         --//兑换次数
            self.rl = data.rl
        end

        if (data.cr) then         --//rewardList中选择的奖励,在p1,p2中索引
            self.cr = data.cr
        end

        if (data.task) then      --[1]任务进度 [2] 领奖次数
            self.task = data.task
        end
    end
end


