acSqhxVoApi={
}

function acSqhxVoApi:getAcVo()
	return activityVoApi:getActivityVo("sqhx")
end

function acSqhxVoApi:getFloaterTable()
	local posTb={{1350,280},{1500,220},{1650,220},{1600,280},{1800,220},{1800,320},{1800,420},{1700,420},{1950,330}}-- 漂浮物坐标集合
	return posTb
end

function acSqhxVoApi:getBuildName(bid)
	local cfg=buildingCfg[bid]
	return getlocal(cfg.buildName)
end

function acSqhxVoApi:getShowTime()
	local vo=self:getAcVo()
    local cfg=vo.acCfg
    local timeStr=""
    for k,v in pairs(cfg.openList) do
		timeStr=timeStr..getlocal("ac_sqhx_lb3",{v.t[1][1], v.t[1][2]==0 and "00" or v.t[1][2], v.t[2][1], v.t[2][2]==0 and "00" or v.t[2][2]})
    end
    return timeStr
end

function acSqhxVoApi:pickUpFloater(callFun)
	local function afterPickUp(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data ~= nil then
			acSqhxVoApi:updateData(sData.data.sqhx)
			if type(sData.data.sqhx.reward) == "table" then
            	FormatItem2(sData.data.sqhx.reward, true, true)
            else
            	local buffIdx=sData.data.sqhx.reward
            	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_sqhx_lb1"),30)
            end
            if callFun then
            	callFun()
            end
		end
	end
	local t=self:canDrawBuff()


	local cfg,idx=self:getCurCfg()
	if idx then
		G_dadian2("ac_sqhx_buff_"..idx, 1)
	end
	if t==2 then
		G_dadian2("ac_sqhx_buff", 1)
	end
	socketHelper:sqhx_get(t,afterPickUp)
end

function acSqhxVoApi:canDrawBuff()
	local hasBuffNum,canDrawBuff=self:getHxNum()
	local t=1
	if canDrawBuff>=hasBuffNum then
		t=2
	end
	return t
end

function acSqhxVoApi:checkShowHx()
	local vo=self:getAcVo()
	local cfg=vo.acCfg
	local curCfg=self:getCurCfg()
	if curCfg then
		if self:getHxNum()>0 then
			return true
		end
	end
	return false
end

function acSqhxVoApi:getHxNum()
	local vo=self:getAcVo()
	local cfg=vo.acCfg
	local showNum=0
	local hsBuf= self:isBuffDay() and 1 or 2
	local curCfg=self:getCurCfg()
	local hasBuffNum=0
	if curCfg then
		local totalNum=curCfg.itemNum[hsBuf]+curCfg.buffNum[hsBuf]
		local drawedNum=vo.b+vo.i
		showNum=totalNum-drawedNum
		hasBuffNum=curCfg.buffNum[hsBuf]-vo.b
	end
	-- print("canDrawBuff....",hasBuffNum,"hasBuffNum......",showNum)
	return showNum,hasBuffNum
end

function acSqhxVoApi:isNeedReset()
	local vo=self:getAcVo()
	local curCfg,idx=self:getCurCfg()
	if curCfg then
		local zeroTime=G_getWeeTs(base.serverTime)
		local stTime=curCfg.t[1][1]*3600 + curCfg.t[1][2]*60 + zeroTime
		-- print("~~acSqhxVoApi:isNeedReset", vo.last, stTime)
		if vo.last < stTime then
			return true
		end
	end
	return false
end

function acSqhxVoApi:getCurCfg()
	local vo=self:getAcVo()
	local cfg=vo.acCfg

	if cfg then
		for k,v in pairs(cfg.openList) do
			local zeroTime=G_getWeeTs(base.serverTime)
			local stTime=v.t[1][1]*3600 + v.t[1][2]*60 + zeroTime
			local etTime=v.t[2][1]*3600 + v.t[2][2]*60 + zeroTime
			-- print("serverTime......", stTime, etTime, base.serverTime)
			if base.serverTime>=stTime and base.serverTime<=etTime then
				return v,k
			end
		end
	end
	return nil,nil
end

function acSqhxVoApi:isBuffDay()
	local vo=self:getAcVo()
	local cfg=vo.acCfg
	local curDay=self:getCurDay()
	local isBuffDay=cfg.buffday[curDay]==1
	return isBuffDay
end

function acSqhxVoApi:getCurDay()
	local acVo = self:getAcVo()
	local cfg = acVo.acCfg
	if acVo ~= nil then
		local day = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st))/86400) + 1 -- 当前是活动的第几天
		return math.min(day, #cfg.buffday)
	end
	return 1
end

function acSqhxVoApi:getResName(ptb)
	local str1=getlocal("ac_sqhx_lb2",{getlocal("metal"), ptb[1]*100})
	local str2=getlocal("ac_sqhx_lb2",{getlocal("oil"), ptb[2]*100})
	local str3=getlocal("ac_sqhx_lb2",{getlocal("silicon"), ptb[3]*100})
	local str4=getlocal("ac_sqhx_lb2",{getlocal("uranium"), ptb[4]*100})
	local str5=getlocal("ac_sqhx_lb2",{getlocal("money"), ptb[5]*100})
	local totalStr=str1..","..str2..","..str3..","..str4..","..str5
	return totalStr
end

function acSqhxVoApi:getBuffName()
	local buffCfg=hxbuffCfg.paraList[base.sqhxBuff[1]] 
	local paramTb={}
	if buffCfg.buffid=="b9" then
		paramTb={self:getBuildName(buffCfg.building), self:getResName(buffCfg.rate)}
	elseif buffCfg.buffid=="b4" or buffCfg.buffid=="b5" or buffCfg.buffid=="b6" or buffCfg.buffid=="b14" then
		paramTb={self:getResName(buffCfg.rate)}
	else
		paramTb={buffCfg.rate*100}
	end
	local buffName=getlocal("buff_name_"..buffCfg.buffid, paramTb)
	return buffName
end

function acSqhxVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acSqhxVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acSqhxVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acSqhxVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acSqhxVoApi:canReward()
	return false
end


