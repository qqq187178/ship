-- 军装 数据结构
armyUniformVo={}

function armyUniformVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function armyUniformVo:initWithData(id,data)

	self.id = id -- id 唯一key
	
	self.key = data[1] -- 通用的军装key u111

	self.lv = data[2] -- 等级

	self.randAtt = data[3] -- 随机属性 { rid, attValue } 1:rid=属性key 2:attValue=属性值

	self.isLock = data[4] -- 是否锁定 1=锁定

	self.upLv = data[5] or 0 -- 泰晶聚能等级
	self.upAdv = data[6] or 0 -- 泰晶聚能阶级

	self.equipPos = nil -- 装备位 = planId * 10 + pos 举例：11：方案1的1号位

end

-- 存储装备位
function armyUniformVo:setEquipPos(planId, pos)
	planId = tonumber(planId)
	if self.equipPos == nil then
		self.equipPos = {}
	end
	self.equipPos[planId] = pos
end
