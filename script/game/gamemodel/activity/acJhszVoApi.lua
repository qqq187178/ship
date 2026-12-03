-- 活动 进化骰子
acJhszVoApi={
    rankList = nil,
}

function acJhszVoApi:getAcVo()
	return activityVoApi:getActivityVo("jhsz")
end

function acJhszVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJhszVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acJhszVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acJhszVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acJhszVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJhszVoApi:canReward()
	return false
end

function acJhszVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJhszVoApi:getActiveDate()
	local vo=self:getAcVo()
	return vo.st,vo.et-86400
end

function acJhszVoApi:getDisplayDate()
	local vo=self:getAcVo()
	return G_getWeeTs(vo.et-40000), vo.et
end

function acJhszVoApi:checkIsDisplayStatus()
	local st, et = self:getDisplayDate()
	if base.serverTime >= st and base.serverTime < et then
		return true
	else
		return false
	end
end

function acJhszVoApi:getVoData(key)
	local vo = self:getAcVo()
	if vo then
		return vo[key]
	end
end

function acJhszVoApi:requestInit(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			if sData.data and sData.data.jhsz then
				self:updateData(sData.data.jhsz)
			end
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:acJhsz_init(requestCallBack)
end

function acJhszVoApi:requestLottery(callBack,num,gem,free)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			local playData = nil
			if sData.data and sData.data.jhsz then
				self:updateData(sData.data.jhsz)
				if sData.data.jhsz.reward then
					FormatItem2(sData.data.jhsz.reward, true, false)
				end
				if sData.data.jhsz.client then
					playData = sData.data.jhsz.client
				end
				G_dadian2("acJhsz_lotteryNum_"..num, 1)
			end
            if callBack then
            	callBack(playData)
            end
        end
    end
	socketHelper:acJhsz_lottery(requestCallBack,num,gem,free)
end

function acJhszVoApi:requestRechargeRwd(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			if sData.data and sData.data.jhsz then
				self:updateData(sData.data.jhsz)
			end
			if sData.data and sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:acJhsz_rechargeRwd(requestCallBack)
end

function acJhszVoApi:requestRank(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			if sData.data and sData.data.rlist then
				self.rankList = sData.data.rlist
			end
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:acJhsz_getRank(requestCallBack)
end

function acJhszVoApi:requestRankRwd(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			if sData.data and sData.data.jhsz then
				self:updateData(sData.data.jhsz)
			end
			if sData.data and sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:acJhsz_rankRwd(requestCallBack)
end

function acJhszVoApi:requestExchange(callBack,num,idx1,idx2,sid)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			if sData.data and sData.data.jhsz then
				self:updateData(sData.data.jhsz)
			end
			if sData.data and sData.data.reward then
				FormatItem2(sData.data.reward, false, true)
			end
			G_dadian2("acJhsz_costNum_"..sid.."_"..idx1, 1)
			G_dadian2("acJhsz_exchangeNum_"..sid.."_"..idx2, 1)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:acJhsz_exchange(requestCallBack,num,idx1,idx2,sid)
end

function acJhszVoApi:showRankRewardSD(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acJhszRankRewardSD"
	local td = acJhszRankRewardSD:new()
	local params = {layerNum = layerNum, titleStr = getlocal("ac_zbjlds_rewardDisplay"), width = 538, height = 720}
	td:init(params)
end

function acJhszVoApi:showSelectPropSD(layerNum,parent,callBack,propTb,defaulIdx)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acJhszSelectPropSD"
	local td = acJhszSelectPropSD:new()
	local params = {layerNum = layerNum, titleStr = getlocal("pleaseToChoice"), width = 538, height = 550, selectCallBack=callBack, canSelectTb=propTb, defaulIdx=defaulIdx}
	td:init(params)
end

-- 获取当前累积充值数量
function acJhszVoApi:getRechageNum()
	local cfg = self:getCfg("dim")
	local rechargeData = self:getVoData("recharge")
	if rechargeData then
		return rechargeData[1] - rechargeData[2] * cfg[1]
	end
	return 0
end

-- 是否能领取充值奖励
function acJhszVoApi:checkCanRechargeRwdNum()
	local needNum = acJhszVoApi:getCfg("dim")[1]
	return math.floor(self:getRechageNum() / needNum)
end

-- 获取当前中奖范围
function acJhszVoApi:getLotteryRwdRange()
	local bRet1, bRet2
	local data = self:getVoData("lotteryRange")
	if data then
		bRet1 = data[1]
		bRet2 = data[2]
	end
	return bRet1, bRet2
end

-- 获取两个骰子的数字
function acJhszVoApi:getCurLotteryDice()
	local bRet1, bRet2
	local dice = self:getVoData("dicen")
	if dice then
		bRet1 = dice[1]
		bRet2 = dice[2]
	end
	return bRet1, bRet2
end

-- 获取两个骰子的数字之和
function acJhszVoApi:getCurLotteryDiceTotal()
	local dice1, dice2 = self:getCurLotteryDice()
	if dice1 and dice2 then
		return dice1 + dice2
	end
	return 0
end

-- 获取当前可免费抽奖次数
function acJhszVoApi:getLotteryFreeNum()
	local freeMax = self:getCfg("free")
	local bRet = self:getVoData("free") or freeMax
	return bRet
end

-- 当前拥有的抽奖道具数量
function acJhszVoApi:getLotteryPropNum()
	return self:getVoData("a1") or 0
end

function acJhszVoApi:getRankList()
	return self.rankList or {}
end

function acJhszVoApi:getMyRankScore()
	return self:getVoData("point") or 0
end

-- 是否领过排行榜奖励
function acJhszVoApi:checkRankRwdFlag()
	local rank = self:getVoData("rankRwdFlag")
	if rank and rank == 1 then
		return true
	end
	return false
end

function acJhszVoApi:getExchangeLeftNum(index)
	local cfg = self:getCfg("store")[index]
	local shopFlag = self:getVoData("shopFlag")
	local bRet = 0
	if shopFlag and shopFlag["s"..index] then
		bRet = tonumber(shopFlag["s"..index])
	end
	return cfg.lim - bRet
end