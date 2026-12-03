acRcxl2Vo = activityVo:new()

function acRcxl2Vo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/rcxl2Cfg"
    return nc
end

function acRcxl2Vo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = rcxl2Cfg[data.cfg]
        end

        if data.task then
            self.task=data.task --// 任务: 进度、完成次数
        end

        if data.group then
            self.group=data.group --// 任务索引
        end
    end
end