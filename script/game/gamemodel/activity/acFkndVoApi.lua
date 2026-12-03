acFkndVoApi={
    reportTb = {}
}

function acFkndVoApi:disPose( ... )
    self.reportTb = {}
end

function acFkndVoApi:getAcVo()
	return activityVoApi:getActivityVo("fknd")
end

function acFkndVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acFkndVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acFkndVoApi:canReward()
	return false
end

function acFkndVoApi:showSelectRewardSD(layerNum, refreshfun)
    local td = acFkndSelectRewardSD:new()
    local params = {layerNum = layerNum+1, titleStr = getlocal("ac_zzjx_lb6"), width = 538, height = 704, selectCallBack=refreshfun, jpgBg=true}
    td:init(params)
end

function acFkndVoApi:showSelectBLSD(layerNum, refreshfun)
    local td = acFkndSelectBLSD:new()
    local params = {layerNum = layerNum+1, titleStr = "", width = G_SW, height = G_SH, closeCallBack=refreshfun}
    td:init(params)
end

function acFkndVoApi:getResetRdCost()
	local vo = self:getAcVo()
    if vo.c>=10 then
        return 0
    else
	   return vo.acCfg.resetGem[10-vo.c]
    end
end

function acFkndVoApi:getDailyGiftLeftNum()
    local vo = acFkndVoApi:getAcVo()
    local cfg = vo.acCfg
    local buyLimit = cfg.buyLimit
    return buyLimit-vo.b, buyLimit
end

function acFkndVoApi:getDailyGiftProp()
	local item = FormatItem(self:getAcVo().acCfg.resetCost,nil,true)[1]
	item.num = 1
    return item
end

function acFkndVoApi:getDailyGiftCostGems()
    return self:getAcVo().acCfg.buyCost
end

function acFkndVoApi:requestDailyGiftBuy(callBack,num)
    local function getRawardCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.fknd then
            acFkndVoApi:updateData(sData.data.fknd)
            if callBack then
            	callBack()
            end
        end
    end

    socketHelper:fknd_buy(num, getRawardCallback)
end

function acFkndVoApi:getJumpFlag()
    local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
    local cacheKey = zoneId.."@"..uid.."@".."fknd_jump"
    
    local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
    return str
end

-- flag  -- 0 不跳过 1 跳过
function acFkndVoApi:setJumpFlag(flag)
    local flagValue = flag
    local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
    local cacheKey = zoneId.."@"..uid.."@".."fknd_jump"
    CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flagValue)
    CCUserDefault:sharedUserDefault():flush()
end

function acFkndVoApi:setReportTb(report)
    if report==nil then
        return
    end
    self.reportTb = {}
    local vo=acFkndVoApi:getAcVo()
    for i=1,vo.c do
        local log = report[i]
        if log and log[6] then
            local rd = FormatItem(log[2])[1]
            rd.isBig=log[3]
            rd.bl=1
            if not(rd.type=="fknd" and rd.key=="p2") then
                rd.bl=log[4]
            end
            self.reportTb["i"..log[6]]=rd
            if i==1 and rd.type=="fknd" and rd.key=="p2" then
                self.reportTb.bl = rd.num
            end
            if rd.isBig==true then
                self.reportTb.getBig = true
            end
        end
    end
end

function acFkndVoApi:getNextBl()
    return self.reportTb.bl or 1
end

function acFkndVoApi:isGetBig()
    return self.reportTb.getBig or false
end

function acFkndVoApi:getReportByIdx(idx)
    local vo = acFkndVoApi:getAcVo(0)
    if vo.c==0 or vo.c>10 then
        return
    end
    return self.reportTb["i"..idx]
end
