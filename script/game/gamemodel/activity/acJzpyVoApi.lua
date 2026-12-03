acJzpyVoApi={

}
function acJzpyVoApi:getAcVo()
	return activityVoApi:getActivityVo("jzpy")
end

function acJzpyVoApi:getCfg()
	require "luascript/script/config/gameconfig/jzpyCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return jzpyCfg.cfg1
	end
end

function acJzpyVoApi:getTopJpg()
	return "public/acJzpy/ac_jzpy_banner_"..self:getCfg().func..".jpg"
end

function acJzpyVoApi:getSelectPic()
	local bRet = "ac_jzpy_add_"..self:getCfg().func..".png"
	return bRet
end

function acJzpyVoApi:getInfoStrKey()
	return "ac_jzpy_info_"..self:getCfg().func.."_"
end

function acJzpyVoApi:getAcIcon()
	return "ac_jzpy_icon_"..self:getCfg().func..".png"
end

function acJzpyVoApi:getBuyPromptStr()
	return getlocal("ac_jzpy_task_init1_"..self:getCfg().func)
end

function acJzpyVoApi:getDescStr()
	return getlocal("ac_jzpy_selectDesc_"..self:getCfg().func)
end

function acJzpyVoApi:getNowLevel(curSelect)
	local cfg = self:getCfg()
	local bRet = 0
	if cfg.func == "aweapon" then
        bRet = alienWeaponVoApi.weaponBag[curSelect].sLv
    elseif cfg.func == "badge" then
        bRet = acJzpyVoApi:getFirstMedalsByType(curSelect).lv
    elseif cfg.func == "hero" then
    	bRet = heroVoApi:getHeroLevel(curSelect)
	elseif cfg.func == "adjutant" then
		local equipFlag, aInfo = heroAdjutantVoApi:getAdjMaxLv(curSelect)
		bRet = aInfo[4] or 0
	elseif cfg.func == "aitroops" then
		local ownFlag, aiInfo = aiTroopsVoApi:checkHasOwnAI(curSelect)
		bRet = aiInfo and aiInfo.lv or 0
	elseif cfg.func == "airship" then
		-- local ownFlag, aiInfo = aiTroopsVoApi:checkHasOwnAI(curSelect)
		-- bRet = aiInfo and aiInfo.lv or 0
		bRet = warAirShipVoApi:getNumByPid(curSelect)
	elseif cfg.func == "minister" then
		local vo = heroMinisterVoApi:getMinisterVoByMid(curSelect)
		bRet = vo ~= nil and vo.starNum or 0
	elseif cfg.func == "component" then
		local tpos = tonumber(string.sub(curSelect, 2, 2))
		local tVo = tacticalVoApi:getTacticalVoByPos(1)
		bRet = tVo ~= nil and tVo:getLevel() or 0
    end
    return bRet
end

function acJzpyVoApi:gotoHandler(layerNum)
	local cfg = self:getCfg()
	if cfg.func == "aweapon" then
        alienWeaponVoApi:showAlienWeaponMainDialog(layerNum,0,false)
    elseif cfg.func == "badge" then
        medalVoApi:showMedalDialog(layerNum)
    elseif cfg.func == "hero" then
    	G_goToDialog("hu",layerNum,true)
	elseif cfg.func == "adjutant" then
		G_goToDialog2("heroAdjutant",layerNum,true)
	elseif cfg.func == "aitroops" then
		G_goToDialog("as",layerNum,true)
	elseif cfg.func == "airship" then
		G_goToDialog("ft5",layerNum,true)
	elseif cfg.func == "minister" then
		G_goToDialog("ms_minister",layerNum,true)
	elseif cfg.func == "component" then
		G_goToDialog2New("component",layerNum,true)
    end
end

-- 选择目标时获取可选的列表
function acJzpyVoApi:getCanSelectList()
	local cfg = self:getCfg()
	local bRet = G_clone(cfg.chooseList)
    local sortFunc = function(a,b)
    	local aHasFlag, bHasFlag = false, false
    	if cfg.func == "aweapon" then
    		aHasFlag = alienWeaponVoApi:getWeaponVoById(a.aid) ~= nil
    		bHasFlag = alienWeaponVoApi:getWeaponVoById(b.aid) ~= nil
    	elseif cfg.func == "badge" then
    		aHasFlag = medalVoApi:checkIfGetByCfgId(a.aid)
        	bHasFlag = medalVoApi:checkIfGetByCfgId(b.aid)
        elseif cfg.func == "hero" then
        	aHasFlag = heroVoApi:isExistHero({hid=a.aid})
        	bHasFlag = heroVoApi:isExistHero({hid=b.aid})
		elseif cfg.func == "adjutant" then
			aHasFlag = heroAdjutantVoApi:getAdjMaxLv(a.aid) == true
			bHasFlag = heroAdjutantVoApi:getAdjMaxLv(b.aid) == true
		elseif cfg.func == "aitroops" then
			aHasFlag = aiTroopsVoApi:checkHasOwnAI(a.aid) == true
			bHasFlag = aiTroopsVoApi:checkHasOwnAI(b.aid) == true
		elseif cfg.func == "airship" then
			aHasFlag = warAirShipVoApi:getNumByPid(a.aid) > 0
			bHasFlag = warAirShipVoApi:getNumByPid(b.aid) > 0
		elseif cfg.func == "minister" then
			aHasFlag = heroMinisterVoApi:getMinisterVoByMid(a.aid).isHave
			bHasFlag = heroMinisterVoApi:getMinisterVoByMid(b.aid).isHave
        end
        if aHasFlag == true and bHasFlag == false then
            return true
        end
        if bHasFlag == true and aHasFlag == false then
            return false
        end
        return a.index < b.index
    end
    table.sort(bRet,sortFunc)
    if cfg.func == "badge" then
        bRet = acJzpyVoApi:getMedalCanSelectList(bRet)
    end

	if cfg.func == "component" then
        bRet = acJzpyVoApi:getComponentCanSelectList(bRet)
    end

    return bRet
