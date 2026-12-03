acNyxVo=activityVo:new()
function acNyxVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acNyxVo:updateSpecialData(data)
    if data~=nil then
        if data.cfg then
            require "luascript/script/config/gameconfig/nyxCfg"
            self.acCfg = nyxCfg[data.cfg]
            self.version= self.acCfg.version
        end
        --累计充值天数
        if data.total then
            self.rechargeDays = data.total
        end
        if self.rechargeDays == nil then
            self.rechargeDays = 0
        end
        --累计充值领奖情况
        if data.get then 
            self.rewardTb=data.get
        end
        --上次充值时间戳
        if data.last then 
            self.lastRechargeTs=data.last
        end
        --每日充值奖励
        if data.daily then--{充值天数，领取次数}
            self.dailyReTb=data.daily
        end
        --已补签次数
        if data.sign then
            self.signNum = data.sign
        end
        if self.signNum == 0 then
            self.signNum = 0
        end

    end
end