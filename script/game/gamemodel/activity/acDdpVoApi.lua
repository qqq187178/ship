acDdpVoApi = {}

function acDdpVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("ddp")
    return self.vo
end

function acDdpVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acDdpVoApi:isOpen()
	local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

--是否有可领奖的
function acDdpVoApi:canReward()
    local able = false
    local free1 = self:checkRollIsFree(1)
    local free2 = self:checkRollIsFree(2)
    if free2 or free1 then
        able = true
    end

    local state = self:getRankRewardState(1)
    local state2 = self:getRankRewardState(2)
    if state == 2 or state2 == 2 then
        able = true
    end

    return able
end


function acDdpVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acDdpVoApi:getAcCfg(key)
    local vo = self:getAcVo()
    if vo and vo.acCfg then
        if key then
            return vo.acCfg[key]
        else
            return vo.acCfg
        end
    end
    return nil
end

--1无 2待选择 3已经选择
function acDdpVoApi:checkTypeState(id)
    local slt = self.vo.slt
    local ddpR = self.vo.ddpR
    if slt and slt[id] and slt[id] > 0 then
        return 3,slt[id]  
    end 
    if ddpR and ddpR[id] and ddpR[id] > 0 then
        return 2,ddpR[id]
    end 
    return 1,0
end

--1未达到 2 已达到
function acDdpVoApi:checkBonusState()
    local bonus = self.vo.bonus or 0
    local bonusCfg = self:getAcCfg("bonus")
    local max = bonusCfg[1].sum
    return bonus >= max and 2 or 1,bonus,max
end


function acDdpVoApi:getLcAnScore()
    local cur = self.vo.r or 0
    local max = SizeOfTable(self:getAcCfg("ddp"))
    local score = self.vo.p or 0
    return cur,max,score
end

-- idx 1 摇杆 2免费
function acDdpVoApi:checkRollIsFree(idx)
    if not self.vo then
        return 
    end
    local free1 = self.vo.free1 or 0  --摇杆免费次数
    local free2 = self.vo.free2 or 0  --重投免费次数
    local num = idx == 1 and free1 or free2
    if self:isToday()==true then
        if num > 0 then
            return true
        else
            return false
        end
    else
        return true
    end
end

function acDdpVoApi:getProNum(key)
    local num = 0 
    if self.vo[key] then
        num = self.vo[key]
    end
    return num
end

function acDdpVoApi:getNeedPropNum(idx)
    local cur,max = 0,0
    local cnum = self:getAcCfg("cnum")
    local tz = FormatItem(acDdpVoApi:getAcCfg("Pitem"), nil, true)[1]
    local ct = FormatItem(acDdpVoApi:getAcCfg("Ritem"), nil, true)[1]
    if idx == 1 then --摇杆
        max = tz.num
        cur = self:getProNum(tz.key)
    else              --重投
        local rc = self.vo.rc + 1
        max = cnum[SizeOfTable(cnum)]
        if cnum and cnum[rc] then
            max = cnum[rc]
        end 
        cur = self:getProNum(ct.key)
    end
    return cur,max
end


--游戏状态 是否待选择
function acDdpVoApi:getDdpState()
    local able = false
    local ddpR = self.vo.ddpR or {}
    -- for k,v in pairs(ddpR) do
    --     local state = self:checkTypeState(k)
    --     if v > 0 and state ~= 3 then
    --         able = true
    --     end
    -- end
    return SizeOfTable(ddpR) > 1
end

-- 当日已经购买道具的次数
function acDdpVoApi:getPropBuyNum()
	local curBuyNum = 0
	local buyLimit = self:getAcCfg("num")
	local vo=self:getAcVo()
	-- if vo.dts == 0 or G_isToday(vo.dts) == false then -- 跨天或者没买过
	-- 	curBuyNum = 0
	-- else
		if vo and vo.num then
			curBuyNum = vo.num
		end
	-- end
	return curBuyNum, buyLimit
end

