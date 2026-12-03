acYlbdVo = activityVo:new()

function acYlbdVo:new()
    local nc = {
        troopsType = G_FIGHT_TYPE_YLBD,
    }
    setmetatable(nc, self)
    self.__index = self
    require "luascript/script/config/gameconfig/ylbdCfg"
    return nc
end

function acYlbdVo:updateSpecialData(sData)
    if sData and sData.cfg then
        self.version = sData.cfg
        self.acCfg = ylbdCfg["cfg"..sData.cfg]
        self.appear = self.acCfg.version -- 外观版本
    end

    local data = sData.ylbd
    if data ~= nil then

        if data.energy then -- 兵力值
            self.energy = data.energy
        end

        if data.be then -- 购买兵力次数
            self.be = data.be
        end

        if data.energycd then -- 上一次兵力值恢复的时间
            self.energycd = data.energycd
        end

        if data.ba then -- 当前boss已经购买了几次进攻次数
            self.buyTime = data.ba
        end

        if data.tinfo then -- 预设部队信息
            local atkTroop = data.tinfo
            self.atkTroop = atkTroop
            if atkTroop then
                -- 先清空之前设置的相关部队信息
                heroVoApi:deleteHeroTroopsByType(self.troopsType)
                tankVoApi:clearTanksTbByType(self.troopsType)
                planeVoApi:setBattleEquip(self.troopsType)
                superEquipVoApi:setBattleEquip(self.troopsType)
                AITroopsFleetVoApi:deleteAITroopsByType(self.troopsType)
                redEquipVoApi:clearBattleEquipSkill(self.troopsType)

                if atkTroop.f then
                    for k,v in pairs(atkTroop.f) do
                        if v and v[1] and v[2] then
                            local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
                            local num=tonumber(v[2])
                            tankVoApi:setTanksByType(self.troopsType,k,tid,num)
                        else
                            tankVoApi:deleteTanksTbByType(self.troopsType,k)
                        end
                    end
                end
                if atkTroop.h then
                    heroVoApi:setHeroTroopsByType(self.troopsType, atkTroop.h)
                end
                if atkTroop.e then
                    superEquipVoApi:setBattleEquip(self.troopsType,atkTroop.e)
                end
                if atkTroop.p then
                    planeVoApi:setBattleEquip(self.troopsType,atkTroop.p)
                end
                if atkTroop.s then
                    redEquipVoApi:setBattleEquipSkill(self.troopsType,atkTroop.s)
                end
                if atkTroop.ai then
                    AITroopsFleetVoApi:setAITroopsByType(self.troopsType, atkTroop.ai)
                end

                local tempData = {airship=atkTroop.a, mecha=atkTroop.m}
                GF_setTroops(self.troopsType, tempData)
            end
        end

        if data.ms then -- 当前自己搜索的boss
            self.selfBoss = data.ms
        else
            self.selfBoss = nil
        end

        if data.yl1 then -- 成就任务
            self.yl1 = data.yl1
        end

        if data.yl2 then -- 成就任务
            self.yl2 = data.yl2
        end

        for i = 1, 999, 1 do -- 活动道具
            if data["a"..i] then
                self["a"..i] = data["a"..i]
            end
        end

        if data.lv then -- 召唤怪等级
            self.bLv = data.lv
        end

        if data.p then -- 个人伤害
            self.personHurt = data.p
        end

        if data.g then -- 个人贡献
            self.personCon = data.g
        end

        if data.allianceInfo then -- 登录接口里的军团数据
            local aData = data.allianceInfo
            if aData then
                self.bInfo = nil
                self.p = nil
                self.allianceDmg = nil
                
                if aData.boss then
                    self.bInfo = aData.boss
                end
                if aData.dmg then
                    self.allianceDmg = aData.dmg
                end
                if aData.point then -- 贡献值
                    self.p = aData.point
                end
            end
        end
    end
    local allianceData = sData.allianceInfo
    if allianceData then
        self.bInfo = nil
        self.p = nil
        self.allianceDmg = nil
        
        if allianceData.boss then
            self.bInfo = allianceData.boss
        end
        if allianceData.dmg then
            self.allianceDmg = allianceData.dmg
        end
        if allianceData.point then -- 贡献值
            self.p = allianceData.point
        end
    end

    if sData and sData.invite then
        self.invite = sData.invite
    end

    if sData and sData.bossrank then -- 当前boss的伤害排行
        self.bossrank = sData.bossrank
    end

    if sData and sData.gRank then -- 贡献排行
        self.gRank = sData.gRank
    end
end

-- 清空当前boss的伤害排行
function acYlbdVo:clearCurRank()
    self.bossrank = {}
end

-- -- 重置进攻次数
-- function acYlbdVo:resetAttackNum(num)
--     local attProp = FormatItem(self.acCfg."acProp1")[1]
--     self["a"..i] = num
-- end