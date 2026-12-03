acHdlzVo = activityVo:new()

function acHdlzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/hdlzCfg"
    return nc
end

function acHdlzVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = hdlzCfg["cfg"..data.cfg]
            self.appear = self.acCfg.appear
        end
		if data.p then
            self.p=data.p --当前进度
        end
        if data.n then
            self.n=data.n --完成轮次
        end
        if data.task then
            self.task=data.task --任务
        end
        if data.hdlz_a1 then
            self.hdlz_a1=data.hdlz_a1 --代币数量
        end
        if data.p then
            self.p=data.p --当前进度
        end
        if data.p then
            self.p=data.p --当前进度
        end

    end
end