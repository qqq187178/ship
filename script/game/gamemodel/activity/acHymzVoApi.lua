-- 活动 鸿运满载
acHymzVoApi={
}

function acHymzVoApi:getAcVo()
	return activityVoApi:getActivityVo("hymz")
end

function acHymzVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHymzVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acHymzVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acHymzVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acHymzVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acHymzVoApi:canReward()
	return false
end

function acHymzVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acHymzVoApi:getActiveDate()
	local vo=self:getAcVo()
	return vo.st, vo.et
end

function acHymzVoApi:requestGet(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			self:updateData(sData.data.hymz)
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:hymz_get(requestCallBack)
end

function acHymzVoApi:requestSelectRwd(callBack,idx1,idx2)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			self:updateData(sData.data.hymz)
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:hymz_choose(requestCallBack,idx1,idx2)
end

function acHymzVoApi:requestLottery(callBack,num)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			self:updateData(sData.data.hymz)
			local actionData = nil
			if sData.data.hymz.clintres then
				actionData = self:formatActionData(sData.data.hymz.clintres)
			end
            if callBack then
            	callBack(actionData)
            end
        end
    end
    socketHelper:hymz_lottery(requestCallBack,num)
end

function acHymzVoApi:requestLotteryLog(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
            	callBack(sData.data.log)
            end
        end
    end
    socketHelper:hymz_getLog(requestCallBack)
end

function acHymzVoApi:requestBuy(callBack,num)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			self:updateData(sData.data.hymz)
			if sData.data.hymz.reward then
				FormatItem2(sData.data.hymz.reward, true, true)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:hymz_buyProp(requestCallBack,num)
end

function acHymzVoApi:requestBuyGift(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			self:updateData(sData.data.hymz)
			if sData.data.hymz.clintres then
				FormatItem2(sData.data.hymz.clintres, true, true)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:hymz_buyGift(requestCallBack)
end

function acHymzVoApi:showLogSD(layerNum,parent)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHymzLotteryLogSD"
        local td=acHymzLotteryLogSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("acHymz_log"), width=530, height=750, logList=list}
        td:init(params)
    end
	self:requestLotteryLog(showDialog)
end

function acHymzVoApi:showSelectRwdSD(layerNum,parent,rwdIdx)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acHymzSelectRwdSD"
	local td=acHymzSelectRwdSD:new()
	local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("tradeWar_trainSelectRwd"), jpgBg=true, width=530, height=530, rwdIdx=rwdIdx}
	td:init(params)
end

function acHymzVoApi:getVoData(key)
	local vo=self:getAcVo()
	if vo and vo[key] then
		return vo[key]
	end
end

-- 过载能量条状态 1=正常（积攒）2=过载（消耗）
function acHymzVoApi:getStatusAndSchedule()
	local status = self:getVoData("energyStatus") == 1 and 2 or 1
	local cur = self:getVoData("energy") or 0
	local max = self:getCfg("needExp")
	if cur > max then
		cur = max
	end
	return status, cur, max
end

function acHymzVoApi:getPropNum(key)
	local bRet = self:getVoData(key)
	return bRet or 0
end

function acHymzVoApi:showBuyPropSD(layerNum, rCallBack)
	local function selectNumCallBack(selectNum)
		self:requestBuy(rCallBack,selectNum)
	end
	local params = {} -- newSmall的基础参数
	params.layerNum = layerNum
	params.titleStr = getlocal("buy")
	params.width = 540
	params.height = 450
	params.jpgBg = true

	params.dataTb = {} -- newSmall的特殊处理参数
	params.dataTb.selectCallBack = selectNumCallBack
	params.dataTb.item = FormatItem(self:getCfg("drawProp"), nil, true)[1]
	params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
	local costNum = self:getCfg("gem")
	params.dataTb.selectMax = math.min(acHymzVoApi:getCfg("buyLimit") - acHymzVoApi:getCostItemBuyNum(), math.floor(playerVoApi:getGems()/costNum))
	params.dataTb.selectMin = 1
	params.dataTb.costItem = { pic = "IconGold.png", num = costNum, scale = 1}
	
	G_showSelectNumNewSD(params)
end

function acHymzVoApi:getGiftSelectRwdIdx(idx)
	return self:getVoData("choose"..idx)
end

function acHymzVoApi:getGiftSelectRwd(idx)
	local index = self:getGiftSelectRwdIdx(idx)
	local rwdTb = FormatItem(self:getCfg("choose"..idx), nil, true)
	return rwdTb[index]
end

function acHymzVoApi:getCostItemBuyNum()
	return self:getVoData("buyNum") or 0
end

function acHymzVoApi:getSaleSchedule()
	local cur = self:getVoData("sale") or 0
	local max = self:getCfg("maxDisc")
	local per = cur/max
	return cur, max, per
end

function acHymzVoApi:formatActionData(data)
	local bRet = {}
	local rwdCfg = FormatItem(self:getCfg("pool"), nil, true)
	local mapCfg = {}
	for k, v in pairs(rwdCfg) do
		mapCfg[v.type.."_"..v.key] = k
	end
	for k, v in pairs(data) do
		local item = FormatItem(v, nil, true)[1]
		table.insert(bRet, {mapCfg[item.type.."_"..item.key], v})
	end
	return bRet
end

function acHymzVoApi:checkHasFree()
	local useFreeNum = self:getVoData("freeNum") or 0
	local freeNum = self:getCfg("freeTime")
	return useFreeNum < freeNum
end

function acHymzVoApi:checkHadSelectRwd()
	for i = 1, self:getCfg("chooseNum"), 1 do
		local idx = self:getGiftSelectRwdIdx(i)
		if idx == nil or idx == 0 then
			do return false end
		end
	end
	return true
end

function acHymzVoApi:getJumpFlag()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = "acHymz_jump@"..zoneId.."@"..uid
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

-- flag  -- 0 不跳过 1 跳过
function acHymzVoApi:setJumpFlag(flag)
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = "acHymz_jump@"..zoneId.."@"..uid
	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flag)
	CCUserDefault:sharedUserDefault():flush()
end