acSirenVoApi={
	
}

function acSirenVoApi:getAcVo()
	return activityVoApi:getActivityVo("siren")
end

function acSirenVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acSirenVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acSirenVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acSirenVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acSirenVoApi:canReward()
	return false
end

function acSirenVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acSirenVoApi:getShowRd()
    local vo=self:getAcVo()
    local cfg=vo.acCfg
    local curCfg=self:getCurLevelCfg()
    

	local rd1=cfg[curCfg.atkPool]
    local tlb1=getlocal("ac_siren_shoRd_title1")

    local rd2=cfg[curCfg.killPool]
    local tlb2=getlocal("ac_siren_shoRd_title2")

    local rd3=cfg[curCfg.luckyPool]
    local tlb3=getlocal("ac_siren_shoRd_title3")

    if vo.isJY==true then
        rd2=cfg[curCfg.NBPool]
        tlb2=getlocal("ac_siren_shoRd_title4")
    end

    local titleTb={tlb1, tlb2, tlb3}
    local rdTb={rd1, rd2, rd3}

    return titleTb,rdTb
end

function acSirenVoApi:getCurBuyCost()
    local vo=self:getAcVo()
    local cfg=vo.acCfg
    if vo.buyNum<cfg.buyLimit then
        return cfg.buyPrice[vo.buyNum+1]
    end
end

function acSirenVoApi:costGold()
    local curCfg=self:getCurLevelCfg()
	return curCfg.luckPrice
end

function acSirenVoApi:getCurLevelCfg()
    local vo=self:getAcVo()
    local cfg=self:getAcVo().acCfg
    local curCfg=cfg.levelList[vo.curlevel]
    return curCfg
end


function acSirenVoApi:setTroopsData(troopsData)
	if troopsData then
		local localData=G_Json.encode(troopsData)
		local dataKey="acMedal@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
		CCUserDefault:sharedUserDefault():setStringForKey(dataKey,localData)
		CCUserDefault:sharedUserDefault():flush()
	end
end

function acSirenVoApi:getTroopsData()
	local tanks={{},{},{},{},{},{}}
	local hero={0,0,0,0,0,0}
	local emblemId=nil
	local planePos=nil
	local equipSkillStr=nil
	local dataKey="acMedal@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local localData=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    if(localData~=nil and localData~="")then
        local troopsDataTab=G_Json.decode(localData)
        if troopsDataTab and type(troopsDataTab)=="table" and troopsDataTab.tanks then
        	tanks=troopsDataTab.tanks
        	if troopsDataTab.hero then
        		hero=troopsDataTab.hero
        	end

        	if troopsDataTab.emblemId then
        		emblemId=troopsDataTab.emblemId
        	end
        	if troopsDataTab.plane then
        		planePos=troopsDataTab.plane
        	end 
        	if troopsDataTab.sequipSkill then
        		equipSkillStr=troopsDataTab.sequipSkill
        	end
        end
    end
    return tanks,hero,emblemId,planePos,equipSkillStr
end

function acSirenVoApi:setMedalFleet(tanks,hero,troopsType,emblemId,planePos,sequipSkill,at,airShipId)
	if tanks then
        for k,v in pairs(tanks) do
            if v and v[1] and v[2] and tonumber(v[2]) then
                local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
                tankVoApi:setTanksByType(troopsType,k,tid,tonumber(v[2]))
            else
                tankVoApi:deleteTanksTbByType(troopsType,k)
            end
        end
    end
    if hero then
        heroVoApi:setAcMedalHeroList(hero)
    end

    if emblemId then
    	superEquipVoApi:setBattleEquip(troopsType,emblemId)
	end
	if planePos then
    	planeVoApi:setBattleEquip(troopsType,planePos)
	end
	if sequipSkill then
        redEquipVoApi:setBattleEquipSkill(troopsType,sequipSkill)
    end
    if at then
        AITroopsFleetVoApi:setAITroopsByType(troopsType, at)
    end
    if airShipId then
        warAirShipTroopsVoApi:setAirShipId(troopsType, airShipId)
    end
end


