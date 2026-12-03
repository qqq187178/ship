acZcrwVo = activityVo:new()

function acZcrwVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/zcrwCfg"
    return nc
end

function acZcrwVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = zcrwCfg["cfg"..data.cfg]
        end

        if data.box then
            self.box = data.box  -- 宝箱数据(table) 0未领取 1已领取
        end

        if data.s then
            self.s = data.s  -- 分数
        end

        if data.task then
            self.task = data.task -- 任务数据{{{进度， 是否领取 -- 0未领取 1已领取},{进度， 是否领取}},{},{},{}}
        end

    end
end

function acZcrwVo:initRefresh()
    self.needRefresh = true
    self.refresh = false
    self.refreshTs = G_getWeeTs(base.serverTime)+86400
end