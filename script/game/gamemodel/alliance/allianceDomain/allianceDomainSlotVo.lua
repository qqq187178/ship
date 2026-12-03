--公海领地建筑升级
allianceDomainSlotVo={}

function allianceDomainSlotVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

--sid:队列ID bid:建筑ID st:开始时间
function allianceDomainSlotVo:initWithData(bid,st,et,slotid)
  self.bid=bid
  self.st=st
  self.et=et
  self.slotid = slotid
end


