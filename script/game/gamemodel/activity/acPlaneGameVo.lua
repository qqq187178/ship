acPlaneGameVo=activityVo:new()
function acPlaneGameVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	require "luascript/script/config/gameconfig/planegameCfg"

	nc.acCfg=planegameCfg
    nc.ROAD_WIDTH = 80
	return nc
end

function acPlaneGameVo:updateSpecialData(data)
	if data~=nil then
		if data.bt then
			self.bt=data.bt --每日已购买次数
		end
		if data.ft then
			self.leftNum=data.ft --每日可用次数
		end
		if data.dt then
			self.dt=data.dt --每日零点刷新时间戳
		end
		if data.score then
			self.score=data.score --获得积分
		end
		if data.cid then
			self.cid=data.cid --当前已通关的关卡
		end
		if data.rk then
			self.rk=data.rk --排行榜是否已领奖  大于0：已领奖
		end
		if data.myrank then
			self.myrank=data.myrank -- -1,//未上榜
		end
		if data.task then
			self.task=data.task --每日任务[ [进度, 1已领取], [] ]
		end
		if data.rank then
			self.rank=data.rank --[//自然下标即排名 2000001,//uid "Lala",//昵称 1000//积分
		end


    end
end


