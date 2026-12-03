acRcxl3Vo = activityVo:new()

function acRcxl3Vo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/rcxl3Cfg"
    return nc
end

function acRcxl3Vo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = rcxl3Cfg[data.cfg]
        end

        if data.shopList then --商店购买次数
            self.shopList = data.shopList
        end

        if data.group then --玩家所属任务群
            self.group = data.group
        end

        if data.task then --任务数据 二维数组
            self.task = data.task
        end

        if data.currency then --当前货币数量
            self.currency = data.currency.rcxl_p1
        end

    end
end