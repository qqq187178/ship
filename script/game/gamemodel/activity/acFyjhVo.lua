-- 活动 飞鹰计划
acFyjhVo = activityVo:new()

function acFyjhVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/fyjhCfg"
    return nc
end

function acFyjhVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = fyjhCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end
        if data.p1 then
            self.p1 = data.p1
        end
        if data.map then
            self.map = data.map 
        end
        if data.c then
            self.curChapter = data.c 
        end
        if data.v then
            self.myScore = data.v 
        end
        if data.rank then
            self.rankFlag = data.rank
        end
        if data.gid then
            self.curGidTb = data.gid
        end
        if data.open then
            self.curOpenTb = data.open
        end

        -- 后端不传，就说明重置了
        self.passFlag = data.pass

        if data.t then
            self.curOpenNum = data.t
        end
    end
end
