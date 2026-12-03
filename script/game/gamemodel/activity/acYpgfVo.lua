acYpgfVo=activityVo:new()
function acYpgfVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acYpgfVo:updateSpecialData(data)
    if data~=nil then
        if data.cfg then
            require "luascript/script/config/gameconfig/ypgfCfg"
            self.acCfg = ypgfCfg[data.cfg]
            self.version= self.acCfg.version
        end
        --抽奖时间戳
        if data.free then
            self.lotteryTs = data.free
        end
        --玩家当前所在抽奖层
        if data.lv then 
            self.curPool=data.lv
        end
        --玩家累计抽奖次数
        if data.total then 
            self.lotteryNum=data.total
        end
        --玩家累计领取低保奖励次数
        if data.received then
            self.getLotteryReNum=data.received
        end
        --玩家攀登大奖次数
        if data.big then
            self.reachMaxNum = data.big
        end

    end
end