acMrthlbVo = activityVo:new()

function acMrthlbVo:new(type)
    local nc = {}
    nc.type = type
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/mrthlbCfg"
    require "luascript/script/config/gameconfig/allianceGiftCfg"
    return nc
end

function acMrthlbVo:updateSpecialData(data)
    if data ~= nil then
        if data.version then
            self.version = data.version
            self.acCfg = mrthlbCfg["cfg"..data.version]
        end
        if data.openServerTime then
            self.openServerTime = data.openServerTime-24*60*60--开服时间
        end

        if data.info then
            self.free = data.info.free--免费礼包是否已领取
            self.selectIndex = data.info.selectIndex--选择的将领
            self.record = data.info.record--三个礼包的领取情况 
            self.lb999 = data.info.lb999 -- 打包购买的那个档位购买了没
            -- self.record[1] = 1
            -- self.record[2] = 1
            -- self.record[3] = 1
        end

        if data.allianceBoxLv then
            self.allianceBoxLv = data.allianceBoxLv--军团礼包等级
            if self.allianceBoxLv>allianceGiftCfg.maxLv then
                self.allianceBoxLv=allianceGiftCfg.maxLv
            end
        end

    end
end

function acMrthlbVo:canReward()
    return acMrthlbVoApi:canReward()
end