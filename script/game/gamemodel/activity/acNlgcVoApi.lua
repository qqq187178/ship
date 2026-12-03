acNlgcVoApi={
	name="nlgc",
}

function acNlgcVoApi:getAcVo()
	return activityVoApi:getActivityVo("nlgc")
end

function acNlgcVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acNlgcVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acNlgcVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acNlgcVoApi:canReward()
	return false
end

function acNlgcVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acNlgcVoApi:showBuySD(layerNum, sureFun, minNum, maxNum, curPrice, diamondRatio, maxDK, itemInfo)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acNlgcBuyDialog"
    local td = acNlgcBuyDialog:new()
    local initData = {layerNum = layerNum, titleStr = getlocal("buy"), width = 530, height = 510, jpgBg=true, dataTb={selectCallBack=sureFun, selectMin=minNum, selectMax=maxNum, price=curPrice, diamondRatio=diamondRatio, maxDK=maxDK, item=itemInfo}}
    td:init(initData)
end
