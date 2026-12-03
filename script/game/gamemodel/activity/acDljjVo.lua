acDljjVo = activityVo:new()

function acDljjVo:new(type)
    local nc = {}
    nc.type = type
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/dljjCfg"
    return nc
end

function acDljjVo:updateSpecialData(data)
    if data ~= nil then
        if data.gift then
            self.buyed = data.gift
        end
        if data.loginr then
            self.gotTimes = {}
            for i=1,#dljjCfg.indexList,1 do
                self.gotTimes[i]= 0
            end
            for k,v in pairs(data.loginr) do
                -- self.gotTimes[k] = 0
                for i=1,#v,1 do
                    if v[i] == 1 then
                        self.gotTimes[k] = self.gotTimes[k]+1
                    end
                end
            end
        end
        if data.info and data.info.getflag then
            self.todayGot = data.info.getflag
        end
    end
end

function acDljjVo:canReward()
    if self.todayGot and self.buyed then
        for i=1,#self.buyed,1 do
            if self.buyed[i] == 1 and self.todayGot[i] == 0 and self.gotTimes[i] < dljjCfg.indexList[i].dayMax then
                self.canRewardFlag = true
                return true
            end
        end
    end
    self.canRewardFlag = false
    return false 
end