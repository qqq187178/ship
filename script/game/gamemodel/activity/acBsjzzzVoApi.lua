acBsjzzzVoApi={
	
}

function acBsjzzzVoApi:getAcVo()
	return activityVoApi:getActivityVo("bsjzzz")
end

function acBsjzzzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acBsjzzzVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acBsjzzzVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acBsjzzzVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acBsjzzzVoApi:canReward()
	return false
end

function acBsjzzzVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 获取宝石配置
function acBsjzzzVoApi:getStoneCfgByColor(color)
	local vo=self:getAcVo()
	if vo.acCfg and color and vo.acCfg.chooseStoneList[color] then
		return vo.acCfg.chooseStoneList[color]
	end
end

-- 判断上次转置出来的属性保存没有
function acBsjzzzVoApi:isSave()
	local vo=self:getAcVo()
	local isSave = false
	if vo.j == 0 and vo.num == 0 and vo.co == 0 and vo.s == 0 then
		isSave = true
	end
	return isSave
end

function acBsjzzzVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

-- 选择宝石的弹板
function acBsjzzzVoApi:showStoneSelectDialog(layerNum, closeCallBack)
	local vo = self:getAcVo()
	require "luascript/script/game/scene/gamedialog/activityAndNote/acBsjzzzStoneSelectDialog"
	local td=acBsjzzzStoneSelectDialog:new()
	local dialog=td:init("aD_smallBg.png",CCSizeMake(600,620),layerNum,closeCallBack)
	sceneGame:addChild(dialog,layerNum)
end

-- 宝石详情的弹板
function acBsjzzzVoApi:showStoneInfoChooseDialog(layerNum, stoneVo, closeCallBack)
	local vo = self:getAcVo()
	require "luascript/script/game/scene/gamedialog/activityAndNote/acBsjzzzStoneInfoChooseDialog"
	local td=acBsjzzzStoneInfoChooseDialog:new()
    local dialog=td:init(layerNum+2, stoneVo, closeCallBack)
	sceneGame:addChild(dialog,layerNum + 2)
end

-- 刷新数据
function acBsjzzzVoApi:requestInitData(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.bsjzzz then
            self:updateData(sData.data.bsjzzz)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:bsjzzz_refresh(requestCallBack)
end

-- 转置 j 宝石id a 宝石属性索引 q 宝石品质索引
function acBsjzzzVoApi:wash(j, a, q, callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.bsjzzz then
			self:updateData(sData.data.bsjzzz)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:bsjzzz_wash(j, a, q, requestCallBack)
end

-- 保存 j 宝石id a 宝石属性索引 q 宝石品质索引
function acBsjzzzVoApi:save(j, callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.bsjzzz then
            self:updateData(sData.data.bsjzzz)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:bsjzzz_save(j, requestCallBack)
end


-- 转置记录
function acBsjzzzVoApi:log(callback)
	local vo = self:getAcVo()
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data and sData.data.report then
			local showTb = G_clone(sData.data.report)
 			local function sortfunction(a,b) --按时间排序
				return a[1]>b[1]
			end

			table.sort(showTb, sortfunction)

			if callback then
				callback(showTb)
			end
		end
	end
	socketHelper:bsjzzz_log(requestCallBack)
end

-- 一个带今日不在提示的确认弹板
function acBsjzzzVoApi:showDailyPrompt(layerNum, content, key, sureFunc)
	local params = {}
    params.content = content or ""
    params.name = key or nil
	if self:checkNeedPrompt(params.name)==true then
		G_showDailyPromptSmallDialog(layerNum,params,sureFunc)
	else
		if sureFunc then
			sureFunc()
		end
    end
end

function acBsjzzzVoApi:checkNeedPrompt(name)
	local zoneId=base.curZoneID
    local uid=playerVoApi:getUid()
    local key=zoneId.."@"..uid.."@dailyPrompt".."@"..name
    local valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key)
    if valueStr==nil or valueStr=="" then
    	return true 
    else
    	valueStr = tonumber(valueStr) or 0
    	if G_isToday(valueStr)==true then
	    	return false
	    else
	    	return true
	    end
    end
end
