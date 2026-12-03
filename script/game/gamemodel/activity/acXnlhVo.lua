acXnlhVo = activityVo:new()

function acXnlhVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/xnlhCfg"
    return nc
end

function acXnlhVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = xnlhCfg["cfg"..data.cfg]
        end
        if data.nl and data.mylist then
            self.myTeams = {}
            for k,v in pairs(data.nl) do
                local team = {}
                team.boxid = v[8]
                team.teamid = v[3]
                team.curNum = v[4]
                team.myReward = v[2]
                team.leaderReward = v[2]
                team.hasReward = false
                team.got = v[6]>0 and true or false
                team.memList={}
                if data.mylist then
                    for k1,v1 in pairs(data.mylist) do
                        if v1[1][1] == team.teamid then
                            for k2,v2 in pairs(v1) do
                                local member = {}
                                member.name = v2[5]
                                if v2[4] == 0 then
                                    local names = Split(v2[5],"-")
                                    member.name = acXnlhVoApi:getRobotName(tonumber(names[1]),tonumber(names[2]),tonumber(names[3]))
                                end
                                member.h1 = v2[6]
                                member.h2 = v2[7]
                                member.h3 = v2[8]
                                member.gift = {}
                                for i=1,v[4]-1,1 do
                                    local gift = {}
                                    if v2[10][i] == nil or next(v2[10][i]) == nil then
                                        gift.open = 0
                                    else
                                        gift.open = 1
                                        gift.r = v2[10][i]
                                    end
                                    table.insert(member.gift,gift)
                                end
                                table.insert(team.memList,member)
                            end
                        end
                    end
                end
                table.insert(self.myTeams,team)
                G_dayin(team)
            end
        end
    end
end