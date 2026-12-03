acCszxVo = activityVo:new()

function acCszxVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function acCszxVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            require("luascript/script/config/gameconfig/cszxCfg")
            self.acCfg = cszxCfg["cfg"..data.cfg]
        end
        if data.item ~= nil then
            self.cjj = data.item.cszx_p1
        end
        if data.lotteryCount ~= nil then
            self.progress = data.lotteryCount
        end
        if data.fund ~= nil then
            self.buyed = data.fund
            if data.fund[1] > 0 then
                self.openZk = true
            end
            if data.fund[2] > 0 then
                self.unlockBaodi = true
            end
        end
        if data.task ~= nil then
            self.taskList = data.task
        end
        if data.lotteryReward ~= nil then
            self.cjLog = data.lotteryReward
        end
        if data.boxNum ~= nil then
            self.boxNum = data.boxNum
        end
        if data.freeNum ~= nil then
            self.freeNum = data.freeNum
        end
    end
end