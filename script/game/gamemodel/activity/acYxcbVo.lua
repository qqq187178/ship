-- 活动 元宵城堡
acYxcbVo = activityVo:new()

function acYxcbVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/yxcbCfg"
    return nc
end

function acYxcbVo:updateSpecialData(data)
    if data then

        if data.cfg then
            self.acCfg = yxcbCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
            self.cfg = data.cfg
        end

        if data.land then -- 地图上城堡数据
            self.myLand = data.land
        end

        if data.p1 then 
            self.p1 = data.p1
        end

        if data.p2 then 
            self.p2 = data.p2
        end

        if data.p3 then 
            self.p3 = data.p3
        end

        if data.p4 then 
            self.p4 = data.p4
        end

        if data.gid then -- 灯笼领取到第几个了
            self.gid = data.gid
        end

        if data.idx then -- 宝箱领取到多少级了
            self.idx = data.idx
        end

        if data.pl then -- 已经领取建筑奖励次数
            self.buildRwdNum = data.pl
        end

        if data.ht then -- 已经帮助建造城堡次数
            self.buildHelpNum = data.ht
        end
    end
end

function acYxcbVo:clearGameData()
    self.gameTimes = nil
    self.tempData = nil
    self.resultRwd = nil
    self.gameData = nil
    self.gamePropList = nil
end


