acJyndVoApi={
	
}

function acJyndVoApi:getAcVo()
	return activityVoApi:getActivityVo("jynd")
end

function acJyndVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJyndVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acJyndVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acJyndVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end

	-- 有抽奖次数
	if vo and vo.ln and vo.ln > 0 then
		do return true end
	end

	return canReward
end

-- 活动时间的字符串
function acJyndVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acJyndVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 当前是活动第几天
function acJyndVoApi:getAcCurDay()
	local vo=self:getAcVo()
	local days = 1
	if vo and vo.st then
		local acSt = vo.st
		local duringTime = base.serverTime - acSt
		days = math.ceil(duringTime/86400)
	end
	return days
end

-- 已经抽奖的次数
function acJyndVoApi:getDrawTime()
	local drawTime = 0
	local vo=self:getAcVo()
	if vo and vo.l then
		for k, v in pairs(vo.l) do
			if v == 1 then
				drawTime = drawTime + 1
			end
		end
	end
	return drawTime
end

-- 判断某天是不是可以抽奖 0 可以抽奖 -1 进度不够 -2抽过了
function acJyndVoApi:getDrawFlag(day)
	local curDay = self:getAcCurDay()
	local vo=self:getAcVo()
	local flag
	local curVP = self:getCurVP()
	local needDrawVP = self:getAcCfg("vipnum")
	if day == curDay then
		if curVP >= needDrawVP then
			if vo and vo.l and vo.l[tostring(day)] == 1 then
				flag = -2
			else
				flag = 0
			end
		else
			flag = -1
		end
	elseif day < curDay then
		if vo and vo.l and vo.l[tostring(day)] == 1 then
			flag = -2
		end
	end
	return flag
end

-- 当天已经获得的vip点数
function acJyndVoApi:getCurVP()
	local vo=self:getAcVo()
	local vipPoint = 0
	if vo and vo.vp then
		vipPoint = vo.vp
	end
	return vipPoint
end

-- 获得某个位置已经选的奖励
function acJyndVoApi:getSelR(pos)
	local posKey = tostring(pos)
	local vo=self:getAcVo()
	local selRIndex
	if vo and vo.selectR then
		selRIndex = vo.selectR[posKey]
	end
	return selRIndex
end

-- 需要选奖励的位置对应信息
function acJyndVoApi:getPosRewardInfo()
	local retTb = {}
	local needChoosePos = {}
	local emptyPosNum = 0
	local rNum = acJyndVoApi:getAcCfg("rewardnum")
    for i = 1, rNum, 1 do
        -- 是不是需要选奖励
		local posCfg = self:getPosCfg(i)
		local needChoose = posCfg.reward == "1" -- 是不是需要选奖励
		local rTb = FormatItem(posCfg.r, nil, true)
		local posKey = "pos_"..i
		local showR -- 需要展示的奖励
		local hasDrawn = self:checkHasDrawn(i) -- 奖励抽到了没
		if needChoose == true then
			local rIndex = acJyndVoApi:getSelR(i) -- 选过的奖励的位置
			if rIndex == nil then
				emptyPosNum = emptyPosNum+1
			else
				showR = rTb[rIndex]
			end
			table.insert(needChoosePos, i)
		else
			showR = rTb[1]
		end
		
		retTb[posKey] = {
			cfg = posCfg,
			needChoose = needChoose,
			showR = showR,
			hasDrawn = hasDrawn
		}       
    end
	return retTb, emptyPosNum, needChoosePos
end

-- 判断某个位置的奖励抽到了没
function acJyndVoApi:checkHasDrawn(posIndex)
	local hasDrawn = false
	local vo=self:getAcVo()
	if vo and vo.rData then
		for k, v in pairs(vo.rData) do
			if v == posIndex then
				hasDrawn = true
				do break end
			end
		end
	end
	return hasDrawn
end

-- 判断所有奖励抽完了没
function acJyndVoApi:checkAllDrawn()
	local allDrawn = true
	local rn = self:getAcCfg("rewardnum")
	for i = 1, rn, 1 do
		if self:checkHasDrawn(i) == false then
			allDrawn = false
			do break end
		end
	end
	return allDrawn
end

-- 获取某个位置的奖励配置
function acJyndVoApi:getPosCfg(posIndex)
	local rList = self:getAcCfg("numrewardList")
	local rCfg
	for k, v in pairs(rList) do
		if v.num == posIndex then
			rCfg = v
			do break end
		end
	end
	return rCfg
end

-- 刷新接口
function acJyndVoApi:requestInitData(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.jynd then
			self:updateData(sData.data.jynd)
			if callback then
				callback()
			end
		end
	end
	socketHelper:jynd_refresh(requestCallBack)
end

-- 抽奖
function acJyndVoApi:draw(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.jynd then
			
			self:updateData(sData.data.jynd)
			if callback then
				callback(sData.data.jynd)
			end

			-- 打点
			local curDay = self:getAcCurDay()
			G_dadian2("ac_jynd_draw_"..curDay, 1)
		end
	end
	socketHelper:jynd_draw(requestCallBack)
end

-- 选择奖励
function acJyndVoApi:selectReward(idxTb, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.jynd then
			self:updateData(sData.data.jynd)
			if callback then
				callback()
			end

			-- 打点
			for k, v in pairs(idxTb) do
				G_dadian2("ac_jynd_select_"..k.."_"..v, 1)
			end
		end
	end
	socketHelper:jynd_selectR(idxTb, requestCallBack)
end

-- -- 活动主界面
-- function acJyndVoApi:showDialog(layerNum, refreshCallFunc)
-- 	require "luascript/script/game/scene/gamedialog/activityAndNote/acYhzcDialog"
-- 	local openDialog=acYhzcDialog:new()
-- 	local tabTb={}
-- 	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, "", true, layerNum);
-- 	sceneGame:addChild(vd,layerNum)
-- end

-- 选择奖励的弹板
function acJyndVoApi:showSelectRSD(layerNum, confirmCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acJyndChooseRSD"
	local td = acJyndChooseRSD:new(confirmCallBack)
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 600, dataTb={}}
	td:init(params)
end