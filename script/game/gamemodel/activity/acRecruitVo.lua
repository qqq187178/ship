acRecruitVo = activityVo:new()

function acRecruitVo:new(type)
    local nc = {}
    nc.type = type
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/recruitCfg"
    self.acCfg = recruitCfg
    self.find = {}
    self.cal={}
    self.info={}
    self.refuse=0
    self.agree=1
    return nc
end

function acRecruitVo:updateSpecialData(data)
    if data ~= nil then

        if data.task1 then
            self.task1=data.task1
        end
        if data.task2 then
            self.task2=data.task2
        end
        if data.shop then
            self.exc=data.shop
        end
        if data.score then
            self.jf=data.score --总积分
        end
        if data.refuse then
            self.refuse=data.refuse--拒绝次数
        end
        if data.agree then
            self.agree=data.agree
        end
        if data.find then
            self.find=data.find
        end
        if data.cal then
            self.cal=data.cal
        end
        if data.info then
            self.info=data.info
        end
        
    end
end

function acRecruitVo:canReward()
    return false
end

function acRecruitVo:dispose()
end