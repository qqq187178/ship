sioSkill10001Vo={}
function sioSkill10001Vo:new(playerVo, sid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function sioSkill10001Vo:init(cfg)
    self:updateCfg(cfg)
end

function sioSkill10001Vo:updateCfg(cfg)
    self.cfg=cfg
    self.sid=cfg.sid
    self.sType=self.cfg.sType
end

-- 技能升级
function sioSkill10001Vo:skillLevelUp(sCfg)
    self:updateCfg(sCfg)
end
