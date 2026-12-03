acFgqlVoApi={
	
}

function acFgqlVoApi:getAcVo()
	return activityVoApi:getActivityVo("fgql")
end

function acFgqlVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acFgqlVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acFgqlVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acFgqlVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acFgqlVoApi:canReward()
	return false
end

function acFgqlVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

--添加活动时间文字
function acFgqlVoApi:addTimeDes(parent, infoKey, layerNum, infoNum, st, et, posTb, ptb)
    ptb = ptb or {}
    local sy=ptb.sy or G_VisibleSizeHeight-160

    local titleW = G_VisibleSizeWidth-40
    local titleH = 80
    local keyIdx = string.find(infoKey,"_")
    local key = keyIdx and string.sub(infoKey,1,keyIdx-1) or infoKey
    local vo = activityVoApi:getActivityVo(key)
    local backSprie = G_addScale9Sp(parent, ccp(20, sy), "ac_common_infoBkg2.png", CCRect(50,40,1,1), CCSizeMake(titleW, titleH), {anchorCcp=ccp(0,1)} )
    
    local anchorCcp=ptb.anchorCcp or ccp(0.5,1) -- 锚点
    local childNum=ptb.childNum or 1-- 加载层级
    local fsize=ptb.fsize or G_getLS(24,18)-- 文字大小
    local fColor=ptb.fColor or G_ColorYellow-- 文字颜色

    local timeLb1
    local timeLb2
    local timeStr=""
    local posTb = posTb or ccp(backSprie:getContentSize().width*0.5, backSprie:getContentSize().height -10)
    timeLb1 = G_addLb(backSprie, posTb, getlocal("activity_timeLabel"), fsize, {anchorCcp=anchorCcp, fColor=fColor})
    posTb.y=posTb.y-timeLb1:getContentSize().height-5
    timeStr=activityVoApi:getActivityTimeStr(st, et)
    timeLb2 = G_addLb(backSprie, posTb, timeStr, fsize, {anchorCcp=anchorCcp, fColor=fColor})

    G_addInfoBtn(backSprie, layerNum, ccp(titleW-50, titleH/2), infoNum, "ac_"..infoKey.."_info")

    return backSprie
end

function acFgqlVoApi:getLevelLimit( )
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.levelLimit then
		return vo.acCfg.levelLimit
	end
	return 0
end

--1个礼物可增加好感度
function acFgqlVoApi:getAddNums( )
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.addNums then
		return vo.acCfg.addNums
	end
	return 0
end

--每使用1个礼物，可获得商店积分
function acFgqlVoApi:getScores( )
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.getScores then
		return vo.acCfg.getScores
	end
	return 0
end

--礼物道具
function acFgqlVoApi:getProp1( )
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.prop1 then
		return vo.acCfg.prop1
	end
	return nil
end

--副官送礼内容：jid=可获得副官id（若为多个，则为可多选的副官），getNums=每次好感度满可获得的对应副官数量，need=每次需要的好感度（随着获得次数增加需要好感度，达到最高值后，以后每次都取最高值）
function acFgqlVoApi:getPoolLimitList( )
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.poolLimitList then
		return vo.acCfg.poolLimitList
	end
	return { }
end

--副官送礼信息  [1]:副官选择 0为未选择  [2]:当前已贡献好感度   [3]:已完成次数
function acFgqlVoApi:getPoolTb( ... )
	local vo = self:getAcVo()
	if vo and vo.pool then
		return vo.pool
	end
	return { }
end


function acFgqlVoApi:getPoolLikability( idx )
	local poolTb = (self:getPoolTb())[idx]
	local needTb = (self:getPoolLimitList())[idx].need

	local likability = poolTb[2]
	local finishNum = poolTb[3]
	if finishNum>=SizeOfTable(needTb) then
		finishNum = SizeOfTable(needTb)-1
	end
	local needNum = needTb[finishNum+1]
	return likability,needNum
end

function acFgqlVoApi:getPoolPercent( idx )
	local likability,needNum = self:getPoolLikability(idx)
	local per = (likability/needNum)*100
	return per

end

-- 选择副官界面
function acFgqlVoApi:showSelectHeroAdjutantDialog(layerNum,params)
    require "luascript/script/game/scene/gamedialog/activityAndNote/selectHeroAdjutantSmallDialog"
    local td = selectHeroAdjutantSmallDialog:new()
    local dialog = td:init(layerNum,params)
    sceneGame:addChild(dialog, layerNum)
end

-- 送礼界面
function acFgqlVoApi:showGiveGiftSmallDialog(layerNum,params)
    require "luascript/script/game/scene/gamedialog/activityAndNote/giveGiftSmallDialog"
    local td = giveGiftSmallDialog:new()
    local dialog = td:init(layerNum,params)
    sceneGame:addChild(dialog, layerNum)
end

