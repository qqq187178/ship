--公海领地建筑基础
allianceDomainVo={}
function allianceDomainVo:new(id,btype)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.id=id
    nc.status=-1  --建筑状态 -1:未解锁 0:未建造 1:正常 2:升级 
    nc.level=0
    nc.upgradePercent=0
    nc.type=btype   --建筑类型  1 主基地  2仓库  3控制台   4铀矿   5天然气   6 炮台
    nc.lastStatus=-1
    nc.sortId=-1

    nc.color = nil
    nc.durable = 0--当前建筑的耐久度
    return nc
end

function allianceDomainVo:initWithData(type,level,status)
    self.type=type
    self.level=level
    self.status=status
    self.lastStatus=status
end

function allianceDomainVo:setColor(color)
    self.color = color
end

function allianceDomainVo:setSortId(sortId)
    self.sortId = sortId
end


--获得耐久力
function allianceDomainVo:getDurable()
    return self.durable
end