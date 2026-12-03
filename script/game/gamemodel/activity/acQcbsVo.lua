acQcbsVo = activityVo:new()

function acQcbsVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acQcbsVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            require("luascript/script/config/gameconfig/qcbsCfg")
            self.acCfg = qcbsCfg["cfg"..data.cfg]
            self.appear=self.acCfg.version
        end
        -- if data._activeCfg then
        --     self.acCfg = data._activeCfg
        -- end

        --七个宝石碎片
        for k = 1, 7 do
            local fkey = string.format("f%d", k)
            if data[fkey] then
                self[fkey] = data[fkey]
            end
        end

        --配置2的宝石  shi上堆shi
        for k = 8, 14 do
            local fkey = string.format("f%d", k)
            if data[fkey] then
                self[fkey] = data[fkey]
            end
        end

        --军团内的交易列表
        --{发起者uid, 发起者昵称, 交换消耗碎片, 交换得到碎片, 交换方uid, 交换方昵称}
        -- data.list = {
        --     -- {9000499, "frdddd0", "f1", "f2", },
        --     {9000500, "frdddd1", "f3", "f4", },
        --     {9000501, "frdddd2", "f5", "f6", },
        --     {9000502, "frdddd3", "f1", "f7", },
        --     {9000503, "frdddd4", "f2", "f6", },
        --     {9000504, "frdddd5", "f4", "f2", },
        -- }
        --list是除自己发起的盟友的交换列表
        if data.list then
            self.myTrade, self.otherTrades = nil, {}
            for k, v in pairs(data.list) do
                if v[1] == playerVoApi:getUid() then
                    self.myTrade = v
                else
                    table.insert(self.otherTrades, v)
                end
            end
        end
        --自己发起交易的数据
        if data.pl and next(data.pl) then
            self.myTrade = data.pl
            self.myTrade = {playerVoApi:getUid(), playerVoApi:getPlayerName(), data.pl[1], data.pl[2], data.pl[3], data.pl[4], data.pl[5]}
        end
        --每日掉落概率增加的行为
        if data.up then
            self.up = data.up
        end
        -- self.myTrade = {"f1", "f2", 0, "", 1}
    end
end