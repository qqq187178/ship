acShwjVoApi={
	
}

function acShwjVoApi:getAcVo()
	return activityVoApi:getActivityVo("shwj")
end

function acShwjVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acShwjVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acShwjVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

-- 是否是领奖时间
function acShwjVoApi:isDrawRankRewardTime()
	local vo=self:getAcVo()
	if vo and base.serverTime<(vo.et-24*3600) then
		return false
	end
	return true
end

function acShwjVoApi:redTab1()
	local cfg=self:getAcCfg()
	local vo=self:getAcVo()
	for k,v in pairs(cfg.taskList1) do
		if vo.bz1 >= v.v and self:hasDrawed(k)==false then
        	return true
        end
	end

	for k,v in pairs(cfg.taskList2) do
		local curTaskNum = 0
	    local isDrawed = false
	    if vo.t2 and vo.t2[k] then
	        curTaskNum = math.min(vo.t2[k][1], v.v)
	        isDrawed = vo.t2[k][2]==1
	    end
		if curTaskNum>=v.v and isDrawed==false then
        	return true
        end
	end
end

function acShwjVoApi:hasDrawed(tid)
    local vo = acShwjVoApi:getAcVo()
    for k,v in pairs(vo.r1) do
        if v==tid then
            return true
        end
    end
    return false
end

function acShwjVoApi:redTab2()
	local cfg=self:getAcCfg()
	local vo=self:getAcVo()
	if acShwjVoApi:isDrawRankRewardTime() then
        if vo.bz1<=cfg.rankLimit then
            return true
        end
    end
    return false
end

function acShwjVoApi:canReward()
	return self:redTab1() or self:redTab2()
end

-- 活动时间的字符串
function acShwjVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et-3600*24)
	end
	return str
end

-- 活动时间的字符串
function acShwjVoApi:getTimeStr2()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.et-3600*24, vo.et)
	end
	return str
end

-- 活动配置
function acShwjVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end


--直购界面
function acShwjVoApi:showBuySD(layerNum,callback)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acShwjBuySD"
	local td = acShwjBuySD:new()
    local initData = {
        layerNum = layerNum,
        titleStr ="",
        noTouch = false,
        dataTb = {
			callback = callback,
		}
    }
    td:init(initData)
end

function acShwjVoApi:showRewardDialog(params)
	-- 奖励数据
	local vo = self:getAcVo()
	local rTb = {}
	for k, v in pairs(vo.acCfg["rankList"]) do
		local temData = {rank=v.rk, r=v.r}
		table.insert(rTb, temData)
	end

    require "luascript/script/game/scene/gamedialog/activityAndNote/acFtyxRankRewardDialog"
    local td = acFtyxRankRewardDialog:new()
	local initData = {
        layerNum = params.layerNum,
        titleStr = getlocal("ac_jjhd_award"),
        noTouch = true,
        type = "shwj",
		rankList = rTb,
    }
    td:init(initData)
end


function acShwjVoApi:getGiftData()
	local vo = acShwjVoApi:getAcVo()
	local temp = {}
	local giftList = self:getAcCfg("giftList")

	local tb = {}
    for k,v in pairs(giftList) do
        table.insert(tb, v)
    end
    local function sortFun(a,b)
        if a.index<b.index then
            return true
        end
    end
    table.sort(tb, sortFun)

	for	key, value in pairs(tb) do
		local data = G_clone(value)
		local buyTb=vo.buy and vo.buy["gf"..value.index] or {}
		data.ynum = buyTb and buyTb[1] or 0	--已经购买次数
		data.nums = data.nums or 9999999
		local state = buyTb and buyTb[2] or 0
		if data.ynum >= data.nums  and state ~= 1 then
			state = 2
		end
		data.state = state	--领取状态 1可领取 0已领取 2已买完
		data.gfId = "gf"..value.index
		table.insert(temp, data)
	end
	return temp
end

function acShwjVoApi:drawOver()
	local tb = self:getGiftData()
	for k,v in pairs(tb) do
		if v.state~=2 then
			return false
		end
	end
	return true
end

function acShwjVoApi:getGiftRMB(giftTb)
    local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil, true)
    local moneyNum = RMBTb[giftTb.rCN].rmb
    local payCfg = G_getPayCfg("platCfgStoreCfg")
    if G_isZhCN() == false then
        moneyNum = G_getMoney_new(giftTb.rGEM)
    end
    local mType = payCfg.moneyType[GetMoneyName()]
    local costStr = getlocal("ac_dybjj_lb1", {moneyNum, mType})
    return costStr
end

