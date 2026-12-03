acWyhdVo = activityVo:new()

function acWyhdVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/wyhdCfg"
    return nc
end

function acWyhdVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = wyhdCfg[data.cfg]
        end

        if data.ainfo then
            self.totalExp= tonumber(data.ainfo[1]) -- 军团分数
            self.joinNum = tonumber(data.ainfo[2]) --// 参与人数
            self.joinFlag = tonumber(data.ainfo[3])--是否已参与 0未参与 1已参与
        end

        if data.shop then
            self.shop = data.shop
        end

        if data.exp then--捐献经验
            self.exp = data.exp
        end

        if data.con then--贡献值
            self.con = data.con
        end

        if data.rr then
            self.rr = data.rr
        end

        --海域基地维修达到指定级，当前玩家是否领取对应奖励，数据格式{0,1,0,1,1,1,0,0...}  0 未领取 1 已领取
        if data.lvr then
            self.lvReGet=data.lvr
        end

    end
end