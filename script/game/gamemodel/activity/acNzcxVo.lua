acNzcxVo = activityVo:new()

function acNzcxVo:new()
	local nc={}

	setmetatable(nc,self)
	self.__index=self

	return nc
end

--解析来自服务器的活动配置数据D
function acNzcxVo:updateSpecialData(data)
	if data then
		if data.cfg then
	        self.version = data.cfg
	        require "luascript/script/config/gameconfig/nzcxCfg"
	        self.acCfg = nzcxCfg["cfg"..data.cfg]
	    end

	    if data.history_nzcx_n1 then -- 历史积分
	    	self.scoreSum = data.history_nzcx_n1
	    end

	    if data.nzcx_n1 then -- 当前可用积分
	    	self.score = data.nzcx_n1
	    end

	    if data.shopBuyTimes then -- 商店购买次数
	    	self.shopBuyTimes = data.shopBuyTimes
	    end

	    if data.zglist then -- 直购购买次数
	    	self.zglist = data.zglist
	    end

	    if data.ifreward then -- 直购奖励领取次数
	    	self.ifreward = data.ifreward
	    end

	    if data.optionalReward then -- 直购奖励选择记录
	    	self.optionalReward = data.optionalReward
	    end
	end
end