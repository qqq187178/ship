--AI部队的数据模型
aiVo = {}

function aiVo:new(aid, data)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    data=data or {}
    nc.aid = aid --部队id
    nc.id=tonumber(RemoveFirstChar(aid))
    nc.lv = data[1] or 1 --部队等级
    nc.infoTb=AT_getCfgById(nil, aid)
    nc.aiCfg=nc.infoTb.cfg
    nc.name=getlocal(nc.aiCfg.name)
    nc.desc=nc.aiCfg.desc
    nc.icon=nc.aiCfg.icon
    nc.levelList=nc.infoTb.levelList
    nc.strenList=nc.infoTb.strenList

    local iconStr=string.sub(nc.icon, 1,-5)
    nc.infoIcon=iconStr.."_info.png"
    nc.tIcon1=iconStr.."_11.png"
    nc.tIcon2=iconStr.."_22.png"
    nc.icon1=nc.icon
    nc.icon2=nc.levelList.icon2

    -- 默认技能
    nc.qhLv = data[2] or 0 --技能强化等级
    nc.skillId = data[3] or 0 --特殊技能 默认为0 可以洗练
    nc.skills = data[4] or {} --洗练技能列表（从中选择替换特殊技能）"ss1_9"
    nc.defSkillId=nc.strenList.skill
    nc.defSkillCfg=aiTroopsCfg.skillList[nc.defSkillId]

    -- 羁绊
    nc.jbIdTb=nc.levelList.tid
    -- self.jbCfg=aiTroopsCfg.teamEffectList

    return nc
end

-- 获取AI强度
function aiVo:getQD()
    local qd1,qd2,qd3,qd4,qd5=0,0,0,0,0
    if self.aiCfg and self.aiCfg.qiangdu then
        qd1 = self.aiCfg.qiangdu
    end
    if self.levelList and self.levelList.qiangdu then
        qd2=self.levelList.qiangdu[self.lv] or 0
    end
    if self.strenList and self.strenList.qiangdu then
        qd3=self.strenList.qiangdu[self.qhLv] or 0
    end
    if self.defSkillCfg and self.defSkillCfg.skillQiangdu then
        qd4=self.defSkillCfg.skillQiangdu[self.qhLv] or 0
    end
    if self.skillId and aiTroopsCfg.spSkillList[self.skillId] then
        qd5=aiTroopsCfg.spSkillList[self.skillId].spSkillQd or 0
    end
    local qdNum=qd1+qd2+qd3+qd4+qd5
    return qdNum
end

-- 是否达到上限 1级别 2强化 3突破
function aiVo:isMax(type)
    if type==1 and self.lv>=self.levelList.lvLimit then
        return true
    elseif type==2 and self.qhLv>=self.strenList.strenLimit then
        return true
    elseif type==3 and self.aiCfg.tupoNeed==nil then
        return true
    end
    return false
end

-- 获取技能数据 0默认技能 1特殊技能 2/3替换技能
function aiVo:getSkillData(type)
    local skillData={}
    if type==0 then
        skillData.id=self.defSkillId
        skillData.cfg=self.defSkillCfg
        skillData.lv=skillData.cfg.skillLv[self.qhLv] or 0
        local level=skillData.lv==0 and 1 or skillData.lv
        skillData.value=skillData.cfg.value and skillData.cfg.value[level]
        skillData.percent=skillData.cfg.percent and skillData.cfg.percent[level]
        skillData.quality=skillData.cfg.quality[self.qhLv] or 1
    elseif type==1 and self.skillId then
        skillData.id=self.skillId
        skillData.cfg=aiTroopsCfg.spSkillList[skillData.id]
        skillData.lv=skillData.cfg.skillLv
        skillData.value=skillData.cfg.value
        skillData.percent=skillData.cfg.percent
        skillData.quality=skillData.cfg.quality
    elseif type==2 and self.skills[1] then
        skillData.id=self.skills[1]
        skillData.cfg=aiTroopsCfg.spSkillList[skillData.id]
        skillData.lv=skillData.cfg.skillLv
        skillData.value=skillData.cfg.value
        skillData.percent=skillData.cfg.percent
        skillData.quality=skillData.cfg.quality
    elseif type==3 and self.skills[2] then
        skillData.id=self.skills[2]
        skillData.cfg=aiTroopsCfg.spSkillList[skillData.id]
        skillData.lv=skillData.cfg.skillLv
        skillData.value=skillData.cfg.value
        skillData.percent=skillData.cfg.percent
        skillData.quality=skillData.cfg.quality
    end
    
    if skillData.cfg then
        skillData.attType=skillData.cfg.attType
        skillData.shipType=skillData.cfg.shipType
        skillData.qualityNeed=skillData.cfg.qualityNeed
        skillData.aiType=skillData.cfg.aiType
        skillData.round=skillData.cfg.round

        skillData.name=getlocal(skillData.cfg.name).." "..G_LV()..math.max(1,skillData.lv)
        skillData.desc=aiTroopsVoApi:getSkillDesc(skillData)
        return skillData
    else
        return nil
    end
end

function aiVo:getJBData()
    local dataTb={}
    for k,v in pairs(self.jbIdTb) do
        local jbCfg=aiTroopsCfg.teamEffectList[v]
        local minQuality=aiTroopsVoApi:getJbQuality(jbCfg.aiType)

        G_dayin(jbCfg)
        print("......minQuality", minQuality)

        local data1={}
        data1.cfg={}
        data1.cfg.desc=jbCfg.desc1
        data1.cfg.descParm=jbCfg.descParm1
        data1.percent=jbCfg.percent[minQuality-1] or jbCfg.percent[1]
        data1.attType=jbCfg.abilityType

        local data11={}
        data11.cfg={}
        data11.cfg.desc=jbCfg.desc1
        data11.cfg.descParm=jbCfg.descParm1
        data11.percent={"","","","","",""}
        data11.attType=jbCfg.abilityType

        local data2={}
        data2.cfg={}
        data2.cfg.desc=jbCfg.desc2
        data2.cfg.descParm=jbCfg.descParm2
        data2.qualityNeed=jbCfg.qualityNeed[minQuality-1] or jbCfg.qualityNeed[1]
        data2.aiType=jbCfg.aiType

        local desc3=nil
        local desc3Tb={}
        for k,v in pairs(jbCfg.qualityNeed) do
            local data3={}
            data3.cfg={}
            data3.cfg.desc=jbCfg.desc3
            data3.cfg.descParm=jbCfg.descParm3
            data3.qualityNeed=v
            data3.percent=jbCfg.percent[v-1]
            data3.attType=jbCfg.abilityType

            local str=aiTroopsVoApi:getSkillDesc(data3)
            table.insert(desc3Tb, str)
            -- print("aaaaaa........", minQuality, v, str)
            if minQuality==v then
                desc3=str
            end
        end
        
        local desc1=aiTroopsVoApi:getSkillDesc(data1)
        local desc11=aiTroopsVoApi:getSkillDesc(data11)
        local desc2=aiTroopsVoApi:getSkillDesc(data2)
        local color=minQuality>=jbCfg.qualityNeed[1] and G_ColorAiTb[minQuality] or ccc3(150,150,150)
        -- desc3当前羁绊属性说明 desc3Tb所有羁绊属性说明
        table.insert(dataTb, {tid=v, desc1=desc1, desc11=desc11, desc2=desc2, desc3=desc3, desc3Tb=desc3Tb, icon=jbCfg.icon, color=color})
    end
    return dataTb
end


