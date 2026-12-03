-- 活动 放大器共振
acFdqgzVoApi={
	rankList = nil,
}

function acFdqgzVoApi:getAcVo()
	return activityVoApi:getActivityVo("fdqgz")
end

function acFdqgzVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acFdqgzVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acFdqgzVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acFdqgzVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acFdqgzVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acFdqgzVoApi:canReward()
	
	return self:canRewardTab1() or self:canRewardTab3()
end

function acFdqgzVoApi:canRewardTab1()
	return acFdqgzVoApi:getRechargeCanRewardNum() > 0 or acFdqgzVoApi:isFree()==true
end

function acFdqgzVoApi:canRewardTab3()
	return acFdqgzVoApi:checkIsDisplayStatus() == true and self:getMyRank() > 0 and acFdqgzVoApi:checkRankRwdFlag() == false
end

function acFdqgzVoApi:getMyRank()
    if self.rankList then
        for k, v in pairs(self.rankList) do
            if G_checkIsSameString(v[2],playerVoApi:getUid()) == true then
                return k, v[7]
            end
        end
    end
    return 0, 0
end

function acFdqgzVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acFdqgzVoApi:checkIsDisplayStatus()
	local st, et = self:getDisplayDate()
	if base.serverTime >= et-86400 and base.serverTime < et then
		return true
	else
		return false
	end
end

-- 是否领过排行榜奖励
function acFdqgzVoApi:checkRankRwdFlag()
	return self:getVoData("rank")~=nil
end

function acFdqgzVoApi:getLotteryItem()
    return FormatItem(self:getCfg("prop"))[1]
end

function acFdqgzVoApi:getActiveDate()
	local vo=self:getAcVo()
	return vo.st,vo.et-86400
end

function acFdqgzVoApi:getDisplayDate()
	local vo=self:getAcVo()
	return G_getWeeTs(vo.et-86400), vo.et
end

-- 充值可领取次数
function acFdqgzVoApi:getRechargeCanRewardNum()
	local vo = self:getAcVo()
	local cfg = self:getCfg()
    return math.floor((vo.gb or 0)/cfg.charge[1])
end

-- 抽奖道具可购买数量
function acFdqgzVoApi:getBuyNumLeft()
	local vo=self:getAcVo()
    return self:getCfg("buylim")[2]-vo.v
end

function acFdqgzVoApi:getVoData(key)
	local vo=self:getAcVo()
	if vo and vo[key] then
		return vo[key]
	end
end

function acFdqgzVoApi:getPropNum(key)
    return self:getVoData(key) or 0
end

function acFdqgzVoApi:requestLottery(callBack,num,free)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.fdqgz then
            self:updateData(sData.data.fdqgz)
			if sData.data.fdqgz and sData.data.fdqgz.clintres and sData.data.fdqgz.clintres[2] then
				for k, v in pairs(sData.data.fdqgz.clintres[2]) do
					local vo = FormatItem(v,nil,true)[1]
					if vo then
						G_addPlayerAward(vo.type,vo.key,vo.id,tonumber(vo.num))
					end
				end
			end
            if callBack then
            	callBack(sData.data.fdqgz.clintres)
            end
        end
    end
    socketHelper:fdqgz_lottery(free, num, requestCallBack)
end

function acFdqgzVoApi:showLotteryRwdSD(layerNum,parent,clintres)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFdqgzRewardSD"
    local td=acFdqgzRewardSD:new()
    local height = 650
    local params = {layerNum=layerNum, parent=parent, width=G_SW, height=height, clintres=clintres, bkg="acFdqgz_reward_bkg.png", bkgRect=CCRect(0, 100, G_SW, 1), blackOpacity=255}
    td:init(params)
end

function acFdqgzVoApi:requestBuyItem(callBack,num)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
			if sData.data and sData.data.fdqgz then
				self:updateData(sData.data.fdqgz)
				if sData.data.fdqgz.reward then
					FormatItem2(sData.data.fdqgz.reward, true, true)
				end
				local cfg = acFdqgzVoApi:getCfg()
			    local pjLv, qualityNum = acFdqgzVoApi:getAcInfo()
				local onePrice = self:getCfg("buylim")[1]
				if pjLv>=cfg.lvlim[1] then
					onePrice = onePrice * (1-self:getCfg("lvlim")[2])
				end
				playerVoApi:setGems(playerVoApi:getGems() - onePrice*num)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:fdqgz_buy(num, requestCallBack)
