acZlcbVo = activityVo:new()

function acZlcbVo:new()
    local nc = {}
    setmetatable(nc,self)
    self.__index = self

    require "luascript/script/config/gameconfig/zlcbCfg"
    return nc
end

function acZlcbVo:updateSpecialData(data)
    if data ~= nil then
        local data1 = data
        USE_PRINT_R = 1
        print_r(data1)
        if data1.cfg then
            self.version = data1.cfg
            self.acCfg = zlcbCfg["cfg"..data1.cfg]
        end
        if data1.rankList then
            self.rankList = data1.rankList
        end
        if data1.item then
            self.myScore = data1.item["props_p6617"]
        end
        if data1.rk_flag then
            self.gotReward = data1.rk_flag > 0
        end
        if data1.myrank then
            self.myRank = data1.myrank
        end
        if data1.et then
            self.endTime = data1.et
        end
    end
end