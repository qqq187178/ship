acCwdfsVo = activityVo:new()
function acCwdfsVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/cwdfsCfg"
    return nc
end

function acCwdfsVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = cwdfsCfg["cfg"..data.cfg]
        end

        if data.score then
            self.score=data.score--活动期间累计获得总积分
        end
        if data.point then
            self.point=data.point--当前剩余积分
        end
        if data.step then
            self.step=data.step--完成任务奖励状态
        end
        if data.task then
            self.task=data.task--任务进度
        end
        if data.bigrd then
            self.bigrd=data.bigrd--大奖状态
        end
    end
end