end

function acFdqgzVoApi:requestBuyShopItem(callBack,id,num)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
			if sData.data and sData.data.fdqgz then
				self:updateData(sData.data.fdqgz)
				if sData.data.fdqgz.reward then
					FormatItem2(sData.data.fdqgz.reward, true, true)
				end
				playerVoApi:setGems(playerVoApi:getGems() - self:getCfg("shopList")[id].cost*num)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:fdqgz_shopbuy(requestCallBack,id,num)
end

function acFdqgzVoApi:showBuyLotteryPropSD(layerNum, rCallBack)
	local function selectNumCallBack(selectNum)
		self:requestBuyItem(rCallBack,selectNum)
	end
	local params = {} -- newSmall的基础参数
	params.layerNum = layerNum
	params.titleStr = " "
	params.width = 540
	params.height = 500
	params.jpgBg = true

	params.dataTb = {} -- newSmall的特殊处理参数
	params.dataTb.selectCallBack = selectNumCallBack
	params.dataTb.item = self:getLotteryItem()
	params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("code_gift")}
	params.dataTb.selectMax = self:getBuyNumLeft()
	params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax

	local cfg = acFdqgzVoApi:getCfg()
    local pjLv, qualityNum = acFdqgzVoApi:getAcInfo()
	local onePrice = self:getCfg("buylim")[1]
	if pjLv>=cfg.lvlim[1] then
		onePrice = onePrice * (1-self:getCfg("lvlim")[2])
	end
	params.dataTb.costItem = { pic = "IconGold.png", num = onePrice, scale = 1}
	
	G_showSelectNumNewSD(params)
end

function acFdqgzVoApi:showLogSD(layerNum,parent)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFdqgzLogSD"
        local td=acFdqgzLogSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_Gqlh_log"), width=530, height=650, logList=list}
        td:init(params)
    end
	acFdqgzVoApi:requestLog(showDialog)
end

function acFdqgzVoApi:requestLog(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
            	callBack(sData.data.log)
            end
        end
    end
    socketHelper:fdqgz_getlog(requestCallBack)
end

function acFdqgzVoApi:requestRank(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			if sData.data.rlist then
				self:setRankList(sData.data.rlist)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:fdqgz_getrank(requestCallBack)
end

function acFdqgzVoApi:showRdDisplaySD(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFdqgzRdSD"
    local td=acFdqgzRdSD:new()
    local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_ryml_tab1"), width=530, height=530}
    td:init(params)
end

function acFdqgzVoApi:showRankRewardSD(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acFdqgzRankRewardSD"
	local td = acFdqgzRankRewardSD:new()
	local params = {layerNum = layerNum, titleStr = getlocal("ac_zbjlds_rewardDisplay"), width = 538, height = 720}
	td:init(params)
end

function acFdqgzVoApi:requestRankRwd(callBack,rank)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			if sData.data and sData.data.fdqgz then
				self:updateData(sData.data.fdqgz)
				if sData.data.fdqgz.reward then
					FormatItem2(sData.data.fdqgz.reward,true,true)
				end
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:fdqgz_rankRwd(requestCallBack,rank)
end

function acFdqgzVoApi:requestRechargeRwd(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			if sData.data and sData.data.fdqgz then
				self:updateData(sData.data.fdqgz)
				if sData.data.fdqgz.reward then
					FormatItem2(sData.data.fdqgz.reward,true,true)
				end
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:fdqgz_reward(requestCallBack)
end

function acFdqgzVoApi:getPropNum(key)
    return self:getVoData(key) or 0
end

function acFdqgzVoApi:setRankList(list)
	self.rankList = list
end

function acFdqgzVoApi:getRankList()
	return self.rankList or {}
end

function acFdqgzVoApi:getAcInfo()
	local cfg = self:getCfg()
	local totalLv = 0
	local qualityNum = 0
    for i=1,6 do
        local info = tacticalVoApi:getTacticalVoByPos(i)
        for i=1,3 do
			local chipId = info.chipTb[i]
			if chipId~=0 then
				local chipCfg = tacticalVoApi:getChipCfgById(chipId)
				if chipCfg and chipCfg.color >= 4 then
					qualityNum = qualityNum + 1
				end
			end
		end
        totalLv = totalLv + info:getLevel()
    end
    return math.floor(totalLv/6), qualityNum
end