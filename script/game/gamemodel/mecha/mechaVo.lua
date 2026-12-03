-- 灭世机甲 机甲数据vo
mechaVo={}

function mechaVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.key = nil -- 机甲key
    nc.lv = 0 -- 等级
    nc.part = nil -- 部位激活状态
    nc.partUpgrade = nil -- 部位强化
    nc.talentLv = nil -- 天赋等级
    nc.equipPlan = nil -- 装配的方案id
    nc.curExp = 0 -- 当前经验

    return nc
end

-- 初始化
function mechaVo:initWithData(key, data)
        
    self.key = key

    if data[1] then
        self.lv = data[1]
    end

    if data[2] then
        self.part = data[2]
    end

    if data[3] then
        self.partUpgrade = data[3]
    end

    if data[4] then
        self.equipPlan = data[4]
    end

    if data[5] then
        self.curExp = data[5]
    end

end

function mechaVo:getPlan()
    return self.equipPlan
end

function mechaVo:getPartData()
    return self.partUpgrade
end

function mechaVo:getPartDirectLv(mp,direct)
    local data = self:getPartData()
    local lv = 0
    if data and data[mp] and data[mp][2] and data[mp][2][direct] then
        lv = data[mp][2][direct]
    end
    return lv
end

-- 是否已经进阶
function mechaVo:checkIsGrade(mp)
    local data = self:getPartData()
    local grade = false
    if data and data[mp] and data[mp][1] == 1 then
        grade = true
    end
    return grade
end

function mechaVo:getPartSkillKey(mp)
    return mechaVoApi:getMechaSkillByPage(self.key, mp)
end


