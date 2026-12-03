allianceWar2UserVo={}
function allianceWar2UserVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function allianceWar2UserVo:initWithData(warUserData)
    -- if allianceWarUserTb~=nil and SizeOfTable(allianceWarUserTb)>0 then
    if warUserData and warUserData.useralliancewar and SizeOfTable(warUserData.useralliancewar)>0 then
        local allianceWarUserTb=warUserData.useralliancewar
        if allianceWarUserTb.uid~=nil and allianceWarUserTb.uid==playerVoApi:getUid() then
            self.battle_at=allianceWarUserTb.battle_at
            self.b1=allianceWarUserTb.b1
            self.b2=allianceWarUserTb.b2
            self.b3=allianceWarUserTb.b3
            self.b4=allianceWarUserTb.b4
            self.cdtime_at=allianceWarUserTb.cdtime_at
            self.buff_at=allianceWarUserTb.buff_at
            self.task=allianceWarUserTb.task

            local savedTroops={tanks={{},{},{},{},{},{}},hero={0,0,0,0,0,0},equip=nil}
            if allianceWarUserTb.info then
                local troops=allianceWarUserTb.info.troops
                local hero=allianceWarUserTb.info.hero
                local equipId=allianceWarUserTb.info.equip
                local planePos=allianceWarUserTb.info.plane
                local sequipSkill=allianceWarUserTb.info.sequipSkill
                local at=allianceWarUserTb.info.aitroops
                local airShipId=allianceWarUserTb.info.airship
                local mechaId = allianceWarUserTb.info.mecha
                -- print("allianceWarUserTb.info.troops",allianceWarUserTb.info.troops)
                if troops then
                    for k,v in pairs(troops) do
                        if v and v[1] and v[2] then
                            local id=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
                            local num=tonumber(v[2])
                            tankVoApi:setTanksByType(32,k,id,num)
                        else
                            tankVoApi:deleteTanksTbByType(32,k)
                        end
                    end
                    savedTroops.tanks=G_clone(tankVoApi:getTanksTbByType(32))
                end
                if hero then
                    heroVoApi:setAllianceWar2HeroList(hero)
                    savedTroops.hero=G_clone(hero)
                end
                superEquipVoApi:setBattleEquip(32,equipId)
                savedTroops.equip = equipId
                savedTroops.plane=planePos
                planeVoApi:setBattleEquip(32,planePos)
                savedTroops.sequipSkill=sequipSkill
                redEquipVoApi:setBattleEquipSkill(32,sequipSkill)
                if at then
                    savedTroops.at=G_clone(at)
                    AITroopsFleetVoApi:setAITroopsByType(32, at)
                end
                savedTroops.airship=airShipId
                warAirShipTroopsVoApi:setAirShipId(32, airShipId)

                savedTroops.mecha=mechaId
                allianceWar2VoApi:setSavedTroops(savedTroops)
                if mechaId and mechaId ~= "" then
                    mechaTroopsVoApi:setMechaId(32, mechaId)
                end
            end
        end
    end
end