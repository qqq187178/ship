-- 平台相关判断

function G_isGermony()
	if G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" then
		return true
	else
		return false
	end
end

function G_isGangTai()
	local platName = G_curPlatName()
	if string.sub(platName,1,4) == "9004" then
		return true
	end
	return false
end

function G_isZhCN()
	local gcountry
	if platCfg.platCfgCountry[G_curPlatName()] ~= nil then
		gcountry=platCfg.platCfgCountry[G_curPlatName()]
	end
	if gcountry and gcountry == "zh_CN" then
		return true
	end
	return false
end

function G_isLocal()
	local platName=math.floor(tonumber(PlatformManage:shared():getPlatformType())/1000)
    return platName==0
end

function G_isUS()
    local platName=math.floor(tonumber(PlatformManage:shared():getPlatformType())/1000)
    return platName==9012
end

function G_is3KwanPlat()
    local platName=math.floor(tonumber(PlatformManage:shared():getPlatformType())/1000)
    if platName==0 or platName==9001 or platName==9002 or platName==9003 or platName==9010 then
        return true
    else
        return false
    end
end

function G_is3KwanPlat2()
    local platName=math.floor(tonumber(PlatformManage:shared():getPlatformType())/1000)
    if platName==9001 or platName==9002 or platName==9003 or platName==9010 then
        return true
    else
        return false
    end
end

function G_get3KwanPlatName()
	local platName=math.floor(tonumber(PlatformManage:shared():getPlatformType())/1000)
	if platName==9001 then
		return "3kwan"
	elseif platName==9002 then
		local zoneid = tonumber(base.curZoneID)
		if zoneid<=128 then
			return "3kios"
		else
			return "3kwan"
		end
	elseif platName==9003 then
		return "3kandroid"
	end

	return ""

end

function G_isTWPlat()
    local platName=math.floor(tonumber(PlatformManage:shared():getPlatformType())/1000)
    if platName==9004 then
        return true
    else
        return false
    end
end