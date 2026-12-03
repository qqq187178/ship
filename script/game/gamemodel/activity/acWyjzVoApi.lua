acWyjzVoApi={
	
}

function acWyjzVoApi:getAcVo()
	return activityVoApi:getActivityVo("wyjz")
end

function acWyjzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acWyjzVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acWyjzVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acWyjzVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acWyjzVoApi:canReward()
	local vo = acWyjzVoApi:getAcVo()
	if vo == nil or vo.task == nil or vo.acCfg == nil then
		return false
	end
    for k, v in pairs(vo.task) do
        local taskPro = vo.task[k][1]-vo.task[k][2]*vo.acCfg.taskList[k].value
        local taskTar = vo.acCfg.taskList[k].value
        if taskPro > taskTar then
            taskPro = taskTar
        end
        if taskPro == taskTar and (vo.task[k][2] < vo.acCfg.taskList[k].limit) then
            return true
        end
    end
	return false
end

function acWyjzVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 领取字图
function acWyjzVoApi:getWord(rid, itemKey, callback)
	local vo = self:getAcVo()
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			acWyjzVoApi:updateData(sData.data.wyjz)
			FormatItem2(sData.data.wyjz.reward, true, true)
			if sData.data.wyjz.reward.wyjz then
				for key, value in pairs(sData.data.wyjz.reward.wyjz) do
					G_dadian2("ac_wyjz_item_"..key,1)
				end
			end
			if callback then
				callback()
			end		
		end
	end
	if vo.rec >= vo.acCfg.receiveLimit  then
		smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_wyjz_lb12"), 28)
	else
		socketHelper:wyjz_getWord(rid, requestCallBack)
	end
end

-- 赠送字图
function acWyjzVoApi:giveWord(i, uid, rid, callback)
	
	local vo = self:getAcVo()
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			acWyjzVoApi:updateData(sData.data.wyjz)
			smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_qgjz_lb21"), 28)
			if callback then
				callback()
			end		
			-- 打点
		elseif sData.ret == -30601 then -- 聊天中的字图请求已经被赠送
			smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_wyjz_lb10"), 28)
		end
	end
	if vo.p["wyjz_p"..i] <= 0 then
		smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_wyjz_lb9"), 28)
	elseif vo.give >= vo.acCfg.sendLimit then -- 当日赠送次数达上限
		smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_wyjz_lb11"), 28)
	else
		socketHelper:wyjz_giveWord(i, uid, rid, requestCallBack)
	end
end

-- 请求字图
function acWyjzVoApi:requestWord(itemId, callback)
	local vo = self:getAcVo()
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data and sData.data.id then
			if callback then
				callback(sData.data.id)
			end
		end
	end
	if vo.rec >= vo.acCfg.receiveLimit then -- 当日领取次数达上限
		smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_znjy_lb20"), 28)
	else
		socketHelper:wyjz_requestWord(itemId, requestCallBack)
	end
end

-- 五一集字主界面
function acWyjzVoApi:showDialog(layerNum, closeCallFunc)
	local acTitle="activity_wyjz_title"
	local openDialog=acWyjzDialog:new(closeCallFunc)
	local tabTb = {getlocal("ac_wyjz_tab1"),getlocal("ac_wyjz_tab2")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end

-- 请求赠送/收取记录
function acWyjzVoApi:log(callback)
	local vo = self:getAcVo()
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			local tmpTb = {rec = {}, give = {}} -- 1 收取  2 赠送

			-- 赠送记录
 			local function sortfunction(a,b) --按时间排序
				return a[1]>b[1]
			end
			table.sort(sData.data.give, sortfunction)
			tmpTb["give"] = sData.data.give

			-- 收取记录
			local recTb = {}
			for k,v in pairs(sData.data.rec) do
				v[8] = k
				table.insert(recTb, v)
			end

			local function sortfunction1(a, b)
				if a[4] == 0 and b[4] == 1 then
					return true
				elseif a[4] == 1 and b[4] == 0 then
					return false
				elseif a[4] == b[4] then
					return a[1] > b[1]
				end
			end

			table.sort(recTb, sortfunction1)
			tmpTb["rec"] = recTb

			if callback then
				callback(tmpTb)
			end
		end
	end
	socketHelper:wyjz_getLog(requestCallBack)
end