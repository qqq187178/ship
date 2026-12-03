acJtczylVo = activityVo:new()

function acJtczylVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/jtczylCfg"
    self.atask={{},{},{}}
    return nc
end

function acJtczylVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = jtczylCfg["cfg"..data.cfg]
        end

        if data.gems then
            self.gems=data.gems--个人累计充值
        end
        if data.person then
            self.person=data.person--个人充值领奖进度
        end
        if data.atask then
            self.atask=data.atask--个人领取军团领奖进度
        end
        if data.legion then
            if SizeOfTable(data.legion)<1 then
                self.legion={rnum={{},{},{}}, gold=0, consume=0, pnum=0}
            else
                self.legion=data.legion--军团任务信息
            end
        end
    end
end