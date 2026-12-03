AT_TYPE_TROOPS="AT_TYPE_TROOPS" --AI部队
AT_TYPE_SUI="AT_TYPE_SUI" --AI碎片
AT_TYPE_SKILL="AT_TYPE_SKILL" --AI技能
AT_TYPE_SKILL2="AT_TYPE_SKILL2" --AI特殊技能
AT_TYPE_JIBAN="AT_TYPE_JIBAN" --AI羁绊

-- 根据id获得配置数据
function AT_getCfgById(AIType, key)
    -- print("getCfg......", type, key)
   local cfg=nil
   local AType=AIType or AT_TYPE_TROOPS
   local levelList=aiTroopsCfg.levelList
   local strenList=aiTroopsCfg.strenList
    if AType==AT_TYPE_TROOPS then --AI部队
        cfg=aiTroopsCfg.aiList[key]
        levelList=levelList[cfg.type]
        strenList=strenList[cfg.type]

        cfg.name=levelList.name
        cfg.desc=levelList.desc
        cfg.icon=levelList.icon
    elseif AType==AT_TYPE_SUI then --AI碎片
        cfg=aiTroopsCfg.fragment[key]
    elseif AType==AT_TYPE_SKILL then --AI技能
        cfg=aiTroopsCfg.skillList[key]
    elseif AType==AT_TYPE_SKILL2 then --AI特殊技能
        cfg=aiTroopsCfg.spSkillList[key]
    elseif AType==AT_TYPE_JIBAN then --AI羁绊
        cfg=aiTroopsCfg.teamEffectList[key]
    end

    local obj={}
    obj.name=cfg.name
    obj.desc=cfg.desc
    obj.icon=cfg.icon
    obj.cfg=cfg
    obj.levelList=levelList
    obj.strenList=strenList
    return obj
end

-- 获取AI强度
function AT_getQD(key, level, stren, skill)
    return 1
end

-- 获取所有属性
function AT_getAll()
    return {"maxhp","dmg","accuracy","evade","crit","anticrit"}
end
