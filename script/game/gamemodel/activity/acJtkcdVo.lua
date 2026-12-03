acJtkcdVo = activityVo:new()

function acJtkcdVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/jtkcdCfg"
    require "luascript/script/config/gameconfig/zgmatchCfg"
    return nc
end

function acJtkcdVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = jtkcdCfg["cfg"..data.cfg]
        end

        if data.task then
            self.task = data.task
        end

        if data.ainfo then    -- "ainfo": [0]    军团分数
            self.ainfo = data.ainfo
        end

        if data.u then   -- 是否升级钻头
            self.u = data.u
        end

        if data.r then   -- 钻井奖励
            self.r = data.r
        end

        if data.s then   -- 个人积分
            self.s = data.s
        end

        if data.rank then -- 军团排行数据
            self.rank = data.rank
        end


    end
end

function acJtkcdVo:initRefresh()
    self.needRefresh = true
    self.refresh = false
    self.refreshTs = G_getWeeTs(base.serverTime)+86400
end