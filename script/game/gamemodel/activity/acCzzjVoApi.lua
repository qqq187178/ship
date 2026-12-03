acCzzjVoApi={
	name="czzj",
}

function acCzzjVoApi:getAcVo()
	return activityVoApi:getActivityVo("czzj")
end

function acCzzjVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acCzzjVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acCzzjVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acCzzjVoApi:canReward()
	local isfree=true							--是否是第一次免费
	if self:isToday()==true then
		isfree=false
	end
	return isfree
    
end

function acCzzjVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


function acCzzjVoApi:daDian(type,num)
    if(num==nil)then
        num = 1
    end
    local events={}
    local oneKey="ac_chaozhuangzujian_"..type
    events[oneKey]={type=2,value=num}
    G_dadian(events)
end

function acCzzjVoApi:isChooseReward()
	local able = false
	local vo=self:getAcVo()
	if vo and vo.cid then
		able = true
	end
	return able
end

-- 选择大奖弹板
function acCzzjVoApi:showSelectRSD(layerNum,reqCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acXzzzRewardSelectSD"
	local titleStr = getlocal("ac_chooseReward_title")
	local rTb, curSelectIndex = self:getRewardCanSelect()
	local td = acXzzzRewardSelectSD:new()
	local function confirmCallBack(tag)
		local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.czzj then
                acCzzjVoApi:updateData(sData.data.czzj)
				if reqCallBack then
					reqCallBack()
				end
            end
        end
        socketHelper:czzj_choose(tag,realSwitchSubTab)
	end
    local okBtnStr =  getlocal("activity_huoxianmingjiang_queren")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 525, dataTb={noCloseBtn = true,okBtnStr = okBtnStr,tipsText = getlocal("ac_chooseReward_desc"),confirmFun=confirmCallBack, curIdx=nil, rTb=rTb, curIdx=curSelectIndex}}
	td:init(params)
end

function acCzzjVoApi:getRewardCanSelect()
	local vo=self:getAcVo()
    local scoreRList = vo.pool2 or {}
    local rTb = FormatItem(scoreRList, nil, true)
    local retTable = {}
	for k, v in pairs(rTb) do -- 所有的奖励
		table.insert(retTable, {itemInfo=v, index=k})
	end
	return retTable, 1
end

function acCzzjVoApi:getShopSortData()
    local temp = {}
    local vo = self:getAcVo()
    for key, value in pairs(vo.shopList) do
        local tempData = G_clone(value)
        tempData.sortIndex = value.index
        local state = self:checkShopListState(value.index)
        if state == 1 then
            tempData.sort = 200
        elseif state == 2 then
            tempData.sort = 100
        end
		local idx = value.rechargeIndex
        if not temp[idx] then
            temp[idx] = {}
        end
        table.insert(temp[idx],tempData)  
    end
    return temp
end

--  1未售馨 2 已售馨 3未达到条件
function acCzzjVoApi:checkShopListState(id)
    local vo = self:getAcVo()
	
    if not vo.buynum then 
        return 1
    end
    local cfg = vo.shopList[id]
	if vo.gems < vo.rechargeNum[cfg.rechargeIndex]  then
        return 3
    end
    if not cfg.limit  then
        return 1
    end
    local max = cfg.limit 
    if not vo.buynum[id] then 
        return 1
    end
    local cur = vo.buynum[id]
    if cur >= max then    
        return 2
    else
        return 1   
    end
end

-- 1未达到 2已达到
function acCzzjVoApi:getRechargeState(index)
	local vo = self:getAcVo()
	if vo and vo.gems and vo.rechargeNum[index] then
		if vo.gems >= vo.rechargeNum[index] then
			return 2
		end
	end
	return 1
end