-- 购买抽奖道具
function acDdpVoApi:buyProp(buyNum, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.ddp and sData.data.ddp.reward then
				FormatItem2(sData.data.ddp.reward, true, true)
			end

			local price = self:getAcCfg("price")
			-- 更新钻石数量
			local totalCost = buyNum * price
            playerVoApi:setGems(playerVoApi:getGems()-totalCost)

			self:updateData(sData.data.ddp)

			if callback then
				callback()
			end

			-- 打点 买道具
			G_dadian2("ac_ddp_buyProp", buyNum)
		end
	end
	socketHelper:ddp_buy(buyNum, requestCallBack)
end

function acDdpVoApi:getRankLimit(type)
    local rankCfg = acDdpVoApi:getAcCfg("ranking")[type]
    local rankData = rankCfg[SizeOfTable(rankCfg)]
    return rankData.range[2],rankData.need1
end


function acDdpVoApi:showResultDialog(params) 
    require "luascript/script/game/scene/gamedialog/activityAndNote/acDdpResultDialog"
    local td = acDdpResultDialog:new()
    local initData = {
        layerNum = params.layerNum + 10,
        titleStr = "",
        noTouch = false,
        isUseAmi = true,
        closeUseAmi = true,
        score = params.score,
        epoint = params.epoint,
        isQM = params.isQM,
        bkg = "BlackBg.png",
        dataTb = params.dataTb,
        closeCallBack = params.closeCallBack,
    }
    td:init(initData)
end

--是否可以领取充值奖励
function acDdpVoApi:checkOver()
    local ddp = self:getAcCfg("ddp")
    if self.vo.r > SizeOfTable(ddp) then
        return true
    end
    return false
end

-- 排行榜数据
function acDdpVoApi:requestRankData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.rlist and callback then
				callback(sData.data.rlist)
			end
		end
	end
	socketHelper:ddp_getrank(realSwitchSubTab)
end
 

function acDdpVoApi:getRankReward(idx,callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.ddp and sData.data.ddp.reward then
            self:updateData(sData.data.ddp)
            FormatItem2(sData.data.ddp.reward, true, true)
            if callback then
                callback()
            end
        end
	end
	socketHelper:ddp_receive(idx,realSwitchSubTab)
end

function acDdpVoApi:getPreRewardData()
    local temp = {}
    temp[1] = FormatItem(self.vo.acCfg.Ereward,nil,true)
    temp[2] = FormatItem(self.vo.acCfg.drawPool14,nil,true)
    return temp
end

--1 未领取 2 可领取 3 已领取
function acDdpVoApi:getRankRewardState(idx)
    if not self.vo then
        return 
    end
    local able = self:acIsStop()
    local rw = self.vo.rw or {}
    if rw[idx] and rw[idx] > 0 then
        return 3
    end
    if not able then
        return 1
    else
        return 2
    end    
end

--是否全中
function acDdpVoApi:isQM()
    local able = true
    local ddp = self:getAcCfg("ddp")
    for key, value in pairs(ddp) do
        local state =  self:checkTypeState(value.type)
        if state ~= 3 then
            able = false
            break
        end
    end
    return able
end

-- 是否是领奖时间
function acDdpVoApi:acIsStop()
    local vo = self:getAcVo()
    if vo and base.serverTime < self:getTaskEndTime() then
        return false
    end
    return true
end

function acDdpVoApi:getTaskEndTime()
    local endTime = self:getAcVo().et or 0
    local time = endTime - (24*3600)
    return time
end

function acDdpVoApi:isGuide()
    local idx = self.vo.idx
    if idx >= 3 or self:acIsStop() then
        return false
    else
        return true,idx
    end
end

function acDdpVoApi:getDailyGiftLeftNum()
	local vo = self:getAcVo()
    return vo.acCfg.Rmoney[1][#vo.acCfg.Rmoney[1]] - vo.a2BuyNum,vo.acCfg.Rmoney[1][#vo.acCfg.Rmoney[1]]
end

function acDdpVoApi:getDGMaxBuyNum()
	local vo = self:getAcVo()
    local priceTb = vo.acCfg.Rmoney
    if vo.a2BuyNum >= priceTb[1][#priceTb[1]] then
        return 0
    else
        local result = 0
        for k, v in pairs(priceTb[1]) do
            if vo.a2BuyNum < v then
                result = v - vo.a2BuyNum
                break
            end
        end
        return result
    end
end

function acDdpVoApi:getDailyGiftProp()
	local vo = self:getAcVo()
    return FormatItem(vo.acCfg.Ritem,nil,true)[1]
end

function acDdpVoApi:getDailyGiftCostGems()
	local vo = self:getAcVo()
    local priceTb = vo.acCfg.Rmoney
    if vo.a2BuyNum >= priceTb[1][#priceTb[1]] then
        return priceTb[2][#priceTb[2]]
    else
        local result = priceTb[2][#priceTb[2]]
        for k, v in pairs(priceTb[1]) do
            if vo.a2BuyNum < v then
                result = priceTb[2][k]
                break
            end
        end
        return result
    end
end

function acDdpVoApi:requestDailyGiftBuy(callBack,num)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.ddp and sData.data.ddp.reward then
            self:updateData(sData.data.ddp)
            FormatItem2(sData.data.ddp.reward, true, true)
            if callBack then
                callBack()
            end
        end
	end
    socketHelper:ddp_buyR(num,realSwitchSubTab)
end