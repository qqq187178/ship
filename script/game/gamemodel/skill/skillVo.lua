skillVo={}
function skillVo:new(sid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.id = sid
    nc.cfg = playerSkillCfg.skillList[sid]
    return nc
end

function skillVo:initWithData(level)
  self.level=level
end