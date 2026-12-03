acLoggingVoApi={}

function acLoggingVoApi:getAcVo()
	return activityVoApi:getActivityVo("fmhd")

 --    require "luascript/script/game/gamemodel/activity/acLoggingVo"
	-- if self.vo==nil then
	-- 	self.vo = acLoggingVo:new()
	-- end
	-- require "luascript/script/config/gameconfig/loggingCfg2"
	-- self.vo.acCfg = loggingCfg2
	-- return self.vo
end

function acLoggingVoApi:getCfg2()
	-- require "luascript/script/config/gameconfig/loggingCfg2"
	local loggingCfg2 = self:getCfg() or loggingCfg2
	if loggingCfg2.isps==true then
		loggingCfg2.isps = false
		local mapH = loggingCfg2.mapH
        for k,v in pairs(loggingCfg2.polygonTb) do
            loggingCfg2.polygonTb[k][2] = mapH-v[2]
        end
        for k,v in pairs(loggingCfg2.allBuilds) do
            if loggingCfg2.allBuilds[k].px==nil then
	            loggingCfg2.allBuilds[k].px = loggingCfg2.allBuilds[k].x
	            loggingCfg2.allBuilds[k].py = loggingCfg2.allBuilds[k].y
	        end
	        loggingCfg2.allBuilds[k].y = mapH-v.y
            loggingCfg2.allBuilds[k].py = mapH-v.py
        end
        loggingCfg2.playerPos = {loggingCfg2.playerPos[1], mapH-loggingCfg2.playerPos[2]}
        loggingCfg2.leftTreeFocus = {loggingCfg2.leftTreeFocus[1], mapH-loggingCfg2.leftTreeFocus[2]}
        loggingCfg2.rightTreeFocus = {loggingCfg2.rightTreeFocus[1], mapH-loggingCfg2.rightTreeFocus[2]}
    end
    return loggingCfg2
end

function acLoggingVoApi:getBuildStateById(bid)
	local vo = self:getAcVo()
	if bid==1 then
		if vo.bk and vo.bk[1]>0 then
			return true
		else
			return false
		end
	elseif bid==2 or bid==3 or bid==4 then
		local cellTb = self:getCfg2().allBuilds[bid].cellTb or {}
		for k,v in pairs(cellTb) do
			if self:cellIsUnLock(v)==false then
				return false
			end
		end
	end
    return true
end

function acLoggingVoApi:getUnlockCostById()
	local cfg = self:getCfg2()
	local cid = self:getUnlockCellIdx()
    local allCells = cfg.allCells
    local cellId = allCells[cid]
	local costNum = cfg.mapList[cellId].uc
    return costNum
end

function acLoggingVoApi:getNearUnlockInfo()
	local cfg = self:getCfg2()
	local cid = self:getUnlockCellIdx()
    local allCells = cfg.allCells
    local cellId = allCells[cid]
    local cellIdx = 1
    local tb = {}
    local tb2 = {}
    local len2 = 0
    for i=1,#cfg.allCells do
    	if cfg.allCells[i] == cellId then
    		cellIdx = i
    	end
    end
    for i=cellIdx,#cfg.allCells do
    	local infoCfg = cfg.mapList[ cfg.allCells[i] ]
    	if infoCfg.s then
    		table.insert(tb, {cfg.allCells[i], infoCfg})
    		if infoCfg.s == 2 then
    			len2 = len2 + 1
    			-- 2是大奖，常驻展示，还得判断不在临时展示中
    			if tb[1]==nil or tb[1][1]~=cfg.allCells[i] then
    				if tb[2]==nil or tb[2][1]~=cfg.allCells[i] then
	    				table.insert(tb2, {cfg.allCells[i], infoCfg})
	    			end
	    		end
	    	end
    	end
    end
	return tb,tb2,len2
end

function acLoggingVoApi:getTreeStateById(cellIdx)
    local vo = self:getAcVo()
    cellIdx = tostring(cellIdx)
    local isCut = vo.ld and vo.ld[cellIdx] and vo.ld[cellIdx]>0 and 2 or 1
    return isCut
end

function acLoggingVoApi:getUnlockCellIdx()
	local vo = self:getAcVo()
    return vo.land + 1
end

-- 判断某个地块是否解锁了
function acLoggingVoApi:cellIsUnLock(cellId)
	local cfg = self:getCfg2()
	local curIdx = self:getUnlockCellIdx()
    local allCells = cfg.allCells
    for i=1,curIdx-1 do
    	if allCells[i]==cellId then
    		return true
    	end
    end
    return false
end

function acLoggingVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acLoggingVoApi:getActiveDate()
	local vo = self:getAcVo()
	return vo.st, vo.et
end

function acLoggingVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acLoggingVoApi:canReward()
	return false
end

function acLoggingVoApi:isOver()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acLoggingVoApi:showDialog(layerNum)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acLoggingDialog"
		local td=acLoggingDialog:new()
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,"",nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	-- if acLoggingVoApi:isOver()==true then
 --        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),28)
 --    else
    	showDialog()
    -- end
	
	-- self:requestGet(showDialog)
end

function acLoggingVoApi:getDailyGiftLeftNum()
    local vo = acLoggingVoApi:getAcVo()
    local cfg = vo.acCfg
    local buyLimit = cfg.buyLimit
    return buyLimit-vo.b, buyLimit
end

function acLoggingVoApi:getDailyGiftProp()
	local item = FormatItem(self:getAcVo().acCfg.unlockProp,nil,true)[1]
    return item
end

function acLoggingVoApi:getCutTreeNum()
	local num = FormatItem(self:getCfg2().treeReward)[1].num
	return num
end

function acLoggingVoApi:getDailyGiftCostGems()
    return self:getAcVo().acCfg.buyGem
end

function acLoggingVoApi:requestDailyGiftBuy(callBack,num)
    local function getRawardCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.fmhd then
            acLoggingVoApi:updateData(sData.data.fmhd)
            if callBack then
            	callBack()
            end
        end
    end

    socketHelper:fmhd_buy(num, getRawardCallback)
end

function acLoggingVoApi:getNextRefreshTreeTime()
	local vo = self:getAcVo()
	local cfg = vo.acCfg
	local refreshZeroTime = G_getWeeTs(vo.rt1)
	local nextTime = 0
	if refreshZeroTime+cfg.refreshTime[1]*3600 == vo.rt1 then
		-- 如果上一次刷新时间rt1是当天10点，那下一次是当天20点，否则是下一天10点
		nextTime = refreshZeroTime + cfg.refreshTime[2]*3600
	else
		nextTime = refreshZeroTime + 24*3600 + cfg.refreshTime[1]*3600
	end
	return nextTime
end



