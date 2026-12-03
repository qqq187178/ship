acXrdzVo = activityVo:new()

function acXrdzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function acXrdzVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            -- self.acCfg = xrqdCfg["cfg"..data.cfg]
        end
        if data.p1 then
            self.p1 = data.p1
        elseif self.p1 == nil then
            self.p1 = 0
        end
        if data.p2 then
            self.p2 = data.p2
        elseif self.p2 == nil then
            self.p2 = 0
        end

        if data.state then
            self.state = data.state
        end

        if data.yestRank then
            self.yestRank = data.yestRank
        end
        if data.todayRank then
            self.todayRank = data.todayRank
        end
        if data.myYestRank then
            self.myYestrank = data.myYestRank
        elseif self.myYestrank == nil then
            self.myYestrank = 0
        end
        if data.myYestScore then
            self.myYestScore = data.myYestScore
        elseif data.myYestScore == nil then
            self.myYestScore = 0
        end
        if data.myTodayRank then
            self.myTodayRank = data.myTodayRank
        elseif self.myTodayRank == nil then
            self.myTodayRank = 0
        end
        if data.myTodayScore then
            self.myTodayScore= data.myTodayScore
        elseif data.myTodayScore == nil then
            self.myTodayScore = 0
        end
        if data.record then
            self.record = data.record
        end
        if data.curRoom then
            self.curRoom = data.curRoom
        end
        if data.f then
            self.curScore = data.f[tostring(math.floor((base.serverTime-self.st)/86400)+1)]
        elseif self.curScore == nil then
            self.curScore = 0
        end
    end
end