end

function acJzpyVoApi:getFuncVo(param)
	local cfg = acJzpyVoApi:getCfg()
    if cfg.func == "aweapon" then
        return alienWeaponVoApi:getWeaponVoById(param.aid)
    elseif cfg.func == "badge" then
        return medalVoApi:getMedalVoById(param.id)
    elseif cfg.func == "hero" then
        return heroVoApi:getHeroByHid(param.aid)
	elseif cfg.func == "adjutant" then
		local equipFlag, aInfo = heroAdjutantVoApi:getAdjMaxLv(param.aid)
		return aInfo
	elseif cfg.func == "aitroops" then
		local ownFlag, aiInfo = aiTroopsVoApi:checkHasOwnAI(param.aid)
		return aiInfo
    elseif cfg.func == "airship" then
		if warAirShipVoApi:getNumByPid(param.aid) == 0 then
			return nil
		else
			return param
		end
	elseif cfg.func == "minister" then
		local vo = heroMinisterVoApi:getMinisterVoByMid(param.aid)
		if vo and vo.isHave then
			return vo
		else
			return nil
		end
	elseif cfg.func == "component" then
		local able = tacticalVoApi:getTacticalIsAssembleById(param.aid)
		if not able then
			return nil
		else
			return able 
		end
    end
end

-- 获取某一类型排名第一的徽章（按等级排列）
function acJzpyVoApi:getFirstMedalsByType(mType)
	local tb = medalVoApi:getMedalsByType(mType)
	return tb[1]
end

function acJzpyVoApi:getMedalCanSelectList(tb)
	local bRet = {}
	for k,v in pairs(tb) do
		local vo = self:getFirstMedalsByType(v.aid)
		if vo then
			vo.aid = vo.mtype
		else
			vo = {}
			vo.aid = v.aid
			vo.mtype = vo.aid
		end
		table.insert(bRet,vo)
	end
	return bRet
end

--极致培养版本8
function acJzpyVoApi:getComponentCanSelectList(tb)
	local tempChipCfg = {}
	local tempChooseList = {}
	local cfg= self:getCfg()
	for key, value in pairs(cfg.chooseList) do
		tempChooseList[value.aid] = value
	end

	for key, value in pairs(componentCfg.chip) do
		if tempChipCfg[value.position] == nil then
			tempChipCfg[value.position] = {}
		end
		table.insert(tempChipCfg[value.position],key)
	end

	for key, value in pairs(tempChipCfg) do
		table.sort(value, function(a, b)
            return tonumber(string.sub(a, 2)) < tonumber(string.sub(b, 2))
        end)
	end

	local bRet = {}
	local arr = {"a","b","c","d","e","f"}
	for i=1,6 do
		local data = tacticalVoApi:getTacticalVoByPos(i)
		if data then
			for key, value in pairs(data.chipTb) do
				if value ~= 0  then
					if tempChooseList[value] then
						table.insert(bRet,tempChooseList[value])
					end
				elseif value == 0 then
					local kk = tempChipCfg[arr[i] .. key][1]
					if kk and tempChooseList[kk] then
						table.insert(bRet,tempChooseList[kk])
					end
				end
			end
		end
	end
	return bRet
end

function acJzpyVoApi:getSelectName(aid)
	if self:getCfg().func == "aweapon" then
		return getlocal("alienWeapon_name_"..aid)
	elseif self:getCfg().func == "badge" then
		return medalVoApi:getMedalNameByType(aid)
	elseif self:getCfg().func == "hero" then
		return heroVoApi:getHeroName(aid)
	elseif self:getCfg().func == "adjutant" then
		return heroAdjutantVoApi:getAdjPropInfo(aid)
	elseif self:getCfg().func == "aitroops" then
		local iconBg, aiName = aiTroopsVoApi:getTroopsIconNew(aid)
		return aiName
	elseif self:getCfg().func == "airship" then
		return getlocal("airship_skill_name_"..aid)
	elseif self:getCfg().func == "minister" then
		return getlocal("minister_Name_"..aid)
	end
end

function acJzpyVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJzpyVoApi:canReward()
    return false
end

function acJzpyVoApi:showDialog(layerNum, refreshCallFunc)
	local vo = acJzpyVoApi:getAcVo()
	local acTitle="activity_jzpy_title"
	local openDialog=acJzpyDialog:new(refreshCallFunc)
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end