--充值任务（不重置）：index=排序，type=任务类型（gb=累计充值钻石数），value=任务参数，r=任务奖励
function acFgqlVoApi:getTaskList( )
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.taskList then
		-- print("ppppppppppppp")
		-- G_dayin(vo.acCfg.taskList)
		return vo.acCfg.taskList
	end
	return nil
end

function acFgqlVoApi:getAcGem( ... )
	local vo = self:getAcVo()
	if vo and vo.gem and vo.rechargeNum then
		return vo.gem , vo.rechargeNum
	end
	return 0,0
end

--充值标题展示充值数
function acFgqlVoApi:showGemNum( ... )
	local taskList = (self:getTaskList())[1]
	local value = taskList.value
	local gem,rechargeNum = self:getAcGem()

	local num = gem - value*rechargeNum
	return num
end

--充值任务可领取个数
function acFgqlVoApi:upRechargeNum(  )
	local gemNum = self:showGemNum()
	local taskList = (self:getTaskList())[1]
	local value = taskList.value

	local num = math.floor(gemNum/value)
	return num
end

--充值任务领取状态， 1：未达到领取条件  2：可领取
function acFgqlVoApi:rechargeState(  )
	local num = self:upRechargeNum()
	local state = 1
	if num>0 then
		state = 2
	end
	return state
end

--礼包内容：index=排序，gems=价格，limit=每日限购次数，每日0点重置限购次数（不填表示不限购），r=礼包奖励内容
function acFgqlVoApi:getGiftList( )
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.giftList then
		return vo.acCfg.giftList
	end
	return nil
end

--礼包购买数量
function acFgqlVoApi:getBoxNum( ... )
	local vo = self:getAcVo()
	if vo and vo.boxNum then
		return vo.boxNum
	end
	return 0
end

--
function acFgqlVoApi:getResetTime( ... )
	local vo = self:getAcVo()
	if vo and vo.resetTime then
		return resetTime
	end
	return 0
end

--商店：index=排序，limit=活动期间限制兑换次数，cost=消耗道具数量，r=前端奖励，sr=后端奖励
function acFgqlVoApi:getShopList( )
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.shopList then
		return vo.acCfg.shopList
	end
	return nil
end

function acFgqlVoApi:getGiftNum( ... )
	local vo = self:getAcVo()
	if vo.fgql_p1 then
		return vo.fgql_p1
	end
	return 0 
end

function acFgqlVoApi:getProp2Num( ... )
	local vo = self:getAcVo()
	if vo.fgql_p2 then
		return vo.fgql_p2
	end
	return 0 
end

--商店兑换数量
function acFgqlVoApi:getShopBuyNumTb( ... )
	local vo = self:getAcVo()
	if vo.shopBuyNumTb then
		return vo.shopBuyNumTb
	end
	return {}
end

function acFgqlVoApi:taskSocket( num,callback,dadainnum )
	local function rewardCallback(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.fgql then
				self:updateData(sData.data.fgql)
				FormatItem2(sData.data.fgql.reward,true,true)
				G_dadian2("ac_fgql_task",dadainnum)
			end
			if callback then
				callback()
			end
		end
	end
	socketHelper:fgql_task(num,rewardCallback)
end

--选择副官
function acFgqlVoApi:chooseSocket( idx,callback )
	local function rewardCallback(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.fgql then
				self:updateData(sData.data.fgql)
				-- FormatItem2(sData.data.fgql.reward,true,true)
			end
			if callback then
				callback()
			end
		end
	end
	local i = 3
	socketHelper:fgql_choose(i,idx,rewardCallback)
end

--送礼物
function acFgqlVoApi:giveSocket( idx,num,callback )
	local function rewardCallback(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.fgql then
				self:updateData(sData.data.fgql)
				FormatItem2(sData.data.fgql.reward,true,true)
				print("SizeOfTable(sData.data.fgql.reward)",SizeOfTable(sData.data.fgql.reward))
				if SizeOfTable(sData.data.fgql.reward)>=2 then
					if idx == 1 then
						G_dadian2("ac_fgql_give1",1)
					elseif idx == 2 then
						G_dadian2("ac_fgql_give2",1)
					else
						G_dadian2("ac_fgql_give3",1)
					end
				end
			end
			if callback then
				callback()
			end
		end
	end
	socketHelper:fgql_give(idx,num,rewardCallback)
end

--购买
function acFgqlVoApi:buySocket( type,index,num,callback )
	local function rewardCallback(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.fgql then
				self:updateData(sData.data.fgql)
				FormatItem2(sData.data.fgql.reward,true,true)
				if type == 1 then
					G_dadian2("ac_fgql_buy1_"..index,num)
				elseif type == 2 then
					G_dadian2("ac_fgql_buy2_"..index,num)
				end
			end
			if callback then
				callback()
			end
		end
	end
	socketHelper:fgql_buy( type,index,num,rewardCallback)
end