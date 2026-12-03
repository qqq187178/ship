acXytzVoApi={
	
}

function acXytzVoApi:getAcVo()
	return activityVoApi:getActivityVo("xytz")
end

function acXytzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acXytzVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.initTime then
		isToday=G_isToday(vo.initTime)
	end
	return isToday
end

function acXytzVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acXytzVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acXytzVoApi:canReward()
	return false
end

function acXytzVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acXytzVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

-- 获取某个阶段的奖励的数据
function acXytzVoApi:getRewardInfoByIndex(index)
	local vo=self:getAcVo()
	local dataTb = {}
	local curStage = self:getSpecialShowRewardIndex()
	if vo.stageRewards[index] then
		local reSData = vo.stageRewards[index]
		dataTb.reward = FormatItem(reSData[1])[1]
		dataTb.hasChallenged = reSData[2] -- 0 未挑战过 1 挑战过
		dataTb.winRange = reSData[3]
		if index >= curStage then
			dataTb.status = 0
		else
			dataTb.status = -1
		end
		dataTb.isWin = reSData[4] -- 0 失败 1 成功
		dataTb.valueTb = reSData[5] -- 扔出来的两个骰子的值，默认值{0, 0}
	end

	return dataTb
end

-- 当前需要突出显示的是哪个奖励
function acXytzVoApi:getSpecialShowRewardIndex()
	local vo=self:getAcVo()
	return vo.curStage
end

-- 当前阶段是不是有免费投掷次数（本阶段是不是挑战过）
function acXytzVoApi:checkHasFreeThrowTime()
	local hasFree = false
	local rewardData = self:getCurStageReward()
	if rewardData.hasChallenged == 0 then
		hasFree = true
	end
	return hasFree
end

-- 当前阶段对应的奖励
function acXytzVoApi:getCurStageReward()
	local rewardData
	local curStage = self:getSpecialShowRewardIndex()
	rewardData = self:getRewardInfoByIndex(curStage)
	return rewardData
end

-- 当前阶段可领奖的数字区间
function acXytzVoApi:getCurValueRange()
	local vo=self:getAcVo()
	local hasFree = false
	local rewardData = self:getCurStageReward()
	local range
	if rewardData then
		range = rewardData.winRange
	end
	return range
end

-- 当前阶段掷出来的骰子的值
function acXytzVoApi:getCurDiceValueTb()
	local rewardData = self:getCurStageReward()
	local valueTb
	local totalValue = 0
	if rewardData then
		valueTb = rewardData.valueTb
		for i = 1, SizeOfTable(valueTb), 1 do
			totalValue =totalValue + valueTb[i]
		end
	end
	return valueTb, totalValue
end

-- 每一轮的阶段数（最大）
function acXytzVoApi:getMaxRewardSize()
	return self:getAcCfg("stageNums")
end

-- 某个奖池的奖励
function acXytzVoApi:getRewardListByIndex(index)
	return self:getAcCfg("rp"..index)
end

-- 配置
function acXytzVoApi:getAcCfg(key)
	local vo=self:getAcVo()
	local cfg = vo.acCfg
	if key then
		cfg = vo.acCfg[key]
	end
	return cfg
end

-- 当前阶段是不是成功
function acXytzVoApi:checkCurStageIsWin()
	local rewardData = self:getCurStageReward()
	local isWin
	if rewardData then
		if rewardData.hasChallenged > 0 then
			isWin = rewardData.isWin
		end
	end
	return isWin
end

-- 一个带今日不在提示的确认弹板
function acXytzVoApi:showDailyPrompt(costNum, layerNum, content, key, sureFunc)

	local function gotoChargeFun()
		G_goToDialog("gb",layerNum,true)
	end
	if playerVoApi:getGems()<costNum then
    	smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("ac_xrqd_lab24",{costNum}), nil, layerNum + 1)
    else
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
end

function acXytzVoApi:checkNeedPrompt(name)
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
--------------------------- 接口 ---------------------------
-- 初始化
function acXytzVoApi:requestInitData(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.xytz then
            self:updateData(sData.data.xytz)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:xytz_initData(requestCallBack)
end

-- 掷骰子
-- 挑战成功：领奖 -- 本轮结束；继续挑战 -- 放弃当前奖励，取获取下一个奖励
-- 挑战失败：放弃挑战 -- 本轮结束；再次投掷 -- 重复之前的逻辑
function acXytzVoApi:throwDice(callBack, isFree)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.xytz then
            self:updateData(sData.data.xytz)
            if callBack then
            	callBack()
            end

			if isFree == false then
				-- 打点
				G_dadian2("ac_xytz_throwDice", 1)
			end

			-- 和谐奖励
			if base.harmonyversion == 1 and sData.data.xytz.hReward then
				FormatItem2(sData.data.xytz.hReward[1], true, true)
			end
        end
    end
	socketHelper:xytz_throwDice(requestCallBack)
end

-- 领取当前阶段奖励 （一轮领到一个奖励的话，这轮就结束，重新开始新的一轮）
function acXytzVoApi:getReward(callBack)
	local curStage = self:getSpecialShowRewardIndex()
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.xytz then
            self:updateData(sData.data.xytz)
			-- 打点
			G_dadian2("ac_xytz_getStageRewawrd_"..curStage, 1)
			
			-- 奖励展示
			if sData.data.xytz.reward then
				FormatItem2(sData.data.xytz.reward, true, true)
			end

            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:xytz_getReward(requestCallBack)
end

-- 刷新本轮奖励
function acXytzVoApi:resetReward(callBack, useGem)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.xytz then
			-- 打点 
			G_dadian2("ac_xytz_refresh", 1)
            self:updateData(sData.data.xytz)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:xytz_resetReward(requestCallBack, useGem)
end

-- 放弃本轮挑战（重新开始一轮）
function acXytzVoApi:restartChallenge(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.xytz then
            self:updateData(sData.data.xytz)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:xytz_restartChallenge(requestCallBack)
end

-- 胜利之后继续挑战
function acXytzVoApi:continueChallenge(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.xytz then
            self:updateData(sData.data.xytz)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:xytz_continue(requestCallBack)
end
--------------------------- 界面 ---------------------------
-- 活动主界面
function acXytzVoApi:showDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acXytzDialog"
    local td = acXytzDialog:new(true)
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("activity_xytz_title"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

-- 奖励预览
function acXytzVoApi:showRewardPreviewSD(layerNum, parent, titleStr)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acXytzRewardPreviewSD"
	local td = acXytzRewardPreviewSD:new()
	local params = {layerNum = layerNum+1, parent=parent, titleStr = titleStr, width = 540, height = 720}
	td:init(params)
end