acBattleRoadVo=activityVo:new()

function acBattleRoadVo:updateSpecialData(data)

--[[
  活动配置:
  reward={id = 1, num=1,reward={}}—id 唯一标识  num为攻打次数，reward为对应的奖励
  活动数据：
  c — 当天攻打次数，格式：3
  t—当天0点时间戳
  v—活动期间总共的次数，格式：12
  get—当天已领奖次数，格式：{1,2,5} — 需要新加
]]

	if data.get then 
		self.get = data.get -- 当天已领奖励
	end

  if G_isToday(self.t) == true then
     self.refreshTs = G_getWeeTs(self.t)+86400  -- 刷新时间（比如排行结束时间，可能与st 或 et 有关系 ，所以有可能写到updateData里)
  else
     self.t = G_getWeeTs(base.serverTime)
     self.c = 0
     self.get = {}
     self.refreshTs = G_getWeeTs(base.serverTime)+86400  -- 刷新时间（比如排行结束时间，可能与st 或 et 有关系 ，所以有可能写到updateData里)
  end
  self.refresh = false --排行榜结束排名后是否已刷新过数据
end

function acBattleRoadVo:initRefresh()
    self.needRefresh = true -- 排行榜结束排名后是否需要刷新数据（比如排行结束后）   这里是从前一天到第二天时需要刷新数据
end