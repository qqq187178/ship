allianceSkillVoApi={
    allSkills={},
    skillLockTb={},
}

function allianceSkillVoApi:addAllianceSkill(skillTb)
    if SizeOfTable(self.allSkills)==0 then
        require "luascript/script/game/gamemodel/alliance/allianceSkillVo"
        for k,v in pairs(allianceSkillCfg) do
         local svo=allianceSkillVo:new();
         svo:initWithData(k,0,0)
         self.allSkills[k]=svo
        end
    end
    
    if skillTb~=nil then
        for k,v in pairs(skillTb) do
            local id=tonumber(RemoveFirstChar(k))
            if id then
                self.allSkills[id].level=tonumber(skillTb[k][1])
                self.allSkills[id].exp=tonumber(skillTb[k][2])
            end
        end
    end

end

function allianceSkillVoApi:update(lvTab)

     for k,v in pairs(lvTab) do
          local sVo=self.allSkills[k-100]
          sVo.level=v
     end
end

function allianceSkillVoApi:getAllSkills()
    return self.allSkills;
end

function allianceSkillVoApi:getSkillLvAndExpAndPerById(id)
    local lvCfg=allianceSkillCfg[id]["expRequire"]
    local percent=100;
    local skillLv=tonumber(self.allSkills[id].level)
    local curExp=0
    local curMaxExp=0
    if lvCfg==nil then
        percent=0
        return skillLv,curExp,curMaxExp,percent
    end

    if skillLv<allianceVoApi:getMaxLevel() then
        if tonumber(skillLv)>=1 then
            local skillExp=self.allSkills[id].exp
            curExp=tonumber(skillExp)-tonumber(lvCfg[skillLv])
            curMaxExp=tonumber(lvCfg[skillLv+1])-tonumber(lvCfg[skillLv])
            percent = math.floor(curExp*100/curMaxExp)
        else
            curExp=self.allSkills[id].exp
            curMaxExp=tonumber(lvCfg[1])
            percent = math.floor(curExp*100/curMaxExp)
        end
    else
        local skillExp=self.allSkills[id].exp
        curExp = tonumber(skillExp)-tonumber(lvCfg[skillLv-1])
        curMaxExp = curExp
        percent = math.floor(curExp*100/curMaxExp)
    end

    return skillLv,curExp,curMaxExp,percent
end

function allianceSkillVoApi:clear()
    if self.allSkills~=nil then
        for k,v in pairs(self.allSkills) do
            self.allSkills[k]=nil
        end
        self.allSkills=nil
    end
    self.allSkills={}
end

function allianceSkillVoApi:getSkillMaxLevel()
    local skillLv=0
    -- local allianceMaxLevel=allianceVoApi:getMaxLevel()
    local selfAlliance=allianceVoApi:getSelfAlliance()
    if selfAlliance and selfAlliance.level then
        skillLv=selfAlliance.level
        if skillLv and allianceVoApi:getMaxLevel() and skillLv>=allianceVoApi:getMaxLevel() then
            skillLv=allianceVoApi:getMaxLevel()
        end
    end
    return skillLv
end
function allianceSkillVoApi:getSkillMaxExp(id)
    -- local allianceMaxLevel=allianceVoApi:getMaxLevel()
    local maxExp=0
    local selfAlliance=allianceVoApi:getSelfAlliance()
    if selfAlliance then
        local level=selfAlliance.level+1
        -- if level>=allianceVoApi:getMaxLevel() then
        --     level=allianceVoApi:getMaxLevel()
        -- end 
        maxExp=tonumber(allianceSkillCfg[id]["expRequire"][level])
    end
    return maxExp
end
function allianceSkillVoApi:getSkillLevel(id)
    local level=0
    local sid=tonumber(id)
    for k,v in pairs(self.allSkills) do
        if sid and v and sid==tonumber(v.id) then
            level=v.level
        end
    end
    if level>=self:getSkillMaxLevel() then
        level=self:getSkillMaxLevel()
    end
    return level
end
function allianceSkillVoApi:getSkillExp(id)
    local exp=0
    local sid=tonumber(id)
    for k,v in pairs(self.allSkills) do
        if sid and v and sid==tonumber(v.id) then
            exp=v.exp
        end
    end
    if exp>=self:getSkillMaxExp(sid) then
        exp=self:getSkillMaxExp(sid)
    end
    return exp
end
function allianceSkillVoApi:setSkillExp(id,exp)
    local sid=tonumber(id)
    exp=tonumber(exp)
    for k,v in pairs(self.allSkills) do
        if sid and exp and v and sid==tonumber(v.id) then
            -- if exp>=self:getSkillMaxExp(sid) then
                -- self.allSkills[k].exp=self:getSkillMaxExp(sid)
            -- else
                self.allSkills[k].exp=exp
            -- end
        end
    end
end
function allianceSkillVoApi:setSkillLevel(id,level)
    local sid=tonumber(id)
    level=tonumber(level)
    for k,v in pairs(self.allSkills) do
         if sid and level and v and sid==tonumber(v.id) then
            -- if level >= self:getSkillMaxLevel() then
            --     self.allSkills[k].level=self:getSkillMaxLevel()
            -- else
                self.allSkills[k].level=level
            -- end
         end
    end
end

function allianceSkillVoApi:setSkillLock(data)
    self.skillLockTb=G_dec2Bin(data)
    eventDispatcher:dispatchEvent("allianceSkillDialog.refreshTv")
end

function allianceSkillVoApi:getSillIsLock(sid)
    if tonumber(sid)==99 then
        sid=16
    end
    return self.skillLockTb[sid+1] or 0
end
