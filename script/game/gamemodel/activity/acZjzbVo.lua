acZjzbVo = activityVo:new()

function acZjzbVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/zjzbCfg"
    return nc
end

function acZjzbVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = zjzbCfg["cfg"..data.cfg]
        end
		if data.big then
            self.big=data.big --大奖是否购买 0未购买 1已购买
        end
        if data.p then
            self.p=data.p --进度条
        end
        if data.r then
            self.r=data.r -- 是否领取 0未领取 1已领取
        end
        if data.task then
            self.task=data.task --  任务进度  领取次数
        end

    end
end
