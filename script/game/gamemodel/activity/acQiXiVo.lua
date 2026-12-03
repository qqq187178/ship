acQiXiVo=activityVo:new()

function acQiXiVo:updateSpecialData(data)

--[[
  活动配置:
  qixi = {
        reward={— 对应奖励
            {p={{p89=1,index=1},{p10=3,index=2}}}, 
            {e={{p6=5,index=1},{p2=10,index=2}}}, 
            {p={{p89=5,index=1}},e={{p3=15,index=2}}}, 
            {e={{f0=2,index=1}},p={{p1=1,index=2}}},
            {p={{p90=2,index=1},{p20=10,index=2}}}, 
        }, 
        cost = {1000,3000,9000,17000,26000}, — 使用掉的钻石数量 
    },

  活动数据：
  v — 活动期间使用掉得钻石数量
  get — 活动期间已领取奖励，{1，3，5}
]]
  if self.cost == nil then
    self.cost = {}
  end
  if data.cost ~= nil then
    self.cost = data.cost
  end

  if self.get == nil then
    self.get = {}
  end

  if data.get then 
    self.get = data.get -- 当天已领奖励
  end
end