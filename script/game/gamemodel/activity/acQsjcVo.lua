acQsjcVo = activityVo:new()

function acQsjcVo:new()
    local nc = {
        cgjBet={},--猜冠军已下注数量，{c1:{r16:3}}
        win=nil,--两次猜进球，一次猜冠军，共领取了多少奖励
        G1=nil,
        G2=nil,
    }
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function acQsjcVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            require "luascript/script/config/gameconfig/qsjcCfg"
            self.acCfg = qsjcCfg["cfg"..data.cfg]
        end
        if data.pool then
            self.pool = data.pool
            self.todayInfo = {}
            for k,v in pairs(data.pool) do
                local infos = {}
                for k1,v1 in pairs(v) do
                    local info = {}
                    info.key = k1
                    info.team1 = v1.c[1]
                    info.team2 = v1.c[2]
                    info.result = v1.c[3]
                    info.index = self.acCfg.guessList[k][k1].index
                    info.time = acQsjcVoApi:getGameTime(self.acCfg.guessList[k][k1])
                    info.team1Duzhu = {v1.acProp1[1] or 0,v1.acProp2 and v1.acProp2[1] or 0}
                    info.team2Duzhu = {v1.acProp1[2] or 0,v1.acProp2 and v1.acProp2[2] or 0}
                    info.tieDuzhu = {v1.acProp1[3] or 0,v1.acProp2 and v1.acProp2[3] or 0}
                    info.totalNum = v1.persontime
                    if data.guess then
                        local v2 = data.guess[k][k1]
                        local myRes = v2[1]
                        if myRes == -1 then
                            info.myTeam1Duzhu = {0,0}
                            info.myTeam2Duzhu = {0,0}
                            info.myTieDuzhu = {0,0}
                        end
                        if myRes == 1 then
                            info.myTeam1Duzhu = {v2[2].acProp1 or 0,v2[2].acProp2 or 0}
                            info.myTeam2Duzhu = {0,0}
                            info.myTieDuzhu = {0,0}
                        end
                        if myRes == 2 then
                            info.myTeam1Duzhu = {0,0}
                            info.myTeam2Duzhu = {v2[2].acProp1 or 0,v2[2].acProp2 or 0}
                            info.myTieDuzhu = {0,0}
                        end
                        if myRes == 3 then
                            info.myTeam1Duzhu = {0,0}
                            info.myTeam2Duzhu = {0,0}
                            info.myTieDuzhu = {v2[2].acProp1 or 0,v2[2].acProp2 or 0}
                        end
                    end
                    table.insert(infos,info)
                end
                self.todayInfo[k] = infos
            end
        end
        if data.tomNum then
            self.tomorrowRaceNum = data.tomNum
        end
        if data.days then
            self.todayGroup = data.days
        end
        if data.yesterday then
            self.yestGroup = data.yesterday
        end
        if data.rday then
            self.rday = data.rday  -- 最新领取的第几天球赛奖励
        end

        -- 冠军竞猜
        -- self.times = {1733574653,1733574653,1733574653,1733574653,1733574653,1733574653}
        if data.times then
            self.times = data.times --[1692585476,1692844686,1693190300,1693449509,1693622358,1693449509] 
            --猜进球时间设置：
            --G1:活动开始时间～times[1]
            --G2:times[1]~times[4]
            --猜冠军赔率时间设置：16，8，4，2
            --16:活动开始时间～times[2]
            --8:times[2]~times[3]
            --4:times[3]~times[4]
            --2:times[4]~times[5]
        end
        if data.g1 then
            self.G1 = data.g1
        end
        if data.g2 then
            self.G2 = data.g2
        end
        if data.win then
            self.win = data.win
        end
        if data.w then
            self.cgjBet = data.w
        end

        if data.rlist then
            self.rlist = data.rlist
        end

        if data.gc then
            self.gc = data.gc
        end
        if data.sc then
            self.sc = data.sc
        end
        if data.ws then
            self.ws = data.ws
        end
        if data.WorldCpu then
            self.result = data.WorldCpu
        end
        if data.win then
            self.win = data.win
        end
        if data.wr then
            self.wr = data.wr
        end
        if data.guess then
            self.guess = data.guess

            if acQsjcVoApi and self.todayGroup then
                local preDayTime = G_getWeeTs(base.serverTime)-24*3600 --前一天0点时间戳
                local preDate = os.date("*t", preDayTime)
                local pMonth = preDate.month --前一天月份
                local pDay = preDate.day --前一天几号
                local isOpen = acQsjcVoApi:curDayAlreadyOpenReward() --今天是否到开奖时间了
                -- 检查所有记录
                for k,v in pairs(self.guess) do
                    local fDayIdx = tonumber(RemoveFirstChar(k))
                    local fDate = self.acCfg.guessEDate[fDayIdx]
                    local fMonth = fDate[1]
                    local fDay = fDate[2]
                    -- print("b........", fDayIdx, fMonth, fDay, pMonth, pDay, isOpen)
                    -- 如果比赛是昨天截止的，那么应该今天开奖，检测是否开奖了
                    if pMonth==fMonth and pDay==fDay then
                        if isOpen==false then
                            self.guess[k]=nil
                        end
                    elseif pMonth==fMonth and pDay+1==fDay then
                        -- 如果是今天截止的，直接不开奖
                        self.guess[k]=nil
                    end
                end
            end
        end
    end
end