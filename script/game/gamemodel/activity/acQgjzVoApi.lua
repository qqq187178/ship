acQgjzVoApi={
}

function acQgjzVoApi:getAcVo()
	return activityVoApi:getActivityVo("qgjz")
end

function acQgjzVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acQgjzVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acQgjzVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acQgjzVoApi:canReward()
	return false
end

function acQgjzVoApi:getSendList()
	-- 先获取军团成员
	local fData = allianceMemberVoApi:getMemberTab() or {}
	-- 遍历军团成员的时候，保存自己的索引，移除掉自己
	local removeIndex = nil 
	for k,v in pairs(fData) do
		if(tonumber(v.uid)==tonumber(playerVoApi:getUid()))then
			removeIndex = k
			do break end
		end
	end
	-- 移除掉自己
	if removeIndex then
		table.remove(fData,removeIndex)
	end

	local friendData = friendMailVoApi:getFriendTb()
	
	return fData,friendData
end

function acQgjzVoApi:showDialog(layerNum)
	local vo=self:getAcVo()
	local acTitle="activity_qgjz_title"
    require("luascript/script/game/scene/gamedialog/activityAndNote/acQgjzDialog")
	local openDialog=acQgjzDialog:new()
	self.opendl = openDialog
	local tabTb = {getlocal("ac_qgjz_tab1"),getlocal("ac_qgjz_tab2")}

	if vo and vo.appear and vo.appear > 1 then
		local titleVer = vo.appear
		if vo.appear  == 6 then
			titleVer = 5
		end
		acTitle="activity_qgjz_title_v"..titleVer
		tabTb = {getlocal("ac_qgjz_tab1_v"..titleVer),getlocal("ac_qgjz_tab2_v"..titleVer)}
	end
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end

-- 快捷赠送的弹板
function acQgjzVoApi:showQuickSendSD(layerNum, sendCallBack, sendName,senduid)
	local vo=self:getAcVo()
	require "luascript/script/game/scene/gamedialog/activityAndNote/acQgjzQuickSendSD"
	local td = acQgjzQuickSendSD:new(sendCallBack,sendName,senduid,vo.rose)
	local titleStr = getlocal("ac_qgjz_lb19")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 512, noTouch=true}
	td:init(params)
end

-- 互赠记录弹板
function acQgjzVoApi:showSendLogSD(layerNum, callBack, log1, log2)
	local vo=self:getAcVo()
	require "luascript/script/game/scene/gamedialog/activityAndNote/acQgjzSendLogSD"
	local td = acQgjzSendLogSD:new(callBack, log1, log2)
	local titleStr = getlocal("ac_qgjz_lb22")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 780, noTouch=true}
	td:init(params)
end

-- 选择赠送弹板
function acQgjzVoApi:showSendSD(layerNum, callBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acQgjzSendSD"
	local td = acQgjzSendSD:new(callBack)
	local titleStr = getlocal("ac_qgjz_lb16")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 780, noTouch=true}
	td:init(params)
end