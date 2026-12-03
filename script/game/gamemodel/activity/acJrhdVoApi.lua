acJrhdVoApi={
}

function acJrhdVoApi:getAcVo()
	return activityVoApi:getActivityVo("jrhd")
end

function acJrhdVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acJrhdVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJrhdVoApi:isOver()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et-24*3600 then
		return false
	end
	return true
end

function acJrhdVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJrhdVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acJrhdVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acJrhdVoApi:canReward()
	local vo=self:getAcVo()
	if vo.task then
		for k,v in pairs(vo.task) do
			if v[3]==1 then
				return true
			end
		end
	end
	return false
end

-- 排行榜奖励预览
function acJrhdVoApi:showRewardDialog(params)
	-- 奖励数据
	local vo = self:getAcVo()
	local rTb = {}

	for i = 1, 3, 1 do
		local temData = {rank={i}, r=vo["pool"..i]}
		table.insert(rTb, temData)
	end
	-- 标题tb
	local titleTb={getlocal("ac_jrhd_lb9"), getlocal("ac_jrhd_lb10"), getlocal("ac_jrhd_lb11")}

    require "luascript/script/game/scene/gamedialog/activityAndNote/acFtyxRankRewardDialog"
    local td = acFtyxRankRewardDialog:new()
	local initData = {
        layerNum = params.layerNum,
        titleStr = getlocal("ac_jjhd_award"),
        noTouch = true,
        type = "jrhd",
		rankList = rTb,
		iconInterval = 20,
		titleTb=titleTb
    }
    td:init(initData)
end

function acJrhdVoApi:dispose()
end

